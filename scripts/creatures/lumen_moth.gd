class_name SeedriftLumenMoth
extends Node3D

func get_persistence_state() -> Dictionary:
    return {
        "orbit_angle": _orbit_angle,
        "wing_phase": _wing_phase,
        "orbit_origin": [_orbit_origin.x, _orbit_origin.y, _orbit_origin.z],
        "nectar_energy": nectar_energy,
        "health": health,
        "age_seconds": age_seconds,
        "genome": get_genome(),
        "reproduction_cooldown": reproduction_cooldown,
        "pollen_species_id": String(_pollen_species_id),
        "pollination_cooldown": _pollination_cooldown,
        "nectar_search_timer": _nectar_search_timer,
        "simulation_accumulator": _simulation_accumulator,
        "carcass_deposited": _carcass_deposited,
        "sound_avoid_seconds": _sound_avoid_seconds,
        "sound_avoid_direction": [_sound_avoid_direction.x, _sound_avoid_direction.y, _sound_avoid_direction.z],
    }

func restore_persistence_state(data: Dictionary) -> void:
    var fallback_position := global_position if is_inside_tree() else position
    _orbit_angle = fposmod(_finite_or_default(data.get("orbit_angle", _orbit_angle), _orbit_angle), TAU)
    _wing_phase = fposmod(_finite_or_default(data.get("wing_phase", _wing_phase), _wing_phase), TAU)
    var origin: Variant = data.get("orbit_origin", null)
    if typeof(origin) == TYPE_ARRAY and origin.size() >= 3:
        _orbit_origin = Vector3(_finite_or_default(origin[0], fallback_position.x), _finite_or_default(origin[1], fallback_position.y), _finite_or_default(origin[2], fallback_position.z))
    else:
        # Legacy snapshots may not contain an orbit anchor. Ecosystem restore
        # places the moth at its saved position before restoring this state.
        _orbit_origin = fallback_position
    nectar_energy = clampf(_finite_or_default(data.get("nectar_energy", nectar_energy), nectar_energy), 0.0, max_nectar_energy)
    health = clampf(_finite_or_default(data.get("health", health), health), 0.0, max_health)
    age_seconds = clampf(_finite_or_default(data.get("age_seconds", age_seconds), age_seconds), 0.0, 100000000.0)
    var saved_genome: Variant = data.get("genome", {})
    if typeof(saved_genome) == TYPE_DICTIONARY and not saved_genome.is_empty():
        set_genome(saved_genome)
    reproduction_cooldown = clampf(_finite_or_default(data.get("reproduction_cooldown", 0.0), 0.0), 0.0, 7200.0)
    _pollen_species_id = StringName(data.get("pollen_species_id", ""))
    _pollination_cooldown = clampf(_finite_or_default(data.get("pollination_cooldown", 0.0), 0.0), 0.0, maxf(pollination_cooldown_seconds, 0.0))
    _nectar_search_timer = clampf(_finite_or_default(data.get("nectar_search_timer", 0.0), 0.0), 0.0, 30.0)
    _simulation_accumulator = clampf(_finite_or_default(data.get("simulation_accumulator", 0.0), 0.0), 0.0, 1.0)
    _carcass_deposited = bool(data.get("carcass_deposited", false))
    _sound_avoid_seconds = clampf(_finite_or_default(data.get("sound_avoid_seconds", 0.0), 0.0), 0.0, 8.0)
    var saved_avoid: Variant = data.get("sound_avoid_direction", [])
    if typeof(saved_avoid) == TYPE_ARRAY and saved_avoid.size() >= 3:
        _sound_avoid_direction = Vector3(_finite_or_default(saved_avoid[0], 0.0), 0.0, _finite_or_default(saved_avoid[2], 0.0)).normalized()

func _finite_or_default(value: Variant, fallback: float) -> float:
    var parsed := float(value)
    return parsed if is_finite(parsed) else fallback

## A harmless nocturnal pollinator that circles the field beacon.

@export var orbit_radius := 2.2
@export var orbit_height := 1.8
@export var orbit_speed := 0.8
@export var wing_flap_speed := 9.0
@export var orbit_center_path: NodePath = NodePath("../FieldBeacon")
@export var max_nectar_energy := 100.0
@export var nectar_energy_decay_per_second := 0.35
@export var nectar_energy_gain := 35.0
@export var feeding_threshold := 75.0
@export var nectar_search_radius := 8.0
@export var feeding_distance := 1.1
@export var flight_speed := 3.0
@export var pollination_seed_amount := 0.05
@export var pollination_cooldown_seconds := 4.0
@export var max_health := 40.0
@export var starvation_damage_per_second := 0.8
@export var health_recovery_per_second := 0.2
@export var health_recovery_energy_threshold := 35.0
@export var maturity_age_seconds := 30.0
@export var senescence_age_seconds := 240.0
@export var senescence_damage_per_second := 0.12

var nectar_energy := 100.0
var health := 40.0
var age_seconds := 0.0
var genome: Dictionary = {}
var _phenotype: Dictionary = {}
var reproduction_cooldown := 0.0
var _carcass_deposited := false
var _pollen_species_id: StringName = &""
var _nectar_target: Node3D
var _nectar_search_timer := 0.0
var _pollination_cooldown := 0.0
var _region_simulation: Node
var _orbit_angle := 0.0
var _center: Node3D
var _orbit_origin := Vector3.ZERO
var _wing_phase := 0.0
var _simulation_interval := 0.0
var _simulation_accumulator := 0.0
var _visual_simulation_interval := 0.0
var _visual_simulation_accumulator := 0.0
var _sound_avoid_seconds := 0.0
var _sound_avoid_direction := Vector3.ZERO

func set_simulation_interval(value: float) -> void:
    if not is_finite(value):
        return
    var next_interval := clampf(value, 0.0, 1.0)
    if is_equal_approx(_simulation_interval, next_interval):
        return
    _simulation_interval = next_interval

## Wing animation has an independent cadence from flight and physiology.
func set_visual_simulation_interval(value: float) -> void:
    if not is_finite(value):
        return
    _visual_simulation_interval = clampf(value, 0.0, 1.0)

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
    return get_life_stage() == &"adult" and nectar_energy >= 80.0 and health >= 30.0 and reproduction_cooldown <= 0.0

func mark_reproduced() -> void:
    reproduction_cooldown = 180.0

func _ready() -> void:
    nectar_energy = clampf(nectar_energy, 0.0, max_nectar_energy)
    health = clampf(health, 0.0, max_health)
    _orbit_origin = global_position
    _center = get_node_or_null(orbit_center_path) as Node3D
    if _center == null:
        _center = _find_nearest_beacon()
    add_to_group("creatures")
    if genome.is_empty():
        initialize_genome(hash(String(name)))
    _region_simulation = _get_region_simulation()
    _build_detail_model()
    if _center != null:
        var offset := global_position - _center.global_position
        _orbit_angle = atan2(offset.z, offset.x)

func _process(delta: float) -> void:
    if not is_finite(delta) or delta <= 0.0:
        return
    _visual_simulation_accumulator = minf(_visual_simulation_accumulator + delta, 1.0)
    if _visual_simulation_interval <= 0.0 or _visual_simulation_accumulator >= _visual_simulation_interval:
        var visual_delta := _visual_simulation_accumulator
        _visual_simulation_accumulator = 0.0
        _wing_phase = fposmod(_wing_phase + wing_flap_speed * visual_delta, TAU)
        _animate_wings()
    # Keep flight and physiology catch-up bounded after pauses/hitches.
    _simulation_accumulator = minf(_simulation_accumulator + delta, 1.0)
    if _simulation_interval > 0.0 and _simulation_accumulator < _simulation_interval:
        return
    var step_delta := _simulation_accumulator
    _simulation_accumulator = 0.0
    if _center == null or not is_instance_valid(_center):
        _center = get_node_or_null(orbit_center_path) as Node3D
        if _center == null:
            _center = _find_nearest_beacon()
    if not _advance_physiology(step_delta):
        return
    _sound_avoid_seconds = maxf(_sound_avoid_seconds - step_delta, 0.0)
    var flight_scale := get_flight_speed_scale()
    _orbit_angle = fmod(_orbit_angle + orbit_speed * flight_scale * step_delta, TAU)
    
    _nectar_search_timer = maxf(_nectar_search_timer - step_delta, 0.0)
    _pollination_cooldown = maxf(_pollination_cooldown - step_delta, 0.0)
    if _nectar_target != null and (not is_instance_valid(_nectar_target) or not _nectar_target.has_method("has_nectar") or not bool(_nectar_target.call("has_nectar"))):
        _nectar_target = null
    if nectar_energy <= feeding_threshold and _nectar_target == null and _nectar_search_timer <= 0.0:
        _nectar_search_timer = 2.0
        _nectar_target = _find_nectar_target()
    if _nectar_target != null and is_instance_valid(_nectar_target):
        var nectar_delta := _wrapped_delta_to(_nectar_target.global_position)
        if nectar_delta.length() <= feeding_distance:
            var collected := float(_nectar_target.call("collect_nectar", 1.0))
            if collected > 0.0:
                nectar_energy = minf(nectar_energy + collected * maxf(nectar_energy_gain, 0.0), max_nectar_energy)
                _pollinate_from_resource(_nectar_target)
            _nectar_target = null
            return
        var approach_position := global_position + nectar_delta.normalized() * maxf(flight_speed, 0.0) * flight_scale * step_delta
        global_position = _wrap_position(approach_position)
        look_at(global_position + nectar_delta, Vector3.UP)
        return
    var anchor := _center.global_position if _center != null else _orbit_origin
    var center := anchor + Vector3.UP * 0.15
    var next_position := center + Vector3(cos(_orbit_angle) * orbit_radius, orbit_height + sin(_orbit_angle * 2.0) * 0.18, sin(_orbit_angle) * orbit_radius)
    if _sound_avoid_seconds > 0.0 and _sound_avoid_direction.length_squared() > 0.01:
        var avoidance_weight := clampf(_sound_avoid_seconds / 5.0, 0.0, 1.0)
        next_position += _sound_avoid_direction * (3.5 * avoidance_weight)
        next_position.y += 0.65 * avoidance_weight
    var world := get_tree().get_first_node_in_group("planetary_world")
    if world != null and world.has_method("wrap_coordinate"):
        next_position.x = float(world.call("wrap_coordinate", next_position.x))
        next_position.z = float(world.call("wrap_coordinate", next_position.z))
    global_position = next_position
    look_at(center, Vector3.UP)
 
## Moths break their normal beacon orbit when a nearby loud stimulus is heard.
## The avoidance vector is persisted so loading does not snap them back mid-flight.
func receive_sound_event(source_position: Vector3, intensity: float, kind: StringName = &"movement") -> void:
    if not is_finite(source_position.x) or not is_finite(source_position.y) or not is_finite(source_position.z) or not is_finite(intensity):
        return
    var strength := clampf(intensity, 0.0, 1.0)
    if strength < 0.22 or health <= 0.0:
        return
    var toward_source := _wrapped_delta_to(source_position)
    if toward_source.length() < 0.1:
        return
    _sound_avoid_direction = Vector3(-toward_source.x, 0.0, -toward_source.z).normalized()
    _sound_avoid_seconds = maxf(_sound_avoid_seconds, 2.5 + strength * 3.5)

func _deposit_carcass_detritus(amount: float) -> void:
    if _carcass_deposited:
        return
    _carcass_deposited = true
    var simulation := _get_region_simulation()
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

func get_genetic_climate_fitness(temperature: float, moisture: float) -> float:
    var thermal_target := clampf((temperature + 10.0) / 50.0, 0.0, 1.0)
    var moisture_target := clampf(moisture, 0.0, 1.0)
    var thermal_error := absf(float(_phenotype.get("thermal", 0.5)) - thermal_target)
    var moisture_error := absf(float(_phenotype.get("moisture", 0.5)) - moisture_target)
    return clampf(1.0 - (thermal_error * 0.55 + moisture_error * 0.45), 0.0, 1.0)

func get_regional_climate_fitness() -> float:
    if _region_simulation == null or not is_instance_valid(_region_simulation):
        _region_simulation = _get_region_simulation()
    if _region_simulation == null or not _region_simulation.has_method("region_key_for_position") or not _region_simulation.has_method("get_species_climate_fitness"):
        return 1.0
    var region_key := String(_region_simulation.call("region_key_for_position", global_position))
    var regional_fit := clampf(float(_region_simulation.call("get_species_climate_fitness", region_key, &"moth")), 0.0, 1.0)
    var region_state: Variant = _region_simulation.call("get_region_state", region_key) if _region_simulation.has_method("get_region_state") else {}
    if typeof(region_state) != TYPE_DICTIONARY:
        return regional_fit
    var genetic_fit := get_genetic_climate_fitness(float(region_state.get("temperature", 20.0)), float(region_state.get("moisture", 0.5)))
    return regional_fit * lerpf(0.7, 1.0, genetic_fit)

func get_flight_speed_scale() -> float:
    var energy_scale := lerpf(0.55, 1.0, clampf(nectar_energy / maxf(max_nectar_energy, 0.001), 0.0, 1.0))
    var age_scale := 0.8 if get_life_stage() == &"senescent" else 1.0
    var climate_scale := lerpf(0.75, 1.1, get_regional_climate_fitness())
    var mobility := float(_phenotype.get("mobility", 0.5))
    return energy_scale * age_scale * climate_scale * lerpf(0.85, 1.15, mobility)

func _advance_physiology(delta: float) -> bool:
    var step := maxf(delta, 0.0)
    if step <= 0.0:
        return health > 0.0
    age_seconds += step
    reproduction_cooldown = maxf(reproduction_cooldown - step, 0.0)
    var climate_fitness := get_regional_climate_fitness()
    var resilience := float(_phenotype.get("resilience", 0.5))
    var metabolism_scale := lerpf(1.15, 0.85, resilience)
    var climate_cost_scale := lerpf(1.25, 0.85, climate_fitness)
    nectar_energy = clampf(nectar_energy - maxf(nectar_energy_decay_per_second, 0.0) * metabolism_scale * climate_cost_scale * step, 0.0, max_nectar_energy)
    if nectar_energy <= 0.001:
        health = maxf(health - maxf(starvation_damage_per_second, 0.0) * step, 0.0)
    elif nectar_energy >= health_recovery_energy_threshold:
        health = minf(health + maxf(health_recovery_per_second, 0.0) * step * lerpf(0.5, 1.0, climate_fitness), max_health)
    if age_seconds >= senescence_age_seconds:
        health = maxf(health - maxf(senescence_damage_per_second, 0.0) * step, 0.0)
    if health <= 0.0:
        _deposit_carcass_detritus(0.02)
        queue_free()
        return false
    return true

func _get_region_simulation() -> Node:
    if _region_simulation != null and is_instance_valid(_region_simulation):
        return _region_simulation
    if not is_inside_tree():
        return null
    var scene_tree := get_tree()
    if scene_tree == null or scene_tree.root == null:
        return null
    _region_simulation = scene_tree.root.get_node_or_null("RegionSimulation")
    return _region_simulation

func _find_nectar_target() -> Node3D:
    var nearest: Node3D
    var nearest_distance := maxf(nectar_search_radius, 0.0)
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
        if not resource.has_method("collect_nectar") or not resource.has_method("has_nectar") or not bool(resource.call("has_nectar")):
            continue
        var distance := _wrapped_delta_to(resource.global_position).length()
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = resource
    return nearest

func _pollinate_from_resource(resource: Node3D) -> void:
    if resource == null or not is_instance_valid(resource):
        return
    var species_id := StringName(resource.get("flora_species_id"))
    if species_id == &"":
        return
    if _pollen_species_id == species_id and _pollination_cooldown <= 0.0 and _region_simulation != null:
        var region_key := String(_region_simulation.call("region_key_for_position", resource.global_position))
        var pollination_fitness := 1.0
        if _region_simulation.has_method("get_species_climate_fitness"):
            pollination_fitness = clampf(float(_region_simulation.call("get_species_climate_fitness", region_key, &"moth")), 0.0, 1.0)
        var resilience := float(_phenotype.get("resilience", 0.5))
        var adapted_seed_amount := maxf(pollination_seed_amount, 0.0) * lerpf(0.75, 1.15, pollination_fitness) * lerpf(0.9, 1.1, resilience)
        _region_simulation.call("add_seed_bank", region_key, species_id, adapted_seed_amount)
        _pollination_cooldown = maxf(pollination_cooldown_seconds, 0.0)
    _pollen_species_id = species_id

func _wrapped_delta_to(target: Vector3) -> Vector3:
    var world := get_tree().get_first_node_in_group("planetary_world")
    if world != null and world.has_method("wrapped_delta"):
        var wrapped_delta: Vector3 = world.call("wrapped_delta", global_position, target)
        return wrapped_delta
    return target - global_position

func _wrap_position(position: Vector3) -> Vector3:
    var wrapped := position
    var world := get_tree().get_first_node_in_group("planetary_world")
    if world != null and world.has_method("wrap_coordinate"):
        wrapped.x = float(world.call("wrap_coordinate", wrapped.x))
        wrapped.z = float(world.call("wrap_coordinate", wrapped.z))
    return wrapped

func _animate_wings() -> void:
    var flap := 0.72 + sin(_wing_phase) * 0.18
    var left_wing := get_node_or_null("LeftWing") as Node3D
    var right_wing := get_node_or_null("RightWing") as Node3D
    if left_wing != null:
        left_wing.scale.y = flap
    if right_wing != null:
        right_wing.scale.y = flap

func _find_nearest_beacon() -> Node3D:
    var nearest: Node3D
    var nearest_distance := INF
    for candidate in get_tree().get_nodes_in_group("field_beacons"):
        var beacon := candidate as Node3D
        if beacon == null:
            continue
        var world := get_tree().get_first_node_in_group("planetary_world")
        var distance: float
        if world != null and world.has_method("wrapped_distance"):
            distance = float(world.call("wrapped_distance", global_position, beacon.global_position))
        else:
            distance = global_position.distance_to(beacon.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = beacon
    return nearest

func _build_detail_model() -> void:
    var glow_material := StandardMaterial3D.new()
    glow_material.albedo_color = Color(0.95, 0.65, 0.16, 1)
    glow_material.emission_enabled = true
    glow_material.emission = Color(1.0, 0.28, 0.04, 1)
    glow_material.emission_energy_multiplier = 3.5
    var wing_material := StandardMaterial3D.new()
    wing_material.albedo_color = Color(0.18, 0.72, 0.82, 0.72)
    wing_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    wing_material.emission_enabled = true
    wing_material.emission = Color(0.08, 0.45, 0.9, 1)
    wing_material.emission_energy_multiplier = 2.2
    if get_node_or_null("Body") == null:
        var body := MeshInstance3D.new()
        body.name = "Body"
        var body_mesh := SphereMesh.new()
        body_mesh.radius = 0.18
        body_mesh.height = 0.36
        body.mesh = body_mesh
        body.material_override = glow_material
        add_child(body)
    for wing_name in ["LeftWing", "RightWing"]:
        if get_node_or_null(wing_name) != null:
            continue
        var wing := MeshInstance3D.new()
        wing.name = wing_name
        var wing_mesh := BoxMesh.new()
        wing_mesh.size = Vector3(0.5, 0.05, 0.22)
        wing.mesh = wing_mesh
        wing.material_override = wing_material
        wing.position = Vector3(-0.25 if wing_name == "LeftWing" else 0.25, 0.0, 0.0)
        add_child(wing)
    if get_node_or_null("Glow") == null:
        var glow := OmniLight3D.new()
        glow.name = "Glow"
        glow.light_color = Color(1.0, 0.48, 0.08, 1.0)
        glow.light_energy = 0.7
        glow.omni_range = 2.4
        add_child(glow)
    for side in [-1.0, 1.0]:
        var antenna := MeshInstance3D.new()
        antenna.name = "Antenna_%s" % side
        var antenna_mesh := CylinderMesh.new()
        antenna_mesh.top_radius = 0.018
        antenna_mesh.bottom_radius = 0.025
        antenna_mesh.height = 0.28
        antenna.mesh = antenna_mesh
        antenna.material_override = wing_material
        antenna.position = Vector3(side * 0.08, 0.17, -0.12)
        antenna.rotation_degrees = Vector3(0, 0, side * 22.0)
        add_child(antenna)
        var tip := OmniLight3D.new()
        tip.light_color = Color(0.1, 0.75, 1.0, 1)
        tip.light_energy = 0.18
        tip.omni_range = 0.8
        tip.position = Vector3(side * 0.14, 0.29, -0.12)
        add_child(tip)
