extends Node
## ResearchLedger — the Seedrift economy spine (design docs 02 + 03).
##
## This is the single authority for the two-currency economy:
##   * Research Data (RD)  — soft currency, earned by scanning and by ANALYZING
##     samples. Spent on splice tiers, tool blueprints and beacon builds.
##   * Samples             — physical, weight-limited, AT RISK. They are a
##     CONSUMED INPUT: analyzing them at a beacon destroys them and converts
##     them into RD. This is the sink that closes the core loop.
##
## It also owns the meta-progression spine (Research Rank from lifetime RD),
## the tool blueprints that gate biome access, and the win/end state.
##
## Every number here is a hypothesis from the design docs; the authoritative
## tuning table lives in res://balance_config.json and is loaded on _ready().

signal rd_changed(current: int, lifetime: int)
signal rank_changed(rank: int, reward: String)
signal upgrades_changed()
signal samples_banked(summary: Dictionary)
signal game_won()

const BALANCE_PATH := "res://balance_config.json"

# --- Fallback tuning (overridden by balance_config.json when present) --------
var rank_base := 100.0
var rank_exponent := 1.6
var splice_tier_base := 120
var splice_tier_growth := 2.6
var rescan_multiplier := 0.4
var first_scan_bonus := 2.0
var base_scan_rd := 10
var tier_reward_multipliers: Array = [1.0, 1.6, 2.4, 3.5]
var sample_rd := {
	&"organic_unit": 15,
	&"spore_cluster": 12,
	&"lumen_dust": 8,
	&"signal_shard": 30,
	&"predator_core": 45,
}
var tool_costs := {
	&"signal_array": 150,
	&"thermal_weave": 200,
	&"pressure_shell": 350,
}
var beacon_base_cost := 100
var beacon_cost_growth := 1.8
var beacon_shard_cost := 2

## Rank -> reward. `weave` adds capacity, `tool` grants a blueprint.
const RANK_REWARDS := {
	1: {"weave": 1, "label": "+1 Weave capacity"},
	2: {"tool": &"signal_array", "label": "Signal Array blueprint"},
	3: {"weave": 1, "label": "+1 Weave capacity"},
	4: {"tool": &"thermal_weave", "label": "Thermal Weave blueprint"},
	5: {"label": "Rare-spawn tracking"},
	6: {"weave": 1, "label": "+1 Weave capacity"},
	8: {"label": "Beacon radius discount"},
	10: {"tool": &"pressure_shell", "label": "Pressure Shell blueprint"},
}

## Win condition: the Relay Obelisk needs this much research behind it.
const WIN_RANK_REQUIRED := 3
const WIN_SHARDS_REQUIRED := 3
const WIN_SAMPLES_REQUIRED := 6

var research_data := 0
var lifetime_rd := 0
var rank := 0
var upgrades: Dictionary = {}
var tools: Dictionary = {}
var beacons_built := 0
var samples_analyzed := 0
var species_logged := 0
var won := false

func _ready() -> void:
	_load_balance()

func _load_balance() -> void:
	if not FileAccess.file_exists(BALANCE_PATH):
		return
	var file := FileAccess.open(BALANCE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	rank_base = float(parsed.get("rank_base", rank_base))
	rank_exponent = float(parsed.get("rank_exponent", rank_exponent))
	splice_tier_base = int(parsed.get("splice_tier_base", splice_tier_base))
	splice_tier_growth = float(parsed.get("splice_tier_growth", splice_tier_growth))
	rescan_multiplier = float(parsed.get("rescan_multiplier", rescan_multiplier))
	first_scan_bonus = float(parsed.get("first_scan_bonus", first_scan_bonus))
	base_scan_rd = int(parsed.get("base_scan_rd", base_scan_rd))
	if parsed.has("tier_reward_multipliers"):
		tier_reward_multipliers = parsed["tier_reward_multipliers"]
	if parsed.has("sample_rd"):
		for key in parsed["sample_rd"]:
			sample_rd[StringName(key)] = int(parsed["sample_rd"][key])
	if parsed.has("tool_costs"):
		for key in parsed["tool_costs"]:
			tool_costs[StringName(key)] = int(parsed["tool_costs"][key])
	beacon_base_cost = int(parsed.get("beacon_base_cost", beacon_base_cost))
	beacon_cost_growth = float(parsed.get("beacon_cost_growth", beacon_cost_growth))
	beacon_shard_cost = int(parsed.get("beacon_shard_cost", beacon_shard_cost))

# ---------------------------------------------------------------------------
# RD faucets
# ---------------------------------------------------------------------------

func add_rd(amount: int, _reason := "") -> void:
	if amount <= 0:
		return
	research_data += amount
	lifetime_rd += amount
	rd_changed.emit(research_data, lifetime_rd)
	_recompute_rank()

## Scan payout (economy S1). `quality` in [0.15, 1.0], `tier` 1..4.
func scan_payout(quality: float, tier: int, first_scan: bool) -> int:
	var tier_mult := _tier_multiplier(tier)
	var bonus := first_scan_bonus if first_scan else rescan_multiplier
	return int(round(float(base_scan_rd) * quality * tier_mult * bonus * _weather_rd_multiplier()))

## Storms pay a risk/reward bonus on scans.
func _weather_rd_multiplier() -> float:
	var weather := get_node_or_null("/root/WeatherController")
	if weather != null and weather.has_method("rd_multiplier"):
		return float(weather.call("rd_multiplier"))
	return 1.0

## Sample analysis payout (economy S2). Samples are consumed by the caller.
func sample_payout(item_id: StringName, quality: float, tier: int) -> int:
	var base := int(sample_rd.get(item_id, 10))
	return int(round(float(base) * quality * _tier_multiplier(tier)))

func _tier_multiplier(tier: int) -> float:
	var index := clampi(tier - 1, 0, tier_reward_multipliers.size() - 1)
	return float(tier_reward_multipliers[index])

# ---------------------------------------------------------------------------
# RD sinks
# ---------------------------------------------------------------------------

func spend_rd(amount: int) -> bool:
	if amount <= 0:
		return true
	if research_data < amount:
		return false
	research_data -= amount
	rd_changed.emit(research_data, lifetime_rd)
	return true

func splice_tier(splice_id: StringName) -> int:
	return int(upgrades.get(splice_id, 0))

func upgrade_cost(splice_id: StringName) -> int:
	var current_tier := splice_tier(splice_id)
	var next_tier := current_tier + 1
	if next_tier > 3:
		return -1
	return int(round(float(splice_tier_base) * pow(splice_tier_growth, float(next_tier - 1))))

func can_upgrade(splice_id: StringName) -> bool:
	var cost := upgrade_cost(splice_id)
	return cost > 0 and research_data >= cost

func upgrade_splice(splice_id: StringName) -> bool:
	var cost := upgrade_cost(splice_id)
	if cost < 0:
		_notify("That splice is already at maximum tier", &"warning")
		return false
	if not spend_rd(cost):
		_notify("Not enough Research Data (%d RD needed)" % cost, &"warning")
		return false
	upgrades[splice_id] = splice_tier(splice_id) + 1
	upgrades_changed.emit()
	_notify("%s upgraded to tier %d" % [String(splice_id).replace("_", " ").capitalize(), upgrades[splice_id]])
	return true

func unlock_tool(tool_id: StringName) -> bool:
	if has_tool(tool_id):
		return false
	var cost := int(tool_costs.get(tool_id, 9999))
	if not spend_rd(cost):
		_notify("Not enough Research Data for %s (%d RD)" % [String(tool_id).replace("_", " ").capitalize(), cost], &"warning")
		return false
	tools[tool_id] = true
	upgrades_changed.emit()
	_notify("Blueprint acquired: %s" % String(tool_id).replace("_", " ").capitalize())
	return true

func has_tool(tool_id: StringName) -> bool:
	return bool(tools.get(tool_id, false))

func tool_cost(tool_id: StringName) -> int:
	return int(tool_costs.get(tool_id, 9999))

func beacon_build_cost() -> int:
	return int(round(float(beacon_base_cost) * pow(beacon_cost_growth, float(beacons_built))))

func register_beacon_built() -> void:
	beacons_built += 1
	upgrades_changed.emit()

# ---------------------------------------------------------------------------
# Sample banking — the consumed input that closes the loop
# ---------------------------------------------------------------------------

## Consumes every sample in `inventory`, converts it to RD, and returns a
## summary. This is the sink: samples do not survive analysis.
func analyze_samples(inventory: Node, tier: int) -> Dictionary:
	if inventory == null or not inventory.has_method("get_snapshot"):
		return {"analyzed": 0, "rd": 0}
	var snapshot: Dictionary = inventory.get_snapshot()
	var slots: Array = snapshot.get("slots", [])
	var total_rd := 0
	var analyzed := 0
	var by_item := {}
	for slot in slots:
		var item_id := StringName(str(slot.get("item_id", "")))
		var amount := int(slot.get("amount", 0))
		if amount <= 0 or item_id == &"":
			continue
		if not sample_rd.has(item_id):
			continue
		var quality := float(slot.get("quality", 1.0))
		var payout := sample_payout(item_id, quality, tier) * amount
		total_rd += payout
		analyzed += amount
		by_item[item_id] = int(by_item.get(item_id, 0)) + amount
		inventory.remove_item(item_id, amount)
	if analyzed > 0:
		samples_analyzed += analyzed
		add_rd(total_rd, "analysis")
	var summary := {"analyzed": analyzed, "rd": total_rd, "by_item": by_item}
	samples_banked.emit(summary)
	return summary

# ---------------------------------------------------------------------------
# Research Rank
# ---------------------------------------------------------------------------

func rank_threshold(rank_number: int) -> int:
	if rank_number <= 0:
		return 0
	return int(round(rank_base * pow(float(rank_number), rank_exponent)))

func _recompute_rank() -> void:
	var next_rank := rank
	while lifetime_rd >= rank_threshold(next_rank + 1):
		next_rank += 1
	if next_rank == rank:
		return
	rank = next_rank
	var reward := _apply_rank_reward(rank)
	rank_changed.emit(rank, reward)
	_notify("Research Rank %d  •  %s" % [rank, reward])

func _apply_rank_reward(rank_number: int) -> String:
	var entry: Dictionary = RANK_REWARDS.get(rank_number, {})
	var label := str(entry.get("label", "Research milestone"))
	if entry.has("tool"):
		tools[entry["tool"]] = true
		upgrades_changed.emit()
	return label

func weave_capacity_bonus() -> int:
	var bonus := 0
	for rank_number in RANK_REWARDS:
		if rank_number <= rank and RANK_REWARDS[rank_number].has("weave"):
			bonus += int(RANK_REWARDS[rank_number]["weave"])
	return bonus

# ---------------------------------------------------------------------------
# Win / end state
# ---------------------------------------------------------------------------

func can_activate_relay() -> bool:
	return rank >= WIN_RANK_REQUIRED and samples_analyzed >= WIN_SAMPLES_REQUIRED

func relay_requirements_text() -> String:
	return "Rank %d/%d  •  Samples analyzed %d/%d" % [
		rank, WIN_RANK_REQUIRED, samples_analyzed, WIN_SAMPLES_REQUIRED,
	]

func activate_relay() -> bool:
	if won:
		return false
	if not can_activate_relay():
		_notify("Relay Obelisk dormant — %s" % relay_requirements_text(), &"warning")
		return false
	won = true
	game_won.emit()
	_notify("RELAY ONLINE — the Seedrift is charted. Expedition complete.", &"success")
	return true

# ---------------------------------------------------------------------------
# Persistence
# ---------------------------------------------------------------------------

func get_snapshot() -> Dictionary:
	return {
		"research_data": research_data,
		"lifetime_rd": lifetime_rd,
		"rank": rank,
		"upgrades": upgrades.duplicate(),
		"tools": tools.duplicate(),
		"beacons_built": beacons_built,
		"samples_analyzed": samples_analyzed,
		"species_logged": species_logged,
		"won": won,
	}

func restore(snapshot: Dictionary) -> void:
	if snapshot.is_empty():
		return
	research_data = int(snapshot.get("research_data", 0))
	lifetime_rd = int(snapshot.get("lifetime_rd", 0))
	rank = int(snapshot.get("rank", 0))
	upgrades = snapshot.get("upgrades", {}).duplicate()
	tools = snapshot.get("tools", {}).duplicate()
	beacons_built = int(snapshot.get("beacons_built", 0))
	samples_analyzed = int(snapshot.get("samples_analyzed", 0))
	species_logged = int(snapshot.get("species_logged", 0))
	won = bool(snapshot.get("won", false))
	rd_changed.emit(research_data, lifetime_rd)
	upgrades_changed.emit()

func reset() -> void:
	research_data = 0
	lifetime_rd = 0
	rank = 0
	upgrades.clear()
	tools.clear()
	beacons_built = 0
	samples_analyzed = 0
	species_logged = 0
	won = false
	rd_changed.emit(research_data, lifetime_rd)
	upgrades_changed.emit()

func _notify(message: String, severity: StringName = &"info") -> void:
	var event_bus := get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.call("notify", message, severity)
