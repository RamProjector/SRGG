class_name SeedriftRegionSimulation
extends Node
## Compact, persistent simulation state for regions without active scene entities.
## This layer owns ecological aggregates, not creature nodes or visual assets.

const SAVE_SCHEMA := 1
const DEFAULT_REGION_SIZE := 8.0
const DEFAULT_FIXED_STEP := 1.0
const MAX_STEPS_PER_ADVANCE := 8

@export var region_size := DEFAULT_REGION_SIZE
@export var world_half_extent := 18.0
@export var fixed_step_seconds := DEFAULT_FIXED_STEP
@export_range(1, 64, 1) var max_regions_per_frame := 1

var _regions: Dictionary = {}
var _region_order: Array[String] = []
var _round_robin_cursor := 0
var _simulation_clock := 0.0
var _next_entity_serial := 1
var _dormant_entities: Dictionary = {}

func _process(delta: float) -> void:
    advance_regions_budgeted(delta, max_regions_per_frame)

func region_key_for_position(position: Vector3) -> String:
    var normalized := _normalize_position(position)
    var x := floori(normalized.x / maxf(region_size, 1.0))
    var z := floori(normalized.z / maxf(region_size, 1.0))
    return "%d:%d" % [x, z]

func ensure_region(region_key: String) -> Dictionary:
    if region_key.is_empty():
        return {}
    if not _regions.has(region_key):
        var state := _new_region_state()
        state["last_simulation_clock"] = _simulation_clock
        _regions[region_key] = state
        _region_order.append(region_key)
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
    populations[String(species_id)] = maxi(count, 0)
    state["populations"] = populations
    _regions[region_key] = state
    return true

func adjust_population(region_key: String, species_id: StringName, delta: int) -> int:
    if region_key.is_empty() or species_id == &"":
        return 0
    var state := ensure_region(region_key)
    var populations: Dictionary = state["populations"]
    var key := String(species_id)
    var next_count := maxi(int(populations.get(key, 0)) + delta, 0)
    populations[key] = next_count
    state["populations"] = populations
    _regions[region_key] = state
    return next_count

func get_population(region_key: String, species_id: StringName) -> int:
    var state: Dictionary = _regions.get(region_key, {})
    if state.is_empty():
        return 0
    return int(state.get("populations", {}).get(String(species_id), 0))

func set_environment(region_key: String, moisture: float, biomass: float, temperature: float) -> void:
    var state := ensure_region(region_key)
    if state.is_empty():
        return
    state["moisture"] = clampf(moisture, 0.0, 1.0)
    state["biomass"] = maxf(biomass, 0.0)
    state["temperature"] = temperature
    _regions[region_key] = state

## Advances only the requested region and caps catch-up work to a fixed number
## of steps. Remaining elapsed time stays as debt for a later call.
func advance_region(region_key: String, elapsed_seconds: float, target_moisture: float = 0.5, sunlight: float = 0.5) -> Dictionary:
    var state := ensure_region(region_key)
    if state.is_empty():
        return {}
    state["time_debt"] = maxf(float(state.get("time_debt", 0.0)) + maxf(elapsed_seconds, 0.0), 0.0)
    var step := maxf(fixed_step_seconds, 0.05)
    var steps := mini(floori(float(state["time_debt"]) / step), MAX_STEPS_PER_ADVANCE)
    var moisture_target := clampf(target_moisture, 0.0, 1.0)
    var light := clampf(sunlight, 0.0, 1.0)
    for _i in range(steps):
        var moisture := float(state["moisture"])
        var biomass := float(state["biomass"])
        var population_total := _population_total(state["populations"])
        moisture = move_toward(moisture, moisture_target, 0.025)
        var growth := moisture * light * 0.012
        var consumption := minf(biomass, float(population_total) * 0.0008)
        biomass = maxf(biomass + growth - consumption, 0.0)
        state["moisture"] = moisture
        state["biomass"] = biomass
        state["simulated_seconds"] = float(state["simulated_seconds"]) + step
        state["update_count"] = int(state["update_count"]) + 1
        state["time_debt"] = maxf(float(state["time_debt"]) - step, 0.0)
    _regions[region_key] = state
    return {
        "steps": steps,
        "remaining_debt": float(state["time_debt"]),
        "state": state.duplicate(true),
    }


## Advances at most region_budget dormant regions per call using round-robin
## scheduling. Each selected region catches up from its own last simulated time.
func advance_regions_budgeted(elapsed_seconds: float, region_budget: int = 1) -> int:
    _simulation_clock += maxf(elapsed_seconds, 0.0)
    if _region_order.is_empty() or region_budget <= 0:
        return 0
    var processed := mini(region_budget, _region_order.size())
    for _i in range(processed):
        if _round_robin_cursor >= _region_order.size():
            _round_robin_cursor = 0
        var region_key := _region_order[_round_robin_cursor]
        var state: Dictionary = _regions.get(region_key, {})
        var elapsed := maxf(_simulation_clock - float(state.get("last_simulation_clock", _simulation_clock)), 0.0)
        advance_region(region_key, elapsed)
        state = _regions.get(region_key, {})
        state["last_simulation_clock"] = _simulation_clock
        _regions[region_key] = state
        _round_robin_cursor = (_round_robin_cursor + 1) % _region_order.size()
    return processed

func allocate_entity_id(species_id: StringName) -> StringName:
    var safe_species := String(species_id).replace(" ", "_")
    var entity_id := "%s-%08d" % [safe_species, _next_entity_serial]
    _next_entity_serial += 1
    return StringName(entity_id)

func store_dormant_entity(entity_id: StringName, species_id: StringName, position: Vector3, state_data: Dictionary = {}) -> bool:
    if entity_id == &"" or species_id == &"" or _dormant_entities.has(String(entity_id)):
        return false
    var region_key := region_key_for_position(position)
    var record := {
        "entity_id": String(entity_id),
        "species_id": String(species_id),
        "region_key": region_key,
        "position": _vector_to_data(position),
        "state": state_data.duplicate(true),
    }
    _dormant_entities[String(entity_id)] = record
    adjust_population(region_key, species_id, 1)
    return true

func claim_dormant_entity(region_key: String, species_id: StringName) -> Dictionary:
    var entity_ids: Array = _dormant_entities.keys()
    entity_ids.sort()
    for entity_id in entity_ids:
        var record: Dictionary = _dormant_entities[entity_id]
        if String(record.get("region_key", "")) != region_key or StringName(record.get("species_id", "")) != species_id:
            continue
        _dormant_entities.erase(entity_id)
        adjust_population(region_key, species_id, -1)
        var claimed := record.duplicate(true)
        claimed["position"] = _vector_from_data(record.get("position", {}))
        return claimed
    return {}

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
    return result

func _vector_to_data(value: Vector3) -> Dictionary:
    return {"x": value.x, "y": value.y, "z": value.z}

func _vector_from_data(value: Variant) -> Vector3:
    if typeof(value) == TYPE_DICTIONARY:
        return Vector3(float(value.get("x", 0.0)), float(value.get("y", 0.0)), float(value.get("z", 0.0)))
    if typeof(value) == TYPE_ARRAY and value.size() >= 3:
        return Vector3(float(value[0]), float(value[1]), float(value[2]))
    return Vector3.ZERO

func snapshot() -> Dictionary:
    return {
        "schema": SAVE_SCHEMA,
        "region_size": region_size,
        "world_half_extent": world_half_extent,
        "simulation_clock": _simulation_clock,
        "round_robin_cursor": _round_robin_cursor,
        "next_entity_serial": _next_entity_serial,
        "dormant_entities": _dormant_entities.duplicate(true),
        "regions": _regions.duplicate(true),
    }

func restore(snapshot_data: Dictionary) -> bool:
    if int(snapshot_data.get("schema", 0)) != SAVE_SCHEMA:
        return false
    var source: Variant = snapshot_data.get("regions", {})
    if typeof(source) != TYPE_DICTIONARY:
        return false
    var restored: Dictionary = {}
    for key in source:
        if typeof(key) != TYPE_STRING or typeof(source[key]) != TYPE_DICTIONARY:
            return false
        var incoming: Dictionary = source[key]
        var populations: Variant = incoming.get("populations", {})
        if typeof(populations) != TYPE_DICTIONARY:
            return false
        var normalized := _new_region_state()
        normalized["moisture"] = clampf(float(incoming.get("moisture", 0.5)), 0.0, 1.0)
        normalized["biomass"] = maxf(float(incoming.get("biomass", 1.0)), 0.0)
        normalized["temperature"] = float(incoming.get("temperature", 20.0))
        normalized["simulated_seconds"] = maxf(float(incoming.get("simulated_seconds", 0.0)), 0.0)
        normalized["time_debt"] = maxf(float(incoming.get("time_debt", 0.0)), 0.0)
        normalized["update_count"] = maxi(int(incoming.get("update_count", 0)), 0)
        normalized["last_simulation_clock"] = maxf(float(incoming.get("last_simulation_clock", 0.0)), 0.0)
        var safe_populations := {}
        for species in populations:
            if typeof(species) != TYPE_STRING:
                return false
            safe_populations[species] = maxi(int(populations[species]), 0)
        normalized["populations"] = safe_populations
        restored[key] = normalized
    _regions = restored
    _region_order.clear()
    for key in _regions.keys():
        _region_order.append(String(key))
    var dormant_source: Variant = snapshot_data.get("dormant_entities", {})
    if typeof(dormant_source) != TYPE_DICTIONARY:
        return false
    var restored_dormant: Dictionary = {}
    for entity_id in dormant_source:
        if typeof(entity_id) != TYPE_STRING or typeof(dormant_source[entity_id]) != TYPE_DICTIONARY:
            return false
        var record: Dictionary = dormant_source[entity_id]
        var state_data: Variant = record.get("state", {})
        if typeof(state_data) != TYPE_DICTIONARY:
            return false
        restored_dormant[entity_id] = {
            "entity_id": entity_id,
            "species_id": String(record.get("species_id", "")),
            "region_key": String(record.get("region_key", "")),
            "position": _vector_to_data(_vector_from_data(record.get("position", {}))),
            "state": state_data.duplicate(true),
        }
    _dormant_entities = restored_dormant
    _next_entity_serial = maxi(int(snapshot_data.get("next_entity_serial", 1)), 1)
    _simulation_clock = maxf(float(snapshot_data.get("simulation_clock", 0.0)), 0.0)
    _round_robin_cursor = posmod(int(snapshot_data.get("round_robin_cursor", 0)), maxi(_region_order.size(), 1))
    region_size = maxf(float(snapshot_data.get("region_size", DEFAULT_REGION_SIZE)), 1.0)
    world_half_extent = maxf(float(snapshot_data.get("world_half_extent", 18.0)), 0.0)
    return true

func clear() -> void:
    _regions.clear()
    _region_order.clear()
    _round_robin_cursor = 0
    _simulation_clock = 0.0
    _next_entity_serial = 1
    _dormant_entities.clear()

func get_region_count() -> int:
    return _regions.size()

func get_total_population() -> int:
    var total := 0
    for state in _regions.values():
        total += _population_total(state.get("populations", {}))
    return total

func get_metrics() -> Dictionary:
    var debt := 0.0
    var updates := 0
    for state in _regions.values():
        debt += float(state.get("time_debt", 0.0))
        updates += int(state.get("update_count", 0))
    return {
        "region_count": _regions.size(),
        "population_records": get_total_population(),
        "dormant_entity_records": _dormant_entities.size(),
        "pending_simulation_seconds": debt,
        "update_count": updates,
    }

func _new_region_state() -> Dictionary:
    return {
        "moisture": 0.5,
        "biomass": 1.0,
        "temperature": 20.0,
        "simulated_seconds": 0.0,
        "time_debt": 0.0,
        "update_count": 0,
        "last_simulation_clock": _simulation_clock,
        "populations": {},
    }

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
