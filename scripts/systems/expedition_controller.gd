class_name SeedriftExpeditionController
extends Node
## Handles the first playable scan → sample loop without owning inventory rules.

signal target_changed(target: Node)
signal progress_changed(progress: float, label: String)
signal field_log_changed(entries: Dictionary)

@export var scan_duration := 1.5
@export var sample_duration := 5.0
@export var target_range := 8.0
@export var target_refresh_interval := 0.08
@export_flags_3d_physics var target_mask := 4
@onready var player: CharacterBody3D = get_parent()
@onready var camera_rig: SeedriftCameraRig = player.get_node("CameraRig") as SeedriftCameraRig
@onready var animation_state: SeedriftPlayerAnimationState = player.get_node("PlayerAnimationState")
@onready var inventory: SeedriftInventory = player.get_node("Inventory")
@onready var splice_manager: SeedriftSpliceManager = player.get_node("SpliceManager")
@onready var first_person_camera: Camera3D = camera_rig.get_node("FirstPerson")
@onready var third_person_camera: Camera3D = camera_rig.get_node("SpringArm3D/ThirdPerson")
var current_target: SeedriftScannable
var _ray_query := PhysicsRayQueryParameters3D.new()
var _exclude: Array[RID] = []
var _fallback_targets: Array[SeedriftScannable] = []
var _fallback_root: Node
var _fallback_cache_built := false
var _target_refresh_time := 0.0
var progress := 0.0
var mode: StringName = &"none"
var field_log: Dictionary = {}

func _ready() -> void:
    call_deferred("_prime_fallback_targets")

func _physics_process(delta: float) -> void:
    var interaction_pressed := Input.is_action_pressed(&"interact")
    if interaction_pressed:
        _target_refresh_time -= delta
        if _target_refresh_time <= 0.0:
            var next_target := _find_target()
            _target_refresh_time = target_refresh_interval
            if next_target != current_target:
                current_target = next_target
                target_changed.emit(current_target)
    else:
        _target_refresh_time = 0.0
    if interaction_pressed and current_target != null:
        if mode == &"none":
            mode = &"scan" if not current_target.scanned else &"sample"
            progress = 0.0
            animation_state.begin_action(mode)
            _emit_event("target_scan_started" if mode == &"scan" else "sample_started", [current_target.discovery_id])
        var action_duration := scan_duration if mode == &"scan" else sample_duration
        if mode == &"scan" and splice_manager.has_equipped(&"lumen_sense"):
            action_duration *= 0.7
        progress += delta / action_duration
        progress_changed.emit(progress, "Scanning" if mode == &"scan" else "Sampling")
        animation_state.set_action_progress(progress)
        if progress >= 1.0:
            _complete_action()
    elif mode != &"none":
        var cancelled_target := current_target.discovery_id if current_target != null else &"unknown_target"
        animation_state.cancel_action()
        if mode == &"sample":
            _emit_event("sample_cancelled", [cancelled_target])
        mode = &"none"
        progress = 0.0
        progress_changed.emit(0.0, "")

func _find_target() -> SeedriftScannable:
    var camera: Camera3D = first_person_camera if camera_rig.mode == &"first_person" else third_person_camera
    var origin := camera.global_position
    var effective_range := target_range
    if splice_manager.has_equipped(&"resonance_map"):
        effective_range = target_range * 1.5
    var end := origin + -camera.global_transform.basis.z * effective_range
    _ray_query.from = origin
    _ray_query.to = end
    _ray_query.collision_mask = target_mask
    if _exclude.is_empty():
        _exclude.append(player.get_rid())
        _ray_query.exclude = _exclude
    var hit := player.get_world_3d().direct_space_state.intersect_ray(_ray_query)
    if hit.is_empty():
        hit = _intersect_aim_assist(camera, origin, end, effective_range)
    if hit.is_empty():
        return _find_nearby_facing_target(camera, origin, effective_range)
    var node: Node = hit.get("collider")
    while node != null:
        if node is SeedriftScannable:
            return node
        node = node.get_parent()
    return null

func _find_nearby_facing_target(camera: Camera3D, origin: Vector3, effective_range: float) -> SeedriftScannable:
    var best: SeedriftScannable = null
    var best_distance := effective_range
    var scene_root: Node = player.get_parent()
    if scene_root == null:
        return null
    if _fallback_root != scene_root:
        _cache_fallback_targets(scene_root)
    for target in _fallback_targets:
        if not is_instance_valid(target):
            continue
        var offset := target.global_position - origin
        var distance := offset.length()
        if distance <= 0.001 or distance > effective_range:
            continue
        var facing := (-camera.global_transform.basis.z).dot(offset.normalized())
        if facing < 0.82 or distance >= best_distance:
            continue
        best = target
        best_distance = distance
    return best

func _prime_fallback_targets() -> void:
    if player != null:
        _cache_fallback_targets(player.get_parent())

func _cache_fallback_targets(scene_root: Node) -> void:
    if scene_root == null:
        return
    _fallback_root = scene_root
    _fallback_targets.clear()
    for node in _collect_scannables(scene_root):
        var target := node as SeedriftScannable
        if target != null:
            _fallback_targets.append(target)
    _fallback_cache_built = true

func _collect_scannables(node: Node) -> Array[Node]:
    var found: Array[Node] = []
    if node is SeedriftScannable:
        found.append(node)
    for child in node.get_children():
        found.append_array(_collect_scannables(child))
    return found

func _intersect_aim_assist(camera: Camera3D, origin: Vector3, end: Vector3, effective_range: float) -> Dictionary:
    var forward := -camera.global_transform.basis.z
    var offsets := [-0.6, 0.6]
    for vertical_offset in offsets:
        var assist_origin: Vector3 = origin + Vector3.UP * float(vertical_offset)
        var assist_end: Vector3 = assist_origin + forward * effective_range
        _ray_query.from = assist_origin
        _ray_query.to = assist_end
        var hit := player.get_world_3d().direct_space_state.intersect_ray(_ray_query)
        if not hit.is_empty():
            return hit
    return {}

func _complete_action() -> void:
    if current_target == null:
        animation_state.cancel_action()
        mode = &"none"
        return
    var target_id := current_target.discovery_id
    if mode == &"scan":
        current_target.scanned = true
        field_log[str(target_id)] = current_target.get_scan_profile()
        _call_game_state("record_discovery", [target_id])
        _emit_event("target_scan_completed", [target_id, 1.0])
        field_log_changed.emit(field_log)
        _notify("Discovered %s" % current_target.display_name)
    else:
        var item_id := current_target.sample_item_id
        var sample_quality := float(current_target.sample_quality)
        if not is_finite(sample_quality):
            sample_quality = 0.7
        sample_quality = clampf(sample_quality, SeedriftInventory.MIN_SAMPLE_QUALITY, SeedriftInventory.MAX_SAMPLE_QUALITY)
        var added := inventory.add_item(item_id, 1, 1.0, 20, sample_quality)
        if added > 0:
            _call_game_state("record_sample", [])
            _emit_event("sample_completed", [target_id, item_id, sample_quality])
            _notify("Collected sample (%d%% quality): %s" % [roundi(sample_quality * 100.0), item_id])
        else:
            _notify("Inventory full or invalid sample quality", &"warning")
    animation_state.complete_action()
    mode = &"none"
    progress = 0.0
    progress_changed.emit(0.0, "")

func _emit_event(signal_name: String, arguments: Array) -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus == null:
        return
    if arguments.size() == 1:
        event_bus.emit_signal(signal_name, arguments[0])
    elif arguments.size() == 2:
        event_bus.emit_signal(signal_name, arguments[0], arguments[1])
    elif arguments.size() == 3:
        event_bus.emit_signal(signal_name, arguments[0], arguments[1], arguments[2])

func _call_game_state(method_name: String, arguments: Array) -> void:
    var game_state := get_node_or_null("/root/GameState")
    if game_state != null:
        game_state.callv(method_name, arguments)

func _notify(message: String, severity: StringName = &"info") -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", message, severity)
