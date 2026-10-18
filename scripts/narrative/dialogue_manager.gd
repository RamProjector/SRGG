extends Node
## Seedrift DialogueManager — data-driven branching dialogue service.
##
## Graphs live in `res://data/narrative/dialogue/*.json` and are pure data, so writers
## can author branches, conditions, and consequences without touching engine code.
## The manager owns narrative flags; presentation (DialogueBox) only observes signals.
##
## Graph schema
## ------------
## {
##   "id": "sable_relay_scar",
##   "start": "start",
##   "nodes": {
##     "start": {
##       "speaker": "SABLE",
##       "text": "Listen— ...",
##       "portrait": "sable",              // optional
##       "next": "n2"                       // OR "choices": [...] OR "end": "ending_id"
##     },
##     "n2": {
##       "speaker": "SABLE",
##       "text": "...",
##       "condition": {"flag": "asked_about_team", "equals": true},  // optional gate
##       "choices": [
##         {"text": "Who were they?", "next": "team",
##          "effects": {"set_flag": {"asked_about_team": true}}}
##       ]
##     },
##     "end": {"end": "sable_done", "effects": {"unlock_lore": "lost_expedition"}}
##   }
## }
##
## Effects: set_flag, unlock_lore, notify, objective, start_graph, end_game

signal dialogue_started(graph_id: StringName)
signal line_shown(speaker: String, text: String, portrait: String)
signal choices_shown(choices: Array)
signal dialogue_ended(graph_id: StringName, ending_id: StringName)
signal flag_changed(flag: String, value: Variant)

const DIALOGUE_DIR := "res://data/narrative/dialogue"
## Explicit manifest keeps loading deterministic and export-safe (no DirAccess needed).
const GRAPH_FILES := [
    "mira_opening.json",
    "sable_relay_scar.json",
    "chorus.json",
    "final_choice.json",
]

var _graphs: Dictionary = {}
var _flags: Dictionary = {}
var _active_graph: Dictionary = {}
var _active_graph_id: StringName = &""
var _current_node_id: String = ""
var _active := false

func _ready() -> void:
    _load_graphs()

# ---------------------------------------------------------------------------
# Loading
# ---------------------------------------------------------------------------

func _load_graphs() -> void:
    for file_name in GRAPH_FILES:
        var path := "%s/%s" % [DIALOGUE_DIR, file_name]
        # _read_json() returns Variant, so `:=` here infers Variant and the
        # project's warnings-as-errors setting rejects it. Annotate explicitly.
        var graph: Variant = _read_json(path)
        if graph is Dictionary and graph.has("id"):
            _graphs[String(graph["id"])] = graph
        else:
            push_warning("DialogueManager: could not load graph %s" % path)

func _read_json(path: String) -> Variant:
    if not FileAccess.file_exists(path):
        return null
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return null
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    return parsed

func has_graph(graph_id: StringName) -> bool:
    return _graphs.has(String(graph_id))

# ---------------------------------------------------------------------------
# Flow
# ---------------------------------------------------------------------------

func is_active() -> bool:
    return _active

func start(graph_id: StringName, node_id: String = "") -> bool:
    if _active:
        return false
    if not _graphs.has(String(graph_id)):
        push_warning("DialogueManager: unknown graph %s" % graph_id)
        return false
    _active_graph = _graphs[String(graph_id)]
    _active_graph_id = graph_id
    _active = true
    dialogue_started.emit(graph_id)
    var start_id: String = node_id if not node_id.is_empty() else String(_active_graph.get("start", "start"))
    _goto(start_id)
    return true

func advance() -> void:
    ## Called by presentation when the player presses the continue key on a line
    ## that has no choices. Follows `next`, or ends the graph.
    if not _active:
        return
    var node := _current_node()
    if node.is_empty():
        _finish(&"")
        return
    if node.has("choices"):
        return  # waiting on a choice; advance is a no-op
    if node.has("end"):
        _finish(StringName(String(node["end"])))
        return
    if node.has("next"):
        _goto(String(node["next"]))
    else:
        _finish(&"")

func choose(index: int) -> void:
    if not _active:
        return
    var node := _current_node()
    if not node.has("choices"):
        return
    var choices: Array = node["choices"]
    if index < 0 or index >= choices.size():
        return
    var choice: Dictionary = choices[index]
    _apply_effects(choice.get("effects", {}))
    if choice.has("next"):
        _goto(String(choice["next"]))
    else:
        _finish(&"")

func stop() -> void:
    if _active:
        _finish(&"")

func _goto(node_id: String) -> void:
    var nodes: Dictionary = _active_graph.get("nodes", {})
    if not nodes.has(node_id):
        push_warning("DialogueManager: missing node '%s' in %s" % [node_id, _active_graph_id])
        _finish(&"")
        return
    _current_node_id = node_id
    var node: Dictionary = nodes[node_id]
    # Conditional gate: if the condition fails, skip straight to `next` (or end).
    if node.has("condition") and not evaluate_condition(node["condition"]):
        if node.has("next"):
            _goto(String(node["next"]))
        else:
            _finish(&"")
        return
    _apply_effects(node.get("effects", {}))
    if node.has("end"):
        _finish(StringName(String(node["end"])))
        return
    if node.has("choices"):
        var visible: Array = []
        for choice in node["choices"]:
            if not choice.has("condition") or evaluate_condition(choice["condition"]):
                visible.append(choice)
        if visible.is_empty():
            if node.has("next"):
                _goto(String(node["next"]))
            else:
                _finish(&"")
            return
        line_shown.emit(String(node.get("speaker", "")), String(node.get("text", "")), String(node.get("portrait", "")))
        choices_shown.emit(visible)
        return
    line_shown.emit(String(node.get("speaker", "")), String(node.get("text", "")), String(node.get("portrait", "")))
    choices_shown.emit([])

func _current_node() -> Dictionary:
    var nodes: Dictionary = _active_graph.get("nodes", {})
    if nodes.has(_current_node_id):
        return nodes[_current_node_id]
    return {}

func _finish(ending_id: StringName) -> void:
    var graph_id := _active_graph_id
    _active = false
    _active_graph = {}
    _active_graph_id = &""
    _current_node_id = ""
    dialogue_ended.emit(graph_id, ending_id)

# ---------------------------------------------------------------------------
# Flags
# ---------------------------------------------------------------------------

func set_flag(flag: String, value: Variant = true) -> void:
    _flags[flag] = value
    flag_changed.emit(flag, value)

func get_flag(flag: String, fallback: Variant = false) -> Variant:
    return _flags.get(flag, fallback)

func has_flag(flag: String) -> bool:
    return bool(_flags.get(flag, false))

func get_flags_snapshot() -> Dictionary:
    return _flags.duplicate(true)

func restore_flags(snapshot: Dictionary) -> void:
    _flags = snapshot.duplicate(true)

# ---------------------------------------------------------------------------
# Conditions & effects
# ---------------------------------------------------------------------------

func evaluate_condition(condition: Variant) -> bool:
    if condition == null:
        return true
    if condition is bool:
        return condition
    if not (condition is Dictionary):
        return true
    var c: Dictionary = condition
    if c.has("all"):
        for sub in c["all"]:
            if not evaluate_condition(sub):
                return false
        return true
    if c.has("any"):
        for sub in c["any"]:
            if evaluate_condition(sub):
                return true
        return false
    if c.has("not"):
        return not evaluate_condition(c["not"])
    if c.has("flag"):
        var value = get_flag(String(c["flag"]))
        if c.has("equals"):
            return value == c["equals"]
        return bool(value)
    if c.has("min_xp"):
        return int(_game_state_value("xp_total", 0)) >= int(c["min_xp"])
    if c.has("min_coverage"):
        return float(_game_state_value("map_coverage", 0.0)) >= float(c["min_coverage"])
    if c.has("min_discoveries"):
        var discovered = _game_state_value("discovered_species", {})
        return (discovered as Dictionary).size() >= int(c["min_discoveries"])
    if c.has("resonance_map"):
        return bool(_game_state_value("resonance_map_crafted", false)) == bool(c["resonance_map"])
    if c.has("is_night"):
        var gs := get_node_or_null("/root/GameState")
        var night := false
        if gs != null and gs.has_method("is_night"):
            night = bool(gs.call("is_night"))
        return night == bool(c["is_night"])
    return true

func _apply_effects(effects: Variant) -> void:
    if not (effects is Dictionary) or (effects as Dictionary).is_empty():
        return
    var e: Dictionary = effects
    if e.has("set_flag"):
        for key in e["set_flag"]:
            set_flag(String(key), e["set_flag"][key])
    if e.has("unlock_lore"):
        var codex := get_node_or_null("/root/LoreCodex")
        if codex != null:
            var ids = e["unlock_lore"]
            if ids is Array:
                for id in ids:
                    codex.call("unlock", StringName(String(id)))
            else:
                codex.call("unlock", StringName(String(ids)))
    if e.has("notify"):
        _notify(String(e["notify"]))
    if e.has("objective"):
        var director := get_node_or_null("/root/NarrativeDirector")
        if director != null:
            director.call("set_objective_override", String(e["objective"]))
    if e.has("start_graph"):
        # Defer so the current graph can finish cleanly before chaining.
        call_deferred("start", StringName(String(e["start_graph"])))

func _game_state_value(property_name: String, fallback: Variant) -> Variant:
    var gs := get_node_or_null("/root/GameState")
    if gs == null:
        return fallback
    var value = gs.get(property_name)
    return fallback if value == null else value

func _notify(message: String, severity: StringName = &"info") -> void:
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", message, severity)
