extends Node
## Session-level state service: camera mode, discoveries, progression (XP),
## map coverage, biome, and a simple day/night cycle that drives world lighting.

signal camera_mode_changed(mode: StringName)
signal xp_changed(total: int, gained: int)
signal time_of_day_changed(normalized: float, label: String)
signal threat_changed(level: float, in_combat: bool)

const DAY_LENGTH_SECONDS := 240.0
const TIME_LABELS := [
    {"name": "Dawn", "range": [0.0, 0.15]},
    {"name": "Day", "range": [0.15, 0.5]},
    {"name": "Dusk", "range": [0.5, 0.65]},
    {"name": "Night", "range": [0.65, 1.0]},
]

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
## Combat / threat state. `threat_level` is the smoothed 0..1 danger the audio
## director reads; `in_combat` is the discrete flag that opens the combat music
## section. Both are driven by creature AI and habitat hazard.
var threat_level := 0.0
var in_combat := false
var _threat_target := 0.0
var _combat_hold := 0.0

func _process(delta: float) -> void:
    time_of_day = fposmod(time_of_day + delta / DAY_LENGTH_SECONDS, 1.0)
    var label := get_time_label()
    if label != _last_time_label:
        _last_time_label = label
        time_of_day_changed.emit(time_of_day, label)
    _process_threat(delta)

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

func get_expedition_objective() -> String:
    if discovered_species.is_empty():
        return "Scan the Bloomfields grazer"
    return "Collect a biological sample"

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

func set_biome(name: StringName, blend: float) -> void:
    current_biome = name
    biome_blend = clamp(blend, 0.0, 1.0)

# ---------------------------------------------------------------------------
# Combat / threat state
# ---------------------------------------------------------------------------

## Push a threat contribution (0..1). The highest recent contribution wins and
## decays over time, so a single fleeing creature does not pin the music at max.
func report_threat(level: float, hold_seconds := 2.5) -> void:
    _threat_target = maxf(_threat_target, clampf(level, 0.0, 1.0))
    _combat_hold = maxf(_combat_hold, hold_seconds)

func get_threat_level() -> float:
    return threat_level

func is_in_combat() -> bool:
    return in_combat

func _process_threat(delta: float) -> void:
    _combat_hold = maxf(_combat_hold - delta, 0.0)
    if _combat_hold <= 0.0:
        _threat_target = maxf(_threat_target - delta * 0.35, 0.0)
    var previous_combat := in_combat
    threat_level = lerpf(threat_level, _threat_target, clampf(delta * 2.5, 0.0, 1.0))
    in_combat = _threat_target >= 0.5
    if in_combat != previous_combat:
        threat_changed.emit(threat_level, in_combat)

# ---------------------------------------------------------------------------
# Habitat accessors
# ---------------------------------------------------------------------------

func get_habitat() -> Node:
    return get_node_or_null("/root/Habitat")

func get_habitat_profile() -> Dictionary:
    var habitat := get_habitat()
    if habitat != null and habitat.has_method("get_profile"):
        return habitat.call("get_profile", current_biome)
    return {}

func get_habitat_display_name() -> String:
    var habitat := get_habitat()
    if habitat != null and habitat.has_method("get_display_name"):
        return habitat.call("get_display_name", current_biome)
    return String(current_biome).replace("_", " ").capitalize()
