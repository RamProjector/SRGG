extends SceneTree
## Atom/charge balance, inventory limiting, and reaction application tests.
## Run: godot --headless --path . --script res://tests/reaction_stoichiometry_test.gd

const Reaction = preload("res://scripts/simulation/reaction_stoichiometry.gd")
const TOLERANCE := 0.0000001

var _checks := 0
var _failures := 0


func _initialize() -> void:
    call_deferred("_run_suite")


func _run_suite() -> void:
    _test_balanced_reaction()
    _test_element_imbalance_rejected()
    _test_charge_imbalance_rejected()
    _test_missing_species_rejected()
    _test_invalid_coefficients_rejected()
    _test_extent_limited_by_each_reactant()
    _test_apply_extent_updates_products_and_consumes_reactants()
    _test_apply_rejects_insufficient_inventory()
    _test_apply_clamps_tolerance_overdraw_proportionally()
    _test_apply_rejects_invalid_existing_product_stock()
    _test_inputs_are_not_mutated()
    _test_species_on_both_sides_cancel()
    _test_invalid_extent_and_inventory_rejected()

    if _failures == 0:
        print("REACTION_STOICHIOMETRY_TESTS: PASS (%d checks)" % _checks)
        quit(0)
    else:
        push_error("REACTION_STOICHIOMETRY_TESTS: FAIL (%d/%d checks failed)" % [_failures, _checks])
        quit(1)


func _test_balanced_reaction() -> void:
    var result: Dictionary = Reaction.validate_reaction(_methane_combustion(), _catalog())
    _check(bool(result.get("ok", false)), "methane combustion fixture should be atom- and charge-balanced")
    if not bool(result.get("ok", false)):
        return
    _check_close(float(result["charge_residual"]), 0.0, TOLERANCE, "balanced reaction has zero charge residual")
    for element in result["element_residuals"]:
        _check_close(float(result["element_residuals"][element]), 0.0, TOLERANCE, "balanced reaction has zero %s residual" % element)


func _test_element_imbalance_rejected() -> void:
    var reaction := {
        "reactants": {"CH4": 1.0, "O2": 2.0},
        "products": {"CO2": 1.0, "H2O": 1.0},
    }
    var result: Dictionary = Reaction.validate_reaction(reaction, _catalog())
    _check(not bool(result.get("ok", false)), "unbalanced elemental reaction must be rejected")
    _check(str(result.get("error", "")).contains("H"), "element-balance error should name hydrogen")


func _test_charge_imbalance_rejected() -> void:
    var reaction := {
        "reactants": {"H_PLUS": 1.0},
        "products": {"H_ATOM": 1.0},
    }
    var catalog := _catalog()
    var result: Dictionary = Reaction.validate_reaction(reaction, catalog)
    _check(not bool(result.get("ok", false)), "charge-imbalanced reaction must be rejected")
    _check(str(result.get("error", "")).contains("charge"), "charge error should be explicit")


func _test_missing_species_rejected() -> void:
    var reaction := {
        "reactants": {"UNKNOWN_COMPOUND": 1.0},
        "products": {"CO2": 1.0},
    }
    var result: Dictionary = Reaction.validate_reaction(reaction, _catalog())
    _check(not bool(result.get("ok", false)), "uncatalogued species must be rejected")
    _check(str(result.get("error", "")).contains("UNKNOWN_COMPOUND"), "missing-species error should identify the species")


func _test_invalid_coefficients_rejected() -> void:
    var negative := {
        "reactants": {"CH4": -1.0, "O2": 2.0},
        "products": {"CO2": 1.0, "H2O": 2.0},
    }
    var negative_result: Dictionary = Reaction.validate_reaction(negative, _catalog())
    _check(not bool(negative_result.get("ok", false)), "negative stoichiometric coefficients must be rejected")

    var nan_species := _catalog()
    nan_species["CH4"]["elements"]["C"] = INF
    var non_finite_result: Dictionary = Reaction.validate_reaction(_methane_combustion(), nan_species)
    _check(not bool(non_finite_result.get("ok", false)), "non-finite elemental composition must be rejected")

    var empty_species_reaction := {
        "reactants": {"GHOST": 1.0},
        "products": {"CO2": 1.0},
    }
    var empty_catalog := _catalog()
    empty_catalog["GHOST"] = {"elements": {}, "charge": 0.0}
    var empty_species_result: Dictionary = Reaction.validate_reaction(empty_species_reaction, empty_catalog)
    _check(not bool(empty_species_result.get("ok", false)), "neutral species with no elemental composition must be rejected")

    var zero_atom_catalog := {
        "ZERO_ATOM": {"elements": {"C": 0.0}, "charge": 0.0},
        "CO2": {"elements": {"C": 1.0, "O": 2.0}, "charge": 0.0},
    }
    var zero_atom_reaction := {"reactants": {"ZERO_ATOM": 1.0}, "products": {"CO2": 1.0}}
    var zero_atom_result: Dictionary = Reaction.validate_reaction(zero_atom_reaction, zero_atom_catalog)
    _check(not bool(zero_atom_result.get("ok", false)), "neutral species with only zero atom counts must be rejected")

    var overflow_catalog := {
        "A": {"elements": {"X": 1.0e308}, "charge": 0.0},
        "B": {"elements": {"X": 1.0e308}, "charge": 0.0},
    }
    var overflow_reaction := {"reactants": {"A": 1.0}, "products": {"B": 2.0}}
    var overflow_result: Dictionary = Reaction.validate_reaction(overflow_reaction, overflow_catalog)
    _check(not bool(overflow_result.get("ok", false)), "overflow in elemental balance arithmetic must be rejected")


func _test_extent_limited_by_each_reactant() -> void:
    var inventories := {"CH4": 10.0, "O2": 4.0}
    var result: Dictionary = Reaction.maximum_extent(
        _methane_combustion(), _catalog(), inventories, 10.0
    )
    _check(bool(result.get("ok", false)), "valid reactant inventories should produce extent result")
    if not bool(result.get("ok", false)):
        return
    _check_close(float(result["maximum_extent_mol"]), 2.0, TOLERANCE, "oxygen stock should cap extent at two reaction moles")
    _check(result["limiting_species"] == "O2", "limiting species should be oxygen")

    var methane_limited: Dictionary = Reaction.maximum_extent(
        _methane_combustion(), _catalog(), {"CH4": 1.0, "O2": 10.0}, 10.0
    )
    _check(bool(methane_limited.get("ok", false)), "methane-limited case should be valid")
    if bool(methane_limited.get("ok", false)):
        _check_close(float(methane_limited["maximum_extent_mol"]), 1.0, TOLERANCE, "methane stock should cap extent at one reaction mole")
        _check(methane_limited["limiting_species"] == "CH4", "limiting species should be methane")


func _test_apply_extent_updates_products_and_consumes_reactants() -> void:
    var inventories := {"CH4": 3.0, "O2": 8.0, "CO2": 0.25}
    var result: Dictionary = Reaction.apply_extent(
        _methane_combustion(), _catalog(), inventories, 2.0
    )
    _check(bool(result.get("ok", false)), "valid reaction extent should apply")
    if not bool(result.get("ok", false)):
        return
    var next: Dictionary = result["inventories_mol"]
    _check_close(float(next["CH4"]), 1.0, TOLERANCE, "methane should be consumed")
    _check_close(float(next["O2"]), 4.0, TOLERANCE, "oxygen should be consumed")
    _check_close(float(next["CO2"]), 2.25, TOLERANCE, "carbon dioxide should be produced")
    _check_close(float(next["H2O"]), 4.0, TOLERANCE, "water should be produced")
    _check_close(float(result["species_delta_mol"]["CH4"]), -2.0, TOLERANCE, "methane net delta should match coefficient")
    _check_close(float(result["species_delta_mol"]["H2O"]), 4.0, TOLERANCE, "water net delta should match coefficient")


func _test_apply_rejects_insufficient_inventory() -> void:
    var result: Dictionary = Reaction.apply_extent(
        _methane_combustion(), _catalog(), {"CH4": 1.0, "O2": 1.0}, 1.0
    )
    _check(not bool(result.get("ok", false)), "reaction must reject an extent that exceeds oxygen inventory")
    _check(str(result.get("error", "")).contains("O2"), "insufficient-inventory error should name oxygen")


func _test_apply_clamps_tolerance_overdraw_proportionally() -> void:
    var initial := {"CH4": 1.0, "O2": 2.0}
    var tolerated := Reaction.apply_extent(
        _methane_combustion(), _catalog(), initial, 1.0000000005
    )
    _check(bool(tolerated.get("ok", false)), "sub-tolerance extent overdraw should be accepted with a proportional clamp")
    if bool(tolerated.get("ok", false)):
        var next: Dictionary = tolerated["inventories_mol"]
        _check_close(float(tolerated["extent_mol"]), 1.0, TOLERANCE, "effective extent should be clamped to the limiting reactant")
        _check(bool(tolerated["extent_clamped_to_inventory"]), "result should report the inventory clamp")
        _check_close(float(next["CH4"]), 0.0, TOLERANCE, "clamped extent should not overdraw methane")
        _check_close(float(next["O2"]), 0.0, TOLERANCE, "clamped extent should not overdraw oxygen")
        _check_close(float(next["CO2"]), 1.0, TOLERANCE, "clamp should preserve product stoichiometry")

    var beyond_tolerance := Reaction.apply_extent(
        _methane_combustion(), _catalog(), initial, 1.00000001
    )
    _check(not bool(beyond_tolerance.get("ok", false)), "extent overdraw beyond tolerance must be rejected")


func _test_apply_rejects_invalid_existing_product_stock() -> void:
    var negative_product_stock: Dictionary = Reaction.apply_extent(
        _methane_combustion(), _catalog(),
        {"CH4": 3.0, "O2": 8.0, "CO2": -0.5}, 1.0
    )
    _check(not bool(negative_product_stock.get("ok", false)), "negative existing product stock must be rejected")

    var non_numeric_product_stock: Dictionary = Reaction.apply_extent(
        _methane_combustion(), _catalog(),
        {"CH4": 3.0, "O2": 8.0, "CO2": "unknown"}, 1.0
    )
    _check(not bool(non_numeric_product_stock.get("ok", false)), "non-numeric existing product stock must be rejected")


func _test_inputs_are_not_mutated() -> void:
    var reaction := _methane_combustion()
    var catalog := _catalog()
    var inventories := {"CH4": 3.0, "O2": 8.0}
    var reaction_before: Dictionary = reaction.duplicate(true)
    var catalog_before: Dictionary = catalog.duplicate(true)
    var inventories_before: Dictionary = inventories.duplicate(true)
    Reaction.validate_reaction(reaction, catalog)
    Reaction.maximum_extent(reaction, catalog, inventories, 2.0)
    Reaction.apply_extent(reaction, catalog, inventories, 1.0)
    _check(reaction == reaction_before, "reaction definition must not be mutated")
    _check(catalog == catalog_before, "species catalog must not be mutated")
    _check(inventories == inventories_before, "inventory input must not be mutated")


func _test_species_on_both_sides_cancel() -> void:
    var reaction := {
        "reactants": {"H2O": 1.0},
        "products": {"H2O": 1.0},
    }
    var result: Dictionary = Reaction.validate_reaction(reaction, _catalog())
    _check(bool(result.get("ok", false)), "identical species on both sides should cancel in net stoichiometry")
    if bool(result.get("ok", false)):
        _check_close(float(result["net_stoichiometry"].get("H2O", 0.0)), 0.0, TOLERANCE, "cancelling species should have zero net coefficient")
    var extent_result: Dictionary = Reaction.maximum_extent(reaction, _catalog(), {"H2O": 5.0}, 1.0)
    _check(not bool(extent_result.get("ok", false)), "reaction with no net-consumed species should not run")
    var apply_result: Dictionary = Reaction.apply_extent(reaction, _catalog(), {"H2O": 5.0}, 1.0)
    _check(not bool(apply_result.get("ok", false)), "reaction with no net-consumed species must not be applied")


func _test_invalid_extent_and_inventory_rejected() -> void:
    var negative_extent: Dictionary = Reaction.apply_extent(
        _methane_combustion(), _catalog(), {"CH4": 1.0, "O2": 2.0}, -1.0
    )
    _check(not bool(negative_extent.get("ok", false)), "negative reaction extent must be rejected")

    var negative_inventory: Dictionary = Reaction.maximum_extent(
        _methane_combustion(), _catalog(), {"CH4": -1.0, "O2": 5.0}, 2.0
    )
    _check(not bool(negative_inventory.get("ok", false)), "negative reactant inventory must be rejected")


func _methane_combustion() -> Dictionary:
    return {
        "reactants": {"CH4": 1.0, "O2": 2.0},
        "products": {"CO2": 1.0, "H2O": 2.0},
    }


func _catalog() -> Dictionary:
    return {
        "CH4": {"elements": {"C": 1.0, "H": 4.0}, "charge": 0.0},
        "O2": {"elements": {"O": 2.0}, "charge": 0.0},
        "CO2": {"elements": {"C": 1.0, "O": 2.0}, "charge": 0.0},
        "H2O": {"elements": {"H": 2.0, "O": 1.0}, "charge": 0.0},
        "H_PLUS": {"elements": {"H": 1.0}, "charge": 1.0},
        "H_ATOM": {"elements": {"H": 1.0}, "charge": 0.0},
    }


func _check_close(actual: float, expected: float, tolerance: float, label: String) -> void:
    _check(absf(actual - expected) <= tolerance, "%s (expected %.9f, got %.9f)" % [label, expected, actual])


func _check(condition: bool, label: String) -> void:
    _checks += 1
    if condition:
        return
    _failures += 1
    push_error("FAIL: " + label)
