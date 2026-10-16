class_name SeedriftExpeditionController
extends Node
## Handles the scan → sample loop. Scan quality is based on distance
## (farther is harder but more rewarding) and target state (fleeing reduces quality).
##
## Scans pay Research Data immediately (economy faucet S1); samples are carried
## and only convert to RD when analyzed at a beacon (the sink that closes the
## loop). Harvestable resource nodes deplete and regrow.

signal target_changed(target: Node)
signal progress_changed(progress: float, label: String)
signal field_log_changed(entries: Dictionary)
signal scan_completed_with_quality(target_id: StringName, quality: float, xp: int)

@export var scan_duration := 1.5
@export var sample_duration := 5.0
## Reach of the crosshair scan ray. Must stay inside the beacon radius (3.5 m)
## so every scannable the player can walk up to is also resolvable by the reticle.
@export var target_range := 3.0
@export_flags_3d_physics var target_mask := 1 | 4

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
var progress := 0.0
var mode: StringName = &"none"
var field_log: Dictionary = {}
var xp := 0

func _physics_process(delta: float) -> void:
    var next_target := _find_target()
    if next_target != current_target:
        current_target = next_target
        target_changed.emit(current_target)
    if Input.is_action_pressed(&"interact") and current_target != null:
        if mode == &"none":
            mode = &"scan" if not current_target.scanned else &"sample"
            progress = 0.0
            animation_state.begin_action(mode)
            _emit_event("target_scan_started" if mode == &"scan" else "sample_started", [current_target.discovery_id])
        var action_duration := scan_duration if mode == &"scan" else sample_duration
        if mode == &"scan" and splice_manager.has_equipped(&"lumen_sense"):
            action_duration *= 0.7
        # Sprinting during an action slows progress (harder to hold steady).
        if Input.is_action_pressed(&"sprint"):
            action_duration *= 1.25
        progress += delta / action_duration
        progress_changed.emit(progress, "Scanning" if mode == &"scan" else "Sampling")
        animation_state.set_action_progress(progress)
        # Audio: a held scan/sample ramps musical tension with progress.
        SeedriftAudio.singleton.set_parameter(&"Tension", 0.3 + progress * 0.45)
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
        SeedriftAudio.singleton.set_parameter(&"Tension", 0.15)

func _find_target() -> SeedriftScannable:
    var camera: Camera3D = first_person_camera if camera_rig.mode == &"first_person" else third_person_camera
    var origin := camera.global_position
    var forward := -camera.global_transform.basis.z
    var effective_range := target_range
    if splice_manager.has_equipped(&"resonance_map"):
        effective_range = target_range * 1.5
    _ray_query.from = origin
    _ray_query.to = origin + forward * effective_range
    _ray_query.collision_mask = target_mask
    if _exclude.is_empty():
        _exclude.append(player.get_rid())
        _ray_query.exclude = _exclude
    var hit := player.get_world_3d().direct_space_state.intersect_ray(_ray_query)
    if not hit.is_empty():
        var node: Node = hit.get("collider")
        while node != null:
            if node is SeedriftScannable:
                return node
            node = node.get_parent()
    # Aim assist: the reticle sits above the hunter's eyeline, so a strict ray
    # misses low-slung targets even when they are dead centre on screen. Fall
    # back to the nearest scannable inside a narrow cone of the reticle, which
    # keeps scanning precise at range but never unacquirable up close.
    var cone_dot := 0.86
    var best: SeedriftScannable = null
    var best_distance := effective_range
    for candidate in get_tree().get_nodes_in_group("scannables"):
        var scannable := candidate as SeedriftScannable
        if scannable == null:
            continue
        var to_target := scannable.global_position - origin
        var distance := to_target.length()
        if distance > effective_range or distance <= 0.0:
            continue
        if forward.dot(to_target / distance) < cone_dot:
            continue
        if best == null or distance < best_distance:
            best = scannable
            best_distance = distance
    return best

func get_scan_quality(target: SeedriftScannable) -> float:
    ## Farther scans are harder but reward more XP; fleeing creatures are lower quality.
    var distance: float = player.global_position.distance_to(target.global_position)
    var distance_factor: float = clamp(distance / target_range, 0.2, 1.0)
    var state_penalty: float = 0.35 if _is_target_fleeing(target) else 0.0
    return clamp(distance_factor - state_penalty, 0.15, 1.0)

func get_scan_xp(quality: float) -> int:
    return int(round(quality * 25.0))

func _is_target_fleeing(target: SeedriftScannable) -> bool:
    if target == null:
        return false
    var parent_node: Node = target.get_parent()
    var as_grazer: SeedriftGrazer = parent_node as SeedriftGrazer
    if as_grazer != null:
        return as_grazer.state == &"flee"
    var as_predator: SeedriftPredator = parent_node as SeedriftPredator
    if as_predator != null:
        return as_predator.state == &"hunt" or as_predator.state == &"attack"
    return false

func _complete_action() -> void:
    if current_target == null:
        animation_state.cancel_action()
        mode = &"none"
        return
    var target_id := current_target.discovery_id
    if mode == &"scan":
        var first_scan := not current_target.scanned
        current_target.scanned = true
        var quality := get_scan_quality(current_target)
        var earned_xp := get_scan_xp(quality)
        xp += earned_xp
        var game_state_node := get_node_or_null("/root/GameState")
        if game_state_node != null:
            game_state_node.call("add_xp", earned_xp)
        field_log[str(target_id)] = current_target.get_scan_profile()
        field_log[str(target_id)]["scan_quality"] = quality
        _call_game_state("record_discovery", [target_id])
        _emit_event("target_scan_completed", [target_id, quality])
        scan_completed_with_quality.emit(target_id, quality, earned_xp)
        field_log_changed.emit(field_log)
        # Economy faucet S1: scanning pays Research Data immediately.
        var rd := _award_scan_rd(quality, first_scan)
        # Audio: a completed discovery opens the brighter music section.
        SeedriftAudio.singleton.set_music_section(&"discovery")
        _notify("Discovered %s  •  quality %d%%  •  +%d RD" % [current_target.display_name, int(round(quality * 100.0)), rd])
    else:
        var item_id := current_target.sample_item_id
        var quality := current_target.sample_quality
        var added := inventory.add_item(item_id, 1, 1.0, 20, quality)
        if added > 0:
            _emit_event("sample_completed", [target_id, item_id, quality])
            _notify("Collected sample: %s  •  quality %d%%" % [String(item_id).replace("_", " ").capitalize(), int(round(quality * 100.0))])
            var node := current_target as SeedriftResourceNode
            if node != null:
                node.on_sampled()
        else:
            _notify("Inventory full or too heavy", &"warning")
    animation_state.complete_action()
    mode = &"none"
    progress = 0.0
    progress_changed.emit(0.0, "")

func _award_scan_rd(quality: float, first_scan: bool) -> int:
    var ledger := get_node_or_null("/root/ResearchLedger")
    if ledger == null:
        return 0
    var tier := 1
    var ecosystem := get_node_or_null("/root/Ecosystem")
    if ecosystem != null and ecosystem.has_method("tier_at"):
        tier = int(ecosystem.call("tier_at", current_target.global_position))
    var rd := int(ledger.call("scan_payout", quality, tier, first_scan))
    ledger.call("add_rd", rd, "scan")
    return rd

func get_field_log_snapshot() -> Dictionary:
    return field_log.duplicate(true)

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
