class_name SeedriftGrazer
extends CharacterBody3D

func get_persistence_state() -> Dictionary:
    return {
        "state": String(state),
        "state_time": _state_time,
        "home_position": [home_position.x, home_position.y, home_position.z],
        "target_position": [target_position.x, target_position.y, target_position.z],
        "velocity": [velocity.x, velocity.y, velocity.z],
        "energy": energy,
        "health": health,
        "age_seconds": age_seconds,
        "genome": get_genome(),
        "reproduction_cooldown": reproduction_cooldown,
        "behavior_rng_state": _behavior_rng.state,
        "simulation_accumulator": _simulation_accumulator,
        "forage_search_timer": _forage_search_timer,
        "forage_cooldown": _forage_cooldown,
        "vocalization_cooldown": _vocalization_cooldown,
        "sound_alert_seconds": _sound_alert_seconds,
        "last_vocal_state": String(_last_vocal_state),
        "carcass_deposited": _carcass_deposited,
    }

func restore_persistence_state(data: Dictionary) -> void:
    var fallback_position := global_position if is_inside_tree() else position
    var saved_state := StringName(data.get("state", "forage"))
    state = saved_state if saved_state in [&"forage", &"alert", &"flee"] else &"forage"
    _state_time = clampf(_finite_or_default(data.get("state_time", 0.0), 0.0), 0.0, 3600.0)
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
    reproduction_cooldown = clampf(_finite_or_default(data.get("reproduction_cooldown", 0.0), 0.0), 0.0, 3600.0)
    _simulation_accumulator = clampf(_finite_or_default(data.get("simulation_accumulator", 0.0), 0.0), 0.0, 1.0)
    _forage_search_timer = clampf(_finite_or_default(data.get("forage_search_timer", 0.0), 0.0), 0.0, 30.0)
    _forage_cooldown = clampf(_finite_or_default(data.get("forage_cooldown", 0.0), 0.0), 0.0, 30.0)
    _vocalization_cooldown = clampf(_finite_or_default(data.get("vocalization_cooldown", 0.0), 0.0), 0.0, 10.0)
    _sound_alert_seconds = clampf(_finite_or_default(data.get("sound_alert_seconds", 0.0), 0.0), 0.0, 8.0)
    var saved_vocal_state := StringName(data.get("last_vocal_state", state))
    _last_vocal_state = saved_vocal_state if saved_vocal_state in [&"forage", &"alert", &"flee"] else state
    _carcass_deposited = bool(data.get("carcass_deposited", false))
    _forage_target = null
    _predator_threat = null
    if data.has("behavior_rng_state"):
        _behavior_rng.state = int(data.get("behavior_rng_state", _behavior_rng.state))


func _finite_or_default(value: Variant, fallback: float) -> float:
    var parsed := float(value)
    return parsed if is_finite(parsed) else fallback

@export var discovery_id: StringName = &"bloomfields_grazer"
@export var display_name := "Bloomfields grazer"
@export var walk_speed := 1.2
@export var flee_speed := 4.2
@export var alert_range := 6.0
@export var flee_range := 3.0
@export var forage_radius := 10.0
@export var max_energy := 100.0
@export var energy_decay_per_second := 0.6
@export var forage_energy_gain := 35.0
@export var forage_threshold := 75.0
@export var max_health := 100.0
@export var starvation_damage_per_second := 1.5
@export var health_recovery_per_second := 0.35
@export var health_recovery_energy_threshold := 30.0
@export var maturity_age_seconds := 120.0
@export var senescence_age_seconds := 900.0
@export var senescence_damage_per_second := 0.15
@export var movement_energy_cost_per_meter := 0.015
@export var climate_energy_cost_per_second := 0.2
@export var climate_health_damage_per_second := 0.25
var energy := 100.0
var health := 100.0
var age_seconds := 0.0
var genome: Dictionary = {}
var _phenotype: Dictionary = {}
var reproduction_cooldown := 0.0
var _carcass_deposited := false
var state: StringName = &"forage"
var _last_vocal_state: StringName = &""
var _vocalization_cooldown := 0.0
var _sound_alert_seconds := 0.0
var home_position := Vector3.ZERO
var target_position := Vector3.ZERO
var _state_time := 0.0
var _player: Node3D
var _simulation_interval := 0.0
var _simulation_accumulator := 0.0
var _visual_simulation_interval := 0.0
var _visual_simulation_accumulator := 0.0
var _forage_target: Node3D
var _forage_search_timer := 0.0
var _forage_cooldown := 0.0
var _predator_threat: Node3D
var _behavior_rng := RandomNumberGenerator.new()
var _behavior_rng_initialized := false

func set_simulation_interval(value: float) -> void:
    if not is_finite(value):
        return
    _simulation_interval = clampf(value, 0.0, 1.0)

## Visual rigs have their own cadence; this never pauses CharacterBody3D physics.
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
    add_to_group("creatures")
    if genome.is_empty():
        initialize_genome(hash(String(name)))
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
    # Runtime forces and restored velocities share the same finite/speed guard.
    # This protects CharacterBody3D integration without pausing collision physics.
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
    _vocalization_cooldown = maxf(_vocalization_cooldown - step_delta, 0.0)
    _sound_alert_seconds = maxf(_sound_alert_seconds - step_delta, 0.0)
    if not _advance_physiology(step_delta):
        return
    _forage_search_timer = maxf(_forage_search_timer - step_delta, 0.0)
    _forage_cooldown = maxf(_forage_cooldown - step_delta, 0.0)
    if _player == null or not is_instance_valid(_player):
        _player = get_tree().get_first_node_in_group("player") as Node3D
    var player_delta := Vector3.ZERO
    if _player != null:
        player_delta = _wrapped_delta_to(_player.global_position)
        var distance := player_delta.length()
        if distance < flee_range:
            state = &"flee"
        elif distance < alert_range:
            state = &"alert"
        elif state == &"alert" and _sound_alert_seconds <= 0.0 and _state_time > 2.0:
            state = &"forage"
    elif state == &"alert" and _sound_alert_seconds <= 0.0 and _state_time > 2.0:
        state = &"forage"
    if state == &"forage":
        _update_forage_target()
        if _forage_target == null:
            var crowd_direction := _crowd_avoidance_direction()
            if crowd_direction.length() > 0.1:
                target_position = global_position + crowd_direction * 3.0
    if state == &"flee":
        var threat_position := Vector3.ZERO
        var has_threat := false
        if _predator_threat != null and is_instance_valid(_predator_threat):
            threat_position = _predator_threat.global_position
            has_threat = true
        elif _player != null:
            threat_position = _player.global_position
            has_threat = true
        if has_threat:
            var threat_delta := _wrapped_delta_to(threat_position)
            target_position = global_position - threat_delta.normalized() * 5.0
            _move_toward_target(flee_speed, step_delta)
            if threat_delta.length() > alert_range * 1.5:
                _predator_threat = null
                state = &"forage"
                _state_time = 0.0
        else:
            state = &"forage"
            _state_time = 0.0
    elif state == &"forage":
        if _forage_target != null and is_instance_valid(_forage_target):
            var forage_delta := _wrapped_delta_to(_forage_target.global_position)
            if forage_delta.length() <= 1.25:
                velocity = velocity.move_toward(Vector3.ZERO, 8.0 * step_delta)
                move_and_slide()
                if _forage_cooldown <= 0.0:
                    var consumed := bool(_forage_target.call("graze", 1)) if _forage_target.has_method("graze") else false
                    _forage_cooldown = 3.0
                    if consumed:
                        energy = minf(energy + maxf(forage_energy_gain, 0.0), max_energy)
                    else:
                        _forage_target = null
            else:
                target_position = _forage_target.global_position
                _move_toward_target(walk_speed, step_delta)
        else:
            _move_toward_target(walk_speed, step_delta)
            if _wrapped_delta_to(target_position).length() < 0.5 or _state_time > 5.0:
                target_position = home_position + Vector3(_behavior_rng.randf_range(-4.0, 4.0), 0.0, _behavior_rng.randf_range(-4.0, 4.0))
                _state_time = 0.0
    else:
        velocity = velocity.move_toward(Vector3.ZERO, 8.0 * step_delta)
        move_and_slide()
    _update_vocalization()

func _update_vocalization() -> void:
    if state == _last_vocal_state:
        return
    _last_vocal_state = state
    if state not in [&"alert", &"flee"] or _vocalization_cooldown > 0.0:
        return
    _vocalization_cooldown = 1.4
    var audio_director := get_node_or_null("/root/AudioDirector")
    if audio_director != null and audio_director.has_method("play_creature_vocalization"):
        audio_director.call("play_creature_vocalization", &"grazer", _phenotype, state, global_position)
    # Vocalizations are also ecological stimuli, not just audible decoration.
    # Excluding this grazer from delivery prevents it reacting to its own call.
    var acoustic_field := get_tree().get_first_node_in_group("creature_simulation_manager")
    if acoustic_field != null and acoustic_field.has_method("emit_sound_event"):
        var call_strength := 0.72 if state == &"flee" else 0.34
        var call_radius := 48.0 if state == &"flee" else 30.0
        acoustic_field.call("emit_sound_event", global_position, call_radius, call_strength, &"fauna_call", self)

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
    return get_life_stage() == &"adult" and energy >= 60.0 and health >= 60.0 and reproduction_cooldown <= 0.0

func mark_reproduced() -> void:
    reproduction_cooldown = 90.0

func deter() -> void:
    state = &"flee"
    _state_time = 0.0

## Fauna react to sound without coupling behavior to audio playback.
## Strong nearby impacts trigger flight; softer movement noise raises alertness.
func receive_sound_event(source_position: Vector3, intensity: float, kind: StringName = &"movement") -> void:
    if not is_finite(source_position.x) or not is_finite(source_position.y) or not is_finite(source_position.z) or not is_finite(intensity):
        return
    var strength := clampf(intensity, 0.0, 1.0)
    if strength < 0.12 or health <= 0.0:
        return
    var source_delta := _wrapped_delta_to(source_position)
    var distance := source_delta.length()
    if distance > 96.0:
        return
    # A loud impact is interpreted as an immediate threat. Ordinary footsteps
    # cause alertness first, allowing existing visual threat logic to take over.
    if strength >= 0.58 and distance < 24.0:
        _predator_threat = null
        target_position = global_position - source_delta.normalized() * 5.0
        state = &"flee"
        _state_time = 0.0
    elif state == &"forage" and strength >= 0.18 and distance < alert_range * 4.0:
        state = &"alert"
        _state_time = 0.0
        _sound_alert_seconds = 4.0
    elif state == &"alert":
        _sound_alert_seconds = maxf(_sound_alert_seconds, 2.0 + strength * 3.0)


## Predator attacks damage persistent organism health and trigger an escape response.
func take_predator_damage(amount: float, attacker: Node3D = null) -> bool:
    if not is_finite(amount) or health <= 0.0 or amount <= 0.0:
        return false
    health = clampf(health - amount, 0.0, max_health)
    _predator_threat = attacker
    state = &"flee"
    _state_time = 0.0
    if health <= 0.0:
        _deposit_carcass_detritus(0.12)
        queue_free()
    return true


func _update_forage_target() -> void:
    if energy >= forage_threshold:
        _forage_target = null
        return
    if _forage_target != null and is_instance_valid(_forage_target):
        if _forage_target.has_method("is_depleted") and bool(_forage_target.call("is_depleted")):
            _forage_target = null
    else:
        _forage_target = null
    if _forage_target != null or _forage_search_timer > 0.0:
        return
    _forage_search_timer = 2.0
    _forage_target = _find_forage_target()

func _find_forage_target() -> Node3D:
    var nearest: Node3D
    var nearest_distance := maxf(forage_radius, 0.0)
    var ecosystem := get_tree().get_first_node_in_group("ecosystem")
    var candidates: Array[Node3D] = ecosystem.call("query_nearby_resources", global_position, nearest_distance) if ecosystem != null and ecosystem.has_method("query_nearby_resources") else []
    if candidates.is_empty():
        for candidate in get_tree().get_nodes_in_group("resource_nodes"):
            var fallback_resource := candidate as Node3D
            if fallback_resource != null and not candidates.has(fallback_resource):
                candidates.append(fallback_resource)
    for candidate in candidates:
        var resource := candidate as Node3D
        if resource == null or not is_instance_valid(resource):
            continue
        if not resource.has_method("graze") or (resource.has_method("is_depleted") and bool(resource.call("is_depleted"))):
            continue
        var distance := _wrapped_delta_to(resource.global_position).length()
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = resource
    return nearest

func get_life_stage() -> StringName:
    if age_seconds >= senescence_age_seconds:
        return &"senescent"
    if age_seconds >= maturity_age_seconds:
        return &"adult"
    return &"juvenile"

func _advance_physiology(delta: float) -> bool:
    var step := maxf(delta, 0.0)
    reproduction_cooldown = maxf(reproduction_cooldown - step, 0.0)
    if step <= 0.0:
        return health > 0.0
    age_seconds += step
    var movement_cost := velocity.length() * maxf(movement_energy_cost_per_meter, 0.0) * step
    var resilience := float(_phenotype.get("resilience", 0.5))
    var metabolism_scale := lerpf(1.15, 0.85, resilience)
    var climate_fitness := get_climate_fitness_for_environment(_current_region_temperature(), _current_region_moisture())
    var climate_stress := 1.0 - climate_fitness
    var climate_energy_cost := maxf(climate_energy_cost_per_second, 0.0) * climate_stress * step
    energy = clampf(energy - (maxf(energy_decay_per_second, 0.0) * metabolism_scale * step) - movement_cost - climate_energy_cost, 0.0, max_energy)
    if energy <= 0.001:
        health -= maxf(starvation_damage_per_second, 0.0) * lerpf(1.2, 0.8, resilience) * step
    if climate_stress > 0.55:
        health -= maxf(climate_health_damage_per_second, 0.0) * (climate_stress - 0.55) * step
    elif energy >= health_recovery_energy_threshold:
        health += maxf(health_recovery_per_second, 0.0) * step
    if age_seconds >= senescence_age_seconds:
        health -= maxf(senescence_damage_per_second, 0.0) * step
    health = clampf(health, 0.0, max_health)
    if health <= 0.0:
        _deposit_carcass_detritus(0.12)
        queue_free()
        return false
    return true

func _deposit_carcass_detritus(amount: float) -> void:
    if _carcass_deposited:
        return
    _carcass_deposited = true
    var simulation := _get_region_simulation()
    if simulation == null or not simulation.has_method("region_key_for_position") or not simulation.has_method("add_detritus"):
        return
    var region_key := String(simulation.call("region_key_for_position", global_position))
    simulation.call("add_detritus", region_key, maxf(amount, 0.0))

func get_climate_fitness_for_environment(temperature: float, moisture: float) -> float:
    var thermal_target := clampf((temperature + 10.0) / 50.0, 0.0, 1.0)
    var moisture_target := clampf(moisture, 0.0, 1.0)
    var thermal_error := absf(float(_phenotype.get("thermal", 0.5)) - thermal_target)
    var moisture_error := absf(float(_phenotype.get("moisture", 0.5)) - moisture_target)
    return clampf(1.0 - (thermal_error * 0.55 + moisture_error * 0.45), 0.0, 1.0)

func _current_region_temperature() -> float:
    var region := _current_region_state()
    return float(region.get("temperature", 20.0))

func _current_region_moisture() -> float:
    var region := _current_region_state()
    return float(region.get("moisture", 0.5))

func _get_region_simulation() -> Node:
    if not is_inside_tree():
        return null
    var scene_tree := get_tree()
    if scene_tree == null or scene_tree.root == null:
        return null
    return scene_tree.root.get_node_or_null("RegionSimulation")

func _current_region_state() -> Dictionary:
    var simulation := _get_region_simulation()
    if simulation == null or not simulation.has_method("region_key_for_position") or not simulation.has_method("get_region_state"):
        return {}
    var region_key := String(simulation.call("region_key_for_position", global_position))
    var region_value: Variant = simulation.call("get_region_state", region_key)
    return region_value if typeof(region_value) == TYPE_DICTIONARY else {}

func get_energy_speed_scale() -> float:
    var energy_scale := lerpf(0.55, 1.0, clampf(energy / maxf(max_energy, 0.001), 0.0, 1.0))
    var mobility := float(_phenotype.get("mobility", 0.5))
    energy_scale *= lerpf(0.85, 1.15, mobility)
    var age_scale := 0.85 if get_life_stage() == &"senescent" else 1.0
    return energy_scale * age_scale

func _move_toward_target(speed: float, delta: float) -> void:
    if state == &"forage":
        speed *= get_energy_speed_scale()
    var direction := _wrapped_delta_to(target_position).normalized()
    velocity.x = move_toward(velocity.x, direction.x * speed, 5.0 * delta)
    velocity.z = move_toward(velocity.z, direction.z * speed, 5.0 * delta)
    var horizontal_direction := Vector3(direction.x, 0.0, direction.z)
    if horizontal_direction.length_squared() > 0.0001:
        look_at(global_position + horizontal_direction, Vector3.UP)
    move_and_slide()

func _wrapped_delta_to(target: Vector3) -> Vector3:
    var world := get_tree().get_first_node_in_group("planetary_world")
    if world != null and world.has_method("wrapped_delta"):
        var delta: Vector3 = world.call("wrapped_delta", global_position, target)
        return delta
    return target - global_position

func _crowd_avoidance_direction() -> Vector3:
    var ecosystem := get_tree().get_first_node_in_group("ecosystem")
    if ecosystem == null or not ecosystem.has_method("query_nearby_species"):
        return Vector3.ZERO
    var neighbors: Array = ecosystem.call("query_nearby_species", global_position, 2.8, &"grazer")
    var repulsion := Vector3.ZERO
    for neighbor_value in neighbors:
        var neighbor := neighbor_value as Node3D
        if neighbor == null or neighbor == self or not is_instance_valid(neighbor):
            continue
        var toward := _wrapped_delta_to(neighbor.global_position)
        var distance := toward.length()
        if distance > 0.01 and distance < 2.8:
            repulsion -= toward.normalized() * ((2.8 - distance) / 2.8)
    return repulsion.normalized()
