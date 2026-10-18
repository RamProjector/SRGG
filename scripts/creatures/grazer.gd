class_name SeedriftGrazer
extends CharacterBody3D
## Bloomfields grazer with a proper forage/alert/flee state machine.
## Movement noise from the player (sprint > walk) affects the alert range.
##
## Audio: the grazer emits a spatial call while foraging, an alert bark on
## entering the alert state, and a flee thump when it bolts. It also pushes the
## Tension parameter so the adaptive music reacts to nearby creature activity.

@export var discovery_id: StringName = &"bloomfields_grazer"
@export var display_name := "Bloomfields grazer"
@export var walk_speed := 1.2
@export var flee_speed := 4.2
@export var alert_range := 6.0
@export var flee_range := 3.0
## Base noise radius. Sprinting players generate more noise, extending alert range.
@export var base_noise_radius := 2.0

var state: StringName = &"forage"
var home_position := Vector3.ZERO
var target_position := Vector3.ZERO
var _state_time := 0.0
var _player: Node3D
## Rolling sample of the player's recent speed so we can estimate their noise.
var _player_speed_avg := 0.0
var _player_last_position := Vector3.ZERO
var _call_timer := 0.0

func _ready() -> void:
	home_position = global_position
	target_position = home_position
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_player_last_position = global_position
	add_to_group("creatures")

func _physics_process(delta: float) -> void:
	_state_time += delta
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			_idle(delta)
			return
	_update_player_speed_sample(delta)
	var distance := global_position.distance_to(_player.global_position)
	var effective_alert := get_effective_alert_range()
	# State transitions (alert is reachable from forage; flee overrides all).
	if distance < flee_range:
		_enter(&"flee")
	elif state == &"flee":
		if distance > effective_alert * 1.5:
			_enter(&"forage")
	elif distance < effective_alert and state == &"forage":
		_enter(&"alert")
	elif state == &"alert":
		if _state_time > 2.5 and distance >= effective_alert * 0.8:
			_enter(&"forage")

	match state:
		&"flee":
			_flee(delta)
		&"forage":
			_forage(delta)
		&"alert":
			_alert(delta)
	_update_audio(delta, distance)

func _enter(next: StringName) -> void:
	if state == next:
		return
	state = next
	_state_time = 0.0
	if next == &"forage":
		target_position = home_position + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4))
	elif next == &"alert":
		SeedriftAudio.singleton.play(&"SFX/Creature/Grazer_Alert", global_position)
	elif next == &"flee":
		SeedriftAudio.singleton.play(&"SFX/Creature/Grazer_Flee", global_position)

func get_effective_alert_range() -> float:
	## Sprinting players (fast) are detectable from farther away.
	# _player_speed_avg is a normalized 0..1 scale where 1 ≈ sprinting.
	var speed_ratio: float = clamp(_player_speed_avg / 7.0, 0.0, 1.0)
	var noise_radius: float = base_noise_radius * (0.4 + 0.6 * speed_ratio)
	return alert_range + noise_radius

func _update_player_speed_sample(delta: float) -> void:
	if _player == null:
		return
	var moved: float = _player.global_position.distance_to(_player_last_position)
	_player_last_position = _player.global_position
	var instantaneous: float = moved / max(delta, 0.001)
	_player_speed_avg = lerp(_player_speed_avg, instantaneous, 0.1)

func _idle(delta: float) -> void:
	velocity = velocity.move_toward(Vector3.ZERO, 8.0 * delta)
	move_and_slide()

func _flee(delta: float) -> void:
	if _player == null:
		return
	target_position = global_position + (global_position - _player.global_position).normalized() * 5.0
	_move_toward_target(flee_speed, delta)

func _forage(delta: float) -> void:
	_move_toward_target(walk_speed, delta)
	if global_position.distance_to(target_position) < 0.5 or _state_time > 5.0:
		target_position = home_position + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4))
		_state_time = 0.0

func _alert(delta: float) -> void:
	# Grazer stops moving and looks toward the player — vulnerable to scanning.
	velocity = velocity.move_toward(Vector3.ZERO, 8.0 * delta)
	move_and_slide()
	if _player != null:
		var toward_player := (_player.global_position - global_position)
		if toward_player.length() > 0.1:
			look_at(global_position + Vector3(toward_player.x, 0, toward_player.z).normalized(), Vector3.UP)

func deter() -> void:
	_enter(&"flee")
	_state_time = 0.0

func _move_toward_target(speed: float, delta: float) -> void:
	var direction := global_position.direction_to(target_position)
	velocity.x = move_toward(velocity.x, direction.x * speed, 5.0 * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, 5.0 * delta)
	if direction.length() > 0.1:
		look_at(global_position + Vector3(direction.x, 0, direction.z), Vector3.UP)
	move_and_slide()

# ---------------------------------------------------------------------------
# Audio
# ---------------------------------------------------------------------------

func _update_audio(delta: float, distance: float) -> void:
	# Occasional foraging call, only when the player is close enough to hear it.
	if state == &"forage":
		_call_timer -= delta
		if _call_timer <= 0.0:
			_call_timer = randf_range(4.0, 9.0)
			if distance < 24.0:
				SeedriftAudio.singleton.play(&"SFX/Creature/Grazer_Call", global_position, randf_range(0.9, 1.1))
	# Nearby creature activity raises the aggregated threat; fleeing raises it
	# most. GameState decays it, and the AudioDirector reads it as Tension.
	var proximity := clampf(1.0 - distance / 18.0, 0.0, 1.0)
	var state_weight := 0.0
	match state:
		&"alert":
			state_weight = 0.5
		&"flee":
			state_weight = 0.85
		_:
			state_weight = 0.15
	var threat := proximity * state_weight
	if threat > 0.05:
		var game_state := get_node_or_null("/root/GameState")
		if game_state != null:
			game_state.call("report_threat", threat, 2.5 if state == &"flee" else 1.5)
