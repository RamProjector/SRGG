class_name SeedriftImplicitPlanetField
extends RefCounted
## Read-only radial implicit-field adapter over the existing deterministic sampler.
## The scalar is a radial surface residual, not a Euclidean signed-distance field.

const PlanetSampler := preload("res://scripts/world/planet_sampler.gd")

var sampler: SeedriftPlanetSampler
var planet_radius: float
var elevation_scale: float

func _init(
	world_seed: int = SeedriftPlanetSampler.DEFAULT_SEED,
	world_generation_version: int = SeedriftPlanetSampler.CURRENT_GENERATION_VERSION,
	world_radius: float = 6.2,
	world_elevation_scale: float = 0.32
) -> void:
	planet_radius = maxf(world_radius, 0.001)
	elevation_scale = world_elevation_scale
	sampler = PlanetSampler.new(world_seed, world_generation_version)

## Samples the immutable procedural baseline using the same angular convention as
## SeedriftPlanetSampler. The returned environmental values are unchanged.
func sample_surface_direction(direction: Vector3) -> Dictionary:
	if not _is_finite_vector(direction):
		return {}
	var length_squared := direction.length_squared()
	if not is_finite(length_squared):
		return {}
	var normalized_direction := direction / sqrt(length_squared) if length_squared > 0.000001 else Vector3.UP
	var longitude := atan2(normalized_direction.z, normalized_direction.x)
	var latitude := asin(clampf(normalized_direction.y, -1.0, 1.0))
	return sampler.sample(longitude, latitude)

## Evaluates the radial implicit surface residual at a world-local point.
## Values below zero are inside; values above zero are outside.
## This is deliberately not named or advertised as a true SDF.
func evaluate(position: Vector3) -> Dictionary:
	if not _is_finite_vector(position):
		return {}
	var radial_distance := position.length()
	if not is_finite(radial_distance):
		return {}
	var direction := position / radial_distance if radial_distance > 0.000001 else Vector3.UP
	var surface_sample := sample_surface_direction(direction)
	if surface_sample.is_empty():
		return {}
	var surface_radius := planet_radius + float(surface_sample.get("elevation", 0.0)) * elevation_scale
	var result := surface_sample.duplicate()
	result["radial_distance"] = radial_distance
	result["surface_radius"] = surface_radius
	result["field_value"] = radial_distance - surface_radius
	return result

func _is_finite_vector(value: Vector3) -> bool:
	return is_finite(value.x) and is_finite(value.y) and is_finite(value.z)
