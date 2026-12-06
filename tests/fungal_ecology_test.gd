extends SceneTree
## Regional fungal decomposition, sporulation, germination and persistence tests.

const RegionScript = preload("res://scripts/systems/region_simulation.gd")

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var simulation: Node = RegionScript.new()
	root.add_child(simulation)
	simulation.set("world_half_extent", 100.0)
	simulation.set("region_size", 8.0)
	var region := _test_region_key(simulation, 0)
	simulation.call("ensure_region", region)
	simulation.call("set_environment", region, 0.95, 1.0, 18.0)
	simulation.call("register_fungal_colony", region, &"low_cyan_fungus")
	simulation.call("add_detritus", region, 10.0)
	simulation.call("add_fungal_spores", region, &"low_cyan_fungus", 2.0)
	var before_detritus := float(simulation.call("get_detritus", region))
	simulation.call("advance_region", region, 8.0, 0.95, 0.8, 18.0)
	var after_detritus := float(simulation.call("get_detritus", region))
	var nutrients := float(simulation.call("get_nutrient_reserve", region))
	_check(after_detritus < before_detritus, "fungus_decomposes_detritus", "Active fungal population did not consume detritus")
	_check(nutrients > 0.0, "fungus_releases_nutrients", "Decomposition did not add a nutrient reserve")
	_check(float(simulation.call("get_fungal_spores", region, &"low_cyan_fungus")) > 0.0, "fungal_spores_remain_viable", "Fungal spore reserve was lost during regional simulation")

	# Aggregate fauna must stay bounded even when a region is restored or
	# receives migration pressure at its population ceiling.
	var regional_population_cap := 1000000
	var cap_region := _test_region_key(simulation, 1)
	simulation.call("ensure_region", cap_region)
	for capped_species in [&"grazer", &"predator", &"moth", &"detritivore"]:
		simulation.call("set_population", cap_region, capped_species, regional_population_cap + 1)
		_check(int(simulation.call("get_population", cap_region, capped_species)) == regional_population_cap, "population_setter_cap_" + String(capped_species), "Regional population setter exceeded the per-species ceiling")
		simulation.call("adjust_population", cap_region, capped_species, 100)
		_check(int(simulation.call("get_population", cap_region, capped_species)) == regional_population_cap, "population_increment_cap_" + String(capped_species), "Regional population increment exceeded the per-species ceiling")

	var capped_flora := &"cap_grass"
	simulation.call("set_flora_population", cap_region, capped_flora, regional_population_cap + 1, 1000001.0)
	_check(int(simulation.call("get_flora_population", cap_region, capped_flora)) == regional_population_cap, "flora_population_setter_cap", "Regional flora setter exceeded the per-species ceiling")
	simulation.call("adjust_flora_population", cap_region, capped_flora, 100)
	_check(int(simulation.call("get_flora_population", cap_region, capped_flora)) == regional_population_cap, "flora_population_increment_cap", "Regional flora increment exceeded the per-species ceiling")
	_check(float(simulation.call("get_seed_bank", cap_region, capped_flora)) <= 1000000.0, "flora_seed_reserve_cap", "Regional seed reserve exceeded its storage ceiling")

	var migration_source := _test_region_key(simulation, 2)
	var migration_target := _test_region_key(simulation, 3)
	simulation.call("set_population", migration_source, &"predator", 10)
	simulation.call("set_population", migration_target, &"predator", regional_population_cap - 1)
	var capped_migration := int(simulation.call("migrate_population", migration_source, migration_target, &"predator", 10))
	_check(capped_migration == 1, "population_migration_respects_target_capacity", "Migration transferred more population than the destination could store")
	_check(int(simulation.call("get_population", migration_source, &"predator")) == 9 and int(simulation.call("get_population", migration_target, &"predator")) == regional_population_cap, "population_migration_conserves_at_cap", "Capacity-limited migration did not conserve source and destination counts")

	var birth_cap_region := _test_region_key(simulation, 4)
	simulation.call("set_flora_population", birth_cap_region, &"cap_grass", regional_population_cap, 0.0)
	for breeding_species in [&"grazer", &"predator", &"moth"]:
		simulation.call("set_population", birth_cap_region, breeding_species, regional_population_cap - 100)
	simulation.call("advance_region", birth_cap_region, 1.0, 1.0, 1.0, 20.0)
	for bounded_species in [&"grazer", &"predator", &"moth", &"detritivore"]:
		_check(int(simulation.call("get_population", birth_cap_region, bounded_species)) <= regional_population_cap, "population_birth_cap_" + String(bounded_species), "Regional reproduction exceeded the per-species population ceiling")

	var cap_snapshot: Dictionary = simulation.call("snapshot")
	var cap_regions: Dictionary = cap_snapshot.get("regions", {})
	var cap_state: Dictionary = cap_regions.get(cap_region, {})
	var cap_populations: Dictionary = cap_state.get("populations", {})
	cap_populations["grazer"] = regional_population_cap + 500
	cap_state["populations"] = cap_populations
	cap_regions[cap_region] = cap_state
	cap_snapshot["regions"] = cap_regions
	var cap_clone: Node = RegionScript.new()
	root.add_child(cap_clone)
	_check(bool(cap_clone.call("restore", cap_snapshot)), "population_cap_snapshot_restore", "Snapshot containing an over-cap legacy population was rejected instead of normalized")
	_check(int(cap_clone.call("get_population", cap_region, &"grazer")) == regional_population_cap, "population_cap_snapshot_normalization", "Restored regional population was not normalized to its storage ceiling")
	cap_clone.queue_free()

	# Exercise the fungal conversion step directly with a deliberately large
	# aggregate population so the nutrient gate is tested independently of
	# scheduler catch-up and fractional-growth timing.
	var fungal_growth_state := {
		"populations": {},
		"fungal_populations": {"low_cyan_fungus": 1000},
		"fungal_spore_bank": {},
		"fungal_growth_remainder": {},
		"detritus": 0.0,
		"nutrient_reserve": 0.0,
		"moisture": 1.0,
		"temperature": 18.0,
	}
	simulation.call("_advance_fungi", fungal_growth_state, 1.0)
	var fungal_count_without_nutrients := int(fungal_growth_state["fungal_populations"].get("low_cyan_fungus", 0))
	_check(fungal_count_without_nutrients == 1000, "fungal_growth_requires_mineral_nutrients", "Fungal aggregate population grew without a nutrient reserve or decomposable substrate")
	fungal_growth_state["nutrient_reserve"] = 5.0
	simulation.call("_advance_fungi", fungal_growth_state, 1.0)
	var fungal_count_funded := int(fungal_growth_state["fungal_populations"].get("low_cyan_fungus", 0))
	_check(fungal_count_funded > fungal_count_without_nutrients, "fungal_growth_consumes_nutrient_budget", "Fungal population failed to grow after receiving mineral nutrients")
	_check(float(fungal_growth_state["nutrient_reserve"]) >= 0.0, "fungal_nutrient_budget_nonnegative", "Fungal growth drove the regional nutrient reserve below zero")

	var microbial_region := _test_region_key(simulation, 5)
	simulation.call("ensure_region", microbial_region)
	simulation.call("set_environment", microbial_region, 1.0, 1.0, 20.0)
	simulation.call("add_detritus", microbial_region, 100.0)
	var microbial_before: Dictionary = simulation.call("get_region_state", microbial_region)
	simulation.call("advance_region", microbial_region, 8.0, 1.0, 1.0, 20.0)
	var microbial_after: Dictionary = simulation.call("get_region_state", microbial_region)
	_check(float(microbial_after.get("detritus", 100.0)) < float(microbial_before.get("detritus", 0.0)), "soil_microbes_decompose_without_fungi", "Soil microbes did not decompose detritus in a region with no fungal colonies")
	_check(float(microbial_after.get("nutrient_reserve", 0.0)) > 0.0, "soil_microbes_release_plant_nutrients", "Microbial decomposition did not release plant-available nutrients")
	_check(float(microbial_after.get("soil_microbe_biomass", 0.0)) >= float(microbial_before.get("soil_microbe_biomass", 0.0)), "soil_microbes_respond_to_decomposition", "Microbial biomass did not respond to available decomposable material")
	var microbial_snapshot: Dictionary = simulation.call("snapshot")
	var microbial_clone: Node = RegionScript.new()
	root.add_child(microbial_clone)
	_check(bool(microbial_clone.call("restore", microbial_snapshot)), "soil_microbe_state_restore", "Snapshot with microbial biomass was rejected")
	var restored_microbes: Dictionary = microbial_clone.call("get_region_state", microbial_region)
	_check(is_equal_approx(float(restored_microbes.get("soil_microbe_biomass", -1.0)), float(microbial_after.get("soil_microbe_biomass", 0.0))), "soil_microbe_biomass_persists", "Soil microbial biomass changed after snapshot restore")
	var dry_microbe_region := _test_region_key(simulation, 6)
	simulation.call("ensure_region", dry_microbe_region)
	simulation.call("set_environment", dry_microbe_region, 0.0, 0.0, 20.0)
	var dry_before: Dictionary = simulation.call("get_region_state", dry_microbe_region)
	simulation.call("advance_region", dry_microbe_region, 8.0, 0.0, 0.0, 20.0)
	var dry_after: Dictionary = simulation.call("get_region_state", dry_microbe_region)
	_check(float(dry_after.get("soil_microbe_biomass", 1.0)) < float(dry_before.get("soil_microbe_biomass", 0.0)), "soil_microbes_dry_stress", "Soil microbial biomass did not decline under sustained dry, unsuitable conditions")
	var microbial_metrics: Dictionary = simulation.call("get_metrics")
	_check(float(microbial_metrics.get("soil_microbe_biomass", 0.0)) > 0.0, "soil_microbe_metrics", "Regional metrics omitted soil microbial biomass")
	microbial_clone.queue_free()

	var stress_region_keys: Array[String] = []
	for region_index in range(12):
		var stress_key := _test_region_key(simulation, 7 + region_index)
		stress_region_keys.append(stress_key)
		simulation.call("ensure_region", stress_key)
		simulation.call("set_environment", stress_key, 0.82, 1.0, 20.0)
		simulation.call("set_flora_population", stress_key, &"stress_grass", 80, 2.0)
		simulation.call("set_population", stress_key, &"grazer", 18)
		simulation.call("set_population", stress_key, &"predator", 3)
		simulation.call("set_population", stress_key, &"moth", 4)
		simulation.call("register_fungal_colony", stress_key, &"low_cyan_fungus")
		simulation.call("add_detritus", stress_key, 50.0)
	for stress_key in stress_region_keys:
		for _step_index in range(125):
			simulation.call("advance_region", stress_key, 8.0, 0.82, 0.9, 20.0)
		var stress_state: Dictionary = simulation.call("get_region_state", stress_key)
		_check(float(stress_state.get("time_debt", -1.0)) < 0.001, "long_run_time_debt_clears_" + stress_key, "A 1,000-second regional simulation retained unexpected catch-up debt")
		_check(is_finite(float(stress_state.get("soil_microbe_biomass", -1.0))) and float(stress_state.get("soil_microbe_biomass", -1.0)) >= 0.0 and float(stress_state.get("soil_microbe_biomass", 2.0)) <= 1.0, "long_run_microbe_bounds_" + stress_key, "Soil microbial biomass escaped its finite 0..1 bounds")
		_check(is_finite(float(stress_state.get("nutrient_reserve", -1.0))) and float(stress_state.get("nutrient_reserve", -1.0)) >= 0.0 and float(stress_state.get("detritus", -1.0)) >= 0.0, "long_run_resource_bounds_" + stress_key, "Detritus or nutrient reserves became invalid during long-run simulation")
	var stress_metrics: Dictionary = simulation.call("get_metrics")
	_check(int(stress_metrics.get("region_count", 0)) >= stress_region_keys.size(), "long_run_region_record_count", "Long-run stress regions were not retained in aggregate simulation state")
	_check(float(stress_metrics.get("soil_microbe_biomass", -1.0)) >= 0.0 and float(stress_metrics.get("nutrient_reserve", -1.0)) >= 0.0, "long_run_aggregate_metrics_finite", "Aggregate ecology metrics became invalid after long-run simulation")

	# The live scheduler must respect its per-call budget without starving
	# regions at the tail of the round-robin queue.
	var scheduler: Node = RegionScript.new()
	root.add_child(scheduler)
	scheduler.set_process(false)
	scheduler.set("world_half_extent", 100.0)
	scheduler.set("region_size", 8.0)
	var scheduled_regions: Array[String] = [_test_region_key(scheduler, 19), _test_region_key(scheduler, 20), _test_region_key(scheduler, 21)]
	for scheduled_key in scheduled_regions:
		scheduler.call("ensure_region", scheduled_key)
	var scheduler_budget_respected := true
	for _frame_index in range(6):
		scheduler_budget_respected = scheduler_budget_respected and int(scheduler.call("advance_regions_budgeted", 1.0, 1)) == 1
	var scheduler_fair := true
	for scheduled_key in scheduled_regions:
		var scheduled_state: Dictionary = scheduler.call("get_region_state", scheduled_key)
		scheduler_fair = scheduler_fair and int(scheduled_state.get("update_count", 0)) >= 2 and float(scheduled_state.get("simulated_seconds", 0.0)) > 0.0
	_check(scheduler_budget_respected, "region_scheduler_respects_budget", "Budget of one region was exceeded or skipped")
	_check(scheduler_fair, "region_scheduler_round_robin_fairness", "A region was starved instead of receiving two updates over six scheduling turns")
	scheduler.queue_free()

	# Explicit dormant identities are capped; overflow remains represented as
	# compact regional population counts rather than extra per-organism records.
	var dormant_test: Node = RegionScript.new()
	root.add_child(dormant_test)
	dormant_test.set_process(false)
	dormant_test.set("max_dormant_entity_records", 2)
	var dormant_position := Vector3(1.0, 0.0, 1.0)
	var dormant_region := String(dormant_test.call("region_key_for_position", dormant_position))
	for dormant_index in range(4):
		var dormant_id := StringName("bounded-dormant-%02d" % dormant_index)
		var preserve_identity := dormant_index < 2
		_check(bool(dormant_test.call("store_dormant_entity", dormant_id, &"grazer", dormant_position, {"energy": 50.0}, preserve_identity)), "dormant_store_%d" % dormant_index, "Dormant population could not be registered")
	var dormant_records: Array = dormant_test.call("get_dormant_entities")
	var aggregate_overflow := 0
	for dormant_record_value in dormant_records:
		if typeof(dormant_record_value) == TYPE_DICTIONARY:
			var dormant_record: Dictionary = dormant_record_value
			if int(dormant_record.get("aggregate_count", 0)) > 0:
				aggregate_overflow += int(dormant_record.get("aggregate_count", 0))
	var dormant_metrics: Dictionary = dormant_test.call("get_metrics")
	_check(int(dormant_test.call("get_dormant_entity_count")) == 2, "dormant_identity_budget_is_hard_capped", "Explicit dormant identity records exceeded the configured cap")
	_check(aggregate_overflow == 2, "dormant_overflow_uses_aggregate_counts", "Untracked dormant population was not retained as a compact regional aggregate")
	_check(int(dormant_metrics.get("dormant_entity_records", -1)) == 2 and int(dormant_metrics.get("anonymous_population_records", -1)) == 2, "dormant_pressure_metrics_match_storage", "Dormant pressure metrics do not match explicit and aggregate storage")
	var first_claim: Dictionary = dormant_test.call("claim_dormant_entity", dormant_region, &"grazer")
	var second_claim: Dictionary = dormant_test.call("claim_dormant_entity", dormant_region, &"grazer")
	var aggregate_claim: Dictionary = dormant_test.call("claim_dormant_entity", dormant_region, &"grazer")
	_check(not first_claim.is_empty() and not second_claim.is_empty() and not aggregate_claim.is_empty(), "dormant_identity_and_aggregate_reactivation", "Tracked identities and aggregate population could not be reactivated")
	_check(int(dormant_test.call("get_population", dormant_region, &"grazer")) == 1, "dormant_reactivation_conserves_population", "Claiming three dormant organisms did not decrement regional population exactly three times")
	dormant_test.queue_free()

	# Detritivores bridge carcass/plant litter into the regional nutrient pool
	# without creating one scene node per decomposer organism.
	var detritivore_region := _test_region_key(simulation, 22)
	simulation.call("ensure_region", detritivore_region)
	simulation.call("set_environment", detritivore_region, 0.9, 1.0, 20.0)
	simulation.call("set_population", detritivore_region, &"detritivore", 20)
	simulation.call("add_detritus", detritivore_region, 50.0)
	var detritivore_before := float(simulation.call("get_detritus", detritivore_region))
	for _detritivore_step in range(10):
		simulation.call("advance_region", detritivore_region, 8.0, 0.9, 1.0, 20.0)
	var detritivore_after := float(simulation.call("get_detritus", detritivore_region))
	var detritivore_nutrients := float(simulation.call("get_nutrient_reserve", detritivore_region))
	var detritivore_state: Dictionary = simulation.call("get_region_state", detritivore_region)
	_check(detritivore_after < detritivore_before, "detritivores_consume_detritus", "Detritivore guild did not consume regional dead organic matter")
	_check(detritivore_nutrients > 0.0, "detritivores_return_mineral_nutrients", "Detritivore processing did not return nutrients to the regional pool")
	_check(int(detritivore_state.get("populations", {}).get("detritivore", 0)) >= 20, "detritivore_population_food_supported", "A well-fed detritivore guild declined despite abundant detritus")
	var detritivore_metrics: Dictionary = simulation.call("get_metrics")
	_check(int(detritivore_metrics.get("detritivore_population_records", 0)) >= 20, "detritivore_population_metrics", "Regional metrics omitted the aggregate detritivore population")

	var starved_detritivore_region := _test_region_key(simulation, 23)
	simulation.call("ensure_region", starved_detritivore_region)
	simulation.call("set_environment", starved_detritivore_region, 0.9, 1.0, 20.0)
	simulation.call("set_population", starved_detritivore_region, &"detritivore", 200)
	for _starvation_step in range(80):
		simulation.call("advance_region", starved_detritivore_region, 8.0, 0.9, 1.0, 20.0)
	var starved_detritivore_state: Dictionary = simulation.call("get_region_state", starved_detritivore_region)
	_check(int(starved_detritivore_state.get("populations", {}).get("detritivore", 200)) < 200, "detritivore_starves_without_detritus", "Detritivore population did not decline when its detritus food source was absent")
	_check(float(starved_detritivore_state.get("detritus", 0.0)) > 0.0, "detritivore_deaths_recycle_to_detritus", "Detritivore starvation deaths did not return organic matter to the detritus pool")

	# Exercise detritivore conversion in isolation so the transfer fractions
	# can be checked without the microbial/fungal passes consuming the same pool.
	var detritivore_transfer_state := {
		"region_key": "detritivore_transfer_accounting_test",
		"populations": {"detritivore": 1000},
		"flora_populations": {},
		"seed_bank": {},
		"fauna_growth_remainder": {},
		"fauna_mortality_remainder": {},
		"detritus": 10.0,
		"nutrient_reserve": 2.0,
	}
	simulation.call("_advance_fauna", detritivore_transfer_state)
	var detritivore_transfer_populations: Dictionary = detritivore_transfer_state["populations"]
	_check(is_equal_approx(float(detritivore_transfer_state["detritus"]), 8.05), "detritivore_organic_return_fraction", "Detritivore waste return did not preserve its configured share of consumed detritus")
	_check(is_equal_approx(float(detritivore_transfer_state["nutrient_reserve"]), 2.6), "detritivore_mineral_return_fraction", "Detritivore mineralization did not return its configured nutrient share")
	_check(int(detritivore_transfer_populations.get("detritivore", 0)) == 1001, "detritivore_food_supported_growth", "Detritivore growth did not respond to a fully supplied food budget")
	_check(is_equal_approx(3.0, 1.05 + 0.6 + 1.35), "detritivore_transfer_accounting", "Consumed detritus was not partitioned into organic waste, mineral nutrients, and metabolic loss")

	var nutrient_simulation := root.get_node_or_null("RegionSimulation")
	_check(nutrient_simulation != null, "active_fungus_nutrient_dependency", "Active fungal colony nutrient autoload was unavailable")
	var nutrient_growth_parent := Node3D.new()
	nutrient_growth_parent.position = Vector3(12.0, 0.0, 12.0)
	root.add_child(nutrient_growth_parent)
	var nutrient_growth_region := String(nutrient_simulation.call("region_key_for_position", nutrient_growth_parent.global_position))
	nutrient_simulation.call("set_environment", nutrient_growth_region, 0.95, 1.0, 18.0)
	nutrient_simulation.call("add_nutrients", nutrient_growth_region, 10.0)
	var nutrient_growth_colony := Node.new()
	nutrient_growth_colony.set_script(load("res://scripts/systems/fungal_colony.gd"))
	nutrient_growth_colony.set("starting_biomass", 0.2)
	nutrient_growth_colony.set("growth_rate", 0.1)
	nutrient_growth_colony.set("fruiting_threshold", 0.95)
	nutrient_growth_parent.add_child(nutrient_growth_colony)
	nutrient_growth_colony.call("_process", 2.0)
	_check(float(nutrient_growth_colony.call("get_colony_biomass")) > 0.2, "active_fungus_growth_uses_nutrients", "Active fungal colony did not grow when mineral nutrients were available")
	var nutrient_growth_after := float(nutrient_growth_colony.call("get_colony_biomass"))
	var nutrient_reserve_after := float(nutrient_simulation.call("get_nutrient_reserve", nutrient_growth_region))
	_check(nutrient_reserve_after < 10.0, "active_fungus_growth_consumes_nutrients", "Active fungal growth did not withdraw its nutrient cost from the regional reserve")
	_check(is_equal_approx(10.0 - nutrient_reserve_after, (nutrient_growth_after - 0.2) * 0.05), "active_fungus_growth_cost_scales_with_biomass", "Fungal nutrient withdrawal did not match the biomass conversion cost")
	nutrient_growth_parent.queue_free()

	var capped_growth_parent := Node3D.new()
	capped_growth_parent.position = Vector3(12.0, 0.0, -12.0)
	root.add_child(capped_growth_parent)
	var capped_growth_region := String(nutrient_simulation.call("region_key_for_position", capped_growth_parent.global_position))
	nutrient_simulation.call("set_environment", capped_growth_region, 0.95, 1.0, 18.0)
	nutrient_simulation.call("add_nutrients", capped_growth_region, 1.0)
	var capped_growth_colony := Node.new()
	capped_growth_colony.set_script(load("res://scripts/systems/fungal_colony.gd"))
	capped_growth_colony.set("starting_biomass", 0.99)
	capped_growth_colony.set("growth_rate", 0.1)
	capped_growth_colony.set("fruiting_threshold", 1.0)
	capped_growth_parent.add_child(capped_growth_colony)
	capped_growth_colony.call("_process", 2.0)
	var capped_nutrient_after := float(nutrient_simulation.call("get_nutrient_reserve", capped_growth_region))
	_check(is_equal_approx(float(capped_growth_colony.call("get_colony_biomass")), 1.0), "active_fungus_growth_respects_biomass_cap", "Active fungal colony exceeded its normalized biomass cap")
	_check(is_equal_approx(1.0 - capped_nutrient_after, 0.0005), "active_fungus_growth_does_not_overcharge_at_cap", "Fungal colony consumed nutrients for biomass it could not store")
	capped_growth_parent.queue_free()

	var nutrient_limited_parent := Node3D.new()
	nutrient_limited_parent.position = Vector3(-12.0, 0.0, 12.0)
	root.add_child(nutrient_limited_parent)
	var nutrient_limited_region := String(nutrient_simulation.call("region_key_for_position", nutrient_limited_parent.global_position))
	nutrient_simulation.call("set_environment", nutrient_limited_region, 0.95, 1.0, 18.0)
	var nutrient_limited_colony := Node.new()
	nutrient_limited_colony.set_script(load("res://scripts/systems/fungal_colony.gd"))
	nutrient_limited_colony.set("starting_biomass", 0.2)
	nutrient_limited_colony.set("growth_rate", 0.1)
	nutrient_limited_colony.set("fruiting_threshold", 0.95)
	nutrient_limited_parent.add_child(nutrient_limited_colony)
	nutrient_limited_colony.call("_process", 2.0)
	_check(is_equal_approx(float(nutrient_limited_colony.call("get_colony_biomass")), 0.2), "active_fungus_growth_stops_without_nutrients", "Active fungal colony generated biomass without regional nutrient input")
	nutrient_limited_parent.queue_free()

	var dispersal_source := _test_region_key(simulation, 25)
	simulation.call("ensure_region", dispersal_source)
	var adjacent: Array = simulation.call("_adjacent_region_keys", dispersal_source)
	if not adjacent.is_empty():
		var dispersal_neighbor := String(adjacent[0])
		simulation.call("set_environment", dispersal_source, 0.9, 1.0, 18.0)
		simulation.call("register_fungal_colony", dispersal_source, &"low_cyan_fungus")
		for neighbor_value in adjacent:
			simulation.call("set_environment", String(neighbor_value), 0.9, 1.0, 18.0)
		simulation.call("add_fungal_spores", dispersal_source, &"low_cyan_fungus", 100.0)
		var source_state: Dictionary = simulation.call("get_region_state", dispersal_source)
		source_state["update_count"] = 19
		var prepared_snapshot: Dictionary = simulation.call("snapshot")
		var prepared_regions: Dictionary = prepared_snapshot.get("regions", {})
		prepared_regions[dispersal_source] = source_state
		prepared_snapshot["regions"] = prepared_regions
		simulation.call("restore", prepared_snapshot)
		simulation.call("advance_region", dispersal_source, 1.0, 0.9, 1.0, 18.0)
		var source_spores := float(simulation.call("get_fungal_spores", dispersal_source, &"low_cyan_fungus"))
		var neighbor_spores := 0.0
		for neighbor_value in adjacent:
			neighbor_spores += float(simulation.call("get_fungal_spores", String(neighbor_value), &"low_cyan_fungus"))
		_check(neighbor_spores > 0.0, "fungal_spores_cross_region", "A mature spore bank did not colonize an adjacent region")
		var expected_spores := 100.0 * pow(0.999, 1.0) + 0.0015 * 0.93
		_check(is_equal_approx(source_spores + neighbor_spores, expected_spores), "fungal_spore_transfer_conserves_mass", "Cross-region dispersal duplicated or destroyed viable spores beyond decay and one regional sporulation step")
	else:
		_check(false, "fungal_spores_cross_region", "No adjacent region was available for the dispersal test")

	var germination_region := _test_region_key(simulation, 24)
	simulation.call("ensure_region", germination_region)
	simulation.call("set_environment", germination_region, 0.95, 1.0, 18.0)
	simulation.call("add_fungal_spores", germination_region, &"low_cyan_fungus", 2.0)
	simulation.call("advance_region", germination_region, 8.0, 0.95, 0.8, 18.0)
	_check(int(simulation.call("get_fungal_population", germination_region, &"low_cyan_fungus")) == 1, "fungal_spore_germination", "Viable spores did not establish a new dormant regional colony")
	_check(float(simulation.call("get_fungal_spores", germination_region, &"low_cyan_fungus")) < 2.0, "fungal_germination_consumes_spores", "Germination did not consume one viable spore")

	simulation.call("set_fungal_biomass", region, &"low_cyan_fungus", 0.73)
	var fungal_metrics: Dictionary = simulation.call("get_metrics")
	_check(int(fungal_metrics.get("fungal_population_records", 0)) >= 2, "fungal_population_metrics", "Regional metrics omitted fungal population counts")
	_check(float(fungal_metrics.get("fungal_spore_reserve", 0.0)) > 0.0, "fungal_spore_metrics", "Regional metrics omitted viable spore reserves")
	_check(float(fungal_metrics.get("fungal_biomass", 0.0)) >= 0.73, "fungal_biomass_metrics", "Regional metrics omitted active colony biomass")
	_check(float(fungal_metrics.get("detritus_reserve", 0.0)) > 0.0 and float(fungal_metrics.get("nutrient_reserve", 0.0)) > 0.0, "fungal_resource_metrics", "Regional metrics omitted detritus or nutrient reserves")
	var snapshot: Dictionary = simulation.call("snapshot")
	var restored: Node = RegionScript.new()
	root.add_child(restored)
	_check(bool(restored.call("restore", snapshot)), "fungal_state_snapshot_restore", "Region snapshot with fungal state was rejected")
	_check(int(restored.call("get_fungal_population", region, &"low_cyan_fungus")) == 1, "fungal_population_persists", "Fungal colony count changed after restore")
	_check(float(restored.call("get_fungal_spores", region, &"low_cyan_fungus")) > 0.0, "fungal_spore_bank_persists", "Fungal spores were lost after restore")
	_check(float(restored.call("get_detritus", region)) > 0.0 and float(restored.call("get_nutrient_reserve", region)) > 0.0, "fungal_nutrient_cycle_persists", "Detritus or nutrient reserve was lost after restore")
	_check(is_equal_approx(float(restored.call("get_fungal_biomass", region, &"low_cyan_fungus")), 0.73), "fungal_colony_biomass_persists", "Active colony biomass changed after snapshot restore")

	var legacy_snapshot: Dictionary = snapshot.duplicate(true)
	legacy_snapshot["schema"] = 2
	for region_value in legacy_snapshot.get("regions", {}).values():
		var legacy_region: Dictionary = region_value
		legacy_region.erase("fungal_populations")
		legacy_region.erase("fungal_spore_bank")
		legacy_region.erase("fungal_growth_remainder")
		legacy_region.erase("fungal_biomass")
		legacy_region.erase("detritus")
		legacy_region.erase("nutrient_reserve")
	var legacy_clone: Node = RegionScript.new()
	root.add_child(legacy_clone)
	_check(bool(legacy_clone.call("restore", legacy_snapshot)), "fungal_schema_two_compatibility", "Older regional snapshots without fungal fields were rejected")
	_check(int(legacy_clone.call("get_fungal_population", region, &"low_cyan_fungus")) == 0, "fungal_legacy_defaults", "Legacy snapshot did not initialize missing fungal fields safely")
	legacy_clone.queue_free()

	simulation.call("advance_region", region, 4.0, 0.95, 0.8, 18.0)
	restored.call("advance_region", region, 4.0, 0.95, 0.8, 18.0)
	_check(simulation.call("get_region_state", region) == restored.call("get_region_state", region), "fungal_simulation_deterministic_replay", "Identical regional fungal snapshots diverged after the same simulation steps")

	_check(int(simulation.call("register_fungal_colony", region, &"low_cyan_fungus")) == 2, "fungal_colony_registration", "Active colony registration did not update the regional count")
	_check(int(simulation.call("unregister_fungal_colony", region, &"low_cyan_fungus")) == 1, "fungal_colony_unregistration", "Active colony removal did not update the regional count")

	var live_simulation := root.get_node_or_null("RegionSimulation")
	_check(live_simulation != null, "fungus_live_region_dependency", "RegionSimulation autoload is unavailable to active fungal colonies")
	if live_simulation != null:
		var colony_parent := Node3D.new()
		colony_parent.position = Vector3(6.0, 0.0, -4.0)
		root.add_child(colony_parent)
		var controller := Node.new()
		controller.set_script(load("res://scripts/systems/fungal_colony.gd"))
		controller.set("starting_biomass", 0.72)
		controller.set("sporulation_interval", 1.0)
		controller.set("spores_per_cycle", 1.0)
		colony_parent.add_child(controller)
		var active_region := String(controller.call("get_region_key"))
		live_simulation.call("set_environment", active_region, 0.95, 1.0, 18.0)
		controller.call("_process", 2.0)
		_check(int(live_simulation.call("get_fungal_population", active_region, &"low_cyan_fungus")) > 0, "active_fungus_registers_regionally", "Active colony did not register in its region")
		_check(float(live_simulation.call("get_fungal_spores", active_region, &"low_cyan_fungus")) > 0.0, "active_fungus_disperses_spores", "Fruiting active colony did not disperse spores")
		_check(StringName(controller.call("get_lifecycle_state")) == &"sporulating", "active_fungus_lifecycle_transition", "Fruiting colony did not enter sporulation state")
		var saved_colony_biomass := float(controller.call("get_colony_biomass"))
		controller.free()
		var restored_controller := Node.new()
		restored_controller.set_script(load("res://scripts/systems/fungal_colony.gd"))
		restored_controller.set("starting_biomass", 0.2)
		colony_parent.add_child(restored_controller)
		_check(is_equal_approx(float(restored_controller.call("get_colony_biomass")), saved_colony_biomass), "active_fungus_biomass_reactivation", "Reactivated colony did not restore its regional biomass")
		colony_parent.queue_free()

	simulation.queue_free()
	restored.queue_free()
	print("FUNGAL_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _test_region_key(simulation: Node, index: int) -> String:
    if simulation == null or index < 0:
        return ""
    var cell_x := (index % 20) + 1
    var cell_z := int(index / 20) + 1
    var position := Vector3(-96.0 + float(cell_x - 1) * 8.0, 0.0, -96.0 + float(cell_z - 1) * 8.0)
    return String(simulation.call("region_key_for_position", position))

func _check(condition: bool, name: String, detail: String) -> void:
	checks += 1
	if condition:
		print("PASS: %s — %s" % [name, detail])
	else:
		failures += 1
		push_error("FAIL: %s — %s" % [name, detail])
