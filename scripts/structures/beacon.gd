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
    return "Use field beacon"

func interact(actor: Node) -> void:
    var game_state := get_node_or_null("/root/GameState")
    if game_state != null and not bool(game_state.get("resonance_map_crafted")) and actor.has_node("Inventory"):
        var inventory := actor.get_node("Inventory") as SeedriftInventory
        if inventory.count(&"signal_shard") < 2:
            _notify("Need 2 signal shards to craft the Resonance Map", &"warning")
            return
        inventory.remove_item(&"signal_shard", 2)
        game_state.call("craft_resonance_map")
    if actor.has_method("set_respawn_beacon"):
        actor.set_respawn_beacon(global_transform)
    # Surface the structure to the narrative layer so a beat can respond to it.
    _emit_structure_placed()
    _notify("Field beacon registered as recovery point")

func _emit_structure_placed() -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null and event_bus.has_signal("structure_placed"):
        event_bus.emit_signal("structure_placed", structure_id)

func _notify(message: String, severity: StringName = &"info") -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", message, severity)
