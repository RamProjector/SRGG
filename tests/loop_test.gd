extends SceneTree
## Headless integration test for the Seedrift core loop.
## Run: godot --headless --path . --script res://tests/loop_test.gd
##
## Proves the economy closes: scanning pays RD, samples are a CONSUMED input
## that converts to RD at a beacon, lifetime RD raises Research Rank, and the
## Relay Obelisk only activates once the win requirements are met.

var _failures := 0

func _initialize() -> void:
	print("=== SEEDRIFT CORE LOOP TEST ===")
	await process_frame
	var ledger := root.get_node_or_null("ResearchLedger")
	var ecosystem := root.get_node_or_null("Ecosystem")
	_check(ledger != null, "ResearchLedger autoload present")
	_check(ecosystem != null, "Ecosystem autoload present")
	if ledger == null:
		_finish()
		return

	# 1. Scanning pays RD (faucet S1).
	var before: int = ledger.research_data
	var scan_rd: int = ledger.scan_payout(0.8, 1, true)
	ledger.add_rd(scan_rd, "test")
	_check(ledger.research_data == before + scan_rd, "scan pays RD (%d)" % scan_rd)

	# 2. Samples are a consumed input: analyze converts them to RD and removes them.
	var inventory := SeedriftInventory.new()
	root.add_child(inventory)
	inventory.add_item(&"organic_unit", 3, 1.0, 20, 0.9)
	inventory.add_item(&"signal_shard", 2, 1.0, 20, 0.8)
	var carried_before: int = inventory.count(&"organic_unit") + inventory.count(&"signal_shard")
	var rd_before: int = ledger.research_data
	var summary: Dictionary = ledger.analyze_samples(inventory, 1)
	var carried_after: int = inventory.count(&"organic_unit") + inventory.count(&"signal_shard")
	_check(int(summary["analyzed"]) == carried_before, "all carried samples analyzed (%d)" % int(summary["analyzed"]))
	_check(carried_after == 0, "samples CONSUMED by analysis (carried now %d)" % carried_after)
	_check(ledger.research_data > rd_before, "analysis paid RD (+%d)" % (ledger.research_data - rd_before))

	# 3. Lifetime RD raises Research Rank.
	ledger.add_rd(400, "test")
	_check(ledger.rank >= 2, "rank rose with lifetime RD (rank %d)" % ledger.rank)

	# 4. Relay gating: cannot win before requirements, can after.
	ledger.samples_analyzed = 0
	_check(not ledger.can_activate_relay(), "relay locked before requirements")
	ledger.samples_analyzed = 6
	ledger.rank = 3
	_check(ledger.can_activate_relay(), "relay unlocked at rank 3 + 6 samples")
	_check(ledger.activate_relay(), "relay activation succeeds")
	_check(ledger.won, "win state set")

	# 5. Splice upgrade spends RD (sink S3).
	var rd_pre_upgrade: int = ledger.research_data
	var cost: int = ledger.upgrade_cost(&"carry_weave")
	if cost > 0 and ledger.research_data >= cost:
		ledger.upgrade_splice(&"carry_weave")
		_check(ledger.research_data == rd_pre_upgrade - cost, "splice upgrade spends RD (-%d)" % cost)
		_check(ledger.splice_tier(&"carry_weave") == 1, "splice tier advanced")

	# 6. Save/restore round-trip.
	var snapshot: Dictionary = ledger.get_snapshot()
	var saved_rd: int = ledger.research_data
	ledger.reset()
	_check(ledger.research_data == 0, "reset clears RD")
	ledger.restore(snapshot)
	_check(ledger.research_data == saved_rd, "restore recovers RD (%d)" % ledger.research_data)

	# 7. Ecosystem tier logic.
	var tier_near: int = ecosystem.tier_at(Vector3.ZERO)
	_check(tier_near >= 1, "tier_at returns a valid tier (%d)" % tier_near)

	# 8. Weather system.
	var weather := root.get_node_or_null("WeatherController")
	_check(weather != null, "WeatherController autoload present")
	if weather != null:
		weather.auto_cycle = false
		weather.set_weather(&"storm", 30.0)
		_check(weather.current_weather == &"storm", "weather set to storm")
		_check(weather.hazard_multiplier(2) < 1.0, "storm slows thermal hazard (x%.2f)" % weather.hazard_multiplier(2))
		_check(weather.hazard_multiplier(3) > 1.0, "storm speeds spore hazard (x%.2f)" % weather.hazard_multiplier(3))
		_check(weather.rd_multiplier() > 1.0, "storm boosts scan RD (x%.2f)" % weather.rd_multiplier())
		_check(weather.noise_multiplier() < 1.0, "storm muffles player noise")
		var storm_rd: int = ledger.scan_payout(0.8, 1, true)
		weather.set_weather(&"clear", 30.0)
		_check(storm_rd > ledger.scan_payout(0.8, 1, true), "storm scan pays more than clear")
		weather.set_weather(&"storm", 42.0)
		var wsnap: Dictionary = weather.get_snapshot()
		weather.set_weather(&"clear", 30.0)
		weather.restore(wsnap)
		_check(weather.current_weather == &"storm", "weather save/restore round-trip")
		_check(absf(weather.time_remaining - 42.0) < 0.01, "weather timer restored")
		weather.set_weather(&"clear", 30.0)

	inventory.queue_free()
	_finish()

func _check(condition: bool, label: String) -> void:
	if condition:
		print("  PASS  ", label)
	else:
		_failures += 1
		print("  FAIL  ", label)

func _finish() -> void:
	if _failures == 0:
		print("=== ALL CHECKS PASSED ===")
	else:
		print("=== %d CHECK(S) FAILED ===" % _failures)
	quit(1 if _failures > 0 else 0)
