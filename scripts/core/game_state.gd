extends Node
## Small session-level state service. Persistent save systems will be added later.

signal camera_mode_changed(mode: StringName)

var camera_mode: StringName = &"first_person"
var discovered_species: Dictionary = {}

func get_expedition_objective() -> String:
    if discovered_species.is_empty():
        return "Scan the Bloomfields grazer"
    return "Collect a biological sample"

func set_camera_mode(mode: StringName) -> void:
    if mode == camera_mode:
        return
    camera_mode = mode
    camera_mode_changed.emit(mode)

func record_discovery(species_id: StringName) -> void:
    discovered_species[String(species_id)] = true
