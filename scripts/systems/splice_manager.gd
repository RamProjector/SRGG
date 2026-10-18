class_name SeedriftSpliceManager
extends Node
## Splice (bio-ability) loadout with tiers and Weave capacity (design doc 03, M4).
##
## Splices are unlocked by processing a matching sample (the "discover" phase)
## and then upgraded with Research Data (the "master" phase). Weave capacity
## caps how many can be equipped at once, and grows with Research Rank.

signal changed(unlocked: Array[StringName], equipped: Array[StringName])

@export var base_capacity := 3
var capacity := 3
var unlocked: Array[StringName] = []
var equipped: Array[StringName] = []

## `cost` is the Weave capacity a splice occupies. `source` is the discovery id
## that unlocks it (or a tool blueprint id for the gated tools).
var definitions := {
	&"glide_weave": {"display_name": "Glide Weave", "cost": 2, "source": &"bloomfields_grazer", "effect": "hold jump in air to slow fall"},
	&"spore_filter": {"display_name": "Spore Filter", "cost": 1, "source": &"low_cyan_fungus", "effect": "reduces spore hazard and fog"},
	&"lumen_sense": {"display_name": "Lumen Sense", "cost": 1, "source": &"lumen_moth", "effect": "scans complete faster and cleaner"},
	&"resonance_map": {"display_name": "Resonance Map", "cost": 2, "source": &"resonant_signal_shard", "effect": "reveals relay signals at long range"},
	&"thermal_weave": {"display_name": "Thermal Weave", "cost": 2, "source": &"thermal_weave", "effect": "resists heat and cold hazards"},
	&"pressure_shell": {"display_name": "Pressure Shell", "cost": 2, "source": &"pressure_shell", "effect": "resists pressure and darkness hazards"},
	&"signal_array": {"display_name": "Signal Array", "cost": 1, "source": &"signal_array", "effect": "long-range rumour detection"},
}

## Maps a sample item to the splice it unlocks. Kept in sync with `process_sample`.
const SAMPLE_TO_SPLICE := {
	&"organic_unit": &"glide_weave",
	&"spore_cluster": &"spore_filter",
	&"lumen_dust": &"lumen_sense",
	&"signal_shard": &"resonance_map",
}

func _ready() -> void:
	capacity = base_capacity
	var ledger := get_node_or_null("/root/ResearchLedger")
	if ledger != null:
		ledger.connect("upgrades_changed", Callable(self, "refresh_capacity"))
		ledger.connect("rank_changed", Callable(self, "_on_rank_changed"))
		refresh_capacity()

func refresh_capacity() -> void:
	var ledger := get_node_or_null("/root/ResearchLedger")
	var bonus := 0
	if ledger != null and ledger.has_method("weave_capacity_bonus"):
		bonus = int(ledger.call("weave_capacity_bonus"))
	capacity = base_capacity + bonus
	# Grant tool-gated splices when their blueprint is owned.
	if ledger != null:
		for splice_id in [&"thermal_weave", &"pressure_shell", &"signal_array"]:
			if bool(ledger.call("has_tool", splice_id)) and not unlocked.has(splice_id):
				unlocked.append(splice_id)
	changed.emit(unlocked, equipped)

func _on_rank_changed(_rank: int, _reward: String) -> void:
	refresh_capacity()

func process_sample(item_id: StringName) -> StringName:
	var splice_id: StringName = SAMPLE_TO_SPLICE.get(item_id, &"")
	if splice_id == &"" or unlocked.has(splice_id):
		return &"none"
	unlocked.append(splice_id)
	var display: String = String(definitions[splice_id].get("display_name", splice_id))
	_notify("New splice processed: %s" % display)
	changed.emit(unlocked, equipped)
	return splice_id

func equip(splice_id: StringName) -> bool:
	if not unlocked.has(splice_id) or equipped.has(splice_id):
		return false
	var cost := int(definitions.get(splice_id, {}).get("cost", 99))
	if get_equipped_capacity() + cost > capacity:
		_notify("Not enough Weave capacity", &"warning")
		return false
	equipped.append(splice_id)
	changed.emit(unlocked, equipped)
	_notify("Equipped %s" % definitions[splice_id]["display_name"])
	return true

func unequip(splice_id: StringName) -> void:
	if not equipped.has(splice_id):
		return
	equipped.erase(splice_id)
	changed.emit(unlocked, equipped)
	_notify("Unequipped %s" % definitions[splice_id]["display_name"])

func has_unlocked(splice_id: StringName) -> bool:
	return unlocked.has(splice_id)

func has_equipped(splice_id: StringName) -> bool:
	return equipped.has(splice_id)

func get_equipped_capacity() -> int:
	var result := 0
	for splice_id in equipped:
		result += int(definitions.get(splice_id, {}).get("cost", 0))
	return result

## Tier of a splice (0 = not upgraded). Tiers come from the ResearchLedger.
func tier_of(splice_id: StringName) -> int:
	var ledger := get_node_or_null("/root/ResearchLedger")
	if ledger != null and ledger.has_method("splice_tier"):
		return int(ledger.call("splice_tier", splice_id))
	return 0

func get_snapshot() -> Dictionary:
	return {"unlocked": unlocked.duplicate(), "equipped": equipped.duplicate(), "capacity": capacity}

func restore(snapshot: Dictionary) -> void:
	unlocked.assign(snapshot.get("unlocked", []))
	equipped.assign(snapshot.get("equipped", []))
	capacity = int(snapshot.get("capacity", capacity))
	changed.emit(unlocked, equipped)

func _notify(message: String, severity: StringName = &"info") -> void:
	var event_bus := get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.call("notify", message, severity)
