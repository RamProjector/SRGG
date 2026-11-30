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
