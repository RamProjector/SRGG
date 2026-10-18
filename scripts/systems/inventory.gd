class_name SeedriftInventory
extends Node
## Weight-limited inventory with per-item stacking. Items with the same id stack
## until their per-item max; weight is enforced against `max_weight`.
##
## Samples carry a `quality` (0.15..1.0) that scales their analysis payout, so
## the inventory stores it per slot. `max_weight` is raised by the Carry Weave
## upgrade (see ResearchLedger / SpliceManager).

signal changed(snapshot: Dictionary)

@export var slot_count := 10
@export var max_weight := 25.0

## Per-item stack and weight definitions. Keys are StringName item ids.
const ITEM_DEFS := {
    &"organic_unit": {"max_stack": 10, "weight_each": 0.8},
    &"spore_cluster": {"max_stack": 8, "weight_each": 0.5},
    &"lumen_dust": {"max_stack": 6, "weight_each": 0.2},
    &"signal_shard": {"max_stack": 4, "weight_each": 1.5},
    &"predator_core": {"max_stack": 3, "weight_each": 2.0},
}

var slots: Array[Dictionary] = []

func _ready() -> void:
    slots.resize(slot_count)
    for i in range(slot_count):
        slots[i] = {"item_id": "", "amount": 0, "weight": 0.0, "quality": 1.0}

func add_item(item_id: StringName, amount: int, _weight_each := 1.0, _max_stack := 20, quality := 1.0) -> int:
    ## Adds `amount` of `item_id`. Returns how many were actually accepted
    ## (0 if the item is unknown or weight is already exhausted).
    var remaining: int = max(amount, 0)
    if remaining <= 0:
        return 0
    var id_str := str(item_id)
    if not ITEM_DEFS.has(item_id):
        # Unknown item id — reject rather than silently storing garbage.
        _notify("Unknown item: %s" % id_str, &"warning")
        return 0
    var max_stack: int = ITEM_DEFS[item_id]["max_stack"]
    var weight_each: float = ITEM_DEFS[item_id]["weight_each"]
    var current_weight := get_total_weight()
    var weight_budget: float = max_weight - current_weight

    # Pass 1: fill existing stacks of the same id.
    for slot in slots:
        if remaining == 0:
            break
        if slot["item_id"] == id_str and int(slot["amount"]) < max_stack:
            var space: int = min(remaining, max_stack - int(slot["amount"]))
            var by_weight: int = space
            if weight_each > 0.0:
                by_weight = int(floor(weight_budget / weight_each))
            var moved: int = min(space, by_weight)
            if moved <= 0:
                break
            slot["amount"] += moved
            remaining -= moved
            weight_budget -= moved * weight_each

    # Pass 2: open new slots (still weight-limited).
    for slot in slots:
        if remaining == 0:
            break
        if slot["item_id"] == "":
            var by_stack: int = min(remaining, max_stack)
            var by_weight: int = by_stack
            if weight_each > 0.0:
                by_weight = int(floor(weight_budget / weight_each))
            var moved: int = min(by_stack, by_weight)
            if moved <= 0:
                break
            slot["item_id"] = id_str
            slot["amount"] = moved
            slot["weight"] = weight_each
            slot["quality"] = clampf(quality, 0.15, 1.0)
            remaining -= moved
            weight_budget -= moved * weight_each

    var accepted := amount - remaining
    if accepted > 0:
        _emit_changed()
        if remaining > 0:
            _notify("Inventory full — could not carry %d more" % remaining, &"warning")
    return accepted

func remove_item(item_id: StringName, amount: int) -> bool:
    var remaining := amount
    for slot in slots:
        if slot["item_id"] == str(item_id):
            var moved: int = min(remaining, int(slot["amount"]))
            slot["amount"] -= moved
            remaining -= moved
            if int(slot["amount"]) <= 0:
                slot["item_id"] = ""
                slot["weight"] = 0.0
                slot["quality"] = 1.0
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

func get_total_weight() -> float:
    var total := 0.0
    for slot in slots:
        total += float(slot["amount"]) * float(slot.get("weight", 0.0))
    return total

func get_free_slot_count() -> int:
    var free := 0
    for slot in slots:
        if slot["item_id"] == "":
            free += 1
    return free

## Raises the carry limit (Carry Weave upgrade). Never lowers it below current use.
func set_max_weight(value: float) -> void:
    max_weight = maxf(value, get_total_weight())
    _emit_changed()

func get_snapshot() -> Dictionary:
    return {"slots": slots.duplicate(true), "slot_count": slot_count, "max_weight": max_weight, "total_weight": get_total_weight()}

func restore(snapshot: Dictionary) -> void:
    if snapshot.is_empty():
        return
    slots.assign(snapshot.get("slots", []))
    slot_count = int(snapshot.get("slot_count", slot_count))
    max_weight = float(snapshot.get("max_weight", max_weight))
    _emit_changed()

func _emit_changed() -> void:
    var snapshot := get_snapshot()
    changed.emit(snapshot)
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.emit_signal("inventory_changed", snapshot)

func _notify(message: String, severity: StringName = &"info") -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", message, severity)
