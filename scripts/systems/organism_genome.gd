class_name SeedriftGenome
extends RefCounted
## Compact diploid genotype. Each locus stores two normalized alleles.
## Deterministic seeds make inheritance reproducible across save/load and tests.

const LOCI := [&"thermal", &"moisture", &"mobility", &"resilience"]

static func founder(seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = maxi(absi(seed), 1)
	var genome := {}
	for locus in LOCI:
		var center := rng.randf_range(0.25, 0.75)
		genome[String(locus)] = [
			clampf(center + rng.randf_range(-0.12, 0.12), 0.0, 1.0),
			clampf(center + rng.randf_range(-0.12, 0.12), 0.0, 1.0),
		]
	return genome

static func normalize(genome: Dictionary) -> Dictionary:
	var normalized := {}
	for locus in LOCI:
		var key := String(locus)
		var alleles: Variant = genome.get(key, [0.5, 0.5])
		if typeof(alleles) != TYPE_ARRAY or alleles.size() < 2:
			alleles = [0.5, 0.5]
		normalized[key] = [
			clampf(float(alleles[0]), 0.0, 1.0),
			clampf(float(alleles[1]), 0.0, 1.0),
		]
	return normalized

static func inherit(parent_a: Dictionary, parent_b: Dictionary, seed: int, mutation_rate: float = 0.015) -> Dictionary:
	var a := normalize(parent_a)
	var b := normalize(parent_b)
	var rng := RandomNumberGenerator.new()
	rng.seed = maxi(absi(seed), 1)
	var mutation := clampf(mutation_rate, 0.0, 0.25)
	var child := {}
	for locus in LOCI:
		var key := String(locus)
		var inherited_a: Array = a[key]
		var inherited_b: Array = b[key]
		var allele_a := float(inherited_a[rng.randi_range(0, 1)])
		var allele_b := float(inherited_b[rng.randi_range(0, 1)])
		if rng.randf() < mutation:
			allele_a += rng.randf_range(-mutation, mutation)
		if rng.randf() < mutation:
			allele_b += rng.randf_range(-mutation, mutation)
		child[key] = [clampf(allele_a, 0.0, 1.0), clampf(allele_b, 0.0, 1.0)]
	return child

static func phenotype(genome: Dictionary) -> Dictionary:
	var normalized := normalize(genome)
	var result := {}
	for locus in LOCI:
		var alleles: Array = normalized[String(locus)]
		result[String(locus)] = (float(alleles[0]) + float(alleles[1])) * 0.5
	return result
