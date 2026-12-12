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
    &"thermal_weave": {"display_name": "Thermal Weave", "cost": 2, "source": &"lumen_dust", "effect": "reduces extreme heat and cold exposure"},
    &"pressure_shell": {"display_name": "Pressure Shell", "cost": 2, "source": &"signal_shard", "effect": "reduces low oxygen partial-pressure exposure"},
    &"toxin_scrubber": {"display_name": "Toxin Scrubber", "cost": 2, "source": &"signal_shard", "effect": "reduces non-spore toxic-gas exposure"},
    &"resonance_map": {"display_name": "Resonance Map", "cost": 2, "source": &"resonant_signal_shard", "effect": "reveals relay signals at long range"},
}

func process_sample(item_id: StringName) -> StringName:
    var newly_unlocked: Array[StringName] = []
    match item_id:
        &"organic_unit":
            _unlock_if_new(&"glide_weave", newly_unlocked)
        &"spore_cluster":
            _unlock_if_new(&"spore_filter", newly_unlocked)
        &"signal_shard":
            _unlock_if_new(&"resonance_map", newly_unlocked)
            _unlock_if_new(&"pressure_shell", newly_unlocked)
            _unlock_if_new(&"toxin_scrubber", newly_unlocked)
        &"lumen_dust":
            _unlock_if_new(&"lumen_sense", newly_unlocked)
            _unlock_if_new(&"thermal_weave", newly_unlocked)
    for splice_id in newly_unlocked:
        _notify("New splice processed: %s" % definitions[splice_id]["display_name"])
    if not newly_unlocked.is_empty():
        changed.emit(unlocked, equipped)
        return newly_unlocked[0]
    return &"none"

func _unlock_if_new(splice_id: StringName, newly_unlocked: Array[StringName]) -> void:
    if definitions.has(splice_id) and not unlocked.has(splice_id):
        unlocked.append(splice_id)
        newly_unlocked.append(splice_id)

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
    # Saves are untrusted input: discard unknown IDs and duplicates, then
    # rebuild the equipped set under the current capacity rules.
    capacity = clampi(int(snapshot.get("capacity", capacity)), 1, 12)
    unlocked.clear()
    var saved_unlocked: Variant = snapshot.get("unlocked", [])
    if saved_unlocked is Array:
        for raw_id in saved_unlocked:
            var splice_id := StringName(str(raw_id))
            if definitions.has(splice_id) and not unlocked.has(splice_id):
                unlocked.append(splice_id)
    equipped.clear()
    var saved_equipped: Variant = snapshot.get("equipped", [])
    if saved_equipped is Array:
        for raw_id in saved_equipped:
            var splice_id := StringName(str(raw_id))
            if not unlocked.has(splice_id) or equipped.has(splice_id):
                continue
            var cost := int(definitions.get(splice_id, {}).get("cost", 99))
            if get_equipped_capacity() + cost <= capacity:
                equipped.append(splice_id)
    changed.emit(unlocked, equipped)

func _notify(message: String, severity: StringName = &"info") -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", message, severity)
