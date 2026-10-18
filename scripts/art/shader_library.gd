class_name SeedriftShaderLibrary
extends RefCounted
## Central registry for Seedrift's custom shaders.
##
## Every shader in `res://shaders/` is exposed through a typed factory here so
## gameplay code never hand-builds a ShaderMaterial or guesses a uniform name.
## All shaders ship a mobile-safe variant (no texture fetches, vertex-stage
## motion, single emissive term) and are safe under the GL Compatibility
## renderer used by this project.
##
## Usage:
##     var mat := SeedriftShaderLibrary.terrain_material()
##     mat.set_shader_parameter("night_glow", 0.4)

const TERRAIN_BIOME := preload("res://shaders/terrain_biome.gdshader")
const CREATURE_EMISSIVE := preload("res://shaders/creature_emissive.gdshader")
const WATER_POOL := preload("res://shaders/water_pool.gdshader")
const REED_WIND := preload("res://shaders/reed_wind.gdshader")
const SPORE_MOTE := preload("res://shaders/spore_mote.gdshader")
const DISSOLVE := preload("res://shaders/dissolve.gdshader")
const SCAN_RETICLE := preload("res://shaders/scan_reticle.gdshader")

## Terrain material for clipmap rings and cube-sphere tiles.
## `tint` multiplies the sampler-driven vertex colours.
static func terrain_material(tint: Color = Color.WHITE) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = TERRAIN_BIOME
	material.set_shader_parameter("base_tint", tint)
	material.set_shader_parameter("biome_blend_sharpness", 2.0)
	material.set_shader_parameter("detail_fade_start", 18.0)
	material.set_shader_parameter("detail_fade_end", 46.0)
	material.set_shader_parameter("slope_rock_start", 0.55)
	material.set_shader_parameter("rock_tint", Color(0.09, 0.13, 0.16, 1.0))
	material.set_shader_parameter("emissive_tint", Color(0.10, 0.90, 0.80, 1.0))
	material.set_shader_parameter("emissive_strength", 0.12)
	material.set_shader_parameter("night_glow", 0.0)
	return material

## Emissive material for creature crystal parts, antlers, wings and shards.
static func creature_material(albedo: Color, emission: Color, energy: float = 2.0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = CREATURE_EMISSIVE
	material.set_shader_parameter("albedo_color", albedo)
	material.set_shader_parameter("emissive_color", emission)
	material.set_shader_parameter("emissive_energy", energy)
	material.set_shader_parameter("rim_strength", 1.2)
	material.set_shader_parameter("rim_power", 3.0)
	material.set_shader_parameter("pulse_speed", 1.5)
	material.set_shader_parameter("pulse_amount", 0.25)
	material.set_shader_parameter("night_boost", 0.0)
	return material

## Luminous pool / water material.
static func water_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = WATER_POOL
	material.set_shader_parameter("shallow_color", Color(0.04, 0.42, 0.50, 0.72))
	material.set_shader_parameter("deep_color", Color(0.01, 0.12, 0.24, 0.90))
	material.set_shader_parameter("glow_color", Color(0.02, 0.75, 0.85, 1.0))
	material.set_shader_parameter("wave_speed", 0.6)
	material.set_shader_parameter("wave_scale", 2.5)
	material.set_shader_parameter("wave_height", 0.06)
	material.set_shader_parameter("glow_energy", 1.2)
	material.set_shader_parameter("fresnel_power", 3.0)
	return material

## Wind-swayed reed material.
static func reed_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = REED_WIND
	material.set_shader_parameter("base_color", Color(0.08, 0.46, 0.42, 1.0))
	material.set_shader_parameter("tip_color", Color(0.18, 0.95, 0.76, 1.0))
	material.set_shader_parameter("wind_strength", 0.18)
	material.set_shader_parameter("wind_speed", 1.6)
	material.set_shader_parameter("wind_frequency", 0.7)
	material.set_shader_parameter("height_falloff", 1.4)
	material.set_shader_parameter("tip_glow", 0.35)
	return material

## Additive spore-mote billboard material.
static func spore_material(color: Color = Color(0.25, 0.08, 0.85, 1.0), energy: float = 1.4) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SPORE_MOTE
	material.set_shader_parameter("mote_color", color)
	material.set_shader_parameter("mote_energy", energy)
	material.set_shader_parameter("softness", 0.6)
	material.set_shader_parameter("flicker_speed", 2.0)
	material.set_shader_parameter("flicker_amount", 0.3)
	return material

## Dissolve material for scan/sample materialisation and structure placement.
static func dissolve_material(base: Color = Color(0.10, 0.30, 0.30, 1.0)) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = DISSOLVE
	material.set_shader_parameter("base_color", base)
	material.set_shader_parameter("edge_color", Color(1.0, 0.30, 0.0, 1.0))
	material.set_shader_parameter("dissolve_amount", 0.0)
	material.set_shader_parameter("edge_width", 0.06)
	material.set_shader_parameter("noise_scale", 6.0)
	material.set_shader_parameter("edge_energy", 3.0)
	return material

## Additive scan-reticle material.
static func reticle_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SCAN_RETICLE
	material.set_shader_parameter("ring_color", Color(0.35, 1.0, 0.86, 1.0))
	material.set_shader_parameter("ring_radius", 0.42)
	material.set_shader_parameter("ring_width", 0.06)
	material.set_shader_parameter("progress", 0.0)
	material.set_shader_parameter("energy", 1.6)
	material.set_shader_parameter("spin_speed", 1.2)
	return material

## Returns the shader resource for a stable id, or null when unknown.
static func get_shader(shader_id: StringName) -> Shader:
	match shader_id:
		&"terrain_biome":
			return TERRAIN_BIOME
		&"creature_emissive":
			return CREATURE_EMISSIVE
		&"water_pool":
			return WATER_POOL
		&"reed_wind":
			return REED_WIND
		&"spore_mote":
			return SPORE_MOTE
		&"dissolve":
			return DISSOLVE
		&"scan_reticle":
			return SCAN_RETICLE
	return null

## All shader ids shipped by the library, for validation tooling.
static func shader_ids() -> Array[StringName]:
	return [&"terrain_biome", &"creature_emissive", &"water_pool", &"reed_wind", &"spore_mote", &"dissolve", &"scan_reticle"]
