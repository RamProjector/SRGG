extends Node

const NUTRIENT_COST_PER_BIOMASS := 0.05
## Active colony lifecycle controller. Regional ecology remains authoritative;
## this node contributes local sporulation and reports its lifecycle state.

@export var species_id: StringName = &"low_cyan_fungus"
@export var growth_rate := 0.025
@export var dry_decay_rate := 0.012
@export var fruiting_threshold := 0.72
@export var moisture_threshold := 0.32
@export var sporulation_interval := 18.0
@export var spores_per_cycle := 0.8
@export var starting_biomass := 0.42

var colony_biomass := 0.42
var lifecycle_state: StringName = &"growing"
var _sporulation_timer := 0.0
var _region_simulation: Node
var _region_key := ""
var _registered := false

func _ready() -> void:
	colony_biomass = clampf(starting_biomass, 0.0, 1.0)
	_bind_region()
	_register_with_region()

func _exit_tree() -> void:
	if _registered and is_instance_valid(_region_simulation):
		_region_simulation.call("unregister_fungal_colony", _region_key, species_id)
	var atmosphere := get_node_or_null("/root/AtmosphereController")
	if atmosphere != null and atmosphere.has_method("remove_local_source"):
		atmosphere.call("remove_local_source", _atmosphere_source_id())
	_registered = false

func _process(delta: float) -> void:
	if _region_simulation == null or not is_instance_valid(_region_simulation):
		_bind_region()
	_register_with_region()
	_sync_atmosphere_source()
	if _region_simulation == null or _region_key == "":
		return
	var region: Dictionary = _region_simulation.call("get_region_state", _region_key)
	if region.is_empty():
		return
	var moisture := clampf(float(region.get("moisture", 0.5)), 0.0, 1.0)
	var temperature := float(region.get("temperature", 20.0))
	var thermal_suitability := clampf(1.0 - absf(temperature - 18.0) / 28.0, 0.0, 1.0)
	var suitability := clampf(moisture * 0.7 + thermal_suitability * 0.3, 0.0, 1.0)
	if moisture < moisture_threshold or suitability < 0.18:
		lifecycle_state = &"dormant"
		var lost := minf(colony_biomass, maxf(dry_decay_rate, 0.0) * delta)
		colony_biomass -= lost
		if lost > 0.0:
			_region_simulation.call("add_detritus", _region_key, lost * 0.25)
		_store_biomass()
		return
	var growth_headroom := maxf(1.0 - colony_biomass, 0.0)
	var requested_growth := minf(maxf(growth_rate, 0.0) * suitability * maxf(delta, 0.0), growth_headroom)
	var requested_nutrients := requested_growth * NUTRIENT_COST_PER_BIOMASS
	var consumed_nutrients := 0.0
	if requested_nutrients > 0.0 and _region_simulation.has_method("consume_nutrients"):
		consumed_nutrients = float(_region_simulation.call("consume_nutrients", _region_key, requested_nutrients))
	var supported_growth := consumed_nutrients / NUTRIENT_COST_PER_BIOMASS
	colony_biomass = minf(colony_biomass + minf(requested_growth, supported_growth), 1.0)
	if colony_biomass < fruiting_threshold:
		lifecycle_state = &"growing"
		_store_biomass()
		return
	lifecycle_state = &"fruiting"
	_sporulation_timer += delta * suitability
	if _sporulation_timer >= maxf(sporulation_interval, 1.0):
		_sporulation_timer = 0.0
		lifecycle_state = &"sporulating"
		_region_simulation.call("add_fungal_spores", _region_key, species_id, maxf(spores_per_cycle, 0.0) * suitability)
		colony_biomass = maxf(colony_biomass - 0.06, fruiting_threshold * 0.75)
	_store_biomass()

func get_lifecycle_state() -> StringName:
	return lifecycle_state

func get_colony_biomass() -> float:
	return colony_biomass

func get_region_key() -> String:
	return _region_key

func _register_with_region() -> void:
	if _registered or _region_simulation == null or _region_key == "":
		return
	if _region_simulation.has_method("get_fungal_biomass"):
		var stored_biomass := float(_region_simulation.call("get_fungal_biomass", _region_key, species_id))
		if stored_biomass > 0.0:
			colony_biomass = clampf(stored_biomass, 0.0, 1.0)
		else:
			_region_simulation.call("set_fungal_biomass", _region_key, species_id, colony_biomass)
	_region_simulation.call("register_fungal_colony", _region_key, species_id)
	_registered = true

func _store_biomass() -> void:
	if _region_simulation != null and _region_key != "" and _region_simulation.has_method("set_fungal_biomass"):
		_region_simulation.call("set_fungal_biomass", _region_key, species_id, colony_biomass)

func _bind_region() -> void:
	_region_simulation = get_node_or_null("/root/RegionSimulation")
	var colony := get_parent() as Node3D
	if colony == null or _region_simulation == null:
		return
	if not _region_simulation.has_method("region_key_for_position"):
		return
	_region_key = String(_region_simulation.call("region_key_for_position", colony.global_position))
	if _region_simulation.has_method("ensure_region"):
		_region_simulation.call("ensure_region", _region_key)

func _atmosphere_source_id() -> String:
	return "fungal_colony:%s" % str(get_path())

func _sync_atmosphere_source() -> void:
	var atmosphere := get_node_or_null("/root/AtmosphereController")
	var colony := get_parent() as Node3D
	if atmosphere == null or colony == null or not atmosphere.has_method("set_local_source"):
		return
	var biomass_factor := clampf(colony_biomass, 0.0, 1.0)
	var emissions := {
		"spores": biomass_factor * 0.00012,
		"carbon_dioxide": biomass_factor * 0.000003
	}
	# A short lease makes stale save records self-clean if a colony is removed
	# without a normal tree-exit callback; the live colony refreshes every frame.
	atmosphere.call("set_local_source", _atmosphere_source_id(), colony.global_position, 12.0, emissions, 3.0)
