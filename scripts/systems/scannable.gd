class_name SeedriftScannable
extends SeedriftInteractable

@export var discovery_id: StringName = &"unknown_target"
@export var display_name := "Unknown lifeform"
@export var habitat := "Bloomfields"
@export var risk := "Low"
@export var sample_item_id: StringName = &"organic_unit"
@export var scan_range := 8.0
## Optional spatial sting played when this target is scanned / sampled. Lets a
## fungus puff or a creature reaction fire without the expedition controller
## knowing anything about the specific species.
@export var scan_sound: StringName = &""
@export var sample_sound: StringName = &""
var scanned := false

func _ready() -> void:
    interaction_id = discovery_id
    prompt = "Scan %s" % display_name

func get_scan_profile() -> Dictionary:
    return {"id": discovery_id, "display_name": display_name, "habitat": habitat, "risk": risk, "sample_item_id": sample_item_id}

func interact(actor: Node) -> void:
    if actor.has_method("start_scan"):
        actor.start_scan(self)

func play_scan_sound() -> void:
    if scan_sound != &"":
        AudioDirector.play(scan_sound, global_position)

func play_sample_sound() -> void:
    if sample_sound != &"":
        AudioDirector.play(sample_sound, global_position)
