class_name SeedriftBeacon
extends StaticBody3D
## Field beacon. Registers a recovery point and crafts the Resonance Map.
##
## Audio: a looping spatial hum (owned by the AudioDirector, not this node) plus
## an activation sting when the beacon is used.

@export var structure_id: StringName = &"field_beacon"
@export var build_cost := {"signal_shard": 1, "organic_unit": 1}
var active := true
var _hum_voice := -1

func _ready() -> void:
	add_to_group("field_beacons")
	_hum_voice = AudioDirector.play_loop(&"SFX/Structure/Beacon_Hum", global_position)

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
		AudioDirector.play_2d(&"UI/Confirm")
	if actor.has_method("set_respawn_beacon"):
		actor.set_respawn_beacon(global_transform)
	AudioDirector.play(&"SFX/Structure/Beacon_Activate", global_position)
	_notify("Field beacon registered as recovery point")

func _exit_tree() -> void:
	if _hum_voice >= 0:
		AudioDirector.stop_voice(_hum_voice)
		_hum_voice = -1

func _notify(message: String, severity: StringName = &"info") -> void:
	var event_bus := get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.call("notify", message, severity)
