extends SceneTree
## Tests that sample quality survives collection, inventory storage, save/load,
## and ResearchLedger analysis.
## Run: godot --headless --path . --script res://tests/inventory_quality_test.gd

const InventoryScript = preload("res://scripts/systems/inventory.gd")
const ResearchLedgerScript = preload("res://scripts/core/research_ledger.gd")

var _checks := 0
var _failures := 0


func _initialize() -> void:
    call_deferred("_run_suite")


func _run_suite() -> void:
    var inventory: Variant = InventoryScript.new()
    root.add_child(inventory)
    await process_frame

    _test_quality_specific_stacks(inventory)
    _test_quality_validation(inventory)
    await _test_snapshot_round_trip(inventory)
    await _test_legacy_save_default_quality()
    await _test_analysis_uses_each_stack_quality()

    if _failures == 0:
        print("INVENTORY_SAMPLE_QUALITY_TESTS: PASS (%d checks)" % _checks)
        quit(0)
    else:
        push_error("INVENTORY_SAMPLE_QUALITY_TESTS: FAIL (%d/%d checks failed)" % [_failures, _checks])
        quit(1)


func _test_quality_specific_stacks(inventory: Variant) -> void:
    var first_added: int = inventory.add_item(&"organic_unit", 3, 1.0, 20, 0.9)
    var second_quality_added: int = inventory.add_item(&"organic_unit", 2, 1.0, 20, 0.8)
    var same_quality_added: int = inventory.add_item(&"organic_unit", 1, 1.0, 20, 0.9)

    _check(first_added == 3, "first quality stack accepts all three samples")
    _check(second_quality_added == 2, "different quality receives a separate stack")
    _check(same_quality_added == 1, "matching quality merges into its existing stack")
    _check(inventory.count(&"organic_unit") == 6, "item count includes every quality stack")

    var slots: Array = inventory.get_snapshot()["slots"]
    var occupied_slots := 0
    for slot in slots:
        if int(slot.get("amount", 0)) > 0:
            occupied_slots += 1
    _check(occupied_slots == 2, "same item at two qualities occupies two distinct slots")
    _check(_amount_at_quality(slots, "organic_unit", 0.9) == 4, "0.9 quality stack retains four samples")
    _check(_amount_at_quality(slots, "organic_unit", 0.8) == 2, "0.8 quality stack retains two samples")


func _test_quality_validation(inventory: Variant) -> void:
    var too_high: int = inventory.add_item(&"invalid_high", 1, 1.0, 20, 1.1)
    var too_low: int = inventory.add_item(&"invalid_low", 1, 1.0, 20, 0.1)
    var non_finite: int = inventory.add_item(&"invalid_nan", 1, 1.0, 20, INF)
    _check(too_high == 0, "quality above one is rejected")
    _check(too_low == 0, "quality below the sample-quality floor is rejected")
    _check(non_finite == 0, "non-finite quality is rejected")
    _check(inventory.count(&"invalid_high") == 0 and inventory.count(&"invalid_low") == 0 and inventory.count(&"invalid_nan") == 0, "invalid-quality samples never enter inventory")


func _test_snapshot_round_trip(source_inventory: Variant) -> void:
    var source_snapshot: Dictionary = source_inventory.get_snapshot()
    var restored: Variant = InventoryScript.new()
    root.add_child(restored)
    await process_frame
    restored.restore(source_snapshot)

    var restored_slots: Array = restored.get_snapshot()["slots"]
    _check(restored.count(&"organic_unit") == 6, "restore preserves total sample count")
    _check(_amount_at_quality(restored_slots, "organic_unit", 0.9) == 4, "restore preserves the 0.9 stack")
    _check(_amount_at_quality(restored_slots, "organic_unit", 0.8) == 2, "restore preserves the 0.8 stack")


func _test_legacy_save_default_quality() -> void:
    var legacy: Variant = InventoryScript.new()
    root.add_child(legacy)
    await process_frame
    legacy.restore({
        "slot_count": 4,
        "max_weight": 25.0,
        "slots": [
            {"item_id": "organic_unit", "amount": 2, "weight": 1.0},
        ],
    })

    var slots: Array = legacy.get_snapshot()["slots"]
    _check(legacy.count(&"organic_unit") == 2, "legacy slot without quality still restores its samples")
    _check(_amount_at_quality(slots, "organic_unit", 1.0) == 2, "legacy samples default to full quality")


func _test_analysis_uses_each_stack_quality() -> void:
    var inventory: Variant = InventoryScript.new()
    root.add_child(inventory)
    await process_frame

    inventory.add_item(&"organic_unit", 1, 1.0, 20, 0.9)
    inventory.add_item(&"organic_unit", 2, 1.0, 20, 0.6)
    inventory.add_item(&"signal_shard", 2, 1.0, 20, 0.8)

    var ledger: Variant = ResearchLedgerScript.new()
    root.add_child(ledger)
    await process_frame

    var expected_rd := (
        int(ledger.sample_payout(&"organic_unit", 0.9, 1))
        + (int(ledger.sample_payout(&"organic_unit", 0.6, 1)) * 2)
        + (int(ledger.sample_payout(&"signal_shard", 0.8, 1)) * 2)
    )
    var starting_rd := int(ledger.research_data)
    var summary: Dictionary = ledger.analyze_samples(inventory, 1)

    _check(int(summary.get("analyzed", 0)) == 5, "analysis consumes all five samples across three quality stacks")
    _check(int(summary.get("rd", 0)) == expected_rd, "analysis payout uses each stack's stored quality")
    _check(int(ledger.research_data) == starting_rd + expected_rd, "ResearchLedger receives the quality-weighted payout")
    _check(int(ledger.samples_analyzed) == 5, "analysis progression counts every consumed sample")
    _check(inventory.count(&"organic_unit") == 0 and inventory.count(&"signal_shard") == 0, "analyzed samples are consumed from every quality stack")


func _amount_at_quality(slots: Array, item_id: String, quality: float) -> int:
    var total := 0
    for slot in slots:
        if str(slot.get("item_id", "")) == item_id and is_equal_approx(float(slot.get("quality", 1.0)), quality):
            total += int(slot.get("amount", 0))
    return total


func _check(condition: bool, label: String) -> void:
    _checks += 1
    if condition:
        return
    _failures += 1
    push_error("FAIL: " + label)
