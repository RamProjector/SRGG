class_name SeedriftLodManager
extends Node
## Distance-tier LOD manager with hysteresis.
##
## Registers LOD groups (a root node plus one child per detail level) and swaps
## the visible level by distance to the active camera. Hysteresis bands prevent
## the classic LOD pop-in flicker when a player hovers on a threshold.
##
## Works for both environment props and creatures. Update is throttled so the
## distance sort never runs every frame.

signal lod_changed(group_id: StringName, level: int)

## Default enter distances (metres) for LOD0..LOD3. A group may override these.
const DEFAULT_DISTANCES := [0.0, 14.0, 30.0, 60.0]
## Extra distance a group must travel past a threshold before it downgrades.
const HYSTERESIS := 2.5

@export var update_interval := 0.15
@export var enabled := true
## Maximum LOD groups whose distance and hysteresis state are recalculated per update.
@export_range(1, 1024, 1) var max_groups_per_update := 32
## Global bias: >1 keeps higher detail further out, <1 drops detail sooner.
@export_range(0.25, 3.0, 0.05) var lod_bias := 1.0

var _groups: Dictionary = {}
var _group_order: Array[StringName] = []
var _group_indices: Dictionary = {}
var _group_cursor := 0
var _last_update_processed := 0
var _total_group_updates := 0
var _accumulator := 0.0
var _camera: Camera3D
var _world: Node

func _ready() -> void:
	add_to_group("lod_manager")
	_world = _resolve_world()

## Returns the shortest valid world-space distance, including cyclic seam crossings.
func _resolve_world() -> Node:
	var grouped_world := get_tree().get_first_node_in_group("planetary_world")
	if grouped_world != null:
		return grouped_world
	var ancestor: Node = self
	while ancestor != null:
		if ancestor.has_method("wrapped_distance") and ancestor.has_method("wrap_coordinate"):
			return ancestor
		ancestor = ancestor.get_parent()
	return get_tree().current_scene

func distance_between(from_position: Vector3, to_position: Vector3) -> float:
	if not _is_finite_position(from_position) or not _is_finite_position(to_position):
		return INF
	if _world == null or not is_instance_valid(_world):
		_world = _resolve_world()
	if _world != null and _world.has_method("wrapped_distance"):
		return float(_world.call("wrapped_distance", from_position, to_position))
	return from_position.distance_to(to_position)

## Registers a LOD group. `levels` must be ordered LOD0 (highest) .. LODn.
func register_group(group_id: StringName, levels: Array[Node3D], distances: Array = []) -> void:
	if group_id == &"" or levels.is_empty():
		return
	var valid_levels: Array[Node3D] = []
	for level in levels:
		if level != null and is_instance_valid(level):
			valid_levels.append(level)
	if valid_levels.is_empty():
		return
	var resolved := _normalize_distances(distances, valid_levels.size())
	if not _groups.has(group_id):
		_group_indices[group_id] = _group_order.size()
		_group_order.append(group_id)
	_groups[group_id] = {"levels": valid_levels, "distances": resolved, "current": 0}
	_apply(group_id, 0)

## Produces one finite, non-negative, monotonically increasing threshold per
## level. Invalid or missing authored values fall back to the default curve.
## This prevents malformed inspector data from pinning a group to the wrong LOD.
static func _normalize_distances(source: Array, level_count: int) -> Array[float]:
	var result: Array[float] = [0.0]
	var previous := 0.0
	for index in range(1, maxi(level_count, 1)):
		var fallback := 14.0 if index == 1 else (30.0 if index == 2 else 60.0 * pow(2.0, float(index - 3)))
		var candidate := fallback
		if index < source.size():
			var value: Variant = source[index]
			var parsed := float(value)
			if is_finite(parsed) and parsed >= 0.0:
				candidate = parsed
		candidate = maxf(candidate, previous + 0.1)
		result.append(candidate)
		previous = candidate
	return result

func unregister_group(group_id: StringName) -> void:
	if not _groups.has(group_id):
		return
	_groups.erase(group_id)
	var removed_index := int(_group_indices.get(group_id, -1))
	_group_indices.erase(group_id)
	if removed_index >= 0 and removed_index < _group_order.size():
		_group_order.remove_at(removed_index)
		# Index repair is paid only when registrations are removed.
		for index in range(removed_index, _group_order.size()):
			_group_indices[_group_order[index]] = index
		if removed_index < _group_cursor:
			_group_cursor -= 1
	if _group_order.is_empty():
		_group_cursor = 0
	else:
		_group_cursor = posmod(_group_cursor, _group_order.size())

func get_level(group_id: StringName) -> int:
	var group: Dictionary = _groups.get(group_id, {})
	return int(group.get("current", 0))

func get_group_count() -> int:
	return _groups.size()

func _process(delta: float) -> void:
	if not enabled or _groups.is_empty():
		return
	# Exports can be modified by runtime scripts, so enforce safe work and
	# cadence bounds at the point where the scheduler consumes them.
	max_groups_per_update = clampi(max_groups_per_update, 1, 1024)
	lod_bias = clampf(lod_bias, 0.25, 3.0)
	update_interval = clampf(update_interval, 0.01, 5.0)
	if not is_finite(delta) or delta <= 0.0:
		return
	_accumulator += delta
	if _accumulator < update_interval:
		return
	_accumulator = 0.0
	if _camera == null or not is_instance_valid(_camera):
		_camera = get_viewport().get_camera_3d()
	if _camera == null:
		return
	var camera_position := _camera.global_position
	if not _is_finite_position(camera_position):
		return
	# Capture only the next candidate; avoid copying or rescanning the full order.
	var original_count := _group_order.size()
	var start_cursor := posmod(_group_cursor, original_count)
	var batch := batch_indices(original_count, start_cursor, max_groups_per_update)
	var next_index := posmod(start_cursor + batch.size(), original_count)
	var next_group_id: StringName = _group_order[next_index] if batch.size() < original_count else &""
	var stale_groups: Array[StringName] = []
	_last_update_processed = 0
	for order_index in batch:
		var group_id := _group_order[order_index]
		if not _groups.has(group_id):
			continue
		var group: Dictionary = _groups[group_id]
		var levels: Array = group["levels"]
		var group_valid := not levels.is_empty()
		for level_value in levels:
			var level_node := level_value as Node3D
			if level_node == null or not is_instance_valid(level_node) or not level_node.is_inside_tree():
				group_valid = false
				break
		if not group_valid:
			stale_groups.append(group_id)
			continue
		var anchor: Node3D = levels[0]
		var distance: float = distance_between(camera_position, anchor.global_position) / maxf(lod_bias, 0.01)
		var distances: Array = group["distances"]
		var current: int = int(group["current"])
		var target := target_level_for_distance(current, distance, distances, levels.size())
		if target != current:
			group["current"] = target
			_groups[group_id] = group
			_apply(group_id, target)
		_last_update_processed += 1
		_total_group_updates += 1
	for stale_group_id in stale_groups:
		unregister_group(stale_group_id)
	_group_cursor = 0
	if not _group_order.is_empty():
		if next_group_id != &"" and _group_indices.has(next_group_id):
			_group_cursor = int(_group_indices[next_group_id])
		else:
			_group_cursor = posmod(start_cursor, _group_order.size())

## Prevents a distance table from selecting a level that the group does not own.
static func max_supported_level(distance_count: int, level_count: int) -> int:
	return maxi(mini(maxi(distance_count, 0), maxi(level_count, 0)) - 1, 0)

## Applies one hysteresis transition while clamping to the group's actual level count.
static func target_level_for_distance(current: int, distance: float, distances: Array, level_count: int) -> int:
	var max_level := max_supported_level(distances.size(), level_count)
	var target := clampi(current, 0, max_level)
	if target < max_level and distance > float(distances[target + 1]) + HYSTERESIS:
		return target + 1
	if target > 0 and distance < float(distances[target]) - HYSTERESIS:
		return target - 1
	return target

## Deterministic bounded round-robin batch selection.
static func batch_indices(total: int, cursor: int, budget: int) -> Array[int]:
	var indices: Array[int] = []
	var count := maxi(total, 0)
	var batch_size := mini(count, maxi(budget, 0))
	if count <= 0 or batch_size <= 0:
		return indices
	var start := posmod(cursor, count)
	for offset in range(batch_size):
		indices.append(posmod(start + offset, count))
	return indices

func _is_finite_position(position: Vector3) -> bool:
	return is_finite(position.x) and is_finite(position.y) and is_finite(position.z)

func get_scheduler_metrics() -> Dictionary:
	return {
		"group_count": _groups.size(),
		"cursor": _group_cursor,
		"per_update_budget": maxi(max_groups_per_update, 0),
		"last_update_processed": _last_update_processed,
		"total_group_updates": _total_group_updates,
	}

func _apply(group_id: StringName, level: int) -> void:
	var group: Dictionary = _groups.get(group_id, {})
	var levels: Array = group.get("levels", [])
	if levels.is_empty():
		return
	var selected_level := clampi(level, 0, levels.size() - 1)
	for index in levels.size():
		var node: Node3D = levels[index]
		if node == null or not is_instance_valid(node):
			continue
		node.visible = index == selected_level
	lod_changed.emit(group_id, selected_level)
