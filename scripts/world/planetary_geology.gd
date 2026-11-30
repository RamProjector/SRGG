class_name SeedriftPlanetaryGeology
extends RefCounted
## Deterministic spherical plate field. This is a static tectonic boundary model:
## it generates plate identity, relative motion, uplift, rifting and volcanism
## signals from the world seed; it does not simulate geological time.

const PLATE_COUNT := 14
const BOUNDARY_WIDTH_RADIANS := 0.24
const VELOCITY_SCALE := 1000.0

var _plates: Array[Dictionary] = []

func _init(world_seed: int) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = int(world_seed) ^ 0x5F3759DF
    for plate_index in range(PLATE_COUNT):
        var latitude_sine := rng.randf_range(-1.0, 1.0)
        var azimuth := rng.randf_range(0.0, TAU)
        var horizontal_radius := sqrt(maxf(1.0 - latitude_sine * latitude_sine, 0.0))
        var center := Vector3(cos(azimuth) * horizontal_radius, latitude_sine, sin(azimuth) * horizontal_radius)
        var raw_velocity := Vector3(
            rng.randf_range(-1.0, 1.0),
            rng.randf_range(-1.0, 1.0),
            rng.randf_range(-1.0, 1.0)
        )
        var tangent_velocity := raw_velocity - center * raw_velocity.dot(center)
        if tangent_velocity.length_squared() < 0.001:
            tangent_velocity = center.cross(Vector3.UP)
        if tangent_velocity.length_squared() < 0.001:
            tangent_velocity = center.cross(Vector3.RIGHT)
        var velocity := tangent_velocity.normalized() * rng.randf_range(0.00035, 0.0011)
        _plates.append({
            "id": plate_index,
            "center": center,
            "velocity": velocity,
            "continental": rng.randf() < 0.43,
            "crust_age": rng.randf(),
        })

func sample(direction: Vector3) -> Dictionary:
    if _plates.size() < 2:
        return _neutral_sample()
    var point := direction.normalized()
    if point.length_squared() < 0.001:
        point = Vector3.UP
    var nearest_index := -1
    var second_index := -1
    var nearest_dot := -2.0
    var second_dot := -2.0
    for index in range(_plates.size()):
        var plate: Dictionary = _plates[index]
        var plate_center: Vector3 = plate["center"]
        var alignment: float = point.dot(plate_center)
        if alignment > nearest_dot:
            second_dot = nearest_dot
            second_index = nearest_index
            nearest_dot = alignment
            nearest_index = index
        elif alignment > second_dot:
            second_dot = alignment
            second_index = index
    if nearest_index < 0 or second_index < 0:
        return _neutral_sample()
    var first: Dictionary = _plates[nearest_index]
    var second: Dictionary = _plates[second_index]
    var first_distance := acos(clampf(nearest_dot, -1.0, 1.0))
    var second_distance := acos(clampf(second_dot, -1.0, 1.0))
    var boundary_strength := clampf(1.0 - maxf(second_distance - first_distance, 0.0) / BOUNDARY_WIDTH_RADIANS, 0.0, 1.0)
    var first_center: Vector3 = first["center"]
    var second_center: Vector3 = second["center"]
    var boundary_normal: Vector3 = (second_center - first_center).normalized()
    boundary_normal = (boundary_normal - point * boundary_normal.dot(point)).normalized()
    if boundary_normal.length_squared() < 0.001:
        boundary_normal = point.cross(Vector3.UP).normalized()
    if boundary_normal.length_squared() < 0.001:
        boundary_normal = point.cross(Vector3.RIGHT).normalized()
    var first_velocity: Vector3 = first["velocity"]
    var second_velocity: Vector3 = second["velocity"]
    first_velocity -= point * first_velocity.dot(point)
    second_velocity -= point * second_velocity.dot(point)
    var relative_velocity := second_velocity - first_velocity
    var normal_speed := relative_velocity.dot(boundary_normal) * VELOCITY_SCALE
    var tangent_axis := boundary_normal.cross(point).normalized()
    var convergence := clampf(normal_speed, 0.0, 1.0) * boundary_strength
    var divergence := clampf(-normal_speed, 0.0, 1.0) * boundary_strength
    var transform_motion := clampf(absf(relative_velocity.dot(tangent_axis)) * VELOCITY_SCALE, 0.0, 1.0) * boundary_strength
    var continental_mix := ((1.0 if bool(first["continental"]) else 0.0) + (1.0 if bool(second["continental"]) else 0.0)) * 0.5
    var oceanic_mix := 1.0 - continental_mix
    var uplift := convergence * lerpf(0.22, 0.78, continental_mix)
    var trench := convergence * oceanic_mix * 0.58
    var rift := divergence * 0.34
    var volcanism := clampf((convergence * 0.62 + divergence * 0.92) * (0.45 + oceanic_mix * 0.35), 0.0, 1.0)
    var boundary_type := &"stable"
    if convergence > divergence and convergence > transform_motion:
        boundary_type = &"convergent"
    elif divergence > convergence and divergence > transform_motion:
        boundary_type = &"divergent"
    elif transform_motion > 0.08:
        boundary_type = &"transform"
    return {
        "plate_id": int(first["id"]),
        "boundary_plate_id": int(second["id"]),
        "crust_type": &"continental" if bool(first["continental"]) else &"oceanic",
        "crust_age": float(first["crust_age"]),
        "boundary_strength": boundary_strength,
        "boundary_type": boundary_type,
        "convergence": convergence,
        "divergence": divergence,
        "transform_motion": transform_motion,
        "uplift": uplift,
        "trench": trench,
        "rift": rift,
        "volcanism": volcanism,
    }

func _neutral_sample() -> Dictionary:
    return {
        "plate_id": 0,
        "boundary_plate_id": 0,
        "crust_type": &"continental",
        "crust_age": 0.5,
        "boundary_strength": 0.0,
        "boundary_type": &"stable",
        "convergence": 0.0,
        "divergence": 0.0,
        "transform_motion": 0.0,
        "uplift": 0.0,
        "trench": 0.0,
        "rift": 0.0,
        "volcanism": 0.0,
    }
