class_name SeedriftScannable
extends SeedriftInteractable

@export var discovery_id: StringName = &"unknown_target"
@export var display_name := "Unknown lifeform"
@export var habitat := "Bloomfields"
@export var risk := "Low"
@export var sample_item_id: StringName = &"organic_unit"
@export var scan_range := 8.0
## Sample quality (0.15..1.0) scales the analysis payout at a beacon.
@export_range(0.15, 1.0, 0.01) var sample_quality := 0.7
var scanned := false

func _ready() -> void:
    interaction_id = discovery_id
    prompt = "Scan %s" % display_name
    add_to_group("scannables")

func get_scan_profile() -> Dictionary:
    return {"id": discovery_id, "display_name": display_name, "habitat": habitat, "risk": risk, "sample_item_id": sample_item_id, "sample_quality": sample_quality}

func get_interaction_prompt() -> String:
    if scanned:
        return "Sample %s" % display_name
    return "Scan %s" % display_name

func interact(actor: Node) -> void:
    if actor.has_method("start_scan"):
        actor.start_scan(self)
