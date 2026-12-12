extends SceneTree
## Dependency-free headless integration and performance test runner.
## Run from the project root:
## godot --headless --path . --script tests/automated_test_runner.gd

const MAIN_SCENE := "res://scenes/main/main.tscn"
const REPORT_PATH := "user://seedrift_automated_test_report.json"
const PHYSICS_BUDGET_MS := 8.0
const FRAME_BUDGET_MS := 16.7
const SAMPLE_WAIT_FRAMES := 360
const TEST_REGION_CELLS: Array[Vector2i] = [
    Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0),
    Vector2i(0, 1), Vector2i(1, 1), Vector2i(4, 1), Vector2i(0, 2), Vector2i(3, 2),
    Vector2i(4, 2), Vector2i(0, 3), Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3),
]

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

    _test_spatial_index()
    _test_region_simulation()
    _test_region_entity_lifecycle()
    _test_predator_prey_contract()
    await _test_creature_manager_registration()
    await _test_ecosystem_region_streaming()
    _test_input_map()
    await _test_initial_physics()
    await _test_lumen_moth_content()
    _test_fungus_content()
    _test_signal_shard_content()
    _test_map_progression()
    _test_planetary_world()
    _test_implicit_planet_field()
    _test_planetary_surface_provider()
    _test_terrain_edit_journal()
    _test_terrain_journal_benchmark()
    await _test_hud_presentation()
    await _test_movement_and_sprint()
    await _test_jump_and_camera()
    await _test_scan_and_sample()
    await _test_save_and_load()
    await _test_frame_budget()
    _finish_suite()


func _test_creature_manager_registration() -> void:
    var manager := _main.get_node_or_null("CreatureSimulation")
    _check(manager != null, "creature_manager_present", "Creature simulation manager was not instantiated in the main scene")
    if manager == null:
        return
    var before: Dictionary = manager.call("get_scheduler_metrics")
    var baseline := int(before.get("cached_creatures", 0))
    _check(String(before.get("registration_mode", "")) == "scene_tree_events", "creature_manager_event_registration", "Creature manager is not using SceneTree event registration")
    var creature: Node3D = load("res://scripts/creatures/grazer.gd").new()
    root.add_child(creature)
    await _wait_frames(2)
    var registered: Dictionary = manager.call("get_scheduler_metrics")
    _check(int(registered.get("cached_creatures", 0)) >= baseline + 1, "creature_manager_registers_added_actor", "New creature was not registered after entering the scene tree")
    creature.queue_free()
    await _wait_frames(2)
    var removed: Dictionary = manager.call("get_scheduler_metrics")
    _check(int(removed.get("cached_creatures", 0)) == baseline, "creature_manager_removes_departed_actor", "Removed creature remained in the scheduler cache")


func _test_spatial_index() -> void:
    var index: Variant = load("res://scripts/systems/spatial_index.gd").new()
    index.cell_size = 4.0
    index.wrap_half_extent = 10.0
    _check(index.insert(&"grazer_b", Vector3(2.0, 0.0, 2.0)), "spatial_insert_first", "Spatial index rejected a valid entity")
    index.insert(&"grazer_a", Vector3(3.0, 0.0, 2.0))
    index.insert(&"predator", Vector3(-4.0, 0.0, -3.0))
    _check(index.size() == 3, "spatial_index_size", "Spatial index did not retain three unique identities")
    var nearby: Array[StringName] = index.query_radius(Vector3(2.0, 0.0, 2.0), 2.0)
    _check(nearby.size() == 2 and nearby[0] == &"grazer_a" and nearby[1] == &"grazer_b", "spatial_radius_query", "Radius query did not return sorted nearby entities")
    index.update(&"grazer_b", Vector3(7.0, 0.0, 7.0))
    nearby = index.query_radius(Vector3(2.0, 0.0, 2.0), 2.0)
    _check(nearby.size() == 1 and nearby[0] == &"grazer_a", "spatial_update_reindexes", "Moving an entity left a stale spatial entry")
    index.insert(&"seam_entity", Vector3(-9.5, 0.0, 0.0))
    nearby = index.query_radius(Vector3(9.5, 0.0, 0.0), 1.1)
    _check(&"seam_entity" in nearby, "spatial_wrapped_seam_query", "Wrapped neighborhood query missed an entity across the world seam")
    _check(index.remove(&"grazer_a") and not index.remove(&"missing"), "spatial_remove_identity", "Spatial removal did not distinguish present and absent identities")
    _check(index.size() == 3, "spatial_remove_count", "Spatial index size was incorrect after removal")
    index.clear()
    _check(index.size() == 0, "spatial_clear", "Spatial index did not clear all records")

func _test_predator_prey_contract() -> void:
    var grazer_script = load("res://scripts/creatures/grazer.gd")
    var grazer: Node3D = grazer_script.new()
    root.add_child(grazer)
    var initial_health := float(grazer.get("health"))
    var predator_script = load("res://scripts/creatures/predator.gd")
    var predator: Node3D = predator_script.new()
    root.add_child(predator)
    var initial_predator_energy := float(predator.get("energy"))
    predator.call("_advance_physiology", 5.0)
    _check(float(predator.get("energy")) < initial_predator_energy, "predator_energy_metabolism", "Predator energy did not decrease over time")
    _check(float(predator.call("get_hunger_ratio")) > 0.0, "predator_hunger_metric", "Predator hunger metric did not reflect energy use")
    var damaged: bool = bool(grazer.call("take_predator_damage", 18.0, predator))
    _check(damaged, "predation_attack_accepted", "Living grazer rejected a valid predator attack")
    _check(float(grazer.get("health")) < initial_health, "predation_reduces_health", "Predator attack did not reduce grazer health")
    _check(StringName(grazer.get("state")) == &"flee", "predation_triggers_escape", "Grazer did not enter its flee response")
    var health_after_attack := float(grazer.get("health"))
    _check(not bool(grazer.call("take_predator_damage", -1.0, predator)), "predation_rejects_invalid_damage", "Grazer accepted negative predator damage")
    _check(is_equal_approx(float(grazer.get("health")), health_after_attack), "predation_invalid_damage_noop", "Invalid attack changed grazer health")
    grazer.queue_free()
    predator.queue_free()

func _test_region_simulation() -> void:
    var simulation := root.get_node_or_null("RegionSimulation")
    _check(simulation != null, "region_simulation_autoload", "RegionSimulation autoload was unavailable")
    _check(root.get_node_or_null("WeatherController") != null, "weather_controller_autoload", "WeatherController autoload was unavailable")
    if simulation == null:
        return
    var identity_before_clear: StringName = StringName(simulation.call("allocate_entity_id", &"identity_probe"))
    var identity_serial_after_allocation: int = int(simulation.get("_next_entity_serial"))
    simulation.clear()
    _check(int(simulation.get("_next_entity_serial")) == identity_serial_after_allocation, "region_identity_serial_survives_clear", "Regional reset reused the entity identity serial while scene entities could remain alive")
    var identity_after_clear: StringName = StringName(simulation.call("allocate_entity_id", &"identity_probe"))
    _check(identity_before_clear != identity_after_clear, "region_entity_ids_not_reused_after_clear", "A regional reset reused a previously issued entity identity")
    simulation.clear()
    var region_key: String = simulation.region_key_for_position(Vector3(4.0, 0.0, 4.0))
    _check(region_key == simulation.region_key_for_position(Vector3(4.0, 0.0, 4.0)), "region_key_deterministic", "Identical positions produced different region keys")
    var planetary_world: Node = null
    var planetary_nodes: Array = get_nodes_in_group("planetary_world")
    if not planetary_nodes.is_empty():
        planetary_world = planetary_nodes[0]
    if planetary_world != null:
        var sampled_biome: Dictionary = planetary_world.call("sample_biome", simulation._region_center(region_key))
        var sampled_terrain: Dictionary = sampled_biome.get("terrain", {})
        var climate_state: Dictionary = simulation.ensure_region(region_key)
        _check(StringName(climate_state.get("biome_id", "")) == StringName(sampled_biome.get("name", "")), "region_climate_biome_source", "Regional climate did not retain its planetary biome")
        _check(absf(float(climate_state.get("base_moisture", -1.0)) - float(sampled_terrain.get("moisture", 0.5))) < 0.001, "region_climate_moisture_source", "Regional moisture did not match the planetary sampler")
        var expected_temperature := 5.0 + float(sampled_terrain.get("temperature", 0.5)) * 35.0
        _check(absf(float(climate_state.get("temperature_baseline", -1.0)) - expected_temperature) < 0.01, "region_climate_temperature_source", "Regional temperature did not match the planetary sampler")
    var seam_region_key: String = String(simulation.call("region_key_for_position", Vector3(17.9, 0.0, 17.9)))
    var seam_region_center: Vector3 = simulation._region_center(seam_region_key)
    _check(simulation.region_key_for_position(seam_region_center) == seam_region_key, "region_seam_center_round_trip", "Cyclic region center mapped to a different region key")
    _check(simulation.adjust_population(region_key, &"grazer", 12) == 12, "region_population_add", "Regional population addition failed")
    _check(simulation.adjust_population(region_key, &"grazer", -3) == 9, "region_population_remove", "Regional population decrement failed")
    _check(simulation.adjust_population(region_key, &"grazer", -99) == 0, "region_population_floor", "Regional population became negative")
    var migration_source := _test_region_key(simulation, 0)
    var migration_target := _test_region_key(simulation, 1)
    simulation.set_population(migration_source, &"grazer", 7)
    simulation.set_population(migration_target, &"grazer", 2)
    simulation.set_species_traits(migration_source, &"grazer", {"thermal_affinity": 0.8, "moisture_affinity": 0.6, "mobility": 0.9, "diversity": 0.2, "generation": 4})
    simulation.set_species_traits(migration_target, &"grazer", {"thermal_affinity": 0.2, "moisture_affinity": 0.4, "mobility": 0.3, "diversity": 0.1, "generation": 2})
    _check(simulation.migrate_population(migration_source, migration_target, &"grazer", 3) == 3, "region_migration_transfer", "Regional migration did not transfer the requested population")
    _check(simulation.get_population(migration_source, &"grazer") == 4 and simulation.get_population(migration_target, &"grazer") == 5, "region_migration_conservation", "Regional migration did not conserve total population")
    var migrated_traits: Dictionary = simulation.get_species_traits(migration_target, &"grazer")
    _check(absf(float(migrated_traits.get("thermal_affinity", 0.0)) - 0.56) < 0.001, "region_migration_inheritance", "Migrants' inherited traits were not blended into the destination gene pool")
    _check(simulation.migrate_population(migration_source, migration_target, &"grazer", 99) == 4, "region_migration_clamped", "Migration transferred more organisms than the source population contained")
    _check(simulation.migrate_population(migration_source, migration_source, &"grazer", 1) == 0, "region_migration_same_region_rejected", "Migration within the same region should not change population")

    var climate_source := String(simulation.call("region_key_for_position", Vector3(-10.0, 0.0, 0.0)))
    var climate_neighbors: Array = simulation.call("_adjacent_region_keys", climate_source)
    var climate_target := String(climate_neighbors[0]) if not climate_neighbors.is_empty() else ""
    simulation.set_environment(climate_source, 0.95, 2.0, 35.0)
    for neighbor_key in climate_neighbors:
        simulation.set_environment(String(neighbor_key), 0.95, 1.0, 35.0)
    simulation.set_environment(climate_target, 0.05, 1.0, 5.0)
    simulation.set_population(climate_source, &"grazer", 100)
    simulation.set_species_traits(climate_source, &"grazer", {"thermal_affinity": 0.0, "moisture_affinity": 0.0, "mobility": 1.0, "diversity": 0.2, "generation": 0})
    var migration_before: int = simulation.get_population(climate_source, &"grazer") + simulation.get_population(climate_target, &"grazer")
    var climate_moved: int = simulation.call("advance_climate_migration", climate_source)
    _check(climate_moved > 0, "region_climate_migration_occurs", "Climate-favored adjacent region did not attract mobile fauna")
    _check(simulation.get_population(climate_source, &"grazer") + simulation.get_population(climate_target, &"grazer") == migration_before, "region_climate_migration_conserves_population", "Climate migration created or destroyed organisms")
    _check(simulation.get_population(climate_target, &"grazer") == climate_moved, "region_climate_migration_destination", "Migrants did not enter the more suitable neighboring region")
    var immobile_source := String(simulation.call("region_key_for_position", Vector3(0.0, 0.0, 0.0)))
    var immobile_neighbors: Array = simulation.call("_adjacent_region_keys", immobile_source)
    var immobile_target := String(immobile_neighbors[0]) if not immobile_neighbors.is_empty() else ""
    simulation.set_environment(immobile_source, 0.95, 2.0, 35.0)
    simulation.set_environment(immobile_target, 0.05, 1.0, 5.0)
    simulation.set_population(immobile_source, &"grazer", 50)
    simulation.set_species_traits(immobile_source, &"grazer", {"thermal_affinity": 0.0, "moisture_affinity": 0.0, "mobility": 0.0})
    _check(simulation.advance_climate_migration(immobile_source) == 0, "region_climate_migration_respects_mobility", "Immobile population migrated between regions")

    var moth_starvation_region := _test_region_key(simulation, 2)
    simulation.set_population(moth_starvation_region, &"moth", 100)
    for _i in range(60):
        simulation.advance_region(moth_starvation_region, 1.0, 0.5, 0.5, 20.0)
    var moth_starvation_state: Dictionary = simulation.get_region_state(moth_starvation_region)
    var moth_mortality: Dictionary = moth_starvation_state.get("fauna_mortality_remainder", {})
    _check(simulation.get_population(moth_starvation_region, &"moth") < 100, "region_moth_starvation", "Moth population did not decline when its regional food source was exhausted")
    _check(simulation.get_population(moth_starvation_region, &"moth") >= 0, "region_moth_population_floor", "Moth starvation produced a negative population")
    _check(float(moth_mortality.get("moth", 0.0)) >= 0.0, "region_moth_starvation_remainder", "Moth starvation debt was not retained between simulation steps")
    var moth_state_clone = load("res://scripts/systems/region_simulation.gd").new()
    _check(moth_state_clone.restore(simulation.snapshot()), "region_moth_starvation_persists", "Regional save rejected moth starvation state")
    _check(moth_state_clone.get_region_state(moth_starvation_region).get("fauna_mortality_remainder", {}).get("moth", -1.0) == moth_mortality.get("moth", -2.0), "region_moth_starvation_debt_round_trip", "Moth starvation debt changed after save restoration")

    var nectar_region := _test_region_key(simulation, 3)
    simulation.set_population(nectar_region, &"moth", 1)
    simulation.set_flora_population(nectar_region, &"test_flora", 100)
    simulation.advance_region(nectar_region, 1.0, 0.5, 0.5, 20.0)
    var nectar_state: Dictionary = simulation.get_region_state(nectar_region)
    _check(float(nectar_state.get("nectar_reserve", 0.0)) > 0.0, "region_moth_nectar_reserve", "Flora did not generate a persistent nectar reserve")
    _check(float(nectar_state.get("nectar_reserve", 0.0)) <= 5.0, "region_moth_nectar_capacity", "Nectar reserve exceeded the flora-derived storage capacity")
    _check(float(nectar_state.get("fauna_growth_remainder", {}).get("moth", 0.0)) > 0.0, "region_moth_nectar_feeding", "Moth feeding did not contribute to fractional reproduction")
    simulation.set_flora_population(nectar_region, &"test_flora", 0)
    simulation.advance_region(nectar_region, 1.0, 0.5, 0.5, 20.0)
    var depleted_nectar_state: Dictionary = simulation.get_region_state(nectar_region)
    _check(float(depleted_nectar_state.get("nectar_reserve", 0.0)) < float(nectar_state.get("nectar_reserve", 0.0)), "region_moth_nectar_decay", "Stored nectar did not decay or get consumed after flora depletion")
    var nectar_clone = load("res://scripts/systems/region_simulation.gd").new()
    _check(nectar_clone.restore(simulation.snapshot()), "region_moth_nectar_persists", "Regional save rejected nectar reserve state")
    _check(is_equal_approx(float(nectar_clone.get_region_state(nectar_region).get("nectar_reserve", -1.0)), float(depleted_nectar_state.get("nectar_reserve", -2.0))), "region_moth_nectar_round_trip", "Nectar reserve changed after save restoration")

    var automatic_source := String(simulation.call("region_key_for_position", Vector3(0.0, 0.0, -10.0)))
    var automatic_neighbors: Array = simulation.call("_adjacent_region_keys", automatic_source)
    var automatic_target := String(automatic_neighbors[0]) if not automatic_neighbors.is_empty() else ""
    simulation.set_environment(automatic_source, 0.95, 2.0, 35.0)
    for neighbor_key in automatic_neighbors:
        simulation.set_environment(String(neighbor_key), 0.95, 1.0, 35.0)
    simulation.set_environment(automatic_target, 0.05, 1.0, 5.0)
    simulation.set_population(automatic_source, &"grazer", 100)
    simulation.set_species_traits(automatic_source, &"grazer", {"thermal_affinity": 0.0, "moisture_affinity": 0.0, "mobility": 1.0})
    for elapsed in [8.0, 8.0, 8.0, 5.0, 2.0]:
        simulation.advance_region(automatic_source, elapsed, 0.95, 0.9, 35.0)
    _check(simulation.get_population(automatic_target, &"grazer") > 0, "region_climate_migration_scheduled", "Scheduled migration did not run when simulation crossed its migration interval")
    var tracked_source: String = simulation.region_key_for_position(Vector3(-10.0, 0.0, 10.0))
    var tracked_target: String = simulation.region_key_for_position(Vector3(10.0, 0.0, -10.0))
    simulation.set_population(tracked_source, &"grazer", 1)
    var migrating_identity: StringName = simulation.allocate_entity_id(&"grazer")
    var migrating_position: Vector3 = simulation._region_center(tracked_source)
    simulation.store_dormant_entity(migrating_identity, &"grazer", migrating_position, {"state": "forage"}, true)
    _check(simulation.migrate_population(tracked_source, tracked_target, &"grazer", 1) == 1, "region_migration_tracked_entity", "Tracked organism population did not migrate")
    var tracked_claim: Dictionary = simulation.claim_dormant_entity(tracked_target, &"grazer", simulation._region_center(tracked_target))
    _check(StringName(tracked_claim.get("entity_id", "")) == migrating_identity, "region_migration_preserves_identity", "Tracked organism identity was not preserved during migration")
    _check(tracked_claim.get("state", {}).get("state", "") == "forage", "region_migration_preserves_state", "Tracked organism state was lost during migration")
    simulation.set_population(region_key, &"grazer", 20)
    simulation.set_environment(region_key, 0.2, 1.0, 18.0)
    var advance: Dictionary = simulation.advance_region(region_key, 20.0, 0.8, 0.9)
    _check(int(advance.get("steps", 0)) == 8, "region_step_budget", "Regional catch-up exceeded or missed its per-call step budget")
    _check(float(advance.get("remaining_debt", 0.0)) >= 12.0, "region_simulation_debt", "Excess elapsed time was discarded instead of retained")
    var temperature_before: float = float(simulation.get_region_state(region_key).get("temperature", 18.0))
    simulation.advance_region(region_key, 4.0, 0.8, 0.9, 26.0)
    var temperature_after: float = float(simulation.get_region_state(region_key).get("temperature", 18.0))
    _check(temperature_after > temperature_before, "region_temperature_converges", "Regional temperature did not respond to its climate target")
    var weather_controller := root.get_node_or_null("WeatherController")
    if weather_controller != null:
        var weather_snapshot: Dictionary = weather_controller.call("get_snapshot")
        weather_controller.call("set_weather", &"clear", 60.0)
        var clear_targets: Vector3 = simulation.call("_get_environment_targets")
        weather_controller.call("set_weather", &"storm", 60.0)
        var storm_targets: Vector3 = simulation.call("_get_environment_targets")
        _check(storm_targets.z < clear_targets.z, "region_storm_cooling", "Storm weather did not reduce regional temperature targets")
        weather_controller.call("restore", weather_snapshot)
    var genetics_region := _test_region_key(simulation, 4)
    simulation.set_environment(genetics_region, 0.95, 2.0, 35.0)
    simulation.set_population(genetics_region, &"grazer", 100)
    simulation.set_species_traits(genetics_region, &"grazer", {"thermal_affinity": 0.1, "moisture_affinity": 0.1, "mobility": 0.5, "diversity": 0.2, "generation": 0})
    var traits_before: Dictionary = simulation.get_species_traits(genetics_region, &"grazer")
    for _i in range(40):
        simulation.advance_region(genetics_region, 1.0, 0.95, 0.9, 35.0)
    var traits_after: Dictionary = simulation.get_species_traits(genetics_region, &"grazer")
    _check(float(traits_after.get("thermal_affinity", 0.0)) > float(traits_before.get("thermal_affinity", 0.0)), "region_genetic_thermal_selection", "Thermal affinity did not adapt toward the warmer regional climate")
    _check(float(traits_after.get("moisture_affinity", 0.0)) > float(traits_before.get("moisture_affinity", 0.0)), "region_genetic_moisture_selection", "Moisture affinity did not adapt toward the wetter regional climate")
    _check(int(traits_after.get("generation", 0)) == 40, "region_genetic_generation_count", "Gene pool generation counter did not advance with simulation steps")
    _check(float(traits_after.get("diversity", 0.0)) >= 0.01 and float(traits_after.get("diversity", 0.0)) <= 0.5, "region_genetic_diversity_bounds", "Mutation pushed genetic diversity outside its safety bounds")
    var genetics_snapshot: Dictionary = simulation.snapshot()
    var genetics_clone = load("res://scripts/systems/region_simulation.gd").new()
    _check(genetics_clone.restore(genetics_snapshot), "region_genetics_snapshot_restore", "Gene pools were rejected during snapshot restoration")
    _check(genetics_clone.get_species_traits(genetics_region, &"grazer") == traits_after, "region_genetics_traits_persist", "Regional gene pool traits changed across snapshot restoration")
    var deterministic_a = load("res://scripts/systems/region_simulation.gd").new()
    var deterministic_b = load("res://scripts/systems/region_simulation.gd").new()
    deterministic_a.restore(genetics_snapshot)
    deterministic_b.restore(genetics_snapshot)
    deterministic_a.advance_region(genetics_region, 5.0, 0.95, 0.9, 35.0)
    deterministic_b.advance_region(genetics_region, 5.0, 0.95, 0.9, 35.0)
    _check(deterministic_a.get_species_traits(genetics_region, &"grazer") == deterministic_b.get_species_traits(genetics_region, &"grazer"), "region_genetic_deterministic_replay", "Identical regional states produced different inherited traits")
    var expected_clone_region_count: int = int(simulation.call("get_region_count"))
    var before_snapshot: Dictionary = simulation.snapshot()
    var expected_clone_updates := int(simulation.get_metrics().get("update_count", 0))
    var clone = load("res://scripts/systems/region_simulation.gd").new()
    _check(clone.restore(before_snapshot), "region_snapshot_restore", "Valid regional snapshot was rejected")
    _check(clone.get_population(region_key, &"grazer") == 20, "region_population_persists", "Regional population did not survive snapshot restore")
    _check(clone.get_region_count() == expected_clone_region_count, "region_count_persists", "Expected %d restored regions, found %d; snapshot contains %d keys" % [expected_clone_region_count, clone.get_region_count(), (before_snapshot.get("regions", {}) as Dictionary).size()])
    _check(not clone.restore({"schema": 999, "regions": {}}), "region_schema_rejected", "Unknown regional save schema was accepted")
    var flora_region := _test_region_key(simulation, 5)
    simulation.set_environment(flora_region, 0.95, 3.0, 22.0)
    simulation.set_flora_population(flora_region, &"glow_fern", 8, 0.0)
    simulation.add_nutrients(flora_region, 10.0)
    var flora_before: int = int(simulation.call("get_flora_population", flora_region, &"glow_fern"))
    for _i in range(20):
        simulation.advance_region(flora_region, 8.0, 0.95, 1.0)
    _check(simulation.get_flora_population(flora_region, &"glow_fern") > flora_before, "region_flora_growth", "Suitable climate did not grow the regional flora population")
    _check(simulation.get_seed_bank(flora_region, &"glow_fern") > 0.0, "region_seed_bank_replenishes", "Flora reproduction did not replenish the seed bank")
    var flora_snapshot: Dictionary = simulation.snapshot()
    var flora_clone = load("res://scripts/systems/region_simulation.gd").new()
    _check(flora_clone.restore(flora_snapshot), "region_flora_snapshot_restore", "Regional flora state failed snapshot restoration")
    _check(flora_clone.get_flora_population(flora_region, &"glow_fern") == simulation.get_flora_population(flora_region, &"glow_fern"), "region_flora_population_persists", "Flora population did not survive snapshot restoration")
    simulation.set_flora_population(flora_region, &"seedling", 0, 1.2)
    simulation.advance_region(flora_region, 1.0, 0.95, 1.0)
    _check(simulation.get_flora_population(flora_region, &"seedling") == 1, "region_seed_germination", "Viable seed bank did not germinate under suitable conditions")
    var food_web_region := _test_region_key(simulation, 6)
    simulation.set_environment(food_web_region, 0.9, 4.0, 22.0)
    simulation.set_flora_population(food_web_region, &"reed_grass", 6000, 0.0)
    simulation.set_population(food_web_region, &"grazer", 10)
    simulation.set_population(food_web_region, &"predator", 2)
    simulation.set_population(food_web_region, &"moth", 20)
    simulation.set_species_traits(food_web_region, &"grazer", {
        "thermal_affinity": 0.5,
        "moisture_affinity": 0.9,
        "mobility": 0.5,
        "resilience": 0.5,
        "sample_count": 3,
        "diversity": 0.12,
        "generation": 0,
    })
    simulation.set_species_traits(food_web_region, &"predator", {
        "thermal_affinity": 0.5,
        "moisture_affinity": 0.9,
        "mobility": 0.5,
        "resilience": 0.5,
        "sample_count": 3,
        "diversity": 0.12,
        "generation": 0,
    })
    simulation.set_species_traits(food_web_region, &"moth", {
        "thermal_affinity": 0.64,
        "moisture_affinity": 0.9,
        "mobility": 0.0,
        "resilience": 0.5,
        "sample_count": 3,
        "diversity": 0.12,
        "generation": 0,
    })
    for _i in range(200):
        simulation.advance_region(food_web_region, 8.0, 0.9, 1.0)
    _check(simulation.get_population(food_web_region, &"grazer") > 10, "region_grazer_reproduction", "Herbivore population did not reproduce with adequate forage")
    _check(simulation.get_population(food_web_region, &"predator") >= 2, "region_predator_population_stable", "Predator population collapsed despite available prey")
    _check(simulation.get_population(food_web_region, &"moth") > 20, "region_pollinator_reproduction", "Pollinator population did not reproduce with adequate flora")
    _check(simulation.get_seed_bank(food_web_region, &"reed_grass") > 0.0, "region_pollination", "Pollinators did not increase the regional seed bank")

    var grazer_food_shortage_region := _test_region_key(simulation, 7)
    simulation.set_environment(grazer_food_shortage_region, 0.9, 4.0, 22.0)
    simulation.set_flora_population(grazer_food_shortage_region, &"scarce_grass", 50, 0.0)
    simulation.set_population(grazer_food_shortage_region, &"grazer", 100)
    for _i in range(40):
        simulation.advance_region(grazer_food_shortage_region, 1.0, 0.9, 1.0, 22.0)
    var grazer_shortage_state: Dictionary = simulation.get_region_state(grazer_food_shortage_region)
    _check(simulation.get_flora_population(grazer_food_shortage_region, &"scarce_grass") > 0, "region_grazer_shortage_resource_remains", "Grazer shortage regression exhausted every plant before checking per-capita food stress")
    _check(simulation.get_population(grazer_food_shortage_region, &"grazer") < 100, "region_grazer_food_shortage_mortality", "Grazer population did not decline when forage remained present but was insufficient for the population")
    _check(float(grazer_shortage_state.get("fauna_mortality_remainder", {}).get("grazer", 0.0)) >= 0.0, "region_grazer_food_stress_remainder", "Grazer food-stress mortality debt became invalid")

    var predator_food_shortage_region := _test_region_key(simulation, 8)
    simulation.set_environment(predator_food_shortage_region, 0.9, 4.0, 22.0)
    simulation.set_flora_population(predator_food_shortage_region, &"prey_grass", 1000, 0.0)
    simulation.set_population(predator_food_shortage_region, &"grazer", 80)
    simulation.set_population(predator_food_shortage_region, &"predator", 100)
    for _i in range(40):
        simulation.advance_region(predator_food_shortage_region, 1.0, 0.9, 1.0, 22.0)
    var predator_shortage_state: Dictionary = simulation.get_region_state(predator_food_shortage_region)
    _check(simulation.get_population(predator_food_shortage_region, &"grazer") > 0, "region_predator_shortage_prey_remains", "Predator shortage regression removed every prey before checking food stress")
    _check(simulation.get_population(predator_food_shortage_region, &"predator") < 100, "region_predator_food_shortage_mortality", "Predator population did not decline when prey remained present but were insufficient for the population")
    _check(float(predator_shortage_state.get("fauna_mortality_remainder", {}).get("predator", 0.0)) >= 0.0, "region_predator_food_stress_remainder", "Predator food-stress mortality debt became invalid")

    var climate_fit_region := _test_region_key(simulation, 9)
    var climate_mismatch_region := _test_region_key(simulation, 10)
    for test_region in [climate_fit_region, climate_mismatch_region]:
        simulation.set_environment(test_region, 0.9, 4.0, 35.0)
        simulation.set_flora_population(test_region, &"test_grass", 1000, 0.0)
        simulation.set_population(test_region, &"grazer", 100)
    simulation.set_species_traits(climate_fit_region, &"grazer", {"thermal_affinity": 0.9, "moisture_affinity": 0.9, "mobility": 0.5, "diversity": 0.2})
    simulation.set_species_traits(climate_mismatch_region, &"grazer", {"thermal_affinity": 0.0, "moisture_affinity": 0.0, "mobility": 0.5, "diversity": 0.2})
    for _i in range(120):
        simulation.advance_region(climate_fit_region, 1.0, 0.9, 0.8, 35.0)
        simulation.advance_region(climate_mismatch_region, 1.0, 0.9, 0.8, 35.0)
    _check(simulation.get_population(climate_fit_region, &"grazer") > simulation.get_population(climate_mismatch_region, &"grazer"), "region_habitat_fitness_affects_population", "Climate-adapted fauna did not outperform a mismatched population")

    var aggregate_region := _test_region_key(simulation, 11)
    simulation.set_population(aggregate_region, &"grazer", 5)
    var aggregate_candidates: Array = simulation.get_dormant_entities()
    var found_aggregate := false
    var aggregate_position := Vector3.ZERO
    for candidate in aggregate_candidates:
        if String(candidate.get("region_key", "")) == aggregate_region and StringName(candidate.get("species_id", "")) == &"grazer":
            found_aggregate = true
            aggregate_position = candidate.get("position", Vector3.ZERO)
            break
    _check(found_aggregate, "region_aggregate_population_query", "Uninstantiated population group was not available for reactivation")
    var materialized: Dictionary = simulation.claim_dormant_entity(aggregate_region, &"grazer", aggregate_position)
    _check(StringName(materialized.get("entity_id", "")) != &"", "region_aggregate_population_identity", "Materialized population did not receive a stable identity")
    _check(simulation.get_population(aggregate_region, &"grazer") == 4, "region_aggregate_population_decrement", "Materialization did not decrement the aggregate population")
    var regional_metrics: Dictionary = simulation.get_metrics()
    _check(clone.get_metrics().get("update_count", 0) == expected_clone_updates, "region_metrics_count", "Regional update metrics were not retained")
    _check(int(regional_metrics.get("dormant_identity_capacity", 0)) == int(simulation.get("max_dormant_entity_records")), "region_identity_capacity_metric", "Dormant identity capacity metric did not match its configured budget")
    _check(float(regional_metrics.get("dormant_identity_utilization", -1.0)) >= 0.0 and float(regional_metrics.get("dormant_identity_utilization", 2.0)) <= 1.0, "region_identity_utilization_metric", "Dormant identity utilization exceeded its 0..1 range")
    simulation.clear()
    var first_region := _test_region_key(simulation, 12)
    var second_region := _test_region_key(simulation, 13)
    var third_region := _test_region_key(simulation, 14)
    simulation.set_population(first_region, &"grazer", 1)
    simulation.set_population(second_region, &"grazer", 2)
    simulation.set_population(third_region, &"grazer", 3)
    _check(simulation.advance_regions_budgeted(10.0, 1) == 1, "region_frame_budget_one", "Regional scheduler processed more than its configured region budget")
    var first_state: Dictionary = simulation.get_region_state(first_region)
    var second_state: Dictionary = simulation.get_region_state(second_region)
    _check(int(first_state.get("update_count", 0)) == 8 and int(second_state.get("update_count", 0)) == 0, "region_round_robin_first", "Regional scheduler did not advance only the first region")
    _check(simulation.advance_regions_budgeted(1.0, 1) == 1, "region_frame_budget_second", "Regional scheduler failed to process its next region")
    second_state = simulation.get_region_state(second_region)
    _check(int(second_state.get("update_count", 0)) > 0, "region_round_robin_progress", "Round-robin scheduler did not advance the next region")
    simulation.clear()

func _test_region_entity_lifecycle() -> void:
    var simulation := root.get_node_or_null("RegionSimulation")
    _check(simulation != null, "region_entity_registry_available", "RegionSimulation autoload was unavailable")
    if simulation == null:
        return
    simulation.clear()
    var entity_id: StringName = simulation.allocate_entity_id(&"grazer")
    var position := Vector3(3.0, 1.0, 3.0)
    var region_key: String = simulation.region_key_for_position(position)
    _check(entity_id != &"", "region_entity_id_allocated", "Stable entity identity was empty")
    _check(simulation.store_dormant_entity(entity_id, &"grazer", position, {"state": "forage"}, true), "region_entity_dormant_store", "Could not store dormant entity record")
    _check(simulation.get_dormant_entity_count() == 1, "region_entity_dormant_count", "Dormant entity record was not retained")
    _check(simulation.get_population(region_key, &"grazer") == 1, "region_entity_population_increment", "Dormant record did not increment regional population")
    var snapshot: Dictionary = simulation.snapshot()
    var clone = load("res://scripts/systems/region_simulation.gd").new()
    _check(clone.restore(snapshot), "region_entity_snapshot_restore", "Snapshot with dormant entity was rejected")
    var claimed: Dictionary = clone.claim_dormant_entity(region_key, &"grazer")
    _check(StringName(claimed.get("entity_id", "")) == entity_id, "region_entity_identity_preserved", "Dormant entity identity changed after restore and claim")
    _check(claimed.get("position", Vector3.ZERO).distance_to(position) < 0.001, "region_entity_position_preserved", "Dormant entity position was not preserved")
    _check(clone.get_population(region_key, &"grazer") == 0, "region_entity_population_claimed", "Claiming a dormant entity did not decrement its regional population")
    _check(clone.get_dormant_entity_count() == 0, "region_entity_claim_removes_record", "Claimed entity remained in dormant storage")
    _check(clone.get_dormant_entities().is_empty(), "region_dormant_query_after_claim", "Claimed entity still appeared in dormant entity query")
    var anonymous_id: StringName = clone.allocate_entity_id(&"grazer")
    _check(clone.store_dormant_entity(anonymous_id, &"grazer", position), "region_anonymous_population_store", "Untracked organism did not enter compact regional population storage")
    _check(clone.get_dormant_entity_count() == 0, "region_anonymous_population_compact", "Untracked organism consumed an individual entity record")
    _check(clone.get_population(region_key, &"grazer") == 1, "region_anonymous_population_count", "Compact population count did not include untracked organism")
    var anonymous_claim: Dictionary = clone.claim_dormant_entity(region_key, &"grazer", position)
    _check(StringName(anonymous_claim.get("entity_id", "")) != &"" and StringName(anonymous_claim.get("entity_id", "")) != anonymous_id, "region_anonymous_identity_on_activation", "Aggregate organism did not receive a fresh identity on activation")
    clone.max_dormant_entity_records = 1
    var tracked_a: StringName = clone.allocate_entity_id(&"grazer")
    var tracked_b: StringName = clone.allocate_entity_id(&"grazer")
    _check(clone.store_dormant_entity(tracked_a, &"grazer", position, {}, true), "region_identity_budget_first", "First tracked dormant entity was not retained")
    _check(clone.store_dormant_entity(tracked_b, &"grazer", position, {}, false), "region_identity_budget_overflow", "Overflow entity was not transferred to aggregate population")
    _check(clone.get_dormant_entity_count() == 1, "region_identity_budget_cap", "Individual dormant record budget was exceeded")
    _check(clone.get_population(region_key, &"grazer") == 2, "region_identity_budget_population", "Identity cap discarded population count")
    clone.max_dormant_entity_records = 512
    simulation.clear()
    var grazer := SeedriftGrazer.new()
    grazer.state = &"alert"
    grazer.home_position = Vector3(1.0, 2.0, 3.0)
    grazer.target_position = Vector3(4.0, 5.0, 6.0)
    grazer.energy = 42.0
    grazer.health = 61.0
    grazer.age_seconds = 300.0
    grazer.restore_persistence_state(grazer.get_persistence_state())
    _check(grazer.state == &"alert" and grazer.home_position == Vector3(1.0, 2.0, 3.0), "grazer_ai_state_round_trip", "Grazer AI state did not round-trip")
    _check(is_equal_approx(grazer.energy, 42.0), "grazer_energy_round_trip", "Grazer energy did not survive persistence")
    _check(is_equal_approx(grazer.health, 61.0) and is_equal_approx(grazer.age_seconds, 300.0), "grazer_physiology_round_trip", "Grazer health or age did not survive persistence")
    _check(grazer.get_life_stage() == &"adult", "grazer_adult_life_stage", "Grazer did not enter its adult life stage")
    _check(grazer.get_energy_speed_scale() < 1.0 and grazer.get_energy_speed_scale() > 0.55, "grazer_energy_scales_foraging", "Grazer energy did not scale its foraging pace")
    grazer.energy = 0.0
    _check(is_equal_approx(grazer.get_energy_speed_scale(), 0.55), "grazer_low_energy_speed_floor", "Low-energy foraging speed did not respect its safe floor")
    grazer.health = 50.0
    grazer._advance_physiology(10.0)
    _check(grazer.health < 50.0, "grazer_starvation_damages_health", "Zero-energy grazer did not accumulate starvation damage")
    grazer.energy = 50.0
    grazer.health = 50.0
    grazer._advance_physiology(10.0)
    _check(grazer.health > 50.0, "grazer_energy_supports_recovery", "Fed grazer did not recover health")
    grazer.age_seconds = grazer.senescence_age_seconds - 0.5
    grazer.energy = 0.0
    grazer.health = 50.0
    grazer._advance_physiology(1.0)
    _check(grazer.get_life_stage() == &"senescent" and grazer.health < 50.0, "grazer_senescence_stage", "Senescent life stage did not apply its health cost")
    grazer.energy = grazer.max_energy
    grazer.health = grazer.max_health
    grazer.age_seconds = 300.0
    var predator := SeedriftPredator.new()
    predator.state = &"hunt"
    predator.restore_persistence_state(predator.get_persistence_state())
    _check(predator.state == &"hunt", "predator_ai_state_round_trip", "Predator AI state did not round-trip")
    var moth := SeedriftLumenMoth.new()
    moth.restore_persistence_state({"orbit_angle": 2.0, "wing_phase": 1.0})
    _check(is_equal_approx(moth._orbit_angle, 2.0), "moth_orbit_state_restore", "Moth orbit phase was not restored")
    grazer.free()
    predator.free()
    moth.free()

func _test_ecosystem_region_streaming() -> void:
    var ecosystem := _main.get_node_or_null("Ecosystem")
    var simulation := root.get_node_or_null("RegionSimulation")
    _check(ecosystem != null and simulation != null, "ecosystem_region_dependencies", "Ecosystem or RegionSimulation was unavailable")
    if ecosystem == null or simulation == null:
        return
    await _wait_frames(2)
    ecosystem.call("_bind_world")
    var random_snapshot: Dictionary = ecosystem.call("get_snapshot")
    var spawn_rng := ecosystem.get("_spawn_rng") as RandomNumberGenerator
    var expected_spawn_roll := spawn_rng.randf()
    var expected_spawn_position: Vector3 = ecosystem.call("_spawn_position", _player.global_position)
    _check(bool(ecosystem.call("restore_snapshot", random_snapshot)), "ecosystem_spawn_rng_snapshot_restore", "Ecosystem rejected its own deterministic spawn-state snapshot")
    var restored_rng := ecosystem.get("_spawn_rng") as RandomNumberGenerator
    var replayed_spawn_roll := restored_rng.randf()
    var replayed_spawn_position: Vector3 = ecosystem.call("_spawn_position", _player.global_position)
    _check(is_equal_approx(expected_spawn_roll, replayed_spawn_roll), "ecosystem_spawn_rng_replay", "Restored ecosystem produced a different next species-selection roll")
    _check(expected_spawn_position.is_equal_approx(replayed_spawn_position), "ecosystem_spawn_position_replay", "Restored ecosystem produced a different procedural spawn position")
    var legacy_snapshot: Dictionary = random_snapshot.duplicate(true)
    legacy_snapshot.erase("spawn_rng_state")
    spawn_rng.randf()
    _check(bool(ecosystem.call("restore_snapshot", legacy_snapshot)), "ecosystem_legacy_rng_snapshot_restore", "Ecosystem rejected a pre-RNG-persistence snapshot")
    _check(int((ecosystem.get("_spawn_rng") as RandomNumberGenerator).state) == int(ecosystem.get("_spawn_rng_initial_state")), "ecosystem_legacy_rng_seed_fallback", "Legacy save did not fall back to its deterministic planet-derived spawn seed")
    simulation.clear()
    ecosystem.population_cap = maxi(ecosystem.population_cap, ecosystem.get_population() + 2)
    var spawn_position := _player.global_position + Vector3(12.0, 0.0, 0.0)
    _check(ecosystem.spawn_creature(&"grazer", spawn_position), "ecosystem_region_spawn", "Ecosystem refused a test grazer spawn")
    var spawned: Array[Node3D] = ecosystem.get_spawned_creatures()
    var test_creature: Node3D
    for creature in spawned:
        if creature.has_meta("seedrift_species_id") and creature.get_meta("seedrift_species_id") == &"grazer" and creature.global_position.distance_to(spawn_position) < 0.1:
            test_creature = creature
            break
    _check(test_creature != null, "ecosystem_region_active_entity", "Spawned grazer was not registered as an active entity")
    if test_creature != null:
        _check(bool(test_creature.get_meta("seedrift_behavior_rng_seeded", false)), "ecosystem_seeds_creature_behavior_rng", "Dynamic grazer behavior RNG was not seeded from its stable world identity")
    if test_creature != null:
        (test_creature as SeedriftGrazer).energy = 10.0
        var forage_resource := load("res://scripts/world/resource_node.gd").new() as SeedriftResourceNode
        forage_resource.name = "GrazerForageTest"
        forage_resource.position = spawn_position + Vector3(0.5, 0.0, 0.0)
        forage_resource.charges = 2
        forage_resource.regrow_seconds = 60.0
        forage_resource.flora_species_id = &"grazer_test_forage"
        _main.add_child(forage_resource)
        await process_frame
        ecosystem.call("update_resource_spatial_position", forage_resource)
        forage_resource.charges = 2
        (test_creature as SeedriftGrazer)._simulation_interval = 0.0
        (test_creature as SeedriftGrazer)._simulation_accumulator = 0.0
        (test_creature as SeedriftGrazer)._forage_search_timer = 0.0
        (test_creature as SeedriftGrazer)._forage_target = null
        (test_creature as SeedriftGrazer)._physics_process(0.1)
        var forage_region := String(simulation.call("region_key_for_position", forage_resource.global_position))
        _check(forage_resource.is_inside_tree(), "grazer_forage_node_in_tree", "Forage node was not added to the active scene tree")
        _check(forage_resource.is_in_group("resource_nodes"), "grazer_forage_node_group", "Forage node did not join the resource_nodes group")
        _check(forage_resource.get("_region_simulation") == simulation, "grazer_forage_region_link", "Forage node did not bind to the regional simulation")
        _check(String(forage_resource.get("_flora_region_key")) == forage_region, "grazer_forage_region_key", "Forage node registered under an unexpected region key")
        var forage_target: Node3D = test_creature.call("_find_forage_target")
        _check(forage_target == forage_resource, "grazer_finds_nearby_forage", "Grazer did not select the nearby edible resource node; candidates=%d distance=%.3f" % [get_nodes_in_group("resource_nodes").size(), test_creature.global_position.distance_to(forage_resource.global_position)])
        _check(simulation.get_flora_population(forage_region, &"grazer_test_forage") == 1, "grazer_forage_registers_flora", "Forage node did not register as regional flora")
        var forage_before: Dictionary = forage_resource.get_persistence_state()
        _check(not forage_resource.is_depleted() and int(forage_before.get("charges", 0)) == 1, "grazer_autonomous_forage_consumption", "Active grazer did not consume one charge from the nearby forage node")
        _check((test_creature as SeedriftGrazer).energy > 10.0, "grazer_forage_restores_energy", "Successful foraging did not restore grazer energy")
        var forage_consumed: bool = forage_resource.graze(1)
        _check(forage_consumed and forage_resource.is_depleted(), "grazer_consumes_forage", "Grazer could not consume a resource charge; consumed=%s charges=%d depleted=%s" % [str(forage_consumed), forage_resource.charges, str(forage_resource.is_depleted())])
        _check(simulation.get_flora_population(forage_region, &"grazer_test_forage") == 0, "grazer_consumption_updates_flora", "Grazing did not update regional flora counts")
        forage_resource.queue_free()
    if test_creature != null:
        var nearby_grazers: Array = ecosystem.call("query_nearby_species", spawn_position, 3.0, &"grazer")
        _check(nearby_grazers.has(test_creature), "ecosystem_spatial_species_query", "Spatial index did not return the active grazer")
        var ecosystem_metrics: Dictionary = ecosystem.call("get_metrics")
        _check(int(ecosystem_metrics.get("active_spawned_creatures", -1)) == ecosystem.get_population(), "ecosystem_active_population_metric", "Active population metric did not match the spawned creature count")
        _check(float(ecosystem_metrics.get("population_cap_utilization", -1.0)) >= 0.0 and float(ecosystem_metrics.get("population_cap_utilization", 2.0)) <= 1.0, "ecosystem_population_budget_metric", "Population-cap utilization was outside 0..1")
        _check(int(ecosystem_metrics.get("indexed_creatures", 0)) >= ecosystem.get_population(), "ecosystem_spatial_index_metric", "Spatial index did not cover all dynamically spawned creatures")
    if test_creature == null:
        simulation.clear()
        return
    var scannable_probe := SeedriftScannable.new()
    test_creature.add_child(scannable_probe)
    _check(scannable_probe.mark_owner_identity_persistent(), "scan_marks_identity_persistent", "Scanning did not mark the owning organism as identity-persistent")
    _check(bool(test_creature.get_meta("seedrift_persistent_identity", false)), "scan_identity_flag", "Owning organism did not retain its persistent-identity flag")
    scannable_probe.queue_free()
    var scan_target := test_creature.get_node_or_null("ScanTarget")
    _check(scan_target != null, "ecosystem_scan_target_exists", "Spawned creature had no scan target")
    if scan_target != null:
        scan_target.set("scanned", true)
    var stable_id := StringName(test_creature.get_meta("seedrift_entity_id", ""))
    var region_key := String(test_creature.get_meta("seedrift_region_key", ""))
    _check(stable_id != &"" and region_key != "", "ecosystem_region_identity", "Active creature lacked stable identity or region membership")
    (test_creature as SeedriftGrazer).energy = 37.0
    (test_creature as SeedriftGrazer).health = 62.0
    (test_creature as SeedriftGrazer).age_seconds = 250.0
    _check(ecosystem.despawn_creature(test_creature), "ecosystem_region_despawn", "Ecosystem did not transfer creature to dormant state")
    var after_despawn: Array = ecosystem.call("query_nearby_species", spawn_position, 3.0, &"grazer")
    _check(not after_despawn.has(test_creature), "ecosystem_spatial_removes_dormant", "Dormant creature remained in active spatial queries")
    await _wait_frames(2)
    _check(simulation.get_dormant_entity_count() == 1, "ecosystem_region_dormant_transfer", "Despawned creature was not retained as a dormant record")
    var dormant_records: Array = simulation.get_dormant_entities()
    var dormant_state: Dictionary = dormant_records[0].get("state", {}) if not dormant_records.is_empty() else {}
    _check(dormant_state.has("behavior_rng_state"), "ecosystem_dormant_behavior_rng_saved", "Grazer behavior RNG state was not retained while dormant")
    _check(not dormant_records.is_empty() and is_equal_approx(float(dormant_state.get("energy", -1.0)), 37.0), "ecosystem_dormant_energy_saved", "Grazer energy was not retained in its dormant identity record")
    _check(is_equal_approx(float(dormant_state.get("health", -1.0)), 62.0) and is_equal_approx(float(dormant_state.get("age_seconds", -1.0)), 250.0), "ecosystem_dormant_physiology_saved", "Grazer health or age was not retained in its dormant identity record")
    _check(simulation.get_population(region_key, &"grazer") == 1, "ecosystem_region_population_transfer", "Despawn did not update regional population")
    _check(ecosystem._try_reactivate_dormant(_player.global_position), "ecosystem_region_reactivation", "Ecosystem did not reactivate a nearby dormant creature")
    var reactivated := false
    for creature in ecosystem.get_spawned_creatures():
        if StringName(creature.get_meta("seedrift_entity_id", "")) == stable_id:
            reactivated = true
            _check(is_equal_approx((creature as SeedriftGrazer).energy, 37.0), "ecosystem_reactivation_restores_energy", "Reactivated grazer did not recover its stored energy")
            var reactivated_state: Dictionary = creature.call("get_persistence_state")
            _check(int(reactivated_state.get("behavior_rng_state", -1)) == int(dormant_state.get("behavior_rng_state", -2)), "ecosystem_reactivation_restores_behavior_rng", "Reactivated grazer did not resume its exact wander RNG state")
            _check(is_equal_approx((creature as SeedriftGrazer).health, 62.0) and is_equal_approx((creature as SeedriftGrazer).age_seconds, 250.0), "ecosystem_reactivation_restores_physiology", "Reactivated grazer did not recover its stored health and age")
            var restored_scan_target: Node = creature.get_node_or_null("ScanTarget")
            _check(restored_scan_target != null and bool(restored_scan_target.get("scanned")), "ecosystem_scan_state_round_trip", "Scanned discovery state was lost when the organism became dormant")
            ecosystem.despawn_creature(creature)
            break
    _check(reactivated, "ecosystem_region_identity_round_trip", "Reactivated creature did not retain its stable identity")

    var dormant_before_death: int = simulation.get_dormant_entity_count()
    var death_spawned: bool = ecosystem.call("spawn_creature", &"grazer", _player.global_position + Vector3(0.0, 0.0, 5.0))
    _check(death_spawned, "ecosystem_starvation_test_spawn", "Ecosystem could not spawn a grazer for the mortality test")
    if death_spawned:
        var active_after_death_spawn: Array[Node3D] = ecosystem.get_spawned_creatures()
        var dying_grazer := active_after_death_spawn.back() as SeedriftGrazer
        dying_grazer.energy = 0.0
        dying_grazer.health = 0.1
        dying_grazer.starvation_damage_per_second = 1.0
        _check(not dying_grazer._advance_physiology(1.0), "grazer_starvation_death", "A grazer with exhausted reserves and no health did not die")
        await _wait_frames(10)
        _check(ecosystem.get_population() == 0, "ecosystem_removes_dead_grazer", "Dead grazer remained in the active population")
        _check(simulation.get_dormant_entity_count() == dormant_before_death, "ecosystem_does_not_dormant_store_death", "Dead grazer was incorrectly stored as a dormant organism")
    simulation.clear()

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
    var beacon := _main.get_node_or_null("FieldBeacon")
    var had_beacon_group := beacon != null and beacon.is_in_group("field_beacons")
    if had_beacon_group:
        beacon.remove_from_group("field_beacons")
    var free_moth := SeedriftLumenMoth.new()
    free_moth.orbit_center_path = NodePath("../MissingBeacon")
    free_moth.position = Vector3(5.0, 2.0, 5.0)
    _main.add_child(free_moth)
    _check(free_moth.get_node_or_null("LeftWing") != null and free_moth.get_node_or_null("RightWing") != null, "spawned_moth_wings", "Procedurally spawned moth is missing animated wings")
    var start_position := free_moth.global_position
    await _wait_frames(4)
    _check(free_moth.global_position.distance_to(start_position) > 0.01, "lumen_moth_fallback_orbit", "A spawned moth without a beacon anchor remained stationary")

    var first_flower := SeedriftResourceNode.new()
    first_flower.flora_species_id = &"moth_pollination_test"
    first_flower.position = free_moth.global_position
    _main.add_child(first_flower)
    var second_flower := SeedriftResourceNode.new()
    second_flower.flora_species_id = &"moth_pollination_test"
    second_flower.position = first_flower.position + Vector3(0.4, 0.0, 0.0)
    _main.add_child(second_flower)
    await process_frame
    var moth_ecosystem := _main.get_node_or_null("Ecosystem")
    if moth_ecosystem != null:
        moth_ecosystem.call("update_resource_spatial_position", first_flower)
        moth_ecosystem.call("update_resource_spatial_position", second_flower)
    free_moth.nectar_energy = 0.0
    free_moth._simulation_interval = 0.0
    free_moth._nectar_search_timer = 0.0
    free_moth._nectar_target = null
    free_moth._process(0.1)
    _check(free_moth.nectar_energy > 0.0, "lumen_moth_collects_nectar", "Moth did not replenish energy from a flower")
    _check(float(first_flower.get("nectar_reserve")) < float(first_flower.get("nectar_capacity")), "lumen_moth_consumes_nectar", "Moth feeding did not consume the flower's nectar reserve")
    var moth_region_key: String = String(root.get_node("RegionSimulation").call("region_key_for_position", second_flower.global_position))
    var seed_bank_before_pollination: float = float(root.get_node("RegionSimulation").call("get_seed_bank", moth_region_key, &"moth_pollination_test"))
    free_moth.global_position = second_flower.global_position
    free_moth.nectar_energy = 0.0
    free_moth._pollination_cooldown = 0.0
    free_moth._nectar_search_timer = 0.0
    free_moth._process(0.1)
    var seed_bank_after_pollination: float = float(root.get_node("RegionSimulation").call("get_seed_bank", moth_region_key, &"moth_pollination_test"))
    _check(seed_bank_after_pollination > seed_bank_before_pollination, "lumen_moth_pollinates_compatible_flora", "A return visit to compatible flora did not deposit viable seed")
    var moth_snapshot: Dictionary = free_moth.get_persistence_state()
    var moth_clone := SeedriftLumenMoth.new()
    moth_clone.restore_persistence_state(moth_snapshot)
    _check(is_equal_approx(moth_clone.nectar_energy, free_moth.nectar_energy) and String(moth_snapshot.get("pollen_species_id", "")) == "moth_pollination_test", "lumen_moth_feeding_state_persists", "Moth nectar energy or carried pollen did not survive persistence")
    var nectar_snapshot: Dictionary = first_flower.get_persistence_state()
    first_flower.collect_nectar(1.0)
    first_flower.restore_persistence_state(nectar_snapshot)
    _check(is_equal_approx(first_flower.nectar_reserve, float(nectar_snapshot.get("nectar_reserve", -1.0))), "resource_nectar_persists", "Flower nectar reserve did not survive persistence")
    var nectar_before_regen := first_flower.nectar_reserve
    first_flower._process(10.0)
    _check(first_flower.nectar_reserve > nectar_before_regen, "resource_nectar_regenerates", "Flower nectar did not regenerate over time")
    free_moth.queue_free()
    first_flower.queue_free()
    second_flower.queue_free()
    if had_beacon_group:
        beacon.add_to_group("field_beacons")

func _test_fungus_content() -> void:
    var fungus := _main.get_node_or_null("LowCyanFungus")
    var target := _main.get_node_or_null("LowCyanFungus") as SeedriftScannable
    _check(fungus != null, "low_cyan_fungus_instantiated", "Low-cyan fungus node was not instantiated")
    _check(target != null, "low_cyan_fungus_scannable", "Low-cyan fungus scan target was not instantiated")
    if target != null:
        _check(target.discovery_id == &"low_cyan_fungus", "low_cyan_fungus_discovery_id", "Unexpected discovery id: %s" % target.discovery_id)
        _check(target.sample_item_id == &"spore_cluster", "low_cyan_fungus_sample_item", "Unexpected sample item: %s" % target.sample_item_id)
    var colony_controller := fungus.get_node_or_null("ColonySimulation") if fungus != null else null
    _check(colony_controller != null, "fungus_colony_lifecycle_controller", "Low-cyan fungus has no active lifecycle controller")
    if colony_controller != null:
        _check(colony_controller.has_method("get_lifecycle_state") and colony_controller.has_method("get_colony_biomass"), "fungus_lifecycle_api", "Fungal colony lifecycle API is incomplete")
        _check(StringName(colony_controller.call("get_lifecycle_state")) in [&"growing", &"dormant", &"fruiting", &"sporulating"], "fungus_lifecycle_state", "Fungal colony reported an unknown lifecycle state")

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


func _test_terrain_edit_journal() -> void:
    var journal_script = load("res://scripts/world/terrain_edit_journal.gd")
    var journal = journal_script.new()
    _check(journal.add_edit(&"raise_a", SeedriftTerrainEditJournal.OperationKind.DISPLACE, Vector3.ZERO, 2.0, 4.0, 2.0), "terrain_journal_add_displacement", "Valid displacement edit was rejected")
    _check(journal.add_edit(&"raise_b", SeedriftTerrainEditJournal.OperationKind.DISPLACE, Vector3.ZERO, 4.0, 2.0, 1.0), "terrain_journal_add_overlap", "Overlapping displacement edit was rejected")
    _check(journal.add_edit(&"future_carve", SeedriftTerrainEditJournal.OperationKind.CARVE, Vector3(1.0, 0.0, 0.0), 1.0, 1.0), "terrain_journal_records_topology_kind", "A validated carve record could not be retained")
    _check(not journal.add_edit(&"raise_a", SeedriftTerrainEditJournal.OperationKind.DISPLACE, Vector3.ZERO, 1.0, 1.0), "terrain_journal_rejects_duplicate_identity", "Duplicate edit identity was accepted")
    _check(not journal.add_edit(&"invalid_radius", SeedriftTerrainEditJournal.OperationKind.DISPLACE, Vector3.ZERO, NAN, 1.0), "terrain_journal_rejects_invalid_radius", "Non-finite support radius was accepted")
    _check(not journal.add_edit(&"invalid_center", SeedriftTerrainEditJournal.OperationKind.DISPLACE, Vector3(INF, 0.0, 0.0), 1.0, 1.0), "terrain_journal_rejects_invalid_center", "Non-finite edit center was accepted")
    _check(is_equal_approx(journal.evaluate_displacement(Vector3.ZERO), 6.0), "terrain_journal_composes_in_sequence", "Overlapping displacement records did not compose deterministically")
    _check(is_equal_approx(journal.evaluate_displacement(Vector3(1.0, 0.0, 0.0)), 2.5), "terrain_journal_bounded_falloff", "Displacement falloff did not match the bounded radial influence")
    _check(journal.query_candidates(Vector3.ZERO).size() == 3, "terrain_journal_spatial_candidate_filter", "Local candidate query did not return the three intersecting records")
    _check(journal.query_candidates(Vector3(20.0, 0.0, 0.0)).is_empty(), "terrain_journal_excludes_distant_edits", "Distant edit records leaked into a local query")
    _check(is_equal_approx(journal.evaluate_displacement(Vector3.ZERO), 6.0), "terrain_journal_topology_kind_not_misinterpreted", "Unimplemented carve semantics changed displacement evaluation")
    _check(journal.set_edit_active(&"raise_a", false), "terrain_journal_deactivate_edit", "Existing edit could not be deactivated")
    _check(is_equal_approx(journal.evaluate_displacement(Vector3.ZERO), 2.0), "terrain_journal_inactive_edit_ignored", "Deactivated edit still affected the displacement field")
    _check(not journal.set_edit_active(&"raise_a", false), "terrain_journal_noop_revision_guard", "Repeated deactivation unexpectedly changed the journal")
    var saved: Dictionary = journal.snapshot()
    var restored = journal_script.new()
    _check(restored.restore(saved), "terrain_journal_snapshot_restore", "Valid versioned journal snapshot could not be restored")
    _check(restored.snapshot() == saved, "terrain_journal_round_trip_deterministic", "Journal snapshot changed after a save/restore round trip")
    var invalid_snapshot: Dictionary = saved.duplicate(true)
    invalid_snapshot["schema_version"] = 999
    var revision_before_invalid_restore: int = restored.get_revision()
    _check(not restored.restore(invalid_snapshot), "terrain_journal_rejects_unknown_schema", "Unknown journal schema version was accepted")
    _check(restored.get_revision() == revision_before_invalid_restore, "terrain_journal_invalid_restore_atomic", "Rejected snapshot partially mutated the active journal")
    var malformed_active: Dictionary = saved.duplicate(true)
    malformed_active["records"][0]["active"] = "true"
    _check(not restored.restore(malformed_active), "terrain_journal_rejects_malformed_active_flag", "Non-boolean active state was accepted during restore")
    _check(restored.get_revision() == revision_before_invalid_restore, "terrain_journal_malformed_restore_atomic", "Malformed record partially mutated the active journal")
    var malformed_center: Dictionary = saved.duplicate(true)
    malformed_center["records"][0]["center"][1] = "not-a-number"
    _check(not restored.restore(malformed_center), "terrain_journal_rejects_malformed_coordinate", "Non-numeric coordinate was accepted during restore")
    var malformed_sequence: Dictionary = saved.duplicate(true)
    malformed_sequence["records"][1]["sequence"] = 8
    _check(not restored.restore(malformed_sequence), "terrain_journal_rejects_noncanonical_sequence", "Non-contiguous journal sequence was accepted")
    var fractional_sequence: Dictionary = saved.duplicate(true)
    fractional_sequence["records"][0]["sequence"] = 0.5
    _check(not restored.restore(fractional_sequence), "terrain_journal_rejects_fractional_sequence", "Fractional sequence number was accepted during restore")
    var fractional_revision: Dictionary = saved.duplicate(true)
    fractional_revision["revision"] = 1.5
    _check(not restored.restore(fractional_revision), "terrain_journal_rejects_fractional_revision", "Fractional revision was accepted during restore")
    _check(not restored.add_edit(&"nan_strength", SeedriftTerrainEditJournal.OperationKind.DISPLACE, Vector3.ZERO, 1.0, NAN), "terrain_journal_rejects_non_finite_strength", "Non-finite edit strength was accepted")
    var field_script = load("res://scripts/world/implicit_planet_field.gd")
    var field = field_script.new(918273, 2, 6.2, 0.32)
    var probe_position := Vector3(6.2, 0.0, 0.0)
    var base_field: Dictionary = field.evaluate(probe_position)
    var integrated_journal = journal_script.new()
    integrated_journal.add_edit(&"field_raise", SeedriftTerrainEditJournal.OperationKind.DISPLACE, probe_position, 1.0, 0.5)
    var edited_field: Dictionary = field.evaluate_with_journal(probe_position, integrated_journal)
    _check(is_equal_approx(float(edited_field.get("surface_radius", 0.0)) - float(base_field.get("surface_radius", 0.0)), 0.5), "terrain_journal_field_surface_displacement", "Journal displacement did not raise the implicit surface radius")
    _check(is_equal_approx(float(edited_field.get("field_value", 0.0)) - float(base_field.get("field_value", 0.0)), -0.5), "terrain_journal_field_residual_displacement", "Journal displacement did not shift the radial residual consistently")
    _check(int(edited_field.get("journal_revision", -1)) == integrated_journal.get_revision(), "terrain_journal_field_revision_stamp", "Field sample did not report the source journal revision")
    var spatial_journal = journal_script.new()
    spatial_journal.add_edit(&"edge_overlap", SeedriftTerrainEditJournal.OperationKind.DISPLACE, Vector3(8.2, 0.0, 0.0), 1.0, 0.25)
    spatial_journal.add_edit(&"large_overflow", SeedriftTerrainEditJournal.OperationKind.CARVE, Vector3(100.0, 0.0, 0.0), 100.0, 1.0)
    spatial_journal.add_edit(&"distant", SeedriftTerrainEditJournal.OperationKind.FRACTURE, Vector3(30.0, 0.0, 0.0), 1.0, 1.0)
    var edge_candidates: Array = spatial_journal.query_candidates(Vector3(7.8, 0.0, 0.0))
    _check(edge_candidates.size() == 2 and String(edge_candidates[0].get("id", "")) == "edge_overlap" and String(edge_candidates[1].get("id", "")) == "large_overflow", "terrain_journal_spatial_cell_boundary_and_overflow", "Spatial query missed a cross-cell edit or the large-radius overflow bucket")
    _check(is_equal_approx(spatial_journal.evaluate_displacement(Vector3(7.8, 0.0, 0.0)), 0.09), "terrain_journal_indexed_displacement", "Indexed displacement evaluation changed the bounded falloff result")
    var broad_candidates: Array = spatial_journal.query_candidates(Vector3.ZERO, 100.0)
    _check(broad_candidates.size() == 3, "terrain_journal_broad_query_fallback", "Broad-radius fallback omitted records")
    var spatial_snapshot: Dictionary = spatial_journal.snapshot()
    var restored_spatial = journal_script.new()
    _check(restored_spatial.restore(spatial_snapshot), "terrain_journal_spatial_snapshot_restore", "Spatial journal snapshot could not be restored")
    var restored_edge_candidates: Array = restored_spatial.query_candidates(Vector3(7.8, 0.0, 0.0))
    _check(restored_edge_candidates.size() == 2, "terrain_journal_spatial_index_rebuilt_on_restore", "Spatial buckets were not rebuilt after journal restoration")

    # A restored journal must reproduce both ordered candidate identities and
    # field displacement across cell boundaries, overflow records, and empty
    # regions. This verifies derived-index reconstruction, not just JSON parity.
    var restore_probe_positions: Array[Vector3] = [
        Vector3(7.8, 0.0, 0.0),
        Vector3(100.0, 0.0, 0.0),
        Vector3(30.0, 0.0, 0.0),
        Vector3(-16.0, 8.0, 24.0),
        Vector3.ZERO,
    ]
    var restore_parity_failures := 0
    for restore_probe_position in restore_probe_positions:
        var original_candidates: Array = spatial_journal.query_candidates(restore_probe_position)
        var round_trip_candidates: Array = restored_spatial.query_candidates(restore_probe_position)
        var original_ids: Array[String] = []
        var round_trip_ids: Array[String] = []
        for candidate in original_candidates:
            original_ids.append(String(candidate.get("id", "")))
        for candidate in round_trip_candidates:
            round_trip_ids.append(String(candidate.get("id", "")))
        if original_ids != round_trip_ids:
            restore_parity_failures += 1
        if not is_equal_approx(
            float(spatial_journal.evaluate_displacement(restore_probe_position)),
            float(restored_spatial.evaluate_displacement(restore_probe_position))
        ):
            restore_parity_failures += 1
    _check(restore_parity_failures == 0, "terrain_journal_restore_query_and_field_parity", "Restored index changed ordered candidates or displacement at %d probe comparisons" % restore_parity_failures)

    _check(restored_spatial.set_edit_active(&"edge_overlap", false), "terrain_journal_spatial_deactivate", "Indexed edit could not be deactivated")
    _check(restored_spatial.query_candidates(Vector3(7.8, 0.0, 0.0)).size() == 1, "terrain_journal_spatial_inactive_filtered", "Inactive indexed edit remained a query candidate")

    # Deterministic property-style parity: the accelerator must match the
    # canonical linear scan for both membership and stable sequence ordering.
    var parity_journal = journal_script.new()
    var parity_rng := RandomNumberGenerator.new()
    parity_rng.seed = 0x5EED71
    var parity_fixture_failures := 0
    for edit_index in range(160):
        var edit_center := Vector3(
            parity_rng.randf_range(-48.0, 48.0),
            parity_rng.randf_range(-48.0, 48.0),
            parity_rng.randf_range(-48.0, 48.0)
        )
        var edit_radius: float = parity_rng.randf_range(0.1, 18.0)
        var edit_id := StringName("parity_%03d" % edit_index)
        var added: bool = parity_journal.add_edit(
            edit_id,
            SeedriftTerrainEditJournal.OperationKind.DISPLACE,
            edit_center,
            edit_radius,
            parity_rng.randf_range(-2.0, 2.0),
            parity_rng.randf_range(0.5, 3.0)
        )
        if not added:
            parity_fixture_failures += 1
        if edit_index % 7 == 0:
            parity_journal.set_edit_active(edit_id, false)
    var parity_mismatches := parity_fixture_failures
    for query_index in range(96):
        var query_position := Vector3(
            parity_rng.randf_range(-56.0, 56.0),
            parity_rng.randf_range(-56.0, 56.0),
            parity_rng.randf_range(-56.0, 56.0)
        )
        var query_radius: float = parity_rng.randf_range(0.0, 20.0)
        var indexed_results: Array = parity_journal.query_candidates(query_position, query_radius)
        var linear_results: Array = parity_journal.call("_query_candidates_linear", query_position, query_radius)
        if indexed_results.size() != linear_results.size():
            parity_mismatches += 1
            continue
        for candidate_index in range(indexed_results.size()):
            if String(indexed_results[candidate_index].get("id", "")) != String(linear_results[candidate_index].get("id", "")):
                parity_mismatches += 1
                break
    _check(parity_mismatches == 0, "terrain_journal_spatial_matches_linear_reference", "Spatial index differed from the canonical linear scan or failed to seed fixtures in %d cases" % parity_mismatches)
    journal = null
    restored = null
    spatial_journal = null
    restored_spatial = null



func _test_terrain_journal_benchmark() -> void:
    var journal_script = load("res://scripts/world/terrain_edit_journal.gd")
    var sizes: Array[int] = [100, 1000, 10000]
    var report_rows: Array[Dictionary] = []
    var benchmark_failed := false
    for record_target in sizes:
        var journal = journal_script.new()
        var rng := RandomNumberGenerator.new()
        rng.seed = 0x71A1 + record_target
        for edit_index in range(record_target):
            var center := Vector3(
                rng.randf_range(-512.0, 512.0),
                rng.randf_range(-128.0, 128.0),
                rng.randf_range(-512.0, 512.0)
            )
            var radius: float = rng.randf_range(0.5, 3.5)
            var added: bool = journal.add_edit(
                StringName("bench_%05d" % edit_index),
                SeedriftTerrainEditJournal.OperationKind.DISPLACE,
                center,
                radius,
                rng.randf_range(-1.0, 1.0),
                rng.randf_range(0.75, 3.0)
            )
            if not added:
                benchmark_failed = true
        var queries: Array[Dictionary] = []
        for query_index in range(96):
            queries.append({
                "position": Vector3(
                    rng.randf_range(-512.0, 512.0),
                    rng.randf_range(-128.0, 128.0),
                    rng.randf_range(-512.0, 512.0)
                ),
                "radius": 0.0,
            })
        var indexed_started := Time.get_ticks_usec()
        var indexed_counts: Array[int] = []
        for query in queries:
            indexed_counts.append(journal.query_candidates(query["position"], float(query["radius"])).size())
        var indexed_elapsed_usec := Time.get_ticks_usec() - indexed_started
        var linear_started := Time.get_ticks_usec()
        var linear_counts: Array[int] = []
        for query in queries:
            linear_counts.append(journal.call("_query_candidates_linear", query["position"], float(query["radius"])).size())
        var linear_elapsed_usec := Time.get_ticks_usec() - linear_started
        var parity_ok := indexed_counts == linear_counts
        benchmark_failed = benchmark_failed or not parity_ok
        var index_stats: Dictionary = journal.get_spatial_index_stats()
        var row := {
            "records": record_target,
            "queries": queries.size(),
            "indexed_total_ms": float(indexed_elapsed_usec) / 1000.0,
            "linear_total_ms": float(linear_elapsed_usec) / 1000.0,
            "indexed_average_us": float(indexed_elapsed_usec) / float(queries.size()),
            "linear_average_us": float(linear_elapsed_usec) / float(queries.size()),
            "candidate_count_parity": parity_ok,
            "index_stats": index_stats,
        }
        report_rows.append(row)
        print("TERRAIN_JOURNAL_BENCHMARK: %s" % JSON.stringify(row))
    _check(not benchmark_failed, "terrain_journal_benchmark_candidate_count_parity", "Indexed candidate counts differed from the linear reference or benchmark fixture insertion failed")
    _results.append({
        "name": "terrain_journal_spatial_benchmark",
        "passed": not benchmark_failed,
        "timing_is_informational": true,
        "hardware_classification": "hosted_runner_not_low_end_pc",
        "results": report_rows,
    })


func _test_planetary_surface_provider() -> void:
    var provider_script = load("res://scripts/world/planetary_surface_provider.gd")
    var sampler_script = load("res://scripts/world/planet_sampler.gd")
    var provider: SeedriftPlanetarySurfaceProvider = provider_script.new(918273, 2, 18.0)
    var reference: SeedriftPlanetSampler = sampler_script.new(918273, 2)
    var positions: Array[Vector2] = [
        Vector2.ZERO,
        Vector2(4.25, -7.5),
        Vector2(-18.0, 18.0),
        Vector2(18.0, -18.0),
        Vector2(53.75, -41.25),
        Vector2(-71.0, 64.0),
    ]
    var sampler_parity := true
    for position in positions:
        var wrapped_x := fposmod(position.x + 18.0, 36.0) - 18.0
        var wrapped_z := fposmod(position.y + 18.0, 36.0) - 18.0
        var longitude := wrapped_x / 18.0 * PI
        var latitude := wrapped_z / 18.0 * (PI * 0.5)
        var expected: Dictionary = reference.sample(longitude, latitude)
        var actual: Dictionary = provider.sample_world_xz(position.x, position.y)
        sampler_parity = sampler_parity and actual == expected
        sampler_parity = sampler_parity and is_equal_approx(float(actual.get("elevation", NAN)), float(expected.get("elevation", 0.0)))
        sampler_parity = sampler_parity and int(actual.get("biome_index", -1)) == int(expected.get("biome_index", -2))
        sampler_parity = sampler_parity and is_equal_approx(float(actual.get("temperature", NAN)), float(expected.get("temperature", 0.0)))
        sampler_parity = sampler_parity and is_equal_approx(float(actual.get("moisture", NAN)), float(expected.get("moisture", 0.0)))
    _check(sampler_parity, "planetary_surface_provider_sampler_parity", "Provider changed legacy wrapped X/Z sampler outputs")
    var seam_left: Dictionary = provider.sample_world_xz(-18.0, 3.0)
    var seam_right: Dictionary = provider.sample_world_xz(18.0, 3.0)
    _check(is_equal_approx(float(seam_left.get("elevation", NAN)), float(seam_right.get("elevation", 0.0))), "planetary_surface_provider_wrap_seam", "Provider returned different samples at equivalent wrapped seam coordinates")
    _check(provider.sample_world_xz(NAN, 0.0).is_empty(), "planetary_surface_provider_rejects_non_finite", "Provider accepted a non-finite world coordinate")
    _check(not provider.set_playable_extent(NAN), "planetary_surface_provider_rejects_invalid_extent", "Provider accepted a non-finite playable extent")
    _check(provider.set_playable_extent(24.0), "planetary_surface_provider_updates_extent", "Provider rejected a valid playable extent")
    var extent_sample: Dictionary = provider.sample_world_xz(6.0, -9.0)
    var extent_expected: Dictionary = reference.sample((6.0 / 24.0) * PI, (-9.0 / 24.0) * (PI * 0.5))
    _check(is_equal_approx(float(extent_sample.get("elevation", NAN)), float(extent_expected.get("elevation", 0.0))), "planetary_surface_provider_extent_mapping", "Updated extent did not preserve the legacy angular mapping")
    provider.set_generation(445566, 2)
    var next_reference: SeedriftPlanetSampler = sampler_script.new(445566, 2)
    var next_expected: Dictionary = next_reference.sample((6.0 / 24.0) * PI, (-9.0 / 24.0) * (PI * 0.5))
    var next_actual: Dictionary = provider.sample_world_xz(6.0, -9.0)
    _check(is_equal_approx(float(next_actual.get("elevation", NAN)), float(next_expected.get("elevation", 0.0))), "planetary_surface_provider_generation_refresh", "Provider did not replace its sampler after a generation change")
    var implicit_field_script = load("res://scripts/world/implicit_planet_field.gd")
    var mapped_field: SeedriftImplicitPlanetField = implicit_field_script.new(445566, 2)
    var mapping_positions: Array[Vector2] = [Vector2.ZERO, Vector2(6.0, -9.0), Vector2(-24.0, 12.0), Vector2(31.5, -40.0)]
    var direction_mapping_passed := true
    var radial_surface_mapping_passed := true
    for mapping_position in mapping_positions:
        var direction: Vector3 = provider.surface_direction_from_world_xz(mapping_position.x, mapping_position.y)
        var mapped_sample: Dictionary = mapped_field.sample_surface_direction(direction)
        var provider_sample: Dictionary = provider.sample_world_xz(mapping_position.x, mapping_position.y)
        direction_mapping_passed = direction_mapping_passed and is_equal_approx(direction.length(), 1.0)
        direction_mapping_passed = direction_mapping_passed and is_equal_approx(float(mapped_sample.get("elevation", NAN)), float(provider_sample.get("elevation", 0.0)))
        var radial_surface := mapped_field.planet_radius + float(mapped_sample.get("elevation", 0.0)) * mapped_field.elevation_scale
        var surface_result: Dictionary = mapped_field.evaluate(direction * radial_surface)
        radial_surface_mapping_passed = radial_surface_mapping_passed and absf(float(surface_result.get("field_value", INF))) <= 0.00001
    _check(direction_mapping_passed, "planetary_provider_radial_direction_mapping", "Wrapped planar samples did not map to the implicit field's unit-sphere directions")

    # The legacy rectangular wrap is not a valid spherical latitude topology:
    # approaching +extent reaches the north pole, while the wrapped endpoint
    # jumps to the south pole. Keep this limitation explicit until a new domain
    # replaces the compatibility mapping.
    var near_north_pole: Vector3 = provider.surface_direction_from_world_xz(0.0, 17.999)
    var wrapped_latitude_endpoint: Vector3 = provider.surface_direction_from_world_xz(0.0, 18.0)
    var alternate_pole_longitude: Vector3 = provider.surface_direction_from_world_xz(6.0, -18.0)
    _check(near_north_pole.distance_to(wrapped_latitude_endpoint) > 1.99, "planetary_provider_documents_latitude_wrap_discontinuity", "Legacy wrapped latitude unexpectedly appeared continuous across the north-to-south endpoint")
    _check(wrapped_latitude_endpoint.distance_to(alternate_pole_longitude) < 0.00001, "planetary_provider_pole_longitude_collapse", "Longitude coordinates at the south pole did not collapse to the same unit direction")

    var derivative_positions: Array[Vector2] = [Vector2(2.0, 3.0), Vector2(-7.0, 5.0), Vector2(11.0, -8.0)]
    var derivative_mapping_passed := true
    var derivative_step := 0.001
    for derivative_position in derivative_positions:
        var derivatives: Dictionary = provider.surface_direction_derivatives_from_world_xz(derivative_position.x, derivative_position.y)
        var direction_center: Vector3 = provider.surface_direction_from_world_xz(derivative_position.x, derivative_position.y)
        var direction_x_plus: Vector3 = provider.surface_direction_from_world_xz(derivative_position.x + derivative_step, derivative_position.y)
        var direction_x_minus: Vector3 = provider.surface_direction_from_world_xz(derivative_position.x - derivative_step, derivative_position.y)
        var direction_z_plus: Vector3 = provider.surface_direction_from_world_xz(derivative_position.x, derivative_position.y + derivative_step)
        var direction_z_minus: Vector3 = provider.surface_direction_from_world_xz(derivative_position.x, derivative_position.y - derivative_step)
        var finite_difference_dx := (direction_x_plus - direction_x_minus) / (2.0 * derivative_step)
        var finite_difference_dz := (direction_z_plus - direction_z_minus) / (2.0 * derivative_step)
        var analytic_dx: Vector3 = derivatives.get("direction_dx", Vector3.ZERO)
        var analytic_dz: Vector3 = derivatives.get("direction_dz", Vector3.ZERO)
        derivative_mapping_passed = derivative_mapping_passed and analytic_dx.distance_to(finite_difference_dx) < 0.0001
        derivative_mapping_passed = derivative_mapping_passed and analytic_dz.distance_to(finite_difference_dz) < 0.0001
        derivative_mapping_passed = derivative_mapping_passed and absf(direction_center.dot(analytic_dx)) < 0.00001
        derivative_mapping_passed = derivative_mapping_passed and absf(direction_center.dot(analytic_dz)) < 0.00001
        derivative_mapping_passed = derivative_mapping_passed and absf(analytic_dx.dot(analytic_dz)) < 0.00001
    _check(derivative_mapping_passed, "planetary_provider_direction_jacobian", "Analytic X/Z direction derivatives diverged from finite differences or violated sphere tangent orthogonality")
    _check(provider.surface_direction_derivatives_from_world_xz(NAN, 0.0).is_empty(), "planetary_provider_derivatives_reject_non_finite", "Direction derivative mapping accepted a non-finite coordinate")

    var radial_metric_passed := true
    var radial_metric_step := 0.002
    for metric_position in derivative_positions:
        var metric: Dictionary = provider.radial_surface_metric_from_world_xz(metric_position.x, metric_position.y, 18.0, 0.18, radial_metric_step)
        var metric_x_plus_sample: Dictionary = provider.sample_world_xz(metric_position.x + radial_metric_step, metric_position.y)
        var metric_x_minus_sample: Dictionary = provider.sample_world_xz(metric_position.x - radial_metric_step, metric_position.y)
        var metric_z_plus_sample: Dictionary = provider.sample_world_xz(metric_position.x, metric_position.y + radial_metric_step)
        var metric_z_minus_sample: Dictionary = provider.sample_world_xz(metric_position.x, metric_position.y - radial_metric_step)
        var metric_x_plus_direction: Vector3 = provider.surface_direction_from_world_xz(metric_position.x + radial_metric_step, metric_position.y)
        var metric_x_minus_direction: Vector3 = provider.surface_direction_from_world_xz(metric_position.x - radial_metric_step, metric_position.y)
        var metric_z_plus_direction: Vector3 = provider.surface_direction_from_world_xz(metric_position.x, metric_position.y + radial_metric_step)
        var metric_z_minus_direction: Vector3 = provider.surface_direction_from_world_xz(metric_position.x, metric_position.y - radial_metric_step)
        var radial_x_plus := metric_x_plus_direction * (18.0 + float(metric_x_plus_sample["elevation"]) * 0.18)
        var radial_x_minus := metric_x_minus_direction * (18.0 + float(metric_x_minus_sample["elevation"]) * 0.18)
        var radial_z_plus := metric_z_plus_direction * (18.0 + float(metric_z_plus_sample["elevation"]) * 0.18)
        var radial_z_minus := metric_z_minus_direction * (18.0 + float(metric_z_minus_sample["elevation"]) * 0.18)
        var expected_position_dx := (radial_x_plus - radial_x_minus) / (2.0 * radial_metric_step)
        var expected_position_dz := (radial_z_plus - radial_z_minus) / (2.0 * radial_metric_step)
        var actual_position_dx: Vector3 = metric.get("position_dx", Vector3.ZERO)
        var actual_position_dz: Vector3 = metric.get("position_dz", Vector3.ZERO)
        radial_metric_passed = radial_metric_passed and not metric.is_empty()
        var dx_error := actual_position_dx.distance_to(expected_position_dx)
        var dz_error := actual_position_dz.distance_to(expected_position_dz)
        # The metric combines a central-difference elevation gradient with the
        # analytic direction Jacobian. Compare against an independent central
        # difference of the full radial position; its finite step introduces
        # second-order truncation error, so use a bounded 1e-3 world-unit tolerance.
        if metric.is_empty() or dx_error >= 0.001 or dz_error >= 0.001:
            print("Radial metric diagnostic at ", metric_position, ": empty=", metric.is_empty(), " dx_error=", dx_error, " dz_error=", dz_error, " area=", metric.get("area_scale", -1.0))
        radial_metric_passed = radial_metric_passed and not metric.is_empty()
        radial_metric_passed = radial_metric_passed and dx_error < 0.001
        radial_metric_passed = radial_metric_passed and dz_error < 0.001
        radial_metric_passed = radial_metric_passed and float(metric.get("area_scale", 0.0)) > 0.0
        radial_metric_passed = radial_metric_passed and float(metric.get("metric_xx", 0.0)) > 0.0 and float(metric.get("metric_zz", 0.0)) > 0.0
    _check(radial_metric_passed, "planetary_provider_radial_surface_metric", "Radial terrain metric derivatives diverged from finite differences or produced a degenerate metric")
    _check(provider.radial_surface_metric_from_world_xz(0.0, 23.9995, 18.0, 0.18, 0.001).is_empty(), "planetary_provider_metric_rejects_latitude_seam", "Radial metric crossed the discontinuous wrapped latitude seam")
    _check(provider.radial_surface_metric_from_world_xz(0.0, 0.0, NAN, 0.18).is_empty(), "planetary_provider_metric_rejects_invalid_radius", "Radial metric accepted a non-finite planet radius")
    _check(radial_surface_mapping_passed, "planetary_provider_radial_surface_mapping", "Mapped radial surface points did not evaluate to zero in the implicit field")
    _check(provider.surface_direction_from_world_xz(NAN, 0.0) == Vector3.ZERO, "planetary_provider_direction_rejects_non_finite", "Direction mapping accepted a non-finite coordinate")
    var clipmap := _main.get_node_or_null("PlayableTerrain")
    var clipmap_provider: SeedriftPlanetarySurfaceProvider = clipmap.get("surface_provider") if clipmap != null else null
    var clipmap_sample: Dictionary = clipmap.call("_sample_world", 3.25, -7.5) if clipmap != null else {}
    var clipmap_expected: Dictionary = clipmap_provider.sample_world_xz(3.25, -7.5) if clipmap_provider != null else {}
    _check(clipmap_provider != null and not clipmap_sample.is_empty() and is_equal_approx(float(clipmap_sample.get("elevation", NAN)), float(clipmap_expected.get("elevation", 0.0))), "planetary_clipmap_uses_surface_provider", "Live clipmap did not route surface samples through its provider")
    provider = null
    reference = null
    next_reference = null


func _test_implicit_planet_field() -> void:
    var sampler_script = load("res://scripts/world/planet_sampler.gd")
    var field_script = load("res://scripts/world/implicit_planet_field.gd")
    var sampler: SeedriftPlanetSampler = sampler_script.new(918273, 2)
    var field: SeedriftImplicitPlanetField = field_script.new(918273, 2, 6.2, 0.32)
    var directions: Array[Vector3] = [
        Vector3.UP,
        Vector3.DOWN,
        Vector3.RIGHT,
        Vector3.LEFT,
        Vector3.FORWARD,
        Vector3.BACK,
        Vector3(1.0, 0.4, -0.7).normalized(),
        Vector3(-0.3, 0.8, 0.5).normalized(),
        Vector3(0.001, -0.999, 0.002).normalized(),
    ]
    # Add deterministic quasi-uniform directions to exercise more of the sphere.
    for sample_index in range(48):
        var y := 1.0 - 2.0 * (float(sample_index) + 0.5) / 48.0
        var radial := sqrt(maxf(0.0, 1.0 - y * y))
        var angle := float(sample_index) * 2.399963229728653
        directions.append(Vector3(cos(angle) * radial, y, sin(angle) * radial))
    var parity_passed := true
    var zero_surface_passed := true
    var sign_passed := true
    for direction in directions:
        var normalized_direction := direction.normalized()
        var longitude := atan2(normalized_direction.z, normalized_direction.x)
        var latitude := asin(clampf(normalized_direction.y, -1.0, 1.0))
        var expected: Dictionary = sampler.sample(longitude, latitude)
        var actual: Dictionary = field.sample_surface_direction(direction)
        parity_passed = parity_passed and is_equal_approx(float(actual.get("elevation", NAN)), float(expected.get("elevation", 0.0)))
        parity_passed = parity_passed and int(actual.get("biome_index", -1)) == int(expected.get("biome_index", -2))
        parity_passed = parity_passed and is_equal_approx(float(actual.get("temperature", NAN)), float(expected.get("temperature", 0.0)))
        parity_passed = parity_passed and is_equal_approx(float(actual.get("moisture", NAN)), float(expected.get("moisture", 0.0)))
        var surface_radius := 6.2 + float(expected.get("elevation", 0.0)) * 0.32
        var surface_position := normalized_direction * surface_radius
        var surface_result: Dictionary = field.evaluate(surface_position)
        zero_surface_passed = zero_surface_passed and absf(float(surface_result.get("field_value", INF))) <= 0.00001
        var outside_result: Dictionary = field.evaluate(surface_position + normalized_direction * 0.25)
        var inside_result: Dictionary = field.evaluate(surface_position - normalized_direction * 0.25)
        sign_passed = sign_passed and float(outside_result.get("field_value", -INF)) > 0.0
        sign_passed = sign_passed and float(inside_result.get("field_value", INF)) < 0.0
    _check(parity_passed, "implicit_field_sampler_parity", "Read-only implicit field changed the baseline sampler outputs")
    _check(zero_surface_passed, "implicit_field_zero_surface", "The radial implicit field did not evaluate to zero on the sampled terrain surface")
    _check(sign_passed, "implicit_field_inside_outside_sign", "The radial implicit field sign was inconsistent inside and outside the terrain")
    _check(field.sample_surface_direction(Vector3.ZERO).size() > 0, "implicit_field_zero_direction_fallback", "Zero direction did not use the documented stable fallback")
    _check(field.evaluate(Vector3(NAN, 0.0, 0.0)).is_empty(), "implicit_field_rejects_non_finite_position", "Non-finite positions were not rejected")
    var default_field = field_script.new()
    _check(is_equal_approx(default_field.planet_radius, SeedriftImplicitPlanetField.DEFAULT_PLANET_RADIUS), "implicit_field_default_planet_radius", "Default field radius did not match the planetary world radius")
    _check(is_equal_approx(default_field.elevation_scale, SeedriftImplicitPlanetField.DEFAULT_ELEVATION_SCALE), "implicit_field_default_elevation_scale", "Default field elevation scale was not stable")
    var invalid_config_field = field_script.new(918273, 2, NAN, NAN)
    _check(is_equal_approx(invalid_config_field.planet_radius, SeedriftImplicitPlanetField.DEFAULT_PLANET_RADIUS), "implicit_field_invalid_radius_fallback", "Non-finite radius did not fall back to the safe default")
    _check(is_equal_approx(invalid_config_field.elevation_scale, SeedriftImplicitPlanetField.DEFAULT_ELEVATION_SCALE), "implicit_field_invalid_scale_fallback", "Non-finite elevation scale did not fall back to the safe default")
    var legacy_sampler: SeedriftPlanetSampler = sampler_script.new(918273, 1)
    var legacy_field: SeedriftImplicitPlanetField = field_script.new(918273, 1, 6.2, 0.32)
    var legacy_direction := Vector3(0.31, -0.72, 0.61).normalized()
    var legacy_longitude := atan2(legacy_direction.z, legacy_direction.x)
    var legacy_latitude := asin(clampf(legacy_direction.y, -1.0, 1.0))
    var legacy_expected: Dictionary = legacy_sampler.sample(legacy_longitude, legacy_latitude)
    var legacy_actual: Dictionary = legacy_field.sample_surface_direction(legacy_direction)
    _check(is_equal_approx(float(legacy_actual.get("elevation", NAN)), float(legacy_expected.get("elevation", 0.0))), "implicit_field_legacy_generation_parity", "Generation version 1 sampler parity changed")
    sampler = null
    field = null
    default_field = null
    invalid_config_field = null
    legacy_sampler = null
    legacy_field = null

func _test_planetary_world() -> void:
    var world := _main as SeedriftPlanetaryWorld
    _check(world != null, "planetary_world_instantiated", "Planetary world controller was not instantiated")
    _check(world != null and world.is_in_group("planetary_world"), "planetary_world_group_registration", "Planetary world was not registered for seam-aware systems")
    var ecosystem := _main.get_node_or_null("Ecosystem")
    _check(ecosystem != null, "ecosystem_runtime_instantiated", "The ecosystem simulation was not wired into the playable world")
    if ecosystem != null:
        await _wait_frames(2)
        ecosystem.set("population_cap", 1)
        var spawn_succeeded: bool = ecosystem.call("spawn_creature", &"grazer", _player.global_position + Vector3(20.0, 0.0, 0.0))
        _check(spawn_succeeded, "ecosystem_spawn_pipeline", "Ecosystem rejected a valid grazer spawn")
        await _wait_frames(2)
        var spawned_creatures: Array = ecosystem.call("get_spawned_creatures")
        _check(spawned_creatures.size() == 1 and spawned_creatures[0] is Node3D, "ecosystem_population_tracking", "Ecosystem population list did not include the spawned creature")
        _check(spawned_creatures.size() == 1 and spawned_creatures[0].is_in_group("creatures"), "ecosystem_spawn_group", "Spawned creature was not registered with the simulation manager")
    _check(world != null and world.world_half_extent > 0.0, "planetary_world_bounds", "Planetary world bounds were invalid")
    _check(world != null and world.BIOME_NAMES.size() == 12, "planetary_biome_count", "Expected twelve blended planetary biomes")
    _check(world != null and &"tidewater_expanse" in world.BIOME_NAMES, "ocean_biome_present", "Tidewater Expanse biome was missing")
    _check(world != null and &"hollowroot_caverns" in world.BIOME_NAMES, "cave_biome_present", "Hollowroot Caverns biome was missing")
    _check(_game_state != null and _game_state.get("current_biome") != &"", "planetary_biome_state", "Current biome was not assigned")
    var playable_terrain := _main.get_node_or_null("PlayableTerrain") as SeedriftPlanetaryClipmap
    _check(playable_terrain != null, "planetary_clipmap", "Planetary clipmap was not instantiated")
    if playable_terrain != null:
        _check(playable_terrain.collision_enabled, "clipmap_collision_mode", "Clipmap collision mode was not enabled")
        _check(playable_terrain.get_ring_count() == 4, "clipmap_ring_count", "Expected four concentric terrain rings including the outer collision band")
        var collision_ring := playable_terrain.get_collision_ring()
        _check(collision_ring != null and collision_ring.get_node_or_null("TerrainCollision/CollisionShape_0") is CollisionShape3D and (collision_ring.get_node("TerrainCollision/CollisionShape_0") as CollisionShape3D).shape != null, "clipmap_collision_mesh", "Inner clipmap ring has no generated collision shape")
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
        var seam_start := Vector3(16.5, 0.0, 16.5)
        var seam_end := Vector3(-16.5, 0.0, -16.5)
        var seam_delta := world.wrapped_delta(seam_start, seam_end)
        var reverse_seam_delta := world.wrapped_delta(seam_end, seam_start)
        _check(world.wrapped_distance(seam_start, seam_end) < 3.0, "planetary_seam_distance", "Seam crossing was measured as a long traversal")
        _check(seam_delta.length() < 3.0, "planetary_seam_delta", "Wrapped movement delta did not take the shortest seam path")
        _check(seam_delta.is_equal_approx(-reverse_seam_delta), "planetary_seam_delta_symmetric", "Wrapped movement delta was not symmetric")
        _check(abs(seam_delta.y) < 0.001, "planetary_seam_delta_vertical", "Wrapped movement changed vertical separation")
        var lod_probe := SeedriftLodManager.new()
        _main.add_child(lod_probe)
        _check(lod_probe.distance_between(seam_start, seam_end) < 3.0, "lod_distance_wraps_planet", "LOD distance ignored the cyclic planetary seam")
        _check(abs(lod_probe.distance_between(Vector3.ZERO, Vector3(3.0, 4.0, 0.0)) - 5.0) < 0.001, "lod_distance_preserves_euclidean_fallback", "LOD distance fallback changed ordinary world-space distance")
        var lod_batch_a := SeedriftLodManager.batch_indices(7, 0, 3)
        var lod_batch_b := SeedriftLodManager.batch_indices(7, 3, 3)
        var lod_batch_c := SeedriftLodManager.batch_indices(7, 6, 3)
        _check(lod_batch_a.size() <= 3 and lod_batch_b.size() <= 3 and lod_batch_c.size() <= 3, "lod_scheduler_respects_update_budget", "LOD scheduler exceeded its per-update group budget")
        var lod_coverage: Dictionary = {}
        for lod_index in lod_batch_a + lod_batch_b + lod_batch_c:
            lod_coverage[lod_index] = true
        _check(lod_coverage.size() == 7, "lod_scheduler_round_robin_fairness", "LOD groups were starved across a full scheduler cycle")
        _check(SeedriftLodManager.batch_indices(0, 0, 3).is_empty(), "lod_scheduler_empty_safe", "Empty LOD group list produced invalid scheduler indices")
        _check(SeedriftLodManager.max_supported_level(4, 2) == 1, "lod_level_cap_short_group", "LOD scheduler selected a detail level that the group did not own")
        _check(SeedriftLodManager.max_supported_level(2, 4) == 1, "lod_level_cap_short_distance_table", "LOD scheduler selected a level without a matching distance threshold")
        _check(SeedriftLodManager.max_supported_level(0, 0) == 0, "lod_level_cap_empty_safe", "Empty LOD group produced a negative maximum level")
        var lod_default_distances: Array = [0.0, 14.0, 30.0, 60.0]
        _check(SeedriftLodManager.target_level_for_distance(3, 100.0, lod_default_distances, 2) == 1, "lod_transition_clamps_shrunk_group", "LOD tier transition exceeded the detail levels after a group shrank")
        _check(SeedriftLodManager.target_level_for_distance(1, 0.0, lod_default_distances, 2) == 0, "lod_transition_upgrades_nearby", "LOD tier transition did not upgrade detail when approaching")
        _check(SeedriftLodManager.target_level_for_distance(0, 100.0, lod_default_distances, 2) == 1, "lod_transition_downgrades_one_tier", "LOD tier transition skipped more than one detail tier in a single update")
        _check(is_equal_approx(SeedriftCreatureSimulationManager.interval_for_distance(10.0), 0.0), "creature_simulation_near_full_rate", "Nearby creatures were throttled")
        _check(is_equal_approx(SeedriftCreatureSimulationManager.interval_for_distance(24.0), 0.08), "creature_simulation_mid_rate", "Mid-range creature interval is incorrect")
        _check(is_equal_approx(SeedriftCreatureSimulationManager.interval_for_distance(40.0), 0.20), "creature_simulation_far_rate", "Far creature interval is incorrect")
        _check(is_equal_approx(SeedriftCreatureSimulationManager.interval_for_distance(60.0), 0.40), "creature_simulation_distant_rate", "Distant creature interval is incorrect")
        var tier_batch_a := SeedriftCreatureSimulationManager.batch_indices(5, 0, 2)
        var tier_batch_b := SeedriftCreatureSimulationManager.batch_indices(5, 2, 2)
        var tier_batch_c := SeedriftCreatureSimulationManager.batch_indices(5, 4, 2)
        _check(tier_batch_a.size() <= 2 and tier_batch_b.size() <= 2 and tier_batch_c.size() <= 2, "creature_tier_refresh_budget", "Creature tier scheduler exceeded its per-refresh work budget")
        var tier_coverage: Dictionary = {}
        for tier_index in tier_batch_a + tier_batch_b + tier_batch_c:
            tier_coverage[tier_index] = true
        _check(tier_coverage.size() == 5, "creature_tier_refresh_round_robin", "Bounded creature tier refresh starved an actor across a full scheduler cycle")
        _check(SeedriftCreatureSimulationManager.batch_indices(0, 0, 4).is_empty(), "creature_tier_refresh_empty_safe", "Empty creature cache produced invalid scheduler indices")
        var cache_probe_a := Node3D.new()
        var cache_probe_b := Node3D.new()
        var cache_probe_c := Node3D.new()
        var cache_probe: Array[Node] = [cache_probe_a, cache_probe_b, cache_probe_c]
        var cache_indices := {
            cache_probe_a.get_instance_id(): 0,
            cache_probe_b.get_instance_id(): 1,
            cache_probe_c.get_instance_id(): 2,
        }
        var cache_cursor := SeedriftCreatureSimulationManager.remove_cached_instance(cache_probe, cache_indices, cache_probe_b.get_instance_id(), 2)
        _check(cache_probe.size() == 2 and not cache_indices.has(cache_probe_b.get_instance_id()), "creature_cache_removal", "Removed creature remained in the event-driven cache")
        _check(int(cache_indices.get(cache_probe_c.get_instance_id(), -1)) == 1, "creature_cache_swap_index", "Swap-removed creature index was not repaired")
        _check(cache_cursor >= 0 and cache_cursor < cache_probe.size(), "creature_cache_cursor_after_removal", "Cache removal left the round-robin cursor out of range")
        cache_probe_a.free()
        cache_probe_b.free()
        cache_probe_c.free()
        lod_probe.queue_free()
        _player.global_position.x = world.world_half_extent
        world._wrap_player(_player)
        _check(_player.global_position.x < 0.0, "planetary_x_wrap", "Player did not wrap across the planetary x boundary; actual x=%s" % _player.global_position.x)
        var clipmap_metrics := playable_terrain.get_streaming_metrics() if playable_terrain != null else {}
        _results.append({"name": "clipmap_streaming_metrics", "passed": true, "detail": JSON.stringify(clipmap_metrics)})
        print("PASS: clipmap_streaming_metrics — %s" % JSON.stringify(clipmap_metrics))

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
    var planetary_world := _main.get_tree().get_first_node_in_group("planetary_world")
    var terrain_journal: Variant = planetary_world.get("terrain_edit_journal") if planetary_world != null else null
    _check(terrain_journal != null, "save_terrain_journal_owner", "Planetary world did not own a terrain edit journal")
    if terrain_journal != null:
        _check(terrain_journal.call("add_edit", &"save_round_trip_raise", SeedriftTerrainEditJournal.OperationKind.DISPLACE, saved_position, 1.5, 0.75), "save_terrain_journal_seed", "Could not seed a terrain edit for save/backup verification")
    var region_simulation := root.get_node_or_null("RegionSimulation")
    var saved_region_key := String(region_simulation.call("region_key_for_position", saved_position)) if region_simulation != null else ""
    if region_simulation != null:
        region_simulation.clear()
        region_simulation.set_population(saved_region_key, &"grazer", 17)
    var resource_node := SeedriftResourceNode.new()
    resource_node.name = "PersistenceTestResource"
    resource_node.charges = 1
    resource_node.regrow_seconds = 45.0
    resource_node.flora_species_id = &"test_resource_flora"
    _main.add_child(resource_node)
    await _wait_frames(1)
    var resource_region_key := String(region_simulation.call("region_key_for_position", resource_node.global_position)) if region_simulation != null else ""
    if region_simulation != null:
        _check(region_simulation.get_flora_population(resource_region_key, &"test_resource_flora") == 1, "resource_registers_regional_flora", "Harvestable plant did not register in regional flora")
    resource_node.on_sampled()
    _check(resource_node.is_depleted(), "resource_depletes_on_sample", "Resource node did not deplete after its final charge")
    if region_simulation != null:
        _check(region_simulation.get_flora_population(resource_region_key, &"test_resource_flora") == 0, "resource_depletion_updates_flora", "Harvesting did not decrement regional flora")
    _player.global_position = saved_position
    _player.velocity = Vector3.ZERO
    var weather_controller := root.get_node_or_null("WeatherController")
    if weather_controller != null:
        weather_controller.call("set_weather", &"storm", 37.0)
    var ecosystem := _main.get_node_or_null("Ecosystem")
    var saved_entity_id := ""
    var saved_genome: Dictionary = {}
    var original_population_cap := int(ecosystem.get("population_cap")) if ecosystem != null else 0
    if ecosystem != null:
        ecosystem.call("_bind_world")
        ecosystem.set("population_cap", maxi(original_population_cap, int(ecosystem.call("get_population")) + 1))
        var spawned := bool(ecosystem.call("spawn_creature", &"grazer", saved_position + Vector3(2.0, 0.0, 0.0)))
        var active_creatures: Array = ecosystem.call("get_spawned_creatures")
        _check(spawned and not active_creatures.is_empty(), "save_active_entity_spawn", "Could not create a dynamic grazer for the active-world save test")
        if spawned and not active_creatures.is_empty():
            var active_grazer: Node3D = active_creatures[active_creatures.size() - 1]
            saved_entity_id = String(active_grazer.get_meta("seedrift_entity_id", ""))
            saved_genome = active_grazer.call("get_genome")
            var active_region_key := String(active_grazer.get_meta("seedrift_region_key", ""))
            ecosystem.call("get_snapshot")
            var regional_pool_before: Dictionary = region_simulation.call("get_gene_pool", active_region_key, &"grazer") if region_simulation != null else {}
            var regional_samples_before := int(regional_pool_before.get("sample_count", 0))
            ecosystem.call("get_snapshot")
            var regional_pool_after: Dictionary = region_simulation.call("get_gene_pool", active_region_key, &"grazer") if region_simulation != null else {}
            _check(int(regional_pool_after.get("sample_count", 0)) == regional_samples_before, "ecosystem_genome_sampling_is_idempotent", "Repeated world snapshots re-counted an already registered grazer genome")
        var live_count_before_rejected_restore: int = int(ecosystem.call("get_population"))
        var malformed_snapshot: Dictionary = ecosystem.call("get_snapshot")
        var valid_scene_records: Array = malformed_snapshot.get("scene_entities", [])
        var dynamic_records: Array = malformed_snapshot.get("entities", [])
        var dynamic_ids: Array[String] = []
        for dynamic_value in dynamic_records:
            if typeof(dynamic_value) == TYPE_DICTIONARY:
                dynamic_ids.append(String(dynamic_value.get("entity_id", "")))
        print("SAVE PREFLIGHT VALID: %s active=%d cap=%d dynamic_count=%d dynamic_ids=%s" % [str(ecosystem.call("_validate_restore_snapshot_records", dynamic_records, valid_scene_records)), int(ecosystem.call("get_population")), int(ecosystem.get("population_cap")), dynamic_records.size(), str(dynamic_ids)])
        for scene_record_value in valid_scene_records:
            if typeof(scene_record_value) == TYPE_DICTIONARY:
                var scene_record: Dictionary = scene_record_value
                var scene_path := String(scene_record.get("path", ""))
        var malformed_entities: Array = malformed_snapshot.get("entities", []).duplicate(true)
        malformed_entities.append({
            "entity_id": "invalid_snapshot_entity",
            "species_id": "unsupported_species",
            "position": [0.0, 0.0, 0.0],
            "state": {},
        })
        malformed_snapshot["entities"] = malformed_entities
        _check(not bool(ecosystem.call("restore_snapshot", malformed_snapshot)), "ecosystem_rejects_invalid_snapshot", "Unsupported species record was accepted during restore")
        _check(int(ecosystem.call("get_population")) == live_count_before_rejected_restore, "ecosystem_invalid_snapshot_preserves_live_population", "Rejected save erased or partially replaced the live ecosystem")
    var scene_grazer := _main.get_node_or_null("Grazer") as SeedriftGrazer
    var scene_moth := _main.get_node_or_null("LumenMoth") as SeedriftLumenMoth
    var saved_scene_genome: Dictionary = {}
    if scene_grazer != null:
        scene_grazer.energy = 31.0
        scene_grazer.health = 76.0
        scene_grazer.age_seconds = 210.0
        scene_grazer.initialize_genome(12345)
        saved_scene_genome = scene_grazer.get_genome()
    if scene_moth != null:
        scene_moth.nectar_energy = 43.0
        scene_moth.health = 29.0
        scene_moth.age_seconds = 90.0
    var save_preflight_world: Dictionary = save_manager.call("_world_snapshot", {})
    var terrain_preflight: Dictionary = save_preflight_world.get("terrain_edits", {})
    _check(not terrain_preflight.is_empty() and int(terrain_preflight.get("schema_version", -1)) == SeedriftTerrainEditJournal.SCHEMA_VERSION, "save_captures_terrain_edits", "World snapshot omitted the versioned terrain edit journal")
    var malformed_terrain_world: Dictionary = save_preflight_world.duplicate(true)
    var malformed_terrain_snapshot: Dictionary = malformed_terrain_world.get("terrain_edits", {}).duplicate(true)
    malformed_terrain_snapshot["records"][0]["sequence"] = 77
    malformed_terrain_world["terrain_edits"] = malformed_terrain_snapshot
    _check(not bool(save_manager.call("_validate_world_snapshot", malformed_terrain_world)), "save_rejects_invalid_terrain_edits", "Save validation accepted a malformed terrain journal sequence")
    _check(bool(terrain_journal.call("query_candidates", saved_position).size() > 0), "save_invalid_terrain_snapshot_preserves_journal", "Rejected terrain snapshot changed the live journal")
    _check(
        bool(save_manager.call("_validate_world_snapshot", save_preflight_world)),
        "save_snapshot_preflight",
        "Newly captured world snapshot failed component validation before writing"
    )
    if ecosystem != null:
        var ecosystem_snapshot_before_save: Dictionary = ecosystem.call("get_snapshot")
        var scene_records: Array = ecosystem_snapshot_before_save.get("scene_entities", [])
        var captured_scene_grazer := false
        var captured_scene_moth := false
        for scene_value in scene_records:
            if typeof(scene_value) != TYPE_DICTIONARY:
                continue
            var scene_path := String(scene_value.get("path", ""))
            captured_scene_grazer = captured_scene_grazer or scene_path.ends_with("/Grazer")
            captured_scene_moth = captured_scene_moth or scene_path.ends_with("/LumenMoth")
        _check(captured_scene_grazer, "save_captures_scene_grazer", "Scene-authored grazer was not included in ecosystem snapshot")
        _check(captured_scene_moth, "save_captures_scene_moth", "Scene-authored moth was not included in ecosystem snapshot")
    if region_simulation != null:
        region_simulation.set_population(saved_region_key, &"grazer", 17)
    var saved: bool = save_manager.call("save_game", _player, _inventory, {"splices": _splice_manager.get_snapshot(), "map": _game_state.call("get_map_snapshot")}, {})
    _check(saved, "save_succeeds", "SaveManager.save_game returned false")
    var primary_payload_after_save: Dictionary = save_manager.call("_read_save_payload", "user://seedrift_save.json")
    var primary_world_after_save: Dictionary = primary_payload_after_save.get("world", {})
    var primary_validation_after_save: bool = bool(save_manager.call("_validate_world_snapshot", primary_world_after_save))
    _check(primary_validation_after_save, "save_primary_snapshot_valid_after_readback", "Serialized primary world snapshot failed validation after JSON readback")
    if terrain_journal != null:
        _check(terrain_journal.call("set_edit_active", &"save_round_trip_raise", false), "save_terrain_journal_mutate_after_save", "Could not change the journal after writing the primary save")
    if scene_grazer != null:
        scene_grazer.energy = 1.0
        scene_grazer.health = 1.0
        scene_grazer.age_seconds = 0.0
        scene_grazer.initialize_genome(98765)
    if scene_moth != null:
        scene_moth.nectar_energy = 0.0
        scene_moth.health = 1.0
        scene_moth.age_seconds = 0.0
    if ecosystem != null and saved_entity_id != "":
        var saved_creatures: Array = ecosystem.call("get_spawned_creatures")
        for active_value in saved_creatures:
            var active_creature := active_value as Node3D
            if active_creature != null and String(active_creature.get_meta("seedrift_entity_id", "")) == saved_entity_id:
                ecosystem.call("despawn_creature", active_creature)
                break
    if region_simulation != null:
        region_simulation.clear()
    resource_node._regrow()
    if weather_controller != null:
        weather_controller.call("set_weather", &"clear", 90.0)
    _player.global_position = Vector3(5.0, 1.2, 5.0)
    _player.velocity = Vector3.ZERO
    var second_save: bool = save_manager.call("save_game", _player, _inventory, {"splices": _splice_manager.get_snapshot(), "map": _game_state.call("get_map_snapshot")}, {})
    _check(second_save, "save_backup_generation", "Second save did not create a recoverable backup")
    var backup_payload_preflight: Dictionary = save_manager.call("_read_save_payload", "user://seedrift_save.backup.json")
    var backup_world_preflight: Dictionary = backup_payload_preflight.get("world", {})
    var backup_validation_result: bool = bool(save_manager.call("_validate_world_snapshot", backup_world_preflight))
    _check(backup_validation_result, "save_backup_snapshot_valid_after_readback", "Serialized backup world snapshot failed validation after JSON readback")
    var corrupt_primary := FileAccess.open("user://seedrift_save.json", FileAccess.WRITE)
    if corrupt_primary != null:
        corrupt_primary.store_string("{ invalid save data")
        corrupt_primary.close()
    var loaded: Dictionary = save_manager.call("load_game")
    _check(bool(save_manager.get("last_load_used_backup")), "save_backup_recovery", "Corrupt primary save did not recover from its backup")
    if terrain_journal != null:
        var restored_candidates: Array = terrain_journal.call("query_candidates", saved_position)
        var restored_edit: Dictionary = {}
        for candidate_value in restored_candidates:
            if String(candidate_value.get("id", "")) == "save_round_trip_raise":
                restored_edit = candidate_value
                break
        _check(not restored_edit.is_empty() and bool(restored_edit.get("active", false)), "save_restores_terrain_edit_from_backup", "Backup recovery did not restore the original active terrain edit")
        _check(is_equal_approx(float(terrain_journal.call("evaluate_displacement", saved_position)), 0.75), "save_restores_terrain_displacement", "Restored terrain journal did not reproduce its saved displacement")
    if ecosystem != null and saved_entity_id != "":
        var restored_active := false
        for active_value in ecosystem.call("get_spawned_creatures"):
            var active_creature := active_value as Node3D
            if active_creature != null and String(active_creature.get_meta("seedrift_entity_id", "")) == saved_entity_id:
                restored_active = true
                var restored_genome: Dictionary = active_creature.call("get_genome")
                _check(JSON.stringify(restored_genome) == JSON.stringify(saved_genome), "save_restores_active_genome", "Saved %s but restored %s" % [JSON.stringify(saved_genome), JSON.stringify(restored_genome)])
                break
        _check(restored_active, "save_restores_active_entity", "Dynamic active grazer was not restored from the backup save")
    if scene_grazer != null:
        _check(is_equal_approx(scene_grazer.energy, 31.0) and is_equal_approx(scene_grazer.health, 76.0) and is_equal_approx(scene_grazer.age_seconds, 210.0), "save_restores_scene_grazer_life_history", "Scene-authored grazer physiology was not restored")
        _check(JSON.stringify(scene_grazer.get_genome()) == JSON.stringify(saved_scene_genome), "save_restores_scene_grazer_genome", "Scene-authored grazer genome was not restored")
    if scene_moth != null:
        _check(is_equal_approx(scene_moth.nectar_energy, 43.0) and is_equal_approx(scene_moth.health, 29.0) and is_equal_approx(scene_moth.age_seconds, 90.0), "save_restores_scene_moth_life_history", "Scene-authored moth physiology was not restored")
    if region_simulation != null:
        _check(region_simulation.get_population(saved_region_key, &"grazer") == 17, "save_restores_region_population", "Region population was not restored by SaveManager.load_game")
    _check(resource_node.is_depleted() and resource_node.charges == 0, "save_restores_depleted_resource", "Resource depletion state was not restored from save")
    if weather_controller != null:
        _check(weather_controller.get("current_weather") == &"storm", "save_restores_weather", "Weather state was not restored from save")
        _check(absf(float(weather_controller.get("time_remaining")) - 37.0) < 0.1, "save_restores_weather_timer", "Weather duration was not restored from save")
    if region_simulation != null:
        _check(region_simulation.get_flora_population(resource_region_key, &"test_resource_flora") == 0, "save_restores_resource_flora_state", "Regional flora count did not match restored resource depletion state")
    _check(float(resource_node.get_persistence_state().get("regrow_timer", 0.0)) > 0.0, "save_restores_resource_regrow_timer", "Resource regrowth timer was not restored")

    var refreshed_save: bool = save_manager.call("save_game", _player, _inventory, {"splices": _splice_manager.get_snapshot(), "map": _game_state.call("get_map_snapshot")}, {})
    _check(refreshed_save, "save_valid_json_backup_setup", "Could not create a valid primary and backup before testing world-snapshot rejection")
    var valid_primary_payload: Dictionary = save_manager.call("_read_save_payload", "user://seedrift_save.json")
    var invalid_world: Dictionary = valid_primary_payload.get("world", {})
    var invalid_ecosystem: Dictionary = invalid_world.get("ecosystem", {})
    if invalid_ecosystem.is_empty():
        invalid_ecosystem = {"schema": 1, "entities": [], "scene_entities": []}
    var invalid_entities: Array = invalid_ecosystem.get("entities", []).duplicate(true)
    invalid_entities.append({
        "entity_id": "invalid_save_payload_entity",
        "species_id": "unsupported_species",
        "position": [0.0, 0.0, 0.0],
        "state": {},
    })
    invalid_ecosystem["entities"] = invalid_entities
    invalid_world["ecosystem"] = invalid_ecosystem
    valid_primary_payload["world"] = invalid_world
    var invalid_primary_file := FileAccess.open("user://seedrift_save.json", FileAccess.WRITE)
    if invalid_primary_file != null:
        invalid_primary_file.store_string(JSON.stringify(save_manager.call("_compact_save_value", valid_primary_payload, true)))
        invalid_primary_file.close()
    var recovered_from_invalid_world: Dictionary = save_manager.call("load_game")
    _check(not recovered_from_invalid_world.is_empty() and bool(save_manager.get("last_load_used_backup")), "save_valid_json_invalid_world_backup_recovery", "A JSON-valid but invalid world snapshot did not recover from the valid backup")

    var backup_protection_setup: bool = save_manager.call("save_game", _player, _inventory, {"splices": _splice_manager.get_snapshot(), "map": _game_state.call("get_map_snapshot")}, {})
    _check(backup_protection_setup, "save_backup_protection_setup", "Could not create a valid backup before corrupt-primary overwrite test")
    var corrupt_before_save := FileAccess.open("user://seedrift_save.json", FileAccess.WRITE)
    if corrupt_before_save != null:
        corrupt_before_save.store_string("{ corrupt primary before save")
        corrupt_before_save.close()
    var save_over_corrupt_primary: bool = save_manager.call("save_game", _player, _inventory, {"splices": _splice_manager.get_snapshot(), "map": _game_state.call("get_map_snapshot")}, {})
    _check(save_over_corrupt_primary, "save_replaces_corrupt_primary", "A corrupt primary prevented a new valid save from being written")
    var corrupt_after_save := FileAccess.open("user://seedrift_save.json", FileAccess.WRITE)
    if corrupt_after_save != null:
        corrupt_after_save.store_string("{ corrupt primary after save")
        corrupt_after_save.close()
    var preserved_backup_load: Dictionary = save_manager.call("load_game")
    _check(not preserved_backup_load.is_empty() and bool(save_manager.get("last_load_used_backup")), "save_preserves_valid_backup", "Saving over a corrupt primary overwrote the previously valid backup")

    resource_node.queue_free()
    _check(not loaded.is_empty(), "load_returns_data", "SaveManager.load_game returned no data")
    _player._restore_save(loaded)
    _check(_player.global_position.distance_to(saved_position) < 0.05, "load_restores_position", "Loaded position was %s" % _player.global_position)
    _check(_inventory.count(&"organic_unit") > 0, "load_restores_inventory", "Loaded inventory lost the sample")
    if ecosystem != null:
        ecosystem.set("population_cap", original_population_cap)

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
    var budget_enforced := DisplayServer.get_name() != "headless"
    if budget_enforced:
        _check(physics_average <= PHYSICS_BUDGET_MS, "physics_average_budget", "Average physics process %.3f ms exceeded %.3f ms" % [physics_average, PHYSICS_BUDGET_MS])
        _check(physics_worst <= PHYSICS_BUDGET_MS, "physics_worst_budget", "Worst physics process %.3f ms exceeded %.3f ms" % [physics_worst, PHYSICS_BUDGET_MS])
        _check(frame_average <= FRAME_BUDGET_MS, "frame_average_budget", "Average process %.3f ms exceeded %.3f ms" % [frame_average, FRAME_BUDGET_MS])
        _check(frame_worst <= FRAME_BUDGET_MS, "frame_worst_budget", "Worst process %.3f ms exceeded %.3f ms" % [frame_worst, FRAME_BUDGET_MS])
    else:
        for metric in [
            {"name": "physics_average_budget", "observed_ms": physics_average, "target_ms": PHYSICS_BUDGET_MS},
            {"name": "physics_worst_budget", "observed_ms": physics_worst, "target_ms": PHYSICS_BUDGET_MS},
            {"name": "frame_average_budget", "observed_ms": frame_average, "target_ms": FRAME_BUDGET_MS},
            {"name": "frame_worst_budget", "observed_ms": frame_worst, "target_ms": FRAME_BUDGET_MS},
        ]:
            _results.append({"name": metric["name"], "passed": true, "enforced": false, "status": "not_enforced_headless", "observed_ms": metric["observed_ms"], "target_ms": metric["target_ms"]})
        print("INFO: Performance targets recorded but not gated on the headless software runner.")
    _results.append({"name": "frame_budget_metrics", "passed": true, "budget_enforced": budget_enforced, "physics_average_ms": physics_average, "physics_worst_ms": physics_worst, "frame_average_ms": frame_average, "frame_worst_ms": frame_worst, "samples": _physics_samples_ms.size(), "fps": Engine.get_frames_per_second()})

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

func _test_region_key(simulation: Node, index: int) -> String:
    if simulation == null or index < 0 or index >= TEST_REGION_CELLS.size():
        return ""
    var cell: Vector2i = TEST_REGION_CELLS[index]
    var position := Vector3(-14.0 + float(cell.x) * 7.0, 0.0, -14.0 + float(cell.y) * 7.0)
    return String(simulation.call("region_key_for_position", position))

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
    if _main != null and is_instance_valid(_main):
        _main.queue_free()
    await process_frame
    await process_frame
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
