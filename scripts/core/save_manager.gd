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
        "world": world,
    }
    var encoded := JSON.stringify(_sanitize(payload))
    var temp_path := SAVE_PATH + ".tmp"
    var file := FileAccess.open(temp_path, FileAccess.WRITE)
    if file == null:
        EventBus.save_completed.emit(false)
        return false
    file.store_string(encoded)
    file.close()
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.copy_absolute(SAVE_PATH, BACKUP_PATH)
    DirAccess.rename_absolute(temp_path, SAVE_PATH)
    EventBus.save_completed.emit(true)
    return true

func load_game() -> Dictionary:
    if not FileAccess.file_exists(SAVE_PATH):
        EventBus.load_completed.emit(false)
        return {}
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        EventBus.load_completed.emit(false)
        return {}
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(parsed) != TYPE_DICTIONARY or int(parsed.get("save_version", 0)) > SAVE_VERSION:
        EventBus.load_completed.emit(false)
        return {}
    EventBus.load_completed.emit(true)
    return parsed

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
