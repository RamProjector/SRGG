extends SceneTree
## Finite resource stock, regional flora registration, and active moth pollen tests.

const ResourceScript = preload("res://scripts/world/resource_node.gd")
const MothScript = preload("res://scripts/creatures/lumen_moth.gd")

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var region_simulation := root.get_node_or_null("RegionSimulation")
	_check(region_simulation != null, "resource_region_dependency", "RegionSimulation autoload is required for resource accounting")
	if region_simulation == null:
		_finish()
		return

	var species_id: StringName = &"resource_pollination_test_flora"
	var resource_a: Node3D = ResourceScript.new()
	resource_a.name = "ResourcePollinationA"
	resource_a.set("flora_species_id", species_id)
	resource_a.set("charges", 2)
	resource_a.set("nectar_capacity", 5.0)
	resource_a.set("nectar_regen_per_second", 0.0)
	root.add_child(resource_a)

	var region_key := String(region_simulation.call("region_key_for_position", resource_a.global_position))
	var flora_before := int(region_simulation.call("get_flora_population", region_key, species_id))
	_check(flora_before >= 1, "resource_registers_once", "Active authored resource was not registered in regional flora")

	var collected_first := float(resource_a.call("collect_nectar", 2.0))
	var reserve_after_first := float(resource_a.get("nectar_reserve"))
	_check(is_equal_approx(collected_first, 2.0) and is_equal_approx(reserve_after_first, 3.0), "resource_nectar_partial_withdrawal", "Nectar withdrawal did not subtract the exact available amount")
	var collected_remainder := float(resource_a.call("collect_nectar", 10.0))
	_check(is_equal_approx(collected_remainder, 3.0) and not bool(resource_a.call("has_nectar")), "resource_nectar_clamps_to_stock", "Nectar withdrawal exceeded the finite local reserve")
	_check(is_equal_approx(float(resource_a.call("collect_nectar", 1.0)), 0.0), "resource_empty_nectar_is_noop", "Empty nectar reserve returned a positive amount")

	_check(bool(resource_a.call("graze", 1)) and int(resource_a.get("charges")) == 1, "resource_grazing_consumes_charge", "Grazer harvest did not consume exactly one finite charge")
	_check(bool(resource_a.call("graze", 100)) and bool(resource_a.call("is_depleted")), "resource_grazing_depletes", "Harvesting the remaining stock did not deplete the resource")
	_check(not bool(resource_a.call("graze", 1)), "resource_depleted_grazing_noop", "A depleted resource accepted another grazing transaction")
	_check(not bool(resource_a.call("has_nectar")), "resource_depletion_removes_nectar", "Depleted resource remained available as a nectar source")
	var flora_depleted := int(region_simulation.call("get_flora_population", region_key, species_id))
	_check(flora_depleted == flora_before - 1, "resource_depletion_unregisters_once", "Depletion did not remove exactly one authored flora registration")

	resource_a.call("restore_persistence_state", {"charges": 1, "max_charges": 2, "depleted": false, "nectar_reserve": 2.0})
	var flora_restored := int(region_simulation.call("get_flora_population", region_key, species_id))
	resource_a.call("restore_persistence_state", {"charges": 1, "max_charges": 2, "depleted": false, "nectar_reserve": 2.0})
	var flora_after_repeat_restore := int(region_simulation.call("get_flora_population", region_key, species_id))
	_check(flora_restored == flora_depleted + 1 and flora_after_repeat_restore == flora_restored, "resource_restore_registration_idempotent", "Repeated active-state restoration duplicated regional flora registration")
	resource_a.call("graze", 100)
	resource_a.call("_regrow")
	_check(int(resource_a.get("charges")) == 2 and is_equal_approx(float(resource_a.get("nectar_reserve")), 5.0), "resource_regrowth_restores_local_stocks", "Regrowth did not restore configured charge and nectar capacities")
	_check(int(region_simulation.call("get_flora_population", region_key, species_id)) == flora_restored, "resource_regrowth_does_not_duplicate_identity", "Regrowth registered an already-active resource a second time")

	var donor_a: Node3D = ResourceScript.new()
	donor_a.name = "PollinationDonorA"
	donor_a.set("flora_species_id", &"pollination_fern")
	var donor_b: Node3D = ResourceScript.new()
	donor_b.name = "PollinationDonorB"
	donor_b.set("flora_species_id", &"pollination_fern")
	var other_species: Node3D = ResourceScript.new()
	other_species.name = "PollinationOtherSpecies"
	other_species.set("flora_species_id", &"silver_reed")
	root.add_child(donor_a)
	root.add_child(donor_b)
	root.add_child(other_species)

	var moth: Node3D = MothScript.new()
	moth.name = "PollinationRegressionMoth"
	root.add_child(moth)
	var pollen_region := String(region_simulation.call("region_key_for_position", donor_a.global_position))
	var initial_seed_bank := float(region_simulation.call("get_seed_bank", pollen_region, &"pollination_fern"))
	moth.call("_pollinate_from_resource", donor_a)
	_check(is_equal_approx(float(region_simulation.call("get_seed_bank", pollen_region, &"pollination_fern")), initial_seed_bank), "first_visit_only_loads_pollen", "First same-species visit incorrectly deposited seed-bank reserve")
	moth.call("_pollinate_from_resource", donor_b)
	var after_compatible_visit := float(region_simulation.call("get_seed_bank", pollen_region, &"pollination_fern"))
	_check(after_compatible_visit > initial_seed_bank, "same_species_visit_deposits_seed_equivalent", "Second same-species visit did not deposit the current pollen abstraction")
	_check(float(moth.get("_pollination_cooldown")) > 0.0, "pollination_applies_cooldown", "Successful pollen transfer did not apply its cooldown")
	moth.call("_pollinate_from_resource", donor_b)
	_check(is_equal_approx(float(region_simulation.call("get_seed_bank", pollen_region, &"pollination_fern")), after_compatible_visit), "pollination_cooldown_prevents_immediate_repeat", "Repeated immediate visit bypassed the pollination cooldown")

	var other_seed_before := float(region_simulation.call("get_seed_bank", pollen_region, &"silver_reed"))
	moth.call("_pollinate_from_resource", other_species)
	_check(is_equal_approx(float(region_simulation.call("get_seed_bank", pollen_region, &"silver_reed")), other_seed_before), "species_change_reloads_pollen_without_seed", "Changing plant species incorrectly deposited seed before a same-species follow-up")
	moth.set("_pollination_cooldown", 0.0)
	moth.call("_pollinate_from_resource", other_species)
	_check(float(region_simulation.call("get_seed_bank", pollen_region, &"silver_reed")) > other_seed_before, "new_species_requires_followup_visit", "A new pollen species was not carried into the subsequent visit")

	var pollen_state: Dictionary = moth.call("get_persistence_state")
	var moth_clone: Node3D = MothScript.new()
	root.add_child(moth_clone)
	moth_clone.call("restore_persistence_state", pollen_state)
	var restored_pollen: Dictionary = moth_clone.call("get_persistence_state")
	_check(StringName(restored_pollen.get("pollen_species_id", "")) == &"silver_reed", "pollen_species_persists", "Moth pollen species did not survive persistence restoration")
	_check(is_equal_approx(float(restored_pollen.get("pollination_cooldown", -1.0)), float(pollen_state.get("pollination_cooldown", -2.0))), "pollination_cooldown_persists", "Moth pollination cooldown changed during persistence restoration")

	for node in [resource_a, donor_a, donor_b, other_species, moth, moth_clone]:
		if is_instance_valid(node):
			node.queue_free()
	_finish()

func _check(condition: bool, name: String, detail: String) -> void:
	checks += 1
	if condition:
		print("PASS: %s — %s" % [name, detail])
	else:
		failures += 1
		push_error("FAIL: %s — %s" % [name, detail])

func _finish() -> void:
	await process_frame
	print("RESOURCE_POLLINATION_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
