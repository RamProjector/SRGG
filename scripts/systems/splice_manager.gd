class_name SeedriftSpliceManager
extends Node
## Splice (bio-ability) loadout. Equipped splices affect gameplay in player controller
## and expedition controller; unlocking happens when a matching sample is processed.

signal changed(unlocked: Array[StringName], equipped: Array[StringName])

@export var capacity := 3
var unlocked: Array[StringName] = []
var equipped: Array[StringName] = []
var definitions := {
    &"glide_weave": {"display_name": "Glide Weave", "cost": 2, "source": &"bloomfields_grazer", "effect": "hold jump in air to slow fall"},
    &"spore_filter": {"display_name": "Spore Filter", "cost": 1, "source": &"low_cyan_fungus", "effect": "reduces fog exposure"},
    &"lumen_sense": {"display_name": "Lumen Sense", "cost": 1, "source": &"lumen_moth", "effect": "scans complete 30% faster"},
    &"resonance_map": {"display_name": "Resonance Map", "cost": 2, "source": &"resonant_signal_shard", "effect": "reveals relay signals at long range"},
}

## Maps a sample item to the splice it unlocks. Kept in sync with `process_sample`.
const SAMPLE_TO_SPLICE := {
    &"organic_unit": &"glide_weave",
    &"spore_cluster": &"spore_filter",
    &"lumen_dust": &"lumen_sense",
    &"signal_shard": &"resonance_map",
}

func process_sample(item_id: StringName) -> StringName:
    var splice_id: StringName = SAMPLE_TO_SPLICE.get(item_id, &"")
    if splice_id == &"" or unlocked.has(splice_id):
        return &"none"
    unlocked.append(splice_id)
    var display: String = String(definitions[splice_id].get("display_name", splice_id))
    AudioDirector.play_2d(&"SFX/Expedition/Splice_Unlock")
    _notify("New splice processed: %s" % display)
    changed.emit(unlocked, equipped)
    return splice_id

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
    if not equipped.has(splice_id):
        return
    equipped.erase(splice_id)
    changed.emit(unlocked, equipped)
    _notify("Unequipped %s" % definitions[splice_id]["display_name"])

func has_unlocked(splice_id: StringName) -> bool:
    return unlocked.has(splice_id)

func has_equipped(splice_id: StringName) -> bool:
    return equipped.has(splice_id)

func get_equipped_capacity() -> int:
    var result := 0
    for splice_id in equipped:
        result += int(definitions.get(splice_id, {}).get("cost", 0))
    return result

func get_snapshot() -> Dictionary:
    return {"unlocked": unlocked.duplicate(), "equipped": equipped.duplicate(), "capacity": capacity}

func restore(snapshot: Dictionary) -> void:
    unlocked.assign(snapshot.get("unlocked", []))
    equipped.assign(snapshot.get("equipped", []))
    capacity = int(snapshot.get("capacity", capacity))
    changed.emit(unlocked, equipped)

func _notify(message: String, severity: StringName = &"info") -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", message, severity)
