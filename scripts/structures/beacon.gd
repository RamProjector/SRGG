class_name SeedriftBeacon
extends StaticBody3D

@export var structure_id: StringName = &"field_beacon"
@export var build_cost := {"signal_shard": 1, "organic_unit": 1}
var active := true

func _ready() -> void:
    add_to_group("field_beacons")

func get_interaction_prompt() -> String:
    var game_state := get_node_or_null("/root/GameState")
    if game_state != null and not bool(game_state.get("resonance_map_crafted")):
        return "Craft Resonance Map  [2 shards]"
    return "Use field beacon / Craft oxygen canister (1 shard + 1 organic)"

func interact(actor: Node) -> void:
    var game_state := get_node_or_null("/root/GameState")
    if game_state != null and not bool(game_state.get("resonance_map_crafted")) and actor.has_node("Inventory"):
        var inventory := actor.get_node("Inventory") as SeedriftInventory
        if inventory.count(&"signal_shard") < 2:
            _notify("Need 2 signal shards to craft the Resonance Map", &"warning")
            return
        inventory.remove_item(&"signal_shard", 2)
        game_state.call("craft_resonance_map")
    if actor.has_node("Inventory"):
        var inventory := actor.get_node("Inventory") as SeedriftInventory
        if inventory.count(&"signal_shard") >= 1 and inventory.count(&"organic_unit") >= 1:
            # Add first so a full inventory never consumes crafting materials.
            if inventory.add_item(&"oxygen_canister", 1, 0.5, 5) == 1:
                inventory.remove_item(&"signal_shard", 1)
                inventory.remove_item(&"organic_unit", 1)
                _notify("Crafted oxygen canister")
    if actor.has_method("set_respawn_beacon"):
        actor.set_respawn_beacon(global_transform)
    _notify("Field beacon registered as recovery point")

func _notify(message: String, severity: StringName = &"info") -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", message, severity)
