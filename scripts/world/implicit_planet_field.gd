class_name SeedriftImplicitPlanetField
extends RefCounted
## Read-only radial implicit-field adapter over the existing deterministic sampler.
## The scalar is a radial surface residual, not a Euclidean signed-distance field.

const PlanetSampler := preload("res://scripts/world/planet_sampler.gd")
const DEFAULT_PLANET_RADIUS := 18.0
const DEFAULT_ELEVATION_SCALE := 0.18
const MIN_PLANET_RADIUS := 0.001
const MAX_ELEVATION_SCALE := 10.0

var sampler: SeedriftPlanetSampler
var planet_radius: float
var elevation_scale: float

func _init(
	world_seed: int = SeedriftPlanetSampler.DEFAULT_SEED,
	world_generation_version: int = SeedriftPlanetSampler.CURRENT_GENERATION_VERSION,
	world_radius: float = DEFAULT_PLANET_RADIUS,
	world_elevation_scale: float = DEFAULT_ELEVATION_SCALE
) -> void:
	planet_radius = world_radius if is_finite(world_radius) and world_radius >= MIN_PLANET_RADIUS else DEFAULT_PLANET_RADIUS
	elevation_scale = clampf(world_elevation_scale, 0.0, MAX_ELEVATION_SCALE) if is_finite(world_elevation_scale) else DEFAULT_ELEVATION_SCALE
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


## Applies the currently supported displacement journal to the radial field.
## Topology-changing record kinds remain inert until their field semantics are validated.
func evaluate_with_journal(position: Vector3, edit_journal: SeedriftTerrainEditJournal) -> Dictionary:
	if edit_journal == null:
		return {}
	var result := evaluate(position)
	if result.is_empty():
		return result
	var displacement := edit_journal.evaluate_displacement(position)
	result["edit_displacement"] = displacement
	result["surface_radius"] = float(result["surface_radius"]) + displacement
	result["field_value"] = float(result["field_value"]) - displacement
	result["journal_revision"] = edit_journal.get_revision()
	return result


func _is_finite_vector(value: Vector3) -> bool:
	return is_finite(value.x) and is_finite(value.y) and is_finite(value.z)
