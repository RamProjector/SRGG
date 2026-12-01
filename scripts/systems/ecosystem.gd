extends Node
## Ecosystem — the living-world simulation (design doc 03, M6/M8/M10/M11).
##
## Responsibilities:
##   * Derive the biome TIER from wrapped distance to the nearest active beacon
##     (M6). Tier scales rewards, hazards and species rarity.
##   * Spawn and despawn creatures around the player so the world is populated
##     without an unbounded node count.
##   * Gate nocturnal species on the day/night cycle (M11).
##   * Track resource-node regrowth (handled by the nodes themselves).
##
## Creatures are built procedurally so the simulation needs no extra scene
## files; each spawned creature is a real CharacterBody3D with collision, a
## visual and a scannable child, exactly like the hand-placed ones.

signal tier_changed(tier: int)
signal creature_spawned(creature_id: StringName)

const TIER_BANDS := [7.0, 13.0, 19.0]
const SPAWN_MIN_DISTANCE := 16.0
const SPAWN_MAX_DISTANCE := 30.0

var spawn_interval := 6.0
var population_cap := 14
var despawn_distance := 55.0

var _spawn_timer := 0.0
var _despawn_cursor := 0
var _world: Node3D
var _current_tier := 1
var _spawned: Array[Node3D] = []
var _region_simulation: Node
var _spatial_index: SeedriftSpatialIndex
var _indexed_creatures: Dictionary = {}
var _resource_spatial_index: SeedriftSpatialIndex
var _indexed_resources: Dictionary = {}
var _resource_spatial_cache: Array[Node3D] = []
var _resource_spatial_indices: Dictionary = {}
var _resource_spatial_cursor := 0
var _spatial_creature_cache: Array[Node3D] = []
var _spatial_creature_indices: Dictionary = {}
var _spatial_cursor := 0
var _genome_birth_serial := 0
var _reproduction_timer := 10.0
var _spawn_rng := RandomNumberGenerator.new()
var _spawn_rng_initialized := false
var _spawn_rng_initial_state: int = 0
const MAX_SPATIAL_UPDATES_PER_FRAME := 64
const MAX_RESOURCE_SPATIAL_UPDATES_PER_FRAME := 32
const MAX_DESPAWN_CHECKS_PER_FRAME := 32

func _ready() -> void:
	add_to_group("ecosystem")
	_load_balance()
	_region_simulation = get_node_or_null("/root/RegionSimulation")
	_spatial_index = SeedriftSpatialIndex.new()
	_spatial_index.cell_size = 8.0
	_resource_spatial_index = SeedriftSpatialIndex.new()
	_resource_spatial_index.cell_size = 8.0
	_spawn_timer = spawn_interval
	get_tree().node_added.connect(_on_spatial_node_added)
	get_tree().node_removed.connect(_on_spatial_node_removed)
	call_deferred("_bind_world")
	call_deferred("_initialize_spatial_cache")

func _load_balance() -> void:
	var path := "res://balance_config.json"
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var bands_value: Variant = parsed.get("tier_distance_bands", null)
	if typeof(bands_value) == TYPE_ARRAY and bands_value.size() == TIER_BANDS.size():
		var candidate_bands: Array[float] = []
		var bands_valid := true
		for value in bands_value:
			var band := _finite_or_default(value, -1.0)
			if band <= 0.0:
				bands_valid = false
				break
			candidate_bands.append(band)
		if bands_valid and candidate_bands[0] < candidate_bands[1] and candidate_bands[1] < candidate_bands[2]:
			TIER_BANDS.assign(candidate_bands)
	spawn_interval = clampf(_finite_or_default(parsed.get("spawn_interval", spawn_interval), spawn_interval), 1.0, 120.0)
	population_cap = clampi(int(parsed.get("population_cap", population_cap)), 1, 512)
	despawn_distance = clampf(_finite_or_default(parsed.get("despawn_distance", despawn_distance), despawn_distance), SPAWN_MAX_DISTANCE + 5.0, 500.0)

func _finite_or_default(value: Variant, fallback: float) -> float:
	var parsed_value := float(value)
	return parsed_value if is_finite(parsed_value) else fallback

func _bind_world() -> void:
	_world = get_tree().get_first_node_in_group("planetary_world") as Node3D
	if _world == null:
		_world = get_tree().current_scene as Node3D
	if _world != null and _world.get("world_half_extent") != null:
		if _spatial_index != null:
			_spatial_index.wrap_half_extent = float(_world.get("world_half_extent"))
		if _resource_spatial_index != null:
			_resource_spatial_index.wrap_half_extent = float(_world.get("world_half_extent"))
	if _world != null and not _spawn_rng_initialized:
		var world_seed_value: Variant = _world.get("planet_seed")
		var world_seed := int(world_seed_value) if world_seed_value != null else 137
		_spawn_rng.seed = maxi(absi(world_seed ^ 0x5EED), 1)
		_spawn_rng_initial_state = _spawn_rng.state
		_spawn_rng_initialized = true

func _process(delta: float) -> void:
	if _world == null:
		_bind_world()
		return
	_refresh_spatial_index()
	_refresh_resource_spatial_index()
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	_update_tier(player.global_position)
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = spawn_interval
		_try_spawn(player.global_position)
	_despawn_far(player.global_position)
	_reproduction_timer -= delta
	if _reproduction_timer <= 0.0:
		_reproduction_timer = 10.0
		_try_reproduce_grazers()
		_try_reproduce_predators()
		_try_reproduce_moths()

# ---------------------------------------------------------------------------
# Biome tier (M6)
# ---------------------------------------------------------------------------

func distance_to_nearest_beacon(position: Vector3) -> float:
	var nearest := INF
	for node in get_tree().get_nodes_in_group("field_beacons"):
		var beacon := node as Node3D
		if beacon == null:
			continue
		var distance: float
		if _world != null and _world.has_method("wrapped_distance"):
			distance = _world.call("wrapped_distance", position, beacon.global_position)
		else:
			distance = position.distance_to(beacon.global_position)
		nearest = minf(nearest, distance)
	return nearest if nearest < INF else 0.0

func tier_at(position: Vector3) -> int:
	var distance := distance_to_nearest_beacon(position)
	if distance < float(TIER_BANDS[0]):
		return 1
	if distance < float(TIER_BANDS[1]):
		return 2
	if distance < float(TIER_BANDS[2]):
		return 3
	return 4

func current_tier() -> int:
	return _current_tier

func _update_tier(position: Vector3) -> void:
	var tier := tier_at(position)
	if tier == _current_tier:
		return
	_current_tier = tier
	tier_changed.emit(tier)
	var event_bus := get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.call("notify", "Frontier tier %d  •  rewards and hazards rise" % tier)

# ---------------------------------------------------------------------------
# Spawning
# ---------------------------------------------------------------------------

func _try_spawn(player_position: Vector3) -> void:
	_prune()
	if _spawned.size() >= population_cap:
		return
	if _try_reactivate_dormant(player_position):
		return
	var is_night := _is_night()
	var roll := _spawn_rng.randf()
	var kind: StringName
	if _current_tier >= 2 and roll < 0.35:
		kind = &"predator"
	elif roll < 0.75:
		kind = &"grazer"
	else:
		kind = &"moth" if is_night and not _is_storm() else &"grazer"
	var ground_offset := 0.0 if kind == &"moth" else 0.65
	var position := _spawn_position(player_position, ground_offset)
	spawn_creature(kind, position)

## Public spawn entry point shared by the runtime scheduler and scripted events.
## Returns the registered creature, or null when the population budget is full.
func spawn_creature(kind: StringName, position: Vector3, restore_record: Dictionary = {}) -> bool:
	_prune()
	if _world == null or _spawned.size() >= population_cap or not _is_finite_vector(position):
		return false
	var creature: Node3D
	match kind:
		&"predator":
			creature = _spawn_predator(position, restore_record)
		&"moth":
			creature = _spawn_moth(position, restore_record)
		&"grazer":
			creature = _spawn_grazer(position, {}, restore_record)
		_:
			return false
	return creature != null and is_instance_valid(creature) and _spawned.has(creature)

func _is_finite_vector(value: Vector3) -> bool:
	return is_finite(value.x) and is_finite(value.y) and is_finite(value.z)


func _try_reactivate_dormant(player_position: Vector3) -> bool:
    if _region_simulation == null:
        return false
    var records: Array = []
    if _region_simulation.has_method("get_dormant_entities_near"):
        records = _region_simulation.call("get_dormant_entities_near", player_position, SPAWN_MAX_DISTANCE, 32)
    elif _region_simulation.has_method("get_dormant_entities"):
        records = _region_simulation.call("get_dormant_entities")
    else:
        return false
    for record_value in records:
        if typeof(record_value) != TYPE_DICTIONARY:
            continue
        var candidate: Dictionary = record_value
        var position_value: Variant = candidate.get("position", Vector3.ZERO)
        var position := Vector3.ZERO
        if position_value is Vector3:
            position = position_value
        if not _is_finite_vector(position):
            continue
        var distance := float(_world.call("wrapped_distance", player_position, position)) if _world != null and _world.has_method("wrapped_distance") else player_position.distance_to(position)
        if not is_finite(distance) or distance < 4.0 or distance > SPAWN_MAX_DISTANCE:
            continue
        var species_id := StringName(candidate.get("species_id", ""))
        var kind: StringName
        match species_id:
            &"grazer":
                kind = &"grazer"
            &"predator":
                kind = &"predator"
            &"moth":
                kind = &"moth"
            _:
                continue
        var region_key := String(candidate.get("region_key", ""))
        if region_key.is_empty():
            region_key = String(_region_simulation.call("region_key_for_position", position))
        var claimed: Dictionary = {}
        var saved_entity_id := StringName(candidate.get("entity_id", ""))
        if saved_entity_id != &"":
            if not _region_simulation.has_method("claim_dormant_entity_by_id"):
                continue
            claimed = _region_simulation.call("claim_dormant_entity_by_id", saved_entity_id)
        else:
            if not _region_simulation.has_method("claim_anonymous_population"):
                continue
            claimed = _region_simulation.call("claim_anonymous_population", region_key, species_id, position, true)
        if claimed.is_empty():
            continue
        if spawn_creature(kind, position, claimed):
            return true
        if bool(claimed.get("persistent_identity", false)):
            _region_simulation.call(
                "store_dormant_entity",
                StringName(claimed.get("entity_id", "")),
                species_id,
                position,
                claimed.get("state", {}),
                true,
                String(claimed.get("region_key", region_key))
            )
        else:
            # Anonymous claims have no identity record to restore. Return the
            # count to its original region instead of deriving a new region
            # from the nearby fallback spawn position.
            var claimed_region := String(claimed.get("region_key", region_key))
            _region_simulation.call("adjust_population", claimed_region, species_id, 1)
    return false

func _spawn_position(player_position: Vector3, ground_offset: float = 0.65) -> Vector3:
	var angle := _spawn_rng.randf_range(0.0, TAU)
	var distance := _spawn_rng.randf_range(SPAWN_MIN_DISTANCE, SPAWN_MAX_DISTANCE)
	var offset := Vector3(cos(angle) * distance, 0.0, sin(angle) * distance)
	var position := player_position + offset
	if _world != null and _world.has_method("wrap_coordinate"):
		position.x = _world.call("wrap_coordinate", position.x)
		position.z = _world.call("wrap_coordinate", position.z)
	position.y = 1.0
	if _world != null:
		var clipmap := _world.get_node_or_null("PlayableTerrain")
		if clipmap != null and clipmap.has_method("get_visual_surface_height_at"):
			position.y = float(clipmap.call("get_visual_surface_height_at", position.x, position.z)) + maxf(ground_offset, 0.0)
	return position

func _spawn_grazer(position: Vector3, inherited_genome: Dictionary = {}, restore_record: Dictionary = {}) -> Node3D:
	var creature := SeedriftGrazer.new()
	creature.name = "Grazer_%d" % _spawned.size()
	creature.position = position
	if not inherited_genome.is_empty():
		creature.set_genome(inherited_genome)
		creature.set_meta("seedrift_inherited_genome", true)
	_attach_body(creature, 0.65)
	_attach_visual(creature, "res://scripts/creatures/grazer_visual.gd")
	_attach_scannable(creature, &"bloomfields_grazer", "Bloomfields grazer", "Open flats", "Peaceful unless crowded", &"organic_unit", 0.65)
	return _register(creature, &"grazer", restore_record)

## Produces a persistent, individually inherited grazer. Parents must be mature,
## healthy, energetic, nearby, and off cooldown; population remains cap-bounded.
func reproduce_grazer(parent_a: Node3D, parent_b: Node3D) -> Node3D:
	_prune()
	if parent_a == null or parent_b == null or parent_a == parent_b:
		return null
	if not is_instance_valid(parent_a) or not is_instance_valid(parent_b):
		return null
	if not (parent_a is SeedriftGrazer) or not (parent_b is SeedriftGrazer):
		return null
	if _world == null or _spawned.size() >= population_cap:
		return null
	var first := parent_a as SeedriftGrazer
	var second := parent_b as SeedriftGrazer
	if not first.can_reproduce() or not second.can_reproduce():
		return null
	var separation := float(_world.call("wrapped_distance", first.global_position, second.global_position)) if _world.has_method("wrapped_distance") else first.global_position.distance_to(second.global_position)
	if separation > 8.0:
		return null
	var next_birth_serial := _genome_birth_serial + 1
	var parent_ids: Array[String] = [String(first.get_meta("seedrift_entity_id", first.name)), String(second.get_meta("seedrift_entity_id", second.name))]
	parent_ids.sort()
	var seed := hash("%s|%s|%d" % [parent_ids[0], parent_ids[1], next_birth_serial])
	var placement: Dictionary = _find_offspring_position(first, second, seed)
	if not bool(placement.get("valid", false)):
		return null
	_genome_birth_serial = next_birth_serial
	var child_position: Vector3 = placement.get("position", Vector3.ZERO)
	var child_genome := SeedriftGenome.inherit(first.get_genome(), second.get_genome(), seed)
	var child := _spawn_grazer(child_position, child_genome)
	first.mark_reproduced()
	second.mark_reproduced()
	return child

func _find_offspring_position(first: Node3D, second: Node3D, seed: int) -> Dictionary:
	var parent_delta: Vector3 = _world.call("wrapped_delta", first.global_position, second.global_position) if _world != null and _world.has_method("wrapped_delta") else second.global_position - first.global_position
	var midpoint := first.global_position + parent_delta * 0.5
	var placement_rng := RandomNumberGenerator.new()
	placement_rng.seed = maxi(absi(seed ^ 0xB17), 1)
	for _attempt in range(8):
		var angle := placement_rng.randf_range(0.0, TAU)
		var radius := placement_rng.randf_range(1.4, 2.2)
		var candidate := midpoint + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		if _world != null and _world.has_method("wrap_coordinate"):
			candidate.x = _world.call("wrap_coordinate", candidate.x)
			candidate.z = _world.call("wrap_coordinate", candidate.z)
		if _has_offspring_space(candidate, first, second):
			return {"valid": true, "position": candidate}
	return {"valid": false, "position": midpoint}

func _has_offspring_space(position: Vector3, parent_a: Node3D, parent_b: Node3D) -> bool:
	if _spatial_index == null:
		return false
	for entity_id in _spatial_index.query_radius(position, 4.0):
		var other := _indexed_creatures.get(entity_id) as Node3D
		if other == null or not is_instance_valid(other) or other == parent_a or other == parent_b or other.is_queued_for_deletion():
			continue
		if _world != null and not _world.is_ancestor_of(other):
			continue
		var species_id := StringName(other.get_meta("seedrift_species_id", _species_for_creature(other)))
		if species_id not in [&"grazer", &"predator", &"moth"]:
			continue
		var distance := float(_world.call("wrapped_distance", position, other.global_position)) if _world != null and _world.has_method("wrapped_distance") else position.distance_to(other.global_position)
		var minimum_distance := 1.25 if species_id == &"grazer" else (3.0 if species_id == &"predator" else 1.0)
		if distance < minimum_distance:
			return false
	return true

func _try_reproduce_grazers() -> void:
	if _spatial_index == null or _spawned.size() >= population_cap:
		return
	for value in _spawned:
		var parent := value as SeedriftGrazer
		if parent == null or not is_instance_valid(parent) or not parent.can_reproduce():
			continue
		var parent_id := StringName(parent.get_meta("seedrift_entity_id", ""))
		for neighbor_id in _spatial_index.query_radius(parent.global_position, 8.0):
			if neighbor_id == parent_id:
				continue
			var candidate := _indexed_creatures.get(neighbor_id) as Node3D
			if candidate == null or not is_instance_valid(candidate):
				continue
			if StringName(candidate.get_meta("seedrift_species_id", "")) != &"grazer":
				continue
			if reproduce_grazer(parent, candidate) != null:
				return

func reproduce_predator(parent_a: Node3D, parent_b: Node3D) -> Node3D:
	_prune()
	if parent_a == null or parent_b == null or parent_a == parent_b:
		return null
	if not is_instance_valid(parent_a) or not is_instance_valid(parent_b):
		return null
	if not (parent_a is SeedriftPredator) or not (parent_b is SeedriftPredator):
		return null
	if _world == null or _spawned.size() >= population_cap:
		return null
	var first := parent_a as SeedriftPredator
	var second := parent_b as SeedriftPredator
	if not first.can_reproduce() or not second.can_reproduce():
		return null
	var separation := float(_world.call("wrapped_distance", first.global_position, second.global_position)) if _world.has_method("wrapped_distance") else first.global_position.distance_to(second.global_position)
	if separation > 8.0:
		return null
	var next_birth_serial := _genome_birth_serial + 1
	var parent_ids: Array[String] = [String(first.get_meta("seedrift_entity_id", first.name)), String(second.get_meta("seedrift_entity_id", second.name))]
	parent_ids.sort()
	var seed := hash("predator|%s|%s|%d" % [parent_ids[0], parent_ids[1], next_birth_serial])
	var placement: Dictionary = _find_offspring_position(first, second, seed)
	if not bool(placement.get("valid", false)):
		return null
	_genome_birth_serial = next_birth_serial
	var child_genome := SeedriftGenome.inherit(first.get_genome(), second.get_genome(), seed)
	var child := _spawn_predator(placement.get("position", Vector3.ZERO), {}, child_genome)
	first.mark_reproduced()
	second.mark_reproduced()
	return child

func _try_reproduce_predators() -> void:
	if _spatial_index == null or _spawned.size() >= population_cap:
		return
	for value in _spawned:
		var parent := value as SeedriftPredator
		if parent == null or not is_instance_valid(parent) or not parent.can_reproduce():
			continue
		var parent_id := StringName(parent.get_meta("seedrift_entity_id", ""))
		for neighbor_id in _spatial_index.query_radius(parent.global_position, 8.0):
			if neighbor_id == parent_id:
				continue
			var candidate := _indexed_creatures.get(neighbor_id) as Node3D
			if candidate == null or not is_instance_valid(candidate):
				continue
			if StringName(candidate.get_meta("seedrift_species_id", "")) != &"predator":
				continue
			if reproduce_predator(parent, candidate) != null:
				return

func _spawn_predator(position: Vector3, restore_record: Dictionary = {}, inherited_genome: Dictionary = {}) -> Node3D:
	var creature := SeedriftPredator.new()
	creature.name = "Predator_%d" % _spawned.size()
	creature.position = position
	if not inherited_genome.is_empty():
		creature.set_genome(inherited_genome)
		creature.set_meta("seedrift_inherited_genome", true)
	_attach_body(creature, 0.62)
	_attach_visual(creature, "res://scripts/creatures/predator_visual.gd")
	_attach_scannable(creature, &"rift_stalker", "Rift stalker", "Relay Scar edge", "Predatory — keeps its distance", &"predator_core", 0.62)
	return _register(creature, &"predator", restore_record)

func reproduce_moth(parent_a: Node3D, parent_b: Node3D) -> Node3D:
	_prune()
	if parent_a == null or parent_b == null or parent_a == parent_b:
		return null
	if not is_instance_valid(parent_a) or not is_instance_valid(parent_b):
		return null
	if not (parent_a is SeedriftLumenMoth) or not (parent_b is SeedriftLumenMoth):
		return null
	if _world == null or _spawned.size() >= population_cap:
		return null
	var first := parent_a as SeedriftLumenMoth
	var second := parent_b as SeedriftLumenMoth
	if not first.can_reproduce() or not second.can_reproduce():
		return null
	var separation := float(_world.call("wrapped_distance", first.global_position, second.global_position)) if _world.has_method("wrapped_distance") else first.global_position.distance_to(second.global_position)
	if separation > 6.0:
		return null
	var next_birth_serial := _genome_birth_serial + 1
	var parent_ids: Array[String] = [String(first.get_meta("seedrift_entity_id", first.name)), String(second.get_meta("seedrift_entity_id", second.name))]
	parent_ids.sort()
	var seed := hash("moth|%s|%s|%d" % [parent_ids[0], parent_ids[1], next_birth_serial])
	var placement: Dictionary = _find_offspring_position(first, second, seed)
	if not bool(placement.get("valid", false)):
		return null
	_genome_birth_serial = next_birth_serial
	var child_genome := SeedriftGenome.inherit(first.get_genome(), second.get_genome(), seed)
	var child := _spawn_moth(placement.get("position", Vector3.ZERO), {}, child_genome)
	first.mark_reproduced()
	second.mark_reproduced()
	return child

func _try_reproduce_moths() -> void:
	if _spatial_index == null or _spawned.size() >= population_cap:
		return
	for value in _spawned:
		var parent := value as SeedriftLumenMoth
		if parent == null or not is_instance_valid(parent) or not parent.can_reproduce():
			continue
		var parent_id := StringName(parent.get_meta("seedrift_entity_id", ""))
		for neighbor_id in _spatial_index.query_radius(parent.global_position, 6.0):
			if neighbor_id == parent_id:
				continue
			var candidate := _indexed_creatures.get(neighbor_id) as Node3D
			if candidate == null or not is_instance_valid(candidate):
				continue
			if StringName(candidate.get_meta("seedrift_species_id", "")) != &"moth":
				continue
			if reproduce_moth(parent, candidate) != null:
				return

func _spawn_moth(position: Vector3, restore_record: Dictionary = {}, inherited_genome: Dictionary = {}) -> Node3D:
	var creature := SeedriftLumenMoth.new()
	creature.name = "Moth_%d" % _spawned.size()
	if not inherited_genome.is_empty():
		creature.set_genome(inherited_genome)
		creature.set_meta("seedrift_inherited_genome", true)
	creature.position = position if not restore_record.is_empty() or not inherited_genome.is_empty() else position + Vector3.UP * 1.6
	_attach_scannable(creature, &"lumen_moth", "Lumen moth", "Night air", "Harmless, skittish pollinator", &"lumen_dust", 0.3)
	return _register(creature, &"moth", restore_record)

func _attach_body(creature: CharacterBody3D, radius: float) -> void:
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = radius
	shape.height = radius * 2.0
	collision.shape = shape
	creature.add_child(collision)

func _attach_visual(creature: Node3D, script_path: String) -> void:
	var visual := Node3D.new()
	visual.name = "Visual"
	visual.set_script(load(script_path))
	creature.add_child(visual)

func _attach_scannable(creature: Node3D, discovery_id: StringName, display_name: String, habitat: String, risk: String, sample_item: StringName, radius: float) -> void:
	var target := StaticBody3D.new()
	target.name = "ScanTarget"
	target.collision_layer = 4
	target.collision_mask = 0
	target.set_script(load("res://scripts/systems/scannable.gd"))
	target.set("discovery_id", discovery_id)
	target.set("display_name", display_name)
	target.set("habitat", habitat)
	target.set("risk", risk)
	target.set("sample_item_id", sample_item)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = radius
	collision.shape = shape
	target.add_child(collision)
	creature.add_child(target)

func _register(creature: Node3D, species_id: StringName, supplied_record: Dictionary = {}) -> Node3D:
	_world.add_child(creature)
	var region_key := ""
	var entity_id: StringName
	var restored_record: Dictionary = supplied_record.duplicate(true)
	var restored_position := creature.global_position
	if not restored_record.is_empty():
		entity_id = StringName(restored_record.get("entity_id", ""))
		# Older snapshots may not contain region_key. Derive their ownership
		# from the saved location, never from the temporary reactivation point.
		var saved_position: Variant = restored_record.get("position", restored_position)
		if typeof(saved_position) == TYPE_ARRAY and saved_position.size() >= 3:
			var candidate_position := Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
			if _is_finite_vector(candidate_position):
				restored_position = candidate_position
		elif saved_position is Vector3 and _is_finite_vector(saved_position):
			restored_position = saved_position
	if _region_simulation != null:
		# A restored identity belongs to its persisted region, not necessarily
		# the temporary nearby coordinate used to construct its scene node.
		region_key = String(restored_record.get("region_key", ""))
		if region_key.is_empty():
			region_key = String(_region_simulation.call("region_key_for_position", restored_position))
		if _region_simulation.has_method("ensure_region"):
			_region_simulation.call("ensure_region", region_key)
		if restored_record.is_empty():
			restored_record = _region_simulation.call("claim_dormant_entity", region_key, species_id, creature.global_position, true)
			if not restored_record.is_empty():
				var claimed_region := String(restored_record.get("region_key", ""))
				if not claimed_region.is_empty():
					region_key = claimed_region
					if _region_simulation.has_method("ensure_region"):
						_region_simulation.call("ensure_region", region_key)
		if not restored_record.is_empty():
			entity_id = StringName(restored_record.get("entity_id", ""))
			# The record may have been claimed internally above, after the
			# initial supplied-record position was inspected.
			var claimed_position: Variant = restored_record.get("position", restored_position)
			if typeof(claimed_position) == TYPE_ARRAY and claimed_position.size() >= 3:
				var candidate_position := Vector3(float(claimed_position[0]), float(claimed_position[1]), float(claimed_position[2]))
				if _is_finite_vector(candidate_position):
					restored_position = candidate_position
			elif claimed_position is Vector3 and _is_finite_vector(claimed_position):
				restored_position = claimed_position
		if entity_id == &"":
			entity_id = StringName(_region_simulation.call("allocate_entity_id", species_id))
	creature.set_meta("seedrift_entity_id", entity_id)
	creature.set_meta("seedrift_species_id", species_id)
	creature.set_meta("seedrift_region_key", region_key)
	creature.set_meta("seedrift_persistent_identity", bool(restored_record.get("persistent_identity", false)))
	_seed_creature_behavior_rng(creature, entity_id)
	var restored_state: Dictionary = restored_record.get("state", {})
	var has_saved_genome := restored_state.has("genome")
	if creature is SeedriftGrazer and not has_saved_genome and not bool(creature.get_meta("seedrift_inherited_genome", false)):
		(creature as SeedriftGrazer).initialize_genome(hash(String(entity_id)))
	elif creature is SeedriftPredator and not has_saved_genome and not bool(creature.get_meta("seedrift_inherited_genome", false)):
		creature.initialize_genome(hash(String(entity_id)))
	elif creature is SeedriftLumenMoth and not has_saved_genome and not bool(creature.get_meta("seedrift_inherited_genome", false)):
		creature.initialize_genome(hash(String(entity_id)))
	_spawned.append(creature)
	if not restored_record.is_empty():
		creature.global_position = restored_position
		if creature.has_method("restore_persistence_state"):
			creature.call("restore_persistence_state", restored_record.get("state", {}))
		var restored_scannable := _find_scannable_for_creature(creature)
		if restored_scannable != null:
			restored_scannable.set("scanned", bool(restored_state.get("scanned", false)))
	var genome_recorded := bool(restored_record.get("genome_recorded", restored_state.get("genome_recorded", false)))
	if creature is SeedriftGrazer or creature is SeedriftPredator or creature is SeedriftLumenMoth:
		if not genome_recorded and _region_simulation != null and _region_simulation.has_method("record_individual_genome"):
			var genome: Dictionary = creature.call("get_genome")
			_region_simulation.call("record_individual_genome", region_key, species_id, genome)
			genome_recorded = true
		creature.set_meta("seedrift_genome_recorded", genome_recorded)
	if _spatial_index != null:
		_spatial_index.insert(entity_id, creature.global_position)
		_indexed_creatures[entity_id] = creature
	creature_spawned.emit(entity_id if entity_id != &"" else StringName(creature.name))
	return creature

func _store_dormant(creature: Node3D) -> bool:
	if _region_simulation == null or not is_instance_valid(creature):
		return false
	var entity_id := StringName(creature.get_meta("seedrift_entity_id", ""))
	var species_id := StringName(creature.get_meta("seedrift_species_id", ""))
	if entity_id == &"" or species_id == &"":
		return false
	var state_data: Dictionary = {}
	if creature.has_method("get_persistence_state"):
		var captured: Variant = creature.call("get_persistence_state")
		if typeof(captured) == TYPE_DICTIONARY:
			state_data = captured
	var scannable := _find_scannable_for_creature(creature)
	if scannable != null:
		state_data["scanned"] = bool(scannable.get("scanned"))
	state_data["genome_recorded"] = bool(creature.get_meta("seedrift_genome_recorded", false))
	var stored := bool(_region_simulation.call("store_dormant_entity", entity_id, species_id, creature.global_position, state_data, bool(creature.get_meta("seedrift_persistent_identity", false))))
	if not stored:
		return false
	if _spatial_index != null:
		_spatial_index.remove(entity_id)
	_indexed_creatures.erase(entity_id)
	return true



func _find_scannable_for_creature(creature: Node3D) -> Node:
	if creature == null or not is_instance_valid(creature):
		return null
	# Ecosystem-created fauna attach ScanTarget directly. Resolve that common
	# path in O(1); retain the ancestry lookup for older/authored scene layouts.
	var direct_target := creature.get_node_or_null("ScanTarget")
	if direct_target != null and is_instance_valid(direct_target) and direct_target.is_in_group("scannables"):
		return direct_target
	for candidate in get_tree().get_nodes_in_group("scannables"):
		var current: Node = candidate
		while current != null and current != creature:
			current = current.get_parent()
		if current == creature:
			return candidate
	return null


## Returns only resource nodes in the requested wrapped XZ radius. Resource
## membership is event-driven; positions are refreshed by a bounded round-robin
## pass, with update_resource_spatial_position() available for immediate updates.
func query_nearby_resources(position: Vector3, radius: float) -> Array[Node3D]:
	var result: Array[Node3D] = []
	if _resource_spatial_index == null or not _is_finite_vector(position) or not is_finite(radius) or radius < 0.0:
		return result
	for resource_id in _resource_spatial_index.query_radius(position, radius):
		var resource := _indexed_resources.get(resource_id) as Node3D
		if resource == null or not is_instance_valid(resource) or resource.is_queued_for_deletion():
			continue
		result.append(resource)
	return result

func update_resource_spatial_position(resource: Node3D) -> bool:
	if resource == null or not is_instance_valid(resource) or _resource_spatial_index == null or not resource.is_inside_tree() or not _is_finite_vector(resource.global_position):
		return false
	var resource_id := StringName("resource:%d" % resource.get_instance_id())
	if not _indexed_resources.has(resource_id):
		_register_spatial_resource(resource)
		return _indexed_resources.has(resource_id)
	return _resource_spatial_index.update(resource_id, resource.global_position)

func _register_spatial_resource(node: Node) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree() or not node.is_in_group("resource_nodes"):
		return
	var resource := node as Node3D
	if resource == null or _resource_spatial_index == null or not _is_finite_vector(resource.global_position):
		return
	var resource_id := StringName("resource:%d" % resource.get_instance_id())
	if _indexed_resources.has(resource_id):
		_resource_spatial_index.update(resource_id, resource.global_position)
		return
	_indexed_resources[resource_id] = resource
	_resource_spatial_index.insert(resource_id, resource.global_position)
	_resource_spatial_indices[resource.get_instance_id()] = _resource_spatial_cache.size()
	_resource_spatial_cache.append(resource)

func query_nearby_species(position: Vector3, radius: float, species_id: StringName) -> Array[Node3D]:
	var result: Array[Node3D] = []
	if _spatial_index == null or not _is_finite_vector(position) or not is_finite(radius) or radius < 0.0 or species_id == &"":
		return result
	for entity_id in _spatial_index.query_radius(position, radius):
		var creature := _indexed_creatures.get(entity_id) as Node3D
		if creature == null or not is_instance_valid(creature):
			continue
		if StringName(creature.get_meta("seedrift_species_id", "")) == species_id:
			result.append(creature)
	return result

func _record_scene_genome(creature: Node3D) -> void:
	if not (creature is SeedriftGrazer or creature is SeedriftPredator or creature is SeedriftLumenMoth) or bool(creature.get_meta("seedrift_genome_recorded", false)):
		return
	if _region_simulation == null or not _region_simulation.has_method("record_individual_genome"):
		return
	var entity_id := StringName(creature.get_meta("seedrift_entity_id", creature.name))
	if creature is SeedriftPredator:
		(creature as SeedriftPredator).initialize_genome(hash(String(entity_id)))
	elif creature is SeedriftLumenMoth:
		(creature as SeedriftLumenMoth).initialize_genome(hash(String(entity_id)))
	var species_id := _species_for_creature(creature)
	var genome: Dictionary = creature.call("get_genome")
	var region_key := String(_region_simulation.call("region_key_for_position", creature.global_position))
	if _region_simulation.has_method("ensure_region"):
		_region_simulation.call("ensure_region", region_key)
	_region_simulation.call("record_individual_genome", region_key, species_id, genome)
	creature.set_meta("seedrift_genome_recorded", true)

func _initialize_spatial_cache() -> void:
	if _world == null:
		_bind_world()
	for creature in get_tree().get_nodes_in_group("creatures"):
		_register_spatial_creature(creature)
	for resource in get_tree().get_nodes_in_group("resource_nodes"):
		_register_spatial_resource(resource)

func _on_spatial_node_added(node: Node) -> void:
	# Group membership is commonly assigned in _ready(), after node_added.
	_register_spatial_creature.call_deferred(node)
	_register_spatial_resource.call_deferred(node)

func _on_spatial_node_removed(node: Node) -> void:
	if node == null:
		return
	var instance_id := node.get_instance_id()
	if _spatial_creature_indices.has(instance_id):
		_spatial_cursor = _remove_spatial_cache_entry(instance_id)
		var entity_id := StringName(node.get_meta("seedrift_entity_id", ""))
		if entity_id != &"":
			if _spatial_index != null:
				_spatial_index.remove(entity_id)
			_indexed_creatures.erase(entity_id)
	var resource_id := StringName("resource:%d" % instance_id)
	if _resource_spatial_index != null:
		_resource_spatial_index.remove(resource_id)
	_indexed_resources.erase(resource_id)
	_resource_spatial_cursor = _remove_resource_spatial_cache_entry(instance_id)

func _register_spatial_creature(node: Node) -> void:
	if _world == null:
		_bind_world()
	if not is_instance_valid(node) or not node.is_inside_tree() or not node.is_in_group("creatures"):
		return
	var creature := node as Node3D
	if creature == null or not _is_finite_vector(creature.global_position):
		return
	var instance_id := creature.get_instance_id()
	if _spatial_creature_indices.has(instance_id):
		return
	var entity_id := StringName(creature.get_meta("seedrift_entity_id", ""))
	if entity_id == &"" or String(entity_id).begins_with("scene-"):
		var species_id := _species_for_creature(creature)
		entity_id = StringName("scene:%s" % String(creature.get_path()))
		creature.set_meta("seedrift_entity_id", entity_id)
		creature.set_meta("seedrift_species_id", species_id)
		creature.set_meta("seedrift_persistent_identity", true)
	_seed_creature_behavior_rng(creature, entity_id)
	_record_scene_genome(creature)
	_spatial_creature_indices[instance_id] = _spatial_creature_cache.size()
	_spatial_creature_cache.append(creature)
	if _spatial_index != null:
		_spatial_index.insert(entity_id, creature.global_position)
	_indexed_creatures[entity_id] = creature

func _remove_spatial_cache_entry(instance_id: int) -> int:
	if not _spatial_creature_indices.has(instance_id):
		return 0 if _spatial_creature_cache.is_empty() else posmod(_spatial_cursor, _spatial_creature_cache.size())
	var removed_index := int(_spatial_creature_indices[instance_id])
	var last_index := _spatial_creature_cache.size() - 1
	_spatial_creature_indices.erase(instance_id)
	if removed_index >= 0 and removed_index <= last_index:
		if removed_index != last_index:
			var moved := _spatial_creature_cache[last_index]
			_spatial_creature_cache[removed_index] = moved
			_spatial_creature_indices[moved.get_instance_id()] = removed_index
		_spatial_creature_cache.pop_back()
	if _spatial_creature_cache.is_empty():
		return 0
	if removed_index < _spatial_cursor:
		_spatial_cursor -= 1
	return posmod(_spatial_cursor, _spatial_creature_cache.size())

func _refresh_spatial_index() -> void:
	if _spatial_index == null or _spatial_creature_cache.is_empty():
		_spatial_cursor = 0
		return
	var initial_size := _spatial_creature_cache.size()
	var start_cursor := posmod(_spatial_cursor, initial_size)
	var count := mini(initial_size, MAX_SPATIAL_UPDATES_PER_FRAME)
	var next_instance_id := 0
	if count < initial_size:
		var next_creature := _spatial_creature_cache[posmod(start_cursor + count, initial_size)]
		if next_creature != null and is_instance_valid(next_creature):
			next_instance_id = next_creature.get_instance_id()
	var stale_instance_ids: Array[int] = []
	for offset in range(count):
		var index := posmod(start_cursor + offset, initial_size)
		var creature := _spatial_creature_cache[index]
		if creature == null or not is_instance_valid(creature):
			continue
		var instance_id := creature.get_instance_id()
		if creature.is_queued_for_deletion() or not creature.is_inside_tree() or not creature.is_in_group("creatures"):
			stale_instance_ids.append(instance_id)
			continue
		var entity_id := StringName(creature.get_meta("seedrift_entity_id", ""))
		if entity_id == &"":
			stale_instance_ids.append(instance_id)
			continue
		# Keep the previous valid hash position if a transient transform becomes
		# non-finite; a later finite transform can update the same entry.
		if _is_finite_vector(creature.global_position):
			_spatial_index.update(entity_id, creature.global_position)
			_indexed_creatures[entity_id] = creature
	for instance_id in stale_instance_ids:
		var stale_creature := _spatial_creature_cache[_spatial_creature_indices[instance_id]] if _spatial_creature_indices.has(instance_id) else null
		if stale_creature != null and is_instance_valid(stale_creature):
			var stale_entity_id := StringName(stale_creature.get_meta("seedrift_entity_id", ""))
			if stale_entity_id != &"":
				_spatial_index.remove(stale_entity_id)
				_indexed_creatures.erase(stale_entity_id)
		_remove_spatial_cache_entry(instance_id)
	if _spatial_creature_cache.is_empty():
		_spatial_cursor = 0
	elif next_instance_id != 0 and _spatial_creature_indices.has(next_instance_id):
		_spatial_cursor = int(_spatial_creature_indices[next_instance_id])
	else:
		_spatial_cursor = posmod(start_cursor, _spatial_creature_cache.size())

func _remove_resource_spatial_cache_entry(instance_id: int) -> int:
	if not _resource_spatial_indices.has(instance_id):
		return 0 if _resource_spatial_cache.is_empty() else posmod(_resource_spatial_cursor, _resource_spatial_cache.size())
	var removed_index := int(_resource_spatial_indices[instance_id])
	var last_index := _resource_spatial_cache.size() - 1
	_resource_spatial_indices.erase(instance_id)
	if removed_index >= 0 and removed_index <= last_index:
		if removed_index != last_index:
			var moved := _resource_spatial_cache[last_index]
			_resource_spatial_cache[removed_index] = moved
			_resource_spatial_indices[moved.get_instance_id()] = removed_index
		_resource_spatial_cache.pop_back()
	if _resource_spatial_cache.is_empty():
		return 0
	if removed_index < _resource_spatial_cursor:
		_resource_spatial_cursor -= 1
	return posmod(_resource_spatial_cursor, _resource_spatial_cache.size())

func _refresh_resource_spatial_index() -> void:
	if _resource_spatial_index == null or _resource_spatial_cache.is_empty():
		_resource_spatial_cursor = 0
		return
	var initial_size := _resource_spatial_cache.size()
	var start_cursor := posmod(_resource_spatial_cursor, initial_size)
	var count := mini(initial_size, MAX_RESOURCE_SPATIAL_UPDATES_PER_FRAME)
	var next_instance_id := 0
	if count < initial_size:
		var next_resource := _resource_spatial_cache[posmod(start_cursor + count, initial_size)]
		if next_resource != null and is_instance_valid(next_resource):
			next_instance_id = next_resource.get_instance_id()
	var stale_instance_ids: Array[int] = []
	for offset in range(count):
		var index := posmod(start_cursor + offset, initial_size)
		var resource := _resource_spatial_cache[index]
		if resource == null or not is_instance_valid(resource):
			continue
		var instance_id := resource.get_instance_id()
		if resource.is_queued_for_deletion() or not resource.is_inside_tree() or not resource.is_in_group("resource_nodes"):
			stale_instance_ids.append(instance_id)
			continue
		# Keep regional flora totals synchronized with the same bounded
		# movement refresh that maintains the resource spatial index.
		# Non-finite transforms retain their previous valid index and region.
		if not _is_finite_vector(resource.global_position):
			continue
		if resource.has_method("sync_flora_population_region"):
			resource.call("sync_flora_population_region")
		var resource_id := StringName("resource:%d" % instance_id)
		if not _indexed_resources.has(resource_id):
			_indexed_resources[resource_id] = resource
			_resource_spatial_index.insert(resource_id, resource.global_position)
			continue
		_resource_spatial_index.update(resource_id, resource.global_position)
	for instance_id in stale_instance_ids:
		_resource_spatial_index.remove(StringName("resource:%d" % instance_id))
		_indexed_resources.erase(StringName("resource:%d" % instance_id))
		_remove_resource_spatial_cache_entry(instance_id)
	if _resource_spatial_cache.is_empty():
		_resource_spatial_cursor = 0
	elif next_instance_id != 0 and _resource_spatial_indices.has(next_instance_id):
		# Resume at the first actor after the original bounded batch, even if
		# stale entries before it were compacted out of the cache.
		_resource_spatial_cursor = int(_resource_spatial_indices[next_instance_id])
	else:
		_resource_spatial_cursor = posmod(start_cursor, _resource_spatial_cache.size())

func _seed_creature_behavior_rng(creature: Node3D, entity_id: StringName) -> void:
	if creature == null or bool(creature.get_meta("seedrift_behavior_rng_seeded", false)):
		return
	if not creature.has_method("set_deterministic_seed"):
		return
	var world_seed_value: Variant = _world.get("planet_seed") if _world != null else null
	var world_seed := int(world_seed_value) if world_seed_value != null else 137
	var seed_value := hash("%d|%s" % [world_seed, String(entity_id)])
	creature.call("set_deterministic_seed", seed_value)
	creature.set_meta("seedrift_behavior_rng_seeded", true)

func _species_for_creature(creature: Node3D) -> StringName:
	if creature is SeedriftGrazer:
		return &"grazer"
	if creature is SeedriftPredator:
		return &"predator"
	if creature is SeedriftLumenMoth:
		return &"moth"
	return &"unknown"

func _prune() -> void:
	var alive: Array[Node3D] = []
	for creature in _spawned:
		if is_instance_valid(creature) and not creature.is_queued_for_deletion():
			alive.append(creature)
		elif is_instance_valid(creature):
			var entity_id := StringName(creature.get_meta("seedrift_entity_id", ""))
			if _spatial_index != null:
				_spatial_index.remove(entity_id)
			_indexed_creatures.erase(entity_id)
			creature.remove_from_group("creatures")
	_spawned = alive

func despawn_creature(creature: Node3D) -> bool:
	if creature == null or not is_instance_valid(creature):
		return false
	var index := _spawned.find(creature)
	if index < 0:
		return false
	if not _store_dormant(creature):
		return false
	_spawned.remove_at(index)
	creature.remove_from_group("creatures")
	creature.queue_free()
	return true

func _despawn_far(player_position: Vector3) -> void:
	if _spawned.is_empty():
		_despawn_cursor = 0
		return
	var original_count := _spawned.size()
	var start_cursor := posmod(_despawn_cursor, original_count)
	var checks := mini(original_count, MAX_DESPAWN_CHECKS_PER_FRAME)
	# The active list is not mutated until the batch has been evaluated, so
	# original indices remain stable. Avoid duplicating the full population
	# array just to inspect this bounded slice.
	var next_index := posmod(start_cursor + checks, original_count)
	var next_creature: Node3D = _spawned[next_index] if checks < original_count else null
	var removed: Dictionary = {}
	for offset in range(checks):
		var index := posmod(start_cursor + offset, original_count)
		var creature := _spawned[index]
		if creature == null or not is_instance_valid(creature) or creature.is_queued_for_deletion():
			removed[index] = true
			continue
		var distance := float(_world.call("wrapped_distance", player_position, creature.global_position)) if _world != null and _world.has_method("wrapped_distance") else player_position.distance_to(creature.global_position)
		if distance > despawn_distance and _store_dormant(creature):
			creature.remove_from_group("creatures")
			creature.queue_free()
			removed[index] = true
	var remove_indices: Array = removed.keys()
	remove_indices.sort()
	remove_indices.reverse()
	for index in remove_indices:
		if index >= 0 and index < _spawned.size():
			_spawned.remove_at(index)
	if _spawned.is_empty():
		_despawn_cursor = 0
	elif next_creature != null and is_instance_valid(next_creature):
		var next_live_index := _spawned.find(next_creature)
		_despawn_cursor = next_live_index if next_live_index >= 0 else posmod(start_cursor, _spawned.size())
	else:
		_despawn_cursor = posmod(start_cursor, _spawned.size())

func _is_night() -> bool:
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and game_state.has_method("is_night"):
		return bool(game_state.call("is_night"))
	return false

## Lumen moths hide during storms.
func _is_storm() -> bool:
	var weather := get_node_or_null("/root/WeatherController")
	return weather != null and weather.has_method("is_storm") and bool(weather.call("is_storm"))

func get_snapshot() -> Dictionary:
	_prune()
	_refresh_spatial_index()
	var entities: Array[Dictionary] = []
	var scene_entities: Array[Dictionary] = []
	for creature in _spawned:
		if not is_instance_valid(creature):
			continue
		var state_data: Dictionary = {}
		if creature.has_method("get_persistence_state"):
			var captured: Variant = creature.call("get_persistence_state")
			if typeof(captured) == TYPE_DICTIONARY:
				state_data = captured
		var scannable := _find_scannable_for_creature(creature)
		if scannable != null:
			state_data["scanned"] = bool(scannable.get("scanned"))
		entities.append({
			"entity_id": String(creature.get_meta("seedrift_entity_id", "")),
			"species_id": String(creature.get_meta("seedrift_species_id", "")),
			"position": [creature.global_position.x, creature.global_position.y, creature.global_position.z],
			"state": state_data,
			"persistent_identity": bool(creature.get_meta("seedrift_persistent_identity", false)),
			"genome_recorded": bool(creature.get_meta("seedrift_genome_recorded", false)),
		})
	for node in get_tree().get_nodes_in_group("creatures"):
		var creature := node as Node3D
		if creature == null or not is_instance_valid(creature) or creature.is_queued_for_deletion() or _spawned.has(creature):
			continue
		var scene_state: Dictionary = {}
		if creature.has_method("get_persistence_state"):
			var captured_scene: Variant = creature.call("get_persistence_state")
			if typeof(captured_scene) == TYPE_DICTIONARY:
				scene_state = captured_scene
		var scene_scannable := _find_scannable_for_creature(creature)
		if scene_scannable != null:
			scene_state["scanned"] = bool(scene_scannable.get("scanned"))
		scene_entities.append({
			"entity_id": String(creature.get_meta("seedrift_entity_id", "")),
			"species_id": String(creature.get_meta("seedrift_species_id", _species_for_creature(creature))),
			"path": String(creature.get_path()),
			"position": [creature.global_position.x, creature.global_position.y, creature.global_position.z],
			"state": scene_state,
			"persistent_identity": true,
			"genome_recorded": bool(creature.get_meta("seedrift_genome_recorded", false)),
		})
	return {"schema": 1, "entities": entities, "scene_entities": scene_entities, "genome_birth_serial": _genome_birth_serial, "reproduction_timer": _reproduction_timer, "spawn_rng_state": _spawn_rng.state}

func validate_snapshot(snapshot: Dictionary) -> bool:
	var incoming_schema := int(snapshot.get("schema", 0))
	var incoming: Variant = snapshot.get("entities", null)
	var scene_incoming: Variant = snapshot.get("scene_entities", [])
	if incoming_schema != 1 or typeof(incoming) != TYPE_ARRAY or typeof(scene_incoming) != TYPE_ARRAY:
		return false
	if _world == null:
		_bind_world()
	if _world == null:
		return false
	return _validate_restore_snapshot_records(incoming, scene_incoming)

func restore_snapshot(snapshot: Dictionary) -> bool:
	if not validate_snapshot(snapshot):
		return false
	var incoming: Array = snapshot.get("entities", [])
	var scene_incoming: Array = snapshot.get("scene_entities", [])
	_genome_birth_serial = maxi(int(snapshot.get("genome_birth_serial", 0)), 0)
	_reproduction_timer = clampf(float(snapshot.get("reproduction_timer", 10.0)), 0.0, 10.0)
	if snapshot.has("spawn_rng_state"):
		_spawn_rng.state = int(snapshot.get("spawn_rng_state", _spawn_rng.state))
	else:
		# Legacy saves predate RNG persistence; restart from the planet-derived seed.
		_spawn_rng.state = _spawn_rng_initial_state
	for creature in _spawned:
		if is_instance_valid(creature):
			var entity_id := StringName(creature.get_meta("seedrift_entity_id", ""))
			if _spatial_index != null:
				_spatial_index.remove(entity_id)
			creature.remove_from_group("creatures")
			creature.queue_free()
	_spawned.clear()
	_indexed_creatures.clear()
	if _spatial_index != null:
		_spatial_index.clear()
	for value in incoming:
		if typeof(value) != TYPE_DICTIONARY:
			continue
		var record: Dictionary = value
		var species_id := StringName(record.get("species_id", ""))
		var kind := species_id
		if kind not in [&"grazer", &"predator", &"moth"]:
			continue
		var saved_entity_id := String(record.get("entity_id", ""))
		if saved_entity_id.is_empty():
			continue
		var position_data: Variant = record.get("position", [])
		if typeof(position_data) != TYPE_ARRAY or position_data.size() < 3:
			continue
		var position := Vector3(float(position_data[0]), float(position_data[1]), float(position_data[2]))
		var state_data: Variant = record.get("state", {})
		if typeof(state_data) != TYPE_DICTIONARY:
			continue
		var spawned_ok := spawn_creature(kind, position, record)
		if not spawned_ok:
			return false
	for scene_value in scene_incoming:
		if typeof(scene_value) != TYPE_DICTIONARY:
			continue
		var scene_record: Dictionary = scene_value
		var scene_path := String(scene_record.get("path", ""))
		if scene_path.is_empty():
			continue
		var scene_lookup_path := scene_path.trim_prefix("/root/")
		var scene_creature := get_tree().root.get_node_or_null(NodePath(scene_lookup_path)) as Node3D
		if scene_creature == null:
			var root_relative_path := scene_path.trim_prefix("/root/")
			scene_creature = get_tree().root.get_node_or_null(NodePath(root_relative_path)) as Node3D
		if scene_creature == null:
			push_warning("Skipped saved scene creature because its path no longer exists: %s" % scene_path)
			continue
		if not scene_creature.has_method("restore_persistence_state"):
			push_warning("Skipped saved scene creature without persistence support: %s" % scene_path)
			continue
		var scene_entity_id := StringName(scene_record.get("entity_id", ""))
		if scene_entity_id != &"":
			scene_creature.set_meta("seedrift_entity_id", scene_entity_id)
		scene_creature.set_meta("seedrift_species_id", StringName(scene_record.get("species_id", _species_for_creature(scene_creature))))
		scene_creature.set_meta("seedrift_persistent_identity", true)
		scene_creature.set_meta("seedrift_genome_recorded", bool(scene_record.get("genome_recorded", false)))
		var scene_position: Variant = scene_record.get("position", [])
		if typeof(scene_position) == TYPE_ARRAY and scene_position.size() >= 3:
			scene_creature.global_position = Vector3(float(scene_position[0]), float(scene_position[1]), float(scene_position[2]))
		var scene_state: Variant = scene_record.get("state", {})
		if typeof(scene_state) == TYPE_DICTIONARY:
			scene_creature.call("restore_persistence_state", scene_state)
			var scene_scannable := _find_scannable_for_creature(scene_creature)
			if scene_scannable != null:
				scene_scannable.set("scanned", bool(scene_state.get("scanned", false)))
	_reproduction_timer = clampf(_reproduction_timer, 0.0, 10.0)
	_refresh_spatial_index()
	return _spawned.size() == incoming.size()

## Validate the complete snapshot before touching the currently running world.
## A malformed or incompatible save must not erase the live ecosystem first.
func _validate_restore_snapshot_records(incoming: Array, scene_incoming: Array) -> bool:
	if incoming.size() > maxi(population_cap, 0):
		return false
	var seen_ids: Dictionary = {}
	for value in incoming:
		if typeof(value) != TYPE_DICTIONARY:
			return false
		var record: Dictionary = value
		var species_id := StringName(record.get("species_id", ""))
		if species_id not in [&"grazer", &"predator", &"moth"]:
			return false
		var entity_id := String(record.get("entity_id", ""))
		if entity_id.is_empty() or seen_ids.has(entity_id):
			return false
		seen_ids[entity_id] = true
		var position: Variant = record.get("position", null)
		if typeof(position) != TYPE_ARRAY or position.size() < 3:
			return false
		for axis in range(3):
			if not is_finite(float(position[axis])):
				return false
		if typeof(record.get("state", null)) != TYPE_DICTIONARY:
			return false
	for value in scene_incoming:
		if typeof(value) != TYPE_DICTIONARY:
			return false
		var record: Dictionary = value
		var scene_path := String(record.get("path", ""))
		if scene_path.is_empty():
			return false
		var scene_lookup_path := scene_path.trim_prefix("/root/")
		var scene_creature := get_tree().root.get_node_or_null(NodePath(scene_lookup_path)) as Node3D
		if scene_creature == null or not scene_creature.has_method("restore_persistence_state"):
			return false
		if typeof(record.get("state", null)) != TYPE_DICTIONARY:
			return false
		var position: Variant = record.get("position", null)
		if typeof(position) != TYPE_ARRAY or position.size() < 3:
			return false
		for axis in range(3):
			if not is_finite(float(position[axis])):
				return false
		var entity_id := String(record.get("entity_id", ""))
		if not entity_id.is_empty():
			if seen_ids.has(entity_id):
				return false
			seen_ids[entity_id] = true
	return true

func get_population() -> int:
	_prune()
	return _spawned.size()

## Exposes count-based pressure signals without pretending to estimate engine heap bytes.
func get_metrics() -> Dictionary:
	_prune()
	var active_count := _spawned.size()
	var indexed_count := _spatial_index.size() if _spatial_index != null else 0
	var regional_metrics: Dictionary = _region_simulation.call("get_metrics") if _region_simulation != null and _region_simulation.has_method("get_metrics") else {}
	var flora_population_total := int(_region_simulation.call("get_total_flora_population")) if _region_simulation != null and _region_simulation.has_method("get_total_flora_population") else 0
	return {
		"active_spawned_creatures": active_count,
		"population_cap": maxi(population_cap, 1),
		"population_cap_utilization": float(active_count) / float(maxi(population_cap, 1)),
		"indexed_creatures": indexed_count,
		"indexed_creature_records": _indexed_creatures.size(),
		"indexed_resource_nodes": _resource_spatial_index.size() if _resource_spatial_index != null else 0,
		"indexed_resource_records": _indexed_resources.size(),
		"resource_spatial_cache_records": _resource_spatial_cache.size(),
		"regional_flora_population": maxi(flora_population_total, 0),
		"dormant_identity_records": int(regional_metrics.get("dormant_entity_records", 0)),
		"dormant_identity_capacity": int(regional_metrics.get("dormant_identity_capacity", 0)),
		"regional_record_count": int(regional_metrics.get("region_count", 0)),
	}

func get_spawned_creatures() -> Array[Node3D]:
	_prune()
	return _spawned.duplicate()
