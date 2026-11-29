extends SceneTree
## Dependency-free headless integration and performance test runner.
## Run from the project root:
## godot --headless --path . --script tests/automated_test_runner.gd

const MAIN_SCENE := "res://scenes/main/main.tscn"
const REPORT_PATH := "user://seedrift_automated_test_report.json"
const PHYSICS_BUDGET_MS := 8.0
const FRAME_BUDGET_MS := 16.7
const SAMPLE_WAIT_FRAMES := 360

var _main: Node
var _player: SeedriftPlayer
var _expedition: SeedriftExpeditionController
var _inventory: SeedriftInventory
var _splice_manager: SeedriftSpliceManager
var _game_state: Node
var _results: Array[Dictionary] = []
var _physics_samples_ms: Array[float] = []
var _frame_samples_ms: Array[float] = []
var _started_usec := 0

func _initialize() -> void:
    _started_usec = Time.get_ticks_usec()
    call_deferred("_run_suite")

func _run_suite() -> void:
    _main = load(MAIN_SCENE).instantiate()
    root.add_child(_main)
    await _wait_frames(3)
    _player = _main.get_node("Player") as SeedriftPlayer
    _check(_player != null, "player_instantiated", "Player node was not instantiated")
    _game_state = root.get_node_or_null("GameState")
    _check(_game_state != null, "game_state_autoload", "GameState autoload was not available")
    if _player == null:
        _finish_suite()
        return
    _expedition = _player.get_node("ExpeditionController") as SeedriftExpeditionController
    var player_visual := _player.get_node_or_null("Visual") as Node3D
    _check(player_visual != null and _count_mesh_descendants(player_visual) >= 10, "player_assembled_model", "Player visual did not build its assembled suit model")
    _inventory = _player.get_node("Inventory") as SeedriftInventory
    _splice_manager = _player.get_node("SpliceManager") as SeedriftSpliceManager
    var grazer := _main.get_node_or_null("Grazer")
    if grazer != null:
        grazer.process_mode = Node.PROCESS_MODE_DISABLED

    _test_input_map()
    await _test_initial_physics()
    _test_lumen_moth_content()
    _test_fungus_content()
    _test_signal_shard_content()
    _test_map_progression()
    _test_planetary_world()
    _diagnose_start_biome_offset()
    await _test_hud_presentation()
    await _test_movement_and_sprint()
    await _test_jump_and_camera()
    await _test_scan_and_sample()
    await _test_save_and_load()
    await _test_frame_budget()
    _finish_suite()

func _test_input_map() -> void:
    var required := [
        "move_forward", "move_back", "move_left", "move_right", "jump",
        "sprint", "interact", "toggle_camera", "save_game", "load_game"
    ]
    var missing: Array[String] = []
    for action in required:
        if not InputMap.has_action(action):
            missing.append(action)
    _check(missing.is_empty(), "input_map_actions", "Missing actions: " + str(missing))

func _test_initial_physics() -> void:
    await _wait_frames(30)
    _check(_player != null, "player_instantiated", "Player node was not instantiated")
    _check(_player.is_on_floor(), "player_stands_on_floor", "Player did not settle on the floor")
    _check(is_finite(_player.global_position.y), "player_position_finite", "Player Y position became invalid")
    _check(_player.global_position.y > -1.0, "player_not_below_world", "Player fell below the test world")

func _test_lumen_moth_content() -> void:
    var moth := _main.get_node_or_null("LumenMoth")
    var target := _main.get_node_or_null("LumenMoth/ScanTarget") as SeedriftScannable
    _check(moth != null, "lumen_moth_instantiated", "Lumen Moth node was not instantiated")
    _check(target != null, "lumen_moth_scannable", "Lumen Moth scan target was not instantiated")
    if target != null:
        _check(target.discovery_id == &"lumen_moth", "lumen_moth_discovery_id", "Unexpected discovery id: %s" % target.discovery_id)
        _check(target.sample_item_id == &"lumen_dust", "lumen_moth_sample_item", "Unexpected sample item: %s" % target.sample_item_id)
    _check(moth != null and moth.get_child_count() >= 8, "lumen_moth_detail_model", "Lumen Moth detail model was not assembled")

func _test_fungus_content() -> void:
    var fungus := _main.get_node_or_null("LowCyanFungus")
    var target := _main.get_node_or_null("LowCyanFungus") as SeedriftScannable
    _check(fungus != null, "low_cyan_fungus_instantiated", "Low-cyan fungus node was not instantiated")
    _check(target != null, "low_cyan_fungus_scannable", "Low-cyan fungus scan target was not instantiated")
    if target != null:
        _check(target.discovery_id == &"low_cyan_fungus", "low_cyan_fungus_discovery_id", "Unexpected discovery id: %s" % target.discovery_id)
        _check(target.sample_item_id == &"spore_cluster", "low_cyan_fungus_sample_item", "Unexpected sample item: %s" % target.sample_item_id)

func _test_signal_shard_content() -> void:
    var shard := _main.get_node_or_null("SignalShard") as SeedriftScannable
    _check(shard != null, "signal_shard_instantiated", "Resonant signal shard was not instantiated")
    if shard != null:
        _check(shard.discovery_id == &"resonant_signal_shard", "signal_shard_discovery_id", "Unexpected discovery id: %s" % shard.discovery_id)
        _check(shard.sample_item_id == &"signal_shard", "signal_shard_sample_item", "Unexpected sample item: %s" % shard.sample_item_id)
    var grazer_visual := _main.get_node_or_null("Grazer/Visual") as Node3D
    _check(grazer_visual != null and _count_mesh_descendants(grazer_visual) >= 10, "grazer_assembled_model", "Grazer visual did not build its assembled model")

func _test_map_progression() -> void:
    _check(_game_state != null, "game_state_autoload", "GameState autoload was not available")
    if _game_state == null:
        return
    _game_state.set("resonance_map_crafted", false)
    _game_state.set("map_coverage", 0.0)
    _check(_game_state.call("craft_resonance_map"), "map_crafting", "Resonance Map could not be crafted")
    _game_state.call("record_traversal", 10.0)
    _check(float(_game_state.get("map_coverage")) > 0.0, "map_traversal_progress", "Traversing did not increase map coverage")
    var expedition_status: Dictionary = _game_state.call("get_expedition_status")
    _check(int(expedition_status.get("rank", 0)) >= 1, "expedition_rank_available", "Expedition rank was not available")
    _check(int(expedition_status.get("biomes", 0)) >= 1, "expedition_biome_tracking", "Initial biome was not tracked")
    _check(float(expedition_status.get("distance", 0.0)) >= 10.0, "expedition_route_tracking", "Traversal distance was not tracked")

func _test_planetary_world() -> void:
    var world := _main as SeedriftPlanetaryWorld
    _check(world != null, "planetary_world_instantiated", "Planetary world controller was not instantiated")
    _check(_main.name == "SeedriftWorld", "main_scene_is_game_world", "Main scene root still identifies as a camera-test fixture")
    for legacy_node_name in ["Floor", "WestWall", "EastWall", "NorthPillar"]:
        _check(
            _main.get_node_or_null(legacy_node_name) == null,
            "legacy_arena_geometry_removed_" + legacy_node_name,
            "Main world still contains obsolete test-room geometry: %s" % legacy_node_name
        )
    _check(world != null and world.world_half_extent > 0.0, "planetary_world_bounds", "Planetary world bounds were invalid")
    _check(world != null and world.BIOME_NAMES.size() == 12, "planetary_biome_count", "Expected twelve blended planetary biomes")
    var world_environment := _main.get_node_or_null("WorldEnvironment") as WorldEnvironment
    _check(world_environment != null and world_environment.environment != null, "planetary_environment_present", "World environment resource was missing")
    if world_environment != null and world_environment.environment != null:
        var environment := world_environment.environment
        _check(environment.background_mode == Environment.BG_SKY, "procedural_sky_background", "World background is not using a sky resource")
        _check(environment.sky != null and environment.sky.sky_material is ProceduralSkyMaterial, "procedural_sky_material", "A lightweight procedural sky material was not assigned")
        _check(environment.fog_enabled and environment.fog_density > 0.0, "baseline_horizon_atmosphere", "Baseline horizon fog was not enabled")
    _check(world != null and &"tidewater_expanse" in world.BIOME_NAMES, "ocean_biome_present", "Tidewater Expanse biome was missing")
    _check(world != null and &"hollowroot_caverns" in world.BIOME_NAMES, "cave_biome_present", "Hollowroot Caverns biome was missing")
    _check(_game_state != null and _game_state.get("current_biome") != &"", "planetary_biome_state", "Current biome was not assigned")
    var playable_terrain := _main.get_node_or_null("PlayableTerrain") as SeedriftPlanetaryClipmap
    var collision_ring: Node3D
    var heightmap: HeightMapShape3D
    _check(playable_terrain != null, "planetary_clipmap", "Planetary clipmap was not instantiated")
    if playable_terrain != null:
        _check(playable_terrain.collision_enabled, "clipmap_collision_mode", "Clipmap collision mode was not enabled")
        _check(playable_terrain.get_ring_count() == 3, "clipmap_ring_count", "Expected three concentric terrain rings")
        collision_ring = playable_terrain.get_collision_ring()
        var collision_shape: CollisionShape3D
        if collision_ring != null:
            collision_shape = collision_ring.get_node_or_null("Collision/CollisionShape3D") as CollisionShape3D
        _check(collision_shape != null, "clipmap_collision_mesh", "Inner clipmap ring has no collision shape")
        if collision_shape != null:
            heightmap = collision_shape.shape as HeightMapShape3D
        _check(heightmap != null, "clipmap_heightmap_collision", "Inner terrain collision is not a HeightMapShape3D")
        if heightmap != null and collision_ring != null:
            var map_data: PackedFloat32Array = heightmap.map_data
            _check(heightmap.map_width == 17 and heightmap.map_depth == 17, "clipmap_heightmap_dimensions", "Heightmap does not match the 17x17 inner terrain grid")
            _check(map_data.size() == 289, "clipmap_heightmap_sample_count", "Heightmap must contain 289 terrain samples")
            var center_height: float = map_data[8 * 17 + 8]
            var expected_center_height: float = playable_terrain.get_visual_surface_height_at(collision_ring.position.x, collision_ring.position.z)
            _check(absf(center_height - expected_center_height) < 0.0001, "clipmap_heightmap_visual_alignment", "Collision center does not match the visible terrain height")
            _check(heightmap.get_max_height() - heightmap.get_min_height() > 0.05, "clipmap_heightmap_has_relief", "Terrain collision is still a flat plane")
    var environment_props := _main.get_node_or_null("EnvironmentProps") as SeedriftEnvironmentPropField
    _check(environment_props != null, "environment_prop_field", "3D environment prop field was not instantiated")
    if environment_props != null:
        _check(environment_props.get_created_prop_count() == 40, "environment_prop_count", "Expected 40 deterministic environment props")
        _check(environment_props.protected_spawn_radius >= 3.0, "environment_spawn_clearance", "Environment prop field did not reserve a safe player spawn radius")
        for child in environment_props.get_children():
            var child_node := child as Node3D
            if child_node == null:
                continue
            var child_position: Vector3 = child_node.position
            _check(child_position.distance_to(Vector3(0.0, child_position.y, 6.0)) >= environment_props.protected_spawn_radius, "environment_spawn_overlap_%s" % child.name, "Prop spawned inside the player clearance zone")
        var required_prop_prefixes := ["GiantFungus_", "RootArch_", "LuminousPool_", "SporeMotes_"]
        for prefix in required_prop_prefixes:
            var found := false
            for child in environment_props.get_children():
                if String(child.name).begins_with(prefix):
                    found = true
                    break
            _check(found, "environment_%s_present" % prefix.trim_suffix("_"), "Missing generated prop category: %s" % prefix)
        for corridor_name in ["BiomeCorridor_aurora_tundra", "BiomeCorridor_crystal_canopy", "BiomeCorridor_fungal_wetland", "BiomeCorridor_tidewater_expanse", "BiomeCorridor_saltwind_dunes", "BiomeCorridor_hollowroot_caverns", "BiomeCorridor_bloomfields", "BiomeCorridor_relay_scar", "BiomeCorridor_twilight_ridge", "BiomeCorridor_ember_mire", "BiomeCorridor_deepsea_shelf", "BiomeCorridor_crystal_grotto"]:
            var corridor := environment_props.get_node_or_null(corridor_name)
            _check(corridor != null, "environment_corridor_%s" % corridor_name, "Missing corridor zone: %s" % corridor_name)
            if corridor != null:
                _check(corridor.has_meta("display_name") and corridor.has_meta("climate_tagline"), "environment_profile_%s" % corridor_name, "Biome zone lacks a polished visual profile: %s" % corridor_name)
                _check(corridor.has_meta("fauna_roster") and corridor.has_meta("flora_roster") and corridor.has_meta("resource_type") and corridor.has_meta("hazard") and corridor.has_meta("landmark_role"), "environment_ecology_%s" % corridor_name, "Biome zone lacks complete ecology metadata: %s" % corridor_name)
    if world != null:
        var sampler_a := SeedriftPlanetSampler.new(424242)
        var sampler_b := SeedriftPlanetSampler.new(424242)
        var planet_sample_a := sampler_a.sample(0.8, -0.25)
        var planet_sample_b := sampler_b.sample(0.8, -0.25)
        _check(planet_sample_a == planet_sample_b, "planet_sampler_deterministic", "Identical planet seeds produced different samples")
        for field_name in ["temperature", "moisture", "erosion", "elevation_band"]:
            _check(float(planet_sample_a.get(field_name, -1.0)) >= 0.0 and float(planet_sample_a.get(field_name, -1.0)) <= 1.0, "planet_climate_%s_range" % field_name, "Climate field %s was outside 0..1" % field_name)
        _check(planet_sample_a.has("biome_scores") and planet_sample_a["biome_scores"].size() == 12, "planet_biome_scores", "Climate sampler did not return twelve biome scores")
        _check(float(planet_sample_a["ocean_depth"]) >= 0.0 and float(planet_sample_a["cave_signal"]) >= 0.0 and float(planet_sample_a["cave_signal"]) <= 1.0, "planet_sampler_ranges", "Planet sampler returned invalid terrain signals")
        var sample_position := Vector3(8.0, 1.2, -6.0)
        var planetary_coordinates := world.world_to_planetary(sample_position)
        var restored_position := world.planetary_to_world(planetary_coordinates, sample_position.y)
        _check(restored_position.distance_to(sample_position) < 0.05, "planetary_coordinate_round_trip", "Planetary coordinate conversion drifted: %s" % restored_position)
        _check(world.wrapped_distance(Vector3(16.5, 0.0, 0.0), Vector3(-16.5, 0.0, 0.0)) < 3.0, "planetary_seam_distance", "Seam crossing was measured as a long traversal")
        _player.global_position.x = world.world_half_extent
        await _wait_frames(2)
        _check(_player.global_position.x < 0.0, "planetary_x_wrap", "Player did not wrap across the planetary x boundary")
        if playable_terrain != null and collision_ring != null and heightmap != null:
            var refreshed_data: PackedFloat32Array = heightmap.map_data
            var refreshed_center: float = refreshed_data[8 * 17 + 8]
            var refreshed_expected: float = playable_terrain.get_visual_surface_height_at(collision_ring.position.x, collision_ring.position.z)
            _check(absf(refreshed_center - refreshed_expected) < 0.0001, "clipmap_heightmap_recentered_after_wrap", "Terrain collision data did not follow the wrapped player focus")
        var clipmap_metrics := playable_terrain.get_streaming_metrics() if playable_terrain != null else {}
        _results.append({"name": "clipmap_streaming_metrics", "passed": true, "detail": JSON.stringify(clipmap_metrics)})
        print("PASS: clipmap_streaming_metrics — %s" % JSON.stringify(clipmap_metrics))

func _diagnose_start_biome_offset() -> void:
    var world := _main as SeedriftPlanetaryWorld
    if world == null or _player == null:
        return
    var coordinates := world.world_to_planetary(_player.global_position)
    var sampler := SeedriftPlanetSampler.new(world.planet_seed)
    var best_longitude_offset: float = 0.0
    var best_latitude_offset: float = 0.0
    var best_distance: float = INF
    var found := false
    for latitude_step in range(-31, 32):
        var latitude_offset: float = float(latitude_step) * 0.05
        for longitude_step in range(-63, 64):
            var longitude_offset: float = float(longitude_step) * 0.05
            var sample: Dictionary = sampler.sample(
                coordinates.x + longitude_offset,
                clampf(coordinates.y + latitude_offset, -PI * 0.5, PI * 0.5)
            )
            if int(sample["biome_index"]) != 0:
                continue
            var angular_distance := Vector2(longitude_offset * cos(coordinates.y), latitude_offset).length()
            if angular_distance < best_distance:
                best_distance = angular_distance
                best_longitude_offset = longitude_offset
                best_latitude_offset = latitude_offset
                found = true
    if found:
        var refined_longitude: float = best_longitude_offset
        var refined_latitude: float = best_latitude_offset
        for latitude_step in range(-10, 11):
            var latitude_offset: float = best_latitude_offset + float(latitude_step) * 0.005
            for longitude_step in range(-10, 11):
                var longitude_offset: float = best_longitude_offset + float(longitude_step) * 0.005
                var sample: Dictionary = sampler.sample(
                    coordinates.x + longitude_offset,
                    clampf(coordinates.y + latitude_offset, -PI * 0.5, PI * 0.5)
                )
                if int(sample["biome_index"]) != 0:
                    continue
                var angular_distance := Vector2(longitude_offset * cos(coordinates.y), latitude_offset).length()
                if angular_distance < best_distance:
                    best_distance = angular_distance
                    refined_longitude = longitude_offset
                    refined_latitude = latitude_offset
        best_longitude_offset = refined_longitude
        best_latitude_offset = refined_latitude
    print(
        "START_BIOME_ORIENTATION_CANDIDATE: found=%s longitude=%.5f latitude=%.5f angular_distance=%.5f current=%s"
        % [str(found), best_longitude_offset, best_latitude_offset, best_distance, str(_game_state.get("current_biome")) if _game_state != null else "missing"]
    )


func _test_hud_presentation() -> void:
    var hud := _main.get_node_or_null("HUD") as CanvasLayer
    _check(hud != null, "hud_instantiated", "HUD CanvasLayer was not instantiated")
    if hud == null:
        return
    var icon_count := 0
    var loaded_texture_count := 0
    for child in hud.get_children():
        if child is TextureRect:
            icon_count += 1
            if child.texture != null:
                loaded_texture_count += 1
    _check(icon_count >= 10, "hud_texture_layers", "Expected artwork and icon layers, found %d" % icon_count)
    _check(loaded_texture_count == icon_count, "hud_textures_loaded", "Only %d of %d HUD textures loaded" % [loaded_texture_count, icon_count])
    var map_panel: Control = hud.get("_map_panel")
    var map_viewport: SubViewport = hud.get("_map_viewport")
    _check(map_panel != null, "terrain_map_panel", "3D terrain map panel was not created")
    _check(map_viewport != null and map_viewport.world_3d != null, "terrain_map_world", "3D terrain map world was not created")
    var globe: MeshInstance3D = hud.get("_map_globe")
    _check(globe != null and globe.mesh is SphereMesh, "planet_globe_mesh", "Map did not create a spherical globe mesh")
    var cube_sphere: SeedriftCubeSphereTerrain = hud.get("_map_cube_sphere")
    _check(cube_sphere != null, "cube_sphere_terrain", "Cube-sphere terrain system was not created")
    if cube_sphere != null:
        _check(cube_sphere.get_active_tile_count() > 6, "cube_sphere_tiles", "Cube-sphere did not create planetary tiles")
        var tile_keys := cube_sphere.get_active_tile_keys()
        var unique_tile_keys := {}
        for tile_key in tile_keys:
            unique_tile_keys[tile_key] = true
        _check(tile_keys.size() == unique_tile_keys.size(), "cube_sphere_unique_tiles", "Cube-sphere tile keys were not unique")
        var first_tile := cube_sphere.get_child(0) as MeshInstance3D
        _check(first_tile != null and first_tile.mesh is ArrayMesh, "cube_sphere_tile_mesh", "Cube-sphere tile did not contain an ArrayMesh")
    var animated_icons: Array = hud.get("_animated_icons")
    _check(animated_icons.size() >= 8, "hud_animation_targets", "Expected animated HUD icons, found %d" % animated_icons.size())
    if not animated_icons.is_empty():
        var before: Color = animated_icons[0].modulate
        await _wait_frames(20)
        var after: Color = animated_icons[0].modulate
        _check(before != after, "hud_icon_animation", "HUD icon pulse did not change over 20 frames")

func _test_movement_and_sprint() -> void:
    _player.global_position = Vector3(0.0, 1.2, 6.0)
    _player.velocity = Vector3.ZERO
    await _wait_frames(5)
    var start := _player.global_position
    Input.action_press("move_forward")
    await _wait_frames(30)
    Input.action_release("move_forward")
    var walk_distance := start.distance_to(_player.global_position)
    _check(walk_distance > 0.2, "walk_moves_player", "Walk distance was %.3f" % walk_distance)

    _player.global_position = start
    _player.velocity = Vector3.ZERO
    await _wait_frames(5)
    Input.action_press("move_forward")
    Input.action_press("sprint")
    await _wait_frames(30)
    Input.action_release("move_forward")
    Input.action_release("sprint")
    var sprint_distance := start.distance_to(_player.global_position)
    _check(sprint_distance > walk_distance, "sprint_exceeds_walk", "Sprint %.3f was not greater than walk %.3f" % [sprint_distance, walk_distance])
    _check(sprint_distance < 12.0, "sprint_is_bounded", "Sprint distance was unexpectedly high: %.3f" % sprint_distance)

func _test_jump_and_camera() -> void:
    _player.global_position = Vector3(0.0, 1.2, 6.0)
    _player.velocity = Vector3.ZERO
    await _wait_frames(10)
    Input.action_press("jump")
    await _wait_frames(1)
    Input.action_release("jump")
    var jump_velocity := _player.velocity.y
    await _wait_frames(4)
    _check(jump_velocity > 0.1, "jump_impulse", "Jump vertical velocity was %.3f" % jump_velocity)

    var camera_rig := _player.get_node("CameraRig") as SeedriftCameraRig
    var initial_mode := camera_rig.mode
    camera_rig.toggle_mode()
    var toggled_mode := camera_rig.mode
    camera_rig.toggle_mode()
    _check(initial_mode != toggled_mode, "camera_mode_toggles", "Camera mode did not change")
    _check(camera_rig.mode == initial_mode, "camera_mode_restores", "Camera mode did not restore")

func _test_scan_and_sample() -> void:
    var target := _main.get_node("Grazer/ScanTarget") as SeedriftScannable
    _player.global_position = Vector3(2.0, 1.2, 3.0)
    _player.rotation.y = 0.0
    _player.velocity = Vector3.ZERO
    await _wait_frames(10)
    var resolved := _expedition._find_target()
    _check(resolved == target, "scan_target_resolves", "Raycast did not resolve the grazer target")
    if resolved != target:
        return

    Input.action_press("interact")
    await _wait_frames(110)
    Input.action_release("interact")
    _check(target.scanned, "scan_completes", "Scan did not complete")

    var before := _inventory.count(target.sample_item_id)
    Input.action_press("interact")
    await _wait_frames(SAMPLE_WAIT_FRAMES)
    Input.action_release("interact")
    var after := _inventory.count(target.sample_item_id)
    _check(after > before, "sample_enters_inventory", "Sample count did not increase")
    _check(_splice_manager.unlocked.has(&"glide_weave"), "sample_unlocks_splice", "Glide Weave was not unlocked")

    var lumen_definition: Dictionary = _splice_manager.definitions.get(&"lumen_sense", {})
    _check(lumen_definition.get("source", &"none") == &"lumen_moth", "lumen_sense_source", "Lumen Sense source was not the Lumen Moth")
    var resonance_definition: Dictionary = _splice_manager.definitions.get(&"resonance_map", {})
    _check(resonance_definition.get("source", &"none") == &"resonant_signal_shard", "resonance_map_source", "Resonance Map source was not the signal shard")

func _test_save_and_load() -> void:
    if _game_state == null:
        _check(false, "save_game_state_dependency", "Save test skipped because GameState was unavailable")
        return
    var saved_position := Vector3(-1.5, 1.2, 4.0)
    _player.global_position = saved_position
    var save_manager: Node = root.get_node("SaveManager")
    var saved: bool = save_manager.call("save_game", _player, _inventory, {"splices": _splice_manager.get_snapshot(), "map": _game_state.call("get_map_snapshot")}, {})
    _check(saved, "save_succeeds", "SaveManager.save_game returned false")
    _player.global_position = Vector3(5.0, 1.2, 5.0)
    var loaded: Dictionary = save_manager.call("load_game")
    _check(not loaded.is_empty(), "load_returns_data", "SaveManager.load_game returned no data")
    _player._restore_save(loaded)
    _check(_player.global_position.distance_to(saved_position) < 0.05, "load_restores_position", "Loaded position was %s" % _player.global_position)
    _check(_inventory.count(&"organic_unit") > 0, "load_restores_inventory", "Loaded inventory lost the sample")

func _test_frame_budget() -> void:
    _physics_samples_ms.clear()
    _frame_samples_ms.clear()
    for _i in range(120):
        await physics_frame
        _physics_samples_ms.append(float(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0)
        _frame_samples_ms.append(float(Performance.get_monitor(Performance.TIME_PROCESS)) * 1000.0)
    var physics_average := _average(_physics_samples_ms)
    var physics_worst := _maximum(_physics_samples_ms)
    var frame_average := _average(_frame_samples_ms)
    var frame_worst := _maximum(_frame_samples_ms)
    _check(physics_average <= PHYSICS_BUDGET_MS, "physics_average_budget", "Average physics process %.3f ms exceeded %.3f ms" % [physics_average, PHYSICS_BUDGET_MS])
    _check(physics_worst <= PHYSICS_BUDGET_MS, "physics_worst_budget", "Worst physics process %.3f ms exceeded %.3f ms" % [physics_worst, PHYSICS_BUDGET_MS])
    _check(frame_average <= FRAME_BUDGET_MS, "frame_average_budget", "Average process %.3f ms exceeded %.3f ms" % [frame_average, FRAME_BUDGET_MS])
    _check(frame_worst <= FRAME_BUDGET_MS, "frame_worst_budget", "Worst process %.3f ms exceeded %.3f ms" % [frame_worst, FRAME_BUDGET_MS])
    _results.append({"name": "frame_budget_metrics", "passed": physics_worst <= PHYSICS_BUDGET_MS and frame_worst <= FRAME_BUDGET_MS, "physics_average_ms": physics_average, "physics_worst_ms": physics_worst, "frame_average_ms": frame_average, "frame_worst_ms": frame_worst, "samples": _physics_samples_ms.size(), "fps": Engine.get_frames_per_second()})

func _average(samples: Array[float]) -> float:
    if samples.is_empty():
        return 0.0
    var total := 0.0
    for sample in samples:
        total += sample
    return total / samples.size()

func _maximum(samples: Array[float]) -> float:
    var maximum := 0.0
    for sample in samples:
        maximum = max(maximum, sample)
    return maximum

func _wait_frames(count: int) -> void:
    for _i in range(count):
        await physics_frame

func _check(passed: bool, name: String, detail: String) -> void:
    _results.append({"name": name, "passed": passed, "detail": detail})
    print("PASS: %s — %s" % [name, detail]) if passed else push_error("FAIL: %s — %s" % [name, detail])

func _count_mesh_descendants(node: Node) -> int:
    var count := 1 if node is MeshInstance3D and (node as MeshInstance3D).mesh != null else 0
    for child in node.get_children():
        count += _count_mesh_descendants(child)
    return count

func _finish_suite() -> void:
    _release_inputs()
    var failures := 0
    for result in _results:
        if not bool(result.get("passed", false)):
            failures += 1
    var report := {
        "project": "Seedrift",
        "runner": "tests/automated_test_runner.gd",
        "duration_ms": float(Time.get_ticks_usec() - _started_usec) / 1000.0,
        "physics_budget_ms": PHYSICS_BUDGET_MS,
        "frame_budget_ms": FRAME_BUDGET_MS,
        "passed": failures == 0,
        "failure_count": failures,
        "results": _results,
    }
    var file := FileAccess.open(REPORT_PATH, FileAccess.WRITE)
    if file != null:
        file.store_string(JSON.stringify(report, "  "))
        file.close()
    print(JSON.stringify(report, "  "))
    quit(0 if failures == 0 else 1)

func _release_inputs() -> void:
    for action in ["move_forward", "move_back", "move_left", "move_right", "jump", "sprint", "interact"]:
        Input.action_release(action)
