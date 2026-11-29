extends RefCounted
class_name SeedriftChemotrophicHabitatPatchModel
## Data-only reference model for one chemically powered habitat patch.
##
## This is a prototype, not a production ecosystem system. It has no Node,
## SceneTree, renderer, physics, save-manager, or Kharon-world dependencies.
##
## IMPORTANT MODEL BOUNDARIES:
## - reaction_delta_g_kj_per_mol is the SIGNED actual Gibbs energy (kJ per
##   mole of reaction extent) supplied by an external chemistry calculation.
##   Negative values are exergonic. This model does not calculate activities,
##   equilibrium quotients, temperature/pressure corrections, or speciation.
## - Donor and acceptor inventories are limiting resource pools. Their detailed
##   reaction products and full elemental stoichiometry are not represented.
## - Carbon and one selected limiting nutrient are tracked in biomass, dissolved
##   pools, and detritus. This is not a complete planetary biogeochemistry model.
## - All rates and parameters are caller-supplied; defaults are not Kharon canon.

const STATE_FIELDS: Array[String] = [
    "electron_donor_mol",
    "electron_acceptor_mol",
    "inorganic_carbon_mol",
    "limiting_nutrient_mol",
    "biomass_c_mol",
    "detrital_carbon_mol",
    "detrital_nutrient_mol",
    "stored_energy_kj",
]

const NONNEGATIVE_CONFIG_FIELDS: Array[String] = [
    "max_catabolic_extent_mol_per_biomass_c_mol_day",
    "donor_mol_per_extent",
    "acceptor_mol_per_extent",
    "minimum_recoverable_delta_g_kj_per_mol",
    "maintenance_kj_per_biomass_c_mol_day",
    "biosynthesis_energy_cost_kj_per_biomass_c_mol",
    "biomass_energy_kj_per_c_mol",
    "nutrient_mol_per_biomass_c_mol",
    "max_specific_growth_rate_per_day",
    "starvation_decay_rate_per_day",
    "max_stored_energy_kj",
]

const FRACTION_CONFIG_FIELDS: Array[String] = [
    "energy_capture_efficiency",
    "carbon_recycling_fraction",
    "nutrient_recycling_fraction",
    "starvation_energy_recovery_fraction",
]

const EPSILON := 0.000000001


## Advance one bounded interval for the explicitly tracked patch pools.
##
## delta_days is simulation time, not wall-clock time.
## The input dictionaries are never mutated.
##
## Returns:
## {
##   "ok": bool,
##   "state": updated state dictionary,
##   "flux": named interval flows,
##   "ledger": carbon/nutrient/usable-energy residuals,
##   "status": explanatory state
## }
static func advance(state: Dictionary, config: Dictionary, delta_days: float) -> Dictionary:
    var validation_error := _validate_state(state)
    if not validation_error.is_empty():
        return {"ok": false, "error": validation_error}

    validation_error = _validate_config(config)
    if not validation_error.is_empty():
        return {"ok": false, "error": validation_error}

    if not is_finite(delta_days) or delta_days < 0.0:
        return {"ok": false, "error": "delta_days must be finite and non-negative"}

    var next_state: Dictionary = state.duplicate(true)
    for key in STATE_FIELDS:
        next_state[key] = float(state[key])

    var initial_biomass := float(state["biomass_c_mol"])
    var delta_g := float(config["reaction_delta_g_kj_per_mol"])
    var minimum_recoverable := float(config["minimum_recoverable_delta_g_kj_per_mol"])
    var reaction_is_exergonic := delta_g < -minimum_recoverable

    # This reduced model represents biologically catalysed metabolism, not an
    # abiotic reactor. An empty patch cannot spontaneously invent its first cell.
    var reaction_extent := 0.0
    if reaction_is_exergonic and delta_days > 0.0 and initial_biomass > EPSILON:
        var rate_limit := float(config["max_catabolic_extent_mol_per_biomass_c_mol_day"]) * initial_biomass * delta_days
        var donor_limit := float(state["electron_donor_mol"]) / float(config["donor_mol_per_extent"])
        var acceptor_limit := float(state["electron_acceptor_mol"]) / float(config["acceptor_mol_per_extent"])
        reaction_extent = minf(rate_limit, minf(donor_limit, acceptor_limit))

    var donor_consumed := reaction_extent * float(config["donor_mol_per_extent"])
    var acceptor_consumed := reaction_extent * float(config["acceptor_mol_per_extent"])
    var gross_chemical_energy := reaction_extent * maxf(0.0, -delta_g)
    var captured_energy := gross_chemical_energy * float(config["energy_capture_efficiency"])
    var capture_loss := gross_chemical_energy - captured_energy

    var initial_biomass_energy := initial_biomass * float(config["biomass_energy_kj_per_c_mol"])
    var energy_available := float(state["stored_energy_kj"]) + captured_energy

    # Maintenance is paid before any new biomass is synthesized.
    var maintenance_demand := initial_biomass * float(config["maintenance_kj_per_biomass_c_mol_day"]) * delta_days
    var maintenance_paid := minf(maintenance_demand, energy_available)
    var maintenance_unmet := maxf(0.0, maintenance_demand - maintenance_paid)
    var maintenance_unmet_fraction := 0.0
    if maintenance_demand > EPSILON:
        maintenance_unmet_fraction = clampf(maintenance_unmet / maintenance_demand, 0.0, 1.0)

    # Starvation damage is a bounded exponential response to unmet maintenance.
    # Decayed biomass is transferred to dissolved or detrital C/nutrient pools.
    var decay_exponent := float(config["starvation_decay_rate_per_day"]) * maintenance_unmet_fraction * delta_days
    var biomass_after_starvation := initial_biomass * exp(-decay_exponent)
    var starvation_biomass_loss := maxf(0.0, initial_biomass - biomass_after_starvation)

    var nutrient_ratio := float(config["nutrient_mol_per_biomass_c_mol"])
    var recycled_carbon := starvation_biomass_loss * float(config["carbon_recycling_fraction"])
    var detrital_carbon_added := starvation_biomass_loss - recycled_carbon
    var starvation_nutrient_total := starvation_biomass_loss * nutrient_ratio
    var recycled_nutrient := starvation_nutrient_total * float(config["nutrient_recycling_fraction"])
    var detrital_nutrient_added := starvation_nutrient_total - recycled_nutrient

    var carbon_available := float(state["inorganic_carbon_mol"]) + recycled_carbon
    var nutrient_available := float(state["limiting_nutrient_mol"]) + recycled_nutrient
    var energy_after_maintenance := maxf(0.0, energy_available - maintenance_paid)

    # Growth is limited independently by energy, carbon, nutrient, and rate.
    var biosynthesis_cost := float(config["biosynthesis_energy_cost_kj_per_biomass_c_mol"])
    var growth_energy_limit := energy_after_maintenance / biosynthesis_cost
    var growth_carbon_limit := carbon_available
    var growth_nutrient_limit := INF
    if nutrient_ratio > EPSILON:
        growth_nutrient_limit = nutrient_available / nutrient_ratio

    # First-order specific-growth cap; use smaller simulation intervals and
    # timestep-convergence tests when calibrating strongly growing populations.
    var growth_rate_limit := float(config["max_specific_growth_rate_per_day"]) * biomass_after_starvation * delta_days
    var growth_c_mol := 0.0
    if initial_biomass > EPSILON:
        growth_c_mol = minf(
            growth_rate_limit,
            minf(growth_energy_limit, minf(growth_carbon_limit, growth_nutrient_limit))
        )
    growth_c_mol = maxf(0.0, growth_c_mol)

    var biosynthesis_energy := growth_c_mol * biosynthesis_cost
    var biomass_energy_added := growth_c_mol * float(config["biomass_energy_kj_per_c_mol"])
    var biosynthesis_energy_dissipated := maxf(0.0, biosynthesis_energy - biomass_energy_added)

    var starvation_energy_total := starvation_biomass_loss * float(config["biomass_energy_kj_per_c_mol"])
    var starvation_energy_recovered := starvation_energy_total * float(config["starvation_energy_recovery_fraction"])
    var starvation_energy_dissipated := starvation_energy_total - starvation_energy_recovered

    var energy_before_reserve_cap := energy_after_maintenance - biosynthesis_energy + starvation_energy_recovered
    var max_reserve := float(config["max_stored_energy_kj"])
    var ending_reserve := minf(max_reserve, maxf(0.0, energy_before_reserve_cap))
    var reserve_overflow := maxf(0.0, energy_before_reserve_cap - ending_reserve)

    # Apply the balanced C and limiting-nutrient ledgers.
    var final_biomass := biomass_after_starvation + growth_c_mol
    var final_carbon := carbon_available - growth_c_mol
    var final_nutrient := nutrient_available - (growth_c_mol * nutrient_ratio)
    var final_detrital_carbon := float(state["detrital_carbon_mol"]) + detrital_carbon_added
    var final_detrital_nutrient := float(state["detrital_nutrient_mol"]) + detrital_nutrient_added

    next_state["electron_donor_mol"] = maxf(0.0, float(state["electron_donor_mol"]) - donor_consumed)
    next_state["electron_acceptor_mol"] = maxf(0.0, float(state["electron_acceptor_mol"]) - acceptor_consumed)
    next_state["inorganic_carbon_mol"] = maxf(0.0, final_carbon)
    next_state["limiting_nutrient_mol"] = maxf(0.0, final_nutrient)
    next_state["biomass_c_mol"] = maxf(0.0, final_biomass)
    next_state["detrital_carbon_mol"] = maxf(0.0, final_detrital_carbon)
    next_state["detrital_nutrient_mol"] = maxf(0.0, final_detrital_nutrient)
    next_state["stored_energy_kj"] = ending_reserve

    var carbon_before := float(state["inorganic_carbon_mol"]) + initial_biomass + float(state["detrital_carbon_mol"])
    var carbon_after := float(next_state["inorganic_carbon_mol"]) + float(next_state["biomass_c_mol"]) + float(next_state["detrital_carbon_mol"])
    var nutrient_before := float(state["limiting_nutrient_mol"]) + (initial_biomass * nutrient_ratio) + float(state["detrital_nutrient_mol"])
    var nutrient_after := float(next_state["limiting_nutrient_mol"]) + (float(next_state["biomass_c_mol"]) * nutrient_ratio) + float(next_state["detrital_nutrient_mol"])

    var energy_before := float(state["stored_energy_kj"]) + initial_biomass_energy + gross_chemical_energy
    var energy_after := (
        float(next_state["stored_energy_kj"])
        + (float(next_state["biomass_c_mol"]) * float(config["biomass_energy_kj_per_c_mol"]))
        + capture_loss
        + maintenance_paid
        + biosynthesis_energy_dissipated
        + starvation_energy_dissipated
        + reserve_overflow
    )

    var flux := {
        "catabolic_extent_mol": reaction_extent,
        "electron_donor_consumed_mol": donor_consumed,
        "electron_acceptor_consumed_mol": acceptor_consumed,
        "gross_chemical_energy_kj": gross_chemical_energy,
        "captured_energy_kj": captured_energy,
        "capture_loss_kj": capture_loss,
        "maintenance_demand_kj": maintenance_demand,
        "maintenance_paid_kj": maintenance_paid,
        "maintenance_unmet_kj": maintenance_unmet,
        "starvation_biomass_loss_c_mol": starvation_biomass_loss,
        "starvation_carbon_recycled_mol": recycled_carbon,
        "starvation_carbon_to_detritus_mol": detrital_carbon_added,
        "starvation_nutrient_recycled_mol": recycled_nutrient,
        "starvation_nutrient_to_detritus_mol": detrital_nutrient_added,
        "growth_c_mol": growth_c_mol,
        "growth_carbon_consumed_mol": growth_c_mol,
        "growth_nutrient_consumed_mol": growth_c_mol * nutrient_ratio,
        "biosynthesis_energy_kj": biosynthesis_energy,
        "biosynthesis_energy_dissipated_kj": biosynthesis_energy_dissipated,
        "starvation_energy_recovered_kj": starvation_energy_recovered,
        "starvation_energy_dissipated_kj": starvation_energy_dissipated,
        "reserve_overflow_dissipated_kj": reserve_overflow,
        "ending_stored_energy_kj": ending_reserve,
    }

    var status := "active"
    if initial_biomass <= EPSILON:
        status = "no_biomass_present"
    elif maintenance_unmet > EPSILON:
        status = "maintenance_limited"
    elif reaction_extent <= EPSILON:
        if growth_c_mol > EPSILON or maintenance_paid > EPSILON:
            status = "reserve_supported_no_current_reaction"
        else:
            status = "no_exergonic_reaction_available"
    elif growth_c_mol <= EPSILON:
        status = "growth_resource_limited"

    var ledger := {
        "carbon_before_mol": carbon_before,
        "carbon_after_mol": carbon_after,
        "carbon_residual_mol": carbon_before - carbon_after,
        "nutrient_before_mol": nutrient_before,
        "nutrient_after_mol": nutrient_after,
        "nutrient_residual_mol": nutrient_before - nutrient_after,
        "energy_before_kj": energy_before,
        "energy_after_kj": energy_after,
        "energy_residual_kj": energy_before - energy_after,
    }

    for key in STATE_FIELDS:
        if not is_finite(float(next_state[key])):
            return {"ok": false, "error": "calculated state overflowed finite range: %s" % key}
    for key in flux:
        if not is_finite(float(flux[key])):
            return {"ok": false, "error": "calculated flux overflowed finite range: %s" % key}
    for key in ledger:
        if not is_finite(float(ledger[key])):
            return {"ok": false, "error": "calculated ledger overflowed finite range: %s" % key}

    return {
        "ok": true,
        "status": status,
        "state": next_state,
        "flux": flux,
        "ledger": ledger,
    }


static func _validate_state(state: Dictionary) -> String:
    for key in STATE_FIELDS:
        if not state.has(key):
            return "state is missing required field: %s" % key
        var value = state[key]
        if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
            return "state field %s must be numeric" % key
        var number := float(value)
        if not is_finite(number) or number < 0.0:
            return "state field %s must be finite and non-negative" % key
    return ""


static func _validate_config(config: Dictionary) -> String:
    var required_fields := NONNEGATIVE_CONFIG_FIELDS.duplicate()
    required_fields.append_array(FRACTION_CONFIG_FIELDS)
    required_fields.append("reaction_delta_g_kj_per_mol")

    for key in required_fields:
        if not config.has(key):
            return "config is missing required field: %s" % key
        var value = config[key]
        if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
            return "config field %s must be numeric" % key
        if not is_finite(float(value)):
            return "config field %s must be finite" % key

    for key in NONNEGATIVE_CONFIG_FIELDS:
        if float(config[key]) < 0.0:
            return "config field %s must be non-negative" % key

    for key in FRACTION_CONFIG_FIELDS:
        var fraction := float(config[key])
        if fraction < 0.0 or fraction > 1.0:
            return "config field %s must be between 0 and 1" % key

    if float(config["donor_mol_per_extent"]) <= 0.0:
        return "donor_mol_per_extent must be greater than zero"
    if float(config["acceptor_mol_per_extent"]) <= 0.0:
        return "acceptor_mol_per_extent must be greater than zero"
    if float(config["biosynthesis_energy_cost_kj_per_biomass_c_mol"]) <= 0.0:
        return "biosynthesis energy cost must be greater than zero"
    if float(config["biomass_energy_kj_per_c_mol"]) > float(config["biosynthesis_energy_cost_kj_per_biomass_c_mol"]):
        return "biomass energy content cannot exceed biosynthesis energy cost in this prototype"

    return ""
