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
## Maximum actors whose distance tier is recalculated during one refresh.
## This spreads large population updates across frames instead of creating an O(N) spike.
@export_range(1, 512, 1) var max_creatures_per_refresh := 32
## Group membership is rebuilt less often than distance tiers are updated.
@export_range(0.25, 10.0, 0.25) var creature_cache_refresh_interval := 1.0

var _refresh_timer := 0.0
var _cache_refresh_timer := 0.0
var _player: Node3D
var _world: Node
var _creature_cache: Array[Node] = []
var _creature_cursor := 0
var _last_refresh_processed := 0
var _total_rate_updates := 0

func _ready() -> void:
	add_to_group("creature_simulation_manager")
	_resolve_references()
	_refresh_creature_cache()
	_refresh_creature_rates()

func _process(delta: float) -> void:
	_refresh_timer -= delta
	if _refresh_timer > 0.0:
		return
	_refresh_timer = maxf(refresh_interval, 0.05)
	_cache_refresh_timer -= _refresh_timer
	_resolve_references()
	if _cache_refresh_timer <= 0.0:
		_cache_refresh_timer = maxf(creature_cache_refresh_interval, 0.25)
		_refresh_creature_cache()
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

## Deterministic bounded batch selection. Exposed so fairness and budget limits
## can be regression-tested without constructing hundreds of scene actors.
static func batch_indices(total: int, cursor: int, budget: int) -> Array[int]:
	var indices: Array[int] = []
	var count := maxi(total, 0)
	var batch_size := mini(count, maxi(budget, 0))
	if count <= 0 or batch_size <= 0:
		return indices
	var start := posmod(cursor, count)
	for offset in range(batch_size):
		indices.append(posmod(start + offset, count))
	return indices

func _refresh_creature_cache() -> void:
	_creature_cache.clear()
	for creature in get_tree().get_nodes_in_group("creatures"):
		if is_instance_valid(creature) and creature.has_method("set_simulation_interval"):
			_creature_cache.append(creature)
	if _creature_cache.is_empty():
		_creature_cursor = 0
	else:
		_creature_cursor = posmod(_creature_cursor, _creature_cache.size())

func _refresh_creature_rates() -> void:
	_last_refresh_processed = 0
	if _player == null or _creature_cache.is_empty():
		return
	var batch := batch_indices(_creature_cache.size(), _creature_cursor, max_creatures_per_refresh)
	for index in batch:
		var creature: Node = _creature_cache[index]
		if not is_instance_valid(creature):
			continue
		var creature_3d := creature as Node3D
		if creature_3d == null:
			continue
		var distance := _distance_to(creature_3d)
		creature.call("set_simulation_interval", interval_for_distance(distance))
		_last_refresh_processed += 1
		_total_rate_updates += 1
	if not _creature_cache.is_empty():
		_creature_cursor = posmod(_creature_cursor + batch.size(), _creature_cache.size())

func get_scheduler_metrics() -> Dictionary:
	return {
		"cached_creatures": _creature_cache.size(),
		"cursor": _creature_cursor,
		"per_refresh_budget": maxi(max_creatures_per_refresh, 0),
		"last_refresh_processed": _last_refresh_processed,
		"total_rate_updates": _total_rate_updates,
	}

func _distance_to(creature: Node3D) -> float:
	if creature == null:
		return INF
	if _world != null and _world.has_method("wrapped_distance"):
		return float(_world.call("wrapped_distance", _player.global_position, creature.global_position))
	return _player.global_position.distance_to(creature.global_position)
