extends Node
## Minimal versioned save service for the first playable slice.

const SAVE_VERSION := 1
const SAVE_PATH := "user://seedrift_save.json"
const BACKUP_PATH := "user://seedrift_save.backup.json"

func save_game(player: Node, inventory: Node, progression: Dictionary, world: Dictionary) -> bool:
    var payload := {
        "save_version": SAVE_VERSION,
        "timestamp": Time.get_unix_time_from_system(),
        "player": {"transform": player.global_transform},
        "inventory": inventory.get_snapshot() if inventory != null and inventory.has_method("get_snapshot") else {},
        "progression": progression,
        "world": _world_snapshot(world),
    }
    var encoded := JSON.stringify(_sanitize(payload))
    var temp_path := SAVE_PATH + ".tmp"
    var file := FileAccess.open(temp_path, FileAccess.WRITE)
    if file == null:
        _emit_save(false)
        return false
    file.store_string(encoded)
    file.close()
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.copy_absolute(SAVE_PATH, BACKUP_PATH)
    DirAccess.rename_absolute(temp_path, SAVE_PATH)
    _emit_save(true)
    return true

func load_game() -> Dictionary:
    if not FileAccess.file_exists(SAVE_PATH):
        _emit_load(false)
        return {}
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        _emit_load(false)
        return {}
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(parsed) != TYPE_DICTIONARY or int(parsed.get("save_version", 0)) > SAVE_VERSION:
        _emit_load(false)
        return {}
    _restore_world_snapshot(parsed.get("world", {}))
    _emit_load(true)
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
