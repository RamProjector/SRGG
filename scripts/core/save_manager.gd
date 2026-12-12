extends Node
## Minimal versioned save service for the first playable slice.

const PlanetSampler = preload("res://scripts/world/planet_sampler.gd")
const TerrainEditJournal = preload("res://scripts/world/terrain_edit_journal.gd")
const SAVE_VERSION := 4
const WORLD_GENERATION_VERSION := PlanetSampler.CURRENT_GENERATION_VERSION
const SAVE_PATH := "user://seedrift_save.json"
const BACKUP_PATH := "user://seedrift_save.backup.json"

# Stable compact aliases for repeated structural save keys. These are part of
# save schema 4; dynamic user/species/resource identifiers remain unchanged.
# Runtime dictionaries are expanded on load, so gameplay code never handles
# compact aliases directly.
const SAVE_KEY_CODES := {
    "player": "~a", "transform": "~b", "origin": "~c", "x": "~d", "y": "~e", "z": "~f",
    "inventory": "~g", "progression": "~h", "world": "~i", "ecosystem": "~j",
    "region_simulation": "~k", "resource_nodes": "~l", "world_definition": "~m",
    "generation_version": "~n", "planet_seed": "~o", "planet_radius": "~p",
    "world_half_extent": "~q", "wrap_margin": "~r", "weather": "~s",
    "schema": "~t", "region_size": "~u", "simulation_clock": "~v",
    "round_robin_cursor": "~w", "region_order": "~x", "next_entity_serial": "~y",
    "max_dormant_entity_records": "~z", "dormant_entities": "~A", "regions": "~B",
    "region_key": "~C", "moisture": "~D", "base_moisture": "~E", "biome_id": "~F",
    "biomass": "~G", "temperature": "~H", "temperature_baseline": "~I",
    "surface_material": "~J", "soil_porosity": "~K", "runoff_slope_proxy": "~L",
    "water_storage_mm": "~M", "surface_water_mm": "~N", "surface_ice_mm": "~O",
    "elevation_baseline": "~P", "drainage_target": "~Q", "groundwater_storage_mm": "~R",
    "populations": "~S", "flora_populations": "~T", "seed_bank": "~U",
    "flora_growth_remainder": "~V", "fauna_growth_remainder": "~W",
    "fauna_mortality_remainder": "~X", "gene_pools": "~Y", "grazing_debt": "~Z",
    "predation_debt": "~0", "nectar_reserve": "~1", "fungal_populations": "~2",
    "fungal_spore_bank": "~3", "fungal_growth_remainder": "~4", "fungal_biomass": "~5",
    "detritus": "~6", "nutrient_reserve": "~7", "soil_microbe_biomass": "~8",
    "decomposer_respiration": "~9", "detritivore_respiration": "~aa",
    "hydrology_precipitation_mm": "~ab", "hydrology_infiltration_mm": "~ac",
    "hydrology_surface_infiltration_mm": "~ad", "hydrology_percolation_mm": "~ae",
    "hydrology_baseflow_mm": "~af", "hydrology_runoff_mm": "~ag",
    "hydrology_evapotranspiration_mm": "~ah", "hydrology_groundwater_overflow_mm": "~ai",
    "hydrology_freezing_mm": "~aj", "hydrology_melting_mm": "~ak",
    "hydrology_ice_sublimation_mm": "~al", "hydrology_surface_water_added_mm": "~am",
    "hydrology_surface_water_removed_mm": "~an", "hydrology_surface_water_overflow_mm": "~ao",
    "hydrology_snowfall_mm": "~ap", "hydrology_snow_overflow_mm": "~aq",
    "hydrology_routed_mm": "~ar", "hydrology_routed_in_mm": "~as",
    "hydrology_exported_mm": "~at", "simulated_seconds": "~au", "time_debt": "~av",
    "time_debt_discarded": "~aw", "update_count": "~ax", "last_simulation_clock": "~ay",
    "genome": "~az", "health": "~b0", "energy": "~b1", "age": "~b2",
    "survival": "~ba", "oxygen_reserve_seconds": "~bb", "oxygen_partial_pressure_kpa": "~bc",
    "position": "~b3", "velocity": "~b4", "entity_id": "~b5", "species": "~b6"
}

const BIOME_VALUE_CODES := {
    "bloomfields": "@b0", "fungal_wetland": "@b1", "relay_scar": "@b2",
    "twilight_ridge": "@b3", "crystal_canopy": "@b4", "ember_mire": "@b5",
    "saltwind_dunes": "@b6", "aurora_tundra": "@b7", "tidewater_expanse": "@b8",
    "deepsea_shelf": "@b9", "hollowroot_caverns": "@ba", "crystal_grotto": "@bb"
}
const SURFACE_MATERIAL_VALUE_CODES := {
    "organic": "@m0", "dry_soil": "@m1", "wet_soil": "@m2", "stone": "@m3",
    "crystal": "@m4", "metal": "@m5", "water": "@m6", "ice": "@m7"
}

var _save_key_names: Dictionary = {}

var last_load_used_backup := false

func save_game(player: Node, inventory: Node, progression: Dictionary, world: Dictionary) -> bool:
    if player == null:
        _emit_save(false)
        return false
    var payload := {
        "save_version": SAVE_VERSION,
        "timestamp": Time.get_unix_time_from_system(),
        "player": {"transform": player.global_transform, "survival": player.call("get_survival_snapshot") if player.has_method("get_survival_snapshot") else {}},
        "inventory": inventory.get_snapshot() if inventory != null and inventory.has_method("get_snapshot") else {},
        "progression": progression,
        "world": _world_snapshot(world),
    }
    var encoded := JSON.stringify(_compact_save_value(_sanitize(payload), true))
    var temp_absolute := ProjectSettings.globalize_path(SAVE_PATH + ".tmp")
    var save_absolute := ProjectSettings.globalize_path(SAVE_PATH)
    var backup_absolute := ProjectSettings.globalize_path(BACKUP_PATH)
    var file := FileAccess.open(SAVE_PATH + ".tmp", FileAccess.WRITE)
    if file == null:
        _emit_save(false)
        return false
    file.store_string(encoded)
    var write_error := file.get_error()
    file.close()
    if write_error != OK:
        DirAccess.remove_absolute(temp_absolute)
        _emit_save(false)
        return false
    if FileAccess.file_exists(SAVE_PATH):
        var previous_payload := _read_save_payload(SAVE_PATH)
        var previous_world: Variant = previous_payload.get("world", {})
        var previous_is_valid := not previous_payload.is_empty() and typeof(previous_world) == TYPE_DICTIONARY and _validate_world_snapshot(previous_world)
        if previous_is_valid:
            var backup_error := DirAccess.copy_absolute(save_absolute, backup_absolute)
            if backup_error != OK:
                DirAccess.remove_absolute(temp_absolute)
                _emit_save(false)
                return false
    var rename_error := DirAccess.rename_absolute(temp_absolute, save_absolute)
    if rename_error != OK:
        DirAccess.remove_absolute(temp_absolute)
        _emit_save(false)
        return false
    _emit_save(true)
    return true

func load_game() -> Dictionary:
    last_load_used_backup = false
    var primary := _read_save_payload(SAVE_PATH)
    if not primary.is_empty():
        var primary_world: Variant = primary.get("world", {})
        if typeof(primary_world) == TYPE_DICTIONARY and _restore_world_snapshot(primary_world):
            _emit_load(true)
            return primary

    var backup := _read_save_payload(BACKUP_PATH)
    if not backup.is_empty():
        var backup_world: Variant = backup.get("world", {})
        if typeof(backup_world) == TYPE_DICTIONARY and _restore_world_snapshot(backup_world):
            last_load_used_backup = true
            DirAccess.copy_absolute(ProjectSettings.globalize_path(BACKUP_PATH), ProjectSettings.globalize_path(SAVE_PATH))
            _emit_load(true)
            return backup

    _emit_load(false)
    return {}

func _read_save_payload(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {}
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return {}
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(parsed) != TYPE_DICTIONARY:
        return {}
    var version := int(parsed.get("save_version", 0))
    if version <= 0 or version > SAVE_VERSION:
        return {}
    if version >= 4:
        parsed = _expand_save_value(parsed, true)
    return parsed

func _compact_save_value(value: Variant, root_dictionary: bool = false) -> Variant:
    if value is Dictionary:
        var compacted := {}
        for key in value:
            var key_text := str(key)
            var stored_key: Variant = key_text
            if not root_dictionary and SAVE_KEY_CODES.has(key_text):
                stored_key = SAVE_KEY_CODES[key_text]
            elif not root_dictionary and key_text.begins_with("~"):
                # Escape user-defined keys that occupy the compact alias namespace.
                stored_key = "~!" + key_text
            var child_value: Variant = value[key]
            if not root_dictionary and key_text == "biome_id":
                child_value = _compact_registry_value(child_value, BIOME_VALUE_CODES)
            elif not root_dictionary and key_text == "surface_material":
                child_value = _compact_registry_value(child_value, SURFACE_MATERIAL_VALUE_CODES)
            compacted[stored_key] = _compact_save_value(child_value, false)
        return compacted
    if value is Array:
        var compacted_array: Array = []
        compacted_array.resize(value.size())
        for index in value.size():
            compacted_array[index] = _compact_save_value(value[index], false)
        return compacted_array
    return value

func _expand_save_value(value: Variant, root_dictionary: bool = false) -> Variant:
    if value is Dictionary:
        if _save_key_names.is_empty():
            for original_key in SAVE_KEY_CODES:
                _save_key_names[String(SAVE_KEY_CODES[original_key])] = original_key
        var expanded := {}
        for key in value:
            var key_text := str(key)
            var restored_key: Variant = key_text
            if not root_dictionary and _save_key_names.has(key_text):
                restored_key = _save_key_names[key_text]
            elif not root_dictionary and key_text.begins_with("~!"):
                restored_key = key_text.substr(2)
            var child_value: Variant = value[key]
            if not root_dictionary and restored_key == "biome_id":
                child_value = _expand_registry_value(child_value, BIOME_VALUE_CODES)
            elif not root_dictionary and restored_key == "surface_material":
                child_value = _expand_registry_value(child_value, SURFACE_MATERIAL_VALUE_CODES)
            expanded[restored_key] = _expand_save_value(child_value, false)
        return expanded
    if value is Array:
        var expanded_array: Array = []
        expanded_array.resize(value.size())
        for index in value.size():
            expanded_array[index] = _expand_save_value(value[index], false)
        return expanded_array
    return value

func _compact_registry_value(value: Variant, codes: Dictionary) -> Variant:
    var value_key := str(value)
    return codes[value_key] if codes.has(value_key) else value

func _expand_registry_value(value: Variant, codes: Dictionary) -> Variant:
    for original_value in codes:
        if codes[original_value] == value:
            return original_value
    return value

func _emit_save(success: bool) -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.emit_signal("save_completed", success)

func _emit_load(success: bool) -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.emit_signal("load_completed", success)

func _sanitize(value):
    if value is Transform3D:
        return {"origin": {"x": value.origin.x, "y": value.origin.y, "z": value.origin.z}}
    if value is Dictionary:
        var result := {}
        for key in value:
            result[str(key)] = _sanitize(value[key])
        return result
    if value is Array:
        return value.map(_sanitize)
    return value

func _world_snapshot(world: Dictionary) -> Dictionary:
    var snapshot := world.duplicate(true)
    var ecosystem := get_tree().get_first_node_in_group("ecosystem")
    if ecosystem != null and ecosystem.has_method("get_snapshot"):
        snapshot["ecosystem"] = ecosystem.call("get_snapshot")
    var region_simulation := get_node_or_null("/root/RegionSimulation")
    if region_simulation != null and region_simulation.has_method("snapshot"):
        snapshot["region_simulation"] = region_simulation.call("snapshot")
    var resource_states := {}
    for resource_node in get_tree().get_nodes_in_group("resource_nodes"):
        if not is_instance_valid(resource_node):
            continue
        var state: Variant = {}
        if resource_node.has_method("get_persistence_delta"):
            state = resource_node.call("get_persistence_delta")
        elif resource_node.has_method("get_persistence_state"):
            state = resource_node.call("get_persistence_state")
        if typeof(state) == TYPE_DICTIONARY and not state.is_empty():
            var resource_key := String(resource_node.call("get_persistent_id")) if resource_node.has_method("get_persistent_id") else String(resource_node.get_path())
            resource_states[resource_key] = state
    snapshot["resource_nodes"] = resource_states
    var planetary_world := get_tree().get_first_node_in_group("planetary_world")
    if planetary_world != null:
        snapshot["world_definition"] = {
            "generation_version": int(planetary_world.get("generation_version")),
            "planet_seed": int(planetary_world.get("planet_seed")),
            "planet_radius": float(planetary_world.get("planet_radius")),
            "world_half_extent": float(planetary_world.get("world_half_extent")),
            "wrap_margin": float(planetary_world.get("wrap_margin")),
        }
    if planetary_world != null:
        var terrain_journal: Variant = planetary_world.get("terrain_edit_journal")
        if terrain_journal != null and terrain_journal.has_method("snapshot"):
            snapshot["terrain_edits"] = terrain_journal.call("snapshot")
    var weather_controller := get_node_or_null("/root/WeatherController")
    if weather_controller != null and weather_controller.has_method("get_snapshot"):
        snapshot["weather"] = weather_controller.call("get_snapshot")
    var atmosphere_controller := get_node_or_null("/root/AtmosphereController")
    if atmosphere_controller != null and atmosphere_controller.has_method("get_snapshot"):
        snapshot["atmosphere"] = atmosphere_controller.call("get_snapshot")
    return snapshot

func _validate_world_snapshot(world: Dictionary) -> bool:
    var world_definition: Variant = world.get("world_definition", {})
    if typeof(world_definition) != TYPE_DICTIONARY:
        return false
    if not world_definition.is_empty():
        var planetary_world := get_tree().get_first_node_in_group("planetary_world")
        if planetary_world == null or not planetary_world.has_method("validate_world_definition"):
            return false
        if not bool(planetary_world.call("validate_world_definition", world_definition, WORLD_GENERATION_VERSION)):
            return false

    if world.has("terrain_edits"):
        var terrain_snapshot: Variant = world.get("terrain_edits")
        if typeof(terrain_snapshot) != TYPE_DICTIONARY:
            return false
        var terrain_probe: RefCounted = TerrainEditJournal.new()
        if not bool(terrain_probe.call("restore", terrain_snapshot)):
            return false
        var terrain_world := get_tree().get_first_node_in_group("planetary_world")
        if terrain_world == null or terrain_world.get("terrain_edit_journal") == null:
            return false
    var region_snapshot: Variant = world.get("region_simulation", {})
    if typeof(region_snapshot) != TYPE_DICTIONARY:
        return false
    if not region_snapshot.is_empty():
        var region_probe: Node = load("res://scripts/systems/region_simulation.gd").new()
        var region_valid := bool(region_probe.call("restore", region_snapshot))
        region_probe.free()
        if not region_valid:
            return false
        var region_simulation := get_node_or_null("/root/RegionSimulation")
        if region_simulation == null or not region_simulation.has_method("restore"):
            return false

    var ecosystem_snapshot: Variant = world.get("ecosystem", {})
    if typeof(ecosystem_snapshot) != TYPE_DICTIONARY:
        return false
    if not ecosystem_snapshot.is_empty():
        var ecosystem := get_tree().get_first_node_in_group("ecosystem")
        if ecosystem == null or not ecosystem.has_method("validate_snapshot"):
            return false
        if not bool(ecosystem.call("validate_snapshot", ecosystem_snapshot)):
            return false

    var resource_states: Variant = world.get("resource_nodes", {})
    if typeof(resource_states) != TYPE_DICTIONARY:
        return false
    for resource_key in resource_states:
        if typeof(resource_key) != TYPE_STRING or typeof(resource_states[resource_key]) != TYPE_DICTIONARY:
            return false
        # Older saves used scene paths; new stable resource IDs are resolved
        # against the live resource group during restore.
        if String(resource_key).begins_with("resource:"):
            continue
        var resource_node := get_node_or_null(NodePath(String(resource_key)))
        if resource_node != null and not resource_node.has_method("restore_persistence_state"):
            return false

    var weather_snapshot: Variant = world.get("weather", {})
    if typeof(weather_snapshot) != TYPE_DICTIONARY:
        return false
    if not weather_snapshot.is_empty():
        var weather_controller := get_node_or_null("/root/WeatherController")
        if weather_controller == null or not weather_controller.has_method("validate_snapshot") or not weather_controller.has_method("restore"):
            return false
        if not bool(weather_controller.call("validate_snapshot", weather_snapshot)):
            return false

    var atmosphere_snapshot: Variant = world.get("atmosphere", {})
    if typeof(atmosphere_snapshot) != TYPE_DICTIONARY:
        return false
    if not atmosphere_snapshot.is_empty():
        var atmosphere_controller := get_node_or_null("/root/AtmosphereController")
        if atmosphere_controller == null or not atmosphere_controller.has_method("validate_snapshot") or not atmosphere_controller.has_method("restore"):
            return false
        if not bool(atmosphere_controller.call("validate_snapshot", atmosphere_snapshot)):
            return false
    return true

func _restore_world_snapshot(world: Dictionary) -> bool:
    if not _validate_world_snapshot(world):
        return false

    var world_definition: Dictionary = world.get("world_definition", {})
    if not world_definition.is_empty():
        var planetary_world := get_tree().get_first_node_in_group("planetary_world")
        if planetary_world == null or not bool(planetary_world.call("apply_world_definition", world_definition)):
            return false

    var planetary_world_for_edits := get_tree().get_first_node_in_group("planetary_world")
    if planetary_world_for_edits != null:
        var terrain_journal: Variant = planetary_world_for_edits.get("terrain_edit_journal")
        if terrain_journal != null and terrain_journal.has_method("restore"):
            var empty_terrain_journal: RefCounted = TerrainEditJournal.new()
            var terrain_snapshot: Dictionary = world.get("terrain_edits", empty_terrain_journal.call("snapshot"))
            if not bool(terrain_journal.call("restore", terrain_snapshot)):
                return false

    var region_snapshot: Dictionary = world.get("region_simulation", {})
    if not region_snapshot.is_empty():
        var region_simulation := get_node_or_null("/root/RegionSimulation")
        if region_simulation == null or not bool(region_simulation.call("restore", region_snapshot)):
            return false

    var ecosystem_snapshot: Dictionary = world.get("ecosystem", {})
    if not ecosystem_snapshot.is_empty():
        var ecosystem := get_tree().get_first_node_in_group("ecosystem")
        if ecosystem == null or not bool(ecosystem.call("restore_snapshot", ecosystem_snapshot)):
            return false

    var resource_states: Dictionary = world.get("resource_nodes", {})
    for resource_node in get_tree().get_nodes_in_group("resource_nodes"):
        if not is_instance_valid(resource_node) or not resource_node.has_method("restore_persistence_state"):
            continue
        var node_path := String(resource_node.get_path())
        var persistent_id := String(resource_node.call("get_persistent_id")) if resource_node.has_method("get_persistent_id") else node_path
        var delta: Dictionary = resource_states.get(persistent_id, resource_states.get(node_path, {}))
        # Reset omitted entries to deterministic scene defaults before applying
        # the sparse delta, otherwise a second load can retain stale mutations.
        resource_node.call("restore_persistence_state", delta)

    var weather_snapshot: Dictionary = world.get("weather", {})
    if not weather_snapshot.is_empty():
        var weather_controller := get_node_or_null("/root/WeatherController")
        weather_controller.call("restore", weather_snapshot)
    var atmosphere_snapshot: Dictionary = world.get("atmosphere", {})
    if not atmosphere_snapshot.is_empty():
        var atmosphere_controller := get_node_or_null("/root/AtmosphereController")
        atmosphere_controller.call("restore", atmosphere_snapshot)
    return true
