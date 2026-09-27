class_name SeedriftPlayer
extends CharacterBody3D
## First playable player controller. Handles movement, stamina, glide weave
## (slow fall when glide_weave splice is equipped and jump is held in air),
## camera toggle, save/load, and beacon respawn.

@export var walk_speed := 4.5
@export var sprint_speed := 7.0
@export var acceleration := 18.0
@export var air_acceleration := 7.0
@export var jump_velocity := 5.2
@export var gravity := 14.0
@export var glide_gravity := 3.5
@export var glide_max_fall_speed := 1.6
## Stamina drains per second while sprinting; regen per second otherwise.
@export var stamina_drain_per_second := 22.0
@export var stamina_regen_per_second := 14.0
@export var min_stamina_to_sprint := 12.0
@export var stamina_exhausted_penalty := 0.55 ## Speed multiplier while exhausted.

@onready var camera_rig: SeedriftCameraRig = $CameraRig
@onready var animation_state: SeedriftPlayerAnimationState = $PlayerAnimationState
@onready var animation_driver: SeedriftPlayerAnimationDriver = $PlayerAnimationDriver
@onready var inventory: SeedriftInventory = $Inventory
@onready var splice_manager: SeedriftSpliceManager = $SpliceManager

var respawn_transform := Transform3D.IDENTITY
var _last_traversal_position := Vector3.ZERO
var _planetary_world: SeedriftPlanetaryWorld
var stamina := 100.0
var _stamina_exhausted := false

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
    elif event.is_action_pressed(&"toggle_camera"):
        camera_rig.toggle_mode()
    elif event.is_action_pressed(&"interact"):
        var beacon := _find_nearby_beacon()
        if beacon != null:
            beacon.interact(self)
    elif event.is_action_pressed(&"save_game"):
        var save_manager := get_node_or_null("/root/SaveManager")
        if save_manager != null:
            save_manager.call("save_game", self, inventory, {"discovered": $ExpeditionController.field_log, "splices": splice_manager.get_snapshot(), "map": _get_game_state_snapshot(), "stamina": stamina}, {})
            _notify("Expedition saved")
    elif event.is_action_pressed(&"load_game"):
        var save_manager := get_node_or_null("/root/SaveManager")
        var save_data: Dictionary = save_manager.call("load_game") if save_manager != null else {}
        if not save_data.is_empty():
            _restore_save(save_data)
            _notify("Expedition reloaded")

func _physics_process(delta: float) -> void:
    _apply_vertical_motion(delta)
    _apply_horizontal_motion(delta)
    _update_stamina(delta)
    move_and_slide()
    _handle_fall_recovery()
    _handle_traversal()
    animation_state.update_from_player(self, walk_speed, sprint_speed, Input.is_action_pressed(&"sprint"))

func _apply_vertical_motion(delta: float) -> void:
    if not is_on_floor():
        var active_gravity := gravity
        # Glide Weave: hold jump in mid-air for a slow, controlled descent.
        if splice_manager.has_equipped(&"glide_weave") and Input.is_action_pressed(&"jump"):
            active_gravity = glide_gravity
            if velocity.y < -glide_max_fall_speed:
                velocity.y = -glide_max_fall_speed
        velocity.y -= active_gravity * delta
    elif Input.is_action_just_pressed(&"jump"):
        velocity.y = jump_velocity

func _apply_horizontal_motion(delta: float) -> void:
    var input_vector := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
    var direction := (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
    var sprinting := Input.is_action_pressed(&"sprint") and _can_sprint()
    var target_speed := sprint_speed if sprinting else walk_speed
    if _stamina_exhausted:
        target_speed *= stamina_exhausted_penalty
    var target_velocity := direction * target_speed
    var blend := acceleration if is_on_floor() else air_acceleration
    velocity.x = move_toward(velocity.x, target_velocity.x, blend * delta)
    velocity.z = move_toward(velocity.z, target_velocity.z, blend * delta)

func _can_sprint() -> bool:
    if _stamina_exhausted:
        return false
    return stamina >= min_stamina_to_sprint

func _update_stamina(delta: float) -> void:
    var sprinting := Input.is_action_pressed(&"sprint") and is_on_floor() and velocity.length() > walk_speed * 0.6
    if sprinting:
        stamina = max(stamina - stamina_drain_per_second * delta, 0.0)
        if stamina <= 0.0:
            _stamina_exhausted = true
    else:
        stamina = min(stamina + stamina_regen_per_second * delta, 100.0)
        if _stamina_exhausted and stamina >= min_stamina_to_sprint * 2.0:
            _stamina_exhausted = false

func _handle_fall_recovery() -> void:
    if global_position.y >= -8.0:
        return
    global_transform = respawn_transform
    velocity = Vector3.ZERO
    _last_traversal_position = global_position
    stamina = max(stamina, 60.0)
    _notify("Explorer recovered at the last safe beacon")

func _handle_traversal() -> void:
    var traversal_distance := global_position.distance_to(_last_traversal_position)
    if _planetary_world != null:
        traversal_distance = _planetary_world.wrapped_distance(_last_traversal_position, global_position)
    var game_state := get_node_or_null("/root/GameState")
    if game_state != null:
        game_state.call("record_traversal", traversal_distance)
    _last_traversal_position = global_position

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
        global_position = Vector3(float(origin.get("x", global_position.x)), float(origin.get("y", global_position.y)), float(origin.get("z", global_position.z)))
    inventory.restore(save_data.get("inventory", {}))
    var progression: Dictionary = save_data.get("progression", {})
    splice_manager.restore(progression.get("splices", {}))
    stamina = clamp(float(progression.get("stamina", 100.0)), 0.0, 100.0)
    var game_state := get_node_or_null("/root/GameState")
    if game_state != null:
        game_state.call("restore_map", progression.get("map", {}))

func _get_game_state_snapshot() -> Dictionary:
    var game_state := get_node_or_null("/root/GameState")
    return game_state.call("get_map_snapshot") if game_state != null else {}

func _notify(message: String) -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", message)
