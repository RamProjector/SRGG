class_name SeedriftBeacon
extends StaticBody3D
## Field beacon — the bank point, respawn point and tier origin (M3/M6/M9).
##
## Interacting with a beacon:
##   1. ANALYZES all carried samples, consuming them and converting to RD
##      (the sink that closes the core loop).
##   2. Registers the beacon as the player's recovery point.
##   3. Lets the player spend RD on splice tiers and tool blueprints.
##
## Audio: a looping spatial hum plus an activation sting when used.

@export var structure_id: StringName = &"field_beacon"
@export var safe_radius := 15.0
var active := true
var _hum_voice := -1

func _ready() -> void:
	add_to_group("field_beacons")
	_hum_voice = SeedriftAudio.singleton.play_loop(&"SFX/Structure/Beacon_Hum", global_position)

func get_interaction_prompt() -> String:
	var inventory := _player_inventory()
	if inventory != null and _carried_sample_count(inventory) > 0:
		return "Analyze samples  [E]"
	return "Use field beacon  [E]"

func interact(actor: Node) -> void:
	if actor.has_method("set_respawn_beacon"):
		actor.set_respawn_beacon(global_transform)
	var inventory := _inventory_of(actor)
	var ledger := get_node_or_null("/root/ResearchLedger")
	if inventory != null and ledger != null:
		var tier := 1
		var ecosystem := get_node_or_null("/root/Ecosystem")
		if ecosystem != null and ecosystem.has_method("tier_at"):
			tier = int(ecosystem.call("tier_at", global_position))
		var summary: Dictionary = ledger.call("analyze_samples", inventory, tier)
		if int(summary.get("analyzed", 0)) > 0:
			SeedriftAudio.singleton.play(&"SFX/Structure/Beacon_Activate", global_position)
			_notify("Analyzed %d samples  •  +%d RD" % [int(summary["analyzed"]), int(summary["rd"])], &"success")
		else:
			_notify("Field beacon registered as recovery point")
	else:
		_notify("Field beacon registered as recovery point")

func _player_inventory() -> Node:
	var player := get_tree().get_first_node_in_group("player")
	return _inventory_of(player)

func _inventory_of(actor: Node) -> Node:
	if actor == null:
		return null
	return actor.get_node_or_null("Inventory")

func _carried_sample_count(inventory: Node) -> int:
	if inventory == null or not inventory.has_method("get_snapshot"):
		return 0
	var snapshot: Dictionary = inventory.get_snapshot()
	var total := 0
	for slot in snapshot.get("slots", []):
		if int(slot.get("amount", 0)) > 0 and str(slot.get("item_id", "")) != "":
			total += int(slot["amount"])
	return total

func _exit_tree() -> void:
	if _hum_voice >= 0:
		SeedriftAudio.singleton.stop_voice(_hum_voice)
		_hum_voice = -1

func _notify(message: String, severity: StringName = &"info") -> void:
	var event_bus := get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.call("notify", message, severity)
