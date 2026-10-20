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
    for slot in slots:
        if slot["item_id"] == str(item_id) and slot["amount"] < max_stack:
            var moved: int = min(remaining, max_stack - int(slot["amount"]))
            slot["amount"] += moved
            remaining -= moved
            if remaining == 0:
                break
    for slot in slots:
        if remaining == 0:
            break
        if slot["item_id"] == "":
            var moved: int = min(remaining, max_stack)
            slot["item_id"] = str(item_id)
            slot["amount"] = moved
            slot["weight"] = weight_each
            remaining -= moved
    _emit_changed()
    return amount - remaining

func remove_item(item_id: StringName, amount: int) -> bool:
    var remaining := amount
    for slot in slots:
        if slot["item_id"] == str(item_id):
            var moved: int = min(remaining, int(slot["amount"]))
            slot["amount"] -= moved
            remaining -= moved
            if slot["amount"] <= 0:
                slot["item_id"] = ""
                slot["weight"] = 0.0
            if remaining == 0:
                break
    _emit_changed()
    return remaining == 0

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
