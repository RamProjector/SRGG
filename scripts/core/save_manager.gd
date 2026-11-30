extends Node
## Minimal versioned save service for the first playable slice.

const PlanetSampler = preload("res://scripts/world/planet_sampler.gd")
const SAVE_VERSION := 2
const WORLD_GENERATION_VERSION := PlanetSampler.CURRENT_GENERATION_VERSION
const SAVE_PATH := "user://seedrift_save.json"
const BACKUP_PATH := "user://seedrift_save.backup.json"

var last_load_used_backup := false

func save_game(player: Node, inventory: Node, progression: Dictionary, world: Dictionary) -> bool:
    if player == null:
        _emit_save(false)
        return false
    var payload := {
        "save_version": SAVE_VERSION,
        "timestamp": Time.get_unix_time_from_system(),
        "player": {"transform": player.global_transform},
        "inventory": inventory.get_snapshot() if inventory != null and inventory.has_method("get_snapshot") else {},
        "progression": progression,
        "world": _world_snapshot(world),
    }
    var encoded := JSON.stringify(_sanitize(payload))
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
    return parsed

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
    var weather_controller := get_node_or_null("/root/WeatherController")
    if weather_controller != null and weather_controller.has_method("get_snapshot"):
        snapshot["weather"] = weather_controller.call("get_snapshot")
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
    return true

func _restore_world_snapshot(world: Dictionary) -> bool:
    if not _validate_world_snapshot(world):
        return false

    var world_definition: Dictionary = world.get("world_definition", {})
    if not world_definition.is_empty():
        var planetary_world := get_tree().get_first_node_in_group("planetary_world")
        if planetary_world == null or not bool(planetary_world.call("apply_world_definition", world_definition)):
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
    return true
