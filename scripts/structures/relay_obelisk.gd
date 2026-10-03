class_name SeedriftRelayObelisk
extends StaticBody3D
## The Relay Obelisk — the end-state structure (design doc 03, M9 + win state).
##
## It sits far from the spawn beacon (T3+), so reaching it requires leaving the
## starting biome, surviving the hazard ramp, and banking enough research to
## satisfy the activation requirements. Activating it wins the expedition.

@export var structure_id: StringName = &"relay_obelisk"
@export var interaction_range := 4.0

var _activated := false
var _pulse := 0.0
var _glow: OmniLight3D

func _ready() -> void:
	add_to_group("relay_obelisks")
	_glow = get_node_or_null("Glow") as OmniLight3D

func _process(delta: float) -> void:
	_pulse += delta
	if _glow != null:
		var base := 2.4 if _activated else 0.9
		_glow.light_energy = base + sin(_pulse * 2.0) * 0.35

func get_interaction_prompt() -> String:
	if _activated:
		return "Relay online"
	var ledger := get_node_or_null("/root/ResearchLedger")
	if ledger == null:
		return "Activate Relay Obelisk"
	return "Activate Relay Obelisk  [%s]" % str(ledger.call("relay_requirements_text"))

func can_interact(actor: Node) -> bool:
	return is_instance_valid(actor) and global_position.distance_to(actor.global_position) <= interaction_range

func interact(actor: Node) -> void:
	if _activated:
		return
	var ledger := get_node_or_null("/root/ResearchLedger")
	if ledger == null:
		return
	if bool(ledger.call("activate_relay")):
		_activated = true
		SeedriftAudio.singleton.play(&"SFX/Structure/Beacon_Activate", global_position)
		var event_bus := get_node_or_null("/root/EventBus")
		if event_bus != null:
			event_bus.emit_signal("game_won")
