class_name SeedriftGrazer
extends CharacterBody3D

func get_persistence_state() -> Dictionary:
    return {
        "state": String(state),
        "state_time": _state_time,
        "home_position": [home_position.x, home_position.y, home_position.z],
        "target_position": [target_position.x, target_position.y, target_position.z],
        "energy": energy,
    }

func restore_persistence_state(data: Dictionary) -> void:
    var saved_state := StringName(data.get("state", "forage"))
    state = saved_state if saved_state in [&"forage", &"alert", &"flee"] else &"forage"
    _state_time = clampf(float(data.get("state_time", 0.0)), 0.0, 3600.0)
    var home: Variant = data.get("home_position", [])
    if typeof(home) == TYPE_ARRAY and home.size() >= 3:
        home_position = Vector3(float(home[0]), float(home[1]), float(home[2]))
    var target: Variant = data.get("target_position", [])
    if typeof(target) == TYPE_ARRAY and target.size() >= 3:
        target_position = Vector3(float(target[0]), float(target[1]), float(target[2]))
    energy = clampf(float(data.get("energy", energy)), 0.0, max_energy)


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
var energy := 100.0
var state: StringName = &"forage"
var home_position := Vector3.ZERO
var target_position := Vector3.ZERO
var _state_time := 0.0
var _player: Node3D
var _simulation_interval := 0.0
var _simulation_accumulator := 0.0
var _forage_target: Node3D
var _forage_search_timer := 0.0
var _forage_cooldown := 0.0

func set_simulation_interval(value: float) -> void:
    var next_interval := maxf(value, 0.0)
    if is_equal_approx(_simulation_interval, next_interval):
        return
    _simulation_interval = next_interval
    _simulation_accumulator = 0.0

func _ready() -> void:
    home_position = global_position
    target_position = home_position
    _player = get_tree().get_first_node_in_group("player") as Node3D
    add_to_group("creatures")

func _physics_process(delta: float) -> void:
    _simulation_accumulator += delta
    if _simulation_interval > 0.0 and _simulation_accumulator < _simulation_interval:
        move_and_slide()
        return
    var step_delta := _simulation_accumulator
    _simulation_accumulator = 0.0
    _state_time += step_delta
    energy = clampf(energy - maxf(energy_decay_per_second, 0.0) * step_delta, 0.0, max_energy)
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
        elif state == &"alert" and _state_time > 2.0:
            state = &"forage"
    if state == &"forage":
        _update_forage_target()
        if _forage_target == null:
            var crowd_direction := _crowd_avoidance_direction()
            if crowd_direction.length() > 0.1:
                target_position = global_position + crowd_direction * 3.0
    if state == &"flee" and _player != null:
        target_position = global_position - player_delta.normalized() * 5.0
        _move_toward_target(flee_speed, step_delta)
        if _wrapped_delta_to(_player.global_position).length() > alert_range * 1.5:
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
                target_position = home_position + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4))
                _state_time = 0.0
    else:
        velocity = velocity.move_toward(Vector3.ZERO, 8.0 * step_delta)
        move_and_slide()

func deter() -> void:
    state = &"flee"
    _state_time = 0.0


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
    for candidate in get_tree().get_nodes_in_group("resource_nodes"):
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

func get_energy_speed_scale() -> float:
    return lerpf(0.55, 1.0, clampf(energy / maxf(max_energy, 0.001), 0.0, 1.0))

func _move_toward_target(speed: float, delta: float) -> void:
    if state == &"forage":
        speed *= get_energy_speed_scale()
    var direction := _wrapped_delta_to(target_position).normalized()
    velocity.x = move_toward(velocity.x, direction.x * speed, 5.0 * delta)
    velocity.z = move_toward(velocity.z, direction.z * speed, 5.0 * delta)
    if direction.length() > 0.1:
        look_at(global_position + Vector3(direction.x, 0, direction.z), Vector3.UP)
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
