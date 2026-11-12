extends SceneTree
## Isolated tests for the data-only chemotrophic habitat patch model.
## Run: godot --headless --path . --script res://tests/chemotrophic_habitat_patch_model_test.gd

const Model = preload("res://scripts/simulation/chemotrophic_habitat_patch_model.gd")
const LEDGER_TOLERANCE := 0.0000001

var _failures := 0
var _checks := 0


func _initialize() -> void:
    call_deferred("_run_suite")


func _run_suite() -> void:
    _test_favorable_reaction_and_growth()
    _test_donor_and_acceptor_limits()
    _test_unfavorable_reaction_does_not_run()
    _test_carbon_and_nutrient_limit_growth()
    _test_maintenance_precedes_growth()
    _test_specific_rates_scale_with_biomass()
    _test_stored_energy_supports_temporary_activity()
    _test_empty_patch_cannot_self_start()
    _test_starvation_recycles_tracked_material()
    _test_zero_interval_is_identity()
    _test_repeated_intervals_conserve_ledgers()
    _test_timestep_convergence_for_specific_growth()
    _test_randomized_ledger_closure()
    _test_inputs_are_not_mutated()
    _test_invalid_state_and_config_are_rejected()

    if _failures == 0:
        print("CHEMOTROPHIC_HABITAT_MODEL_TESTS: PASS (%d checks)" % _checks)
        quit(0)
    else:
        push_error("CHEMOTROPHIC_HABITAT_MODEL_TESTS: FAIL (%d/%d checks failed)" % [_failures, _checks])
        quit(1)


func _test_favorable_reaction_and_growth() -> void:
    var state := _base_state()
    var config := _base_config()
    var result: Dictionary = Model.advance(state, config, 1.0)
    _check(bool(result.get("ok", false)), "favorable reaction should be accepted")
    if not bool(result.get("ok", false)):
        return

    var next_state: Dictionary = result["state"]
    var flux: Dictionary = result["flux"]
    _check(float(flux["catabolic_extent_mol"]) > 0.0, "exergonic reaction should proceed")
    _check(float(flux["growth_c_mol"]) > 0.0, "available energy and materials should permit biomass growth")
    _check(float(next_state["electron_donor_mol"]) < float(state["electron_donor_mol"]), "donor stock should be consumed")
    _check(float(next_state["electron_acceptor_mol"]) < float(state["electron_acceptor_mol"]), "acceptor stock should be consumed")
    _check(float(next_state["biomass_c_mol"]) > float(state["biomass_c_mol"]), "biomass should increase")
    _check_ledgers(result, "favorable growth")


func _test_donor_and_acceptor_limits() -> void:
    var donor_limited := _base_state({"electron_donor_mol": 1.0, "electron_acceptor_mol": 10.0})
    var config := _base_config({"donor_mol_per_extent": 2.0})
    var result: Dictionary = Model.advance(donor_limited, config, 1.0)
    _check(bool(result.get("ok", false)), "donor-limited case should run")
    if bool(result.get("ok", false)):
        _check_close(float(result["flux"]["catabolic_extent_mol"]), 0.5, LEDGER_TOLERANCE, "donor stock should limit reaction extent")
        _check_close(float(result["state"]["electron_donor_mol"]), 0.0, LEDGER_TOLERANCE, "donor stock should not go negative")

    var acceptor_limited := _base_state({"electron_donor_mol": 10.0, "electron_acceptor_mol": 0.25})
    var acceptor_config := _base_config({"acceptor_mol_per_extent": 0.5})
    var acceptor_result: Dictionary = Model.advance(acceptor_limited, acceptor_config, 1.0)
    _check(bool(acceptor_result.get("ok", false)), "acceptor-limited case should run")
    if bool(acceptor_result.get("ok", false)):
        _check_close(float(acceptor_result["flux"]["catabolic_extent_mol"]), 0.5, LEDGER_TOLERANCE, "acceptor stock should limit reaction extent")
        _check_close(float(acceptor_result["state"]["electron_acceptor_mol"]), 0.0, LEDGER_TOLERANCE, "acceptor stock should not go negative")


func _test_unfavorable_reaction_does_not_run() -> void:
    var state := _base_state()
    var config := _base_config({"reaction_delta_g_kj_per_mol": 12.0})
    var result: Dictionary = Model.advance(state, config, 1.0)
    _check(bool(result.get("ok", false)), "unfavorable reaction should return a valid no-op result")
    if not bool(result.get("ok", false)):
        return
    _check_close(float(result["flux"]["catabolic_extent_mol"]), 0.0, LEDGER_TOLERANCE, "endergonic reaction must not proceed")
    _check_close(float(result["flux"]["gross_chemical_energy_kj"]), 0.0, LEDGER_TOLERANCE, "endergonic reaction must not generate usable energy")


func _test_carbon_and_nutrient_limit_growth() -> void:
    var no_carbon := _base_state({"inorganic_carbon_mol": 0.0})
    var carbon_result: Dictionary = Model.advance(no_carbon, _base_config(), 1.0)
    _check(bool(carbon_result.get("ok", false)), "carbon-limited case should run")
    if bool(carbon_result.get("ok", false)):
        _check_close(float(carbon_result["flux"]["growth_c_mol"]), 0.0, LEDGER_TOLERANCE, "growth must stop without inorganic carbon")

    var no_nutrient := _base_state({"limiting_nutrient_mol": 0.0})
    var nutrient_result: Dictionary = Model.advance(no_nutrient, _base_config(), 1.0)
    _check(bool(nutrient_result.get("ok", false)), "nutrient-limited case should run")
    if bool(nutrient_result.get("ok", false)):
        _check_close(float(nutrient_result["flux"]["growth_c_mol"]), 0.0, LEDGER_TOLERANCE, "growth must stop without its required limiting nutrient")


func _test_maintenance_precedes_growth() -> void:
    var state := _base_state({"stored_energy_kj": 0.0, "biomass_c_mol": 1.0})
    var config := _base_config({
        "max_catabolic_extent_mol_per_biomass_c_mol_day": 0.0,
        "maintenance_kj_per_biomass_c_mol_day": 10.0,
        "starvation_decay_rate_per_day": 0.0,
    })
    var result: Dictionary = Model.advance(state, config, 1.0)
    _check(bool(result.get("ok", false)), "maintenance-limited case should run")
    if not bool(result.get("ok", false)):
        return
    _check_close(float(result["flux"]["maintenance_paid_kj"]), 0.0, LEDGER_TOLERANCE, "no energy should be available for maintenance")
    _check(float(result["flux"]["maintenance_unmet_kj"]) > 0.0, "maintenance deficit should be reported")
    _check_close(float(result["flux"]["growth_c_mol"]), 0.0, LEDGER_TOLERANCE, "growth cannot occur before unpaid maintenance")
    _check_ledgers(result, "maintenance limited")


func _test_specific_rates_scale_with_biomass() -> void:
    var config := _base_config({
        "max_catabolic_extent_mol_per_biomass_c_mol_day": 1.0,
        "max_specific_growth_rate_per_day": 1.0,
        "reaction_delta_g_kj_per_mol": -10.0,
        "energy_capture_efficiency": 0.5,
        "maintenance_kj_per_biomass_c_mol_day": 0.1,
        "biosynthesis_energy_cost_kj_per_biomass_c_mol": 2.0,
        "biomass_energy_kj_per_c_mol": 1.0,
        "nutrient_mol_per_biomass_c_mol": 0.2,
        "starvation_decay_rate_per_day": 0.0,
        "max_stored_energy_kj": 100.0,
    })
    var full_biomass := _base_state({"biomass_c_mol": 1.0})
    var half_biomass := _base_state({"biomass_c_mol": 0.5})
    var full_result: Dictionary = Model.advance(full_biomass, config, 1.0)
    var half_result: Dictionary = Model.advance(half_biomass, config, 1.0)
    _check(bool(full_result.get("ok", false)), "full-biomass rate case should run")
    _check(bool(half_result.get("ok", false)), "half-biomass rate case should run")
    if not bool(full_result.get("ok", false)) or not bool(half_result.get("ok", false)):
        return

    _check_close(
        float(half_result["flux"]["catabolic_extent_mol"]),
        float(full_result["flux"]["catabolic_extent_mol"]) * 0.5,
        LEDGER_TOLERANCE,
        "specific catabolic capacity should scale with starting biomass"
    )
    _check_close(
        float(half_result["flux"]["growth_c_mol"]),
        float(full_result["flux"]["growth_c_mol"]) * 0.5,
        LEDGER_TOLERANCE,
        "specific growth capacity should scale with viable biomass"
    )
    _check_ledgers(full_result, "full-biomass rate case")
    _check_ledgers(half_result, "half-biomass rate case")


func _test_stored_energy_supports_temporary_activity() -> void:
    var state := _base_state({
        "electron_donor_mol": 0.0,
        "electron_acceptor_mol": 0.0,
        "stored_energy_kj": 25.0,
    })
    var config := _base_config({
        "max_catabolic_extent_mol_per_biomass_c_mol_day": 5.0,
        "maintenance_kj_per_biomass_c_mol_day": 2.0,
        "starvation_decay_rate_per_day": 0.0,
    })
    var result: Dictionary = Model.advance(state, config, 1.0)
    _check(bool(result.get("ok", false)), "stored-energy case should run")
    if not bool(result.get("ok", false)):
        return
    _check_close(float(result["flux"]["catabolic_extent_mol"]), 0.0, LEDGER_TOLERANCE, "empty donor/acceptor stocks must prevent a new reaction")
    _check(float(result["flux"]["growth_c_mol"]) > 0.0, "stored energy may support temporary growth without a new reaction")
    _check(result["status"] == "reserve_supported_no_current_reaction", "status should distinguish reserve-supported activity from current reaction activity")
    _check_ledgers(result, "stored-energy support")


func _test_empty_patch_cannot_self_start() -> void:
    var state := _base_state({
        "electron_donor_mol": 10.0,
        "electron_acceptor_mol": 10.0,
        "biomass_c_mol": 0.0,
        "stored_energy_kj": 100.0,
    })
    var result: Dictionary = Model.advance(state, _base_config(), 1.0)
    _check(bool(result.get("ok", false)), "empty patch should return a valid quiescent result")
    if not bool(result.get("ok", false)):
        return
    _check_close(float(result["flux"]["catabolic_extent_mol"]), 0.0, LEDGER_TOLERANCE, "empty patch must not catalyse metabolism")
    _check_close(float(result["flux"]["growth_c_mol"]), 0.0, LEDGER_TOLERANCE, "empty patch must not spontaneously create biomass")
    _check_close(float(result["state"]["biomass_c_mol"]), 0.0, LEDGER_TOLERANCE, "empty patch biomass remains zero")
    _check(result["status"] == "no_biomass_present", "empty patch state must be explicit")
    _check_ledgers(result, "empty patch")


func _test_starvation_recycles_tracked_material() -> void:
    var state := _base_state({
        "electron_donor_mol": 0.0,
        "electron_acceptor_mol": 0.0,
        "inorganic_carbon_mol": 0.0,
        "limiting_nutrient_mol": 0.0,
        "biomass_c_mol": 10.0,
        "detrital_carbon_mol": 0.0,
        "detrital_nutrient_mol": 0.0,
        "stored_energy_kj": 0.0,
    })
    var config := _base_config({
        "max_catabolic_extent_mol_per_biomass_c_mol_day": 0.0,
        "maintenance_kj_per_biomass_c_mol_day": 10.0,
        "starvation_decay_rate_per_day": 0.2,
        "carbon_recycling_fraction": 0.3,
        "nutrient_recycling_fraction": 0.4,
        "starvation_energy_recovery_fraction": 0.25,
    })
    var result: Dictionary = Model.advance(state, config, 1.0)
    _check(bool(result.get("ok", false)), "starvation case should run")
    if not bool(result.get("ok", false)):
        return

    _check(float(result["flux"]["starvation_biomass_loss_c_mol"]) > 0.0, "unmet maintenance should create biomass loss")
    _check(float(result["state"]["inorganic_carbon_mol"]) > 0.0, "some lost biomass carbon should be recycled")
    _check(float(result["state"]["detrital_carbon_mol"]) > 0.0, "unrecycled carbon should enter detritus")
    _check(float(result["state"]["detrital_nutrient_mol"]) > 0.0, "unrecycled nutrient should enter detritus")
    _check(float(result["state"]["stored_energy_kj"]) > 0.0, "configured starvation-energy recovery should return a bounded reserve")
    _check_ledgers(result, "starvation recycling")


func _test_zero_interval_is_identity() -> void:
    var state := _base_state()
    var result: Dictionary = Model.advance(state, _base_config(), 0.0)
    _check(bool(result.get("ok", false)), "zero interval should be valid")
    if not bool(result.get("ok", false)):
        return
    var next_state: Dictionary = result["state"]
    for key in state:
        _check_close(float(next_state[key]), float(state[key]), LEDGER_TOLERANCE, "zero interval should preserve %s" % key)
    _check_close(float(result["flux"]["catabolic_extent_mol"]), 0.0, LEDGER_TOLERANCE, "zero interval should have no reaction extent")


func _test_repeated_intervals_conserve_ledgers() -> void:
    var state := _base_state({
        "electron_donor_mol": 4.0,
        "electron_acceptor_mol": 5.0,
        "inorganic_carbon_mol": 12.0,
        "limiting_nutrient_mol": 2.0,
        "biomass_c_mol": 0.8,
        "stored_energy_kj": 4.0,
    })
    var config := _base_config({
        "max_catabolic_extent_mol_per_biomass_c_mol_day": 0.15,
        "donor_mol_per_extent": 1.0,
        "acceptor_mol_per_extent": 1.0,
        "reaction_delta_g_kj_per_mol": -35.0,
        "energy_capture_efficiency": 0.42,
        "maintenance_kj_per_biomass_c_mol_day": 0.8,
        "biosynthesis_energy_cost_kj_per_biomass_c_mol": 18.0,
        "biomass_energy_kj_per_c_mol": 9.0,
        "nutrient_mol_per_biomass_c_mol": 0.15,
        "max_specific_growth_rate_per_day": 0.03,
        "starvation_decay_rate_per_day": 0.08,
        "max_stored_energy_kj": 20.0,
    })

    for step in range(100):
        var result: Dictionary = Model.advance(state, config, 0.25)
        _check(bool(result.get("ok", false)), "repeated interval %d should remain valid" % step)
        if not bool(result.get("ok", false)):
            return
        _check_ledgers(result, "repeated interval %d" % step)
        state = result["state"]
        for key in state:
            var value := float(state[key])
            _check(is_finite(value) and value >= -LEDGER_TOLERANCE, "repeated interval %d keeps %s finite/non-negative" % [step, key])


func _test_timestep_convergence_for_specific_growth() -> void:
    var initial_state := _base_state({
        "electron_donor_mol": 100.0,
        "electron_acceptor_mol": 100.0,
        "inorganic_carbon_mol": 100.0,
        "limiting_nutrient_mol": 100.0,
        "biomass_c_mol": 1.0,
        "stored_energy_kj": 0.0,
    })
    var config := _base_config({
        "max_catabolic_extent_mol_per_biomass_c_mol_day": 1.0,
        "max_specific_growth_rate_per_day": 0.2,
        "reaction_delta_g_kj_per_mol": -100.0,
        "energy_capture_efficiency": 0.5,
        "maintenance_kj_per_biomass_c_mol_day": 0.1,
        "biosynthesis_energy_cost_kj_per_biomass_c_mol": 2.0,
        "biomass_energy_kj_per_c_mol": 1.0,
        "nutrient_mol_per_biomass_c_mol": 0.2,
        "starvation_decay_rate_per_day": 0.0,
        "max_stored_energy_kj": 1000.0,
    })

    var coarse: Dictionary = Model.advance(initial_state, config, 1.0)
    var fine_state: Dictionary = initial_state.duplicate(true)
    var fine_valid := true
    for step in range(4):
        var fine_step: Dictionary = Model.advance(fine_state, config, 0.25)
        if not bool(fine_step.get("ok", false)):
            fine_valid = false
            break
        fine_state = fine_step["state"]

    _check(bool(coarse.get("ok", false)), "one-day coarse timestep should be valid")
    _check(fine_valid, "four quarter-day timesteps should be valid")
    if not bool(coarse.get("ok", false)) or not fine_valid:
        return

    var exact_reference := exp(0.2)
    var coarse_biomass := float(coarse["state"]["biomass_c_mol"])
    var fine_biomass := float(fine_state["biomass_c_mol"])
    var coarse_error := absf(coarse_biomass - exact_reference)
    var fine_error := absf(fine_biomass - exact_reference)

    _check(fine_error < coarse_error, "smaller explicit timesteps should reduce error against the constant-specific-growth reference")
    _check(fine_error / exact_reference < 0.01, "four quarter-day steps should remain within one percent of the reference")
    _check(coarse_error / exact_reference < 0.02, "one one-day step should remain within two percent for this bounded fixture")
    _check_ledgers(coarse, "coarse timestep convergence case")
    _check_ledgers({"ledger": Model.advance(initial_state, config, 0.25)["ledger"]}, "first quarter-day timestep convergence case")


func _test_randomized_ledger_closure() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 49021731

    for case_index in range(100):
        var state := _base_state({
            "electron_donor_mol": rng.randf_range(0.0, 25.0),
            "electron_acceptor_mol": rng.randf_range(0.0, 25.0),
            "inorganic_carbon_mol": rng.randf_range(0.0, 20.0),
            "limiting_nutrient_mol": rng.randf_range(0.0, 8.0),
            "biomass_c_mol": rng.randf_range(0.0, 4.0),
            "detrital_carbon_mol": rng.randf_range(0.0, 2.0),
            "detrital_nutrient_mol": rng.randf_range(0.0, 1.0),
            "stored_energy_kj": rng.randf_range(0.0, 30.0),
        })
        var synthesis_cost := rng.randf_range(5.0, 30.0)
        var config := _base_config({
            "max_catabolic_extent_mol_per_biomass_c_mol_day": rng.randf_range(0.0, 1.0),
            "donor_mol_per_extent": rng.randf_range(0.1, 2.0),
            "acceptor_mol_per_extent": rng.randf_range(0.1, 2.0),
            "reaction_delta_g_kj_per_mol": rng.randf_range(-200.0, 10.0),
            "minimum_recoverable_delta_g_kj_per_mol": rng.randf_range(0.0, 2.0),
            "energy_capture_efficiency": rng.randf_range(0.0, 1.0),
            "maintenance_kj_per_biomass_c_mol_day": rng.randf_range(0.0, 5.0),
            "biosynthesis_energy_cost_kj_per_biomass_c_mol": synthesis_cost,
            "biomass_energy_kj_per_c_mol": synthesis_cost * rng.randf_range(0.0, 1.0),
            "nutrient_mol_per_biomass_c_mol": rng.randf_range(0.0, 1.0),
            "max_specific_growth_rate_per_day": rng.randf_range(0.0, 1.0),
            "starvation_decay_rate_per_day": rng.randf_range(0.0, 0.5),
            "carbon_recycling_fraction": rng.randf_range(0.0, 1.0),
            "nutrient_recycling_fraction": rng.randf_range(0.0, 1.0),
            "starvation_energy_recovery_fraction": rng.randf_range(0.0, 1.0),
            "max_stored_energy_kj": rng.randf_range(0.0, 50.0),
        })
        var delta_days := rng.randf_range(0.01, 2.0)
        var result: Dictionary = Model.advance(state, config, delta_days)
        _check(bool(result.get("ok", false)), "randomized ledger case %d should be valid" % case_index)
        if not bool(result.get("ok", false)):
            continue
        _check_ledgers(result, "randomized case %d" % case_index)
        var next_state: Dictionary = result["state"]
        for key in next_state:
            var value := float(next_state[key])
            _check(is_finite(value) and value >= -LEDGER_TOLERANCE, "randomized case %d keeps %s finite/non-negative" % [case_index, key])


func _test_inputs_are_not_mutated() -> void:
    var state := _base_state()
    var config := _base_config()
    var state_before: Dictionary = state.duplicate(true)
    var config_before: Dictionary = config.duplicate(true)
    Model.advance(state, config, 1.0)
    _check(state == state_before, "advance must not mutate caller state")
    _check(config == config_before, "advance must not mutate caller config")


func _test_invalid_state_and_config_are_rejected() -> void:
    var invalid_state := _base_state({"electron_donor_mol": -1.0})
    var state_result: Dictionary = Model.advance(invalid_state, _base_config(), 1.0)
    _check(not bool(state_result.get("ok", false)), "negative resource stock must be rejected")

    var invalid_config := _base_config({"energy_capture_efficiency": 1.1})
    var config_result: Dictionary = Model.advance(_base_state(), invalid_config, 1.0)
    _check(not bool(config_result.get("ok", false)), "capture efficiency greater than one must be rejected")

    var delta_result: Dictionary = Model.advance(_base_state(), _base_config(), -1.0)
    _check(not bool(delta_result.get("ok", false)), "negative simulation interval must be rejected")

    var overflow_config := _base_config({"reaction_delta_g_kj_per_mol": -1.0e308})
    var overflow_result: Dictionary = Model.advance(_base_state(), overflow_config, 10.0)
    _check(not bool(overflow_result.get("ok", false)), "non-finite derived ledger values must be rejected")


func _base_state(overrides: Dictionary = {}) -> Dictionary:
    var result := {
        "electron_donor_mol": 10.0,
        "electron_acceptor_mol": 10.0,
        "inorganic_carbon_mol": 10.0,
        "limiting_nutrient_mol": 10.0,
        "biomass_c_mol": 1.0,
        "detrital_carbon_mol": 0.0,
        "detrital_nutrient_mol": 0.0,
        "stored_energy_kj": 0.0,
    }
    for key in overrides:
        result[key] = overrides[key]
    return result


func _base_config(overrides: Dictionary = {}) -> Dictionary:
    var result := {
        "max_catabolic_extent_mol_per_biomass_c_mol_day": 5.0,
        "donor_mol_per_extent": 1.0,
        "acceptor_mol_per_extent": 1.0,
        "reaction_delta_g_kj_per_mol": -100.0,
        "minimum_recoverable_delta_g_kj_per_mol": 0.0,
        "energy_capture_efficiency": 0.5,
        "maintenance_kj_per_biomass_c_mol_day": 1.0,
        "biosynthesis_energy_cost_kj_per_biomass_c_mol": 20.0,
        "biomass_energy_kj_per_c_mol": 10.0,
        "nutrient_mol_per_biomass_c_mol": 0.2,
        "max_specific_growth_rate_per_day": 2.0,
        "starvation_decay_rate_per_day": 0.2,
        "carbon_recycling_fraction": 0.3,
        "nutrient_recycling_fraction": 0.4,
        "starvation_energy_recovery_fraction": 0.25,
        "max_stored_energy_kj": 100.0,
    }
    for key in overrides:
        result[key] = overrides[key]
    return result


func _check_ledgers(result: Dictionary, label: String) -> void:
    var ledger: Dictionary = result["ledger"]
    _check(absf(float(ledger["carbon_residual_mol"])) <= LEDGER_TOLERANCE, "%s carbon ledger closes" % label)
    _check(absf(float(ledger["nutrient_residual_mol"])) <= LEDGER_TOLERANCE, "%s nutrient ledger closes" % label)
    _check(absf(float(ledger["energy_residual_kj"])) <= LEDGER_TOLERANCE, "%s usable-energy/biomass ledger closes" % label)


func _check_close(actual: float, expected: float, tolerance: float, label: String) -> void:
    _check(absf(actual - expected) <= tolerance, "%s (expected %.9f, got %.9f)" % [label, expected, actual])


func _check(condition: bool, label: String) -> void:
    _checks += 1
    if condition:
        return
    _failures += 1
    push_error("FAIL: " + label)
