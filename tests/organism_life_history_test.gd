extends SceneTree
## Individual predator and pollinator life-history regression tests.

const GrazerScript = preload("res://scripts/creatures/grazer.gd")
const PredatorScript = preload("res://scripts/creatures/predator.gd")
const MothScript = preload("res://scripts/creatures/lumen_moth.gd")

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var region_simulation := root.get_node_or_null("RegionSimulation")
	_check(region_simulation != null, "mortality_region_dependency", "RegionSimulation autoload was unavailable for carcass recycling")
	if region_simulation != null:
		var grazer_carcass: Node3D = GrazerScript.new()
		root.add_child(grazer_carcass)
		grazer_carcass.global_position = Vector3(2.0, 0.0, 2.0)
		var grazer_region := String(region_simulation.call("region_key_for_position", grazer_carcass.global_position))
		var grazer_detritus_before := float(region_simulation.call("get_detritus", grazer_region))
		grazer_carcass.set("energy", 0.0)
		grazer_carcass.set("health", 0.1)
		grazer_carcass.call("_advance_physiology", 1.0)
		_check(float(region_simulation.call("get_detritus", grazer_region)) > grazer_detritus_before, "grazer_death_returns_detritus", "Grazer mortality did not return biomass to regional detritus")
		grazer_carcass.queue_free()

	var grazer_rng_probe: Node = GrazerScript.new()
	root.add_child(grazer_rng_probe)
	grazer_rng_probe.call("set_deterministic_seed", 55129)
	var grazer_rng_snapshot: Dictionary = grazer_rng_probe.call("get_persistence_state")
	var expected_grazer_wander_roll := (grazer_rng_probe.get("_behavior_rng") as RandomNumberGenerator).randf_range(-4.0, 4.0)
	var grazer_rng_clone: Node = GrazerScript.new()
	root.add_child(grazer_rng_clone)
	grazer_rng_clone.call("restore_persistence_state", grazer_rng_snapshot)
	var replayed_grazer_wander_roll := (grazer_rng_clone.get("_behavior_rng") as RandomNumberGenerator).randf_range(-4.0, 4.0)
	_check(is_equal_approx(expected_grazer_wander_roll, replayed_grazer_wander_roll), "grazer_behavior_rng_persists", "Grazer wander RNG state changed across persistence restore")
	grazer_rng_probe.queue_free()
	grazer_rng_clone.queue_free()

	var predator: Node = PredatorScript.new()
	root.add_child(predator)
	predator.set("energy", 90.0)
	predator.set("health", 50.0)
	predator.call("_advance_physiology", 10.0)
	_check(float(predator.get("health")) > 50.0, "predator_energy_supported_recovery", "Fed predator did not recover health")
	_check(StringName(predator.call("get_life_stage")) == &"juvenile", "predator_juvenile_stage", "New predator was not juvenile")
	predator.set("age_seconds", 200.0)
	_check(StringName(predator.call("get_life_stage")) == &"adult", "predator_adult_stage", "Mature predator did not enter adult stage")
	predator.set("age_seconds", 1900.0)
	_check(StringName(predator.call("get_life_stage")) == &"senescent", "predator_senescent_stage", "Old predator did not enter senescent stage")
	predator.set("age_seconds", 200.0)
	predator.set("energy", 90.0)
	predator.set("health", 90.0)
	_check(bool(predator.call("can_reproduce")), "predator_adult_reproduction_eligibility", "Healthy adult Rift Stalker was not eligible to reproduce")
	predator.call("mark_reproduced")
	_check(not bool(predator.call("can_reproduce")), "predator_reproduction_cooldown", "Rift Stalker could reproduce again before its cooldown elapsed")
	var fast_scale := float(predator.call("get_energy_speed_scale"))
	predator.set("energy", 0.0)
	var low_energy_scale := float(predator.call("get_energy_speed_scale"))
	_check(low_energy_scale < fast_scale, "predator_energy_scales_speed", "Low-energy predator retained full movement speed")
	predator.set("health", 80.0)
	predator.call("_advance_physiology", 5.0)
	_check(float(predator.get("health")) < 80.0, "predator_starvation_damage", "Starving predator did not lose health")
	predator.call("set_deterministic_seed", 77123)
	var founder_a := SeedriftGenome.founder(77123)
	var founder_b := SeedriftGenome.founder(77123)
	predator.call("set_genome", founder_a)
	_check(predator.call("get_genome") == founder_b, "predator_genome_seed_deterministic", "Predator founder genome changed for an identical seed")
	var mobility_genome := founder_a.duplicate(true)
	mobility_genome["mobility"] = [1.0, 1.0]
	predator.call("set_genome", mobility_genome)
	var high_mobility_scale := float(predator.call("get_energy_speed_scale"))
	predator.call("set_genome", founder_a)
	var baseline_mobility_scale := float(predator.call("get_energy_speed_scale"))
	_check(high_mobility_scale > baseline_mobility_scale, "predator_mobility_affects_speed", "Predator mobility alleles did not affect movement")
	var predator_state: Dictionary = predator.call("get_persistence_state")
	var expected_patrol_roll := (predator.get("_behavior_rng") as RandomNumberGenerator).randf_range(0.0, TAU)
	if region_simulation != null:
		var predator_carcass: Node3D = PredatorScript.new()
		root.add_child(predator_carcass)
		predator_carcass.global_position = Vector3(4.0, 0.0, 4.0)
		var predator_region := String(region_simulation.call("region_key_for_position", predator_carcass.global_position))
		var predator_detritus_before := float(region_simulation.call("get_detritus", predator_region))
		predator_carcass.set("energy", 0.0)
		predator_carcass.set("health", 0.1)
		predator_carcass.call("_advance_physiology", 1.0)
		_check(float(region_simulation.call("get_detritus", predator_region)) > predator_detritus_before, "predator_death_returns_detritus", "Predator mortality did not return biomass to regional detritus")
		predator_carcass.queue_free()
	var predator_clone: Node = PredatorScript.new()
	root.add_child(predator_clone)
	predator_clone.call("restore_persistence_state", predator_state)
	_check(is_equal_approx(float(predator_clone.get("health")), float(predator.get("health"))) and is_equal_approx(float(predator_clone.get("age_seconds")), float(predator.get("age_seconds"))), "predator_life_history_persists", "Predator health or age changed across persistence restore")
	_check(predator_clone.call("get_genome") == predator.call("get_genome"), "predator_genome_persists", "Predator genome changed across persistence restore")
	var replayed_patrol_roll := (predator_clone.get("_behavior_rng") as RandomNumberGenerator).randf_range(0.0, TAU)
	_check(is_equal_approx(expected_patrol_roll, replayed_patrol_roll), "predator_behavior_rng_persists", "Predator patrol RNG state changed across persistence restore")

	var moth: Node = MothScript.new()
	root.add_child(moth)
	moth.set("nectar_energy", 90.0)
	var moth_founder := SeedriftGenome.founder(88221)
	moth.call("set_genome", moth_founder)
	moth.set("health", 20.0)
	moth.call("_advance_physiology", 10.0)
	_check(float(moth.get("health")) > 20.0, "moth_nectar_supported_recovery", "Fed moth did not recover health")
	_check(StringName(moth.call("get_life_stage")) == &"juvenile", "moth_juvenile_stage", "New moth was not juvenile")
	moth.set("age_seconds", 60.0)
	_check(StringName(moth.call("get_life_stage")) == &"adult", "moth_adult_stage", "Mature moth did not enter adult stage")
	moth.set("nectar_energy", 90.0)
	moth.set("health", 35.0)
	_check(bool(moth.call("can_reproduce")), "moth_adult_reproduction_eligibility", "Healthy, nectar-rich adult moth was not eligible to reproduce")
	moth.call("mark_reproduced")
	_check(not bool(moth.call("can_reproduce")), "moth_reproduction_cooldown", "Moth could reproduce again before its cooldown elapsed")
	moth.set("age_seconds", 260.0)
	_check(StringName(moth.call("get_life_stage")) == &"senescent", "moth_senescent_stage", "Old moth did not enter senescent stage")
	var full_flight_scale := float(moth.call("get_flight_speed_scale"))
	moth.set("nectar_energy", 0.0)
	var depleted_flight_scale := float(moth.call("get_flight_speed_scale"))
	_check(depleted_flight_scale < full_flight_scale, "moth_energy_scales_flight", "Low-energy moth retained full flight speed")
	moth.set("health", 30.0)
	moth.call("_advance_physiology", 5.0)
	_check(float(moth.get("health")) < 30.0, "moth_starvation_damage", "Moth starvation did not damage health")
	if region_simulation != null:
		var moth_carcass: Node3D = MothScript.new()
		root.add_child(moth_carcass)
		moth_carcass.global_position = Vector3(6.0, 0.0, 6.0)
		var moth_region := String(region_simulation.call("region_key_for_position", moth_carcass.global_position))
		var moth_detritus_before := float(region_simulation.call("get_detritus", moth_region))
		moth_carcass.set("nectar_energy", 0.0)
		moth_carcass.set("health", 0.1)
		moth_carcass.call("_advance_physiology", 1.0)
		_check(float(region_simulation.call("get_detritus", moth_region)) > moth_detritus_before, "moth_death_returns_detritus", "Moth mortality did not return biomass to regional detritus")
		moth_carcass.queue_free()
	var moth_state: Dictionary = moth.call("get_persistence_state")
	var moth_clone: Node = MothScript.new()
	root.add_child(moth_clone)
	moth_clone.call("restore_persistence_state", moth_state)
	_check(is_equal_approx(float(moth_clone.get("health")), float(moth.get("health"))) and is_equal_approx(float(moth_clone.get("age_seconds")), float(moth.get("age_seconds"))), "moth_life_history_persists", "Moth health or age changed across persistence restore")
	_check(moth_clone.call("get_genome") == moth.call("get_genome"), "moth_genome_persists", "Moth genome changed across persistence restore")
	var high_mobility_moth_genome := moth_founder.duplicate(true)
	high_mobility_moth_genome["mobility"] = [1.0, 1.0]
	moth.call("set_genome", high_mobility_moth_genome)
	var high_mobility_flight := float(moth.call("get_flight_speed_scale"))
	moth.call("set_genome", moth_founder)
	var baseline_flight := float(moth.call("get_flight_speed_scale"))
	_check(high_mobility_flight > baseline_flight, "moth_mobility_affects_flight", "Moth mobility alleles did not affect flight speed")
	moth.set("health", 0.1)
	moth.set("nectar_energy", 0.0)
	_check(not bool(moth.call("_advance_physiology", 1.0)), "moth_starvation_death", "Moth with depleted health did not die")

	var climate_predator_match: Node3D
	var climate_predator_mismatch: Node3D
	var climate_moth_match: Node3D
	var climate_moth_mismatch: Node3D
	if region_simulation != null:
		var match_position := Vector3(4.0, 0.0, 4.0)
		var mismatch_position := Vector3(12.0, 0.0, 12.0)
		var match_region := String(region_simulation.call("region_key_for_position", match_position))
		var mismatch_region := String(region_simulation.call("region_key_for_position", mismatch_position))
		var matching_traits := {"thermal_affinity": 0.6, "moisture_affinity": 0.5, "mobility": 0.8, "resilience": 0.8, "diversity": 0.12}
		var mismatched_traits := {"thermal_affinity": 0.0, "moisture_affinity": 0.0, "mobility": 0.8, "resilience": 0.8, "diversity": 0.12}
		region_simulation.call("set_environment", match_region, 0.5, 100.0, 20.0)
		region_simulation.call("set_environment", mismatch_region, 0.5, 100.0, 20.0)
		for species in [&"predator", &"moth"]:
			region_simulation.call("set_species_traits", match_region, species, matching_traits)
			region_simulation.call("set_species_traits", mismatch_region, species, mismatched_traits)
		climate_predator_match = PredatorScript.new()
		climate_predator_mismatch = PredatorScript.new()
		climate_predator_match.global_position = match_position
		climate_predator_mismatch.global_position = mismatch_position
		root.add_child(climate_predator_match)
		root.add_child(climate_predator_mismatch)
		_check(float(climate_predator_match.call("get_regional_climate_fitness")) > float(climate_predator_mismatch.call("get_regional_climate_fitness")), "predator_regional_climate_fitness", "Predator did not read its region's species climate suitability")
		_check(float(climate_predator_match.call("get_energy_speed_scale")) > float(climate_predator_mismatch.call("get_energy_speed_scale")), "predator_climate_scales_movement", "Predator movement did not reflect regional climate fitness")
		climate_moth_match = MothScript.new()
		climate_moth_mismatch = MothScript.new()
		climate_moth_match.global_position = match_position
		climate_moth_mismatch.global_position = mismatch_position
		root.add_child(climate_moth_match)
		root.add_child(climate_moth_mismatch)
		_check(float(climate_moth_match.call("get_regional_climate_fitness")) > float(climate_moth_mismatch.call("get_regional_climate_fitness")), "moth_regional_climate_fitness", "Moth did not read its region's species climate suitability")
		_check(float(climate_moth_match.call("get_flight_speed_scale")) > float(climate_moth_mismatch.call("get_flight_speed_scale")), "moth_climate_scales_flight", "Moth flight did not reflect regional climate fitness")

	if climate_predator_match != null:
		climate_predator_match.queue_free()
	if climate_predator_mismatch != null:
		climate_predator_mismatch.queue_free()
	if climate_moth_match != null:
		climate_moth_match.queue_free()
	if climate_moth_mismatch != null:
		climate_moth_mismatch.queue_free()
	predator.queue_free()
	predator_clone.queue_free()
	moth.queue_free()
	moth_clone.queue_free()
	print("LIFE_HISTORY_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, name: String, detail: String) -> void:
	checks += 1
	if condition:
		print("PASS: %s — %s" % [name, detail])
	else:
		failures += 1
		push_error("FAIL: %s — %s" % [name, detail])
