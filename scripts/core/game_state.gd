extends Node
## Small session-level state service. Persistent save systems will be added later.

signal camera_mode_changed(mode: StringName)
signal expedition_progress_changed(stage: StringName, rank: int)

var camera_mode: StringName = &"first_person"
var discovered_species: Dictionary = {}
var resonance_map_crafted := false
var map_coverage := 0.0
var _map_traversal_accumulator := 0.0
var current_biome: StringName = &"bloomfields"
var biome_blend := 0.0
var discovered_biomes: Dictionary = {}
var expedition_stage: StringName = &"first_contact"
var expedition_rank := 1
var total_traversal_distance := 0.0

func get_expedition_objective() -> String:
    if expedition_stage == &"first_contact" or discovered_species.is_empty():
        return "Scan the Bloomfields grazer"
    if expedition_stage == &"sample_return":
        return "Collect a biological sample and return to the field beacon"
    if expedition_stage == &"map_crafting":
        return "Find two resonance shards and craft the Resonance Map"
    if expedition_stage == &"planetary_survey":
        return "Traverse the planet and chart three blended biomes"
    return "Continue the planetary survey"

func set_camera_mode(mode: StringName) -> void:
    if mode == camera_mode:
        return
    camera_mode = mode
    camera_mode_changed.emit(mode)

func record_discovery(species_id: StringName) -> void:
    discovered_species[String(species_id)] = true
    if expedition_stage == &"first_contact":
        expedition_stage = &"sample_return"
        expedition_progress_changed.emit(expedition_stage, expedition_rank)

func craft_resonance_map() -> bool:
    if resonance_map_crafted:
        return false
    resonance_map_crafted = true
    expedition_stage = &"planetary_survey"
    _update_expedition_rank()
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", "Resonance Map crafted  •  traverse the field to chart it")
    return true

func record_sample() -> void:
    if expedition_stage == &"sample_return":
        expedition_stage = &"map_crafting"
        expedition_progress_changed.emit(expedition_stage, expedition_rank)

func record_traversal(distance: float) -> void:
    if not resonance_map_crafted or distance <= 0.0:
        return
    _map_traversal_accumulator += distance
    total_traversal_distance += distance
    while _map_traversal_accumulator >= 1.0:
        _map_traversal_accumulator -= 1.0
        map_coverage = min(map_coverage + 0.5, 100.0)
    _update_expedition_rank()

func get_map_snapshot() -> Dictionary:
    return {
        "crafted": resonance_map_crafted,
        "coverage": map_coverage,
        "discovered_biomes": discovered_biomes.duplicate(),
        "stage": expedition_stage,
        "rank": expedition_rank,
        "distance": total_traversal_distance,
    }

func restore_map(snapshot: Dictionary) -> void:
    resonance_map_crafted = bool(snapshot.get("crafted", false))
    map_coverage = clamp(float(snapshot.get("coverage", 0.0)), 0.0, 100.0)
    discovered_biomes = snapshot.get("discovered_biomes", {}).duplicate()
    expedition_stage = StringName(snapshot.get("stage", expedition_stage))
    expedition_rank = max(int(snapshot.get("rank", expedition_rank)), 1)
    total_traversal_distance = max(float(snapshot.get("distance", total_traversal_distance)), 0.0)

func set_biome(name: StringName, blend: float) -> void:
    current_biome = name
    biome_blend = clamp(blend, 0.0, 1.0)
    if not discovered_biomes.has(String(name)):
        discovered_biomes[String(name)] = true
        _update_expedition_rank()

func get_expedition_status() -> Dictionary:
    return {
        "stage": expedition_stage,
        "rank": expedition_rank,
        "biomes": discovered_biomes.size(),
        "distance": total_traversal_distance,
        "coverage": map_coverage,
    }

func _update_expedition_rank() -> void:
    var next_rank := 1
    if discovered_species.size() >= 1:
        next_rank = 2
    if resonance_map_crafted:
        next_rank = 3
    if discovered_biomes.size() >= 3 and map_coverage >= 25.0:
        next_rank = 4
    if discovered_biomes.size() >= 6 and map_coverage >= 60.0:
        next_rank = 5
    if next_rank <= expedition_rank:
        return
    expedition_rank = next_rank
    expedition_progress_changed.emit(expedition_stage, expedition_rank)
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", "Expedition rank %d reached  •  %d biomes charted" % [expedition_rank, discovered_biomes.size()])
