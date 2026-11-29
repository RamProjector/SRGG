extends Node
## Minimal versioned save service for the first playable slice.

const SAVE_VERSION := 1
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
    var parsed := _read_save_payload(SAVE_PATH)
    if parsed.is_empty():
        parsed = _read_save_payload(BACKUP_PATH)
        if parsed.is_empty():
            _emit_load(false)
            return {}
        last_load_used_backup = true
        DirAccess.copy_absolute(ProjectSettings.globalize_path(BACKUP_PATH), ProjectSettings.globalize_path(SAVE_PATH))
    _restore_world_snapshot(parsed.get("world", {}))
    _emit_load(true)
    return parsed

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
    var region_simulation := get_node_or_null("/root/RegionSimulation")
    if region_simulation != null and region_simulation.has_method("snapshot"):
        snapshot["region_simulation"] = region_simulation.call("snapshot")
    var ecosystem := get_tree().get_first_node_in_group("ecosystem")
    if ecosystem != null and ecosystem.has_method("get_snapshot"):
        snapshot["ecosystem"] = ecosystem.call("get_snapshot")
    var resource_states := {}
    for resource_node in get_tree().get_nodes_in_group("resource_nodes"):
        if not is_instance_valid(resource_node) or not resource_node.has_method("get_persistence_state"):
            continue
        resource_states[String(resource_node.get_path())] = resource_node.call("get_persistence_state")
    snapshot["resource_nodes"] = resource_states
    var weather_controller := get_node_or_null("/root/WeatherController")
    if weather_controller != null and weather_controller.has_method("get_snapshot"):
        snapshot["weather"] = weather_controller.call("get_snapshot")
    return snapshot

func _restore_world_snapshot(world: Dictionary) -> void:
    var region_snapshot: Variant = world.get("region_simulation", {})
    if typeof(region_snapshot) == TYPE_DICTIONARY and not region_snapshot.is_empty():
        var region_simulation := get_node_or_null("/root/RegionSimulation")
        if region_simulation != null and region_simulation.has_method("restore"):
            region_simulation.call("restore", region_snapshot)
    var ecosystem_snapshot: Variant = world.get("ecosystem", {})
    var ecosystem := get_tree().get_first_node_in_group("ecosystem")
    print("SAVE_MANAGER_ECOSYSTEM_RESTORE: keys=", ecosystem_snapshot.keys() if typeof(ecosystem_snapshot) == TYPE_DICTIONARY else [], " scenes=", ecosystem_snapshot.get("scene_entities", []).size() if typeof(ecosystem_snapshot) == TYPE_DICTIONARY else -1, " target=", str(ecosystem))
    if typeof(ecosystem_snapshot) == TYPE_DICTIONARY and not ecosystem_snapshot.is_empty() and ecosystem != null and ecosystem.has_method("restore_snapshot"):
        ecosystem.call("restore_snapshot", ecosystem_snapshot)
    var resource_states: Variant = world.get("resource_nodes", {})
    if typeof(resource_states) != TYPE_DICTIONARY:
        return
    for node_path in resource_states:
        if typeof(resource_states[node_path]) != TYPE_DICTIONARY:
            continue
        var resource_node := get_node_or_null(NodePath(String(node_path)))
        if resource_node != null and resource_node.has_method("restore_persistence_state"):
            resource_node.call("restore_persistence_state", resource_states[node_path])
    var weather_snapshot: Variant = world.get("weather", {})
    var weather_controller := get_node_or_null("/root/WeatherController")
    if typeof(weather_snapshot) == TYPE_DICTIONARY and weather_controller != null and weather_controller.has_method("restore"):
        weather_controller.call("restore", weather_snapshot)
