class_name SeedriftPhysicalMaterialLibrary
extends RefCounted
## Shared physical surface definitions consumed by terrain sampling and audio.
## Values are normalized material descriptors, not claims of measured real-world
## constants. They provide a consistent relative model for gameplay synthesis.

const PROFILES := {
	&"organic": {"density": 520.0, "hardness": 0.16, "roughness": 0.88, "porosity": 0.72, "elasticity": 0.22, "damping": 0.84, "friction": 0.92, "water_content": 0.18, "grain_size": 0.62, "resonance_hz": 92.0},
	&"dry_soil": {"density": 1480.0, "hardness": 0.30, "roughness": 0.78, "porosity": 0.48, "elasticity": 0.18, "damping": 0.72, "friction": 0.82, "water_content": 0.04, "grain_size": 0.72, "resonance_hz": 128.0},
	&"wet_soil": {"density": 1760.0, "hardness": 0.38, "roughness": 0.66, "porosity": 0.34, "elasticity": 0.12, "damping": 0.88, "friction": 0.68, "water_content": 0.72, "grain_size": 0.42, "resonance_hz": 74.0},
	&"stone": {"density": 2650.0, "hardness": 0.86, "roughness": 0.54, "porosity": 0.08, "elasticity": 0.34, "damping": 0.22, "friction": 0.74, "water_content": 0.02, "grain_size": 0.24, "resonance_hz": 184.0},
	&"crystal": {"density": 2920.0, "hardness": 0.94, "roughness": 0.28, "porosity": 0.02, "elasticity": 0.52, "damping": 0.12, "friction": 0.48, "water_content": 0.0, "grain_size": 0.08, "resonance_hz": 620.0},
	&"metal": {"density": 7850.0, "hardness": 0.91, "roughness": 0.32, "porosity": 0.0, "elasticity": 0.68, "damping": 0.08, "friction": 0.42, "water_content": 0.0, "grain_size": 0.02, "resonance_hz": 238.0},
	&"water": {"density": 1000.0, "hardness": 0.0, "roughness": 0.12, "porosity": 1.0, "elasticity": 0.04, "damping": 0.94, "friction": 0.22, "water_content": 1.0, "grain_size": 0.9, "resonance_hz": 58.0},
	&"ice": {"density": 917.0, "hardness": 0.62, "roughness": 0.18, "porosity": 0.01, "elasticity": 0.72, "damping": 0.16, "friction": 0.16, "water_content": 0.0, "grain_size": 0.04, "resonance_hz": 410.0}
}


# Reusable granular definitions. Regional records store only a profile ID and
# aggregate state; individual grains are never represented as scene objects.
const GRANULAR_PROFILES := {
	&"fine_sand": {"density": 1600.0, "grain_min_mm": 0.08, "grain_max_mm": 0.35, "cohesion": 0.08, "friction_angle_deg": 31.0, "porosity": 0.42, "repose_angle_deg": 30.0, "wind_susceptibility": 0.88, "water_sensitivity": 0.82, "erosion_resistance": 0.18},
	&"coarse_sand": {"density": 1720.0, "grain_min_mm": 0.35, "grain_max_mm": 2.0, "cohesion": 0.12, "friction_angle_deg": 35.0, "porosity": 0.38, "repose_angle_deg": 34.0, "wind_susceptibility": 0.54, "water_sensitivity": 0.58, "erosion_resistance": 0.34},
	&"silt": {"density": 1450.0, "grain_min_mm": 0.002, "grain_max_mm": 0.08, "cohesion": 0.34, "friction_angle_deg": 27.0, "porosity": 0.48, "repose_angle_deg": 26.0, "wind_susceptibility": 0.72, "water_sensitivity": 0.96, "erosion_resistance": 0.12},
	&"gravel": {"density": 1900.0, "grain_min_mm": 2.0, "grain_max_mm": 64.0, "cohesion": 0.04, "friction_angle_deg": 39.0, "porosity": 0.34, "repose_angle_deg": 38.0, "wind_susceptibility": 0.04, "water_sensitivity": 0.22, "erosion_resistance": 0.72},
	&"volcanic_ash": {"density": 900.0, "grain_min_mm": 0.01, "grain_max_mm": 2.0, "cohesion": 0.10, "friction_angle_deg": 29.0, "porosity": 0.62, "repose_angle_deg": 28.0, "wind_susceptibility": 0.94, "water_sensitivity": 0.90, "erosion_resistance": 0.10},
	&"salt_grains": {"density": 1500.0, "grain_min_mm": 0.1, "grain_max_mm": 1.5, "cohesion": 0.06, "friction_angle_deg": 32.0, "porosity": 0.40, "repose_angle_deg": 31.0, "wind_susceptibility": 0.78, "water_sensitivity": 1.0, "erosion_resistance": 0.16},
	&"snow_granules": {"density": 420.0, "grain_min_mm": 0.2, "grain_max_mm": 5.0, "cohesion": 0.26, "friction_angle_deg": 33.0, "porosity": 0.58, "repose_angle_deg": 32.0, "wind_susceptibility": 0.66, "water_sensitivity": 0.74, "erosion_resistance": 0.24}
}

static func has_granular_profile(profile_id: StringName) -> bool:
	return GRANULAR_PROFILES.has(profile_id)

static func get_granular_profile(profile_id: StringName) -> Dictionary:
	var profile: Dictionary = GRANULAR_PROFILES.get(profile_id, GRANULAR_PROFILES[&"fine_sand"])
	return profile.duplicate(true)

## Selects a reusable sediment definition from coarse environmental signals.
## This is a regional substrate classification, not a per-grain simulation.
static func resolve_granular_profile(sample: Dictionary) -> StringName:
	var biome := int(sample.get("biome_index", 0))
	var moisture := clampf(float(sample.get("moisture", 0.5)), 0.0, 1.0)
	var temperature := clampf(float(sample.get("temperature", 0.5)), 0.0, 1.0)
	var material := StringName(sample.get("surface_material", &"dry_soil"))
	if temperature < 0.18:
		return &"snow_granules"
	if biome == 6 or biome == 8:
		return &"salt_grains" if biome == 6 else &"coarse_sand"
	if biome == 5:
		return &"volcanic_ash"
	if material == &"stone":
		return &"gravel"
	if moisture > 0.72:
		return &"silt"
	return &"fine_sand"

static func get_profile(material_id: StringName) -> Dictionary:
	var profile: Dictionary = PROFILES.get(material_id, PROFILES[&"dry_soil"])
	return profile.duplicate(true)

## Resolve a deterministic gameplay surface from the same climate/geology sample
## used by terrain. Biome indices follow SeedriftPlanetSampler.BIOME_COUNT.
static func resolve_surface(sample: Dictionary) -> StringName:
	var depth := maxf(float(sample.get("ocean_depth", 0.0)), 0.0)
	var temperature := clampf(float(sample.get("temperature", 0.5)), 0.0, 1.0)
	var moisture := clampf(float(sample.get("moisture", 0.5)), 0.0, 1.0)
	var elevation := clampf(float(sample.get("elevation_band", 0.5)), 0.0, 1.0)
	var biome := int(sample.get("biome_index", 0))
	if depth > 0.08:
		return &"water"
	if temperature < 0.20 and elevation > 0.45:
		return &"ice"
	if biome == 11 or (biome == 4 and float(sample.get("cave_signal", 0.0)) > 0.72):
		return &"crystal"
	if biome == 2 or biome == 3 or biome == 7 or elevation > 0.82:
		return &"stone"
	if moisture > 0.68:
		return &"wet_soil"
	if biome == 0 or biome == 1 or biome == 4 or biome == 5 or biome == 8:
		return &"organic"
	return &"dry_soil"
