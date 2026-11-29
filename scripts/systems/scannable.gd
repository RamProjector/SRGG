class_name SeedriftScannable
extends SeedriftInteractable

@export var discovery_id: StringName = &"unknown_target"
@export var display_name := "Unknown lifeform"
@export var habitat := "Bloomfields"
@export var risk := "Low"
@export var sample_item_id: StringName = &"organic_unit"
@export var scan_range := 8.0
## Sample quality (0.15..1.0) scales the analysis payout at a beacon.
@export var sample_quality := 0.7
var scanned := false

func _ready() -> void:
    interaction_id = discovery_id
    prompt = "Scan %s" % display_name
    add_to_group("scannables")

func get_scan_profile() -> Dictionary:
    return {"id": discovery_id, "display_name": display_name, "habitat": habitat, "risk": risk, "sample_item_id": sample_item_id}

func get_interaction_prompt() -> String:
    if scanned:
        return "Sample %s" % display_name
    return "Scan %s" % display_name

func interact(actor: Node) -> void:
    if actor.has_method("start_scan"):
        var organism := get_parent()
        while organism != null and not organism.is_in_group("creatures"):
            organism = organism.get_parent()
        if organism != null:
            organism.set_meta("seedrift_persistent_identity", true)
        actor.start_scan(self)
