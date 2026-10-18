class_name SeedriftHazardField
extends Node3D
## Environmental hazard pressure (design doc 03, M5).
##
## Non-lethal: the hazard meter fills in hostile biomes and drains in safe
## ones. At 100 the player faints, respawns at the last beacon, and loses
## carried samples (M3). Equipping the matching counter splice cuts the fill
## rate to 25%.
##
## Hazard type is derived from the biome tier:
##   T1 none · T2 spore · T3 heat/cold · T4 pressure/darkness

@export var hazard_rate_by_tier: Array = [0.0, 1.1, 2.2, 3.4]
@export var counter_multiplier := 0.25
@export var hazard_regen := 6.0
@export var night_multiplier := 1.2
@export var beacon_safe_radius := 6.0

var hazard := 0.0
var _player: Node3D
var _world: Node3D
var _last_tier := 1

func _ready() -> void:
	_load_balance()
	add_to_group("hazard_fields")
	_world = get_parent() as Node3D
	_player = get_tree().get_first_node_in_group("player") as Node3D

func _load_balance() -> void:
	var path := "res://balance_config.json"
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	if parsed.has("hazard_rate_by_tier"):
		hazard_rate_by_tier.assign(parsed["hazard_rate_by_tier"])
	counter_multiplier = float(parsed.get("hazard_counter_multiplier", counter_multiplier))
	hazard_regen = float(parsed.get("hazard_regen", hazard_regen))
	night_multiplier = float(parsed.get("night_hazard_multiplier", night_multiplier))

func _process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return
	var tier := _tier_at(_player.global_position)
	_last_tier = tier
	var rate := float(hazard_rate_by_tier[clampi(tier - 1, 0, hazard_rate_by_tier.size() - 1)])
	if _is_night() and tier >= 3:
		rate *= night_multiplier
	var weather := get_node_or_null("/root/WeatherController")
	if weather != null and weather.has_method("hazard_multiplier"):
		rate *= float(weather.call("hazard_multiplier", tier))
	if _near_beacon(_player.global_position):
		rate = 0.0
	if rate > 0.0 and not _has_counter(tier):
		hazard = minf(hazard + rate * delta, 100.0)
	elif rate > 0.0:
		hazard = minf(hazard + rate * counter_multiplier * delta, 100.0)
	else:
		hazard = maxf(hazard - hazard_regen * delta, 0.0)
	if hazard >= 100.0:
		_faint()

func _faint() -> void:
	hazard = 0.0
	if _player != null and _player.has_method("faint"):
		_player.call("faint", "hazard collapse")

func _tier_at(position: Vector3) -> int:
	var ecosystem := get_node_or_null("/root/Ecosystem")
	if ecosystem != null and ecosystem.has_method("tier_at"):
		return int(ecosystem.call("tier_at", position))
	return 1

func _near_beacon(position: Vector3) -> bool:
	for node in get_tree().get_nodes_in_group("field_beacons"):
		var beacon := node as Node3D
		if beacon != null and position.distance_to(beacon.global_position) <= beacon_safe_radius:
			return true
	return false

func _has_counter(tier: int) -> bool:
	if _player == null:
		return false
	var splice_manager := _player.get_node_or_null("SpliceManager")
	if splice_manager == null:
		return false
	match tier:
		2:
			return bool(splice_manager.call("has_equipped", &"spore_filter"))
		3:
			return bool(splice_manager.call("has_equipped", &"thermal_weave"))
		4:
			return bool(splice_manager.call("has_equipped", &"pressure_shell"))
	return false

func _is_night() -> bool:
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and game_state.has_method("is_night"):
		return bool(game_state.call("is_night"))
	return false

func hazard_ratio() -> float:
	return clampf(hazard / 100.0, 0.0, 1.0)

func hazard_label() -> String:
	match _last_tier:
		2:
			return "SPORE"
		3:
			return "THERMAL"
		4:
			return "PRESSURE"
	return ""
