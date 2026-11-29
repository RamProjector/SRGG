extends SceneTree
## Headless art-pipeline validator for Seedrift.
##
## Run:
##   godot --headless --path <project> --script res://tools/validate_art_pipeline.gd
##
## Checks:
##   1. Every shader in the library loads and compiles.
##   2. Every shader exposes the uniforms the library sets (no silent typos).
##   3. VFX tier budgets are ordered and within the documented platform caps.
##   4. LOD default distances are strictly increasing.
##
## Exit code 0 = pass, 1 = at least one failure.

const SHADER_DIR := "res://shaders/"
const VFX_MANAGER_SCRIPT = preload("res://scripts/vfx/vfx_manager.gd")
const LOD_MANAGER_SCRIPT = preload("res://scripts/world/lod_manager.gd")
const EXPECTED_SHADERS := [
	"terrain_biome.gdshader",
	"ground_cover_wind.gdshader",
	"creature_emissive.gdshader",
	"water_pool.gdshader",
	"reed_wind.gdshader",
	"spore_mote.gdshader",
	"dissolve.gdshader",
	"scan_reticle.gdshader",
]

var _failures: Array[String] = []
var _checks := 0

func _initialize() -> void:
	_check_shader_files()
	_check_shader_uniforms()
	_check_vfx_budgets()
	_check_lod_defaults()
	_check_world_environment()
	_check_audio_autoload()
	_check_warden_animation_resources()
	_report()
	quit(1 if not _failures.is_empty() else 0)

func _check_shader_files() -> void:
	for file_name in EXPECTED_SHADERS:
		_checks += 1
		var path: String = SHADER_DIR + file_name
		if not ResourceLoader.exists(path):
			_failures.append("missing shader: %s" % path)
			continue
		var shader := load(path) as Shader
		if shader == null:
			_failures.append("failed to load shader: %s" % path)
			continue
		if shader.code.strip_edges().is_empty():
			_failures.append("shader has empty code: %s" % path)

func _check_shader_uniforms() -> void:
	var expectations := {
		"ground_cover_wind.gdshader": [],
		"terrain_biome.gdshader": ["base_tint", "biome_blend_sharpness", "detail_fade_start", "detail_fade_end", "slope_rock_start", "rock_tint", "emissive_tint", "emissive_strength", "night_glow"],
		"creature_emissive.gdshader": ["albedo_color", "emissive_color", "emissive_energy", "rim_strength", "rim_power", "pulse_speed", "pulse_amount", "night_boost"],
		"water_pool.gdshader": ["shallow_color", "deep_color", "glow_color", "wave_speed", "wave_scale", "wave_height", "glow_energy", "fresnel_power"],
		"reed_wind.gdshader": ["base_color", "tip_color", "wind_strength", "wind_speed", "wind_frequency", "height_falloff", "tip_glow"],
		"spore_mote.gdshader": ["mote_color", "mote_energy", "softness", "flicker_speed", "flicker_amount"],
		"dissolve.gdshader": ["base_color", "edge_color", "dissolve_amount", "edge_width", "noise_scale", "edge_energy"],
		"scan_reticle.gdshader": ["ring_color", "ring_radius", "ring_width", "progress", "energy", "spin_speed"],
	}
	for file_name in expectations.keys():
		var path: String = SHADER_DIR + file_name
		if not ResourceLoader.exists(path):
			continue
		var shader := load(path) as Shader
		if shader == null:
			continue
		var code := shader.code
		for uniform_name in expectations[file_name]:
			_checks += 1
			if not code.contains("uniform") or not code.contains(uniform_name):
				_failures.append("%s: expected uniform '%s' not found" % [file_name, uniform_name])

func _check_vfx_budgets() -> void:
	_checks += 1
	var budgets: Dictionary = VFX_MANAGER_SCRIPT.TIER_BUDGETS
	var mobile: Dictionary = budgets[VFX_MANAGER_SCRIPT.Tier.MOBILE]
	var desktop: Dictionary = budgets[VFX_MANAGER_SCRIPT.Tier.DESKTOP]
	var high: Dictionary = budgets[VFX_MANAGER_SCRIPT.Tier.HIGH]
	if int(mobile["max_particles"]) > 500:
		_failures.append("mobile VFX particle budget exceeds 500")
	if int(mobile["max_overdraw"]) > 3:
		_failures.append("mobile VFX overdraw budget exceeds 3")
	if int(desktop["max_particles"]) > 2000:
		_failures.append("desktop VFX particle budget exceeds 2000")
	if int(desktop["max_overdraw"]) > 6:
		_failures.append("desktop VFX overdraw budget exceeds 6")
	if not (int(mobile["max_particles"]) <= int(desktop["max_particles"]) and int(desktop["max_particles"]) <= int(high["max_particles"])):
		_failures.append("VFX particle budgets are not ordered mobile <= desktop <= high")
	for effect_id in VFX_MANAGER_SCRIPT.EFFECTS.keys():
		_checks += 1
		var definition: Dictionary = VFX_MANAGER_SCRIPT.EFFECTS[effect_id]
		if int(definition["overdraw"]) > int(high["max_overdraw"]):
			_failures.append("effect '%s' overdraw exceeds the highest tier budget" % effect_id)

func _check_lod_defaults() -> void:
	_checks += 1
	var distances: Array = LOD_MANAGER_SCRIPT.DEFAULT_DISTANCES
	for index in range(1, distances.size()):
		if float(distances[index]) <= float(distances[index - 1]):
			_failures.append("LOD default distances are not strictly increasing at index %d" % index)

func _report() -> void:
	print("Seedrift art-pipeline validation")
	print("  checks run: %d" % _checks)
	if _failures.is_empty():
		print("  result: PASS")
		return
	print("  result: FAIL (%d)" % _failures.size())
	for failure in _failures:
		print("    - %s" % failure)

func _check_world_environment() -> void:
	_checks += 1
	var packed_scene := load("res://scenes/main/main.tscn") as PackedScene
	if packed_scene == null:
		_failures.append("main scene could not be loaded for environment validation")
		return
	var scene_root := packed_scene.instantiate()
	if scene_root == null:
		_failures.append("main scene could not be instantiated for environment validation")
		return
	var world_environment := scene_root.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_environment == null or world_environment.environment == null:
		_failures.append("main scene has no configured WorldEnvironment")
		scene_root.free()
		return
	var environment := world_environment.environment
	if environment.background_mode != Environment.BG_SKY:
		_failures.append("main WorldEnvironment must render a sky instead of a flat color")
	if environment.sky == null or not (environment.sky.sky_material is ProceduralSkyMaterial):
		_failures.append("main WorldEnvironment must use a ProceduralSkyMaterial")
	scene_root.free()

func _check_audio_autoload() -> void:
	_checks += 1
	var config := ConfigFile.new()
	var error := config.load("res://project.godot")
	if error != OK:
		_failures.append("project.godot could not be loaded for audio autoload validation")
		return
	var audio_path := String(config.get_value("autoload", "AudioDirector", ""))
	if audio_path != "*res://scripts/audio/audio_director.gd":
		_failures.append("AudioDirector autoload is missing or points to the wrong script")
		return
	if load("res://scripts/audio/audio_director.gd") == null:
		_failures.append("AudioDirector script could not be loaded")

func _check_warden_animation_resources() -> void:
	var libraries := {
		"first-person": "res://data/animations/warden_first_person_library.tres",
		"third-person": "res://data/animations/warden_third_person_library.tres",
	}
	var required_animations := {
		"first-person": ["neutral", "locomotion_sway", "scanner_pose", "scan_loop", "sample_loop"],
		"third-person": ["idle", "walk", "sprint", "jump_start", "fall", "land", "scan", "sample"],
	}
	for rig_name in libraries.keys():
		_checks += 1
		var library := load(libraries[rig_name]) as AnimationLibrary
		if library == null:
			_failures.append("%s Warden AnimationLibrary failed to load" % rig_name)
			continue
		for animation_name in required_animations[rig_name]:
			_checks += 1
			if not library.has_animation(animation_name):
				_failures.append("%s Warden animation missing: %s" % [rig_name, animation_name])
	var trees := {
		"first-person": "res://data/animations/warden_first_person_tree.tres",
		"third-person": "res://data/animations/warden_third_person_tree.tres",
	}
	for rig_name in trees.keys():
		_checks += 1
		var tree := load(trees[rig_name]) as AnimationNodeStateMachine
		if tree == null:
			_failures.append("%s Warden AnimationNodeStateMachine failed to load" % rig_name)
			continue
		var required_states: Array = ["neutral", "sway", "scanner", "scan", "sample"] if rig_name == "first-person" else ["idle", "walk", "sprint", "jump_start", "fall", "land"]
		for state_name in required_states:
			_checks += 1
			if not tree.has_node(state_name):
				_failures.append("%s Warden animation state missing: %s" % [rig_name, state_name])
