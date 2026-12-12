class_name SeedriftPlanetarySurfaceProvider
extends RefCounted
## Stable sampling boundary for the current planar planetary clipmap.
## This adapter deliberately preserves the existing angular sampler mapping;
## it does not claim to evaluate the separate radial implicit field.

const PlanetSampler := preload("res://scripts/world/planet_sampler.gd")

var sampler: SeedriftPlanetSampler
var playable_extent: float

func _init(
    world_seed: int = SeedriftPlanetSampler.DEFAULT_SEED,
    world_generation_version: int = SeedriftPlanetSampler.CURRENT_GENERATION_VERSION,
    world_playable_extent: float = 18.0
) -> void:
    playable_extent = world_playable_extent if is_finite(world_playable_extent) and world_playable_extent > 0.001 else 18.0
    sampler = PlanetSampler.new(world_seed, world_generation_version)


## Samples the same wrapped X/Z surface domain used by the legacy clipmap.
## Valid inputs preserve the exact longitude/latitude conversion and sampler output.
func sample_world_xz(x: float, z: float) -> Dictionary:
    if not is_finite(x) or not is_finite(z):
        return {}
    var wrapped_x := _wrap_surface_coordinate(x)
    var wrapped_z := _wrap_surface_coordinate(z)
    var longitude: float = wrapped_x / max(playable_extent, 0.001) * PI
    var latitude: float = wrapped_z / max(playable_extent, 0.001) * (PI * 0.5)
    return sampler.sample(longitude, latitude)


func set_generation(world_seed: int, world_generation_version: int) -> void:
    sampler = PlanetSampler.new(world_seed, world_generation_version)


func set_playable_extent(value: float) -> bool:
    if not is_finite(value) or value <= 0.001:
        return false
    playable_extent = value
    return true


func _wrap_surface_coordinate(value: float) -> float:
    var span := playable_extent * 2.0
    return fposmod(value + playable_extent, span) - playable_extent


## Converts the legacy wrapped planar coordinates to the unit-sphere direction
## used by SeedriftPlanetSampler and SeedriftImplicitPlanetField. This maps
## sample coordinates only; it does not turn the clipmap's planar mesh into a sphere.
func surface_direction_from_world_xz(x: float, z: float) -> Vector3:
    if not is_finite(x) or not is_finite(z):
        return Vector3.ZERO
    var wrapped_x := _wrap_surface_coordinate(x)
    var wrapped_z := _wrap_surface_coordinate(z)
    var longitude: float = wrapped_x / max(playable_extent, 0.001) * PI
    var latitude: float = wrapped_z / max(playable_extent, 0.001) * (PI * 0.5)
    var latitude_cosine := cos(latitude)
    return Vector3(latitude_cosine * cos(longitude), sin(latitude), latitude_cosine * sin(longitude))


## Returns the analytic derivatives of the unit direction with respect to the
## wrapped planar X/Z coordinates. These are coordinate-map derivatives only;
## terrain elevation gradients and the radial surface metric are not included.
func surface_direction_derivatives_from_world_xz(x: float, z: float) -> Dictionary:
    if not is_finite(x) or not is_finite(z):
        return {}
    var wrapped_x := _wrap_surface_coordinate(x)
    var wrapped_z := _wrap_surface_coordinate(z)
    var extent: float = maxf(playable_extent, 0.001)
    var longitude: float = wrapped_x / extent * PI
    var latitude: float = wrapped_z / extent * (PI * 0.5)
    var longitude_scale: float = PI / extent
    var latitude_scale: float = PI / (2.0 * extent)
    var latitude_cosine := cos(latitude)
    var latitude_sine := sin(latitude)
    var longitude_cosine := cos(longitude)
    var longitude_sine := sin(longitude)
    var direction_dx: Vector3 = Vector3(
        -latitude_cosine * longitude_sine,
        0.0,
        latitude_cosine * longitude_cosine
    ) * longitude_scale
    var direction_dz: Vector3 = Vector3(
        -latitude_sine * longitude_cosine,
        latitude_cosine,
        -latitude_sine * longitude_sine
    ) * latitude_scale
    return {
        "direction_dx": direction_dx,
        "direction_dz": direction_dz,
        "longitude_scale": longitude_scale,
        "latitude_scale": latitude_scale,
        "longitude": longitude,
        "latitude": latitude,
    }


## Estimates the radial terrain surface's local first fundamental form.
## Elevation derivatives use central differences in planar coordinates. The
## method rejects the wrapped latitude seam, where the current mapping is
## discontinuous; it does not make that legacy topology suitable for geometry.
func radial_surface_metric_from_world_xz(
    x: float,
    z: float,
    planet_radius: float,
    elevation_scale: float,
    finite_difference_step: float = 0.001
) -> Dictionary:
    if not is_finite(x) or not is_finite(z):
        return {}
    if not is_finite(planet_radius) or planet_radius <= 0.0:
        return {}
    if not is_finite(elevation_scale) or not is_finite(finite_difference_step):
        return {}
    if elevation_scale < 0.0 or finite_difference_step <= 0.0:
        return {}
    var wrapped_z := _wrap_surface_coordinate(z)
    if absf(wrapped_z) + finite_difference_step >= playable_extent:
        return {}
    var sample_x_plus := sample_world_xz(x + finite_difference_step, z)
    var sample_x_minus := sample_world_xz(x - finite_difference_step, z)
    var sample_z_plus := sample_world_xz(x, z + finite_difference_step)
    var sample_z_minus := sample_world_xz(x, z - finite_difference_step)
    if sample_x_plus.is_empty() or sample_x_minus.is_empty() or sample_z_plus.is_empty() or sample_z_minus.is_empty():
        return {}
    var inverse_step := 1.0 / (2.0 * finite_difference_step)
    var elevation_dx := (float(sample_x_plus["elevation"]) - float(sample_x_minus["elevation"])) * inverse_step
    var elevation_dz := (float(sample_z_plus["elevation"]) - float(sample_z_minus["elevation"])) * inverse_step
    var directions := surface_direction_derivatives_from_world_xz(x, z)
    if directions.is_empty():
        return {}
    var direction: Vector3 = surface_direction_from_world_xz(x, z)
    var direction_dx: Vector3 = directions["direction_dx"]
    var direction_dz: Vector3 = directions["direction_dz"]
    var center_sample := sample_world_xz(x, z)
    if center_sample.is_empty():
        return {}
    var radial_distance := planet_radius + float(center_sample["elevation"]) * elevation_scale
    if not is_finite(radial_distance) or radial_distance <= 0.0:
        return {}
    var radius_dx := elevation_scale * elevation_dx
    var radius_dz := elevation_scale * elevation_dz
    var position_dx: Vector3 = direction * radius_dx + direction_dx * radial_distance
    var position_dz: Vector3 = direction * radius_dz + direction_dz * radial_distance
    var metric_xx := position_dx.dot(position_dx)
    var metric_xz := position_dx.dot(position_dz)
    var metric_zz := position_dz.dot(position_dz)
    var determinant := maxf(metric_xx * metric_zz - metric_xz * metric_xz, 0.0)
    return {
        "position": direction * radial_distance,
        "position_dx": position_dx,
        "position_dz": position_dz,
        "elevation_dx": elevation_dx,
        "elevation_dz": elevation_dz,
        "metric_xx": metric_xx,
        "metric_xz": metric_xz,
        "metric_zz": metric_zz,
        "area_scale": sqrt(determinant),
        "finite_difference_step": finite_difference_step,
    }
