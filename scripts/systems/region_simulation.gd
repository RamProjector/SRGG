class_name SeedriftRegionSimulation
extends Node

const GenomeModel = preload("res://scripts/systems/organism_genome.gd")
const PhysicalMaterials = preload("res://scripts/world/physical_material_library.gd")
## Compact, persistent simulation state for regions without active scene entities.
## This layer owns ecological aggregates, not creature nodes or visual assets.

const SAVE_SCHEMA := 3
const DEFAULT_REGION_SIZE := 8.0
const DEFAULT_FIXED_STEP := 1.0
const MAX_STEPS_PER_ADVANCE := 8
const MAX_TIME_DEBT_SECONDS := 60.0
const MAX_FIXED_STEP_SECONDS := 5.0
const CLIMATE_MIGRATION_INTERVAL_STEPS := 30
const CLIMATE_MIGRATION_ADVANTAGE := 0.12
const MAX_REGIONAL_POPULATION_PER_SPECIES := 1000000
const MAX_SIMULATED_SPECIES_PER_REGION := 64
const FUNGAL_BIRTH_NUTRIENT_COST := 0.01
const FLORA_BIRTH_NUTRIENT_COST := 0.001
const DETRITIVORE_FOOD_PER_INDIVIDUAL := 0.003
const DETRITIVORE_ORGANIC_RETURN_FRACTION := 0.35
const DETRITIVORE_MINERAL_RETURN_FRACTION := 0.20
const DETRITIVORE_GROWTH_PER_FOOD_STEP := 0.0015
const DETRITIVORE_STARVATION_PER_STEP := 0.002
const FAUNA_CARCASS_DETRITUS_PER_DEATH := 0.05

@export var region_size := DEFAULT_REGION_SIZE
@export var world_half_extent := 18.0
@export var fixed_step_seconds := DEFAULT_FIXED_STEP
@export_range(1, 64, 1) var max_regions_per_frame := 1
@export_range(1, 100000, 1) var max_dormant_entity_records := 512

var _regions: Dictionary = {}
var _region_order: Array[String] = []
var _round_robin_cursor := 0
var _simulation_clock := 0.0
var _next_entity_serial := 1
var _dormant_entities: Dictionary = {}
var _dormant_spatial_index := SeedriftSpatialIndex.new()
var _region_spatial_index := SeedriftSpatialIndex.new()
var _dormant_population_counts: Dictionary = {}
var _dormant_population_ids: Dictionary = {}
var _dormant_identity_population_keys: Dictionary = {}
var _planetary_world: Node

func _process(delta: float) -> void:
    advance_regions_budgeted(delta, max_regions_per_frame)

func region_key_for_position(position: Vector3) -> String:
    if not is_finite(position.x) or not is_finite(position.y) or not is_finite(position.z):
        return ""
    var normalized := _normalize_position(position)
    if world_half_extent > 0.0:
        var span := world_half_extent * 2.0
        var cell_count := maxi(ceili(span / maxf(region_size, 1.0)), 1)
        var cell_size := span / float(cell_count)
        var x := clampi(floori((normalized.x + world_half_extent) / cell_size), 0, cell_count - 1)
        var z := clampi(floori((normalized.z + world_half_extent) / cell_size), 0, cell_count - 1)
        return "%d:%d" % [x, z]
    var x := floori(normalized.x / maxf(region_size, 1.0))
    var z := floori(normalized.z / maxf(region_size, 1.0))
    return "%d:%d" % [x, z]

func ensure_region(region_key: String) -> Dictionary:
    if region_key.is_empty():
        return {}
    if not _regions.has(region_key):
        var state := _new_region_state()
        state["region_key"] = region_key
        _sample_region_climate(state, region_key)
        state["last_simulation_clock"] = _simulation_clock
        _regions[region_key] = state
        _region_order.append(region_key)
        if _region_spatial_index == null:
            _region_spatial_index = SeedriftSpatialIndex.new()
        _region_spatial_index.cell_size = maxf(region_size, 1.0)
        _region_spatial_index.wrap_half_extent = world_half_extent
        _region_spatial_index.insert(StringName(region_key), _region_center(region_key))
    else:
        var existing: Dictionary = _regions[region_key]
        var active_generation := _current_terrain_generation_version()
        var stored_generation := int(existing.get("terrain_generation_version", 0))
        var terrain_changed := active_generation > 0 and stored_generation != active_generation
        if not bool(existing.get("terrain_sampled", true)) or terrain_changed:
            var preserve_hydrology := terrain_changed or int(existing.get("update_count", 0)) > 0 or float(existing.get("simulated_seconds", 0.0)) > 0.0
            var saved_soil_water := float(existing.get("water_storage_mm", 0.0))
            var saved_surface_water := float(existing.get("surface_water_mm", 0.0))
            var saved_groundwater := float(existing.get("groundwater_storage_mm", 0.0))
            var saved_surface_ice := float(existing.get("surface_ice_mm", 0.0))
            _sample_region_climate(existing, region_key)
            if preserve_hydrology and bool(existing.get("terrain_sampled", false)):
                existing["water_storage_mm"] = clampf(saved_soil_water, 0.0, 1000.0)
                existing["surface_water_mm"] = clampf(saved_surface_water, 0.0, 500.0)
                existing["groundwater_storage_mm"] = clampf(saved_groundwater, 0.0, 1000.0)
                existing["surface_ice_mm"] = clampf(saved_surface_ice, 0.0, 500.0)
            _regions[region_key] = existing
    return _regions[region_key]

func get_region_state(region_key: String) -> Dictionary:
    if not _regions.has(region_key):
        return {}
    return (_regions[region_key] as Dictionary).duplicate(true)

func set_population(region_key: String, species_id: StringName, count: int) -> bool:
    if region_key.is_empty() or species_id == &"":
        return false
    var state := ensure_region(region_key)
    var populations: Dictionary = state["populations"]
    var explicit_count := int(_dormant_population_counts.get("%s|%s" % [region_key, String(species_id)], 0))
    populations[String(species_id)] = clampi(maxi(count, explicit_count), 0, MAX_REGIONAL_POPULATION_PER_SPECIES)
    state["populations"] = populations
    _regions[region_key] = state
    return true

func adjust_population(region_key: String, species_id: StringName, delta: int) -> int:
    if region_key.is_empty() or species_id == &"":
        return 0
    var state := ensure_region(region_key)
    var populations: Dictionary = state["populations"]
    var key := String(species_id)
    var explicit_count := int(_dormant_population_counts.get("%s|%s" % [region_key, key], 0))
    var next_count := clampi(maxi(int(populations.get(key, 0)) + delta, explicit_count), 0, MAX_REGIONAL_POPULATION_PER_SPECIES)
    populations[key] = next_count
    state["populations"] = populations
    _regions[region_key] = state
    return next_count


## Moves fauna toward adjacent regions when their climate is meaningfully more
## suitable. The operation is deterministic and conserves population counts.
func advance_climate_migration(source_region: String) -> int:
    var source: Dictionary = _regions.get(source_region, {})
    if source.is_empty():
        return 0
    var neighbors := _adjacent_region_keys(source_region)
    if neighbors.is_empty():
        return 0
    var populations: Dictionary = source.get("populations", {})
    var species_keys := _bounded_species_keys(populations)
    var moved_total := 0
    for species_value in species_keys:
        var species := StringName(species_value)
        var source_count := maxi(int(populations[species_value]), 0)
        if source_count < 5:
            continue
        var traits := _normalize_gene_pool(source.get("gene_pools", {}).get(String(species), {}))
        var mobility := float(traits["mobility"])
        if mobility < 0.2:
            continue
        var source_fitness := _climate_fitness(source, traits)
        var best_region := ""
        var best_advantage := CLIMATE_MIGRATION_ADVANTAGE
        for neighbor_key in neighbors:
            var neighbor: Dictionary = ensure_region(neighbor_key)
            var advantage := _climate_fitness(neighbor, traits) - source_fitness
            if advantage > best_advantage:
                best_advantage = advantage
                best_region = neighbor_key
        if best_region.is_empty():
            continue
        var requested := maxi(floori(float(source_count) * 0.02 * mobility), 1)
        moved_total += migrate_population(source_region, best_region, species, requested)
        source = _regions.get(source_region, source)
        populations = source.get("populations", {})
    return moved_total

func _climate_fitness(region: Dictionary, traits: Dictionary) -> float:
    var thermal_target := clampf((float(region.get("temperature", 20.0)) + 10.0) / 50.0, 0.0, 1.0)
    var moisture_target := clampf(float(region.get("moisture", 0.5)), 0.0, 1.0)
    var thermal_error := absf(float(traits.get("thermal_affinity", 0.5)) - thermal_target)
    var moisture_error := absf(float(traits.get("moisture_affinity", 0.5)) - moisture_target)
    return 1.0 - (thermal_error * 0.55 + moisture_error * 0.45)

func _is_valid_region_key_for_dimensions(region_key: String, size: float, half_extent: float) -> bool:
    var coordinates := region_key.split(":")
    if coordinates.size() != 2 or not coordinates[0].is_valid_int() or not coordinates[1].is_valid_int():
        return false
    if half_extent <= 0.0:
        return true
    var cell_count := maxi(ceili((half_extent * 2.0) / maxf(size, 1.0)), 1)
    var x := int(coordinates[0])
    var z := int(coordinates[1])
    return x >= 0 and x < cell_count and z >= 0 and z < cell_count

func _adjacent_region_keys_for_dimensions(region_key: String, size: float, half_extent: float) -> Array[String]:
    var coordinates := region_key.split(":")
    if coordinates.size() != 2 or not coordinates[0].is_valid_int() or not coordinates[1].is_valid_int():
        return []
    var x := int(coordinates[0])
    var z := int(coordinates[1])
    var cell_count := 0
    if half_extent > 0.0:
        cell_count = maxi(ceili((half_extent * 2.0) / maxf(size, 1.0)), 1)
    var candidates: Array[Vector2i] = [
        Vector2i(x - 1, z), Vector2i(x + 1, z),
        Vector2i(x, z - 1), Vector2i(x, z + 1),
    ]
    var result: Array[String] = []
    for candidate in candidates:
        var nx := candidate.x
        var nz := candidate.y
        if cell_count > 0:
            nx = posmod(nx, cell_count)
            nz = posmod(nz, cell_count)
        var key := "%d:%d" % [nx, nz]
        if key != region_key and not result.has(key):
            result.append(key)
    result.sort()
    return result

func _is_valid_region_key(region_key: String) -> bool:
    var coordinates := region_key.split(":")
    if coordinates.size() != 2 or not coordinates[0].is_valid_int() or not coordinates[1].is_valid_int():
        return false
    if world_half_extent <= 0.0:
        return true
    var cell_count := maxi(ceili((world_half_extent * 2.0) / maxf(region_size, 1.0)), 1)
    var x := int(coordinates[0])
    var z := int(coordinates[1])
    return x >= 0 and x < cell_count and z >= 0 and z < cell_count

func _adjacent_region_keys(region_key: String) -> Array[String]:
    var coordinates := region_key.split(":")
    if coordinates.size() != 2 or not coordinates[0].is_valid_int() or not coordinates[1].is_valid_int():
        return []
    var x := int(coordinates[0])
    var z := int(coordinates[1])
    var cell_count := 0
    if world_half_extent > 0.0:
        cell_count = maxi(ceili((world_half_extent * 2.0) / maxf(region_size, 1.0)), 1)
    var candidates: Array[Vector2i] = [
        Vector2i(x - 1, z), Vector2i(x + 1, z),
        Vector2i(x, z - 1), Vector2i(x, z + 1),
    ]
    var result: Array[String] = []
    for candidate in candidates:
        var nx := candidate.x
        var nz := candidate.y
        if cell_count > 0:
            nx = posmod(nx, cell_count)
            nz = posmod(nz, cell_count)
        var key := "%d:%d" % [nx, nz]
        if key != region_key and not result.has(key):
            result.append(key)
    result.sort()
    return result

## Transfers an anonymous population between regions without materializing nodes.
## Trait means are blended by population size so migration carries inheritance data.
func migrate_population(source_region: String, target_region: String, species_id: StringName, requested_count: int) -> int:
    if source_region.is_empty() or target_region.is_empty() or source_region == target_region or species_id == &"" or requested_count <= 0:
        return 0
    var source: Dictionary = _regions.get(source_region, {})
    if source.is_empty():
        return 0
    var source_populations: Dictionary = source.get("populations", {})
    var species_key := String(species_id)
    var source_count := maxi(int(source_populations.get(species_key, 0)), 0)
    var target := ensure_region(target_region)
    var target_populations: Dictionary = target.get("populations", {})
    var target_count := maxi(int(target_populations.get(species_key, 0)), 0)
    var target_capacity := maxi(MAX_REGIONAL_POPULATION_PER_SPECIES - target_count, 0)
    var moved := mini(mini(source_count, requested_count), target_capacity)
    if moved <= 0:
        return 0
    source_populations[species_key] = source_count - moved
    target_populations[species_key] = target_count + moved
    source["populations"] = source_populations
    target["populations"] = target_populations
    _migrate_dormant_records(source_region, target_region, species_key, moved)
    _blend_migrating_gene_pool(source, target, species_key, source_count, target_count, moved)
    _regions[source_region] = source
    _regions[target_region] = target
    return moved

func _index_dormant_entity(entity_id: StringName, position: Vector3, region_key: String, species_key: String) -> void:
    if entity_id == &"" or region_key.is_empty() or species_key.is_empty():
        return
    if not is_finite(position.x) or not is_finite(position.y) or not is_finite(position.z):
        return
    # Keep the derived per-region/species membership synchronized even if a
    # caller re-registers an identity after changing its canonical record.
    var existing_record: Dictionary = _dormant_entities.get(String(entity_id), {})
    var previous_region := String(existing_record.get("region_key", ""))
    var previous_species := String(existing_record.get("species_id", ""))
    if not previous_region.is_empty() and not previous_species.is_empty():
        if previous_region != region_key or previous_species != species_key:
            _unindex_dormant_entity(entity_id, previous_region, previous_species)
    if _dormant_spatial_index == null:
        _dormant_spatial_index = SeedriftSpatialIndex.new()
    _dormant_spatial_index.wrap_half_extent = world_half_extent
    if _dormant_spatial_index.contains(entity_id):
        _dormant_spatial_index.update(entity_id, position)
    else:
        _dormant_spatial_index.insert(entity_id, position)
    var population_key := "%s|%s" % [region_key, species_key]
    var population_ids: Dictionary = _dormant_population_ids.get(population_key, {})
    if population_ids.has(entity_id):
        _dormant_identity_population_keys[entity_id] = population_key
        return
    population_ids[entity_id] = true
    _dormant_population_ids[population_key] = population_ids
    _dormant_identity_population_keys[entity_id] = population_key
    _dormant_population_counts[population_key] = int(_dormant_population_counts.get(population_key, 0)) + 1

func _unindex_dormant_entity(entity_id: StringName, region_key: String, species_key: String) -> void:
    if entity_id == &"" or region_key.is_empty() or species_key.is_empty():
        return
    var population_key := "%s|%s" % [region_key, species_key]
    var population_ids: Dictionary = _dormant_population_ids.get(population_key, {})
    var membership_found := population_ids.has(entity_id)
    if membership_found:
        population_ids.erase(entity_id)
        if population_ids.is_empty():
            _dormant_population_ids.erase(population_key)
        else:
            _dormant_population_ids[population_key] = population_ids
        var next_count := maxi(int(_dormant_population_counts.get(population_key, 0)) - 1, 0)
        if next_count == 0:
            _dormant_population_counts.erase(population_key)
        else:
            _dormant_population_counts[population_key] = next_count
    # Only the canonical bucket owns the single spatial-index entry. Stale
    # duplicate bucket memberships are removed and counted independently.
    if String(_dormant_identity_population_keys.get(entity_id, "")) == population_key:
        _dormant_identity_population_keys.erase(entity_id)
        if _dormant_spatial_index != null:
            _dormant_spatial_index.remove(entity_id)

func _unindex_dormant_identity(entity_id: StringName) -> void:
    if entity_id == &"":
        return
    var population_key := String(_dormant_identity_population_keys.get(entity_id, ""))
    var separator := population_key.find("|")
    if separator < 0:
        if _dormant_spatial_index != null:
            _dormant_spatial_index.remove(entity_id)
        _dormant_identity_population_keys.erase(entity_id)
        return
    var region_key := population_key.substr(0, separator)
    var species_key := population_key.substr(separator + 1)
    _unindex_dormant_entity(entity_id, region_key, species_key)

func _rebuild_region_spatial_index() -> void:
    _region_spatial_index = SeedriftSpatialIndex.new()
    _region_spatial_index.cell_size = maxf(region_size, 1.0)
    _region_spatial_index.wrap_half_extent = world_half_extent
    var region_keys: Array[String] = []
    for key_value in _regions.keys():
        region_keys.append(String(key_value))
    region_keys.sort()
    for region_key in region_keys:
        _region_spatial_index.insert(StringName(region_key), _region_center(region_key))

func _rebuild_dormant_spatial_index() -> void:
    _dormant_spatial_index = SeedriftSpatialIndex.new()
    _dormant_spatial_index.cell_size = 8.0
    _dormant_spatial_index.wrap_half_extent = world_half_extent
    _dormant_population_counts.clear()
    _dormant_population_ids.clear()
    _dormant_identity_population_keys.clear()
    var entity_ids: Array = _dormant_entities.keys()
    entity_ids.sort()
    for entity_id in entity_ids:
        var record: Dictionary = _dormant_entities[entity_id]
        var region_key := String(record.get("region_key", ""))
        var species_key := String(record.get("species_id", ""))
        var position := _vector_from_data(record.get("position", {}))
        _index_dormant_entity(StringName(entity_id), position, region_key, species_key)

func _migrate_dormant_records(source_region: String, target_region: String, species_key: String, moved: int) -> void:
    var remaining := maxi(moved, 0)
    if remaining <= 0:
        return
    var target_position := _region_center(target_region)
    var source_population_key := "%s|%s" % [source_region, species_key]
    var source_population_ids: Dictionary = _dormant_population_ids.get(source_population_key, {})
    var entity_ids: Array = source_population_ids.keys()
    entity_ids.sort()
    for entity_id in entity_ids:
        if remaining <= 0:
            break
        if not _dormant_entities.has(String(entity_id)):
            continue
        var record: Dictionary = _dormant_entities[String(entity_id)]
        record["region_key"] = target_region
        record["position"] = _vector_to_data(target_position)
        _dormant_entities[String(entity_id)] = record
        _unindex_dormant_entity(StringName(entity_id), source_region, species_key)
        _index_dormant_entity(StringName(entity_id), target_position, target_region, species_key)
        remaining -= 1

func _blend_migrating_gene_pool(source: Dictionary, target: Dictionary, species_key: String, source_count: int, target_count: int, moved: int) -> void:
    var source_pools: Dictionary = source.get("gene_pools", {})
    var target_pools: Dictionary = target.get("gene_pools", {})
    if not source_pools.has(species_key):
        return
    var source_pool: Dictionary = _normalize_gene_pool(source_pools[species_key])
    var source_samples := maxi(int(source_pool.get("sample_count", 0)), 0)
    var moved_samples := 0
    if source_count > 0 and source_samples > 0:
        moved_samples = source_samples if moved >= source_count else mini(source_samples, floori(float(source_samples) * float(moved) / float(source_count) + 0.5))
    source_pool["sample_count"] = source_samples - moved_samples
    source_pools[species_key] = source_pool
    source["gene_pools"] = source_pools

    var incoming: Dictionary = source_pool.duplicate(true)
    incoming["sample_count"] = moved_samples
    if not target_pools.has(species_key):
        target_pools[species_key] = incoming
    else:
        var existing: Dictionary = _normalize_gene_pool(target_pools[species_key])
        var combined_count := maxi(target_count + moved, 1)
        for trait_name in ["thermal_affinity", "moisture_affinity", "mobility", "resilience", "diversity"]:
            existing[trait_name] = (float(existing[trait_name]) * float(target_count) + float(incoming[trait_name]) * float(moved)) / float(combined_count)
        existing["generation"] = maxi(int(existing["generation"]), int(incoming["generation"]))
        existing["sample_count"] = mini(int(existing["sample_count"]) + moved_samples, 1000000)
        target_pools[species_key] = existing
    target["gene_pools"] = target_pools

func get_gene_pool(region_key: String, species_id: StringName) -> Dictionary:
    var state: Dictionary = _regions.get(region_key, {})
    if state.is_empty():
        return {}
    var pools: Dictionary = state.get("gene_pools", {})
    if not pools.has(String(species_id)):
        return {}
    return _normalize_gene_pool(pools[String(species_id)])

## Shared climate suitability query for both aggregate populations and active organisms.
func get_species_climate_fitness(region_key: String, species_id: StringName) -> float:
    if region_key.is_empty() or species_id == &"":
        return 1.0
    var state: Dictionary = _regions.get(region_key, {})
    if state.is_empty():
        return 1.0
    var pools: Dictionary = state.get("gene_pools", {})
    var traits: Dictionary = _normalize_gene_pool(pools.get(String(species_id), {}))
    return clampf(_climate_fitness(state, traits), 0.0, 1.0)

func record_individual_genome(region_key: String, species_id: StringName, genome: Dictionary) -> Dictionary:
    if region_key.is_empty() or species_id == &"" or genome.is_empty():
        return {}
    var normalized_genome: Dictionary = GenomeModel.normalize(genome)
    var phenotype: Dictionary = GenomeModel.phenotype(normalized_genome)
    var state := ensure_region(region_key)
    var pools: Dictionary = state.get("gene_pools", {})
    var key := String(species_id)
    var pool := _normalize_gene_pool(pools.get(key, {}))
    var previous_count := int(pool.get("sample_count", 0))
    var next_count := mini(previous_count + 1, 1000000)
    var blend_weight := 1.0 / float(maxi(next_count, 1))
    var previous_traits := {
        "thermal_affinity": float(pool["thermal_affinity"]),
        "moisture_affinity": float(pool["moisture_affinity"]),
        "mobility": float(pool["mobility"]),
        "resilience": float(pool["resilience"]),
    }
    pool["thermal_affinity"] = lerpf(float(pool["thermal_affinity"]), float(phenotype["thermal"]), blend_weight)
    pool["moisture_affinity"] = lerpf(float(pool["moisture_affinity"]), float(phenotype["moisture"]), blend_weight)
    pool["mobility"] = lerpf(float(pool["mobility"]), float(phenotype["mobility"]), blend_weight)
    pool["resilience"] = lerpf(float(pool["resilience"]), float(phenotype["resilience"]), blend_weight)
    var within_genome_diversity := 0.0
    for locus in GenomeModel.LOCI:
        var alleles: Array = normalized_genome[String(locus)]
        within_genome_diversity += absf(float(alleles[0]) - float(alleles[1]))
    within_genome_diversity /= float(GenomeModel.LOCI.size())
    var between_genome_diversity := 0.0
    if previous_count > 0:
        var current_traits := [float(phenotype["thermal"]), float(phenotype["moisture"]), float(phenotype["mobility"]), float(phenotype["resilience"])]
        var prior_traits := [previous_traits["thermal_affinity"], previous_traits["moisture_affinity"], previous_traits["mobility"], previous_traits["resilience"]]
        for index in range(current_traits.size()):
            between_genome_diversity += absf(current_traits[index] - prior_traits[index])
        between_genome_diversity /= float(current_traits.size())
    var sample_diversity := (within_genome_diversity + between_genome_diversity) * 0.5
    pool["diversity"] = clampf((float(pool["diversity"]) * float(previous_count) + sample_diversity) / float(maxi(next_count, 1)), 0.01, 0.5)
    pool["sample_count"] = next_count
    pools[key] = pool
    state["gene_pools"] = pools
    _regions[region_key] = state
    return pool.duplicate(true)

func get_population(region_key: String, species_id: StringName) -> int:
    var state: Dictionary = _regions.get(region_key, {})
    if state.is_empty():
        return 0
    return int(state.get("populations", {}).get(String(species_id), 0))

func set_flora_population(region_key: String, species_id: StringName, count: int, seed_count: float = 0.0) -> bool:
    if region_key.is_empty() or species_id == &"" or not is_finite(seed_count):
        return false
    var state := ensure_region(region_key)
    var flora: Dictionary = state["flora_populations"]
    var seeds: Dictionary = state["seed_bank"]
    flora[String(species_id)] = clampi(count, 0, MAX_REGIONAL_POPULATION_PER_SPECIES)
    var seed_key := String(species_id)
    _record_seed_bank_addition(state, seeds, seed_key, seed_count)
    state["flora_populations"] = flora
    state["seed_bank"] = seeds
    _regions[region_key] = state
    return true

func adjust_flora_population(region_key: String, species_id: StringName, delta: int) -> int:
    if region_key.is_empty() or species_id == &"":
        return 0
    var state := ensure_region(region_key)
    var flora: Dictionary = state["flora_populations"]
    var key := String(species_id)
    var next_count := clampi(int(flora.get(key, 0)) + delta, 0, MAX_REGIONAL_POPULATION_PER_SPECIES)
    flora[key] = next_count
    state["flora_populations"] = flora
    _regions[region_key] = state
    return next_count

func get_species_traits(region_key: String, species_id: StringName) -> Dictionary:
    var state: Dictionary = _regions.get(region_key, {})
    if state.is_empty():
        return {}
    var pools: Dictionary = state.get("gene_pools", {})
    var traits: Variant = pools.get(String(species_id), {})
    return traits.duplicate(true) if typeof(traits) == TYPE_DICTIONARY else {}

func set_species_traits(region_key: String, species_id: StringName, traits: Dictionary) -> bool:
    if region_key.is_empty() or species_id == &"":
        return false
    var state := ensure_region(region_key)
    var pools: Dictionary = state.get("gene_pools", {})
    pools[String(species_id)] = _normalize_gene_pool(traits)
    state["gene_pools"] = pools
    _regions[region_key] = state
    return true

func get_flora_population(region_key: String, species_id: StringName) -> int:
    var state: Dictionary = _regions.get(region_key, {})
    return int(state.get("flora_populations", {}).get(String(species_id), 0)) if not state.is_empty() else 0

func get_fungal_biomass(region_key: String, species_id: StringName) -> float:
    var state: Dictionary = _regions.get(region_key, {})
    return float(state.get("fungal_biomass", {}).get(String(species_id), 0.0)) if not state.is_empty() else 0.0

func set_fungal_biomass(region_key: String, species_id: StringName, value: float) -> float:
    if region_key.is_empty() or species_id == &"" or not is_finite(value):
        return get_fungal_biomass(region_key, species_id)
    var state := ensure_region(region_key)
    var biomass: Dictionary = state.get("fungal_biomass", {})
    biomass[String(species_id)] = clampf(value, 0.0, 1000000.0)
    state["fungal_biomass"] = biomass
    _regions[region_key] = state
    return float(biomass[String(species_id)])

func get_fungal_population(region_key: String, species_id: StringName) -> int:
    var state: Dictionary = _regions.get(region_key, {})
    return int(state.get("fungal_populations", {}).get(String(species_id), 0)) if not state.is_empty() else 0

func register_fungal_colony(region_key: String, species_id: StringName) -> int:
    if region_key.is_empty() or species_id == &"":
        return 0
    var state := ensure_region(region_key)
    var populations: Dictionary = state.get("fungal_populations", {})
    var key := String(species_id)
    populations[key] = mini(maxi(int(populations.get(key, 0)) + 1, 0), 1000000)
    state["fungal_populations"] = populations
    _regions[region_key] = state
    return int(populations[key])

func unregister_fungal_colony(region_key: String, species_id: StringName) -> int:
    if region_key.is_empty() or species_id == &"":
        return 0
    var state: Dictionary = _regions.get(region_key, {})
    if state.is_empty():
        return 0
    var populations: Dictionary = state.get("fungal_populations", {})
    var key := String(species_id)
    populations[key] = maxi(int(populations.get(key, 0)) - 1, 0)
    state["fungal_populations"] = populations
    _regions[region_key] = state
    return int(populations[key])

func add_fungal_spores(region_key: String, species_id: StringName, amount: float) -> float:
    if region_key.is_empty() or species_id == &"" or not is_finite(amount) or amount <= 0.0:
        return get_fungal_spores(region_key, species_id)
    var state := ensure_region(region_key)
    var spores: Dictionary = state.get("fungal_spore_bank", {})
    var key := String(species_id)
    var current := clampf(float(spores.get(key, 0.0)), 0.0, 1000000.0)
    var accepted := minf(amount, 1000000.0 - current)
    spores[key] = current + accepted
    _record_ledger_flux(state, "fungal_spore_overflow", amount - accepted)
    state["fungal_spore_bank"] = spores
    _regions[region_key] = state
    return float(spores[key])

func get_fungal_spores(region_key: String, species_id: StringName) -> float:
    var state: Dictionary = _regions.get(region_key, {})
    return float(state.get("fungal_spore_bank", {}).get(String(species_id), 0.0)) if not state.is_empty() else 0.0

func add_detritus(region_key: String, amount: float) -> float:
    if region_key.is_empty() or not is_finite(amount) or amount <= 0.0:
        return get_detritus(region_key)
    var state := ensure_region(region_key)
    _record_detritus_addition(state, amount)
    _regions[region_key] = state
    return float(state["detritus"])

func get_detritus(region_key: String) -> float:
    var state: Dictionary = _regions.get(region_key, {})
    return float(state.get("detritus", 0.0)) if not state.is_empty() else 0.0

## Returns the regional freshwater reservoirs used by environmental and gameplay systems.
## Values are millimetres of water-equivalent storage, not geometric fluid volumes.
func get_liquid_state(region_key: String) -> Dictionary:
    if region_key.is_empty():
        return {}
    var state := ensure_region(region_key)
    if state.is_empty():
        return {}
    var liquid := maxf(float(state.get("surface_water_mm", 0.0)), 0.0)
    var ice := maxf(float(state.get("surface_ice_mm", 0.0)), 0.0)
    var groundwater := maxf(float(state.get("groundwater_storage_mm", 0.0)), 0.0)
    var phase: StringName = &"none"
    if liquid > 0.0 and ice > 0.0:
        phase = &"mixed"
    elif liquid > 0.0:
        phase = &"liquid"
    elif ice > 0.0:
        phase = &"solid"
    return {
        "fluid_id": &"water",
        "surface_liquid_mm": liquid,
        "surface_ice_mm": ice,
        "groundwater_mm": groundwater,
        "surface_phase": phase,
        "temperature_c": _finite_or_default(state.get("temperature", 20.0), 20.0),
        "salinity_ppt": 0.0,
        "total_water_equivalent_mm": liquid + ice + groundwater + maxf(float(state.get("water_storage_mm", 0.0)), 0.0),
    }

## Returns bounded visual samples for regions with exposed liquid or ice.
## The renderer receives region centres and cell dimensions; it does not own
## or mutate hydrology state. Values remain water-equivalent millimetres.
func get_surface_liquid_regions(max_records: int = 64) -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    var limit := clampi(max_records, 0, 128)
    if limit <= 0:
        return result
    var span := world_half_extent * 2.0
    var cell_count := maxi(ceili(span / maxf(region_size, 1.0)), 1) if world_half_extent > 0.0 else 0
    var cell_width := span / float(cell_count) if cell_count > 0 else maxf(region_size, 1.0)
    for region_key_value in _region_order:
        if result.size() >= limit:
            break
        var region_key := String(region_key_value)
        var state: Dictionary = _regions.get(region_key, {})
        if state.is_empty():
            continue
        var liquid := clampf(_finite_or_default(state.get("surface_water_mm", 0.0), 0.0), 0.0, 500.0)
        var ice := clampf(_finite_or_default(state.get("surface_ice_mm", 0.0), 0.0), 0.0, 500.0)
        if liquid < 8.0 and ice < 8.0:
            continue
        result.append({
            "region_key": region_key,
            "center": _region_center(region_key),
            "cell_size": cell_width,
            "surface_liquid_mm": liquid,
            "surface_ice_mm": ice,
            "temperature_c": _finite_or_default(state.get("temperature", 20.0), 20.0),
        })
    return result

## Returns directed regional drainage edges that currently carry exposed water.
## These are visual flow hints from the coarse regional model, not a measured
## discharge rate or a complete river-network hydrodynamics solution.
func get_surface_waterway_edges(max_records: int = 64) -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    var limit := clampi(max_records, 0, 128)
    if limit <= 0:
        return result
    for region_key_value in _region_order:
        if result.size() >= limit:
            break
        var region_key := String(region_key_value)
        var state: Dictionary = _regions.get(region_key, {})
        if state.is_empty():
            continue
        var surface_water := clampf(_finite_or_default(state.get("surface_water_mm", 0.0), 0.0), 0.0, 500.0)
        var target_key := String(state.get("drainage_target", ""))
        if surface_water < 24.0 or target_key.is_empty() or not _is_valid_region_key(target_key):
            continue
        var source_center := _region_center(region_key)
        var target_center := _region_center(target_key)
        result.append({
            "source_region": region_key,
            "target_region": target_key,
            "from": source_center,
            "to": target_center,
            "flow_mm": surface_water,
            "world_half_extent": world_half_extent,
        })
    return result



## Returns aggregate sediment state for a region. No individual grains are spawned.
func get_granular_state(region_key: String) -> Dictionary:
    var state: Dictionary = _regions.get(region_key, {})
    if state.is_empty():
        return {}
    var profile_id := StringName(state.get("granular_profile_id", &"fine_sand"))
    var profile := PhysicalMaterials.get_granular_profile(profile_id)
    var mass := clampf(_finite_or_default(state.get("sediment_mass_kg_m2", 0.0), 0.0), 0.0, 100000.0)
    return {
        "region_key": region_key,
        "profile_id": profile_id,
        "mass_kg_m2": mass,
        "depth_mm": mass / maxf(float(profile.get("density", 1600.0)), 1.0) * 1000.0,
        "moisture": clampf(float(state.get("sediment_moisture", 0.0)), 0.0, 1.0),
        "compaction": clampf(float(state.get("sediment_compaction", 0.0)), 0.0, 1.0),
        "profile": profile,
    }

## Sets the shared profile used by the region's aggregate sediment store.
func set_granular_profile(region_key: String, profile_id: StringName) -> bool:
    if region_key.is_empty() or not PhysicalMaterials.has_granular_profile(profile_id):
        return false
    var state := ensure_region(region_key)
    if state.is_empty() or float(state.get("sediment_mass_kg_m2", 0.0)) > 0.0:
        return false
    state["granular_profile_id"] = profile_id
    _regions[region_key] = state
    return true

## Adds sediment mass per square metre, returning the accepted amount.
func add_granular_sediment(region_key: String, amount_kg_m2: float, moisture: float = -1.0) -> float:
    if region_key.is_empty() or not is_finite(amount_kg_m2) or amount_kg_m2 <= 0.0:
        return 0.0
    var state := ensure_region(region_key)
    if state.is_empty():
        return 0.0
    var current := clampf(float(state.get("sediment_mass_kg_m2", 0.0)), 0.0, 100000.0)
    var accepted := minf(amount_kg_m2, 100000.0 - current)
    state["sediment_mass_kg_m2"] = current + accepted
    state["sediment_added_kg_m2"] = clampf(float(state.get("sediment_added_kg_m2", 0.0)) + accepted, 0.0, 1.0e12)
    state["sediment_add_overflow_kg_m2"] = clampf(float(state.get("sediment_add_overflow_kg_m2", 0.0)) + amount_kg_m2 - accepted, 0.0, 1.0e12)
    if moisture >= 0.0 and is_finite(moisture):
        state["sediment_moisture"] = clampf(moisture, 0.0, 1.0)
    _regions[region_key] = state
    return accepted

## Removes sediment from a regional store; callers own the physical destination.
func consume_granular_sediment(region_key: String, requested_kg_m2: float) -> float:
    if region_key.is_empty() or not is_finite(requested_kg_m2) or requested_kg_m2 <= 0.0:
        return 0.0
    var state: Dictionary = _regions.get(region_key, {})
    if state.is_empty():
        return 0.0
    var available := clampf(float(state.get("sediment_mass_kg_m2", 0.0)), 0.0, 100000.0)
    var removed := minf(available, requested_kg_m2)
    state["sediment_mass_kg_m2"] = available - removed
    state["sediment_consumed_kg_m2"] = clampf(float(state.get("sediment_consumed_kg_m2", 0.0)) + removed, 0.0, 1.0e12)
    _regions[region_key] = state
    return removed

## Conservatively transfers sediment between equal-area regions. Capacity overflow
## is retained at the source rather than silently discarded.
func transport_granular_sediment(source_region: String, target_region: String, requested_kg_m2: float) -> float:
    if source_region.is_empty() or target_region.is_empty() or source_region == target_region or not is_finite(requested_kg_m2) or requested_kg_m2 <= 0.0:
        return 0.0
    var source: Dictionary = _regions.get(source_region, {})
    if source.is_empty():
        return 0.0
    var target := ensure_region(target_region)
    if target.is_empty():
        return 0.0
    var source_mass := clampf(float(source.get("sediment_mass_kg_m2", 0.0)), 0.0, 100000.0)
    var target_mass := clampf(float(target.get("sediment_mass_kg_m2", 0.0)), 0.0, 100000.0)
    var moved := minf(minf(source_mass, requested_kg_m2), 100000.0 - target_mass)
    if moved <= 0.0:
        return 0.0
    var source_profile := StringName(source.get("granular_profile_id", &"fine_sand"))
    var target_profile := StringName(target.get("granular_profile_id", source_profile))
    if target_mass <= 0.0:
        target["granular_profile_id"] = source_profile
    elif target_profile != source_profile:
        # Mixed deposits retain the dominant profile; no unstable per-grain mixture is stored.
        if moved > target_mass:
            target["granular_profile_id"] = source_profile
    source["sediment_mass_kg_m2"] = source_mass - moved
    target["sediment_mass_kg_m2"] = target_mass + moved
    target["sediment_moisture"] = clampf((float(target.get("sediment_moisture", 0.0)) * target_mass + float(source.get("sediment_moisture", 0.0)) * moved) / maxf(target_mass + moved, 0.001), 0.0, 1.0)
    source["sediment_transferred_out_kg_m2"] = clampf(float(source.get("sediment_transferred_out_kg_m2", 0.0)) + moved, 0.0, 1.0e12)
    target["sediment_transferred_in_kg_m2"] = clampf(float(target.get("sediment_transferred_in_kg_m2", 0.0)) + moved, 0.0, 1.0e12)
    _regions[source_region] = source
    _regions[target_region] = target
    return moved

func set_granular_compaction(region_key: String, compaction: float) -> bool:
    if region_key.is_empty() or not is_finite(compaction):
        return false
    var state := ensure_region(region_key)
    if state.is_empty():
        return false
    state["sediment_compaction"] = clampf(compaction, 0.0, 1.0)
    _regions[region_key] = state
    return true


## Adds external freshwater to the bounded regional surface reservoir.
func add_surface_water(region_key: String, amount_mm: float) -> float:
    if region_key.is_empty() or not is_finite(amount_mm) or amount_mm <= 0.0:
        return 0.0
    var state := ensure_region(region_key)
    if state.is_empty():
        return 0.0
    var current := clampf(float(state.get("surface_water_mm", 0.0)), 0.0, 500.0)
    var accepted := minf(amount_mm, 500.0 - current)
    state["surface_water_mm"] = current + accepted
    _record_ledger_flux(state, "hydrology_surface_water_added_mm", accepted)
    _record_ledger_flux(state, "hydrology_surface_water_overflow_mm", amount_mm - accepted)
    _regions[region_key] = state
    return accepted

## Atomically removes only liquid surface water; frozen water remains unavailable.
func consume_surface_water(region_key: String, requested_mm: float) -> float:
    if region_key.is_empty() or not is_finite(requested_mm) or requested_mm <= 0.0:
        return 0.0
    var state: Dictionary = _regions.get(region_key, {})
    if state.is_empty():
        return 0.0
    var available := clampf(float(state.get("surface_water_mm", 0.0)), 0.0, 500.0)
    var consumed := minf(available, requested_mm)
    if consumed <= 0.0:
        return 0.0
    state["surface_water_mm"] = available - consumed
    _record_ledger_flux(state, "hydrology_surface_water_removed_mm", consumed)
    _regions[region_key] = state
    return consumed

## Atomically remove a bounded amount of detritus for scavengers.
func consume_detritus(region_key: String, requested_amount: float) -> float:
    if region_key.is_empty() or not is_finite(requested_amount) or requested_amount <= 0.0:
        return 0.0
    var state: Dictionary = _regions.get(region_key, {})
    if state.is_empty():
        return 0.0
    var available := maxf(float(state.get("detritus", 0.0)), 0.0)
    var consumed := minf(available, requested_amount)
    if consumed <= 0.0:
        return 0.0
    state["detritus"] = maxf(available - consumed, 0.0)
    _record_ledger_flux(state, "detritus_consumption", consumed)
    _regions[region_key] = state
    return consumed

func get_nutrient_reserve(region_key: String) -> float:
    var state: Dictionary = _regions.get(region_key, {})
    return float(state.get("nutrient_reserve", 0.0)) if not state.is_empty() else 0.0

## Adds a bounded mineral nutrient input to a region.
func add_nutrients(region_key: String, amount: float) -> float:
    if region_key.is_empty() or not is_finite(amount) or amount <= 0.0:
        return get_nutrient_reserve(region_key)
    var state := ensure_region(region_key)
    _record_nutrient_addition(state, amount)
    _regions[region_key] = state
    return float(state["nutrient_reserve"])

## Atomically removes only the mineral nutrients actually available.
func consume_nutrients(region_key: String, requested_amount: float) -> float:
    if region_key.is_empty() or not is_finite(requested_amount) or requested_amount <= 0.0:
        return 0.0
    var state: Dictionary = _regions.get(region_key, {})
    if state.is_empty():
        return 0.0
    var available := maxf(float(state.get("nutrient_reserve", 0.0)), 0.0)
    var consumed := minf(available, requested_amount)
    if consumed <= 0.0:
        return 0.0
    state["nutrient_reserve"] = maxf(available - consumed, 0.0)
    _record_ledger_flux(state, "nutrient_consumption", consumed)
    _regions[region_key] = state
    return consumed

## Soil microbes provide a baseline decomposition pathway even in regions
## without an established fungal colony. Carbon is partly mineralized into
## plant-available nutrients; microbial biomass remains a bounded aggregate.
func _advance_soil_decomposers(state: Dictionary, step: float) -> void:
    var moisture := clampf(float(state.get("moisture", 0.5)), 0.0, 1.0)
    var temperature := float(state.get("temperature", 20.0))
    var thermal_suitability := clampf(1.0 - absf(temperature - 20.0) / 32.0, 0.0, 1.0)
    var suitability := clampf(moisture * 0.75 + thermal_suitability * 0.25, 0.0, 1.0)
    var detritus := maxf(float(state.get("detritus", 0.0)), 0.0)
    var microbial_biomass := clampf(float(state.get("soil_microbe_biomass", 0.15)), 0.0, 1.0)
    var decomposition := minf(detritus, detritus * microbial_biomass * 0.0015 * suitability * maxf(step, 0.0))
    detritus -= decomposition
    _record_ledger_flux(state, "detritus_consumption", decomposition)
    var growth := decomposition * 0.12
    var environmental_decay := (1.0 - suitability) * microbial_biomass * 0.0005 * maxf(step, 0.0)
    microbial_biomass = clampf(microbial_biomass + growth - environmental_decay, 0.0, 1.0)
    _record_nutrient_addition(state, decomposition * 0.55)
    _record_ledger_flux(state, "decomposer_respiration", decomposition * 0.33)
    state["detritus"] = detritus
    state["soil_microbe_biomass"] = microbial_biomass


func _advance_fungi(state: Dictionary, step: float) -> void:
    var populations: Dictionary = state.get("fungal_populations", {})
    var spores: Dictionary = state.get("fungal_spore_bank", {})
    var remainders: Dictionary = state.get("fungal_growth_remainder", {})
    var moisture := clampf(float(state.get("moisture", 0.5)), 0.0, 1.0)
    var temperature := float(state.get("temperature", 20.0))
    var thermal_suitability := clampf(1.0 - absf(temperature - 18.0) / 28.0, 0.0, 1.0)
    var suitability := clampf(moisture * 0.7 + thermal_suitability * 0.3, 0.0, 1.0)
    var detritus := maxf(float(state.get("detritus", 0.0)), 0.0)
    var nutrients := maxf(float(state.get("nutrient_reserve", 0.0)), 0.0)
    var species_keys := _bounded_species_keys(populations, spores)
    for species in species_keys:
        var count := maxi(int(populations.get(species, 0)), 0)
        var stored_spores := clampf(float(spores.get(species, 0.0)), 0.0, 1000000.0)
        var viable_spores := stored_spores * pow(0.999, maxf(step, 0.0))
        _record_ledger_flux(state, "fungal_spore_decay", stored_spores - viable_spores)
        var remainder := float(remainders.get(species, 0.0))
        if count == 0 and viable_spores >= 1.0 and suitability >= 0.35:
            count = 1
            viable_spores -= 1.0
            _record_ledger_flux(state, "fungal_spore_germination", 1.0)
        var decomposition := minf(detritus, float(count) * 0.002 * suitability * step)
        detritus -= decomposition
        _record_ledger_flux(state, "detritus_consumption", decomposition)
        _record_nutrient_addition(state, decomposition * 0.85)
        _record_ledger_flux(state, "decomposer_respiration", decomposition * 0.15)
        nutrients = maxf(float(state.get("nutrient_reserve", 0.0)), 0.0)
        var nutrient_factor := clampf(nutrients / 5.0, 0.0, 1.0)
        remainder += float(count) * 0.001 * suitability * nutrient_factor * step
        # New fungal population requires mineral nutrients. Keep accrued
        # fractional growth when nutrients are scarce, but never create
        # aggregate fungal organisms without paying the bounded nutrient cost.
        var potential_births := mini(floori(remainder), maxi(1000000 - count, 0))
        var nutrient_supported_births := floori(nutrients / FUNGAL_BIRTH_NUTRIENT_COST)
        var births := mini(potential_births, nutrient_supported_births)
        count += births
        remainder -= float(births)
        var fungal_nutrient_cost := float(births) * FUNGAL_BIRTH_NUTRIENT_COST
        nutrients = maxf(nutrients - fungal_nutrient_cost, 0.0)
        _record_ledger_flux(state, "nutrient_consumption", fungal_nutrient_cost)
        var spore_yield := float(count) * 0.0015 * suitability * maxf(step, 0.0)
        var accepted_spores := minf(spore_yield, 1000000.0 - viable_spores)
        viable_spores += accepted_spores
        _record_ledger_flux(state, "fungal_spore_overflow", spore_yield - accepted_spores)
        populations[species] = count
        spores[species] = viable_spores
        remainders[species] = clampf(remainder, 0.0, 0.99)
    state["fungal_populations"] = populations
    state["fungal_spore_bank"] = spores
    state["fungal_growth_remainder"] = remainders
    state["detritus"] = detritus
    state["nutrient_reserve"] = nutrients


## Deterministic, low-frequency fungal dispersal between adjacent regions.
## Spores are transferred, never duplicated; inactive regions remain aggregate-only.
func _disperse_fungal_spores(source_region: String, source_state: Dictionary) -> void:
    var neighbors := _adjacent_region_keys(source_region)
    if neighbors.is_empty():
        return
    var spores: Dictionary = source_state.get("fungal_spore_bank", {})
    var species_keys := _bounded_species_keys(spores)
    for species_value in species_keys:
        var species := String(species_value)
        var available := maxf(float(spores.get(species, 0.0)), 0.0)
        if available < 5.0:
            continue
        var best_region := ""
        var best_score := -INF
        for neighbor_key in neighbors:
            var neighbor_state: Dictionary = ensure_region(neighbor_key)
            var score := _fungal_climate_suitability(neighbor_state)
            if score > best_score or (is_equal_approx(score, best_score) and (best_region.is_empty() or neighbor_key < best_region)):
                best_score = score
                best_region = neighbor_key
        if best_region.is_empty():
            continue
        var target_state: Dictionary = ensure_region(best_region)
        var target_spores: Dictionary = target_state.get("fungal_spore_bank", {})
        var target_stock := clampf(float(target_spores.get(species, 0.0)), 0.0, 1000000.0)
        var target_capacity := maxf(1000000.0 - target_stock, 0.0)
        var transported := minf(minf(available * 0.02, 2.0), target_capacity)
        if transported <= 0.0:
            continue
        spores[species] = maxf(available - transported, 0.0)
        target_spores[species] = target_stock + transported
        target_state["fungal_spore_bank"] = target_spores
        _regions[best_region] = target_state
    source_state["fungal_spore_bank"] = spores

func _fungal_climate_suitability(state: Dictionary) -> float:
    var moisture := clampf(float(state.get("moisture", 0.5)), 0.0, 1.0)
    var temperature := float(state.get("temperature", 20.0))
    var thermal := clampf(1.0 - absf(temperature - 18.0) / 28.0, 0.0, 1.0)
    return clampf(moisture * 0.7 + thermal * 0.3, 0.0, 1.0)

func get_seed_bank(region_key: String, species_id: StringName) -> float:
    var state: Dictionary = _regions.get(region_key, {})
    return float(state.get("seed_bank", {}).get(String(species_id), 0.0)) if not state.is_empty() else 0.0

## Adds viable propagules after an active pollinator visits a compatible plant.
func add_seed_bank(region_key: String, species_id: StringName, amount: float) -> float:
    if region_key.is_empty() or species_id == &"" or not is_finite(amount) or amount <= 0.0:
        return get_seed_bank(region_key, species_id)
    var state := ensure_region(region_key)
    if state.is_empty():
        return 0.0
    var seeds: Dictionary = state.get("seed_bank", {})
    var key := String(species_id)
    _record_seed_bank_addition(state, seeds, key, amount)
    var next_amount := float(seeds[key])
    state["seed_bank"] = seeds
    _regions[region_key] = state
    return next_amount

func set_environment(region_key: String, moisture: float, biomass: float, temperature: float) -> void:
    if region_key.is_empty() or not is_finite(moisture) or not is_finite(biomass) or not is_finite(temperature):
        return
    var state := ensure_region(region_key)
    if state.is_empty():
        return
    state["moisture"] = clampf(moisture, 0.0, 1.0)
    state["base_moisture"] = clampf(moisture, 0.0, 1.0)
    var soil_capacity := 90.0 + clampf(float(state.get("soil_porosity", 0.48)), 0.0, 1.0) * 180.0
    state["water_storage_mm"] = clampf(moisture, 0.0, 1.0) * soil_capacity
    state["biomass"] = maxf(biomass, 0.0)
    state["temperature"] = temperature
    state["temperature_baseline"] = temperature
    _regions[region_key] = state

## Advances only the requested region and caps catch-up work to a fixed number
## of steps. Remaining elapsed time stays as debt for a later call.
func advance_region(region_key: String, elapsed_seconds: float, target_moisture: float = 0.5, sunlight: float = 0.5, target_temperature: float = 20.0, precipitation_rate: float = 0.01) -> Dictionary:
    if region_key.is_empty() or not is_finite(elapsed_seconds) or not is_finite(target_moisture) or not is_finite(sunlight) or not is_finite(target_temperature) or not is_finite(precipitation_rate):
        return {}
    var state := ensure_region(region_key)
    if state.is_empty():
        return {}
    var previous_debt := clampf(_finite_or_default(state.get("time_debt", 0.0), 0.0), 0.0, MAX_TIME_DEBT_SECONDS)
    var requested_debt := previous_debt + maxf(elapsed_seconds, 0.0)
    var bounded_debt := minf(requested_debt, MAX_TIME_DEBT_SECONDS)
    state["time_debt_discarded"] = clampf(_finite_or_default(state.get("time_debt_discarded", 0.0), 0.0) + requested_debt - bounded_debt, 0.0, 1.0e12)
    state["time_debt"] = bounded_debt
    var step := clampf(_finite_or_default(fixed_step_seconds, DEFAULT_FIXED_STEP), 0.05, MAX_FIXED_STEP_SECONDS)
    var steps := mini(floori(float(state["time_debt"]) / step), MAX_STEPS_PER_ADVANCE)
    var moisture_target := clampf(target_moisture, 0.0, 1.0)
    var previous_update_count := int(state.get("update_count", 0))
    var light := clampf(sunlight, 0.0, 1.0)
    for _i in range(steps):
        var moisture := float(state["moisture"])
        var temperature := float(state["temperature"])
        var biomass := float(state["biomass"])
        var populations: Dictionary = state["populations"]
        var grazer_count := int(populations.get("grazer", 0))
        var predator_count := int(populations.get("predator", 0))
        var moth_count := int(populations.get("moth", 0))
        var population_total := _population_total(populations)
        _advance_hydrology(state, step, maxf(precipitation_rate, 0.0), light, temperature, biomass)
        var soil_capacity := 90.0 + clampf(float(state.get("soil_porosity", 0.48)), 0.0, 1.0) * 180.0
        var hydrology_moisture := clampf(float(state.get("water_storage_mm", 0.0)) / maxf(soil_capacity, 1.0), 0.0, 1.0)
        var moisture_driver := lerpf(moisture_target, hydrology_moisture, 0.72)
        moisture = move_toward(moisture, moisture_driver, 0.025)
        temperature = move_toward(temperature, target_temperature, 0.2)
        var growth := moisture * light * 0.012
        var consumption := minf(biomass, float(grazer_count) * 0.0008 + float(predator_count) * 0.0004 + float(moth_count) * 0.0001)
        biomass = maxf(biomass + growth - consumption, 0.0)
        state["moisture"] = moisture
        state["temperature"] = temperature
        state["biomass"] = biomass
        _advance_flora(state, moisture, light)
        _advance_genetics(state)
        _advance_fauna(state)
        _advance_soil_decomposers(state, step)
        _advance_fungi(state, step)
        _advance_dormant_individuals(region_key, state, step)
        state["simulated_seconds"] = float(state["simulated_seconds"]) + step
        state["update_count"] = int(state["update_count"]) + 1
        if int(state["update_count"]) % 20 == 0:
            _disperse_fungal_spores(region_key, state)
        state["time_debt"] = maxf(float(state["time_debt"]) - step, 0.0)
    _regions[region_key] = state
    var current_update_count := int(state.get("update_count", 0))
    var previous_migration_cycle := floori(float(previous_update_count) / float(CLIMATE_MIGRATION_INTERVAL_STEPS))
    var current_migration_cycle := floori(float(current_update_count) / float(CLIMATE_MIGRATION_INTERVAL_STEPS))
    if steps > 0 and current_migration_cycle > previous_migration_cycle:
        advance_climate_migration(region_key)
    return {
        "steps": steps,
        "remaining_debt": float(state["time_debt"]),
        "state": state.duplicate(true),
    }


## Advances at most region_budget dormant regions per call using round-robin
## scheduling. Each selected region catches up from its own last simulated time.
func advance_regions_budgeted(elapsed_seconds: float, region_budget: int = 1) -> int:
    if not is_finite(elapsed_seconds) or elapsed_seconds <= 0.0 or region_budget <= 0:
        return 0
    # Inspector ranges are not runtime enforcement; callers can mutate this
    # argument directly, so keep per-call regional work strictly bounded.
    var bounded_region_budget := clampi(region_budget, 1, 64)
    _simulation_clock += elapsed_seconds
    if _region_order.is_empty() or region_budget <= 0:
        return 0
    var environment_targets := _get_environment_targets()
    var precipitation_rate := _get_precipitation_rate()
    var processed := mini(bounded_region_budget, _region_order.size())
    for _i in range(processed):
        if _round_robin_cursor >= _region_order.size():
            _round_robin_cursor = 0
        var region_key := _region_order[_round_robin_cursor]
        var state: Dictionary = _regions.get(region_key, {})
        var elapsed := maxf(_simulation_clock - float(state.get("last_simulation_clock", _simulation_clock)), 0.0)
        var base_moisture := float(state.get("base_moisture", state.get("moisture", 0.5)))
        var moisture_target := lerpf(base_moisture, environment_targets.x, 0.35)
        var temperature_target := float(state.get("temperature_baseline", state.get("temperature", 20.0))) + environment_targets.z
        var regional_precipitation_rate := precipitation_rate
        var atmosphere := _get_root_autoload("AtmosphereController")
        if atmosphere != null and atmosphere.has_method("consume_precipitation_for_region"):
            regional_precipitation_rate = float(atmosphere.call("consume_precipitation_for_region", region_key, elapsed, precipitation_rate))
        advance_region(region_key, elapsed, moisture_target, environment_targets.y, temperature_target, regional_precipitation_rate)
        state = _regions.get(region_key, {})
        state["last_simulation_clock"] = _simulation_clock
        _regions[region_key] = state
        _round_robin_cursor = (_round_robin_cursor + 1) % _region_order.size()
    return processed


## Advances saved individual fauna while their scene nodes are unloaded.
## This is a coarse physiology pass: no navigation, collision, sensory queries,
## or per-frame behavior runs offscreen. Only explicit identities indexed to
## this region are visited, and the global identity store is capacity-bounded.
func _advance_dormant_individuals(region_key: String, region_state: Dictionary, step: float) -> void:
    if step <= 0.0:
        return
    var populations: Dictionary = region_state.get("populations", {})
    var detritus := maxf(float(region_state.get("detritus", 0.0)), 0.0)
    # The individual-physiology species set is intentionally explicit so
    # each regional step performs three indexed lookups, not a global key scan.
    for species_key in ["grazer", "predator", "moth"]:
        var population_key := "%s|%s" % [region_key, species_key]
        var members: Dictionary = _dormant_population_ids.get(population_key, {})
        var entity_ids: Array = members.keys()
        entity_ids.sort()
        for entity_id_value in entity_ids:
            var entity_id := String(entity_id_value)
            if not _dormant_entities.has(entity_id):
                continue
            var record: Dictionary = _dormant_entities[entity_id]
            var species := String(record.get("species_id", ""))
            var individual_value: Variant = record.get("state", {})
            var individual: Dictionary = individual_value if typeof(individual_value) == TYPE_DICTIONARY else {}
            var energy_decay := 0.0
            var starvation_damage := 0.0
            var climate_energy_cost := 0.0
            var climate_health_damage := 0.0
            match species:
                "grazer":
                    energy_decay = 0.6
                    starvation_damage = 1.5
                    climate_energy_cost = 0.2
                    climate_health_damage = 0.25
                "predator":
                    energy_decay = 0.18
                    starvation_damage = 0.4
                    climate_energy_cost = 0.12
                    climate_health_damage = 0.12
                "moth":
                    energy_decay = 0.35
                    starvation_damage = 0.8
                    climate_energy_cost = 0.08
                    climate_health_damage = 0.08
                _:
                    continue
            var energy_key := "nectar_energy" if species == "moth" else "energy"
            var max_energy := 100.0
            var max_health := 40.0 if species == "moth" else 100.0
            var energy := clampf(_finite_or_default(individual.get(energy_key, max_energy), max_energy), 0.0, max_energy)
            var health := clampf(_finite_or_default(individual.get("health", max_health), max_health), 0.0, max_health)
            var age := clampf(_finite_or_default(individual.get("age_seconds", 0.0), 0.0), 0.0, 100000000.0)
            var cooldown := maxf(_finite_or_default(individual.get("reproduction_cooldown", 0.0), 0.0) - step, 0.0)
            var temperature := float(region_state.get("temperature", 20.0))
            var moisture := clampf(float(region_state.get("moisture", 0.5)), 0.0, 1.0)
            var thermal_stress := clampf((absf(temperature - 20.0) - 18.0) / 20.0, 0.0, 1.0)
            var moisture_stress := clampf((absf(moisture - 0.55) - 0.25) / 0.45, 0.0, 1.0)
            var climate_stress := maxf(thermal_stress, moisture_stress)
            energy = maxf(energy - (energy_decay + climate_energy_cost * climate_stress) * step, 0.0)
            if energy <= 0.001:
                health = maxf(health - starvation_damage * step, 0.0)
            elif energy > (35.0 if species == "moth" else 30.0):
                var recovery_rate := 0.2 if species == "moth" else 0.35
                health = minf(health + recovery_rate * step, max_health)
            if climate_stress > 0.0:
                health = maxf(health - climate_health_damage * climate_stress * step, 0.0)
            age += step
            var senescence_age := 900.0 if species == "grazer" else (240.0 if species == "moth" else 1800.0)
            if age > senescence_age:
                var senescence_rate := 0.12 if species == "moth" else (0.15 if species == "grazer" else 0.08)
                health = maxf(health - senescence_rate * step, 0.0)
            individual[energy_key] = energy
            individual["health"] = health
            individual["age_seconds"] = age
            individual["reproduction_cooldown"] = cooldown
            individual["offscreen_simulated_seconds"] = clampf(float(individual.get("offscreen_simulated_seconds", 0.0)) + step, 0.0, 1.0e12)
            var current_position := _vector_from_data(record.get("position", {}))
            var moved_position := _advance_dormant_position(entity_id, species, individual, current_position, step)
            if health <= 0.001:
                _dormant_entities.erase(entity_id)
                _unindex_dormant_entity(StringName(entity_id), region_key, species)
                populations[species] = maxi(int(populations.get(species, 0)) - 1, 0)
                detritus = minf(detritus + FAUNA_CARCASS_DETRITUS_PER_DEATH, 1000000.0)
            else:
                record["state"] = individual
                var next_region := region_key_for_position(moved_position)
                if next_region != region_key:
                    var target_region := ensure_region(next_region)
                    var target_populations: Dictionary = target_region.get("populations", {})
                    var target_count := maxi(int(target_populations.get(species, 0)), 0)
                    if target_count < MAX_REGIONAL_POPULATION_PER_SPECIES:
                        populations[species] = maxi(int(populations.get(species, 0)) - 1, 0)
                        target_populations[species] = target_count + 1
                        target_region["populations"] = target_populations
                        _regions[next_region] = target_region
                        _unindex_dormant_entity(StringName(entity_id), region_key, species)
                        record["region_key"] = next_region
                        record["position"] = _vector_to_data(moved_position)
                        _dormant_entities[entity_id] = record
                        _index_dormant_entity(StringName(entity_id), moved_position, next_region, species)
                    else:
                        record["position"] = _vector_to_data(current_position)
                        _dormant_entities[entity_id] = record
                else:
                    record["position"] = _vector_to_data(moved_position)
                    _dormant_entities[entity_id] = record
                    if _dormant_spatial_index != null and _dormant_spatial_index.contains(StringName(entity_id)):
                        _dormant_spatial_index.update(StringName(entity_id), moved_position)
    detritus = _resolve_dormant_predation(region_key, populations, detritus)
    region_state["populations"] = populations
    region_state["detritus"] = detritus


## Resolves close-range predator/prey encounters among explicitly stored fauna.
## One attack per predator per regional tick keeps this pass deterministic.
func _resolve_dormant_predation(region_key: String, populations: Dictionary, detritus: float) -> float:
    var predators: Dictionary = _dormant_population_ids.get("%s|predator" % region_key, {})
    var grazers: Dictionary = _dormant_population_ids.get("%s|grazer" % region_key, {})
    if predators.is_empty() or grazers.is_empty():
        return detritus
    var predator_ids: Array = predators.keys()
    predator_ids.sort()
    for predator_id_value in predator_ids:
        var predator_id := String(predator_id_value)
        if not _dormant_entities.has(predator_id):
            continue
        var predator_record: Dictionary = _dormant_entities[predator_id]
        var predator_state_value: Variant = predator_record.get("state", {})
        if typeof(predator_state_value) != TYPE_DICTIONARY:
            continue
        var predator_state: Dictionary = predator_state_value
        var predator_energy := clampf(_finite_or_default(predator_state.get("energy", 100.0), 100.0), 0.0, 100.0)
        if predator_energy > 72.0:
            continue
        var predator_position := _vector_from_data(predator_record.get("position", {}))
        var nearest_id := ""
        var nearest_distance := 2.4
        var grazer_ids: Array = grazers.keys()
        grazer_ids.sort()
        for grazer_id_value in grazer_ids:
            var grazer_id := String(grazer_id_value)
            if not _dormant_entities.has(grazer_id):
                continue
            var grazer_record: Dictionary = _dormant_entities[grazer_id]
            var grazer_position := _vector_from_data(grazer_record.get("position", {}))
            var delta := grazer_position - predator_position
            if world_half_extent > 0.0:
                var span := world_half_extent * 2.0
                delta.x = fposmod(delta.x + world_half_extent, span) - world_half_extent
                delta.z = fposmod(delta.z + world_half_extent, span) - world_half_extent
            var distance := delta.length()
            if distance < nearest_distance:
                nearest_distance = distance
                nearest_id = grazer_id
        if nearest_id.is_empty():
            continue
        var prey_record: Dictionary = _dormant_entities[nearest_id]
        var prey_state_value: Variant = prey_record.get("state", {})
        if typeof(prey_state_value) != TYPE_DICTIONARY:
            continue
        var prey_state: Dictionary = prey_state_value
        var prey_health := clampf(_finite_or_default(prey_state.get("health", 100.0), 100.0), 0.0, 100.0)
        var dealt := minf(prey_health, 5.0)
        prey_health = maxf(prey_health - dealt, 0.0)
        prey_state["health"] = prey_health
        if prey_health <= 0.001:
            _dormant_entities.erase(nearest_id)
            _unindex_dormant_entity(StringName(nearest_id), region_key, "grazer")
            populations["grazer"] = maxi(int(populations.get("grazer", 0)) - 1, 0)
            detritus = minf(detritus + FAUNA_CARCASS_DETRITUS_PER_DEATH, 1000000.0)
        else:
            prey_record["state"] = prey_state
            _dormant_entities[nearest_id] = prey_record
        predator_state["energy"] = minf(predator_energy + dealt * 0.7, 100.0)
        predator_record["state"] = predator_state
        _dormant_entities[predator_id] = predator_record
    return detritus


## Deterministic low-frequency wandering for unloaded individuals. This is a
## coarse movement proxy: it does not query obstacles, resources, prey, or paths.
func _advance_dormant_position(entity_id: String, species: String, individual: Dictionary, position: Vector3, step: float) -> Vector3:
    if step <= 0.0:
        return position
    var turn_timer := maxf(_finite_or_default(individual.get("offscreen_heading_seconds", 0.0), 0.0) - step, 0.0)
    var turn_index := maxi(int(individual.get("offscreen_heading_index", 0)), 0)
    var heading := _finite_or_default(individual.get("offscreen_heading", -999.0), -999.0)
    if heading < 0.0 or heading >= TAU or turn_timer <= 0.0:
        var seed_value := absi(entity_id.hash())
        var turn_seed := int(posmod(seed_value + turn_index * 104729, 2147483000))
        heading = fposmod(float(turn_seed) * 0.000001 + float(turn_index) * 2.399963, TAU)
        turn_index += 1
        turn_timer = 18.0 + float(posmod(turn_seed, 23000)) * 0.001
    if species == "predator":
        var region_key := region_key_for_position(position)
        var nearby_grazers: Dictionary = _dormant_population_ids.get("%s|grazer" % region_key, {})
        var nearest_distance := 8.0
        var nearest_position := Vector3.ZERO
        var has_target := false
        var prey_ids: Array = nearby_grazers.keys()
        prey_ids.sort()
        for prey_id_value in prey_ids:
            var prey_id := String(prey_id_value)
            if not _dormant_entities.has(prey_id):
                continue
            var prey_record: Dictionary = _dormant_entities[prey_id]
            var prey_position := _vector_from_data(prey_record.get("position", {}))
            var delta := prey_position - position
            if world_half_extent > 0.0:
                var span := world_half_extent * 2.0
                delta.x = fposmod(delta.x + world_half_extent, span) - world_half_extent
                delta.z = fposmod(delta.z + world_half_extent, span) - world_half_extent
            var distance := delta.length()
            if distance < nearest_distance:
                nearest_distance = distance
                nearest_position = position + delta
                has_target = true
        if has_target:
            var pursuit_delta := nearest_position - position
            heading = atan2(pursuit_delta.z, pursuit_delta.x)
            turn_timer = 1.0
    individual["offscreen_heading"] = heading
    individual["offscreen_heading_index"] = turn_index
    individual["offscreen_heading_seconds"] = turn_timer
    var speed := 0.18 if species == "grazer" else (0.28 if species == "predator" else 0.22)
    var next_position := position + Vector3(cos(heading), 0.0, sin(heading)) * speed * step
    if world_half_extent > 0.0:
        var span := world_half_extent * 2.0
        next_position.x = fposmod(next_position.x + world_half_extent, span) - world_half_extent
        next_position.z = fposmod(next_position.z + world_half_extent, span) - world_half_extent
    return next_position


func allocate_entity_id(species_id: StringName) -> StringName:
    var safe_species := String(species_id).replace(" ", "_")
    var entity_id := "%s-%08d" % [safe_species, _next_entity_serial]
    _next_entity_serial += 1
    return StringName(entity_id)

func store_dormant_entity(entity_id: StringName, species_id: StringName, position: Vector3, state_data: Dictionary = {}, preserve_identity: bool = false, region_key_override: String = "") -> bool:
    # Inspector annotations do not constrain runtime writes to exported values.
    max_dormant_entity_records = clampi(max_dormant_entity_records, 1, 100000)
    if entity_id == &"" or species_id == &"" or _dormant_entities.has(String(entity_id)):
        return false
    if not is_finite(position.x) or not is_finite(position.y) or not is_finite(position.z):
        return false
    if not region_key_override.is_empty() and not _is_valid_region_key(region_key_override):
        return false
    # Claim rollback may restore an identity to its exact original owner even
    # when its temporary spawn position lies on the neighboring cell boundary.
    var region_key := region_key_override if not region_key_override.is_empty() else region_key_for_position(position)
    if preserve_identity and _dormant_entities.size() >= max_dormant_entity_records:
        return false
    if preserve_identity:
        var record := {
            "entity_id": String(entity_id),
            "species_id": String(species_id),
            "region_key": region_key,
            "position": _vector_to_data(position),
            "state": state_data.duplicate(true),
            "persistent_identity": preserve_identity,
        }
        _dormant_entities[String(entity_id)] = record
        _index_dormant_entity(StringName(entity_id), position, region_key, String(species_id))
    adjust_population(region_key, species_id, 1)
    return true

func claim_dormant_entity(region_key: String, species_id: StringName, fallback_position: Vector3 = Vector3.ZERO, has_fallback_position: bool = false) -> Dictionary:
    if region_key.is_empty() or species_id == &"":
        return {}
    var population_key := "%s|%s" % [region_key, species_id]
    var population_ids: Dictionary = _dormant_population_ids.get(population_key, {})
    var entity_ids: Array = population_ids.keys()
    entity_ids.sort()
    for entity_id in entity_ids:
        if not _dormant_entities.has(String(entity_id)):
            continue
        var record: Dictionary = _dormant_entities[String(entity_id)]
        # Resolve ownership from the canonical record, not the query bucket.
        # If a stale bucket ever survives a prior migration/reindex, removing
        # the identity must still clean its real spatial and population entry.
        var record_region := String(record.get("region_key", region_key))
        var record_species := StringName(record.get("species_id", String(species_id)))
        if record_region.is_empty() or record_species == &"":
            _dormant_entities.erase(String(entity_id))
            _unindex_dormant_identity(StringName(entity_id))
            _unindex_dormant_entity(StringName(entity_id), region_key, String(species_id))
            continue
        _dormant_entities.erase(String(entity_id))
        _unindex_dormant_entity(StringName(entity_id), record_region, String(record_species))
        if record_region != region_key or record_species != species_id:
            # Also purge a stale membership from the bucket that yielded this
            # candidate; the spatial entry may be shared by either membership.
            _unindex_dormant_entity(StringName(entity_id), region_key, String(species_id))
        adjust_population(record_region, record_species, -1)
        var claimed := record.duplicate(true)
        claimed["position"] = _vector_from_data(record.get("position", {}))
        return claimed
    if get_population(region_key, species_id) > 0:
        adjust_population(region_key, species_id, -1)
        var spawn_position := fallback_position if has_fallback_position and is_finite(fallback_position.x) and is_finite(fallback_position.y) and is_finite(fallback_position.z) else _region_center(region_key)
        return {
            "entity_id": String(allocate_entity_id(species_id)),
            "species_id": String(species_id),
            "region_key": region_key,
            "position": spawn_position,
            "state": {},
        }
    return {}

## Claims one saved individual by its exact identity. This prevents a nearby
## reactivation candidate from accidentally consuming a different dormant record.
func claim_dormant_entity_by_id(entity_id: StringName) -> Dictionary:
    if entity_id == &"":
        return {}
    var key := String(entity_id)
    if not _dormant_entities.has(key):
        return {}
    var record: Dictionary = _dormant_entities[key]
    var region_key := String(record.get("region_key", ""))
    var species_id := StringName(record.get("species_id", ""))
    if region_key.is_empty() or species_id == &"":
        return {}
    _dormant_entities.erase(key)
    _unindex_dormant_entity(entity_id, region_key, String(species_id))
    adjust_population(region_key, species_id, -1)
    var claimed := record.duplicate(true)
    claimed["position"] = _vector_from_data(record.get("position", {}))
    return claimed


## Promotes one anonymous aggregate member without consuming an explicit saved
## individual. The population decrement and fresh identity allocation are synchronous.
func claim_anonymous_population(region_key: String, species_id: StringName, fallback_position: Vector3 = Vector3.ZERO, has_fallback_position: bool = false) -> Dictionary:
    if region_key.is_empty() or species_id == &"":
        return {}
    var population_key := "%s|%s" % [region_key, species_id]
    var explicit_count := int(_dormant_population_counts.get(population_key, 0))
    if get_population(region_key, species_id) <= explicit_count:
        return {}
    adjust_population(region_key, species_id, -1)
    var fallback_is_finite := is_finite(fallback_position.x) and is_finite(fallback_position.y) and is_finite(fallback_position.z)
    var spawn_position := fallback_position if has_fallback_position and fallback_is_finite else _region_center(region_key)
    return {
        "entity_id": String(allocate_entity_id(species_id)),
        "species_id": String(species_id),
        "region_key": region_key,
        "position": spawn_position,
        "state": {},
        "persistent_identity": false,
    }


## Returns dormant individuals and aggregate population proxies near a position.
## Only regions whose centers intersect the search radius are expanded, and the
## result is capped so a large distant population cannot create an unbounded
## promotion scan in one frame.
func get_dormant_entities_near(position: Vector3, radius: float, max_results: int = 32) -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    if not _is_finite_vector(position) or not is_finite(radius) or radius < 0.0 or max_results <= 0:
        return result
    var search_radius := clampf(radius, 0.0, 100000.0)
    var result_limit := clampi(max_results, 1, 512)
    var region_keys: Array[String] = []
    if _region_spatial_index != null:
        var nearby_region_ids := _region_spatial_index.query_radius(position, search_radius + maxf(region_size, 1.0) * 0.75)
        for region_id in nearby_region_ids:
            var region_key := String(region_id)
            if not _regions.has(region_key):
                continue
            if _wrapped_population_distance(position, _region_center(region_key)) <= search_radius + maxf(region_size, 1.0) * 0.75:
                region_keys.append(region_key)
    region_keys.sort()
    if _dormant_spatial_index != null:
        var nearby_ids := _dormant_spatial_index.query_radius(position, search_radius)
        nearby_ids.sort()
        for entity_id in nearby_ids:
            if result.size() >= result_limit:
                break
            if not _dormant_entities.has(String(entity_id)):
                continue
            var record: Dictionary = _dormant_entities[String(entity_id)]
            var record_position := _vector_from_data(record.get("position", {}))
            if _wrapped_population_distance(position, record_position) > search_radius:
                continue
            var state_value: Variant = record.get("state", {})
            var state_data: Dictionary = state_value.duplicate(true) if typeof(state_value) == TYPE_DICTIONARY else {}
            result.append({
                "entity_id": String(entity_id),
                "species_id": String(record.get("species_id", "")),
                "region_key": String(record.get("region_key", "")),
                "position": record_position,
                "state": state_data,
                "persistent_identity": bool(record.get("persistent_identity", false)),
            })
    for region_key in region_keys:
        if result.size() >= result_limit:
            break
        var center := _region_center(region_key)
        if _wrapped_population_distance(position, center) > search_radius:
            continue
        var populations: Dictionary = _regions[region_key].get("populations", {})
        var species_keys := _bounded_species_keys(populations)
        for species_key in species_keys:
            if result.size() >= result_limit:
                break
            var population_key := "%s|%s" % [region_key, species_key]
            var anonymous_count := maxi(int(populations[species_key]) - int(_dormant_population_counts.get(population_key, 0)), 0)
            if anonymous_count <= 0:
                continue
            result.append({
                "entity_id": "",
                "species_id": species_key,
                "region_key": region_key,
                "position": center,
                "state": {},
                "persistent_identity": false,
                "aggregate_count": anonymous_count,
            })
    return result

func _get_root_autoload(node_name: String) -> Node:
    if not is_inside_tree():
        return null
    var scene_tree := get_tree()
    if scene_tree == null or scene_tree.root == null:
        return null
    return scene_tree.root.get_node_or_null(node_name)

func _get_planetary_world() -> Node:
    if _planetary_world != null and is_instance_valid(_planetary_world) and _planetary_world.is_inside_tree():
        return _planetary_world
    if not is_inside_tree():
        return null
    var scene_tree := get_tree()
    if scene_tree == null:
        return null
    _planetary_world = scene_tree.get_first_node_in_group("planetary_world")
    return _planetary_world

func _wrapped_population_distance(from_position: Vector3, to_position: Vector3) -> float:
    if not _is_finite_vector(from_position) or not _is_finite_vector(to_position):
        return INF
    var world := _get_planetary_world()
    var distance := float(world.call("wrapped_distance", from_position, to_position)) if world != null and world.has_method("wrapped_distance") else from_position.distance_to(to_position)
    return distance if is_finite(distance) and distance >= 0.0 else INF

func _is_finite_vector(value: Vector3) -> bool:
    return is_finite(value.x) and is_finite(value.y) and is_finite(value.z)

func get_dormant_entity_count() -> int:
    return _dormant_entities.size()

func get_dormant_entities() -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    var entity_ids: Array = _dormant_entities.keys()
    entity_ids.sort()
    for entity_id in entity_ids:
        var record: Dictionary = _dormant_entities[entity_id].duplicate(true)
        record["position"] = _vector_from_data(record.get("position", {}))
        result.append(record)
    var region_keys: Array = _regions.keys()
    region_keys.sort()
    for region_key in region_keys:
        var populations: Dictionary = _regions[region_key].get("populations", {})
        var species_keys: Array = populations.keys()
        species_keys.sort()
        for species in species_keys:
            var population_key := "%s|%s" % [region_key, species]
            var anonymous_count := int(populations[species]) - int(_dormant_population_counts.get(population_key, 0))
            if anonymous_count <= 0:
                continue
            result.append({
                "entity_id": "",
                "species_id": String(species),
                "region_key": String(region_key),
                "position": _region_center(String(region_key)),
                "state": {},
                "aggregate_count": anonymous_count,
            })
    return result

func _region_center(region_key: String) -> Vector3:
    var coordinates := region_key.split(":")
    if coordinates.size() != 2:
        return Vector3.ZERO
    var x := int(coordinates[0])
    var z := int(coordinates[1])
    if world_half_extent > 0.0:
        var span := world_half_extent * 2.0
        var cell_count := maxi(ceili(span / maxf(region_size, 1.0)), 1)
        var cell_size := span / float(cell_count)
        return Vector3(-world_half_extent + (float(x) + 0.5) * cell_size, 1.0, -world_half_extent + (float(z) + 0.5) * cell_size)
    return Vector3((float(x) + 0.5) * region_size, 1.0, (float(z) + 0.5) * region_size)

func _is_finite_vector_for_restore(value: Vector3) -> bool:
    return is_finite(value.x) and is_finite(value.y) and is_finite(value.z)

func _vector_to_data(value: Vector3) -> Dictionary:
    return {"x": value.x, "y": value.y, "z": value.z}

func _vector_from_data(value: Variant) -> Vector3:
    var parsed := Vector3.ZERO
    if typeof(value) == TYPE_DICTIONARY:
        parsed = Vector3(
            _finite_or_default(value.get("x", 0.0), 0.0),
            _finite_or_default(value.get("y", 0.0), 0.0),
            _finite_or_default(value.get("z", 0.0), 0.0)
        )
    elif typeof(value) == TYPE_ARRAY and value.size() >= 3:
        parsed = Vector3(
            _finite_or_default(value[0], 0.0),
            _finite_or_default(value[1], 0.0),
            _finite_or_default(value[2], 0.0)
        )
    return parsed

## Estimates local terrain gradient from adjacent region-centre elevations.
## The normalized proxy is used only to bias runoff partitioning; drainage
## direction remains the lowest adjacent region selected below.
func _sample_region_slope(region_key: String, current_elevation: float) -> float:
    var world := _get_planetary_world()
    if world == null or not world.has_method("sample_biome"):
        return 0.2
    var max_gradient := 0.0
    var sample_distance := maxf(region_size, 1.0)
    for neighbor_key in _adjacent_region_keys(region_key):
        var sample: Dictionary = world.call("sample_biome", _region_center(neighbor_key))
        var terrain: Dictionary = sample.get("terrain", {})
        var neighbor_elevation := _finite_or_default(terrain.get("elevation", current_elevation), current_elevation)
        var downhill_drop := maxf(current_elevation - neighbor_elevation, 0.0)
        var gradient := downhill_drop / sample_distance
        max_gradient = maxf(max_gradient, gradient)
    return clampf(max_gradient * 4.0, 0.0, 1.0)

func _find_downhill_region(region_key: String, current_elevation: float) -> String:
    var world := _get_planetary_world()
    if world == null or not world.has_method("sample_biome"):
        return ""
    var lowest_elevation := _finite_or_default(current_elevation, 0.0) - 0.01
    var target := ""
    var safe_current_elevation := _finite_or_default(current_elevation, 0.0)
    for neighbor_key in _adjacent_region_keys(region_key):
        var neighbor_sample: Dictionary = world.call("sample_biome", _region_center(neighbor_key))
        var terrain: Dictionary = neighbor_sample.get("terrain", {})
        var neighbor_elevation := _finite_or_default(terrain.get("elevation", safe_current_elevation), safe_current_elevation)
        if neighbor_elevation < lowest_elevation:
            lowest_elevation = neighbor_elevation
            target = neighbor_key
    return target

func _current_terrain_generation_version() -> int:
    var world := _get_planetary_world()
    if world == null:
        return 0
    return maxi(int(world.get("generation_version")), 0)

func _sample_region_climate(state: Dictionary, region_key: String) -> void:
    var world := _get_planetary_world()
    if world == null or not world.has_method("sample_biome"):
        return
    var biome_sample: Dictionary = world.call("sample_biome", _region_center(region_key))
    var terrain_sample: Dictionary = biome_sample.get("terrain", {})
    var moisture := clampf(float(terrain_sample.get("moisture", 0.5)), 0.0, 1.0)
    var normalized_temperature := clampf(float(terrain_sample.get("temperature", 0.5)), 0.0, 1.0)
    var temperature := 5.0 + normalized_temperature * 35.0
    state["moisture"] = moisture
    state["base_moisture"] = moisture
    state["temperature"] = temperature
    state["temperature_baseline"] = temperature
    state["biome_id"] = StringName(biome_sample.get("name", "unknown"))
    var material_id := StringName(terrain_sample.get("surface_material", &"dry_soil"))
    var material_profile := PhysicalMaterials.get_profile(material_id)
    var porosity := clampf(float(material_profile.get("porosity", 0.48)), 0.0, 1.0)
    var capacity := 90.0 + porosity * 180.0
    var sampled_elevation := _finite_or_default(terrain_sample.get("elevation", state.get("elevation_baseline", 0.0)), 0.0)
    state["surface_material"] = material_id
    if float(state.get("sediment_mass_kg_m2", 0.0)) <= 0.0:
        var granular_sample := terrain_sample.duplicate()
        granular_sample["surface_material"] = material_id
        state["granular_profile_id"] = PhysicalMaterials.resolve_granular_profile(granular_sample)
        state["sediment_moisture"] = moisture
    state["soil_porosity"] = porosity
    state["runoff_slope_proxy"] = _sample_region_slope(region_key, sampled_elevation)
    state["water_storage_mm"] = moisture * capacity
    state["surface_water_mm"] = 0.0
    state["surface_ice_mm"] = 0.0
    state["groundwater_storage_mm"] = moisture * 80.0
    state["elevation_baseline"] = sampled_elevation
    state["drainage_target"] = _find_downhill_region(region_key, float(state["elevation_baseline"]))
    state["terrain_generation_version"] = _current_terrain_generation_version()
    state["terrain_sampled"] = true

## Moves the routed share through a bounded downhill chain. Full surface
## stores spill onward instead of silently blocking all downstream flow.
## A visited set prevents drainage loops from routing the same water twice.
func _route_runoff_downstream(first_region: String, requested_mm: float, source_region: String) -> float:
    var remaining := maxf(requested_mm, 0.0)
    if first_region.is_empty() or remaining <= 0.0:
        return 0.0
    var routed := 0.0
    var current_key := first_region
    var visited: Dictionary = {}
    if not source_region.is_empty():
        visited[source_region] = true
    const MAX_DRAINAGE_HOPS := 8
    for _hop in range(MAX_DRAINAGE_HOPS):
        if current_key.is_empty() or visited.has(current_key) or not _is_valid_region_key(current_key):
            break
        visited[current_key] = true
        var downstream := ensure_region(current_key)
        if downstream.is_empty():
            break
        var surface := clampf(float(downstream.get("surface_water_mm", 0.0)), 0.0, 500.0)
        var accepted := minf(remaining, 500.0 - surface)
        if accepted > 0.0:
            downstream["surface_water_mm"] = surface + accepted
            _record_ledger_flux(downstream, "hydrology_routed_in_mm", accepted)
            _regions[current_key] = downstream
            routed += accepted
            remaining -= accepted
        if remaining <= 0.000001:
            break
        current_key = String(downstream.get("drainage_target", ""))
    return routed

## Regional hydrology uses millimetres of water-equivalent storage. Rainfall
## is an input; runoff and evapotranspiration are outputs; infiltration,
## percolation and baseflow transfer water between local stores.
func _advance_hydrology(state: Dictionary, step: float, precipitation_rate: float, sunlight: float, temperature: float, biomass: float) -> void:
    # Keep malformed runtime values from poisoning every downstream store and
    # cumulative ledger. Snapshot restore sanitizes values too, but this method
    # is also called during live simulation.
    if not is_finite(step) or step <= 0.0:
        return
    precipitation_rate = maxf(_finite_or_default(precipitation_rate, 0.0), 0.0)
    sunlight = clampf(_finite_or_default(sunlight, 0.5), 0.0, 1.0)
    temperature = _finite_or_default(temperature, 20.0)
    biomass = maxf(_finite_or_default(biomass, 0.0), 0.0)
    var porosity := clampf(_finite_or_default(state.get("soil_porosity", 0.48), 0.48), 0.0, 1.0)
    var slope := clampf(_finite_or_default(state.get("runoff_slope_proxy", 0.2), 0.2), 0.0, 1.0)
    var capacity := 90.0 + porosity * 180.0
    var soil_water := clampf(_finite_or_default(state.get("water_storage_mm", 0.0), 0.0), 0.0, capacity)
    var surface_water := clampf(_finite_or_default(state.get("surface_water_mm", 0.0), 0.0), 0.0, 500.0)
    var surface_ice := clampf(_finite_or_default(state.get("surface_ice_mm", 0.0), 0.0), 0.0, 500.0)
    var groundwater := clampf(_finite_or_default(state.get("groundwater_storage_mm", 0.0), 0.0), 0.0, 1000.0)
    var canopy_cover := clampf(biomass / 40.0, 0.0, 1.0)
    var surface_infiltration := minf(surface_water, capacity - soil_water) * minf(0.01 * step, 1.0)
    surface_water -= surface_infiltration
    soil_water += surface_infiltration
    var surface_evaporation := minf(surface_water, 0.003 * step)
    surface_water -= surface_evaporation
    var precipitation := maxf(precipitation_rate, 0.0) * step
    var snowfall := 0.0
    var snow_overflow := 0.0
    var liquid_precipitation := precipitation
    if temperature < 0.0:
        snowfall = minf(precipitation, maxf(500.0 - surface_ice, 0.0))
        snow_overflow = precipitation - snowfall
        surface_ice += snowfall
        liquid_precipitation = 0.0
    var saturation := soil_water / maxf(capacity, 1.0)
    var runoff_fraction := clampf(slope * 0.42 + saturation * 0.18 + (1.0 - porosity) * 0.22 - canopy_cover * 0.08, 0.01, 0.82)
    var direct_runoff := liquid_precipitation * runoff_fraction
    var infiltration := liquid_precipitation - direct_runoff
    var accepted_infiltration := minf(infiltration, capacity - soil_water)
    var infiltration_overflow := infiltration - accepted_infiltration
    soil_water += accepted_infiltration
    var thermal_evaporation := clampf((temperature - 5.0) / 40.0, 0.0, 1.0)
    var evapotranspiration_rate := 0.006 + thermal_evaporation * 0.014 + clampf(sunlight, 0.0, 1.0) * 0.008
    var evapotranspiration := minf(soil_water, evapotranspiration_rate * step * (0.6 + canopy_cover * 0.8))
    soil_water -= evapotranspiration
    var percolation := minf(soil_water, maxf(soil_water - capacity * 0.68, 0.0) * 0.012 * step)
    soil_water -= percolation
    groundwater += percolation
    var groundwater_overflow := maxf(groundwater - 1000.0, 0.0)
    groundwater = minf(groundwater, 1000.0)
    var baseflow := minf(groundwater, 0.0015 * step)
    groundwater -= baseflow
    var baseflow_to_soil := minf(baseflow, capacity - soil_water)
    soil_water += baseflow_to_soil
    var baseflow_runoff := baseflow - baseflow_to_soil

    # Regional phase change transfers water between liquid and solid stores.
    # The rates are deliberately bounded approximations, not molecular fluid dynamics.
    var frozen_water := 0.0
    var melted_water := 0.0
    var ice_sublimation := 0.0
    if temperature < 0.0 and surface_water > 0.0:
        var freeze_rate := 0.015 + absf(temperature) * 0.002
        frozen_water = minf(minf(surface_water, freeze_rate * step), maxf(500.0 - surface_ice, 0.0))
        surface_water -= frozen_water
        surface_ice += frozen_water
    elif temperature > 0.0 and surface_ice > 0.0:
        var melt_rate := 0.015 + temperature * 0.002
        melted_water = minf(minf(surface_ice, melt_rate * step), maxf(500.0 - surface_water, 0.0))
        surface_ice -= melted_water
        surface_water += melted_water
    if surface_ice > 0.0 and temperature < 0.0:
        ice_sublimation = minf(surface_ice, (0.0005 + sunlight * 0.001) * step)
        surface_ice -= ice_sublimation

    state["water_storage_mm"] = clampf(soil_water, 0.0, capacity)
    state["surface_water_mm"] = clampf(surface_water, 0.0, 500.0)
    state["surface_ice_mm"] = clampf(surface_ice, 0.0, 500.0)
    state["groundwater_storage_mm"] = clampf(groundwater, 0.0, 1000.0)
    var generated_runoff := direct_runoff + infiltration_overflow + baseflow_runoff + groundwater_overflow
    var routed_runoff := 0.0
    var drainage_target := String(state.get("drainage_target", ""))
    if not drainage_target.is_empty() and generated_runoff > 0.0:
        routed_runoff = _route_runoff_downstream(drainage_target, generated_runoff * 0.7, String(state.get("region_key", "")))
    var exported_runoff := generated_runoff - routed_runoff
    _record_ledger_flux(state, "hydrology_precipitation_mm", precipitation)
    _record_ledger_flux(state, "hydrology_infiltration_mm", accepted_infiltration + surface_infiltration)
    _record_ledger_flux(state, "hydrology_surface_infiltration_mm", surface_infiltration)
    _record_ledger_flux(state, "hydrology_percolation_mm", percolation)
    _record_ledger_flux(state, "hydrology_baseflow_mm", baseflow)
    _record_ledger_flux(state, "hydrology_runoff_mm", generated_runoff)
    _record_ledger_flux(state, "hydrology_routed_mm", routed_runoff)
    _record_ledger_flux(state, "hydrology_exported_mm", exported_runoff)
    _record_ledger_flux(state, "hydrology_evapotranspiration_mm", evapotranspiration + surface_evaporation)
    _record_ledger_flux(state, "hydrology_groundwater_overflow_mm", groundwater_overflow)
    _record_ledger_flux(state, "hydrology_snowfall_mm", snowfall)
    _record_ledger_flux(state, "hydrology_snow_overflow_mm", snow_overflow)
    _record_ledger_flux(state, "hydrology_freezing_mm", frozen_water)
    _record_ledger_flux(state, "hydrology_melting_mm", melted_water)
    _record_ledger_flux(state, "hydrology_ice_sublimation_mm", ice_sublimation)

func _get_precipitation_rate() -> float:
    var weather := _get_root_autoload("WeatherController")
    if weather == null:
        return 0.01
    match String(weather.get("current_weather")):
        "rain":
            return 0.16
        "storm":
            return 0.32
        "spore_fog":
            return 0.025
        _:
            return 0.004

func _get_environment_targets() -> Vector3:
    var weather := get_node_or_null("/root/WeatherController")
    if weather == null:
        return Vector3(0.5, 0.5, 0.0)
    var weather_state := String(weather.get("current_weather"))
    match weather_state:
        "clear":
            return Vector3(0.42, 0.9, 0.0)
        "rain":
            return Vector3(0.82, 0.55, -2.0)
        "storm":
            return Vector3(0.95, 0.25, -8.0)
        "spore_fog":
            return Vector3(0.78, 0.3, -1.5)
        _:
            return Vector3(0.5, 0.5, 0.0)

func _compact_region_state(state: Dictionary) -> Dictionary:
    var compact := {}
    var required_maps := [
        "populations",
        "flora_populations",
        "seed_bank",
        "flora_growth_remainder",
        "fauna_growth_remainder",
        "fauna_mortality_remainder",
        "gene_pools",
    ]
    for key in required_maps:
        compact[key] = state.get(key, {})
    # Preserve the region's simulation epoch even when every other field is
    # at its default; omitting it would create artificial catch-up after load.
    compact["last_simulation_clock"] = state.get("last_simulation_clock", _simulation_clock)
    var defaults := _new_region_state()
    for key in state:
        if key in required_maps or key == "last_simulation_clock" or key == "region_key":
            continue
        var value: Variant = state[key]
        if value is Dictionary and value.is_empty():
            continue
        if value is Array and value.is_empty():
            continue
        if defaults.has(key) and value == defaults[key]:
            continue
        compact[key] = value
    return compact

func snapshot() -> Dictionary:
    var compact_regions := {}
    var region_keys: Array[String] = []
    for key in _regions.keys():
        region_keys.append(String(key))
    region_keys.sort()
    for key in region_keys:
        var state: Dictionary = _regions.get(key, {})
        compact_regions[key] = _compact_region_state(state)
    return {
        "schema": SAVE_SCHEMA,
        "region_size": region_size,
        "world_half_extent": world_half_extent,
        "simulation_clock": _simulation_clock,
        "round_robin_cursor": _round_robin_cursor,
        "region_order": _region_order.duplicate(),
        "next_entity_serial": _next_entity_serial,
        "max_dormant_entity_records": max_dormant_entity_records,
        "dormant_entities": _dormant_entities.duplicate(true),
        "regions": compact_regions,
    }

func restore(snapshot_data: Dictionary) -> bool:
    var incoming_schema := int(snapshot_data.get("schema", 0))
    if incoming_schema < 1 or incoming_schema > SAVE_SCHEMA:
        return false
    var source: Variant = snapshot_data.get("regions", {})
    if typeof(source) != TYPE_DICTIONARY:
        return false
    # Validate region coordinates and drainage links against the dimensions
    # stored in this snapshot, not the currently loaded world's dimensions.
    var restored_region_size := maxf(_finite_or_default(snapshot_data.get("region_size", DEFAULT_REGION_SIZE), DEFAULT_REGION_SIZE), 1.0)
    var restored_world_half_extent := maxf(_finite_or_default(snapshot_data.get("world_half_extent", 18.0), 18.0), 0.0)
    var restored: Dictionary = {}
    for key in source:
        if typeof(key) != TYPE_STRING or typeof(source[key]) != TYPE_DICTIONARY:
            return false
        if not _is_valid_region_key_for_dimensions(String(key), restored_region_size, restored_world_half_extent):
            return false
        var incoming: Dictionary = source[key]
        var populations: Variant = incoming.get("populations", {})
        var flora: Variant = incoming.get("flora_populations", {})
        var seeds: Variant = incoming.get("seed_bank", {})
        var remainders: Variant = incoming.get("flora_growth_remainder", {})
        var fauna_growth: Variant = incoming.get("fauna_growth_remainder", {})
        var fauna_mortality: Variant = incoming.get("fauna_mortality_remainder", {})
        var gene_pools: Variant = incoming.get("gene_pools", {})
        if typeof(populations) != TYPE_DICTIONARY or typeof(flora) != TYPE_DICTIONARY or typeof(seeds) != TYPE_DICTIONARY or typeof(remainders) != TYPE_DICTIONARY or typeof(fauna_growth) != TYPE_DICTIONARY or typeof(fauna_mortality) != TYPE_DICTIONARY or typeof(gene_pools) != TYPE_DICTIONARY:
            return false
        var normalized := _new_region_state()
        normalized["region_key"] = String(key)
        # Restored region state already contains its saved climate and hydrology.
        # Do not overwrite it when the world node becomes available later.
        normalized["terrain_sampled"] = true
        normalized["moisture"] = clampf(_finite_or_default(incoming.get("moisture", 0.5), 0.5), 0.0, 1.0)
        normalized["base_moisture"] = clampf(_finite_or_default(incoming.get("base_moisture", incoming.get("moisture", 0.5)), 0.5), 0.0, 1.0)
        normalized["biome_id"] = StringName(incoming.get("biome_id", "unknown"))
        normalized["biomass"] = maxf(_finite_or_default(incoming.get("biomass", 1.0), 1.0), 0.0)
        normalized["temperature"] = _finite_or_default(incoming.get("temperature", 20.0), 20.0)
        normalized["temperature_baseline"] = _finite_or_default(incoming.get("temperature_baseline", incoming.get("temperature", 20.0)), 20.0)
        normalized["surface_material"] = StringName(incoming.get("surface_material", &"dry_soil"))
        var saved_granular_profile := StringName(incoming.get("granular_profile_id", &"fine_sand"))
        normalized["granular_profile_id"] = saved_granular_profile if PhysicalMaterials.has_granular_profile(saved_granular_profile) else &"fine_sand"
        normalized["sediment_mass_kg_m2"] = clampf(_finite_or_default(incoming.get("sediment_mass_kg_m2", 0.0), 0.0), 0.0, 100000.0)
        normalized["sediment_moisture"] = clampf(_finite_or_default(incoming.get("sediment_moisture", normalized["moisture"]), normalized["moisture"]), 0.0, 1.0)
        normalized["sediment_compaction"] = clampf(_finite_or_default(incoming.get("sediment_compaction", 0.0), 0.0), 0.0, 1.0)
        normalized["sediment_transferred_out_kg_m2"] = clampf(_finite_or_default(incoming.get("sediment_transferred_out_kg_m2", 0.0), 0.0), 0.0, 1.0e12)
        normalized["sediment_transferred_in_kg_m2"] = clampf(_finite_or_default(incoming.get("sediment_transferred_in_kg_m2", 0.0), 0.0), 0.0, 1.0e12)
        normalized["sediment_added_kg_m2"] = clampf(_finite_or_default(incoming.get("sediment_added_kg_m2", 0.0), 0.0), 0.0, 1.0e12)
        normalized["sediment_consumed_kg_m2"] = clampf(_finite_or_default(incoming.get("sediment_consumed_kg_m2", 0.0), 0.0), 0.0, 1.0e12)
        normalized["sediment_add_overflow_kg_m2"] = clampf(_finite_or_default(incoming.get("sediment_add_overflow_kg_m2", 0.0), 0.0), 0.0, 1.0e12)
        normalized["soil_porosity"] = clampf(_finite_or_default(incoming.get("soil_porosity", 0.48), 0.48), 0.0, 1.0)
        normalized["runoff_slope_proxy"] = clampf(_finite_or_default(incoming.get("runoff_slope_proxy", 0.2), 0.2), 0.0, 1.0)
        normalized["water_storage_mm"] = clampf(_finite_or_default(incoming.get("water_storage_mm", 88.2), 88.2), 0.0, 270.0)
        normalized["surface_water_mm"] = clampf(_finite_or_default(incoming.get("surface_water_mm", 0.0), 0.0), 0.0, 500.0)
        normalized["surface_ice_mm"] = clampf(_finite_or_default(incoming.get("surface_ice_mm", 0.0), 0.0), 0.0, 500.0)
        normalized["elevation_baseline"] = _finite_or_default(incoming.get("elevation_baseline", 0.0), 0.0)
        var saved_drainage_target := String(incoming.get("drainage_target", ""))
        normalized["drainage_target"] = saved_drainage_target if _is_valid_region_key_for_dimensions(saved_drainage_target, restored_region_size, restored_world_half_extent) and _adjacent_region_keys_for_dimensions(String(key), restored_region_size, restored_world_half_extent).has(saved_drainage_target) else ""
        normalized["groundwater_storage_mm"] = clampf(_finite_or_default(incoming.get("groundwater_storage_mm", 40.0), 40.0), 0.0, 1000.0)
        for ledger_key in ["hydrology_precipitation_mm", "hydrology_infiltration_mm", "hydrology_surface_infiltration_mm", "hydrology_percolation_mm", "hydrology_baseflow_mm", "hydrology_runoff_mm", "hydrology_evapotranspiration_mm", "hydrology_groundwater_overflow_mm", "hydrology_freezing_mm", "hydrology_melting_mm", "hydrology_ice_sublimation_mm", "hydrology_surface_water_added_mm", "hydrology_surface_water_removed_mm", "hydrology_surface_water_overflow_mm", "hydrology_snowfall_mm", "hydrology_snow_overflow_mm", "hydrology_routed_mm", "hydrology_routed_in_mm", "hydrology_exported_mm"]:
            normalized[ledger_key] = clampf(_finite_or_default(incoming.get(ledger_key, 0.0), 0.0), 0.0, 1.0e12)
        normalized["simulated_seconds"] = maxf(_finite_or_default(incoming.get("simulated_seconds", 0.0), 0.0), 0.0)
        normalized["time_debt"] = clampf(_finite_or_default(incoming.get("time_debt", 0.0), 0.0), 0.0, MAX_TIME_DEBT_SECONDS)
        normalized["time_debt_discarded"] = clampf(_finite_or_default(incoming.get("time_debt_discarded", 0.0), 0.0), 0.0, 1.0e12)
        normalized["update_count"] = maxi(int(incoming.get("update_count", 0)), 0)
        normalized["last_simulation_clock"] = maxf(_finite_or_default(incoming.get("last_simulation_clock", 0.0), 0.0), 0.0)
        var safe_populations := {}
        for species in populations:
            if typeof(species) != TYPE_STRING:
                return false
            safe_populations[species] = clampi(int(populations[species]), 0, MAX_REGIONAL_POPULATION_PER_SPECIES)
        normalized["populations"] = safe_populations
        normalized["flora_populations"] = _sanitize_count_dictionary(flora)
        normalized["seed_bank"] = _sanitize_reserve_dictionary(seeds)
        normalized["flora_growth_remainder"] = _sanitize_float_dictionary(remainders)
        normalized["fauna_growth_remainder"] = _sanitize_float_dictionary(fauna_growth)
        normalized["fauna_mortality_remainder"] = _sanitize_float_dictionary(fauna_mortality)
        normalized["gene_pools"] = _sanitize_gene_pools(gene_pools)
        normalized["grazing_debt"] = maxf(_finite_or_default(incoming.get("grazing_debt", 0.0), 0.0), 0.0)
        normalized["predation_debt"] = maxf(_finite_or_default(incoming.get("predation_debt", 0.0), 0.0), 0.0)
        normalized["nectar_reserve"] = maxf(_finite_or_default(incoming.get("nectar_reserve", 0.0), 0.0), 0.0)
        var fungal_populations: Variant = incoming.get("fungal_populations", {})
        var fungal_spores: Variant = incoming.get("fungal_spore_bank", {})
        var fungal_remainders: Variant = incoming.get("fungal_growth_remainder", {})
        var fungal_biomass: Variant = incoming.get("fungal_biomass", {})
        if typeof(fungal_populations) != TYPE_DICTIONARY or typeof(fungal_spores) != TYPE_DICTIONARY or typeof(fungal_remainders) != TYPE_DICTIONARY or typeof(fungal_biomass) != TYPE_DICTIONARY:
            return false
        normalized["fungal_populations"] = _sanitize_count_dictionary(fungal_populations)
        normalized["fungal_spore_bank"] = _sanitize_reserve_dictionary(fungal_spores)
        normalized["fungal_growth_remainder"] = _sanitize_float_dictionary(fungal_remainders)
        normalized["fungal_biomass"] = _sanitize_reserve_dictionary(fungal_biomass)
        normalized["detritus"] = clampf(_finite_or_default(incoming.get("detritus", 0.0), 0.0), 0.0, 1000000.0)
        normalized["nutrient_reserve"] = clampf(_finite_or_default(incoming.get("nutrient_reserve", 0.0), 0.0), 0.0, 1000000.0)
        normalized["soil_microbe_biomass"] = clampf(_finite_or_default(incoming.get("soil_microbe_biomass", 0.15), 0.15), 0.0, 1.0)
        normalized["decomposer_respiration"] = clampf(_finite_or_default(incoming.get("decomposer_respiration", 0.0), 0.0), 0.0, 1.0e12)
        normalized["detritivore_respiration"] = clampf(_finite_or_default(incoming.get("detritivore_respiration", 0.0), 0.0), 0.0, 1.0e12)
        normalized["nutrient_overflow"] = clampf(_finite_or_default(incoming.get("nutrient_overflow", 0.0), 0.0), 0.0, 1.0e12)
        normalized["fungal_spore_decay"] = clampf(_finite_or_default(incoming.get("fungal_spore_decay", 0.0), 0.0), 0.0, 1.0e12)
        normalized["fungal_spore_overflow"] = clampf(_finite_or_default(incoming.get("fungal_spore_overflow", 0.0), 0.0), 0.0, 1.0e12)
        normalized["fungal_spore_germination"] = clampf(_finite_or_default(incoming.get("fungal_spore_germination", 0.0), 0.0), 0.0, 1.0e12)
        normalized["detritus_overflow"] = clampf(_finite_or_default(incoming.get("detritus_overflow", 0.0), 0.0), 0.0, 1.0e12)
        normalized["seed_bank_overflow"] = clampf(_finite_or_default(incoming.get("seed_bank_overflow", 0.0), 0.0), 0.0, 1.0e12)
        normalized["seed_bank_germination"] = clampf(_finite_or_default(incoming.get("seed_bank_germination", 0.0), 0.0), 0.0, 1.0e12)
        normalized["nectar_overflow"] = clampf(_finite_or_default(incoming.get("nectar_overflow", 0.0), 0.0), 0.0, 1.0e12)
        normalized["nectar_decay"] = clampf(_finite_or_default(incoming.get("nectar_decay", 0.0), 0.0), 0.0, 1.0e12)
        normalized["nectar_consumption"] = clampf(_finite_or_default(incoming.get("nectar_consumption", 0.0), 0.0), 0.0, 1.0e12)
        normalized["nutrient_consumption"] = clampf(_finite_or_default(incoming.get("nutrient_consumption", 0.0), 0.0), 0.0, 1.0e12)
        normalized["detritus_consumption"] = clampf(_finite_or_default(incoming.get("detritus_consumption", 0.0), 0.0), 0.0, 1.0e12)
        restored[key] = normalized
    # Build scheduling order locally. Do not publish any restored state until
    # every dormant record has also passed validation below.
    var restored_order: Array[String] = []
    var saved_region_order: Variant = snapshot_data.get("region_order", [])
    if typeof(saved_region_order) == TYPE_ARRAY:
        for region_value in saved_region_order:
            if typeof(region_value) != TYPE_STRING:
                continue
            var region_key := String(region_value)
            if restored.has(region_key) and not restored_order.has(region_key):
                restored_order.append(region_key)
    # Older snapshots did not store scheduling order. Append their remaining
    # regions in sorted order so restoration is deterministic.
    var remaining_region_keys: Array[String] = []
    for key_value in restored.keys():
        var region_key := String(key_value)
        if not restored_order.has(region_key):
            remaining_region_keys.append(region_key)
    remaining_region_keys.sort()
    restored_order.append_array(remaining_region_keys)
    var dormant_source: Variant = snapshot_data.get("dormant_entities", {})
    if typeof(dormant_source) != TYPE_DICTIONARY:
        return false
    var restored_dormant: Dictionary = {}
    for entity_id in dormant_source:
        if typeof(entity_id) != TYPE_STRING or typeof(dormant_source[entity_id]) != TYPE_DICTIONARY:
            return false
        var record: Dictionary = dormant_source[entity_id]
        var state_data: Variant = record.get("state", {})
        var species_key := String(record.get("species_id", ""))
        var region_key := String(record.get("region_key", ""))
        if typeof(state_data) != TYPE_DICTIONARY or species_key.is_empty() or not _is_valid_region_key_for_dimensions(region_key, restored_region_size, restored_world_half_extent) or not restored.has(region_key):
            return false
        var restored_position := _vector_from_data(record.get("position", {}))
        if not _is_finite_vector_for_restore(restored_position):
            return false
        restored_dormant[entity_id] = {
            "entity_id": entity_id,
            "species_id": species_key,
            "region_key": region_key,
            "position": _vector_to_data(restored_position),
            "state": state_data.duplicate(true),
            "persistent_identity": bool(record.get("persistent_identity", false)),
        }
    # Commit the staged snapshot atomically after all region and dormant
    # records have validated. A rejected save must leave the live simulation
    # untouched rather than exposing a half-restored world.
    _regions = restored
    _region_order = restored_order
    _dormant_entities = restored_dormant
    _next_entity_serial = maxi(int(snapshot_data.get("next_entity_serial", 1)), 1)
    max_dormant_entity_records = clampi(int(snapshot_data.get("max_dormant_entity_records", max_dormant_entity_records)), 1, 100000)
    _simulation_clock = maxf(_finite_or_default(snapshot_data.get("simulation_clock", 0.0), 0.0), 0.0)
    _round_robin_cursor = posmod(int(snapshot_data.get("round_robin_cursor", 0)), maxi(_region_order.size(), 1))
    region_size = restored_region_size
    world_half_extent = restored_world_half_extent
    _rebuild_region_spatial_index()
    _rebuild_dormant_spatial_index()
    return true

func clear() -> void:
    _regions.clear()
    _region_order.clear()
    _round_robin_cursor = 0
    _simulation_clock = 0.0
    # Identity serials remain monotonic across regional resets. Live scene
    # entities may still hold IDs allocated before clear(), so reusing them
    # would create duplicate identities in the active ecosystem.
    _dormant_entities.clear()
    _dormant_population_counts.clear()
    _dormant_population_ids.clear()
    _dormant_identity_population_keys.clear()
    if _dormant_spatial_index != null:
        _dormant_spatial_index.clear()
    if _region_spatial_index != null:
        _region_spatial_index.clear()

func get_region_count() -> int:
    return _regions.size()

func get_total_population() -> int:
    var total := 0
    for state in _regions.values():
        total += _population_total(state.get("populations", {}))
    return total

func get_total_flora_population() -> int:
    var total := 0
    for state in _regions.values():
        total += _population_total(state.get("flora_populations", {}))
    return total

func _sanitize_gene_pools(source: Dictionary) -> Dictionary:
    var result := {}
    for species in source:
        if typeof(species) == TYPE_STRING and typeof(source[species]) == TYPE_DICTIONARY:
            result[species] = _normalize_gene_pool(source[species])
    return result

func _normalize_gene_pool(source: Dictionary) -> Dictionary:
    return {
        "thermal_affinity": clampf(_finite_or_default(source.get("thermal_affinity", 0.5), 0.5), 0.0, 1.0),
        "moisture_affinity": clampf(_finite_or_default(source.get("moisture_affinity", 0.5), 0.5), 0.0, 1.0),
        "mobility": clampf(_finite_or_default(source.get("mobility", 0.5), 0.5), 0.0, 1.0),
        "resilience": clampf(_finite_or_default(source.get("resilience", 0.5), 0.5), 0.0, 1.0),
        "sample_count": clampi(int(source.get("sample_count", 0)), 0, 1000000),
        "diversity": clampf(_finite_or_default(source.get("diversity", 0.12), 0.12), 0.0, 1.0),
        "generation": maxi(int(source.get("generation", 0)), 0),
    }

func _sanitize_count_dictionary(source: Dictionary) -> Dictionary:
    var result := {}
    for key in source:
        if typeof(key) == TYPE_STRING:
            result[key] = clampi(int(source[key]), 0, MAX_REGIONAL_POPULATION_PER_SPECIES)
    return result

func _sanitize_float_dictionary(source: Dictionary) -> Dictionary:
    var result := {}
    for key in source:
        if typeof(key) == TYPE_STRING:
            var value := float(source[key])
            if is_finite(value):
                result[key] = clampf(value, 0.0, 1000000.0)
    return result

func _sanitize_reserve_dictionary(source: Dictionary) -> Dictionary:
    var result := {}
    for key in source:
        if typeof(key) == TYPE_STRING:
            var value := float(source[key])
            if is_finite(value):
                result[key] = clampf(value, 0.0, 1000000.0)
    return result

## Compact population-level inheritance: trait means and diversity, not per-agent genomes.
## Climate selection shifts thermal/moisture affinities slowly; seeded mutation
## preserves variation and makes identical save states replay deterministically.
func _advance_genetics(state: Dictionary) -> void:
    var pools: Dictionary = state.get("gene_pools", {})
    var populations: Dictionary = state.get("populations", {})
    var flora: Dictionary = state.get("flora_populations", {})
    var species_keys := _bounded_species_keys(populations, flora)
    var thermal_target := clampf((float(state.get("temperature", 20.0)) + 10.0) / 50.0, 0.0, 1.0)
    var moisture_target := clampf(float(state.get("moisture", 0.5)), 0.0, 1.0)
    var region_key := String(state.get("region_key", ""))
    var update_index := int(state.get("update_count", 0))
    for species in species_keys:
        var count := int(populations.get(species, 0)) + int(flora.get(species, 0))
        if count <= 0:
            continue
        var traits: Dictionary = _normalize_gene_pool(pools.get(species, {}))
        var rng := RandomNumberGenerator.new()
        rng.seed = hash("%s|%s|%d" % [region_key, species, update_index])
        var mutation_scale := 0.0015 / sqrt(float(maxi(count, 1)))
        var selection_rate := 0.0015
        traits["thermal_affinity"] = clampf(float(traits["thermal_affinity"]) + (thermal_target - float(traits["thermal_affinity"])) * selection_rate + rng.randf_range(-mutation_scale, mutation_scale), 0.0, 1.0)
        traits["moisture_affinity"] = clampf(float(traits["moisture_affinity"]) + (moisture_target - float(traits["moisture_affinity"])) * selection_rate + rng.randf_range(-mutation_scale, mutation_scale), 0.0, 1.0)
        traits["mobility"] = clampf(float(traits["mobility"]) + rng.randf_range(-mutation_scale * 0.5, mutation_scale * 0.5), 0.0, 1.0)
        traits["diversity"] = clampf(float(traits["diversity"]) + mutation_scale * 0.05 - selection_rate * 0.01, 0.01, 0.5)
        traits["generation"] = int(traits["generation"]) + 1
        pools[species] = traits
    state["gene_pools"] = pools

func _advance_fauna(state: Dictionary) -> void:
    var populations: Dictionary = state.get("populations", {})
    var flora: Dictionary = state.get("flora_populations", {})
    var seeds: Dictionary = state.get("seed_bank", {})
    var growth_remainders: Dictionary = state.get("fauna_growth_remainder", {})
    var mortality_remainders: Dictionary = state.get("fauna_mortality_remainder", {})
    var grazers := maxi(int(populations.get("grazer", 0)), 0)
    var predators := maxi(int(populations.get("predator", 0)), 0)
    var moths := maxi(int(populations.get("moth", 0)), 0)
    var detritivores := maxi(int(populations.get("detritivore", 0)), 0)
    var flora_total := _population_total(flora)
    var gene_pools: Dictionary = state.get("gene_pools", {})
    var grazer_habitat_fitness := _climate_fitness(state, _normalize_gene_pool(gene_pools.get("grazer", {})))
    var predator_habitat_fitness := _climate_fitness(state, _normalize_gene_pool(gene_pools.get("predator", {})))
    var moth_habitat_fitness := _climate_fitness(state, _normalize_gene_pool(gene_pools.get("moth", {})))

    var grazing_debt := float(state.get("grazing_debt", 0.0))
    if flora_total > 0:
        grazing_debt += float(grazers) * 0.01
    else:
        grazing_debt = minf(grazing_debt, 0.99)
    var grazing_units := mini(floori(grazing_debt), flora_total)
    if grazing_units > 0:
        _consume_flora(flora, grazing_units)
        grazing_debt -= float(grazing_units)
        flora_total -= grazing_units
        _record_detritus_addition(state, float(grazing_units) * 0.015)
    state["grazing_debt"] = grazing_debt

    var predation_debt := float(state.get("predation_debt", 0.0))
    if grazers > 0:
        predation_debt += float(predators) * 0.005
    else:
        predation_debt = minf(predation_debt, 0.99)
    var prey_lost := mini(floori(predation_debt), grazers)
    if prey_lost > 0:
        grazers -= prey_lost
        predation_debt -= float(prey_lost)
        _record_detritus_addition(state, float(prey_lost) * 0.08)
        _remove_dormant_records(String(state.get("region_key", "")), &"grazer", prey_lost)
    state["predation_debt"] = predation_debt

    var grazer_food_ratio := clampf(float(flora_total) / maxf(float(grazers) * 2.0, 1.0), 0.0, 1.0) * grazer_habitat_fitness
    var predator_food_ratio := clampf(float(grazers) / maxf(float(predators) * 4.0, 1.0), 0.0, 1.0) * predator_habitat_fitness
    var previous_nectar_reserve := maxf(float(state.get("nectar_reserve", 0.0)), 0.0)
    var nectar_reserve := previous_nectar_reserve * 0.995
    _record_ledger_flux(state, "nectar_decay", previous_nectar_reserve - nectar_reserve)
    var nectar_capacity := maxf(1.0, float(flora_total) * 0.05)
    var capacity_spill := maxf(nectar_reserve - nectar_capacity, 0.0)
    nectar_reserve -= capacity_spill
    _record_ledger_flux(state, "nectar_overflow", capacity_spill)
    var nectar_production := float(flora_total) * 0.001
    var nectar_accepted := minf(nectar_production, maxf(nectar_capacity - nectar_reserve, 0.0))
    nectar_reserve += nectar_accepted
    _record_ledger_flux(state, "nectar_overflow", nectar_production - nectar_accepted)
    var moth_food_demand := float(moths) * 0.002
    var nectar_consumed := minf(nectar_reserve, moth_food_demand)
    var moth_food_availability := clampf(nectar_consumed / maxf(moth_food_demand, 0.001), 0.0, 1.0) if moths > 0 else 1.0
    var moth_food_ratio := moth_food_availability * moth_habitat_fitness if moths > 0 else 1.0
    nectar_reserve = maxf(nectar_reserve - nectar_consumed, 0.0)
    _record_ledger_flux(state, "nectar_consumption", nectar_consumed)
    state["nectar_reserve"] = nectar_reserve

    # Detritivores form a compact fourth trophic guild. They consume dead
    # organic matter, return waste and mineral nutrients, and are limited by
    # the same regional detritus pool used by microbial and fungal decomposers.
    var detritus_available := maxf(float(state.get("detritus", 0.0)), 0.0)
    var detritivore_demand := float(detritivores) * DETRITIVORE_FOOD_PER_INDIVIDUAL
    var detritivore_consumed := minf(detritus_available, detritivore_demand)
    _record_ledger_flux(state, "detritus_consumption", detritivore_consumed)
    var detritivore_food_ratio := clampf(detritivore_consumed / maxf(detritivore_demand, 0.001), 0.0, 1.0) if detritivores > 0 else 1.0
    state["detritus"] = maxf(detritus_available - detritivore_consumed + detritivore_consumed * DETRITIVORE_ORGANIC_RETURN_FRACTION, 0.0)
    _record_nutrient_addition(state, detritivore_consumed * DETRITIVORE_MINERAL_RETURN_FRACTION)
    var detritivore_respiration_fraction := maxf(1.0 - DETRITIVORE_ORGANIC_RETURN_FRACTION - DETRITIVORE_MINERAL_RETURN_FRACTION, 0.0)
    _record_ledger_flux(state, "detritivore_respiration", detritivore_consumed * detritivore_respiration_fraction)
    var detritivore_remainder := float(growth_remainders.get("detritivore", 0.0)) + float(detritivores) * DETRITIVORE_GROWTH_PER_FOOD_STEP * detritivore_food_ratio
    var detritivore_births := mini(floori(detritivore_remainder), maxi(1000000 - detritivores, 0))
    detritivores += detritivore_births
    detritivore_remainder -= float(detritivore_births)
    growth_remainders["detritivore"] = clampf(detritivore_remainder, 0.0, 0.99)
    var grazer_remainder := float(growth_remainders.get("grazer", 0.0)) + float(grazers) * 0.002 * grazer_food_ratio
    var predator_remainder := float(growth_remainders.get("predator", 0.0)) + float(predators) * 0.0015 * predator_food_ratio
    var moth_remainder := float(growth_remainders.get("moth", 0.0)) + float(moths) * 0.002 * moth_food_ratio
    var grazer_births := mini(floori(grazer_remainder), maxi(MAX_REGIONAL_POPULATION_PER_SPECIES - grazers, 0))
    var predator_births := mini(floori(predator_remainder), maxi(MAX_REGIONAL_POPULATION_PER_SPECIES - predators, 0))
    var moth_births := mini(floori(moth_remainder), maxi(MAX_REGIONAL_POPULATION_PER_SPECIES - moths, 0))
    grazers += grazer_births
    predators += predator_births
    moths += moth_births
    growth_remainders["grazer"] = clampf(grazer_remainder - float(grazer_births), 0.0, 0.99)
    growth_remainders["predator"] = clampf(predator_remainder - float(predator_births), 0.0, 0.99)
    growth_remainders["moth"] = clampf(moth_remainder - float(moth_births), 0.0, 0.99)

    var grazer_starvation := float(mortality_remainders.get("grazer", 0.0))
    grazer_starvation += float(grazers) * 0.002 * (1.0 - grazer_food_ratio)
    if grazer_food_ratio >= 0.75:
        grazer_starvation = maxf(grazer_starvation - 0.005, 0.0)
    var predator_starvation := float(mortality_remainders.get("predator", 0.0))
    predator_starvation += float(predators) * 0.003 * (1.0 - predator_food_ratio)
    if predator_food_ratio >= 0.75:
        predator_starvation = maxf(predator_starvation - 0.005, 0.0)
    var moth_starvation := float(mortality_remainders.get("moth", 0.0))
    var detritivore_starvation := float(mortality_remainders.get("detritivore", 0.0)) + float(detritivores) * DETRITIVORE_STARVATION_PER_STEP * (1.0 - detritivore_food_ratio)
    if detritivore_food_ratio >= 0.75:
        detritivore_starvation = maxf(detritivore_starvation - 0.005, 0.0)
    moth_starvation += float(moths) * (0.002 * (1.0 - moth_food_availability) + 0.001 * (1.0 - moth_habitat_fitness))
    if moth_food_availability >= 0.75 and moth_habitat_fitness >= 0.75:
        moth_starvation = maxf(moth_starvation - 0.005, 0.0)
    var grazer_deaths := mini(floori(grazer_starvation), grazers)
    var predator_deaths := mini(floori(predator_starvation), predators)
    var moth_deaths := mini(floori(moth_starvation), moths)
    var detritivore_deaths := mini(floori(detritivore_starvation), detritivores)
    if grazer_deaths > 0:
        grazers -= grazer_deaths
        grazer_starvation -= float(grazer_deaths)
        _remove_dormant_records(String(state.get("region_key", "")), &"grazer", grazer_deaths)
    if predator_deaths > 0:
        predators -= predator_deaths
        predator_starvation -= float(predator_deaths)
        _remove_dormant_records(String(state.get("region_key", "")), &"predator", predator_deaths)
    if moth_deaths > 0:
        moths -= moth_deaths
        moth_starvation -= float(moth_deaths)
        _remove_dormant_records(String(state.get("region_key", "")), &"moth", moth_deaths)
    if detritivore_deaths > 0:
        detritivores -= detritivore_deaths
        detritivore_starvation -= float(detritivore_deaths)
        _remove_dormant_records(String(state.get("region_key", "")), &"detritivore", detritivore_deaths)
    var starvation_deaths := grazer_deaths + predator_deaths + moth_deaths + detritivore_deaths
    if starvation_deaths > 0:
        _record_detritus_addition(state, float(starvation_deaths) * FAUNA_CARCASS_DETRITUS_PER_DEATH)
    mortality_remainders["grazer"] = grazer_starvation
    mortality_remainders["predator"] = predator_starvation
    mortality_remainders["moth"] = moth_starvation
    mortality_remainders["detritivore"] = detritivore_starvation
    populations["grazer"] = grazers
    populations["predator"] = predators
    populations["moth"] = moths
    populations["detritivore"] = detritivores

    if moths > 0:
        for species in seeds.keys():
            _record_seed_bank_addition(state, seeds, String(species), float(moths) * 0.0005)
    state["populations"] = populations
    state["flora_populations"] = flora
    state["seed_bank"] = seeds
    state["fauna_growth_remainder"] = growth_remainders
    state["fauna_mortality_remainder"] = mortality_remainders

func _consume_flora(flora: Dictionary, amount: int) -> void:
    var remaining := maxi(amount, 0)
    var species_keys: Array = flora.keys()
    species_keys.sort()
    for species in species_keys:
        if remaining <= 0:
            break
        var available := maxi(int(flora[species]), 0)
        var consumed := mini(available, remaining)
        flora[species] = available - consumed
        remaining -= consumed

func _remove_dormant_records(region_key: String, species_id: StringName, amount: int) -> void:
    var remaining := maxi(amount, 0)
    var population_key := "%s|%s" % [region_key, species_id]
    var population_ids: Dictionary = _dormant_population_ids.get(population_key, {})
    var entity_ids: Array = population_ids.keys()
    entity_ids.sort()
    for entity_id in entity_ids:
        if remaining <= 0:
            break
        if not _dormant_entities.has(String(entity_id)):
            continue
        _dormant_entities.erase(String(entity_id))
        _unindex_dormant_entity(StringName(entity_id), region_key, String(species_id))
        remaining -= 1

## Cap dictionary iteration itself, not just the resulting work list. This
## protects each fixed simulation step from unexpectedly large imported maps.
## Sorting the bounded selection gives stable processing order for that selection.
func _bounded_species_keys(primary: Dictionary, secondary: Dictionary = {}) -> Array[String]:
    var keys: Array[String] = []
    for species_value in primary:
        if keys.size() >= MAX_SIMULATED_SPECIES_PER_REGION:
            break
        var species := String(species_value)
        if not keys.has(species):
            keys.append(species)
    if keys.size() < MAX_SIMULATED_SPECIES_PER_REGION:
        for species_value in secondary:
            if keys.size() >= MAX_SIMULATED_SPECIES_PER_REGION:
                break
            var species := String(species_value)
            if not keys.has(species):
                keys.append(species)
    keys.sort()
    return keys

func _advance_flora(state: Dictionary, moisture: float, sunlight: float) -> void:
    var flora: Dictionary = state.get("flora_populations", {})
    var seeds: Dictionary = state.get("seed_bank", {})
    var remainders: Dictionary = state.get("flora_growth_remainder", {})
    var temperature_suitability := clampf(1.0 - absf(float(state.get("temperature", 20.0)) - 22.0) / 30.0, 0.0, 1.0)
    var suitability := clampf(moisture * 0.55 + sunlight * 0.25 + temperature_suitability * 0.20, 0.0, 1.0)
    var nutrient_reserve := maxf(float(state.get("nutrient_reserve", 0.0)), 0.0)
    var nutrient_growth_scale := 1.0 + 0.25 * clampf(nutrient_reserve / 5.0, 0.0, 1.0)
    var carrying_capacity := maxf(5.0, float(state.get("biomass", 0.0)) * 80.0)
    var species_keys := _bounded_species_keys(flora, seeds)
    for species in species_keys:
        var count := clampi(int(flora.get(species, 0)), 0, MAX_REGIONAL_POPULATION_PER_SPECIES)
        var seed_count := clampf(float(seeds.get(species, 0.0)), 0.0, 1000000.0)
        var remainder := float(remainders.get(species, 0.0))
        var seed_production := float(count) * 0.0015 * suitability
        seed_count = minf(seed_count, 1000000.0)
        _record_seed_bank_addition(state, seeds, String(species), seed_production)
        seed_count = float(seeds.get(species, seed_count))
        if count == 0 and seed_count >= 1.0 and suitability >= 0.25:
            count = 1
            seed_count -= 1.0
            _record_ledger_flux(state, "seed_bank_germination", 1.0)
        elif count > 0:
            var growth_rate := 0.025 * suitability * nutrient_growth_scale * (1.0 - float(count) / carrying_capacity)
            remainder += float(count) * growth_rate
            var available_capacity := maxi(MAX_REGIONAL_POPULATION_PER_SPECIES - count, 0)
            var potential_growth := mini(maxi(floori(remainder), 0), available_capacity)
            var nutrient_supported_growth := floori(nutrient_reserve / FLORA_BIRTH_NUTRIENT_COST)
            var whole_growth := mini(potential_growth, nutrient_supported_growth)
            count += whole_growth
            remainder = clampf(remainder - float(whole_growth), 0.0, 0.99)
            var flora_nutrient_cost := float(whole_growth) * FLORA_BIRTH_NUTRIENT_COST
            nutrient_reserve = maxf(nutrient_reserve - flora_nutrient_cost, 0.0)
            _record_ledger_flux(state, "nutrient_consumption", flora_nutrient_cost)
            if suitability < 0.08:
                remainder -= 0.01
                if remainder <= -1.0 and count > 0:
                    count -= 1
                    remainder += 1.0
                    _record_detritus_addition(state, 0.02)
        flora[species] = count
        seeds[species] = clampf(seed_count, 0.0, 1000000.0)
        remainders[species] = clampf(remainder, -0.99, 0.99)
    state["flora_populations"] = flora
    state["seed_bank"] = seeds
    state["flora_growth_remainder"] = remainders
    state["nutrient_reserve"] = nutrient_reserve

func get_metrics() -> Dictionary:
    var debt := 0.0
    var discarded_debt := 0.0
    var updates := 0
    var fungal_population_total := 0
    var detritivore_population_total := 0
    var gene_pool_sample_total := 0
    var fungal_spore_total := 0.0
    var seed_bank_total := 0.0
    var fungal_biomass_total := 0.0
    var detritus_total := 0.0
    var nutrient_total := 0.0
    var soil_microbe_biomass_total := 0.0
    var decomposer_respiration_total := 0.0
    var detritivore_respiration_total := 0.0
    var nutrient_overflow_total := 0.0
    var fungal_spore_decay_total := 0.0
    var fungal_spore_overflow_total := 0.0
    var fungal_spore_germination_total := 0.0
    var detritus_overflow_total := 0.0
    var seed_bank_overflow_total := 0.0
    var seed_bank_germination_total := 0.0
    var nectar_overflow_total := 0.0
    var nectar_decay_total := 0.0
    var nectar_consumption_total := 0.0
    var nutrient_consumption_total := 0.0
    var detritus_consumption_total := 0.0
    var soil_water_total := 0.0
    var surface_water_total := 0.0
    var groundwater_total := 0.0
    var hydrology_storage_total := 0.0
    var hydrology_precipitation_total := 0.0
    var hydrology_runoff_total := 0.0
    var hydrology_evapotranspiration_total := 0.0
    var hydrology_infiltration_total := 0.0
    var hydrology_surface_infiltration_total := 0.0
    var hydrology_percolation_total := 0.0
    var hydrology_baseflow_total := 0.0
    var hydrology_groundwater_overflow_total := 0.0
    var surface_ice_total := 0.0
    var hydrology_freezing_total := 0.0
    var hydrology_melting_total := 0.0
    var hydrology_ice_sublimation_total := 0.0
    var hydrology_surface_water_added_total := 0.0
    var hydrology_surface_water_removed_total := 0.0
    var hydrology_surface_water_overflow_total := 0.0
    var hydrology_snowfall_total := 0.0
    var hydrology_snow_overflow_total := 0.0
    var hydrology_routed_total := 0.0
    var hydrology_routed_in_total := 0.0
    var hydrology_exported_total := 0.0
    var granular_sediment_total := 0.0
    var granular_regions := 0
    var granular_transferred_out_total := 0.0
    var granular_transferred_in_total := 0.0
    var granular_added_total := 0.0
    var granular_consumed_total := 0.0
    var granular_overflow_total := 0.0
    for state_value in _regions.values():
        var state: Dictionary = state_value
        debt += float(state.get("time_debt", 0.0))
        discarded_debt += float(state.get("time_debt_discarded", 0.0))
        updates += int(state.get("update_count", 0))
        var sediment_mass := maxf(float(state.get("sediment_mass_kg_m2", 0.0)), 0.0)
        granular_sediment_total += sediment_mass
        if sediment_mass > 0.0:
            granular_regions += 1
        granular_transferred_out_total += float(state.get("sediment_transferred_out_kg_m2", 0.0))
        granular_transferred_in_total += float(state.get("sediment_transferred_in_kg_m2", 0.0))
        granular_added_total += float(state.get("sediment_added_kg_m2", 0.0))
        granular_consumed_total += float(state.get("sediment_consumed_kg_m2", 0.0))
        granular_overflow_total += float(state.get("sediment_add_overflow_kg_m2", 0.0))
        fungal_population_total += _population_total(state.get("fungal_populations", {}))
        detritivore_population_total += int(state.get("populations", {}).get("detritivore", 0))
        for gene_pool in state.get("gene_pools", {}).values():
            gene_pool_sample_total += int(gene_pool.get("sample_count", 0))
        for amount in state.get("fungal_spore_bank", {}).values():
            fungal_spore_total += float(amount)
        for amount in state.get("seed_bank", {}).values():
            seed_bank_total += float(amount)
        for amount in state.get("fungal_biomass", {}).values():
            fungal_biomass_total += float(amount)
        detritus_total += float(state.get("detritus", 0.0))
        nutrient_total += float(state.get("nutrient_reserve", 0.0))
        soil_microbe_biomass_total += float(state.get("soil_microbe_biomass", 0.0))
        decomposer_respiration_total += float(state.get("decomposer_respiration", 0.0))
        detritivore_respiration_total += float(state.get("detritivore_respiration", 0.0))
        nutrient_overflow_total += float(state.get("nutrient_overflow", 0.0))
        fungal_spore_decay_total += float(state.get("fungal_spore_decay", 0.0))
        fungal_spore_overflow_total += float(state.get("fungal_spore_overflow", 0.0))
        fungal_spore_germination_total += float(state.get("fungal_spore_germination", 0.0))
        detritus_overflow_total += float(state.get("detritus_overflow", 0.0))
        seed_bank_overflow_total += float(state.get("seed_bank_overflow", 0.0))
        seed_bank_germination_total += float(state.get("seed_bank_germination", 0.0))
        nectar_overflow_total += float(state.get("nectar_overflow", 0.0))
        nectar_decay_total += float(state.get("nectar_decay", 0.0))
        nectar_consumption_total += float(state.get("nectar_consumption", 0.0))
        nutrient_consumption_total += float(state.get("nutrient_consumption", 0.0))
        detritus_consumption_total += float(state.get("detritus_consumption", 0.0))
        soil_water_total += float(state.get("water_storage_mm", 0.0))
        surface_water_total += float(state.get("surface_water_mm", 0.0))
        surface_ice_total += float(state.get("surface_ice_mm", 0.0))
        hydrology_freezing_total += float(state.get("hydrology_freezing_mm", 0.0))
        hydrology_melting_total += float(state.get("hydrology_melting_mm", 0.0))
        hydrology_ice_sublimation_total += float(state.get("hydrology_ice_sublimation_mm", 0.0))
        hydrology_surface_water_added_total += float(state.get("hydrology_surface_water_added_mm", 0.0))
        hydrology_surface_water_removed_total += float(state.get("hydrology_surface_water_removed_mm", 0.0))
        hydrology_surface_water_overflow_total += float(state.get("hydrology_surface_water_overflow_mm", 0.0))
        hydrology_snowfall_total += float(state.get("hydrology_snowfall_mm", 0.0))
        hydrology_snow_overflow_total += float(state.get("hydrology_snow_overflow_mm", 0.0))
        groundwater_total += float(state.get("groundwater_storage_mm", 0.0))
        hydrology_storage_total += float(state.get("water_storage_mm", 0.0)) + float(state.get("surface_water_mm", 0.0)) + float(state.get("surface_ice_mm", 0.0)) + float(state.get("groundwater_storage_mm", 0.0))
        hydrology_precipitation_total += float(state.get("hydrology_precipitation_mm", 0.0))
        hydrology_runoff_total += float(state.get("hydrology_runoff_mm", 0.0))
        hydrology_evapotranspiration_total += float(state.get("hydrology_evapotranspiration_mm", 0.0))
        hydrology_infiltration_total += float(state.get("hydrology_infiltration_mm", 0.0))
        hydrology_surface_infiltration_total += float(state.get("hydrology_surface_infiltration_mm", 0.0))
        hydrology_percolation_total += float(state.get("hydrology_percolation_mm", 0.0))
        hydrology_baseflow_total += float(state.get("hydrology_baseflow_mm", 0.0))
        hydrology_groundwater_overflow_total += float(state.get("hydrology_groundwater_overflow_mm", 0.0))
        hydrology_routed_total += float(state.get("hydrology_routed_mm", 0.0))
        hydrology_routed_in_total += float(state.get("hydrology_routed_in_mm", 0.0))
        hydrology_exported_total += float(state.get("hydrology_exported_mm", 0.0))
    return {
        "region_count": _regions.size(),
        "granular_sediment_kg_m2_sum": granular_sediment_total,
        "granular_sediment_region_count": granular_regions,
        "granular_sediment_transferred_out_kg_m2": granular_transferred_out_total,
        "granular_sediment_transferred_in_kg_m2": granular_transferred_in_total,
        "granular_sediment_added_kg_m2": granular_added_total,
        "granular_sediment_consumed_kg_m2": granular_consumed_total,
        "granular_sediment_add_overflow_kg_m2": granular_overflow_total,
        "population_records": get_total_population(),
        "flora_population_records": get_total_flora_population(),
        "fungal_population_records": fungal_population_total,
        "detritivore_population_records": detritivore_population_total,
        "tracked_genome_samples": gene_pool_sample_total,
        "fungal_spore_reserve": fungal_spore_total,
        "seed_bank_reserve": seed_bank_total,
        "fungal_biomass": fungal_biomass_total,
        "detritus_reserve": detritus_total,
        "nutrient_reserve": nutrient_total,
        "soil_microbe_biomass": soil_microbe_biomass_total,
        "decomposer_respiration_total": decomposer_respiration_total,
        "detritivore_respiration_total": detritivore_respiration_total,
        "nutrient_overflow_total": nutrient_overflow_total,
        "fungal_spore_decay_total": fungal_spore_decay_total,
        "fungal_spore_overflow_total": fungal_spore_overflow_total,
        "fungal_spore_germination_total": fungal_spore_germination_total,
        "detritus_overflow_total": detritus_overflow_total,
        "seed_bank_overflow_total": seed_bank_overflow_total,
        "seed_bank_germination_total": seed_bank_germination_total,
        "nectar_overflow_total": nectar_overflow_total,
        "nectar_decay_total": nectar_decay_total,
        "nectar_consumption_total": nectar_consumption_total,
        "nutrient_consumption_total": nutrient_consumption_total,
        "detritus_consumption_total": detritus_consumption_total,
        "soil_water_storage_mm": soil_water_total,
        "surface_water_storage_mm": surface_water_total,
        "surface_ice_storage_mm": surface_ice_total,
        "hydrology_freezing_mm": hydrology_freezing_total,
        "hydrology_melting_mm": hydrology_melting_total,
        "hydrology_ice_sublimation_mm": hydrology_ice_sublimation_total,
        "hydrology_surface_water_added_mm": hydrology_surface_water_added_total,
        "hydrology_surface_water_removed_mm": hydrology_surface_water_removed_total,
        "hydrology_surface_water_overflow_mm": hydrology_surface_water_overflow_total,
        "hydrology_snowfall_mm": hydrology_snowfall_total,
        "hydrology_snow_overflow_mm": hydrology_snow_overflow_total,
        "groundwater_storage_mm": groundwater_total,
        "hydrology_storage_total_mm": hydrology_storage_total,
        "hydrology_net_routed_mm": hydrology_routed_in_total - hydrology_routed_total,
        "hydrology_precipitation_mm": hydrology_precipitation_total,
        "hydrology_infiltration_mm": hydrology_infiltration_total,
        "hydrology_surface_infiltration_mm": hydrology_surface_infiltration_total,
        "hydrology_percolation_mm": hydrology_percolation_total,
        "hydrology_baseflow_mm": hydrology_baseflow_total,
        "hydrology_runoff_mm": hydrology_runoff_total,
        "hydrology_evapotranspiration_mm": hydrology_evapotranspiration_total,
        "hydrology_groundwater_overflow_mm": hydrology_groundwater_overflow_total,
        "hydrology_routed_mm": hydrology_routed_total,
        "hydrology_routed_in_mm": hydrology_routed_in_total,
        "hydrology_exported_mm": hydrology_exported_total,
        "dormant_entity_records": _dormant_entities.size(),
        "dormant_spatial_index_records": _dormant_spatial_index.size() if _dormant_spatial_index != null else 0,
        "dormant_population_count_keys": _dormant_population_counts.size(),
        "dormant_population_id_buckets": _dormant_population_ids.size(),
        "region_spatial_index_records": _region_spatial_index.size() if _region_spatial_index != null else 0,
        "dormant_identity_capacity": max_dormant_entity_records,
        "dormant_identity_utilization": float(_dormant_entities.size()) / float(maxi(max_dormant_entity_records, 1)),
        "anonymous_population_records": maxi(get_total_population() - _dormant_entities.size(), 0),
        "pending_simulation_seconds": debt,
        "discarded_simulation_seconds": discarded_debt,
        "update_count": updates,
    }

func _new_region_state() -> Dictionary:
    return {
        "moisture": 0.5,
        "base_moisture": 0.5,
        "biome_id": &"unknown",
        "biomass": 1.0,
        "temperature": 20.0,
        "temperature_baseline": 20.0,
        "surface_material": &"dry_soil",
        "granular_profile_id": &"fine_sand",
        "sediment_mass_kg_m2": 0.0,
        "sediment_moisture": 0.0,
        "sediment_compaction": 0.0,
        "sediment_transferred_out_kg_m2": 0.0,
        "sediment_transferred_in_kg_m2": 0.0,
        "sediment_added_kg_m2": 0.0,
        "sediment_consumed_kg_m2": 0.0,
        "sediment_add_overflow_kg_m2": 0.0,
        "soil_porosity": 0.48,
        "runoff_slope_proxy": 0.2,
        "water_storage_mm": 88.2,
        "surface_water_mm": 0.0,
        "surface_ice_mm": 0.0,
        "elevation_baseline": 0.0,
        "drainage_target": "",
        "terrain_generation_version": 0,
        "terrain_sampled": false,
        "groundwater_storage_mm": 40.0,
        "hydrology_precipitation_mm": 0.0,
        "hydrology_infiltration_mm": 0.0,
        "hydrology_surface_infiltration_mm": 0.0,
        "hydrology_percolation_mm": 0.0,
        "hydrology_baseflow_mm": 0.0,
        "hydrology_runoff_mm": 0.0,
        "hydrology_evapotranspiration_mm": 0.0,
        "hydrology_groundwater_overflow_mm": 0.0,
        "hydrology_freezing_mm": 0.0,
        "hydrology_melting_mm": 0.0,
        "hydrology_ice_sublimation_mm": 0.0,
        "hydrology_surface_water_added_mm": 0.0,
        "hydrology_surface_water_removed_mm": 0.0,
        "hydrology_surface_water_overflow_mm": 0.0,
        "hydrology_snowfall_mm": 0.0,
        "hydrology_snow_overflow_mm": 0.0,
        "hydrology_routed_mm": 0.0,
        "hydrology_routed_in_mm": 0.0,
        "hydrology_exported_mm": 0.0,
        "simulated_seconds": 0.0,
        "time_debt": 0.0,
        "time_debt_discarded": 0.0,
        "update_count": 0,
        "last_simulation_clock": _simulation_clock,
        "populations": {},
        "flora_populations": {},
        "seed_bank": {},
        "flora_growth_remainder": {},
        "fauna_growth_remainder": {},
        "fauna_mortality_remainder": {},
        "gene_pools": {},
        "grazing_debt": 0.0,
        "predation_debt": 0.0,
        "nectar_reserve": 0.0,
        "fungal_populations": {},
        "fungal_spore_bank": {},
        "fungal_growth_remainder": {},
        "fungal_biomass": {},
        "detritus": 0.0,
        "nutrient_reserve": 0.0,
        "soil_microbe_biomass": 0.15,
        "decomposer_respiration": 0.0,
        "detritivore_respiration": 0.0,
        "nutrient_overflow": 0.0,
        "fungal_spore_decay": 0.0,
        "fungal_spore_overflow": 0.0,
        "fungal_spore_germination": 0.0,
        "detritus_overflow": 0.0,
        "seed_bank_overflow": 0.0,
        "seed_bank_germination": 0.0,
        "nectar_overflow": 0.0,
        "nectar_decay": 0.0,
        "nectar_consumption": 0.0,
        "nutrient_consumption": 0.0,
        "detritus_consumption": 0.0,
    }

func _record_detritus_addition(state: Dictionary, amount: float) -> void:
    if not is_finite(amount) or amount <= 0.0:
        return
    var current := clampf(float(state.get("detritus", 0.0)), 0.0, 1000000.0)
    var accepted := minf(amount, 1000000.0 - current)
    state["detritus"] = current + accepted
    _record_ledger_flux(state, "detritus_overflow", amount - accepted)

func _finite_or_default(value: Variant, fallback: float) -> float:
    var parsed := float(value)
    return parsed if is_finite(parsed) else fallback

func _record_seed_bank_addition(state: Dictionary, seeds: Dictionary, species_key: String, amount: float) -> void:
    if species_key.is_empty() or not is_finite(amount) or amount <= 0.0:
        return
    var current := clampf(float(seeds.get(species_key, 0.0)), 0.0, 1000000.0)
    var accepted := minf(amount, 1000000.0 - current)
    seeds[species_key] = current + accepted
    _record_ledger_flux(state, "seed_bank_overflow", amount - accepted)

func _record_ledger_flux(state: Dictionary, field: String, amount: float) -> void:
    if not is_finite(amount) or amount <= 0.0:
        return
    state[field] = clampf(float(state.get(field, 0.0)) + amount, 0.0, 1.0e12)

## Nutrient capacity is a hard stock limit. Excess mineral return is recorded
## as an explicit exported/lost flux rather than silently disappearing.
func _record_nutrient_addition(state: Dictionary, amount: float) -> void:
    if not is_finite(amount) or amount <= 0.0:
        return
    var current := clampf(float(state.get("nutrient_reserve", 0.0)), 0.0, 1000000.0)
    var accepted := minf(amount, 1000000.0 - current)
    state["nutrient_reserve"] = current + accepted
    _record_ledger_flux(state, "nutrient_overflow", amount - accepted)

func _population_total(populations: Dictionary) -> int:
    var total := 0
    for count in populations.values():
        total += maxi(int(count), 0)
    return total

func _normalize_position(position: Vector3) -> Vector3:
    var normalized := position
    if world_half_extent > 0.0:
        var span := world_half_extent * 2.0
        normalized.x = fposmod(position.x + world_half_extent, span) - world_half_extent
        normalized.z = fposmod(position.z + world_half_extent, span) - world_half_extent
    return normalized
