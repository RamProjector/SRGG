class_name SeedriftHabitat
extends Node
## Habitat system — the authoritative description of the place the player is in.
##
## A biome is a visual/terrain band; a habitat is what that band *is* to the
## gameplay and audio systems: the ground surface underfoot, the reverb of the
## space, which creatures live there and how densely, and how often the field
## should breathe with ambient life. The AudioDirector, the player controller
## and the creature systems all read from this single table so one biome change
## propagates consistently to footsteps, reverb, ambience and creature calls.

signal habitat_changed(biome: StringName, profile: Dictionary)

const DEFAULT_BIOME: StringName = &"bloomfields"

## biome -> habitat profile.
##   display_name           human readable label
##   surface                ground material used for footsteps
##   reverb                 reverb zone preset id (see AudioDirector.REVERB_ZONES)
##   creature_palette       creature kinds that can call in the ambience bed
##   creature_density       0..1 multiplier on ambient call frequency
##   ambient_call_interval  [min, max] seconds between ambient calls at density 1
##   hazard                 0..1 baseline threat the habitat itself contributes
const PROFILES := {
	&"bloomfields": {"display_name": "Bloomfields", "surface": &"grass", "reverb": &"outdoor", "creature_palette": [&"grazer", &"moth"], "creature_density": 0.55, "ambient_call_interval": [6.0, 12.0], "hazard": 0.0},
	&"fungal_wetland": {"display_name": "Fungal Wetland", "surface": &"water", "reverb": &"indoor", "creature_palette": [&"fungus", &"moth"], "creature_density": 0.7, "ambient_call_interval": [5.0, 10.0], "hazard": 0.1},
	&"relay_scar": {"display_name": "Relay Scar", "surface": &"metal", "reverb": &"metal", "creature_palette": [&"moth"], "creature_density": 0.25, "ambient_call_interval": [9.0, 16.0], "hazard": 0.35},
	&"twilight_ridge": {"display_name": "Twilight Ridge", "surface": &"stone", "reverb": &"outdoor", "creature_palette": [&"grazer", &"moth"], "creature_density": 0.4, "ambient_call_interval": [7.0, 14.0], "hazard": 0.15},
	&"crystal_canopy": {"display_name": "Crystal Canopy", "surface": &"stone", "reverb": &"indoor", "creature_palette": [&"moth"], "creature_density": 0.5, "ambient_call_interval": [6.0, 12.0], "hazard": 0.1},
	&"ember_mire": {"display_name": "Ember Mire", "surface": &"water", "reverb": &"outdoor", "creature_palette": [&"fungus"], "creature_density": 0.45, "ambient_call_interval": [7.0, 13.0], "hazard": 0.4},
	&"saltwind_dunes": {"display_name": "Saltwind Dunes", "surface": &"stone", "reverb": &"outdoor", "creature_palette": [&"moth"], "creature_density": 0.2, "ambient_call_interval": [10.0, 18.0], "hazard": 0.2},
	&"aurora_tundra": {"display_name": "Aurora Tundra", "surface": &"stone", "reverb": &"outdoor", "creature_palette": [&"moth"], "creature_density": 0.25, "ambient_call_interval": [9.0, 16.0], "hazard": 0.2},
	&"tidewater_expanse": {"display_name": "Tidewater Expanse", "surface": &"water", "reverb": &"outdoor", "creature_palette": [&"moth", &"fungus"], "creature_density": 0.6, "ambient_call_interval": [5.0, 11.0], "hazard": 0.25},
	&"deepsea_shelf": {"display_name": "Deepsea Shelf", "surface": &"water", "reverb": &"cave", "creature_palette": [&"fungus"], "creature_density": 0.35, "ambient_call_interval": [8.0, 15.0], "hazard": 0.45},
	&"hollowroot_caverns": {"display_name": "Hollowroot Caverns", "surface": &"metal", "reverb": &"cave", "creature_palette": [&"fungus", &"moth"], "creature_density": 0.3, "ambient_call_interval": [9.0, 17.0], "hazard": 0.5},
	&"crystal_grotto": {"display_name": "Crystal Grotto", "surface": &"metal", "reverb": &"cave", "creature_palette": [&"moth"], "creature_density": 0.4, "ambient_call_interval": [7.0, 14.0], "hazard": 0.3},
}

var current_biome: StringName = DEFAULT_BIOME
var current_profile: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	current_profile = get_profile(current_biome)
	set_process(true)

func _process(_delta: float) -> void:
	# Follow the authoritative biome on GameState so a world script never has to
	# know the habitat system exists.
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		return
	var biome = game_state.get("current_biome")
	if biome != null and biome != current_biome:
		set_biome(biome)

## Set the active biome and broadcast the resolved habitat profile.
func set_biome(biome: StringName) -> void:
	if biome == current_biome and not current_profile.is_empty():
		return
	current_biome = biome
	current_profile = get_profile(biome)
	habitat_changed.emit(current_biome, current_profile)

func get_profile(biome: StringName) -> Dictionary:
	return PROFILES.get(biome, PROFILES[DEFAULT_BIOME])

func get_display_name(biome: StringName = &"") -> String:
	return String(get_profile(_resolve(biome)).get("display_name", "Unknown"))

## Ground surface underfoot for the given biome (defaults to the active biome).
func get_surface(biome: StringName = &"") -> StringName:
	return get_profile(_resolve(biome)).get("surface", &"grass")

## Reverb zone preset id for the given biome.
func get_reverb_zone(biome: StringName = &"") -> StringName:
	return get_profile(_resolve(biome)).get("reverb", &"outdoor")

## Creature kinds that can call in this habitat.
func get_creature_palette(biome: StringName = &"") -> Array:
	return get_profile(_resolve(biome)).get("creature_palette", [])

## 0..1 density multiplier on ambient creature call frequency.
func get_creature_density(biome: StringName = &"") -> float:
	return float(get_profile(_resolve(biome)).get("creature_density", 0.4))

## [min, max] seconds between ambient calls at density 1.
func get_ambient_call_interval(biome: StringName = &"") -> Vector2:
	var interval: Array = get_profile(_resolve(biome)).get("ambient_call_interval", [8.0, 16.0])
	return Vector2(float(interval[0]), float(interval[1]))

## 0..1 baseline threat the habitat itself contributes.
func get_hazard(biome: StringName = &"") -> float:
	return float(get_profile(_resolve(biome)).get("hazard", 0.0))

func get_snapshot() -> Dictionary:
	return {"biome": String(current_biome), "profile": current_profile.duplicate(true)}

func _resolve(biome: StringName) -> StringName:
	return current_biome if biome == &"" else biome
