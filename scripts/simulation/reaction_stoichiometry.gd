extends RefCounted
class_name SeedriftReactionStoichiometry
## Data-only elemental/charge-balanced reaction helper.
##
## Reaction definition:
## {
##   "reactants": {"CH4": 1.0, "O2": 2.0},
##   "products": {"CO2": 1.0, "H2O": 2.0}
## }
##
## Species catalog:
## {
##   "CH4": {"elements": {"C": 1.0, "H": 4.0}, "charge": 0.0},
##   "O2": {"elements": {"O": 2.0}, "charge": 0.0}
## }
##
## All coefficients are positive molar stoichiometric coefficients. Internally,
## products minus reactants form the net stoichiometric coefficient. Species on
## both sides cancel, so catalysts are not spuriously consumed.
##
## This class validates balance and applies inventory changes only. It does not
## calculate equilibrium, kinetics, activities, chemical potentials or delta-G.
## The caller must supply condition-aware thermodynamics and decide direction.

const DEFAULT_BALANCE_TOLERANCE := 0.000000001
const DEFAULT_INVENTORY_TOLERANCE := 0.000000001


static func validate_reaction(
    reaction: Dictionary,
    species_catalog: Dictionary,
    tolerance: float = DEFAULT_BALANCE_TOLERANCE
) -> Dictionary:
    if not is_finite(tolerance) or tolerance < 0.0:
        return _failure("balance tolerance must be finite and non-negative")

    if not reaction.has("reactants") or typeof(reaction["reactants"]) != TYPE_DICTIONARY:
        return _failure("reaction.reactants must be a dictionary")
    if not reaction.has("products") or typeof(reaction["products"]) != TYPE_DICTIONARY:
        return _failure("reaction.products must be a dictionary")

    var reactants: Dictionary = reaction["reactants"]
    var products: Dictionary = reaction["products"]
    if reactants.is_empty() or products.is_empty():
        return _failure("reaction must define at least one reactant and one product")

    var net: Dictionary = {}
    var participant_errors: Array[String] = []

    _accumulate_side(reactants, -1.0, species_catalog, net, participant_errors)
    _accumulate_side(products, 1.0, species_catalog, net, participant_errors)
    if not participant_errors.is_empty():
        return {
            "ok": false,
            "error": _join_errors(participant_errors),
            "errors": participant_errors,
        }

    var element_residuals: Dictionary = {}
    var charge_residual := 0.0
    for species_id in net:
        var coefficient := float(net[species_id])
        if absf(coefficient) <= tolerance:
            continue
        var record: Dictionary = species_catalog[species_id]
        var elements: Dictionary = record["elements"]
        for element_id in elements:
            var element := str(element_id)
            var atom_count := float(elements[element_id])
            var contribution := coefficient * atom_count
            var updated_residual := float(element_residuals.get(element, 0.0)) + contribution
            if not is_finite(contribution) or not is_finite(updated_residual):
                return _failure("element-balance calculation overflowed for %s" % element)
            element_residuals[element] = updated_residual
        var charge_contribution := coefficient * float(record["charge"])
        var updated_charge_residual := charge_residual + charge_contribution
        if not is_finite(charge_contribution) or not is_finite(updated_charge_residual):
            return _failure("charge-balance calculation overflowed")
        charge_residual = updated_charge_residual

    var imbalance_errors: Array[String] = []
    for element in element_residuals:
        var residual := float(element_residuals[element])
        if absf(residual) > tolerance:
            imbalance_errors.append("element %s is imbalanced by %s mol-atoms per extent" % [element, str(residual)])
    if absf(charge_residual) > tolerance:
        imbalance_errors.append("charge is imbalanced by %s mol-charge per extent" % str(charge_residual))

    if not imbalance_errors.is_empty():
        return {
            "ok": false,
            "error": _join_errors(imbalance_errors),
            "errors": imbalance_errors,
            "element_residuals": element_residuals,
            "charge_residual": charge_residual,
            "net_stoichiometry": net,
        }

    return {
        "ok": true,
        "element_residuals": element_residuals,
        "charge_residual": charge_residual,
        "net_stoichiometry": net,
    }


static func maximum_extent(
    reaction: Dictionary,
    species_catalog: Dictionary,
    inventories_mol: Dictionary,
    extent_capacity_mol: float,
    inventory_tolerance: float = DEFAULT_INVENTORY_TOLERANCE
) -> Dictionary:
    var validation := validate_reaction(reaction, species_catalog)
    if not bool(validation.get("ok", false)):
        return validation

    if not is_finite(extent_capacity_mol) or extent_capacity_mol < 0.0:
        return _failure("extent capacity must be finite and non-negative")
    if not is_finite(inventory_tolerance) or inventory_tolerance < 0.0:
        return _failure("inventory tolerance must be finite and non-negative")

    var net: Dictionary = validation["net_stoichiometry"]
    var extent := extent_capacity_mol
    var limiting_species := ""
    var has_consumed_species := false

    for species_id in net:
        var coefficient := float(net[species_id])
        if coefficient >= -DEFAULT_BALANCE_TOLERANCE:
            continue
        has_consumed_species = true
        if not inventories_mol.has(species_id):
            return _failure("inventory is missing consumed species: %s" % species_id)

        var inventory_value = inventories_mol[species_id]
        if (typeof(inventory_value) != TYPE_FLOAT and typeof(inventory_value) != TYPE_INT):
            return _failure("inventory for %s must be numeric" % species_id)
        var inventory := float(inventory_value)
        if not is_finite(inventory) or inventory < 0.0:
            return _failure("inventory for %s must be finite and non-negative" % species_id)

        var species_limit := inventory / -coefficient
        if species_limit < extent:
            extent = species_limit
            limiting_species = species_id

    if not has_consumed_species:
        return _failure("reaction has no net-consumed species; finite extent cannot be inventory-limited")

    return {
        "ok": true,
        "maximum_extent_mol": maxf(0.0, extent),
        "limiting_species": limiting_species,
        "net_stoichiometry": net,
    }


static func apply_extent(
    reaction: Dictionary,
    species_catalog: Dictionary,
    inventories_mol: Dictionary,
    extent_mol: float,
    inventory_tolerance: float = DEFAULT_INVENTORY_TOLERANCE
) -> Dictionary:
    var validation := validate_reaction(reaction, species_catalog)
    if not bool(validation.get("ok", false)):
        return validation

    if not is_finite(extent_mol) or extent_mol < 0.0:
        return _failure("reaction extent must be finite and non-negative")
    if not is_finite(inventory_tolerance) or inventory_tolerance < 0.0:
        return _failure("inventory tolerance must be finite and non-negative")

    var net: Dictionary = validation["net_stoichiometry"]
    var has_consumed_species := false
    for species_id in net:
        if float(net[species_id]) < -DEFAULT_BALANCE_TOLERANCE:
            has_consumed_species = true
            break
    if not has_consumed_species:
        return _failure("reaction has no net-consumed species; no finite forward application exists")

    var next_inventories: Dictionary = inventories_mol.duplicate(true)
    var species_delta: Dictionary = {}

    # Validate all represented participant stocks before changing any result.
    # Product inventories are optional (a product may not exist yet), but when
    # present they must still be valid finite non-negative quantities.
    # Small numerical overdraws within tolerance are clamped at the whole
    # reaction-extent level so every species retains the same stoichiometric ratio.
    var maximum_feasible_extent := INF
    var largest_consumed_coefficient := 0.0
    var limiting_species := ""
    for species_id in net:
        var coefficient := float(net[species_id])
        if inventories_mol.has(species_id):
            var value = inventories_mol[species_id]
            if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
                return _failure("inventory for %s must be numeric" % species_id)
            var available := float(value)
            if not is_finite(available) or available < 0.0:
                return _failure("inventory for %s must be finite and non-negative" % species_id)

        if coefficient >= -DEFAULT_BALANCE_TOLERANCE:
            continue
        if not inventories_mol.has(species_id):
            return _failure("inventory is missing consumed species: %s" % species_id)
        var available := float(inventories_mol[species_id])
        var species_extent_limit := available / -coefficient
        if species_extent_limit < maximum_feasible_extent:
            maximum_feasible_extent = species_extent_limit
            limiting_species = species_id
        largest_consumed_coefficient = maxf(largest_consumed_coefficient, -coefficient)

    var extent_tolerance := inventory_tolerance / largest_consumed_coefficient
    if extent_mol > maximum_feasible_extent + extent_tolerance:
        return _failure("insufficient inventory for %s: requested extent %s mol exceeds maximum feasible extent %s mol" % [
            limiting_species, str(extent_mol), str(maximum_feasible_extent)
        ])

    var applied_extent := minf(extent_mol, maximum_feasible_extent)
    for species_id in net:
        var delta := float(net[species_id]) * applied_extent
        var current := float(next_inventories.get(species_id, 0.0))
        var updated := current + delta
        if not is_finite(updated):
            return _failure("inventory calculation overflowed for %s" % species_id)
        if updated < -inventory_tolerance:
            return _failure("inventory would become negative for %s" % species_id)
        next_inventories[species_id] = maxf(0.0, updated)
        species_delta[species_id] = delta

    return {
        "ok": true,
        "inventories_mol": next_inventories,
        "species_delta_mol": species_delta,
        "extent_mol": applied_extent,
        "requested_extent_mol": extent_mol,
        "extent_clamped_to_inventory": applied_extent < extent_mol,
        "net_stoichiometry": net,
    }


static func _accumulate_side(
    side: Dictionary,
    sign: float,
    species_catalog: Dictionary,
    net: Dictionary,
    errors: Array[String]
) -> void:
    for raw_species_id in side:
        var species_id := str(raw_species_id)
        if species_id.is_empty():
            errors.append("reaction contains an empty species identifier")
            continue
        var raw_coefficient = side[raw_species_id]
        if typeof(raw_coefficient) != TYPE_FLOAT and typeof(raw_coefficient) != TYPE_INT:
            errors.append("stoichiometric coefficient for %s must be numeric" % species_id)
            continue
        var coefficient := float(raw_coefficient)
        if not is_finite(coefficient) or coefficient <= 0.0:
            errors.append("stoichiometric coefficient for %s must be finite and positive" % species_id)
            continue
        if not species_catalog.has(species_id):
            errors.append("species catalog is missing %s" % species_id)
            continue

        var record = species_catalog[species_id]
        if typeof(record) != TYPE_DICTIONARY:
            errors.append("species record for %s must be a dictionary" % species_id)
            continue
        if not record.has("elements") or typeof(record["elements"]) != TYPE_DICTIONARY:
            errors.append("species %s must define elemental composition" % species_id)
            continue
        if not record.has("charge"):
            errors.append("species %s must define net charge" % species_id)
            continue

        var charge_value = record["charge"]
        if typeof(charge_value) != TYPE_FLOAT and typeof(charge_value) != TYPE_INT:
            errors.append("charge for %s must be numeric" % species_id)
            continue
        if not is_finite(float(charge_value)):
            errors.append("charge for %s must be finite" % species_id)
            continue

        var elements: Dictionary = record["elements"]
        var valid_elements := true
        var has_positive_atom_count := false
        for raw_element_id in elements:
            var element_id := str(raw_element_id)
            var atom_value = elements[raw_element_id]
            if element_id.is_empty() or (typeof(atom_value) != TYPE_FLOAT and typeof(atom_value) != TYPE_INT):
                errors.append("elemental composition for %s contains an invalid element/count" % species_id)
                valid_elements = false
                continue
            var atom_count := float(atom_value)
            if not is_finite(atom_count) or atom_count < 0.0:
                errors.append("element count for %s/%s must be finite and non-negative" % [species_id, element_id])
                valid_elements = false
            elif atom_count > 0.0:
                has_positive_atom_count = true
        if not valid_elements:
            continue
        if not has_positive_atom_count and absf(float(charge_value)) <= DEFAULT_BALANCE_TOLERANCE:
            errors.append("species %s must define a positive atom count or a non-zero charge" % species_id)
            continue

        var updated_net_coefficient := float(net.get(species_id, 0.0)) + sign * coefficient
        if not is_finite(updated_net_coefficient):
            errors.append("net stoichiometric coefficient overflowed for %s" % species_id)
            continue
        net[species_id] = updated_net_coefficient


static func _failure(message: String) -> Dictionary:
    return {"ok": false, "error": message, "errors": [message]}


static func _join_errors(errors: Array[String]) -> String:
    var combined := ""
    for message in errors:
        if not combined.is_empty():
            combined += "; "
        combined += message
    return combined
