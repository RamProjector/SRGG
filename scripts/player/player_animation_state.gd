class_name SeedriftPlayerAnimationState
extends Node
## One authoritative presentation snapshot consumed by both animation trees.

signal snapshot_changed(snapshot: Dictionary)
signal action_started(action_id: StringName)
signal action_cancelled(action_id: StringName)
signal action_completed(action_id: StringName)

var locomotion: StringName = &"idle"
var move_speed_ratio := 0.0
var move_direction := Vector3.ZERO
var grounded := true
var vertical_speed := 0.0
var is_sprinting := false
var is_airborne := false
var interaction: StringName = &"none"
var interaction_progress := 0.0
var tool_id: StringName = &"scanner"
var splice_state: StringName = &"none"
var health_state: StringName = &"healthy"
var camera_mode: StringName = &"first_person"
var _active_action: StringName = &"none"
var _event_serial := 0
var _last_snapshot := {}

func update_from_player(player: CharacterBody3D, walk_speed: float, sprint_speed: float, sprinting: bool) -> void:
    grounded = player.is_on_floor()
    vertical_speed = player.velocity.y
    is_airborne = not grounded
    is_sprinting = sprinting and grounded
    var planar_velocity := Vector3(player.velocity.x, 0.0, player.velocity.z)
    var planar_speed := planar_velocity.length()
    move_speed_ratio = clamp(planar_speed / max(sprint_speed, 0.01), 0.0, 1.0)
    move_direction = player.global_transform.basis.inverse() * planar_velocity
    if not grounded:
        locomotion = &"airborne_rise" if vertical_speed > 0.05 else &"airborne_fall"
    elif planar_speed < 0.1:
        locomotion = &"idle"
    elif is_sprinting and planar_speed > walk_speed * 0.75:
        locomotion = &"sprint"
    else:
        locomotion = &"walk"
    _emit_snapshot()

func set_camera_mode(mode: StringName) -> void:
    camera_mode = mode
    _emit_snapshot()

func begin_action(action_id: StringName) -> bool:
    if _active_action != &"none":
        return false
    _active_action = action_id
    interaction = action_id
    interaction_progress = 0.0
    _event_serial += 1
    action_started.emit(action_id)
    _emit_snapshot()
    return true

func set_action_progress(progress: float) -> void:
    if _active_action == &"none":
        return
    interaction_progress = clamp(progress, 0.0, 1.0)
    _emit_snapshot()

func cancel_action() -> void:
    if _active_action == &"none":
        return
    var action_id := _active_action
    _active_action = &"none"
    interaction = &"none"
    interaction_progress = 0.0
    action_cancelled.emit(action_id)
    _emit_snapshot()

func complete_action() -> void:
    if _active_action == &"none":
        return
    var action_id := _active_action
    _active_action = &"none"
    interaction = &"none"
    interaction_progress = 1.0
    action_completed.emit(action_id)
    _emit_snapshot()
    interaction_progress = 0.0

func get_snapshot() -> Dictionary:
    if _last_snapshot.is_empty():
        _last_snapshot = {
        "locomotion": locomotion,
        "move_speed_ratio": move_speed_ratio,
        "move_direction": move_direction,
        "grounded": grounded,
        "vertical_speed": vertical_speed,
        "is_sprinting": is_sprinting,
        "is_airborne": is_airborne,
        "interaction": interaction,
        "interaction_progress": interaction_progress,
        "tool_id": tool_id,
        "splice_state": splice_state,
        "health_state": health_state,
        "camera_mode": camera_mode,
        "event_serial": _event_serial,
        }
    return _last_snapshot

func _emit_snapshot() -> void:
    if not _snapshot_values_changed():
        return
    _last_snapshot = {
        "locomotion": locomotion,
        "move_speed_ratio": move_speed_ratio,
        "move_direction": move_direction,
        "grounded": grounded,
        "vertical_speed": vertical_speed,
        "is_sprinting": is_sprinting,
        "is_airborne": is_airborne,
        "interaction": interaction,
        "interaction_progress": interaction_progress,
        "tool_id": tool_id,
        "splice_state": splice_state,
        "health_state": health_state,
        "camera_mode": camera_mode,
        "event_serial": _event_serial,
    }
    snapshot_changed.emit(_last_snapshot)

func _snapshot_values_changed() -> bool:
    if _last_snapshot.is_empty():
        return true
    return _last_snapshot["locomotion"] != locomotion \
        or _last_snapshot["move_speed_ratio"] != move_speed_ratio \
        or _last_snapshot["move_direction"] != move_direction \
        or _last_snapshot["grounded"] != grounded \
        or _last_snapshot["vertical_speed"] != vertical_speed \
        or _last_snapshot["is_sprinting"] != is_sprinting \
        or _last_snapshot["is_airborne"] != is_airborne \
        or _last_snapshot["interaction"] != interaction \
        or _last_snapshot["interaction_progress"] != interaction_progress \
        or _last_snapshot["tool_id"] != tool_id \
        or _last_snapshot["splice_state"] != splice_state \
        or _last_snapshot["health_state"] != health_state \
        or _last_snapshot["camera_mode"] != camera_mode \
        or _last_snapshot["event_serial"] != _event_serial
