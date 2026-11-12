class_name SeedriftInventory
extends Node

signal changed(snapshot: Dictionary)

const MIN_SAMPLE_QUALITY := 0.15
const MAX_SAMPLE_QUALITY := 1.0
const DEFAULT_SAMPLE_QUALITY := 1.0

@export var slot_count := 10
@export var max_weight := 25.0
var slots: Array[Dictionary] = []


func _ready() -> void:
    slots.resize(slot_count)
    for i in range(slot_count):
        slots[i] = _empty_slot()


## Quality is part of a stack's identity: samples with different qualities must
## remain separate so ResearchLedger can pay each stack at its actual quality.
## Existing four-argument calls remain compatible and default to quality 1.0.
func add_item(
    item_id: StringName,
    amount: int,
    weight_each: float = 1.0,
    max_stack: int = 20,
    quality: float = DEFAULT_SAMPLE_QUALITY
) -> int:
    if item_id.is_empty() or amount <= 0 or max_stack <= 0:
        return 0
    if not is_finite(weight_each) or weight_each < 0.0:
        return 0
    if not _is_valid_quality(quality):
        return 0

    var item_key := str(item_id)
    var remaining := amount

    # Only merge records with the same item, per-unit weight, and quality.
    for slot in slots:
        if str(slot.get("item_id", "")) != item_key:
            continue
        if int(slot.get("amount", 0)) >= max_stack:
            continue
        if not is_equal_approx(float(slot.get("weight", weight_each)), weight_each):
            continue
        if not is_equal_approx(float(slot.get("quality", DEFAULT_SAMPLE_QUALITY)), quality):
            continue

        var moved: int = min(remaining, max_stack - int(slot.get("amount", 0)))
        slot["amount"] = int(slot.get("amount", 0)) + moved
        remaining -= moved
        if remaining == 0:
            break

    for slot in slots:
        if remaining == 0:
            break
        if str(slot.get("item_id", "")) == "":
            var moved: int = min(remaining, max_stack)
            slot["item_id"] = item_key
            slot["amount"] = moved
            slot["weight"] = weight_each
            slot["quality"] = quality
            remaining -= moved

    var added := amount - remaining
    if added > 0:
        _emit_changed()
    return added


func remove_item(item_id: StringName, amount: int) -> bool:
    if amount < 0:
        return false
    if amount == 0:
        return true

    var remaining := amount
    for slot in slots:
        if str(slot.get("item_id", "")) == str(item_id):
            var moved: int = min(remaining, int(slot.get("amount", 0)))
            slot["amount"] = int(slot.get("amount", 0)) - moved
            remaining -= moved
            if int(slot["amount"]) <= 0:
                _reset_slot(slot)
            if remaining == 0:
                break

    if remaining != amount:
        _emit_changed()
    return remaining == 0


func count(item_id: StringName) -> int:
    var total := 0
    for slot in slots:
        if str(slot.get("item_id", "")) == str(item_id):
            total += int(slot.get("amount", 0))
    return total


func get_snapshot() -> Dictionary:
    return {"slots": slots.duplicate(true), "slot_count": slot_count, "max_weight": max_weight}


## Older saves do not contain a quality field. Those records retain the legacy
## full-quality behavior (1.0); new saves round-trip each stack's true quality.
func restore(snapshot: Dictionary) -> void:
    if snapshot.is_empty():
        return

    slot_count = maxi(0, int(snapshot.get("slot_count", slot_count)))
    max_weight = maxf(0.0, float(snapshot.get("max_weight", max_weight)))
    var restored_slots: Array[Dictionary] = []

    for raw_slot in snapshot.get("slots", []):
        if not (raw_slot is Dictionary):
            continue

        var quality := DEFAULT_SAMPLE_QUALITY
        var raw_quality = raw_slot.get("quality", DEFAULT_SAMPLE_QUALITY)
        if typeof(raw_quality) == TYPE_FLOAT or typeof(raw_quality) == TYPE_INT:
            quality = float(raw_quality)
        if not is_finite(quality):
            quality = DEFAULT_SAMPLE_QUALITY
        quality = clampf(quality, MIN_SAMPLE_QUALITY, MAX_SAMPLE_QUALITY)

        var item_id := str(raw_slot.get("item_id", ""))
        var amount := maxi(0, int(raw_slot.get("amount", 0)))
        var weight := maxf(0.0, float(raw_slot.get("weight", 0.0)))
        restored_slots.append({
            "item_id": item_id if amount > 0 else "",
            "amount": amount,
            "weight": weight if amount > 0 else 0.0,
            "quality": quality if amount > 0 else DEFAULT_SAMPLE_QUALITY,
        })

    slots = restored_slots
    slots.resize(slot_count)
    for index in range(slots.size()):
        if slots[index] == null or slots[index].is_empty():
            slots[index] = _empty_slot()

    _emit_changed()


func _is_valid_quality(quality: float) -> bool:
    return is_finite(quality) and quality >= MIN_SAMPLE_QUALITY and quality <= MAX_SAMPLE_QUALITY


func _empty_slot() -> Dictionary:
    return {
        "item_id": "",
        "amount": 0,
        "weight": 0.0,
        "quality": DEFAULT_SAMPLE_QUALITY,
    }


func _reset_slot(slot: Dictionary) -> void:
    slot["item_id"] = ""
    slot["amount"] = 0
    slot["weight"] = 0.0
    slot["quality"] = DEFAULT_SAMPLE_QUALITY


func _emit_changed() -> void:
    var snapshot := get_snapshot()
    changed.emit(snapshot)
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.emit_signal("inventory_changed", snapshot)
