extends Node
## Seedrift NarrativeDirector — the "narrative surfacing" layer.
##
## The director watches the systemic signals the game already emits (EventBus) and the
## thresholds the game already tracks (GameState), and when a threshold is crossed it
## surfaces an *authored* beat. This is the seam between emergent play and authored story:
## the player feels the world respond to what they actually did, and the response is
## written, not generated.
##
## Beats live in `res://data/narrative/beats.json`:
## {
##   "beats": [
##     {
##       "id": "first_scan_chorus",
##       "trigger": {"event": "target_scan_completed", "count": 1},
##       "once": true,
##       "priority": 10,
##       "action": {"dialogue": "chorus", "node": "first_scan"}
##     },
##     {
##       "id": "coverage_25",
##       "trigger": {"coverage_at_least": 25.0},
##       "once": true,
##       "action": {"notify": "...", "dialogue": "chorus", "node": "coverage_25"}
##     }
##   ]
## }
##
## Trigger keys (all optional, ANDed): event, count, min_xp, coverage_at_least,
## discoveries_at_least, flag, resonance_map, is_night, biome.
## Action keys: dialogue (+node), notify, objective, unlock_lore, set_flag.

signal beat_fired(beat_id: StringName)

const BEATS_PATH := "res://data/narrative/beats.json"

var _beats: Array = []
var _fired: Dictionary = {}
var _event_counts: Dictionary = {}
var _objective_override := ""
var _last_biome := ""
var _poll_accumulator := 0.0
const POLL_INTERVAL := 0.5

func _ready() -> void:
    _load_beats()
    _connect_event_bus()
    # Defer the first evaluation so autoloads and the scene are fully ready.
    call_deferred("_evaluate_all")

func _load_beats() -> void:
    if not FileAccess.file_exists(BEATS_PATH):
        push_warning("NarrativeDirector: beats file missing at %s" % BEATS_PATH)
        return
    var file := FileAccess.open(BEATS_PATH, FileAccess.READ)
    if file == null:
        return
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if parsed is Dictionary and parsed.has("beats"):
        _beats = parsed["beats"]
        # Stable order: higher priority first, then declaration order.
        _beats.sort_custom(func(a, b): return int(a.get("priority", 0)) > int(b.get("priority", 0)))

func _connect_event_bus() -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus == null:
        return
    for signal_name in [
        "target_scan_completed", "sample_completed", "sample_cancelled",
        "inventory_changed", "structure_placed", "save_completed", "load_completed",
    ]:
        if event_bus.has_signal(signal_name):
            event_bus.connect(signal_name, Callable(self, "_on_event").bind(signal_name))

func _on_event(_a = null, _b = null, _c = null, signal_name: String = "") -> void:
    if signal_name.is_empty():
        return
    _event_counts[signal_name] = int(_event_counts.get(signal_name, 0)) + 1
    _evaluate_all()

func _process(delta: float) -> void:
    _poll_accumulator += delta
    if _poll_accumulator < POLL_INTERVAL:
        return
    _poll_accumulator = 0.0
    _evaluate_all()

# ---------------------------------------------------------------------------
# Evaluation
# ---------------------------------------------------------------------------

func _evaluate_all() -> void:
    if _beats.is_empty():
        return
    for beat in _beats:
        var beat_id := String(beat.get("id", ""))
        if beat_id.is_empty():
            continue
        if bool(beat.get("once", true)) and _fired.has(beat_id):
            continue
        if _matches(beat.get("trigger", {})):
            _fire(beat)

func _matches(trigger: Variant) -> bool:
    if not (trigger is Dictionary):
        return false
    var t: Dictionary = trigger
    if t.has("event"):
        var needed := int(t.get("count", 1))
        if int(_event_counts.get(String(t["event"]), 0)) < needed:
            return false
    if t.has("min_xp") and int(_state("xp_total", 0)) < int(t["min_xp"]):
        return false
    if t.has("coverage_at_least") and float(_state("map_coverage", 0.0)) < float(t["coverage_at_least"]):
        return false
    if t.has("discoveries_at_least"):
        var discovered = _state("discovered_species", {})
        if (discovered as Dictionary).size() < int(t["discoveries_at_least"]):
            return false
    if t.has("resonance_map") and bool(_state("resonance_map_crafted", false)) != bool(t["resonance_map"]):
        return false
    if t.has("biome") and String(_state("current_biome", "")) != String(t["biome"]):
        return false
    if t.has("is_night"):
        var gs := get_node_or_null("/root/GameState")
        var night := false
        if gs != null and gs.has_method("is_night"):
            night = bool(gs.call("is_night"))
        if night != bool(t["is_night"]):
            return false
    if t.has("flag"):
        var dm := get_node_or_null("/root/DialogueManager")
        if dm == null or not bool(dm.call("has_flag", String(t["flag"]))):
            return false
    return true

func _fire(beat: Dictionary) -> void:
    var beat_id := StringName(String(beat.get("id", "")))
    _fired[String(beat_id)] = true
    var action: Dictionary = beat.get("action", {})
    if action.has("set_flag"):
        var dm := get_node_or_null("/root/DialogueManager")
        if dm != null:
            for key in action["set_flag"]:
                dm.call("set_flag", String(key), action["set_flag"][key])
    if action.has("unlock_lore"):
        var codex := get_node_or_null("/root/LoreCodex")
        if codex != null:
            var ids = action["unlock_lore"]
            if ids is Array:
                for id in ids:
                    codex.call("unlock", StringName(String(id)))
            else:
                codex.call("unlock", StringName(String(ids)))
    if action.has("objective"):
        set_objective_override(String(action["objective"]))
    if action.has("notify"):
        _notify(String(action["notify"]))
    if action.has("dialogue"):
        var dm := get_node_or_null("/root/DialogueManager")
        if dm != null and not bool(dm.call("is_active")):
            dm.call("start", StringName(String(action["dialogue"])), String(action.get("node", "")))
    beat_fired.emit(beat_id)

# ---------------------------------------------------------------------------
# Objective surfacing
# ---------------------------------------------------------------------------

func set_objective_override(text: String) -> void:
    _objective_override = text

func clear_objective_override() -> void:
    _objective_override = ""

func get_objective_override() -> String:
    return _objective_override

func get_fired_snapshot() -> Dictionary:
    return _fired.duplicate(true)

func restore_fired(snapshot: Dictionary) -> void:
    _fired = snapshot.duplicate(true)

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _state(property_name: String, fallback: Variant) -> Variant:
    var gs := get_node_or_null("/root/GameState")
    if gs == null:
        return fallback
    var value = gs.get(property_name)
    return fallback if value == null else value

func _notify(message: String, severity: StringName = &"info") -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", message, severity)
