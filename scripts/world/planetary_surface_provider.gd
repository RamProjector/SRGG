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
