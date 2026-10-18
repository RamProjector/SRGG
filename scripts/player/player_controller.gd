class_name SeedriftPlayer
extends CharacterBody3D
## First playable player controller. Handles movement, stamina, glide weave
## (slow fall when glide_weave splice is equipped and jump is held in air),
## camera toggle, health/fainting, save/load, and beacon respawn.
##
## Audio: the controller never owns an AudioStreamPlayer. It reports gameplay
## state to the AudioDirector (footsteps, jump/land, glide loop, breath) and
## pushes the stamina parameter so the music and mix can react.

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
@export var base_max_stamina := 100.0
@export var stamina_per_core_tier := 15.0
@export var carry_weight_per_tier := 5.0
## Jump buffering window (seconds). Pressing jump just before landing still jumps.
@export var jump_buffer_window := 0.12

@onready var camera_rig: SeedriftCameraRig = $CameraRig
@onready var animation_state: SeedriftPlayerAnimationState = $PlayerAnimationState
@onready var animation_driver: SeedriftPlayerAnimationDriver = $PlayerAnimationDriver
@onready var inventory: SeedriftInventory = $Inventory
@onready var splice_manager: SeedriftSpliceManager = $SpliceManager

var respawn_transform := Transform3D.IDENTITY
var _last_traversal_position := Vector3.ZERO
var _planetary_world: SeedriftPlanetaryWorld
var stamina := 100.0
var max_stamina := 100.0
var _stamina_exhausted := false
var _fainting := false

## --- Audio state ---------------------------------------------------------
var _footstep_accumulator := 0.0
var _glide_voice := -1
var _was_on_floor := true
var _breath_timer := 0.0
var _jump_buffer := 0.0
var _jump_held := false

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
	var ledger := get_node_or_null("/root/ResearchLedger")
	if ledger != null:
		ledger.connect("upgrades_changed", Callable(self, "apply_upgrades"))
	apply_upgrades()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_rig.apply_look(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed(&"toggle_camera"):
		camera_rig.toggle_mode()
		SeedriftAudio.singleton.play_2d(&"UI/Camera_Toggle")
	elif event.is_action_pressed(&"interact"):
		var target := _find_nearby_interactable()
		if target != null:
			target.interact(self)
	elif event.is_action_pressed(&"save_game"):
		_save_game()
	elif event.is_action_pressed(&"load_game"):
		_load_game()

func _physics_process(delta: float) -> void:
	if _fainting:
		return
	_update_jump_buffer(delta)
	_apply_vertical_motion(delta)
	_apply_horizontal_motion(delta)
	_update_stamina(delta)
	var pre_move_vertical := velocity.y
	move_and_slide()
	_handle_fall_recovery()
	_handle_traversal()
	_update_audio(delta, pre_move_vertical)
	animation_state.update_from_player(self, walk_speed, sprint_speed, Input.is_action_pressed(&"sprint"))

func _update_jump_buffer(delta: float) -> void:
	## Edge-detect the jump action so a press is never lost to frame ordering,
	## then let it survive briefly so it also fires on landing (jump buffering).
	var pressed := Input.is_action_pressed(&"jump")
	if pressed and not _jump_held:
		_jump_buffer = jump_buffer_window
	_jump_held = pressed
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)

func _apply_vertical_motion(delta: float) -> void:
	if not is_on_floor():
		var active_gravity := gravity
		# Glide Weave: hold jump in mid-air for a slow, controlled descent.
		if splice_manager.has_equipped(&"glide_weave") and Input.is_action_pressed(&"jump"):
			active_gravity = glide_gravity
			if velocity.y < -glide_max_fall_speed:
				velocity.y = -glide_max_fall_speed
		velocity.y -= active_gravity * delta
	elif _jump_buffer > 0.0:
		velocity.y = jump_velocity
		_jump_buffer = 0.0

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
		stamina = min(stamina + stamina_regen_per_second * delta, max_stamina)
		if _stamina_exhausted and stamina >= min_stamina_to_sprint * 2.0:
			_stamina_exhausted = false

# ---------------------------------------------------------------------------
# Upgrades (Carry Weave / Stamina Core)
# ---------------------------------------------------------------------------

func apply_upgrades() -> void:
	var ledger := get_node_or_null("/root/ResearchLedger")
	if ledger == null:
		return
	var carry_tier := int(ledger.call("splice_tier", &"carry_weave"))
	var stamina_tier := int(ledger.call("splice_tier", &"stamina_core"))
	inventory.set_max_weight(25.0 + carry_tier * carry_weight_per_tier)
	max_stamina = base_max_stamina + stamina_tier * stamina_per_core_tier
	stamina = minf(stamina, max_stamina)

# ---------------------------------------------------------------------------
# Health / fainting (non-lethal pressure)
# ---------------------------------------------------------------------------

func take_damage(amount: float, _source_position := Vector3.ZERO) -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		return
	game_state.call("take_damage", amount)
	SeedriftAudio.singleton.play_2d(&"SFX/Player/Breath_Exhale", 0.8)
	if float(game_state.get("health")) <= 0.0:
		faint("injury")

## Fainting: drop every carried sample, recover at the last beacon, restore health.
func faint(reason := "collapse") -> void:
	if _fainting:
		return
	_fainting = true
	var dropped := _drop_carried_samples()
	global_transform = respawn_transform
	velocity = Vector3.ZERO
	_last_traversal_position = global_position
	stamina = max_stamina
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.call("restore_health")
	SeedriftAudio.singleton.play(&"SFX/Player/Land", global_position, 0.7)
	_notify("You collapsed (%s) — recovered at the beacon, lost %d samples" % [reason, dropped], &"warning")
	_fainting = false

func _drop_carried_samples() -> int:
	var dropped := 0
	for slot in inventory.slots:
		var amount := int(slot.get("amount", 0))
		if amount > 0 and str(slot.get("item_id", "")) != "":
			dropped += amount
			slot["item_id"] = ""
			slot["amount"] = 0
			slot["weight"] = 0.0
			slot["quality"] = 1.0
	if dropped > 0:
		inventory._emit_changed()
	return dropped

# ---------------------------------------------------------------------------
# Audio
# ---------------------------------------------------------------------------

func _update_audio(delta: float, pre_move_vertical: float) -> void:
	var grounded := is_on_floor()
	var planar_speed := Vector2(velocity.x, velocity.z).length()

	# Landing: scale the impact by the fall speed captured before move_and_slide.
	if grounded and not _was_on_floor:
		var impact := clampf(absf(pre_move_vertical) / 12.0, 0.25, 1.0)
		SeedriftAudio.singleton.play(&"SFX/Player/Land", global_position, 1.0, (impact - 0.5) * 6.0)

	# Jump: only when we actually left the ground with upward velocity.
	if not grounded and _was_on_floor and velocity.y > 0.0:
		SeedriftAudio.singleton.play(&"SFX/Player/Jump", global_position)

	# Footsteps: cadence scales with planar speed; surface follows the biome.
	if grounded and planar_speed > 0.6:
		var sprinting := Input.is_action_pressed(&"sprint") and _can_sprint()
		var interval := 0.34 if sprinting else 0.5
		_footstep_accumulator += delta * clampf(planar_speed / walk_speed, 0.5, 2.0)
		if _footstep_accumulator >= interval:
			_footstep_accumulator = 0.0
			SeedriftAudio.singleton.play(_footstep_event(), global_position, randf_range(0.94, 1.06))
	else:
		_footstep_accumulator = 0.0

	# Glide Weave: a single looping air voice while the slow-fall is active.
	var gliding := (not grounded) and splice_manager.has_equipped(&"glide_weave") and Input.is_action_pressed(&"jump")
	if gliding and _glide_voice < 0:
		_glide_voice = SeedriftAudio.singleton.play_loop(&"SFX/Player/Glide_Loop", global_position)
	elif not gliding and _glide_voice >= 0:
		SeedriftAudio.singleton.stop_voice(_glide_voice)
		_glide_voice = -1

	# Stamina drives the music/mix parameter and the exhausted breathing.
	SeedriftAudio.singleton.set_parameter(&"Stamina", stamina / maxf(max_stamina, 1.0))
	SeedriftAudio.singleton.set_parameter(&"Depth", clampf(-global_position.y / 20.0, 0.0, 1.0))
	if stamina < 25.0 and grounded:
		_breath_timer -= delta
		if _breath_timer <= 0.0:
			_breath_timer = 1.6
			SeedriftAudio.singleton.play_2d(&"SFX/Player/Breath_Exhale")

	_was_on_floor = grounded

func _footstep_event() -> StringName:
	var biome: StringName = &"bloomfields"
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		biome = game_state.get("current_biome")
	match biome:
		&"fungal_wetland", &"tidewater_expanse", &"deepsea_shelf":
			return &"SFX/Player/Footstep_Water"
		&"relay_scar", &"crystal_grotto", &"hollowroot_caverns":
			return &"SFX/Player/Footstep_Metal"
		&"saltwind_dunes", &"aurora_tundra", &"twilight_ridge":
			return &"SFX/Player/Footstep_Stone"
		_:
			return &"SFX/Player/Footstep_Grass"

func _handle_fall_recovery() -> void:
	if global_position.y >= -8.0:
		return
	global_transform = respawn_transform
	velocity = Vector3.ZERO
	_last_traversal_position = global_position
	stamina = max(stamina, 60.0)
	SeedriftAudio.singleton.play(&"SFX/Player/Land", global_position, 0.8)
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

func _find_nearby_interactable() -> Node:
	var nearest: Node
	var nearest_distance := 3.5
	for group in ["field_beacons", "relay_obelisks"]:
		for node in get_tree().get_nodes_in_group(group):
			var target := node as Node3D
			if target == null:
				continue
			var distance := global_position.distance_to(target.global_position)
			if distance <= nearest_distance:
				nearest = node
				nearest_distance = distance
	return nearest

func _on_sample_completed(_target_id: StringName, item_id: StringName, _quality: float) -> void:
	splice_manager.process_sample(item_id)

# ---------------------------------------------------------------------------
# Save / load
# ---------------------------------------------------------------------------

func _save_game() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager == null:
		return
	var ledger := get_node_or_null("/root/ResearchLedger")
	var game_state := get_node_or_null("/root/GameState")
	var progression := {
		"discovered": $ExpeditionController.field_log,
		"splices": splice_manager.get_snapshot(),
		"map": game_state.call("get_map_snapshot") if game_state != null else {},
		"stamina": stamina,
		"ledger": ledger.call("get_snapshot") if ledger != null else {},
		"game_state": game_state.call("get_snapshot") if game_state != null else {},
	}
	var weather := get_node_or_null("/root/WeatherController")
	var world := {"weather": weather.call("get_snapshot") if weather != null else {}}
	save_manager.call("save_game", self, inventory, progression, world)
	_notify("Expedition saved")

func _load_game() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager == null:
		return
	var save_data: Dictionary = save_manager.call("load_game")
	if save_data.is_empty():
		_notify("No save found", &"warning")
		return
	_restore_save(save_data)
	_notify("Expedition reloaded")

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
		game_state.call("restore", progression.get("game_state", {}))
		game_state.call("restore_map", progression.get("map", {}))
	var ledger := get_node_or_null("/root/ResearchLedger")
	if ledger != null:
		ledger.call("restore", progression.get("ledger", {}))
	var expedition := get_node_or_null("ExpeditionController")
	if expedition != null:
		expedition.field_log = progression.get("discovered", {})
	var weather := get_node_or_null("/root/WeatherController")
	if weather != null:
		weather.call("restore", save_data.get("world", {}).get("weather", {}))
	apply_upgrades()

func _notify(message: String, severity: StringName = &"info") -> void:
	var event_bus := get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.call("notify", message, severity)
