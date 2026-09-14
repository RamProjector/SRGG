class_name SeedriftBeacon
extends StaticBody3D

@export var structure_id: StringName = &"field_beacon"
@export var build_cost := {"signal_shard": 1, "organic_unit": 1}
var active := true

func _ready() -> void:
    add_to_group("field_beacons")

func get_interaction_prompt() -> String:
    if not GameState.resonance_map_crafted:
        return "Craft Resonance Map  [2 shards]"
    return "Use field beacon"

func interact(actor: Node) -> void:
    if not GameState.resonance_map_crafted and actor.has_node("Inventory"):
        var inventory := actor.get_node("Inventory") as SeedriftInventory
        if inventory.count(&"signal_shard") < 2:
            EventBus.notify("Need 2 signal shards to craft the Resonance Map", &"warning")
            return
        inventory.remove_item(&"signal_shard", 2)
        GameState.craft_resonance_map()
    if actor.has_method("set_respawn_beacon"):
        actor.set_respawn_beacon(global_transform)
    EventBus.notify("Field beacon registered as recovery point")
