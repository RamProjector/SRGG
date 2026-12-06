class_name SeedriftInventory
extends Node

signal changed(snapshot: Dictionary)
@export var slot_count := 10
@export var max_weight := 25.0
var slots: Array[Dictionary] = []

func _ready() -> void:
    slots.resize(slot_count)
    for i in range(slot_count):
        slots[i] = {"item_id": "", "amount": 0, "weight": 0.0}

func add_item(item_id: StringName, amount: int, weight_each := 1.0, max_stack := 20) -> int:
    var remaining: int = max(amount, 0)
    if remaining <= 0 or max_stack <= 0:
        return 0
    var requested_weight := maxf(weight_each, 0.0)
    var remaining_weight := maxf(max_weight - weight_used(), 0.0)
    for slot in slots:
        if remaining <= 0:
            break
        if slot["item_id"] != str(item_id) or int(slot["amount"]) >= max_stack:
            continue
        var slot_weight := maxf(float(slot.get("weight", requested_weight)), 0.0)
        var weight_limit := remaining if slot_weight <= 0.0 else int(floor(remaining_weight / slot_weight))
        var moved: int = mini(remaining, mini(max_stack - int(slot["amount"]), weight_limit))
        if moved <= 0:
            continue
        slot["amount"] += moved
        remaining -= moved
        remaining_weight = maxf(remaining_weight - moved * slot_weight, 0.0)
    for slot in slots:
        if remaining <= 0:
            break
        if slot["item_id"] != "":
            continue
        var weight_limit := remaining if requested_weight <= 0.0 else int(floor(remaining_weight / requested_weight))
        var moved: int = mini(remaining, mini(max_stack, weight_limit))
        if moved <= 0:
            continue
        slot["item_id"] = str(item_id)
        slot["amount"] = moved
        slot["weight"] = requested_weight
        remaining -= moved
        remaining_weight = maxf(remaining_weight - moved * requested_weight, 0.0)
    var added: int = maxi(amount, 0) - remaining
    if added > 0:
        _emit_changed()
    return added

func remove_item(item_id: StringName, amount: int) -> bool:
    if amount < 0:
        return false
    if amount == 0:
        return true
    # Removal is atomic: never destroy part of a stack when the requested
    # quantity is unavailable across the complete inventory.
    if count(item_id) < amount:
        return false
    var remaining := amount
    for slot in slots:
        if slot["item_id"] != str(item_id):
            continue
        var moved: int = mini(remaining, int(slot["amount"]))
        slot["amount"] -= moved
        remaining -= moved
        if slot["amount"] <= 0:
            slot["item_id"] = ""
            slot["weight"] = 0.0
        if remaining == 0:
            break
    _emit_changed()
    return true

func weight_used() -> float:
    var total := 0.0
    for slot in slots:
        total += maxf(float(slot.get("weight", 0.0)), 0.0) * maxi(int(slot.get("amount", 0)), 0)
    return total

func count(item_id: StringName) -> int:
    var total := 0
    for slot in slots:
        if slot["item_id"] == str(item_id):
            total += int(slot["amount"])
    return total

func get_snapshot() -> Dictionary:
    return {"slots": slots.duplicate(true), "slot_count": slot_count, "max_weight": max_weight}

func restore(snapshot: Dictionary) -> void:
    if snapshot.is_empty():
        return
    slot_count = int(snapshot.get("slot_count", slot_count))
    max_weight = float(snapshot.get("max_weight", max_weight))
    var restored_slots: Array[Dictionary] = []
    for raw_slot in snapshot.get("slots", []):
        if raw_slot is Dictionary:
            restored_slots.append({
                "item_id": str(raw_slot.get("item_id", "")),
                "amount": int(raw_slot.get("amount", 0)),
                "weight": float(raw_slot.get("weight", 0.0)),
            })
    slots = restored_slots
    slots.resize(slot_count)
    for index in range(slots.size()):
        if slots[index] == null or slots[index].is_empty():
            slots[index] = {"item_id": "", "amount": 0, "weight": 0.0}
    _emit_changed()

func _emit_changed() -> void:
    var snapshot := get_snapshot()
    changed.emit(snapshot)
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.emit_signal("inventory_changed", snapshot)
