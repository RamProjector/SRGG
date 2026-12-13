extends Node
## Seedrift dynamic weather (autoload: /root/WeatherController).
##
## Cycles Clear / Rain / Storm / Spore Fog on timed, weighted transitions biased
## by the player's current biome tier. Other systems never import this script;
## they query the multipliers below via get_node_or_null("/root/WeatherController").
## All tuning lives in balance_config.json -> "weather".

signal weather_changed(weather: StringName)

const CLEAR := &"clear"
const RAIN := &"rain"
const STORM := &"storm"
const SPORE_FOG := &"spore_fog"
const STATES: Array[StringName] = [CLEAR, RAIN, STORM, SPORE_FOG]
const LABELS := {
	&"clear": "Clear",
	&"rain": "Rain",
	&"storm": "Storm",
	&"spore_fog": "Spore Fog",
}

var current_weather: StringName = CLEAR
var time_remaining := 90.0
var auto_cycle := true

var _min_duration := 60.0
var _max_duration := 150.0
var _tier_weights := {
	"1": {"clear": 6.0, "rain": 3.0, "storm": 0.5, "spore_fog": 0.5},
	"2": {"clear": 4.0, "rain": 3.0, "storm": 1.5, "spore_fog": 1.5},
	"3": {"clear": 3.0, "rain": 2.0, "storm": 2.5, "spore_fog": 2.5},
	"4": {"clear": 2.0, "rain": 2.0, "storm": 3.0, "spore_fog": 3.0},
}
# hazard multipliers indexed by tier-1 (tier 1 has no hazard).
var _hazard := {
	"clear": [1.0, 1.0, 1.0, 1.0],
	"rain": [1.0, 0.85, 1.1, 1.0],
	"storm": [1.0, 0.7, 1.3, 1.15],
	"spore_fog": [1.0, 1.0, 1.4, 1.25],
}
var _scanner := {"clear": 1.0, "rain": 0.95, "storm": 0.85, "spore_fog": 0.75}
var _rd := {"clear": 1.0, "rain": 1.0, "storm": 1.35, "spore_fog": 1.1}
var _noise := {"clear": 1.0, "rain": 0.7, "storm": 0.5, "spore_fog": 0.85}

var _label: Label

func _ready() -> void:
	_load_balance()
	time_remaining = randf_range(_min_duration, _max_duration)
	_build_hud()
	_refresh_hud()

func _load_balance() -> void:
	var file := FileAccess.open("res://balance_config.json", FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var cfg = parsed.get("weather", {})
	if typeof(cfg) != TYPE_DICTIONARY:
		return
	_min_duration = float(cfg.get("min_duration", _min_duration))
	_max_duration = float(cfg.get("max_duration", _max_duration))
	_tier_weights = cfg.get("tier_weights", _tier_weights)
	_hazard = cfg.get("hazard_multipliers", _hazard)
	_scanner = cfg.get("scanner_quality_multipliers", _scanner)
	_rd = cfg.get("rd_multipliers", _rd)
	_noise = cfg.get("noise_multipliers", _noise)

func _process(delta: float) -> void:
	if not auto_cycle:
		return
	time_remaining -= delta
	if time_remaining <= 0.0:
		set_weather(_roll_next(_current_tier()))

func _current_tier() -> int:
	var ecosystem := get_tree().get_first_node_in_group("ecosystem")
	if ecosystem == null:
		ecosystem = get_node_or_null("/root/Ecosystem")
	if ecosystem != null and ecosystem.has_method("current_tier"):
		return int(ecosystem.call("current_tier"))
	return 1

func _roll_next(tier: int) -> StringName:
	var weights: Dictionary = _tier_weights.get(str(clampi(tier, 1, 4)), {})
	var total := 0.0
	for state in STATES:
		total += float(weights.get(String(state), 1.0))
	var roll := randf() * total
	for state in STATES:
		roll -= float(weights.get(String(state), 1.0))
		if roll <= 0.0:
			return state
	return CLEAR

func set_weather(weather: StringName, duration := -1.0) -> void:
	if not STATES.has(weather):
		return
	var changed := weather != current_weather
	current_weather = weather
	time_remaining = duration if duration > 0.0 else randf_range(_min_duration, _max_duration)
	_refresh_hud()
	if changed:
		weather_changed.emit(current_weather)
		var event_bus := get_node_or_null("/root/EventBus")
		if event_bus != null and event_bus.has_method("notify"):
			event_bus.call("notify", "Weather: %s" % weather_label(), &"info")

# --- Queries -------------------------------------------------------------

func hazard_multiplier(tier: int) -> float:
	var row = _hazard.get(String(current_weather), [1.0])
	if typeof(row) != TYPE_ARRAY or row.is_empty():
		return 1.0
	return float(row[clampi(tier - 1, 0, row.size() - 1)])

func scan_quality_multiplier() -> float:
	return float(_scanner.get(String(current_weather), 1.0))

func rd_multiplier() -> float:
	return float(_rd.get(String(current_weather), 1.0))

func noise_multiplier() -> float:
	return float(_noise.get(String(current_weather), 1.0))

func is_storm() -> bool:
	return current_weather == STORM

func weather_label() -> String:
	return String(LABELS.get(current_weather, "Clear"))

# --- Save / load ---------------------------------------------------------

func get_snapshot() -> Dictionary:
	return {"weather": String(current_weather), "time_remaining": time_remaining}

func validate_snapshot(snapshot: Dictionary) -> bool:
	if snapshot.is_empty():
		return true
	var weather := StringName(str(snapshot.get("weather", "clear")))
	var time_remaining := float(snapshot.get("time_remaining", -1.0))
	return STATES.has(weather) and is_finite(time_remaining) and time_remaining >= 0.0

func restore(snapshot: Dictionary) -> void:
	if not validate_snapshot(snapshot):
		return
	if snapshot.is_empty():
		return
	var weather := StringName(str(snapshot.get("weather", "clear")))
	set_weather(weather, float(snapshot.get("time_remaining", -1.0)))

# --- HUD -----------------------------------------------------------------

func _build_hud() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	_label = Label.new()
	_label.anchor_left = 1.0
	_label.anchor_right = 1.0
	_label.offset_left = -220.0
	_label.offset_right = -16.0
	_label.offset_top = 16.0
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(_label)

func _refresh_hud() -> void:
	if _label == null:
		return
	var icons := {&"clear": "☀", &"rain": "☂", &"storm": "⚡", &"spore_fog": "≋"}
	_label.text = "%s  %s" % [icons.get(current_weather, ""), weather_label()]
