extends Node
## Small session-level state service. Persistent save systems will be added later.

signal camera_mode_changed(mode: StringName)

var camera_mode: StringName = &"first_person"
var discovered_species: Dictionary = {}
var resonance_map_crafted := false
var map_coverage := 0.0
var _map_traversal_accumulator := 0.0
var current_biome: StringName = &"bloomfields"
var biome_blend := 0.0

func get_expedition_objective() -> String:
    if discovered_species.is_empty():
        return "Scan the Bloomfields grazer"
    return "Collect a biological sample"

func set_camera_mode(mode: StringName) -> void:
    if mode == camera_mode:
        return
    camera_mode = mode
    camera_mode_changed.emit(mode)

func record_discovery(species_id: StringName) -> void:
    discovered_species[String(species_id)] = true

func craft_resonance_map() -> bool:
    if resonance_map_crafted:
        return false
    resonance_map_crafted = true
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", "Resonance Map crafted  •  traverse the field to chart it")
    return true

func record_traversal(distance: float) -> void:
    if not resonance_map_crafted or distance <= 0.0:
        return
    _map_traversal_accumulator += distance
    while _map_traversal_accumulator >= 1.0:
        _map_traversal_accumulator -= 1.0
        map_coverage = min(map_coverage + 0.5, 100.0)

func get_map_snapshot() -> Dictionary:
    return {"crafted": resonance_map_crafted, "coverage": map_coverage}

func restore_map(snapshot: Dictionary) -> void:
    resonance_map_crafted = bool(snapshot.get("crafted", false))
    map_coverage = clamp(float(snapshot.get("coverage", 0.0)), 0.0, 100.0)

func set_biome(name: StringName, blend: float) -> void:
    current_biome = name
    biome_blend = clamp(blend, 0.0, 1.0)
