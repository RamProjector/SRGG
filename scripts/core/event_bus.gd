extends Node
## Typed cross-system signals; presentation observes these without owning rules.

signal target_scan_started(target_id: StringName)
signal target_scan_completed(target_id: StringName, quality: float)
signal sample_started(target_id: StringName)
signal sample_completed(target_id: StringName, item_id: StringName, quality: float)
signal sample_cancelled(target_id: StringName)
signal inventory_changed(snapshot: Dictionary)
signal resource_changed(item_id: StringName, amount: int)
signal structure_placed(structure_id: StringName)
signal notification_requested(message: String, severity: StringName)
signal save_completed(success: bool)
signal load_completed(success: bool)
signal ui_sound_requested(event_id: StringName)

func notify(message: String, severity: StringName = &"info") -> void:
    notification_requested.emit(message, severity)
