class_name SeedriftSpliceManager
extends Node

signal changed(unlocked: Array[StringName], equipped: Array[StringName])
var unlocked: Array[StringName] = []
var equipped: Array[StringName] = []
var capacity := 3
var definitions := {
    &"glide_weave": {"display_name": "Glide Weave", "cost": 2, "source": &"bloomfields_grazer", "effect": "hold jump in air to slow fall"},
    &"spore_filter": {"display_name": "Spore Filter", "cost": 1, "source": &"low_cyan_fungus", "effect": "reduces fog exposure"},
    &"lumen_sense": {"display_name": "Lumen Sense", "cost": 1, "source": &"lumen_moth", "effect": "scans complete 30% faster"},
    &"resonance_map": {"display_name": "Resonance Map", "cost": 2, "source": &"resonant_signal_shard", "effect": "reveals relay signals at long range"},
}

func process_sample(item_id: StringName) -> StringName:
    if item_id == &"organic_unit" and not unlocked.has(&"glide_weave"):
        unlocked.append(&"glide_weave")
        _notify("New splice processed: Glide Weave")
        changed.emit(unlocked, equipped)
        return &"glide_weave"
    if item_id == &"spore_cluster" and not unlocked.has(&"spore_filter"):
        unlocked.append(&"spore_filter")
        _notify("New splice processed: Spore Filter")
        changed.emit(unlocked, equipped)
        return &"spore_filter"
    if item_id == &"signal_shard" and not unlocked.has(&"resonance_map"):
        unlocked.append(&"resonance_map")
        _notify("New splice processed: Resonance Map")
        changed.emit(unlocked, equipped)
        return &"resonance_map"
    if item_id == &"lumen_dust" and not unlocked.has(&"lumen_sense"):
        unlocked.append(&"lumen_sense")
        _notify("New splice processed: Lumen Sense")
        changed.emit(unlocked, equipped)
        return &"lumen_sense"
    return &"none"

func equip(splice_id: StringName) -> bool:
    if not unlocked.has(splice_id) or equipped.has(splice_id):
        return false
    var cost := int(definitions.get(splice_id, {}).get("cost", 99))
    if get_equipped_capacity() + cost > capacity:
        _notify("Not enough Weave capacity", &"warning")
        return false
    equipped.append(splice_id)
    changed.emit(unlocked, equipped)
    _notify("Equipped %s" % definitions[splice_id]["display_name"])
    return true

func unequip(splice_id: StringName) -> void:
    equipped.erase(splice_id)
    changed.emit(unlocked, equipped)

func has_equipped(splice_id: StringName) -> bool:
    return equipped.has(splice_id)

func get_equipped_capacity() -> int:
    var result := 0
    for splice_id in equipped:
        result += int(definitions.get(splice_id, {}).get("cost", 0))
    return result

func get_snapshot() -> Dictionary:
    return {"unlocked": unlocked, "equipped": equipped, "capacity": capacity}

func restore(snapshot: Dictionary) -> void:
    unlocked.assign(snapshot.get("unlocked", []))
    equipped.assign(snapshot.get("equipped", []))
    capacity = int(snapshot.get("capacity", capacity))
    changed.emit(unlocked, equipped)

func _notify(message: String, severity: StringName = &"info") -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", message, severity)
