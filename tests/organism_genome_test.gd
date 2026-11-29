extends SceneTree
## Focused deterministic inheritance and grazer phenotype regression tests.

const GenomeModel = preload("res://scripts/systems/organism_genome.gd")
const GrazerScript = preload("res://scripts/creatures/grazer.gd")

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
	ecosystem.set("_region_simulation", null)
	ecosystem.set("_spatial_index", null)
	ecosystem.set("population_cap", 8)
	var parent_one: Node3D = GrazerScript.new()
	var parent_two: Node3D = GrazerScript.new()
	parent_one.name = "GenomeParentOne"
	parent_two.name = "GenomeParentTwo"
	parent_one.position = Vector3(0.0, 1.0, 0.0)
	parent_two.position = Vector3(2.0, 1.0, 0.0)
	world.add_child(parent_one)
	world.add_child(parent_two)
	parent_one.call("set_genome", parent_a)
	parent_two.call("set_genome", parent_b)
	parent_one.set("age_seconds", 200.0)
	parent_two.set("age_seconds", 200.0)
	parent_one.set("energy", 90.0)
	parent_two.set("energy", 90.0)
	parent_one.set("health", 90.0)
	parent_two.set("health", 90.0)
	var offspring := ecosystem.call("reproduce_grazer", parent_one, parent_two) as Node3D
	_check(offspring != null, "ecosystem_creates_offspring", "Eligible nearby grazers did not produce an offspring")
	if offspring != null:
		var offspring_genome: Dictionary = offspring.call("get_genome")
		_check(offspring_genome.size() == 4, "offspring_has_inherited_genome", "Spawned grazer did not receive a diploid genome")
		_check(float(parent_one.get("reproduction_cooldown")) > 0.0 and float(parent_two.get("reproduction_cooldown")) > 0.0, "offspring_applies_parent_cooldowns", "Successful reproduction did not apply cooldown to both parents")
		_check(float(offspring.get("age_seconds")) == 0.0, "offspring_starts_juvenile", "New offspring did not start at age zero")

	low_resilience.queue_free()
	high_resilience.queue_free()
	climate_grazer.queue_free()
	restored.queue_free()
	if offspring != null:
		offspring.queue_free()
	parent_one.queue_free()
	parent_two.queue_free()
	ecosystem.queue_free()
	world.queue_free()
	print("GENOME_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, name: String, detail: String) -> void:
	checks += 1
	if condition:
		print("PASS: %s — %s" % [name, detail])
	else:
		failures += 1
		push_error("FAIL: %s — %s" % [name, detail])
