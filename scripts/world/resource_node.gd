class_name SeedriftResourceNode
extends SeedriftScannable
## A harvestable flora/resource node. Each node holds a small number of
## charges; sampling consumes one. When charges run out the node depletes
## (hidden, collision off) and regrows after `regrow_seconds`.
##
## This is the resource-regrowth half of the ecosystem simulation: it keeps
## the world from being strip-mined and gives the player a reason to move on
## and come back.

@export var charges := 2
@export var regrow_seconds := 45.0
@export var flora_species_id: StringName = &""
@export var persistent_id: StringName = &""
@export var nectar_capacity := 5.0
@export var nectar_regen_per_second := 0.12

var nectar_reserve := -1.0
var _depleted := false
var _regrow_timer := 0.0
var _max_charges := 2
var _region_simulation: Node
var _flora_region_key := ""
var _flora_population_registered := false

func _ready() -> void:
	super._ready()
	_sanitize_configuration()
	_max_charges = charges
	if not is_finite(nectar_reserve) or nectar_reserve < 0.0:
		nectar_reserve = nectar_capacity
	else:
		nectar_reserve = clampf(nectar_reserve, 0.0, nectar_capacity)
	add_to_group("resource_nodes")
	if flora_species_id != &"":
		_region_simulation = get_node_or_null("/root/RegionSimulation")
		if _region_simulation != null:
			_flora_region_key = String(_region_simulation.call("region_key_for_position", global_position))
			_set_flora_population_registered(not _depleted)

func _set_flora_population_registered(registered: bool) -> void:
	if _region_simulation == null or flora_species_id == &"" or _flora_region_key.is_empty():
		return
	if registered == _flora_population_registered:
		return
	_region_simulation.call("adjust_flora_population", _flora_region_key, flora_species_id, 1 if registered else -1)
	_flora_population_registered = registered

## Keep regional flora accounting aligned when an authored or dynamic resource
## is moved across a region boundary. The ecosystem calls this from its bounded
## resource-index refresh, not from every resource's frame callback.
func sync_flora_population_region() -> bool:
	if flora_species_id == &"" or not is_inside_tree():
		return false
	if _region_simulation == null or not is_instance_valid(_region_simulation):
		_region_simulation = get_node_or_null("/root/RegionSimulation")
	if _region_simulation == null or not _region_simulation.has_method("region_key_for_position"):
		return false
	var position := global_position
	if not is_finite(position.x) or not is_finite(position.y) or not is_finite(position.z):
		return false
	var next_region_key := String(_region_simulation.call("region_key_for_position", position))
	if next_region_key.is_empty() or next_region_key == _flora_region_key:
		return false
	if _flora_population_registered and not _flora_region_key.is_empty():
		_region_simulation.call("adjust_flora_population", _flora_region_key, flora_species_id, -1)
	_flora_region_key = next_region_key
	if _flora_population_registered:
		_region_simulation.call("adjust_flora_population", _flora_region_key, flora_species_id, 1)
	elif not _depleted:
		# The region service may become available after this node's _ready().
		# Complete the initial registration once its region can be resolved.
		_set_flora_population_registered(true)
	return true

func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if not _depleted:
		var reserve := nectar_reserve if is_finite(nectar_reserve) else 0.0
		nectar_reserve = minf(maxf(reserve, 0.0) + nectar_regen_per_second * delta, nectar_capacity)
		return
	_regrow_timer = maxf(_regrow_timer - delta, 0.0)
	if _regrow_timer <= 0.0:
		_regrow()

func _sanitize_configuration() -> void:
	charges = clampi(charges, 1, 100)
	regrow_seconds = clampf(regrow_seconds, 0.0, 86400.0) if is_finite(regrow_seconds) else 45.0
	nectar_capacity = clampf(nectar_capacity, 0.0, 10000.0) if is_finite(nectar_capacity) else 5.0
	nectar_regen_per_second = clampf(nectar_regen_per_second, 0.0, 1000.0) if is_finite(nectar_regen_per_second) else 0.12

## Called by the expedition controller after a successful sample.
func on_sampled() -> void:
	graze(1)

## Active herbivores consume the same finite charges as player harvesting.
func graze(amount: int = 1) -> bool:
	if _depleted or amount <= 0:
		return false
	charges = maxi(charges - amount, 0)
	if charges <= 0:
		_deplete()
	return true

func collect_nectar(amount: float = 1.0) -> float:
	if _depleted or not is_finite(amount) or amount <= 0.0:
		return 0.0
	if not is_finite(nectar_reserve):
		nectar_reserve = 0.0
	var collected := minf(clampf(nectar_reserve, 0.0, nectar_capacity), amount)
	nectar_reserve = maxf(nectar_reserve - collected, 0.0)
	return collected

func has_nectar() -> bool:
	return not _depleted and nectar_reserve > 0.001

func _deplete() -> void:
	if _depleted:
		return
	_depleted = true
	nectar_reserve = 0.0
	_set_flora_population_registered(false)
	_regrow_timer = regrow_seconds
	visible = false
	_set_collision_enabled(false)

func _regrow() -> void:
	if not _depleted:
		return
	_depleted = false
	_set_flora_population_registered(true)
	charges = _max_charges
	nectar_reserve = maxf(nectar_capacity, 0.0)
	scanned = false
	visible = true
	_set_collision_enabled(true)

func _set_collision_enabled(enabled: bool) -> void:
	# Resource scenes may wrap their collision object in an Area3D or another
	# helper node. Walk the full owned subtree so depletion never leaves a
	# nested scan/harvest collider active.
	var pending: Array[Node] = get_children()
	while not pending.is_empty():
		var child := pending.pop_back()
		if child is CollisionShape3D or child is CollisionPolygon3D:
			child.set("disabled", not enabled)
		for descendant in child.get_children():
			pending.append(descendant)

func is_depleted() -> bool:
	return _depleted

## Save the node's ecological state independently of its visual representation.
func get_persistence_state() -> Dictionary:
	return {
		"charges": charges,
		"max_charges": _max_charges,
		"depleted": _depleted,
		"regrow_timer": _regrow_timer,
		"nectar_reserve": nectar_reserve,
		"scanned": scanned,
	}

## Stable across launches and independent of scene-tree paths. Designers can
## override this with a fixed authored ID; otherwise it derives from world
## identity, quantized placement, species, and node name.
func get_persistent_id() -> StringName:
    if persistent_id != &"":
        return persistent_id
    var world_seed := 0
    var generation_version := 1
    var world := get_tree().get_first_node_in_group("planetary_world")
    if world != null:
        world_seed = int(world.get("planet_seed"))
        generation_version = int(world.get("generation_version"))
    var qx := roundi(global_position.x * 100.0)
    var qy := roundi(global_position.y * 100.0)
    var qz := roundi(global_position.z * 100.0)
    var species_key := String(flora_species_id) if flora_species_id != &"" else "resource"
    return StringName("resource:%d:%d:%d:%d:%d:%s:%s" % [world_seed, generation_version, qx, qy, qz, species_key, String(name)])

## Sparse delta relative to the deterministic scene defaults. Unchanged
## resources are reconstructed from the scene and consume no save entry.
func get_persistence_delta() -> Dictionary:
    var delta := {}
    if charges != _max_charges:
        delta["charges"] = charges
    if _depleted:
        delta["depleted"] = true
        delta["regrow_timer"] = snappedf(maxf(_regrow_timer, 0.0), 0.1)
    var capacity := maxf(nectar_capacity, 0.0)
    if nectar_reserve < capacity - 0.01:
        delta["nectar_reserve"] = snappedf(clampf(nectar_reserve, 0.0, capacity), 0.05)
    if scanned:
        delta["scanned"] = true
    return delta

func restore_persistence_state(data: Dictionary) -> void:
	_max_charges = clampi(int(data.get("max_charges", _max_charges)), 1, 100)
	charges = clampi(int(data.get("charges", _max_charges)), 0, _max_charges)
	_depleted = bool(data.get("depleted", false)) or charges <= 0
	var saved_regrow_timer := float(data.get("regrow_timer", 0.0))
	if not is_finite(saved_regrow_timer):
		saved_regrow_timer = 0.0
	_regrow_timer = clampf(saved_regrow_timer, 0.0, regrow_seconds)
	var saved_nectar_reserve := float(data.get("nectar_reserve", nectar_capacity))
	if not is_finite(saved_nectar_reserve):
		saved_nectar_reserve = nectar_capacity
	nectar_reserve = clampf(saved_nectar_reserve, 0.0, nectar_capacity)
	scanned = bool(data.get("scanned", false))
	visible = not _depleted
	_set_collision_enabled(not _depleted)
	# Save restoration can change a scene-default active node into a depleted
	# one; keep regional flora counts synchronized across repeated restores.
	_set_flora_population_registered(not _depleted)
