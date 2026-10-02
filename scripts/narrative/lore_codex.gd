extends Node
## Seedrift LoreCodex — tiered, optional lore with unlock conditions and persistence.
##
## Lore entries live in `res://data/narrative/lore.json`:
## {
##   "entries": [
##     {
##       "id": "vess_incident",
##       "tier": 2,
##       "title": "The Vess Incident",
##       "body": "...",
##       "unlock": {"all": [{"flag": "mira_log_8"}, {"flag": "sable_met"}]}
##     }
##   ]
## }
##
## Tier 1 entries are always visible (critical path). Tier 2/3 entries unlock when their
## condition is met. The codex never gates progress — it only rewards curiosity.

signal lore_unlocked(entry_id: StringName, tier: int)
signal codex_changed()

const LORE_PATH := "res://data/narrative/lore.json"

var _entries: Dictionary = {}   # id -> entry dict
var _order: Array = []          # stable display order
var _unlocked: Dictionary = {}  # id -> true
var _poll_accumulator := 0.0
const POLL_INTERVAL := 1.0

func _ready() -> void:
    _load_entries()
    call_deferred("_evaluate_all")

func _load_entries() -> void:
    if not FileAccess.file_exists(LORE_PATH):
        push_warning("LoreCodex: lore file missing at %s" % LORE_PATH)
        return
    var file := FileAccess.open(LORE_PATH, FileAccess.READ)
    if file == null:
        return
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if not (parsed is Dictionary) or not parsed.has("entries"):
        return
    for entry in parsed["entries"]:
        var id := String(entry.get("id", ""))
        if id.is_empty():
            continue
        _entries[id] = entry
        _order.append(id)
        # Tier 1 is surface lore: always unlocked.
        if int(entry.get("tier", 1)) == 1:
            _unlocked[id] = true

func _process(delta: float) -> void:
    _poll_accumulator += delta
    if _poll_accumulator < POLL_INTERVAL:
        return
    _poll_accumulator = 0.0
    _evaluate_all()

func _evaluate_all() -> void:
    for id in _order:
        if _unlocked.has(id):
            continue
        var entry: Dictionary = _entries[id]
        if _condition_met(entry.get("unlock", null)):
            _unlock_internal(id, entry)

func _condition_met(condition: Variant) -> bool:
    if condition == null:
        return true
    var dm := get_node_or_null("/root/DialogueManager")
    if dm == null:
        return false
    return bool(dm.call("evaluate_condition", condition))

func unlock(entry_id: StringName) -> bool:
    var id := String(entry_id)
    if not _entries.has(id) or _unlocked.has(id):
        return false
    _unlock_internal(id, _entries[id])
    return true

func _unlock_internal(id: String, entry: Dictionary) -> void:
    _unlocked[id] = true
    var tier := int(entry.get("tier", 1))
    lore_unlocked.emit(StringName(id), tier)
    codex_changed.emit()
    var event_bus := get_node_or_null("/root/EventBus")
    if event_bus != null:
        event_bus.call("notify", "Codex updated  \u2022  %s" % String(entry.get("title", id)), &"success")

func is_unlocked(entry_id: StringName) -> bool:
    return _unlocked.has(String(entry_id))

func get_entry(entry_id: StringName) -> Dictionary:
    return _entries.get(String(entry_id), {})

func get_entries_by_tier(tier: int) -> Array:
    var result: Array = []
    for id in _order:
        var entry: Dictionary = _entries[id]
        if int(entry.get("tier", 1)) == tier:
            result.append({
                "id": id,
                "title": entry.get("title", id),
                "body": entry.get("body", ""),
                "unlocked": _unlocked.has(id),
            })
    return result

func get_unlocked_count() -> int:
    return _unlocked.size()

func get_total_count() -> int:
    return _entries.size()

func get_snapshot() -> Dictionary:
    return {"unlocked": _unlocked.keys()}

func restore(snapshot: Dictionary) -> void:
    _unlocked.clear()
    for id in snapshot.get("unlocked", []):
        _unlocked[String(id)] = true
    # Re-assert Tier 1 surface lore.
    for id in _order:
        if int(_entries[id].get("tier", 1)) == 1:
            _unlocked[id] = true
    codex_changed.emit()
