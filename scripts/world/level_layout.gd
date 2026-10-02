class_name SeedriftLevelLayout
extends RefCounted
## Authored level-layout data source for the Bloomfields landing slice.
##
## Replaces the legacy "random prop scatter" with a hand-authored hub-and-spoke
## layout: a lit Field Beacon hub, three colour-coded spokes (approach / scar /
## basin), framed encounters, and environmental-story clusters.
##
## The layout is data-driven (data/levels/bloomfields_layout.json) so designers
## can iterate without touching code. If the file is missing or malformed the
## engine falls back to a built-in copy of the same layout, so the game never
## breaks on a bad data push.

const LAYOUT_PATH := "res://data/levels/bloomfields_layout.json"

## Prop kinds the environment field knows how to build.
const KNOWN_PROP_KINDS: Array[String] = [
    "rock", "crystals", "reeds", "relay", "giant_fungus", "root_arch",
    "luminous_pool", "spore_motes", "crate", "tripod", "vial", "equipment_plate",
]

var _data: Dictionary = {}
var _loaded_from_file := false

func _init(data: Dictionary = {}) -> void:
    _data = data if not data.is_empty() else _builtin_layout()

## Load the authored layout from disk, falling back to the built-in copy.
static func load_default() -> SeedriftLevelLayout:
    var layout := SeedriftLevelLayout.new()
    if FileAccess.file_exists(LAYOUT_PATH):
        var file := FileAccess.open(LAYOUT_PATH, FileAccess.READ)
        if file != null:
            var parsed: Variant = JSON.parse_string(file.get_as_text())
            if parsed is Dictionary and not (parsed as Dictionary).is_empty():
                layout._data = parsed as Dictionary
                layout._loaded_from_file = true
    return layout

func is_loaded_from_file() -> bool:
    return _loaded_from_file

func get_level_id() -> StringName:
    return StringName(_meta().get("level_id", "bloomfields_landing"))

func get_display_name() -> String:
    return String(_meta().get("display_name", "Bloomfields Landing"))

func get_biome() -> StringName:
    return StringName(_meta().get("biome", "bloomfields"))

func get_playable_extent() -> float:
    return float(_meta().get("playable_extent", 18.0))

func get_spawn_position() -> Vector3:
    return _to_vector3(_dict(_data.get("spawn", {})).get("position", [0.0, 0.0, 14.0]))

func get_spawn_facing_degrees() -> float:
    return float(_dict(_data.get("spawn", {})).get("facing_degrees", 0.0))

func get_hub_position() -> Vector3:
    return _to_vector3(_dict(_data.get("hub", {})).get("position", [0.0, 0.0, 0.0]))

func get_hub_safe_radius() -> float:
    return float(_dict(_data.get("hub", {})).get("safe_radius", 7.0))

func get_props() -> Array:
    return _array(_data.get("props", []))

func get_landmarks() -> Array:
    return _array(_data.get("landmarks", []))

func get_encounters() -> Array:
    return _array(_data.get("encounters", []))

func get_beats() -> Array:
    return _array(_data.get("beats", []))

func get_story_clusters() -> Array:
    return _array(_data.get("story_clusters", []))

func get_props_by_role(role: String) -> Array:
    var result: Array = []
    for entry in get_props():
        var spec := _dict(entry)
        if String(spec.get("role", "")) == role:
            result.append(spec)
    return result

func get_props_by_biome(biome: String) -> Array:
    var result: Array = []
    for entry in get_props():
        var spec := _dict(entry)
        if String(spec.get("biome", "")) == biome:
            result.append(spec)
    return result

func get_landmark(id: String) -> Dictionary:
    for entry in get_landmarks():
        var spec := _dict(entry)
        if String(spec.get("id", "")) == id:
            return spec
    return {}

func get_encounter(id: String) -> Dictionary:
    for entry in get_encounters():
        var spec := _dict(entry)
        if String(spec.get("id", "")) == id:
            return spec
    return {}

func get_prop_kind_counts() -> Dictionary:
    var counts: Dictionary = {}
    for entry in get_props():
        var kind := String(_dict(entry).get("kind", "unknown"))
        counts[kind] = int(counts.get(kind, 0)) + 1
    return counts

## Validate the layout against the level-design readability contract.
## Returns a report dictionary; `ok` is true when no errors were found.
func validate() -> Dictionary:
    var errors: Array[String] = []
    var warnings: Array[String] = []

    var props := get_props()
    if props.is_empty():
        errors.append("Layout contains no props.")

    # Every prop must use a kind the environment field can build.
    for entry in props:
        var spec := _dict(entry)
        var kind := String(spec.get("kind", ""))
        if not KNOWN_PROP_KINDS.has(kind):
            errors.append("Unknown prop kind '%s'." % kind)
        if not spec.has("position"):
            errors.append("Prop of kind '%s' has no position." % kind)

    # Every encounter must name a fallback that exists as a landmark.
    var landmark_ids: Array[String] = []
    for entry in get_landmarks():
        landmark_ids.append(String(_dict(entry).get("id", "")))
    for entry in get_encounters():
        var spec := _dict(entry)
        var fallback := String(spec.get("fallback", ""))
        if fallback.is_empty():
            errors.append("Encounter '%s' has no fallback position." % String(spec.get("id", "?")))
        elif not landmark_ids.has(fallback):
            errors.append("Encounter '%s' fallback '%s' is not a landmark." % [String(spec.get("id", "?")), fallback])
        var options := _array(spec.get("tactical_options", []))
        if options.size() < 2:
            warnings.append("Encounter '%s' has fewer than 2 tactical options." % String(spec.get("id", "?")))

    # The spawn must not sit inside a prop (the legacy build trapped the player).
    var spawn := get_spawn_position()
    for entry in props:
        var spec := _dict(entry)
        var prop_pos := _to_vector3(spec.get("position", [0.0, 0.0, 0.0]))
        if spawn.distance_to(prop_pos) < 2.0:
            errors.append("Prop '%s' is within 2 m of the spawn point." % String(spec.get("kind", "?")))

    # Readability contract flags must all be true.
    var readability := _dict(_data.get("readability", {}))
    for group_key in readability.keys():
        var group := _dict(readability.get(group_key, {}))
        for flag_key in group.keys():
            if not bool(group.get(flag_key, false)):
                warnings.append("Readability flag %s.%s is not satisfied." % [String(group_key), String(flag_key)])

    return {
        "ok": errors.is_empty(),
        "errors": errors,
        "warnings": warnings,
        "prop_count": props.size(),
        "encounter_count": get_encounters().size(),
        "landmark_count": get_landmarks().size(),
        "beat_count": get_beats().size(),
        "story_cluster_count": get_story_clusters().size(),
        "kind_counts": get_prop_kind_counts(),
    }

func _meta() -> Dictionary:
    return _dict(_data.get("meta", {}))

func _dict(value: Variant) -> Dictionary:
    return value as Dictionary if value is Dictionary else {}

func _array(value: Variant) -> Array:
    return value as Array if value is Array else []

func _to_vector3(value: Variant) -> Vector3:
    if value is Array and (value as Array).size() >= 3:
        var arr := value as Array
        return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
    return Vector3.ZERO

## Built-in copy of the authored layout, used when the JSON file is unavailable.
static func _builtin_layout() -> Dictionary:
    return {
        "meta": {
            "level_id": "bloomfields_landing",
            "display_name": "Bloomfields Landing",
            "biome": "bloomfields",
            "playable_extent": 18.0,
        },
        "spawn": {"position": [0.0, 0.0, 14.0], "facing_degrees": 0.0},
        "hub": {"position": [0.0, 0.0, 0.0], "landmark": "field_beacon", "safe_radius": 7.0},
        "beats": [],
        "landmarks": [
            {"id": "field_beacon", "position": [0.0, 0.0, 0.0], "role": "hub", "accent": "amber"},
            {"id": "root_arch_north", "position": [0.0, 0.0, -4.0], "role": "fallback", "accent": "teal"},
            {"id": "relay_line", "position": [9.0, 0.0, -2.0], "role": "resource_reward", "accent": "amber"},
            {"id": "basin_rim", "position": [-13.0, 0.0, 2.0], "role": "story_vantage", "accent": "teal"},
        ],
        "encounters": [
            {"id": "E01", "actor": "lumen_moth", "position": [0.0, 2.5, 0.0], "fallback": "field_beacon",
             "tactical_options": ["scan from any distance", "lead the orbiting reticle"]},
            {"id": "E02", "actor": "bloomfields_grazer", "position": [0.0, 0.0, -9.0], "fallback": "root_arch_north",
             "tactical_options": ["walk slowly from reed cover", "circle wide and scan at range"]},
            {"id": "E03", "actor": "bloomfields_grazer", "position": [0.0, 0.0, -9.0], "fallback": "root_arch_north",
             "tactical_options": ["sample while it forages", "sample while it is alert"]},
            {"id": "E04", "actor": "resonant_signal_shard", "position": [9.0, 0.0, -2.0], "fallback": "relay_line",
             "tactical_options": ["scan from the obelisk line", "approach along the receding obelisks"]},
            {"id": "E05", "actor": "luminous_basin", "position": [-11.0, 0.0, 2.0], "fallback": "basin_rim",
             "tactical_options": ["observe from the basin rim"]},
        ],
        "story_clusters": [],
        "props": [
            {"kind": "root_arch", "position": [0.0, 0.0, -4.0], "rotation_degrees": 0.0, "scale": 1.0, "biome": "bloomfields", "role": "landmark"},
            {"kind": "reeds", "position": [-1.5, 0.0, -5.5], "rotation_degrees": 0.0, "scale": 1.0, "biome": "bloomfields", "role": "cover"},
            {"kind": "reeds", "position": [1.8, 0.0, -6.0], "rotation_degrees": 0.0, "scale": 1.1, "biome": "bloomfields", "role": "cover"},
            {"kind": "giant_fungus", "position": [-2.5, 0.0, -7.5], "rotation_degrees": 0.0, "scale": 1.0, "biome": "bloomfields", "role": "sightline_break"},
            {"kind": "reeds", "position": [2.2, 0.0, -8.0], "rotation_degrees": 0.0, "scale": 0.95, "biome": "bloomfields", "role": "cover"},
            {"kind": "relay", "position": [5.0, 0.0, -1.0], "rotation_degrees": 5.0, "scale": 1.0, "biome": "relay_scar", "role": "landmark"},
            {"kind": "relay", "position": [7.0, 0.0, -1.5], "rotation_degrees": 12.0, "scale": 1.0, "biome": "relay_scar", "role": "landmark"},
            {"kind": "relay", "position": [9.0, 0.0, -2.0], "rotation_degrees": 22.0, "scale": 1.0, "biome": "relay_scar", "role": "landmark"},
            {"kind": "luminous_pool", "position": [-9.0, 0.0, 1.0], "rotation_degrees": 0.0, "scale": 1.0, "biome": "bloomfields", "role": "story"},
            {"kind": "luminous_pool", "position": [-11.0, 0.0, 3.0], "rotation_degrees": 0.0, "scale": 1.2, "biome": "bloomfields", "role": "story"},
            {"kind": "root_arch", "position": [-13.0, 0.0, 2.0], "rotation_degrees": 90.0, "scale": 1.0, "biome": "bloomfields", "role": "landmark"},
            {"kind": "rock", "position": [-4.0, 0.0, 3.0], "rotation_degrees": 0.0, "scale": 1.1, "biome": "bloomfields", "role": "dressing"},
            {"kind": "rock", "position": [4.5, 0.0, -3.0], "rotation_degrees": 0.0, "scale": 0.9, "biome": "bloomfields", "role": "dressing"},
            {"kind": "crystals", "position": [6.0, 0.0, 1.5], "rotation_degrees": 0.0, "scale": 1.0, "biome": "relay_scar", "role": "dressing"},
            {"kind": "spore_motes", "position": [0.0, 0.0, 5.0], "rotation_degrees": 0.0, "scale": 1.0, "biome": "bloomfields", "role": "ambient"},
        ],
        "readability": {
            "critical_path": {"exit_visible_within_3s": true, "critical_path_brighter_than_optional": true, "no_false_exits": true},
            "encounter": {"actors_visible_before_engagement": true, "min_two_tactical_options": true, "fallback_spatially_obvious": true},
            "exploration": {"optional_areas_colour_coded": true, "reward_visible_from_choice_point": true, "no_junction_ambiguity": true},
        },
    }
