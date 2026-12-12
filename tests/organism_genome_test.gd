extends SceneTree
## Focused deterministic inheritance and grazer phenotype regression tests.

const GenomeModel = preload("res://scripts/systems/organism_genome.gd")
const GrazerScript = preload("res://scripts/creatures/grazer.gd")
const MothScript = preload("res://scripts/creatures/lumen_moth.gd")
const PredatorScript = preload("res://scripts/creatures/predator.gd")
const RegionScript = preload("res://scripts/systems/region_simulation.gd")

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var founder_a: Dictionary = GenomeModel.founder(4172)
	var founder_a_repeat: Dictionary = GenomeModel.founder(4172)
	var founder_b: Dictionary = GenomeModel.founder(4173)
	_check(founder_a == founder_a_repeat, "founder_seed_deterministic", "Same founder seed produced different alleles")
	_check(founder_a != founder_b, "founder_seed_distinct", "Different founder seeds produced identical genomes")

	var parent_a: Dictionary = GenomeModel.normalize({
		"thermal": [0.1, 0.2], "moisture": [0.3, 0.4],
		"mobility": [0.5, 0.6], "resilience": [0.7, 0.8],
	})
	var parent_b: Dictionary = GenomeModel.normalize({
		"thermal": [0.9, 1.0], "moisture": [0.7, 0.8],
		"mobility": [0.3, 0.4], "resilience": [0.1, 0.2],
	})
	var child: Dictionary = GenomeModel.inherit(parent_a, parent_b, 9001, 0.0)
	var child_repeat: Dictionary = GenomeModel.inherit(parent_a, parent_b, 9001, 0.0)
	_check(child == child_repeat, "inheritance_seed_deterministic", "Same inheritance seed produced different offspring")
	for locus in ["thermal", "moisture", "mobility", "resilience"]:
		var child_alleles: Array = child[locus]
		var a_alleles: Array = parent_a[locus]
		var b_alleles: Array = parent_b[locus]
		_check(a_alleles.has(child_alleles[0]) and b_alleles.has(child_alleles[1]), "mendelian_%s" % locus, "Offspring allele did not come from the corresponding parent")
		for allele in child_alleles:
			_check(float(allele) >= 0.0 and float(allele) <= 1.0, "allele_bounds_%s" % locus, "Inherited allele escaped normalized bounds")

	var mutated: Dictionary = GenomeModel.inherit(parent_a, parent_b, 9001, 0.25)
	var mutated_repeat: Dictionary = GenomeModel.inherit(parent_a, parent_b, 9001, 0.25)
	_check(mutated == mutated_repeat, "mutation_seed_deterministic", "Mutation was not deterministic for a fixed seed")
	var phenotype: Dictionary = GenomeModel.phenotype(child)
	_check(phenotype.size() == 4 and phenotype.has("resilience"), "phenotype_expression", "Diploid genome did not express all four trait means")

	var regional_simulation: Node = RegionScript.new()
	root.add_child(regional_simulation)
	var genome_region := String(regional_simulation.call("region_key_for_position", Vector3(100.0, 0.0, 100.0)))
	regional_simulation.call("ensure_region", genome_region)
	var phenotype_a: Dictionary = GenomeModel.phenotype(parent_a)
	var phenotype_b: Dictionary = GenomeModel.phenotype(parent_b)
	var pool_after_a: Dictionary = regional_simulation.call("record_individual_genome", genome_region, &"grazer", parent_a)
	_check(int(pool_after_a.get("sample_count", 0)) == 1 and is_equal_approx(float(pool_after_a.get("thermal_affinity", -1.0)), float(phenotype_a["thermal"])), "regional_gene_pool_first_sample", "First individual genome did not seed the regional trait pool")
	var pool_after_b: Dictionary = regional_simulation.call("record_individual_genome", genome_region, &"grazer", parent_b)
	var expected_thermal_mean := (float(phenotype_a["thermal"]) + float(phenotype_b["thermal"])) * 0.5
	_check(int(pool_after_b.get("sample_count", 0)) == 2 and is_equal_approx(float(pool_after_b.get("thermal_affinity", -1.0)), expected_thermal_mean), "regional_gene_pool_weighted_mean", "Regional trait means did not blend individual genome samples")
	_check(is_equal_approx(float(pool_after_b.get("resilience", -1.0)), (float(phenotype_a["resilience"]) + float(phenotype_b["resilience"])) * 0.5), "regional_gene_pool_resilience", "Regional pool did not preserve resilience phenotype")
	_check(float(pool_after_b.get("diversity", 0.0)) > float(pool_after_a.get("diversity", 0.0)), "regional_gene_pool_diversity_feedback", "Allele heterozygosity and between-genome variation did not increase regional diversity")
	var migration_source := String(regional_simulation.call("region_key_for_position", Vector3(-10.0, 0.0, 0.0)))
	var migration_target := String(regional_simulation.call("region_key_for_position", Vector3(10.0, 0.0, 0.0)))
	regional_simulation.call("set_population", migration_source, &"grazer", 10)
	regional_simulation.call("set_population", migration_target, &"grazer", 5)
	for _sample in range(10):
		regional_simulation.call("record_individual_genome", migration_source, &"grazer", parent_a)
	for _sample in range(5):
		regional_simulation.call("record_individual_genome", migration_target, &"grazer", parent_b)
	_check(int(regional_simulation.call("migrate_population", migration_source, migration_target, &"grazer", 4)) == 4, "regional_genome_sample_migration", "Regional gene-pool migration did not move the requested population")
	var source_pool_after_migration: Dictionary = regional_simulation.call("get_gene_pool", migration_source, &"grazer")
	var target_pool_after_migration: Dictionary = regional_simulation.call("get_gene_pool", migration_target, &"grazer")
	_check(int(source_pool_after_migration.get("sample_count", 0)) == 6 and int(target_pool_after_migration.get("sample_count", 0)) == 9, "regional_genome_sample_conservation", "Individual genome sample counts were not apportioned with migrating populations")
	var expected_migrated_thermal := (float(phenotype_b["thermal"]) * 5.0 + float(phenotype_a["thermal"]) * 4.0) / 9.0
	_check(is_equal_approx(float(target_pool_after_migration.get("thermal_affinity", -1.0)), expected_migrated_thermal), "regional_genome_migration_weighting", "Destination gene-pool mean did not blend resident and migrant traits by population")
	var regional_metrics: Dictionary = regional_simulation.call("get_metrics")
	var expected_tracked_genome_samples := int(pool_after_b.get("sample_count", 0)) + int(source_pool_after_migration.get("sample_count", 0)) + int(target_pool_after_migration.get("sample_count", 0))
	_check(int(regional_metrics.get("tracked_genome_samples", 0)) == expected_tracked_genome_samples, "regional_genome_sample_metrics", "Regional metrics did not count all tracked individual genome samples")
	var regional_snapshot: Dictionary = regional_simulation.call("snapshot")
	var regional_restore: Node = RegionScript.new()
	root.add_child(regional_restore)
	_check(bool(regional_restore.call("restore", regional_snapshot)), "regional_gene_pool_snapshot_restore", "Regional gene pool snapshot was rejected")
	var restored_pool: Dictionary = regional_restore.call("get_gene_pool", genome_region, &"grazer")
	_check(int(restored_pool.get("sample_count", 0)) == 2 and is_equal_approx(float(restored_pool.get("thermal_affinity", -1.0)), expected_thermal_mean), "regional_gene_pool_persistence", "Individual genome samples were not persisted with the regional pool")



	var low_resilience: Node = GrazerScript.new()
	var high_resilience: Node = GrazerScript.new()
	root.add_child(low_resilience)
	root.add_child(high_resilience)
	low_resilience.call("set_genome", {
		"thermal": [0.5, 0.5], "moisture": [0.5, 0.5],
		"mobility": [0.5, 0.5], "resilience": [0.0, 0.0],
	})
	high_resilience.call("set_genome", {
		"thermal": [0.5, 0.5], "moisture": [0.5, 0.5],
		"mobility": [0.5, 0.5], "resilience": [1.0, 1.0],
	})
	low_resilience.set("energy", 0.0)
	high_resilience.set("energy", 0.0)
	low_resilience.call("_advance_physiology", 1.0)
	high_resilience.call("_advance_physiology", 1.0)
	_check(float(high_resilience.get("health")) > float(low_resilience.get("health")), "resilience_phenotype_affects_starvation", "Resilience alleles did not reduce starvation damage")

	var climate_grazer: Node = GrazerScript.new()
	root.add_child(climate_grazer)
	climate_grazer.call("set_genome", {
		"thermal": [0.6, 0.6], "moisture": [0.5, 0.5],
		"mobility": [0.5, 0.5], "resilience": [0.5, 0.5],
	})
	var matched_climate := float(climate_grazer.call("get_climate_fitness_for_environment", 20.0, 0.5))
	var mismatched_climate := float(climate_grazer.call("get_climate_fitness_for_environment", -10.0, 1.0))
	_check(matched_climate > mismatched_climate, "climate_genes_affect_fitness", "Thermal and moisture alleles did not change environmental suitability")

	var saved: Dictionary = high_resilience.call("get_persistence_state")
	var restored: Node = GrazerScript.new()
	root.add_child(restored)
	restored.call("restore_persistence_state", saved)
	_check(restored.call("get_genome") == high_resilience.call("get_genome"), "genome_persistence_round_trip", "Grazer genome changed after persistence restore")

	restored.set("age_seconds", 121.0)
	restored.set("energy", 80.0)
	restored.set("health", 90.0)
	_check(bool(restored.call("can_reproduce")), "mature_grazer_reproduction_gate", "Healthy, energetic adult was not eligible to reproduce")
	restored.call("mark_reproduced")
	_check(not bool(restored.call("can_reproduce")), "reproduction_cooldown_gate", "Parent could reproduce again before cooldown")
	restored.call("_advance_physiology", 91.0)
	restored.set("energy", 80.0)
	restored.set("health", 90.0)
	_check(bool(restored.call("can_reproduce")), "reproduction_cooldown_expires", "Reproduction cooldown did not expire")

	var world := Node3D.new()
	root.add_child(world)
	var ecosystem: Node = load("res://scripts/systems/ecosystem.gd").new()
	root.add_child(ecosystem)
	ecosystem.set("_world", world)
	ecosystem.set("_region_simulation", regional_simulation)
	ecosystem.set("_spatial_index", SeedriftSpatialIndex.new())
	ecosystem.get("_spatial_index").cell_size = 8.0
	ecosystem.set("population_cap", 8)
	_check(bool(ecosystem.call("spawn_creature", &"grazer", Vector3(1.0, 1.0, 0.0))), "ecosystem_spawn_feeds_regional_gene_pool", "New active grazer could not be spawned for gene-pool integration")
	var initial_gene_pool: Dictionary = regional_simulation.call("get_species_traits", String(regional_simulation.call("region_key_for_position", Vector3(1.0, 1.0, 0.0))), &"grazer")
	var initial_gene_samples := int(initial_gene_pool.get("sample_count", 0))
	_check(initial_gene_samples == 1, "ecosystem_records_new_grazer_genome", "Newly spawned grazer genome was not added to its regional gene pool")
	_check(bool(ecosystem.call("spawn_creature", &"predator", Vector3(20.0, 1.0, 20.0))), "ecosystem_spawn_predator", "Rift Stalker could not be spawned for genetic integration")
	var predator_region := String(regional_simulation.call("region_key_for_position", Vector3(20.0, 1.0, 20.0)))
	var predator_pool: Dictionary = regional_simulation.call("get_species_traits", predator_region, &"predator")
	_check(int(predator_pool.get("sample_count", 0)) == 1, "ecosystem_records_predator_genome", "Newly spawned Rift Stalker genome was not added to its regional gene pool")
	_check(bool(ecosystem.call("spawn_creature", &"moth", Vector3(24.0, 2.0, 20.0))), "ecosystem_spawn_moth", "Lumen moth could not be spawned for genetic integration")
	var spawned_moths: Array = ecosystem.call("get_spawned_creatures")
	var spawned_moth := spawned_moths.back() as Node3D
	var moth_region := String(regional_simulation.call("region_key_for_position", spawned_moth.global_position))
	var moth_pool: Dictionary = regional_simulation.call("get_species_traits", moth_region, &"moth")
	_check(int(moth_pool.get("sample_count", 0)) == 1, "ecosystem_records_moth_genome", "Newly spawned Lumen Moth genome was not added to its regional gene pool")
	var parent_one: Node3D = GrazerScript.new()
	var parent_two: Node3D = GrazerScript.new()
	parent_one.name = "GenomeParentOne"
	parent_two.name = "GenomeParentTwo"
	parent_one.position = Vector3(100.0, 1.0, 100.0)
	parent_two.position = Vector3(102.0, 1.0, 100.0)
	world.add_child(parent_one)
	world.add_child(parent_two)
	ecosystem.call("_initialize_spatial_cache")
	parent_one.call("set_genome", parent_a)
	parent_two.call("set_genome", parent_b)
	parent_one.set("age_seconds", 200.0)
	parent_two.set("age_seconds", 200.0)
	parent_one.set("energy", 90.0)
	parent_two.set("energy", 90.0)
	parent_one.set("health", 90.0)
	parent_two.set("health", 90.0)
	var ordered_parent_ids: Array[String] = [String(parent_one.get_meta("seedrift_entity_id", parent_one.name)), String(parent_two.get_meta("seedrift_entity_id", parent_two.name))]
	ordered_parent_ids.sort()
	var placement_seed := hash("%s|%s|%d" % [ordered_parent_ids[0], ordered_parent_ids[1], 1])
	var first_placement: Dictionary = ecosystem.call("_find_offspring_position", parent_one, parent_two, placement_seed)
	var repeated_placement: Dictionary = ecosystem.call("_find_offspring_position", parent_one, parent_two, placement_seed)
	var first_placement_position: Vector3 = first_placement.get("position", Vector3.ZERO)
	var repeated_placement_position: Vector3 = repeated_placement.get("position", Vector3.ONE)
	_check(bool(first_placement.get("valid", false)) and first_placement_position.is_equal_approx(repeated_placement_position), "offspring_placement_deterministic", "Identical parent identities produced different offspring placement")
	var offspring := ecosystem.call("reproduce_grazer", parent_one, parent_two) as Node3D
	_check(offspring != null, "ecosystem_creates_offspring", "Eligible nearby grazers did not produce an offspring")
	if offspring != null:
		var offspring_genome: Dictionary = offspring.call("get_genome")
		_check(offspring_genome.size() == 4, "offspring_has_inherited_genome", "Spawned grazer did not receive a diploid genome")
		_check(float(parent_one.get("reproduction_cooldown")) > 0.0 and float(parent_two.get("reproduction_cooldown")) > 0.0, "offspring_applies_parent_cooldowns", "Successful reproduction did not apply cooldown to both parents")
		_check(float(offspring.get("age_seconds")) == 0.0, "offspring_starts_juvenile", "New offspring did not start at age zero")
		_check(parent_one.global_position.distance_to(offspring.global_position) >= 1.25 and parent_two.global_position.distance_to(offspring.global_position) >= 1.25, "offspring_birth_spacing", "Offspring spawned inside a parent collision/spacing radius")
		var offspring_region := String(regional_simulation.call("region_key_for_position", offspring.global_position))
		var offspring_pool: Dictionary = regional_simulation.call("get_species_traits", offspring_region, &"grazer")
		_check(int(offspring_pool.get("sample_count", 0)) >= initial_gene_samples + 1, "offspring_updates_regional_gene_pool", "Inherited offspring genome did not contribute to the regional gene pool")

	var predator_parent_one: Node3D = PredatorScript.new()
	var predator_parent_two: Node3D = PredatorScript.new()
	predator_parent_one.name = "GenomePredatorParentOne"
	predator_parent_two.name = "GenomePredatorParentTwo"
	predator_parent_one.position = Vector3(30.0, 1.0, 30.0)
	predator_parent_two.position = Vector3(32.0, 1.0, 30.0)
	world.add_child(predator_parent_one)
	world.add_child(predator_parent_two)
	ecosystem.call("_register_spatial_creature", predator_parent_one)
	ecosystem.call("_register_spatial_creature", predator_parent_two)
	predator_parent_one.call("set_genome", parent_a)
	predator_parent_two.call("set_genome", parent_b)
	for predator_parent in [predator_parent_one, predator_parent_two]:
		predator_parent.set("age_seconds", 200.0)
		predator_parent.set("energy", 90.0)
		predator_parent.set("health", 90.0)
	var predator_offspring := ecosystem.call("reproduce_predator", predator_parent_one, predator_parent_two) as Node3D
	_check(predator_offspring != null, "ecosystem_creates_predator_offspring", "Eligible nearby Rift Stalkers did not produce an offspring")
	if predator_offspring != null:
		_check(predator_offspring.call("get_genome").size() == 4, "predator_offspring_inherits_genome", "Rift Stalker offspring did not receive a diploid genome")
		_check(float(predator_parent_one.get("reproduction_cooldown")) > 0.0 and float(predator_parent_two.get("reproduction_cooldown")) > 0.0, "predator_offspring_applies_cooldowns", "Successful predator reproduction did not apply parent cooldowns")
		predator_offspring.queue_free()
	predator_parent_one.queue_free()
	predator_parent_two.queue_free()

	var moth_parent_one: Node3D = MothScript.new()
	var moth_parent_two: Node3D = MothScript.new()
	moth_parent_one.name = "GenomeMothParentOne"
	moth_parent_two.name = "GenomeMothParentTwo"
	moth_parent_one.position = Vector3(40.0, 2.0, 40.0)
	moth_parent_two.position = Vector3(42.0, 2.0, 40.0)
	world.add_child(moth_parent_one)
	world.add_child(moth_parent_two)
	ecosystem.call("_register_spatial_creature", moth_parent_one)
	ecosystem.call("_register_spatial_creature", moth_parent_two)
	moth_parent_one.call("set_genome", parent_a)
	moth_parent_two.call("set_genome", parent_b)
	for moth_parent in [moth_parent_one, moth_parent_two]:
		moth_parent.set("age_seconds", 60.0)
		moth_parent.set("nectar_energy", 90.0)
		moth_parent.set("health", 35.0)
	var moth_offspring := ecosystem.call("reproduce_moth", moth_parent_one, moth_parent_two) as Node3D
	_check(moth_offspring != null, "ecosystem_creates_moth_offspring", "Eligible nearby Lumen Moths did not produce an offspring")
	if moth_offspring != null:
		_check(moth_offspring.call("get_genome").size() == 4, "moth_offspring_inherits_genome", "Lumen Moth offspring did not receive a diploid genome")
		_check(float(moth_parent_one.get("reproduction_cooldown")) > 0.0 and float(moth_parent_two.get("reproduction_cooldown")) > 0.0, "moth_offspring_applies_cooldowns", "Successful moth reproduction did not apply parent cooldowns")
		moth_offspring.queue_free()
	moth_parent_one.queue_free()
	moth_parent_two.queue_free()

	low_resilience.queue_free()
	high_resilience.queue_free()
	climate_grazer.queue_free()
	restored.queue_free()
	if offspring != null:
		offspring.queue_free()
	parent_one.queue_free()
	parent_two.queue_free()
	ecosystem.queue_free()
	regional_restore.queue_free()
	regional_simulation.queue_free()
	world.queue_free()
	await process_frame
	print("GENOME_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, name: String, detail: String) -> void:
	checks += 1
	if condition:
		print("PASS: %s — %s" % [name, detail])
	else:
		failures += 1
		push_error("FAIL: %s — %s" % [name, detail])
