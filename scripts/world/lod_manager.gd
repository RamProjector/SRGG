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
## Global bias: >1 keeps higher detail further out, <1 drops detail sooner.
@export_range(0.25, 3.0, 0.05) var lod_bias := 1.0

var _groups: Dictionary = {}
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
	_groups[group_id] = {"levels": levels, "distances": resolved, "current": 0}
	_apply(group_id, 0)

func unregister_group(group_id: StringName) -> void:
	_groups.erase(group_id)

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
	for group_id in _groups.keys():
		var group: Dictionary = _groups[group_id]
		var levels: Array = group["levels"]
		if levels.is_empty() or not is_instance_valid(levels[0]):
			continue
		var anchor: Node3D = levels[0]
		var distance: float = distance_between(camera_position, anchor.global_position) / maxf(lod_bias, 0.01)
		var distances: Array = group["distances"]
		var current: int = int(group["current"])
		var target := current
		# Downgrade only past threshold + hysteresis; upgrade immediately.
		if current < distances.size() - 1 and distance > float(distances[current + 1]) + HYSTERESIS:
			target = current + 1
		elif current > 0 and distance < float(distances[current]) - HYSTERESIS:
			target = current - 1
		if target != current:
			group["current"] = target
			_groups[group_id] = group
			_apply(group_id, target)

func _apply(group_id: StringName, level: int) -> void:
	var group: Dictionary = _groups.get(group_id, {})
	var levels: Array = group.get("levels", [])
	for index in levels.size():
		var node: Node3D = levels[index]
		if is_instance_valid(node):
			node.visible = index == level
	lod_changed.emit(group_id, level)
