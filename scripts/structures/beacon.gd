class_name SeedriftBeacon
extends StaticBody3D

@export var structure_id: StringName = &"field_beacon"
@export var build_cost := {"signal_shard": 1, "organic_unit": 1}
var active := true

func get_interaction_prompt() -> String:
    return "Use field beacon"

func interact(actor: Node) -> void:
    if actor.has_method("set_respawn_beacon"):
        actor.set_respawn_beacon(global_transform)
    EventBus.notify("Field beacon registered as recovery point")
