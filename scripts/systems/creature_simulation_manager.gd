class_name SeedriftCreatureSimulationManager
extends Node
## Distance-tier scheduler for creature thinking and decorative animation.
## Nearby creatures retain native tick rates; distant creatures accumulate time
## and execute larger, less frequent updates. This is a CPU budget, not a
## visibility or gameplay despawn system.

const NEAR_RADIUS := 18.0
const MID_RADIUS := 35.0
const FAR_RADIUS := 48.0
const MID_INTERVAL := 0.08
const FAR_INTERVAL := 0.20
const DISTANT_INTERVAL := 0.40

@export var refresh_interval := 0.25

var _refresh_timer := 0.0
var _player: Node3D
var _world: Node

func _ready() -> void:
	add_to_group("creature_simulation_manager")
	_resolve_references()
	_refresh_creature_rates()

func _process(delta: float) -> void:
	_refresh_timer -= delta
	if _refresh_timer > 0.0:
		return
	_refresh_timer = maxf(refresh_interval, 0.05)
	_resolve_references()
	_refresh_creature_rates()

## Pure distance policy; exposed for regression tests and tuning tools.
static func interval_for_distance(distance: float) -> float:
	if distance < NEAR_RADIUS:
		return 0.0
	if distance < MID_RADIUS:
		return MID_INTERVAL
	if distance < FAR_RADIUS:
		return FAR_INTERVAL
	return DISTANT_INTERVAL

func _resolve_references() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _world == null or not is_instance_valid(_world):
		_world = get_tree().get_first_node_in_group("planetary_world")
		if _world == null:
			_world = get_tree().current_scene

func _refresh_creature_rates() -> void:
	if _player == null:
		return
	for creature in get_tree().get_nodes_in_group("creatures"):
		if not is_instance_valid(creature) or not creature.has_method("set_simulation_interval"):
			continue
		var distance := _distance_to(creature as Node3D)
		creature.call("set_simulation_interval", interval_for_distance(distance))

func _distance_to(creature: Node3D) -> float:
	if creature == null:
		return INF
	if _world != null and _world.has_method("wrapped_distance"):
		return float(_world.call("wrapped_distance", _player.global_position, creature.global_position))
	return _player.global_position.distance_to(creature.global_position)
