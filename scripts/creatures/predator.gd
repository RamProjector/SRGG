class_name SeedriftPredator
extends CharacterBody3D

func get_persistence_state() -> Dictionary:
	return {
		"state": String(state),
		"state_time": _state_time,
		"prey_attack_timer": _prey_attack_timer,
		"scavenge_timer": _scavenge_timer,
		"energy": energy,
		"health": health,
		"age_seconds": age_seconds,
		"genome": get_genome(),
		"reproduction_cooldown": reproduction_cooldown,
		"attack_timer": _attack_timer,
		"growl_timer": _growl_timer,
		"player_speed_avg": _player_speed_avg,
		"home_position": [home_position.x, home_position.y, home_position.z],
		"target_position": [target_position.x, target_position.y, target_position.z],
		"velocity": [velocity.x, velocity.y, velocity.z],
		"last_known_player": [_last_known_player.x, _last_known_player.y, _last_known_player.z],
		"player_last_position": [_player_last_position.x, _player_last_position.y, _player_last_position.z],
		"simulation_accumulator": _simulation_accumulator,
		"carcass_deposited": _carcass_deposited,
		"behavior_rng_state": _behavior_rng.state,
	}

func restore_persistence_state(data: Dictionary) -> void:
	var fallback_position := global_position if is_inside_tree() else position
	var saved_state := StringName(data.get("state", "patrol"))
	state = saved_state if saved_state in [&"patrol", &"investigate", &"hunt", &"attack", &"retreat", &"hunt_prey", &"attack_prey"] else &"patrol"
	_prey_attack_timer = clampf(_finite_or_default(data.get("prey_attack_timer", 0.0), 0.0), 0.0, prey_attack_cooldown)
	_scavenge_timer = clampf(_finite_or_default(data.get("scavenge_timer", 0.0), 0.0), 0.0, scavenging_cooldown)
	var saved_velocity: Variant = data.get("velocity", [])
	if typeof(saved_velocity) == TYPE_ARRAY and saved_velocity.size() >= 3:
		velocity = Vector3(
			_finite_or_default(saved_velocity[0], 0.0),
			_finite_or_default(saved_velocity[1], 0.0),
			_finite_or_default(saved_velocity[2], 0.0)
		).limit_length(40.0)
	energy = clampf(_finite_or_default(data.get("energy", energy), energy), 0.0, max_energy)
	health = clampf(_finite_or_default(data.get("health", health), health), 0.0, max_health)
	age_seconds = clampf(_finite_or_default(data.get("age_seconds", age_seconds), age_seconds), 0.0, 100000000.0)
	var saved_genome: Variant = data.get("genome", {})
	if typeof(saved_genome) == TYPE_DICTIONARY and not saved_genome.is_empty():
		set_genome(saved_genome)
	reproduction_cooldown = clampf(_finite_or_default(data.get("reproduction_cooldown", 0.0), 0.0), 0.0, 7200.0)
	_prey_target = null
	_state_time = clampf(_finite_or_default(data.get("state_time", 0.0), 0.0), 0.0, 3600.0)
	_attack_timer = clampf(_finite_or_default(data.get("attack_timer", 0.0), 0.0), 0.0, attack_cooldown)
	_growl_timer = clampf(_finite_or_default(data.get("growl_timer", _growl_timer), _growl_timer), 0.0, 7.0)
	_player_speed_avg = clampf(_finite_or_default(data.get("player_speed_avg", 0.0), 0.0), 0.0, 100.0)
	var home: Variant = data.get("home_position", [])
	if typeof(home) == TYPE_ARRAY and home.size() >= 3:
		home_position = Vector3(_finite_or_default(home[0], fallback_position.x), _finite_or_default(home[1], fallback_position.y), _finite_or_default(home[2], fallback_position.z))
	else:
		home_position = fallback_position
	var target: Variant = data.get("target_position", [])
	if typeof(target) == TYPE_ARRAY and target.size() >= 3:
		target_position = Vector3(_finite_or_default(target[0], fallback_position.x), _finite_or_default(target[1], fallback_position.y), _finite_or_default(target[2], fallback_position.z))
	else:
		target_position = fallback_position
	var last_known: Variant = data.get("last_known_player", [])
	if typeof(last_known) == TYPE_ARRAY and last_known.size() >= 3:
		_last_known_player = Vector3(_finite_or_default(last_known[0], fallback_position.x), _finite_or_default(last_known[1], fallback_position.y), _finite_or_default(last_known[2], fallback_position.z))
	else:
		_last_known_player = fallback_position
	var player_last: Variant = data.get("player_last_position", [])
	if typeof(player_last) == TYPE_ARRAY and player_last.size() >= 3:
		_player_last_position = Vector3(_finite_or_default(player_last[0], fallback_position.x), _finite_or_default(player_last[1], fallback_position.y), _finite_or_default(player_last[2], fallback_position.z))
	else:
		# Legacy snapshots may not include the speed-sampling origin. Reset it
		# to the restored actor position to avoid a false first-frame speed spike.
		_player_last_position = fallback_position
	_simulation_accumulator = clampf(_finite_or_default(data.get("simulation_accumulator", 0.0), 0.0), 0.0, 1.0)
	_carcass_deposited = bool(data.get("carcass_deposited", false))
	if data.has("behavior_rng_state"):
		_behavior_rng.state = int(data.get("behavior_rng_state", _behavior_rng.state))

func _finite_or_default(value: Variant, fallback: float) -> float:
	var parsed := float(value)
	return parsed if is_finite(parsed) else fallback

## Rift stalker — the Bloomfields/Relay Scar predator.
##
## A non-lethal pressure source (design pillar P1): it hunts, strikes, and
## drives the player back toward a beacon, but it never kills. Damage reduces
## player health; at zero the player faints and loses carried samples (M3).
##
## State machine: patrol -> investigate -> hunt -> attack -> retreat.
## Player noise (sprint) widens detection, so sneaking is the safe play.


@export var discovery_id: StringName = &"rift_stalker"
@export var display_name := "Rift stalker"
@export var patrol_speed := 1.7
@export var hunt_speed := 5.6
@export var detection_range := 15.0
@export var attack_range := 2.1
@export var attack_damage := 12.0
@export var attack_cooldown := 1.4
@export var home_radius := 12.0
@export var base_noise_radius := 3.0

var state: StringName = &"patrol"
var home_position := Vector3.ZERO
var target_position := Vector3.ZERO
var _state_time := 0.0
var _attack_timer := 0.0
var _player: Node3D
var _player_speed_avg := 0.0
var _player_last_position := Vector3.ZERO
var _last_known_player := Vector3.ZERO
var _growl_timer := 0.0
var _simulation_interval := 0.0
var _simulation_accumulator := 0.0
var _visual_simulation_interval := 0.0
var _visual_simulation_accumulator := 0.0
@export var prey_detection_range := 12.0
@export var prey_attack_range := 1.8
@export var prey_damage := 18.0
@export var prey_attack_cooldown := 2.2
@export var max_energy := 100.0
@export var energy_decay_per_second := 0.18
@export var starvation_damage_per_second := 0.4
@export var prey_energy_gain := 35.0
@export var prey_hunger_threshold := 68.0
@export var scavenging_amount := 0.04
@export var scavenging_energy_per_unit := 180.0
@export var scavenging_cooldown := 4.0
@export var max_health := 100.0
@export var maturity_age_seconds := 180.0
@export var senescence_age_seconds := 1800.0
@export var senescence_damage_per_second := 0.08
@export var health_recovery_per_second := 0.2
@export var health_recovery_energy_threshold := 45.0
var energy := 100.0
var health := 100.0
var age_seconds := 0.0
var genome: Dictionary = {}
var _phenotype: Dictionary = {}
var reproduction_cooldown := 0.0
var _prey_target: Node3D
var _prey_attack_timer := 0.0
var _scavenge_timer := 0.0
var _carcass_deposited := false
var _region_simulation: Node
var _behavior_rng := RandomNumberGenerator.new()
var _behavior_rng_initialized := false

func set_deterministic_seed(seed: int) -> void:
	_behavior_rng.seed = maxi(absi(seed), 1)
	_behavior_rng_initialized = true

func initialize_genome(seed: int) -> void:
	genome = SeedriftGenome.founder(seed)
	_phenotype = SeedriftGenome.phenotype(genome)

func set_genome(value: Dictionary) -> void:
	genome = SeedriftGenome.normalize(value)
	_phenotype = SeedriftGenome.phenotype(genome)

func get_genome() -> Dictionary:
	return SeedriftGenome.normalize(genome)

func get_phenotype() -> Dictionary:
	return _phenotype.duplicate(true)

func can_reproduce() -> bool:
	return get_life_stage() == &"adult" and energy >= 75.0 and health >= 75.0 and reproduction_cooldown <= 0.0

func mark_reproduced() -> void:
	reproduction_cooldown = 240.0

func set_simulation_interval(value: float) -> void:
	if not is_finite(value):
		return
	_simulation_interval = clampf(value, 0.0, 1.0)

## Visual animation cadence is independent from AI, physiology, and body physics.
func set_visual_simulation_interval(value: float) -> void:
	if not is_finite(value):
		return
	var next_interval := clampf(value, 0.0, 1.0)
	if is_equal_approx(_visual_simulation_interval, next_interval):
		return
	_visual_simulation_interval = next_interval
	_propagate_visual_interval(self, next_interval)

func _propagate_visual_interval(root: Node, interval: float) -> void:
	for child in root.get_children():
		if child.has_method("set_simulation_interval"):
			child.call("set_simulation_interval", interval)
		_propagate_visual_interval(child, interval)

func _advance_visuals(root: Node, delta: float) -> void:
	for child in root.get_children():
		if child.has_method("advance_visual"):
			child.call("advance_visual", delta)
		_advance_visuals(child, delta)

func _ready() -> void:
	home_position = global_position
	target_position = home_position
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_player_last_position = _player.global_position if _player != null else global_position
	add_to_group("creatures")
	add_to_group("predators")
	if genome.is_empty():
		initialize_genome(hash(String(name)))
	_region_simulation = get_node_or_null("/root/RegionSimulation")
	if not _behavior_rng_initialized:
		set_deterministic_seed(hash(String(name)))

func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_visual_simulation_accumulator = minf(_visual_simulation_accumulator + delta, 1.0)
	if _visual_simulation_interval > 0.0 and _visual_simulation_accumulator < _visual_simulation_interval:
		return
	var visual_delta := _visual_simulation_accumulator
	_visual_simulation_accumulator = 0.0
	_advance_visuals(self, visual_delta)

func _physics_process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	# Keep runtime movement inside the same finite/speed envelope as restored
	# snapshots while leaving CharacterBody3D collision integration active.
	if not is_finite(velocity.x) or not is_finite(velocity.y) or not is_finite(velocity.z):
		velocity = Vector3.ZERO
	else:
		velocity = velocity.limit_length(40.0)
	# CharacterBody3D still receives gravity on every physics tick, including
	# distant AI-throttled ticks. Otherwise a scheduler interval can suspend
	# vertical integration while move_and_slide() continues to run.
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0
	# Bound catch-up work after a long frame or pause; a hitch must not turn
	# one creature update into an unbounded physiology/AI step.
	_simulation_accumulator = minf(_simulation_accumulator + delta, 1.0)
	if _simulation_interval > 0.0 and _simulation_accumulator < _simulation_interval:
		move_and_slide()
		return
	var step_delta := _simulation_accumulator
	_simulation_accumulator = 0.0
	_state_time += step_delta
	if not _advance_physiology(step_delta):
		return
	_attack_timer = maxf(_attack_timer - step_delta, 0.0)
	_prey_attack_timer = maxf(_prey_attack_timer - step_delta, 0.0)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player == null:
		if state in [&"investigate", &"hunt", &"attack", &"retreat"]:
			_enter(&"patrol")
		if _update_prey_behavior(step_delta):
			_update_audio(step_delta, INF)
			return
		_patrol(step_delta)
		return
	_update_player_speed_sample(step_delta)
	var player_delta := _wrapped_delta_between(global_position, _player.global_position)
	var distance := player_delta.length()
	var effective_detection := get_effective_detection_range()
	if distance >= effective_detection and _update_prey_behavior(step_delta):
		_update_audio(step_delta, distance)
		return
	if distance < effective_detection:
		_prey_target = null

	match state:
		&"patrol":
			if distance < effective_detection:
				_last_known_player = _player.global_position
				_enter(&"investigate")
			else:
				_patrol(step_delta)
		&"investigate":
			_last_known_player = _player.global_position
			if distance < attack_range:
				_enter(&"attack")
			elif distance < effective_detection * 0.6:
				_enter(&"hunt")
			elif _state_time > 6.0:
				_enter(&"patrol")
			else:
				_move_toward(_last_known_player, hunt_speed * 0.7, step_delta)
		&"hunt":
			_last_known_player = _player.global_position
			if distance < attack_range:
				_enter(&"attack")
			elif distance > effective_detection * 1.8:
				_enter(&"patrol")
			else:
				_move_toward(_last_known_player, hunt_speed, step_delta)
		&"attack":
			_face_player(step_delta)
			if distance > attack_range * 1.5:
				_enter(&"hunt")
			elif _attack_timer <= 0.0:
				_strike()
		&"retreat":
			var away := global_position - player_delta.normalized() * 8.0
			_move_toward(away, hunt_speed, step_delta)
			if _state_time > 5.0:
				_enter(&"patrol")
	_update_audio(step_delta, distance)

func _update_prey_behavior(delta: float) -> bool:
	if energy > prey_hunger_threshold:
		_prey_target = null
		if state in [&"hunt_prey", &"attack_prey"]:
			_enter(&"patrol")
		return false
	if _prey_target == null or not is_instance_valid(_prey_target):
		_prey_target = _find_nearest_prey()
	if _prey_target == null:
		if state in [&"hunt_prey", &"attack_prey"]:
			_enter(&"patrol")
		var scavenged := _try_scavenge_detritus(delta)
		if scavenged:
			# Scavenging is a stationary AI action, not a physics pause. Keep
			# gravity, floor contact, and collision resolution running this tick.
			move_and_slide()
		return scavenged
	var prey_delta := _wrapped_delta_between(global_position, _prey_target.global_position)
	var prey_distance := prey_delta.length()
	if prey_distance > maxf(prey_detection_range, 0.0) * 1.6:
		_prey_target = null
		_enter(&"patrol")
		return false
	if prey_distance <= maxf(prey_attack_range, 0.1):
		_enter(&"attack_prey")
		velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
		move_and_slide()
		if prey_delta.length() > 0.1:
			look_at(global_position + Vector3(prey_delta.x, 0.0, prey_delta.z).normalized(), Vector3.UP)
		if _prey_attack_timer <= 0.0:
			_prey_attack_timer = maxf(prey_attack_cooldown, 0.1)
			if _prey_target.has_method("take_predator_damage"):
				var prey_health_value: Variant = _prey_target.get("health")
				var prey_max_health_value: Variant = _prey_target.get("max_health")
				var prey_health_before := float(prey_health_value) if prey_health_value != null else 0.0
				var prey_max_health := maxf(float(prey_max_health_value), 1.0) if prey_max_health_value != null else maxf(prey_health_before, 1.0)
				var fed := bool(_prey_target.call("take_predator_damage", prey_damage, self))
				if fed:
					_gain_energy_from_prey_damage(_prey_target, prey_health_before, prey_max_health)
					if _prey_target.is_queued_for_deletion():
						_prey_target = null
				else:
					_prey_target = null
			else:
				_prey_target = null
	else:
		_enter(&"hunt_prey")
		_move_toward(_prey_target.global_position, hunt_speed * 0.85, delta)
	return true

func _gain_energy_from_prey_damage(prey: Node3D, health_before: float, prey_max_health: float) -> float:
	if prey == null or not is_instance_valid(prey):
		return 0.0
	var health_after_value: Variant = prey.get("health")
	if health_after_value == null:
		return 0.0
	var damage_fraction := clampf(maxf(health_before - float(health_after_value), 0.0) / maxf(prey_max_health, 1.0), 0.0, 1.0)
	var gained_energy := maxf(prey_energy_gain, 0.0) * damage_fraction
	energy = minf(energy + gained_energy, max_energy)
	return gained_energy

func _try_scavenge_detritus(delta: float) -> bool:
	if _scavenge_timer > 0.0:
		_scavenge_timer = maxf(_scavenge_timer - maxf(delta, 0.0), 0.0)
		return true
	if _region_simulation == null or not is_instance_valid(_region_simulation):
		_region_simulation = get_node_or_null("/root/RegionSimulation")
	if _region_simulation == null or not _region_simulation.has_method("region_key_for_position") or not _region_simulation.has_method("consume_detritus"):
		return false
	var energy_per_unit := maxf(scavenging_energy_per_unit, 0.0)
	var energy_capacity := maxf(max_energy - energy, 0.0)
	var requested_detritus := maxf(scavenging_amount, 0.0)
	if energy_per_unit <= 0.0 or energy_capacity <= 0.0 or requested_detritus <= 0.0:
		return false
	# Do not remove more detritus than the predator can convert into stored
	# energy. Excess consumption at a full energy reserve silently destroyed
	# ecological biomass without producing any usable energy.
	requested_detritus = minf(requested_detritus, energy_capacity / energy_per_unit)
	var region_key := String(_region_simulation.call("region_key_for_position", global_position))
	var consumed := float(_region_simulation.call("consume_detritus", region_key, requested_detritus))
	if consumed <= 0.0:
		return false
	energy = minf(energy + consumed * energy_per_unit, max_energy)
	_scavenge_timer = maxf(scavenging_cooldown, 0.1)
	return true

func get_genetic_climate_fitness(temperature: float, moisture: float) -> float:
	var thermal_target := clampf((temperature + 10.0) / 50.0, 0.0, 1.0)
	var moisture_target := clampf(moisture, 0.0, 1.0)
	var thermal_error := absf(float(_phenotype.get("thermal", 0.5)) - thermal_target)
	var moisture_error := absf(float(_phenotype.get("moisture", 0.5)) - moisture_target)
	return clampf(1.0 - (thermal_error * 0.55 + moisture_error * 0.45), 0.0, 1.0)

func get_regional_climate_fitness() -> float:
	if _region_simulation == null or not is_instance_valid(_region_simulation):
		_region_simulation = get_node_or_null("/root/RegionSimulation")
	if _region_simulation == null or not _region_simulation.has_method("region_key_for_position") or not _region_simulation.has_method("get_species_climate_fitness"):
		return 1.0
	var region_key := String(_region_simulation.call("region_key_for_position", global_position))
	var regional_fit := clampf(float(_region_simulation.call("get_species_climate_fitness", region_key, &"predator")), 0.0, 1.0)
	var region_state: Variant = _region_simulation.call("get_region_state", region_key) if _region_simulation.has_method("get_region_state") else {}
	if typeof(region_state) != TYPE_DICTIONARY:
		return regional_fit
	var genetic_fit := get_genetic_climate_fitness(float(region_state.get("temperature", 20.0)), float(region_state.get("moisture", 0.5)))
	return regional_fit * lerpf(0.7, 1.0, genetic_fit)

func _advance_physiology(delta: float) -> bool:
	var step := maxf(delta, 0.0)
	if step <= 0.0:
		return health > 0.0
	age_seconds += step
	reproduction_cooldown = maxf(reproduction_cooldown - step, 0.0)
	var climate_fitness := get_regional_climate_fitness()
	var resilience := float(_phenotype.get("resilience", 0.5))
	var metabolism_scale := lerpf(1.15, 0.85, resilience)
	var climate_cost_scale := lerpf(1.3, 0.85, climate_fitness)
	var movement_cost := velocity.length() * 0.01 * step * lerpf(1.2, 0.85, climate_fitness) * lerpf(1.1, 0.9, resilience)
	energy = clampf(energy - maxf(energy_decay_per_second, 0.0) * metabolism_scale * climate_cost_scale * step - movement_cost, 0.0, max_energy)
	if energy <= 0.001:
		health = maxf(health - maxf(starvation_damage_per_second, 0.0) * step, 0.0)
	elif energy >= health_recovery_energy_threshold:
		health = minf(health + maxf(health_recovery_per_second, 0.0) * step * lerpf(0.5, 1.0, climate_fitness), max_health)
	if age_seconds >= senescence_age_seconds:
		health = maxf(health - maxf(senescence_damage_per_second, 0.0) * step, 0.0)
	if health <= 0.0:
		_deposit_carcass_detritus(0.18)
		queue_free()
		return false
	return true

func _deposit_carcass_detritus(amount: float) -> void:
	if _carcass_deposited:
		return
	_carcass_deposited = true
	var simulation := get_node_or_null("/root/RegionSimulation")
	if simulation == null or not simulation.has_method("region_key_for_position") or not simulation.has_method("add_detritus"):
		return
	var region_key := String(simulation.call("region_key_for_position", global_position))
	simulation.call("add_detritus", region_key, maxf(amount, 0.0))

func get_life_stage() -> StringName:
	if age_seconds >= senescence_age_seconds:
		return &"senescent"
	if age_seconds >= maturity_age_seconds:
		return &"adult"
	return &"juvenile"

func get_energy_speed_scale() -> float:
	var energy_scale := lerpf(0.6, 1.0, clampf(energy / maxf(max_energy, 0.001), 0.0, 1.0))
	var age_scale := 0.82 if get_life_stage() == &"senescent" else 1.0
	var climate_scale := lerpf(0.75, 1.05, get_regional_climate_fitness())
	var mobility := float(_phenotype.get("mobility", 0.5))
	return energy_scale * age_scale * climate_scale * lerpf(0.85, 1.15, mobility)

func get_hunger_ratio() -> float:
	return 1.0 - clampf(energy / maxf(max_energy, 0.001), 0.0, 1.0)

func _find_nearest_prey() -> Node3D:
	var ecosystem := get_tree().get_first_node_in_group("ecosystem")
	if ecosystem == null or not ecosystem.has_method("query_nearby_species"):
		return null
	var candidates: Array = ecosystem.call("query_nearby_species", global_position, maxf(prey_detection_range, 0.0), &"grazer")
	var nearest: Node3D
	var nearest_distance := maxf(prey_detection_range, 0.0)
	for candidate_value in candidates:
		var candidate := candidate_value as Node3D
		if candidate == null or candidate == self or not is_instance_valid(candidate) or not candidate.has_method("take_predator_damage"):
			continue
		var distance := _wrapped_delta_between(global_position, candidate.global_position).length()
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = candidate
	return nearest

func _enter(next: StringName) -> void:
	if state == next:
		return
	state = next
	_state_time = 0.0
	var audio := SeedriftAudio.singleton
	if audio == null:
		return
	if next == &"hunt":
		audio.play(&"SFX/Creature/Grazer_Alert", global_position)
	elif next == &"attack":
		audio.play(&"SFX/Creature/Grazer_Flee", global_position)

func get_effective_detection_range() -> float:
	var speed_ratio: float = clampf(_player_speed_avg / 7.0, 0.0, 1.0)
	var noise_radius: float = base_noise_radius * (0.4 + 0.6 * speed_ratio)
	noise_radius *= _weather_noise_multiplier()
	return detection_range + noise_radius

## Rain and storms muffle the player's footsteps.
func _weather_noise_multiplier() -> float:
	var weather := get_node_or_null("/root/WeatherController")
	if weather != null and weather.has_method("noise_multiplier"):
		return float(weather.call("noise_multiplier"))
	return 1.0

func _update_player_speed_sample(delta: float) -> void:
	if _player == null:
		return
	var moved: float = _wrapped_delta_between(_player_last_position, _player.global_position).length()
	_player_last_position = _player.global_position
	var instantaneous: float = moved / maxf(delta, 0.001)
	_player_speed_avg = lerpf(_player_speed_avg, instantaneous, 0.1)

func _patrol(delta: float) -> void:
	_move_toward(target_position, patrol_speed, delta)
	if _wrapped_delta_between(global_position, target_position).length() < 0.6 or _state_time > 6.0:
		var angle := _behavior_rng.randf_range(0.0, TAU)
		var radius := _behavior_rng.randf_range(2.0, home_radius)
		target_position = home_position + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		_state_time = 0.0

func _move_toward(destination: Vector3, speed: float, delta: float) -> void:
	speed *= get_energy_speed_scale()
	var direction := _wrapped_delta_between(global_position, destination).normalized()
	velocity.x = move_toward(velocity.x, direction.x * speed, 6.0 * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, 6.0 * delta)
	if direction.length() > 0.1:
		look_at(global_position + Vector3(direction.x, 0.0, direction.z), Vector3.UP)
	move_and_slide()

func _face_player(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
	velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
	move_and_slide()
	if _player != null:
		var toward := _wrapped_delta_between(global_position, _player.global_position)
		if toward.length() > 0.1:
			look_at(global_position + Vector3(toward.x, 0.0, toward.z).normalized(), Vector3.UP)

func _strike() -> void:
	_attack_timer = attack_cooldown
	var audio := SeedriftAudio.singleton
	if audio != null:
		audio.play(&"SFX/Creature/Grazer_Flee", global_position)
	if _player != null and _player.has_method("take_damage"):
		_player.call("take_damage", attack_damage, global_position)

## Called when the player deters the predator (flare, loud noise, etc.).
func deter() -> void:
	_enter(&"retreat")

func _update_audio(delta: float, distance: float) -> void:
	var audio := SeedriftAudio.singleton
	_growl_timer -= delta
	if _growl_timer <= 0.0:
		_growl_timer = _behavior_rng.randf_range(3.0, 7.0)
		if distance < 26.0 and audio != null:
			audio.play_creature_vocalization(&"predator", _phenotype, &"call", global_position)
		# Predator calls are stimuli in the same ecological hearing network.
		# The source actor is excluded so it cannot investigate its own growl.
		var acoustic_field := get_tree().get_first_node_in_group("creature_simulation_manager")
		if acoustic_field != null and acoustic_field.has_method("emit_sound_event"):
			acoustic_field.call("emit_sound_event", global_position, 64.0, 0.82, &"predator_call", self)
	var proximity := clampf(1.0 - distance / 20.0, 0.0, 1.0)
	var weight := 0.2
	match state:
		&"hunt":
			weight = 0.9
		&"attack":
			weight = 1.0
		&"investigate":
			weight = 0.55
	if audio != null:
		audio.set_parameter(&"Tension", maxf(audio.get_parameter(&"Tension"), proximity * weight))

func _wrapped_delta_between(from_position: Vector3, to_position: Vector3) -> Vector3:
	var world := get_tree().get_first_node_in_group("planetary_world")
	if world != null and world.has_method("wrapped_delta"):
		var delta: Vector3 = world.call("wrapped_delta", from_position, to_position)
		return delta
	return to_position - from_position
