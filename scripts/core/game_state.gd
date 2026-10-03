extends Node
## Session-level state service: camera mode, discoveries, progression (XP),
## map coverage, biome, health, and a day/night cycle that drives world lighting.
##
## Biome is derived from the frontier TIER (distance to the nearest beacon) and
## the time of day, so the world visibly changes as the player pushes outward
## and as night falls (design doc 03, M6/M11).

signal camera_mode_changed(mode: StringName)
signal xp_changed(total: int, gained: int)
signal time_of_day_changed(normalized: float, label: String)
signal health_changed(current: float, maximum: float)
signal biome_changed(name: StringName)
signal threat_changed(level: float, in_combat: bool)

const DAY_LENGTH_SECONDS := 240.0
const TIME_LABELS := [
    {"name": "Dawn", "range": [0.0, 0.15]},
    {"name": "Day", "range": [0.15, 0.5]},
    {"name": "Dusk", "range": [0.5, 0.65]},
    {"name": "Night", "range": [0.65, 1.0]},
]

## Tier -> biome name, with a night variant for each band.
const BIOME_BY_TIER := {
    1: {"day": &"bloomfields", "night": &"twilight_ridge"},
    2: {"day": &"fungal_wetland", "night": &"tidewater_expanse"},
    3: {"day": &"saltwind_dunes", "night": &"aurora_tundra"},
    4: {"day": &"relay_scar", "night": &"crystal_grotto"},
}

var camera_mode: StringName = &"first_person"
var discovered_species: Dictionary = {}
var resonance_map_crafted := false
var map_coverage := 0.0
var _map_traversal_accumulator := 0.0
var current_biome: StringName = &"bloomfields"
var biome_blend := 0.0
var xp_total := 0
var time_of_day := 0.25 ## 0..1, 0.25 = mid-morning.
var _last_time_label := ""
var _last_tier := 1

## --- Health (non-lethal pressure; fainting drops carried samples) ----------
var max_health := 100.0
var health := 100.0

## --- Threat (aggregated creature pressure; drives adaptive audio) -----------
var threat_level := 0.0
var _threat_timer := 0.0

func _process(delta: float) -> void:
    time_of_day = fposmod(time_of_day + delta / DAY_LENGTH_SECONDS, 1.0)
    var label := get_time_label()
    if label != _last_time_label:
        _last_time_label = label
        time_of_day_changed.emit(time_of_day, label)
    _refresh_biome()
    _decay_threat(delta)

## Creatures aggregate their pressure here (grazer/predator `report_threat`).
## The value decays `duration` seconds after the last report so audio tension and
## combat state fall away once the creature disengages.
func report_threat(level: float, duration: float) -> void:
    var previous := threat_level
    threat_level = maxf(threat_level, clampf(level, 0.0, 1.0))
    _threat_timer = maxf(_threat_timer, duration)
    if not is_equal_approx(previous, threat_level):
        threat_changed.emit(threat_level, threat_level > 0.5)

func _decay_threat(delta: float) -> void:
    if _threat_timer <= 0.0:
        return
    _threat_timer = maxf(_threat_timer - delta, 0.0)
    if _threat_timer <= 0.0 and threat_level > 0.0:
        threat_level = 0.0
        threat_changed.emit(0.0, false)

func get_time_label() -> String:
    for entry in TIME_LABELS:
        if time_of_day >= entry["range"][0] and time_of_day < entry["range"][1]:
            return entry["name"]
    return "Night"

func is_night() -> bool:
    return time_of_day >= 0.65 or time_of_day < 0.15

func add_xp(amount: int) -> void:
    if amount <= 0:
        return
    xp_total += amount
    xp_changed.emit(xp_total, amount)

func get_xp_snapshot() -> Dictionary:
    return {"xp": xp_total, "time_of_day": time_of_day}

# ---------------------------------------------------------------------------
# Health
# ---------------------------------------------------------------------------

func take_damage(amount: float) -> void:
    if amount <= 0.0:
        return
    health = maxf(health - amount, 0.0)
    health_changed.emit(health, max_health)

func heal(amount: float) -> void:
    if amount <= 0.0:
        return
    health = minf(health + amount, max_health)
    health_changed.emit(health, max_health)

func restore_health() -> void:
    health = max_health
    health_changed.emit(health, max_health)

# ---------------------------------------------------------------------------
# Biome (tier + time of day)
# ---------------------------------------------------------------------------

func _refresh_biome() -> void:
    var tier := 1
    var ecosystem := get_node_or_null("/root/Ecosystem")
    var player := get_tree().get_first_node_in_group("player") as Node3D
    if ecosystem != null and player != null and ecosystem.has_method("tier_at"):
        tier = int(ecosystem.call("tier_at", player.global_position))
    _last_tier = tier
    var band: Dictionary = BIOME_BY_TIER.get(tier, BIOME_BY_TIER[1])
    var name: StringName = band["night"] if is_night() else band["day"]
    if name != current_biome:
        current_biome = name
        biome_changed.emit(name)

func set_biome(name: StringName, blend: float) -> void:
    current_biome = name
    biome_blend = clamp(blend, 0.0, 1.0)

# ---------------------------------------------------------------------------
# Objective chain — the closed core loop, step by step
# ---------------------------------------------------------------------------

func get_expedition_objective() -> String:
    var ledger := get_node_or_null("/root/ResearchLedger")
    var inventory := _player_inventory()
    var carried := _carried_samples(inventory)
    if discovered_species.is_empty():
        return "Scan the Bloomfields grazer"
    if carried > 0:
        return "Return to the field beacon and press E to analyze samples"
    if ledger == null:
        return "Collect a biological sample"
    var rank := int(ledger.get("rank"))
    var analyzed := int(ledger.get("samples_analyzed"))
    if rank < 3:
        return "Bank research at a beacon — reach Research Rank 3  (rank %d)" % rank
    if analyzed < 6:
        return "Analyze more samples to power the relay  (%d/6)" % analyzed
    return "Reach the Relay Obelisk and activate it"

func _player_inventory() -> Node:
    var player := get_tree().get_first_node_in_group("player")
    if player == null:
        return null
    return player.get_node_or_null("Inventory")

func _carried_samples(inventory: Node) -> int:
    if inventory == null or not inventory.has_method("get_snapshot"):
        return 0
    var total := 0
    for slot in inventory.get_snapshot().get("slots", []):
        if int(slot.get("amount", 0)) > 0 and str(slot.get("item_id", "")) != "":
            total += int(slot["amount"])
    return total

func set_camera_mode(mode: StringName) -> void:
    if mode == camera_mode:
        return
    camera_mode = mode
    camera_mode_changed.emit(mode)

func record_discovery(species_id: StringName) -> void:
    discovered_species[String(species_id)] = true

func craft_resonance_map() -> bool:
    if resonance_map_crafted:
        return false
    resonance_map_crafted = true
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", "Resonance Map crafted  •  traverse the field to chart it")
    return true

func record_traversal(distance: float) -> void:
    if not resonance_map_crafted or distance <= 0.0:
        return
    _map_traversal_accumulator += distance
    while _map_traversal_accumulator >= 1.0:
        _map_traversal_accumulator -= 1.0
        map_coverage = min(map_coverage + 0.5, 100.0)

func get_map_snapshot() -> Dictionary:
    return {"crafted": resonance_map_crafted, "coverage": map_coverage, "xp": xp_total, "time_of_day": time_of_day}

func restore_map(snapshot: Dictionary) -> void:
    resonance_map_crafted = bool(snapshot.get("crafted", false))
    map_coverage = clamp(float(snapshot.get("coverage", 0.0)), 0.0, 100.0)
    xp_total = int(snapshot.get("xp", 0))
    time_of_day = clamp(float(snapshot.get("time_of_day", time_of_day)), 0.0, 1.0)

# ---------------------------------------------------------------------------
# Persistence
# ---------------------------------------------------------------------------

func get_snapshot() -> Dictionary:
    return {
        "camera_mode": String(camera_mode),
        "discovered_species": discovered_species.duplicate(),
        "resonance_map_crafted": resonance_map_crafted,
        "map_coverage": map_coverage,
        "current_biome": String(current_biome),
        "xp_total": xp_total,
        "time_of_day": time_of_day,
        "health": health,
        "max_health": max_health,
    }

func restore(snapshot: Dictionary) -> void:
    if snapshot.is_empty():
        return
    camera_mode = StringName(str(snapshot.get("camera_mode", camera_mode)))
    discovered_species = snapshot.get("discovered_species", discovered_species).duplicate()
    resonance_map_crafted = bool(snapshot.get("resonance_map_crafted", resonance_map_crafted))
    map_coverage = clamp(float(snapshot.get("map_coverage", map_coverage)), 0.0, 100.0)
    current_biome = StringName(str(snapshot.get("current_biome", current_biome)))
    xp_total = int(snapshot.get("xp_total", xp_total))
    time_of_day = clamp(float(snapshot.get("time_of_day", time_of_day)), 0.0, 1.0)
    max_health = float(snapshot.get("max_health", max_health))
    health = clamp(float(snapshot.get("health", health)), 0.0, max_health)
    health_changed.emit(health, max_health)
