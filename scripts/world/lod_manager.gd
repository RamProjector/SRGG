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
	if _world == null or not is_instance_valid(_world):
		_world = _resolve_world()
	if _world != null and _world.has_method("wrapped_distance"):
		return float(_world.call("wrapped_distance", from_position, to_position))
	return from_position.distance_to(to_position)

## Registers a LOD group. `levels` must be ordered LOD0 (highest) .. LODn.
func register_group(group_id: StringName, levels: Array[Node3D], distances: Array = []) -> void:
	if levels.is_empty():
		return
	var resolved: Array[float] = []
	var source: Array = distances if not distances.is_empty() else DEFAULT_DISTANCES
	for value in source:
		resolved.append(float(value))
	if not _groups.has(group_id):
		_group_order.append(group_id)
	_groups[group_id] = {"levels": levels, "distances": resolved, "current": 0}
	_apply(group_id, 0)

func unregister_group(group_id: StringName) -> void:
	if not _groups.has(group_id):
		return
	_groups.erase(group_id)
	var removed_index := _group_order.find(group_id)
	if removed_index >= 0:
		_group_order.remove_at(removed_index)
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
	_accumulator += delta
	if _accumulator < update_interval:
		return
	_accumulator = 0.0
	if _camera == null or not is_instance_valid(_camera):
		_camera = get_viewport().get_camera_3d()
	if _camera == null:
		return
	var camera_position := _camera.global_position
	var batch := batch_indices(_group_order.size(), _group_cursor, max_groups_per_update)
	_last_update_processed = 0
	for order_index in batch:
		var group_id := _group_order[order_index]
		if not _groups.has(group_id):
			continue
		var group: Dictionary = _groups[group_id]
		var levels: Array = group["levels"]
		if levels.is_empty() or not is_instance_valid(levels[0]):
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
	if not _group_order.is_empty():
		_group_cursor = posmod(_group_cursor + batch.size(), _group_order.size())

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
	for index in levels.size():
		var node: Node3D = levels[index]
		if is_instance_valid(node):
			node.visible = index == level
	lod_changed.emit(group_id, level)
