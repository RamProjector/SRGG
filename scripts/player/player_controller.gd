class_name SeedriftPlayer
extends CharacterBody3D

const PhysicalMaterials := preload("res://scripts/world/physical_material_library.gd")
## First playable player controller for the camera obstacle-course milestone.

@export var walk_speed := 4.5
@export var sprint_speed := 7.0
@export var acceleration := 18.0
@export var air_acceleration := 7.0
@export var jump_velocity := 5.2
@export var gravity := 14.0

@onready var camera_rig: SeedriftCameraRig = $CameraRig
@onready var animation_state: SeedriftPlayerAnimationState = $PlayerAnimationState
@onready var animation_driver: SeedriftPlayerAnimationDriver = $PlayerAnimationDriver
@onready var inventory: SeedriftInventory = $Inventory
@onready var splice_manager: SeedriftSpliceManager = $SpliceManager
var respawn_transform := Transform3D.IDENTITY
var _last_traversal_position := Vector3.ZERO
var _planetary_world: SeedriftPlanetaryWorld
var _jump_was_down := false
var _footstep_timer := 0.0
var _surface_refresh_timer := 0.0
var _surface_material_id: StringName = &"dry_soil"
var _atmosphere_refresh_timer := 0.0
var _last_atmosphere_hazard := -1
@export_range(30.0, 600.0, 5.0) var oxygen_canister_duration_seconds := 120.0
@export_range(8.0, 20.0, 0.5) var oxygen_partial_pressure_threshold_kpa := 16.0
var _oxygen_reserve_seconds := 0.0
var _last_oxygen_partial_pressure_kpa := 21.2
var _hypoxia_warning_stage := 0
var _faint_in_progress := false
const FAINT_LOSS_ITEMS: Array[StringName] = [&"organic_unit", &"lumen_dust", &"spore_cluster", &"signal_shard"]

func _ready() -> void:
    add_to_group("player")
    respawn_transform = global_transform
    _last_traversal_position = global_position
    _planetary_world = get_parent() as SeedriftPlanetaryWorld
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    animation_driver.bind_state(animation_state)
    camera_rig.camera_mode_changed.connect(animation_driver.apply_camera_mode)
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.connect("sample_completed", Callable(self, "_on_sample_completed"))

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        camera_rig.apply_look(event.relative)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event.is_action_pressed(&"save_game"):
        var save_manager := get_node_or_null("/root/SaveManager")
        if save_manager != null:
            save_manager.call("save_game", self, inventory, {"discovered": $ExpeditionController.field_log, "splices": splice_manager.get_snapshot(), "map": _get_game_state_snapshot()}, {})
        _notify("Expedition saved")
    elif event.is_action_pressed(&"load_game"):
        var save_manager := get_node_or_null("/root/SaveManager")
        var save_data: Dictionary = save_manager.call("load_game") if save_manager != null else {}
        if not save_data.is_empty():
            _restore_save(save_data)
            _notify("Expedition reloaded")

func _physics_process(delta: float) -> void:
    _refresh_surface_material(delta)
    _refresh_atmosphere_exposure(delta)
    _update_oxygen_supply(delta)
    var jump_down := Input.is_action_pressed(&"jump")
    var jump_pressed := Input.is_action_just_pressed(&"jump") or (jump_down and not _jump_was_down)
    _jump_was_down = jump_down
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif jump_pressed:
        velocity.y = jump_velocity

    var input_vector := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
    var direction := (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
    var surface_profile := PhysicalMaterials.get_profile(_surface_material_id)
    var traction := clampf(float(surface_profile.get("friction", 0.75)), 0.15, 1.0)
    var target_speed := sprint_speed if Input.is_action_pressed(&"sprint") else walk_speed
    # Low oxygen partial pressure has an immediate exertion penalty when no
    # functioning canister supply is active; the hazard field remains the
    # longer-term collapse mechanism.
    target_speed *= _get_hypoxia_mobility_factor()
    if is_on_floor():
        target_speed *= lerpf(0.72, 1.0, traction)
    var target_velocity := direction * target_speed
    var blend := acceleration if is_on_floor() else air_acceleration
    if is_on_floor():
        blend *= lerpf(0.55, 1.0, traction)
    velocity.x = move_toward(velocity.x, target_velocity.x, blend * delta)
    velocity.z = move_toward(velocity.z, target_velocity.z, blend * delta)
    var was_on_floor := is_on_floor()
    var landing_impact_speed := absf(velocity.y)
    move_and_slide()
    if not was_on_floor and is_on_floor() and landing_impact_speed > 2.2:
        _surface_refresh_timer = 0.0
        _refresh_surface_material(0.0)
        var acoustic_field := get_tree().get_first_node_in_group("creature_simulation_manager")
        if acoustic_field != null and acoustic_field.has_method("emit_sound_event"):
            var impact_strength := clampf(landing_impact_speed / 12.0, 0.0, 1.0)
            acoustic_field.call("emit_sound_event", global_position, 42.0, impact_strength, &"impact")
        var audio_director := get_node_or_null("/root/AudioDirector")
        if audio_director != null and audio_director.has_method("play_material_impact"):
            audio_director.call("play_material_impact", _surface_material_id, global_position, landing_impact_speed)
    if global_position.y < -8.0:
        global_transform = respawn_transform
        velocity = Vector3.ZERO
        _last_traversal_position = global_position
        _notify("Explorer recovered at the last safe beacon")
        return
    var traversal_distance := global_position.distance_to(_last_traversal_position)
    if _planetary_world != null:
        traversal_distance = _planetary_world.wrapped_distance(_last_traversal_position, global_position)
    var game_state := get_node_or_null("/root/GameState")
    if game_state != null:
        game_state.call("record_traversal", traversal_distance)
    _last_traversal_position = global_position
    animation_state.update_from_player(self, walk_speed, sprint_speed, Input.is_action_pressed(&"sprint"))
    _update_footsteps(delta)

    if Input.is_action_just_pressed(&"toggle_camera"):
        camera_rig.toggle_mode()
    if Input.is_action_just_pressed(&"interact"):
        var beacon := _find_nearby_beacon()
        if beacon != null:
            beacon.interact(self)

func _refresh_atmosphere_exposure(delta: float) -> void:
    _atmosphere_refresh_timer -= delta
    if _atmosphere_refresh_timer > 0.0:
        return
    _atmosphere_refresh_timer = 1.0
    var atmosphere := get_node_or_null("/root/AtmosphereController")
    if atmosphere == null or not atmosphere.has_method("sample_at"):
        return
    var sample: Dictionary = atmosphere.call("sample_at", global_position)
    var hazard := int(sample.get("hazard_level", 0))
    _last_oxygen_partial_pressure_kpa = float(sample.get("oxygen_partial_pressure_kpa", 21.2))
    if hazard == _last_atmosphere_hazard:
        return
    var previous_hazard := _last_atmosphere_hazard
    _last_atmosphere_hazard = hazard
    if hazard > 0:
        var oxygen := float(sample.get("oxygen_fraction", 0.0)) * 100.0
        var toxicity := float(sample.get("toxicity_index", 0.0))
        _notify("Atmosphere warning: O2 %.1f%%  •  toxicity %.3f" % [oxygen, toxicity])
    elif previous_hazard > 0:
        _notify("Atmosphere is breathable again")


func _update_oxygen_supply(delta: float) -> void:
    var hypoxic := _last_oxygen_partial_pressure_kpa < oxygen_partial_pressure_threshold_kpa
    if not hypoxic:
        _oxygen_reserve_seconds = minf(_oxygen_reserve_seconds, oxygen_canister_duration_seconds)
        return
    if _oxygen_reserve_seconds <= 0.0 and inventory != null and inventory.count(&"oxygen_canister") > 0:
        if inventory.remove_item(&"oxygen_canister", 1):
            _oxygen_reserve_seconds = oxygen_canister_duration_seconds
            _notify("Oxygen canister engaged")
    if _oxygen_reserve_seconds > 0.0:
        _oxygen_reserve_seconds = maxf(_oxygen_reserve_seconds - maxf(delta, 0.0), 0.0)
        if _oxygen_reserve_seconds <= 0.0:
            _notify("Oxygen supply depleted")

func _get_hypoxia_mobility_factor() -> float:
    if _last_oxygen_partial_pressure_kpa >= oxygen_partial_pressure_threshold_kpa or has_active_oxygen_supply():
        return 1.0
    if _last_oxygen_partial_pressure_kpa < 10.0:
        return 0.52
    return 0.78

## Called by the shared hazard field when accumulated exposure reaches collapse.
## The player returns to the last registered beacon and loses biological/
## geological samples, but keeps emergency oxygen supplies and progression.
func faint(reason: String = "environmental exposure") -> void:
    if _faint_in_progress:
        return
    _faint_in_progress = true
    var lost_items := 0
    if inventory != null:
        for item_id in FAINT_LOSS_ITEMS:
            var amount := inventory.count(item_id)
            if amount > 0 and inventory.remove_item(item_id, amount):
                lost_items += amount
    global_transform = respawn_transform
    global_position += Vector3.UP * 0.65
    velocity = Vector3.ZERO
    _last_traversal_position = global_position
    _oxygen_reserve_seconds = 0.0
    _atmosphere_refresh_timer = 0.0
    _last_atmosphere_hazard = -1
    # Re-sample the actual recovery location instead of assuming the beacon
    # atmosphere is safe; an exposed beacon must not grant a false air reset.
    _refresh_atmosphere_exposure(0.0)
    _notify("Explorer recovered at beacon • %d samples lost • %s" % [lost_items, reason])
    _faint_in_progress = false

func has_active_oxygen_supply() -> bool:
    return _last_oxygen_partial_pressure_kpa < oxygen_partial_pressure_threshold_kpa and _oxygen_reserve_seconds > 0.0

func get_survival_snapshot() -> Dictionary:
    return {
        "oxygen_reserve_seconds": _oxygen_reserve_seconds,
        "oxygen_partial_pressure_kpa": _last_oxygen_partial_pressure_kpa
    }

func restore_survival_snapshot(snapshot: Dictionary) -> void:
    _oxygen_reserve_seconds = clampf(_finite_or_default(snapshot.get("oxygen_reserve_seconds", 0.0), 0.0), 0.0, oxygen_canister_duration_seconds)
    _last_oxygen_partial_pressure_kpa = clampf(_finite_or_default(snapshot.get("oxygen_partial_pressure_kpa", 21.2), 21.2), 0.0, 120.0)

func _refresh_surface_material(delta: float) -> void:
    _surface_refresh_timer -= delta
    if _surface_refresh_timer > 0.0:
        return
    _surface_refresh_timer = 0.25
    if _planetary_world == null:
        _surface_material_id = &"dry_soil"
        return
    if _planetary_world.has_method("get_surface_material_at"):
        _surface_material_id = StringName(_planetary_world.call("get_surface_material_at", global_position))
    else:
        var surface_sample: Dictionary = _planetary_world.sample_biome(global_position)
        var terrain_sample: Dictionary = surface_sample.get("terrain", {})
        _surface_material_id = StringName(terrain_sample.get("surface_material", &"dry_soil"))

func _update_footsteps(delta: float) -> void:
    if not is_on_floor():
        _footstep_timer = minf(_footstep_timer, 0.12)
        return
    var horizontal_speed := Vector2(velocity.x, velocity.z).length()
    if horizontal_speed < 0.75:
        _footstep_timer = minf(_footstep_timer, 0.12)
        return
    var sprinting := Input.is_action_pressed(&"sprint")
    var step_interval := 0.36 if sprinting else 0.52
    _footstep_timer -= delta
    if _footstep_timer > 0.0:
        return
    _footstep_timer = step_interval
    var intensity := clampf(horizontal_speed / maxf(sprint_speed, 0.01), 0.55, 1.0)
    var acoustic_field := get_tree().get_first_node_in_group("creature_simulation_manager")
    if acoustic_field != null and acoustic_field.has_method("emit_sound_event"):
        var noise_radius := 34.0 if sprinting else 22.0
        var noise_strength := intensity * (1.0 if sprinting else 0.68)
        acoustic_field.call("emit_sound_event", global_position, noise_radius, noise_strength, &"movement")
    var audio_director := get_node_or_null("/root/AudioDirector")
    if audio_director == null:
        return
    if _surface_material_id == &"water" and audio_director.has_method("play_fluid_splash"):
        audio_director.call("play_fluid_splash", global_position, intensity)
    elif audio_director.has_method("play_material_footstep"):
        audio_director.call("play_material_footstep", _surface_material_id, global_position, intensity)

func set_respawn_beacon(beacon_transform: Transform3D) -> void:
    respawn_transform = beacon_transform

func get_planetary_coordinates() -> Vector2:
    if _planetary_world != null:
        return _planetary_world.world_to_planetary(global_position)
    return Vector2.ZERO

func _find_nearby_beacon() -> SeedriftBeacon:
    var nearest: SeedriftBeacon
    var nearest_distance := 3.0
    for node in get_tree().get_nodes_in_group("field_beacons"):
        var beacon := node as SeedriftBeacon
        if beacon == null:
            continue
        var distance := global_position.distance_to(beacon.global_position)
        if distance <= nearest_distance:
            nearest = beacon
            nearest_distance = distance
    return nearest

func _on_sample_completed(_target_id: StringName, item_id: StringName, _quality: float) -> void:
    splice_manager.process_sample(item_id)

func _restore_save(save_data: Dictionary) -> void:
    var player_data: Dictionary = save_data.get("player", {})
    var origin: Dictionary = player_data.get("transform", {}).get("origin", {})
    if not origin.is_empty():
        var restored_position := Vector3(
            _finite_or_default(origin.get("x", global_position.x), global_position.x),
            _finite_or_default(origin.get("y", global_position.y), global_position.y),
            _finite_or_default(origin.get("z", global_position.z), global_position.z)
        )
        global_position = restored_position
        velocity = Vector3.ZERO
        _last_traversal_position = restored_position
    inventory.restore(save_data.get("inventory", {}))
    restore_survival_snapshot(player_data.get("survival", {}))
    var progression: Dictionary = save_data.get("progression", {})
    splice_manager.restore(progression.get("splices", {}))
    var game_state := get_node_or_null("/root/GameState")
    if game_state != null:
        game_state.call("restore_map", progression.get("map", {}))

func _get_game_state_snapshot() -> Dictionary:
    var game_state := get_node_or_null("/root/GameState")
    return game_state.call("get_map_snapshot") if game_state != null else {}

func _finite_or_default(value: Variant, fallback: float) -> float:
    var parsed := float(value)
    return parsed if is_finite(parsed) else fallback

func _notify(message: String) -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", message)
