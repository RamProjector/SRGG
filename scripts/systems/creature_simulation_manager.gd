class_name SeedriftCreatureSimulationManager
extends Node
## Distance-tier scheduler for creature thinking and decorative animation.
## Nearby creatures retain native tick rates; distant creatures accumulate time
## and execute larger, less frequent updates. This is a CPU budget, not a
## visibility or gameplay despawn system.

const NEAR_RADIUS := 18.0
const MID_RADIUS := 35.0
const FAR_RADIUS := 48.0
## Physics/collision residency uses hysteresis to avoid rapid enable/disable churn.
const PHYSICS_SLEEP_RADIUS := 50.0
const PHYSICS_WAKE_RADIUS := 44.0
const MID_INTERVAL := 0.08
const FAR_INTERVAL := 0.20
const DISTANT_INTERVAL := 0.40

## Maximum actors whose distance tier is recalculated per rendered frame.
## This spreads large population updates across frames instead of creating an O(N) spike.
@export_range(1, 512, 1) var max_creatures_per_frame := 32
var _player: Node3D
var _world: Node
var _creature_cache: Array[Node] = []
var _creature_indices: Dictionary = {}
var _creature_cursor := 0
var _last_frame_processed := 0
var _total_rate_updates := 0
var _last_near_count := 0
var _last_mid_count := 0
var _last_far_count := 0
var _last_distant_count := 0
var _last_fallback_count := 0
var _last_physics_dormant_count := 0

## Acoustic events are processed against the creature cache in bounded batches.
## This gives nearby fauna a response to footsteps/impacts without scanning every
## actor or running a raycast for every sound.
const MAX_PENDING_SOUND_EVENTS := 24
@export_range(8, 256, 8) var max_sound_checks_per_frame := 64
var _pending_sound_events: Array[Dictionary] = []
var _sound_checks_this_frame := 0
var _sound_events_delivered := 0
## Candidate deliveries wait here until a bounded obstruction-query slot is available.\n## Collision owners may define acoustic_absorption metadata in the 0..1 range.
const MAX_PENDING_SOUND_HEARINGS := 96
@export_range(1, 24, 1) var max_sound_occlusion_rays_per_frame := 8
var _pending_sound_hearings: Array[Dictionary] = []
var _sound_occlusion_rays_this_frame := 0
var _sound_occluded_deliveries := 0

func _ready() -> void:
	add_to_group("creature_simulation_manager")
	var scene_tree := get_tree()
	scene_tree.node_added.connect(_on_tree_node_added)
	scene_tree.node_removed.connect(_on_tree_node_removed)
	_resolve_references()
	_refresh_creature_cache()
	_refresh_creature_rates()

func _process(_delta: float) -> void:
	_resolve_references()
	_refresh_creature_rates()
	_process_sound_events()
	_process_sound_hearings()

func _on_tree_node_added(node: Node) -> void:
	# Creature scripts commonly join their group in _ready(), after node_added.
	# Deferring one frame observes their completed initialization without rescanning the group.
	_register_creature.call_deferred(node)

func _on_tree_node_removed(node: Node) -> void:
	if node == null:
		return
	var instance_id := node.get_instance_id()
	if not _creature_indices.has(instance_id):
		return
	_creature_cursor = remove_cached_instance(_creature_cache, _creature_indices, instance_id, _creature_cursor)

func _register_creature(node: Node) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree() or not node.is_in_group("creatures") or not node.has_method("set_simulation_interval"):
		return
	if not (node is Node3D):
		return
	var instance_id := node.get_instance_id()
	if _creature_indices.has(instance_id):
		return
	_creature_indices[instance_id] = _creature_cache.size()
	_creature_cache.append(node)

## Queue a world-space sound stimulus. Intensity is normalized 0..1;
## radius is metres in the wrapped world. Events never alter audio playback.
func emit_sound_event(position: Vector3, radius: float, intensity: float, kind: StringName = &"movement", source_actor: Node = null) -> bool:
	if not _is_finite_position(position) or not is_finite(radius) or not is_finite(intensity):
		return false
	# Dormant actors are represented by regional records, not fresh individual stimuli.
	if source_actor != null and is_instance_valid(source_actor) and bool(source_actor.get_meta("seedrift_proxy_dormant", false)):
		return false
	var bounded_radius := clampf(radius, 0.5, 96.0)
	var bounded_intensity := clampf(intensity, 0.0, 1.0)
	if bounded_intensity < 0.08:
		return false
	if _pending_sound_events.size() >= MAX_PENDING_SOUND_EVENTS:
		_pending_sound_events.pop_front()
	_pending_sound_events.append({
		"position": position,
		"radius": bounded_radius,
		"intensity": bounded_intensity,
		"kind": kind,
		"source_id": source_actor.get_instance_id() if source_actor != null and is_instance_valid(source_actor) else 0,
		"cursor": 0,
	})
	return true

func _process_sound_events() -> void:
	_sound_checks_this_frame = 0
	max_sound_checks_per_frame = clampi(max_sound_checks_per_frame, 8, 256)
	if _pending_sound_events.is_empty() or _creature_cache.is_empty():
		if _creature_cache.is_empty():
			_pending_sound_events.clear()
		return
	var budget := max_sound_checks_per_frame
	while budget > 0 and not _pending_sound_events.is_empty() and not _creature_cache.is_empty():
		var event: Dictionary = _pending_sound_events[0]
		var cursor := int(event.get("cursor", 0))
		if cursor >= _creature_cache.size():
			_pending_sound_events.pop_front()
			continue
		var creature: Node = _creature_cache[cursor]
		event["cursor"] = cursor + 1
		_pending_sound_events[0] = event
		budget -= 1
		_sound_checks_this_frame += 1
		if creature == null or not is_instance_valid(creature) or not creature.is_inside_tree():
			continue
		if int(event.get("source_id", 0)) == creature.get_instance_id():
			continue
		if not creature.has_method("receive_sound_event") or not (creature is Node3D):
			continue
		if bool(creature.get_meta("seedrift_proxy_dormant", false)):
			continue
		var delta := _wrapped_delta_between((creature as Node3D).global_position, event["position"])
		var distance := delta.length()
		var radius := float(event["radius"])
		if distance > radius:
			continue
		var attenuation := 1.0 - clampf(distance / radius, 0.0, 1.0)
		var received := float(event["intensity"]) * attenuation * attenuation
		if received < 0.08:
			continue
		_queue_sound_hearing(creature, event["position"], received, event["kind"])
		# The current event remains at index zero until every cached actor has
		# been considered, preserving deterministic delivery order.
		if int(event["cursor"]) >= _creature_cache.size():
			_pending_sound_events.pop_front()

## Keep candidate stimuli bounded while deferring obstruction checks to a separate
## ray budget. This avoids coupling creature-cache scans to unbounded physics queries.
func _queue_sound_hearing(creature: Node, source_position: Vector3, intensity: float, kind: StringName) -> void:
	if not is_instance_valid(creature) or not (creature is Node3D):
		return
	if _pending_sound_hearings.size() >= MAX_PENDING_SOUND_HEARINGS:
		_pending_sound_hearings.pop_front()
	_pending_sound_hearings.append({
		"creature": creature,
		"source": source_position,
		"intensity": clampf(intensity, 0.0, 1.0),
		"kind": kind,
	})

func _process_sound_hearings() -> void:
    _sound_occlusion_rays_this_frame = 0
    max_sound_occlusion_rays_per_frame = clampi(max_sound_occlusion_rays_per_frame, 1, 24)
    var ray_budget := max_sound_occlusion_rays_per_frame
    while ray_budget > 0 and not _pending_sound_hearings.is_empty():
        var hearing: Dictionary = _pending_sound_hearings.pop_front()
        var creature := hearing.get("creature") as Node3D
        if not is_instance_valid(creature) or not creature.is_inside_tree() or not creature.has_method("receive_sound_event"):
            ray_budget -= 1
            continue
        if bool(creature.get_meta("seedrift_proxy_dormant", false)):
            ray_budget -= 1
            continue
        var source: Vector3 = hearing.get("source", Vector3.ZERO)
        var intensity := float(hearing.get("intensity", 0.0))
        if not _is_finite_position(source) or intensity < 0.08:
            ray_budget -= 1
            continue
        var creature_position := creature.global_position
        var source_delta := _wrapped_delta_between(creature_position, source)
        var ray_start := creature_position + Vector3.UP * 0.55
        var ray_end := ray_start + source_delta
        var space_world := creature.get_world_3d()
        var transmission := 1.0
        var queries_used := 0
        if space_world != null and source_delta.length_squared() > 0.04:
            var excluded: Array[RID] = [creature.get_rid()]
            var ray_direction := source_delta.normalized()
            # A few bounded intersections capture stacked walls/props without
            # turning one hearing into an unbounded physics query chain.
            while queries_used < 3 and ray_budget > 0 and transmission >= 0.08:
                var query := PhysicsRayQueryParameters3D.create(ray_start, ray_end)
                query.collision_mask = 1
                query.hit_from_inside = false
                query.exclude = excluded
                var hit := space_world.direct_space_state.intersect_ray(query)
                queries_used += 1
                ray_budget -= 1
                if hit.is_empty():
                    break
                var blocker: Object = hit.get("collider")
                var absorption := 0.62
                if blocker != null and is_instance_valid(blocker) and blocker.has_meta("acoustic_absorption"):
                    var authored_absorption := float(blocker.get_meta("acoustic_absorption"))
                    if is_finite(authored_absorption):
                        absorption = clampf(authored_absorption, 0.0, 1.0)
                transmission *= 1.0 - absorption
                _sound_occluded_deliveries += 1
                if blocker is CollisionObject3D:
                    var blocker_rid: RID = blocker.get_rid()
                    if blocker_rid.is_valid():
                        excluded.append(blocker_rid)
                var hit_position: Vector3 = hit.get("position", ray_start)
                if not _is_finite_position(hit_position):
                    break
                ray_start = hit_position + ray_direction * 0.025
                if ray_start.distance_squared_to(ray_end) < 0.0004:
                    break
        else:
            # Non-ray hearings still consume one unit of the per-frame work budget.
            ray_budget -= 1
        _sound_occlusion_rays_this_frame += queries_used
        var received := intensity * transmission
        # Weather masks ecological sound and wind biases propagation along the
        # source-to-listener path. Both are sampled at the source so one event
        # uses a stable environmental frame while it traverses the hearing queue.
        received *= _weather_sound_transmission()
        received *= _wind_sound_transmission(source, source_delta)
        if received >= 0.08:
            creature.call("receive_sound_event", source, received, hearing.get("kind", &"movement"))
            _sound_events_delivered += 1

func _weather_sound_transmission() -> float:
	var weather := get_node_or_null("/root/WeatherController")
	if weather == null or not weather.has_method("noise_multiplier"):
		return 1.0
	var multiplier := float(weather.call("noise_multiplier"))
	return clampf(multiplier, 0.35, 1.0) if is_finite(multiplier) else 1.0

func _wind_sound_transmission(source: Vector3, source_delta: Vector3) -> float:
	var atmosphere := get_node_or_null("/root/AtmosphereController")
	if atmosphere == null or not atmosphere.has_method("sample_at"):
		return 1.0
	var sample: Dictionary = atmosphere.call("sample_at", source)
	var wind_value: Variant = sample.get("wind", Vector2.ZERO)
	if typeof(wind_value) != TYPE_VECTOR2:
		return 1.0
	var wind: Vector2 = wind_value
	if wind.length_squared() < 0.01 or source_delta.length_squared() < 0.01:
		return 1.0
	# source_delta points from listener to source; invert it to obtain the
	# direction in which the sound wave travels.
	var propagation := Vector2(-source_delta.x, -source_delta.z).normalized()
	var alignment := wind.normalized().dot(propagation)
	return clampf(1.0 + alignment * 0.16, 0.72, 1.16)

func _wrapped_delta_between(from_position: Vector3, to_position: Vector3) -> Vector3:
	if _world != null and is_instance_valid(_world) and _world.has_method("wrapped_delta"):
		var result: Vector3 = _world.call("wrapped_delta", from_position, to_position)
		return result if _is_finite_position(result) else to_position - from_position
	return to_position - from_position

## Pure distance policy; exposed for regression tests and tuning tools.
static func interval_for_distance(distance: float) -> float:
	if distance < NEAR_RADIUS:
		return 0.0
	if distance < MID_RADIUS:
		return MID_INTERVAL
	if distance < FAR_RADIUS:
		return FAR_INTERVAL
	return DISTANT_INTERVAL

## Visual cadence is deliberately independent from AI/physiology cadence.
## It can be reduced further without changing collision or gameplay simulation.
static func visual_interval_for_distance(distance: float) -> float:
	if distance < NEAR_RADIUS:
		return 0.0
	if distance < MID_RADIUS:
		return 0.12
	if distance < FAR_RADIUS:
		return 0.30
	return 0.60

func _resolve_references() -> void:
	if _player == null or not is_instance_valid(_player) or not _player.is_inside_tree() or not _player.is_in_group("player"):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _world == null or not is_instance_valid(_world) or not _world.is_inside_tree():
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

## One-time startup discovery. Runtime membership thereafter is event-driven.
func _refresh_creature_cache() -> void:
	for creature in get_tree().get_nodes_in_group("creatures"):
		_register_creature(creature)

## Swap-remove keeps deletion O(1) and repairs the moved actor's index.
## Returns a cursor that remains valid after the cache shrinks.
static func remove_cached_instance(cache: Array[Node], indices: Dictionary, instance_id: int, cursor: int) -> int:
	if not indices.has(instance_id):
		return 0 if cache.is_empty() else posmod(cursor, cache.size())
	var removed_index := int(indices[instance_id])
	var last_index := cache.size() - 1
	if removed_index < 0 or removed_index > last_index:
		indices.erase(instance_id)
		return 0 if cache.is_empty() else posmod(cursor, cache.size())
	var removed_node: Node = cache[removed_index]
	indices.erase(instance_id)
	if removed_index != last_index:
		var moved_node: Node = cache[last_index]
		cache[removed_index] = moved_node
		if moved_node != null and is_instance_valid(moved_node):
			indices[moved_node.get_instance_id()] = removed_index
	cache.pop_back()
	if cache.is_empty():
		return 0
	var adjusted_cursor := cursor
	if removed_index < cursor:
		adjusted_cursor -= 1
	return posmod(adjusted_cursor, cache.size())

func _refresh_creature_rates() -> void:
	# Inspector exports can also be changed by runtime scripts. Re-clamp here so
	# the scheduler's per-frame work remains bounded even after such changes.
	max_creatures_per_frame = clampi(max_creatures_per_frame, 1, 512)
	_last_frame_processed = 0
	_last_near_count = 0
	_last_mid_count = 0
	_last_far_count = 0
	_last_distant_count = 0
	_last_fallback_count = 0
	_last_physics_dormant_count = 0
	if _creature_cache.is_empty():
		_creature_cursor = 0
		return
	var original_count := _creature_cache.size()
	var start_cursor := posmod(_creature_cursor, original_count)
	var batch := batch_indices(original_count, start_cursor, max_creatures_per_frame)
	# Capture only the first actor after this bounded batch. Copying the full
	# cache here made the supposedly bounded scheduler perform O(N) work each
	# rendered frame even when it updated only a handful of creatures.
	var next_original_index := posmod(start_cursor + batch.size(), original_count)
	var next_candidate: Node = _creature_cache[next_original_index]
	var next_candidate_id := next_candidate.get_instance_id() if next_candidate != null and is_instance_valid(next_candidate) else 0
	var stale_instance_ids: Array[int] = []
	var stale_slots: Array[int] = []
	for index in batch:
		var creature: Node = _creature_cache[index]
		if not is_instance_valid(creature) or creature.is_queued_for_deletion() or not creature.is_inside_tree() or not creature.is_in_group("creatures") or not creature.has_method("set_simulation_interval"):
			if creature != null and is_instance_valid(creature):
				stale_instance_ids.append(creature.get_instance_id())
			else:
				# Freed nodes are removed by node_removed; a missing object here
				# indicates a missed lifecycle event, so prune by cached slot.
				stale_slots.append(index)
			continue
		var creature_3d := creature as Node3D
		if creature_3d == null:
			stale_instance_ids.append(creature.get_instance_id())
			continue
		# If the player is temporarily unavailable (scene transition/loading),
		# keep actors on the bounded distant cadence rather than leaving stale
		# near-player rates active indefinitely.
		var interval := DISTANT_INTERVAL
		var visual_interval := visual_interval_for_distance(INF)
		var distance := INF
		if _player != null and is_instance_valid(_player):
			# Resolve wrapped distance once; all residency and update domains use
			# the same player-relative sample for this scheduler update.
			distance = _distance_to(creature_3d)
			interval = interval_for_distance(distance)
			visual_interval = visual_interval_for_distance(distance)
			_set_actor_resident(creature_3d, distance)
			if bool(creature_3d.get_meta("seedrift_proxy_dormant", false)):
				_last_physics_dormant_count += 1
			if distance < NEAR_RADIUS:
				_last_near_count += 1
			elif distance < MID_RADIUS:
				_last_mid_count += 1
			elif distance < FAR_RADIUS:
				_last_far_count += 1
			else:
				_last_distant_count += 1
		else:
			_last_fallback_count += 1
		creature.call("set_simulation_interval", interval)
		if creature.has_method("set_visual_simulation_interval"):
			creature.call("set_visual_simulation_interval", visual_interval)
		_last_frame_processed += 1
		_total_rate_updates += 1
	# Remove freed slots from highest to lowest so earlier slot indices remain stable.
	stale_slots.sort()
	stale_slots.reverse()
	for stale_index in stale_slots:
		if stale_index >= 0 and stale_index < _creature_cache.size():
			var stale_node: Node = _creature_cache[stale_index]
			if stale_node == null or not is_instance_valid(stale_node):
				if stale_index < _creature_cursor:
					_creature_cursor -= 1
				_creature_cache.remove_at(stale_index)
				_rebuild_creature_indices()
	# Swap-remove live stale registrations after the slot-based removals.
	for stale_id in stale_instance_ids:
		_creature_cursor = remove_cached_instance(_creature_cache, _creature_indices, stale_id, _creature_cursor)
	# Resume from the next original actor when it survived pruning. This is
	# constant-time in the normal case; if that actor was stale, resume at the
	# compacted start position and let the next bounded turn advance the cursor.
	_creature_cursor = 0
	if next_candidate_id > 0 and _creature_indices.has(next_candidate_id):
		_creature_cursor = int(_creature_indices[next_candidate_id])
	elif not _creature_cache.is_empty():
		_creature_cursor = posmod(start_cursor, _creature_cache.size())


## Distant fauna enter a lightweight proxy state outside the active
## interaction bubble. CharacterBody3D actors suspend collision participation
## while retaining scheduled AI/physics callbacks; non-physics fauna suspend
## their own process and visibility.
## Original runtime state is restored when actors return inside the wake radius.
func _set_actor_resident(creature: Node3D, distance: float) -> void:
	if creature == null or not is_instance_valid(creature) or not is_finite(distance):
		return
	var dormant := bool(creature.get_meta("seedrift_proxy_dormant", false))
	if dormant:
		if distance > PHYSICS_WAKE_RADIUS:
			return
		if creature is CharacterBody3D:
			var body_restore := creature as CharacterBody3D
			body_restore.collision_layer = int(body_restore.get_meta("seedrift_saved_collision_layer", 1))
			body_restore.collision_mask = int(body_restore.get_meta("seedrift_saved_collision_mask", 1))
			var saved_shapes: Array = body_restore.get_meta("seedrift_saved_collision_shapes", [])
			for entry in saved_shapes:
				if typeof(entry) != TYPE_DICTIONARY:
					continue
				var shape := entry.get("node") as CollisionShape3D
				if is_instance_valid(shape):
					shape.disabled = bool(entry.get("disabled", false))
			var saved_visual := body_restore.get_meta("seedrift_saved_visual", null) as Node3D
			if is_instance_valid(saved_visual):
				saved_visual.visible = bool(body_restore.get_meta("seedrift_saved_visual_visible", true))
		else:
			var proxy_shapes: Array = creature.get_meta("seedrift_saved_proxy_shapes", [])
			for entry in proxy_shapes:
				if typeof(entry) != TYPE_DICTIONARY:
					continue
				var proxy_shape := entry.get("node") as CollisionShape3D
				if is_instance_valid(proxy_shape):
					proxy_shape.disabled = bool(entry.get("disabled", false))
			creature.visible = bool(creature.get_meta("seedrift_saved_visible", true))
			creature.set_process(bool(creature.get_meta("seedrift_saved_process", true)))
		creature.set_meta("seedrift_proxy_dormant", false)
		creature.set_meta("seedrift_physics_dormant", false)
		return
	if distance < PHYSICS_SLEEP_RADIUS:
		return
	if creature is CharacterBody3D:
		var body_sleep := creature as CharacterBody3D
		var shape_states: Array[Dictionary] = []
		var stack: Array[Node] = []
		for child in body_sleep.get_children():
			stack.append(child)
		while not stack.is_empty():
			var child: Node = stack.pop_back()
			if child is CollisionShape3D:
				var shape := child as CollisionShape3D
				shape_states.append({"node": shape, "disabled": shape.disabled})
			for nested in child.get_children():
				stack.append(nested)
		body_sleep.set_meta("seedrift_saved_collision_layer", body_sleep.collision_layer)
		body_sleep.set_meta("seedrift_saved_collision_mask", body_sleep.collision_mask)
		body_sleep.set_meta("seedrift_saved_collision_shapes", shape_states)
		var visual := body_sleep.get_node_or_null("Visual") as Node3D
		if visual != null:
			body_sleep.set_meta("seedrift_saved_visual", visual)
			body_sleep.set_meta("seedrift_saved_visual_visible", visual.visible)
			visual.visible = false
		body_sleep.collision_layer = 0
		body_sleep.collision_mask = 0
		for entry in shape_states:
			var shape := entry.get("node") as CollisionShape3D
			if is_instance_valid(shape):
				shape.disabled = true
		body_sleep.set_meta("seedrift_physics_dormant", true)
	else:
		var proxy_shapes: Array[Dictionary] = []
		var proxy_stack: Array[Node] = []
		for child in creature.get_children():
			proxy_stack.append(child)
		while not proxy_stack.is_empty():
			var child: Node = proxy_stack.pop_back()
			if child is CollisionShape3D:
				var proxy_shape := child as CollisionShape3D
				proxy_shapes.append({"node": proxy_shape, "disabled": proxy_shape.disabled})
				proxy_shape.disabled = true
			for nested in child.get_children():
				proxy_stack.append(nested)
		creature.set_meta("seedrift_saved_proxy_shapes", proxy_shapes)
		creature.set_meta("seedrift_saved_process", creature.is_processing())
		creature.set_meta("seedrift_saved_visible", creature.visible)
		creature.visible = false
		creature.set_process(false)
	creature.set_meta("seedrift_proxy_dormant", true)

func _rebuild_creature_indices() -> void:
	_creature_indices.clear()
	for index in _creature_cache.size():
		var creature: Node = _creature_cache[index]
		if creature != null and is_instance_valid(creature):
			_creature_indices[creature.get_instance_id()] = index

func get_scheduler_metrics() -> Dictionary:
	return {
		"cached_creatures": _creature_cache.size(),
		"registration_mode": "scene_tree_events",
		"cursor": _creature_cursor,
		"per_frame_budget": maxi(max_creatures_per_frame, 0),
		"last_frame_processed": _last_frame_processed,
		"total_rate_updates": _total_rate_updates,
		"last_near_count": _last_near_count,
		"last_mid_count": _last_mid_count,
		"last_far_count": _last_far_count,
		"last_distant_count": _last_distant_count,
		"last_player_fallback_count": _last_fallback_count,
		"physics_dormant_creatures": _last_physics_dormant_count,
		"proxy_dormant_creatures_last_batch": _last_physics_dormant_count,
		"physics_sleep_radius": PHYSICS_SLEEP_RADIUS,
		"physics_wake_radius": PHYSICS_WAKE_RADIUS,
		"pending_sound_events": _pending_sound_events.size(),
		"sound_checks_this_frame": _sound_checks_this_frame,
		"sound_events_delivered": _sound_events_delivered,
		"pending_sound_hearings": _pending_sound_hearings.size(),
		"sound_occlusion_rays_this_frame": _sound_occlusion_rays_this_frame,
		"sound_occluded_deliveries": _sound_occluded_deliveries,
	}

func _distance_to(creature: Node3D) -> float:
	if creature == null or not is_instance_valid(creature) or _player == null or not is_instance_valid(_player):
		return INF
	var player_position := _player.global_position
	var creature_position := creature.global_position
	if not _is_finite_position(player_position) or not _is_finite_position(creature_position):
		return INF
	var distance := INF
	if _world != null and is_instance_valid(_world) and _world.has_method("wrapped_distance"):
		distance = float(_world.call("wrapped_distance", player_position, creature_position))
	else:
		distance = player_position.distance_to(creature_position)
	return distance if is_finite(distance) and distance >= 0.0 else INF

func _is_finite_position(position: Vector3) -> bool:
	return is_finite(position.x) and is_finite(position.y) and is_finite(position.z)
