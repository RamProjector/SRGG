extends Node
## Compact regional atmosphere simulation. Concentrations are mixing ratios (0..1).
## It is a gameplay-scale transport model, not a CFD or planetary climate solver.

signal exposure_warning(message: String)

const SAVE_SCHEMA := 1
const STEP_SECONDS := 2.0
const MAX_STEPS_PER_FRAME := 2
const MAX_REGIONS := 96
const DIFFUSION_RATE := 0.035
const ADVECTION_RATE := 0.12
const SPECIES := [&"nitrogen", &"oxygen", &"carbon_dioxide", &"methane", &"ammonia", &"hydrogen_sulfide", &"sulfur_dioxide", &"water_vapor", &"spores"]
const BASE_AIR := {
	"nitrogen": 0.7808, "oxygen": 0.2095, "carbon_dioxide": 0.00042,
	"methane": 0.000002, "ammonia": 0.000001, "hydrogen_sulfide": 0.000001,
	"sulfur_dioxide": 0.000001, "water_vapor": 0.008, "spores": 0.00001
}
const BIOME_GAS := {
	"bloomfields": {"oxygen": 0.004, "carbon_dioxide": -0.00015, "water_vapor": 0.012},
	"fungal_wetland": {"carbon_dioxide": 0.0012, "methane": 0.0008, "spores": 0.012, "water_vapor": 0.025},
	"relay_scar": {"sulfur_dioxide": 0.0015, "ammonia": 0.0002},
	"twilight_ridge": {"water_vapor": -0.003},
	"crystal_canopy": {"oxygen": 0.002, "spores": 0.0002},
	"ember_mire": {"carbon_dioxide": 0.004, "sulfur_dioxide": 0.003, "methane": 0.001},
	"saltwind_dunes": {"water_vapor": -0.006},
	"aurora_tundra": {"water_vapor": -0.004},
	"tidewater_expanse": {"water_vapor": 0.025},
	"deepsea_shelf": {"oxygen": -0.035, "carbon_dioxide": 0.018, "water_vapor": 0.04},
	"hollowroot_caverns": {"oxygen": -0.055, "carbon_dioxide": 0.025, "methane": 0.004, "hydrogen_sulfide": 0.001, "spores": 0.02},
	"crystal_grotto": {"oxygen": -0.025, "carbon_dioxide": 0.012, "spores": 0.002}
}

var _regions: Dictionary = {}
var _local_sources: Dictionary = {}
var _accumulator := 0.0
var _simulation_time := 0.0
var _world: Node
var _region_simulation: Node
var _last_warning := ""

func _ready() -> void:
	_world = get_tree().get_first_node_in_group("planetary_world")
	_region_simulation = get_node_or_null("/root/RegionSimulation")

func _process(delta: float) -> void:
	_accumulator = minf(_accumulator + maxf(delta, 0.0), STEP_SECONDS * MAX_STEPS_PER_FRAME * 2.0)
	var steps := 0
	while _accumulator >= STEP_SECONDS and steps < MAX_STEPS_PER_FRAME:
		_accumulator -= STEP_SECONDS
		_simulation_time += STEP_SECONDS
		_step()
		steps += 1

## Registers a bounded local emitter (vent, fire, organism colony, or leak).
## Emissions are mixing-ratio units per simulated second; lifetime <= 0 is persistent.
func set_local_source(source_id: String, position: Vector3, radius: float, emissions: Dictionary, lifetime_seconds := 0.0) -> bool:
	if source_id.is_empty() or source_id.length() > 128 or not _finite_vector(position) or not is_finite(radius) or radius <= 0.0 or radius > 256.0:
		return false
	if _local_sources.size() >= 128 and not _local_sources.has(source_id):
		return false
	var normalized_emissions := {}
	for species in emissions:
		var species_key := String(species)
		var rate := float(emissions[species])
		if not SPECIES.has(StringName(species_key)) or not is_finite(rate) or absf(rate) > 0.02:
			return false
		normalized_emissions[species_key] = rate
	_local_sources[source_id] = {"position": [position.x, position.y, position.z], "radius": radius, "emissions": normalized_emissions, "expires_at": _simulation_time + lifetime_seconds if lifetime_seconds > 0.0 else -1.0}
	return true

func remove_local_source(source_id: String) -> void:
	_local_sources.erase(source_id)

func _decode_position(value: Variant) -> Vector3:
	if typeof(value) != TYPE_ARRAY or value.size() != 3:
		return Vector3.ZERO
	return Vector3(float(value[0]), float(value[1]), float(value[2]))

func _finite_vector(value: Vector3) -> bool:
	return is_finite(value.x) and is_finite(value.y) and is_finite(value.z)

func sample_at(position: Vector3) -> Dictionary:
	_resolve_world()
	var key := _region_key(position)
	if key.is_empty():
		return _safe_air()
	var state: Dictionary = _regions.get(key, {})
	if state.is_empty():
		state = _create_region(key, position)
		_regions[key] = state
	_ensure_region_derived_fields(key)
	state = _regions.get(key, state)
	_sync_geologic_vent_source(key, state)
	var gases: Dictionary = _sample_vertical_gases(state, maxf(position.y, 0.0))
	var local_delta := _local_concentration_delta(position)
	for species in local_delta:
		gases[species] = clampf(float(gases.get(species, 0.0)) + float(local_delta[species]), 0.0, 0.95)
	var oxygen := clampf(float(gases.get("oxygen", BASE_AIR["oxygen"])), 0.0, 1.0)
	var toxic := 0.0
	toxic += float(gases.get("carbon_dioxide", 0.0)) * 1.0
	toxic += float(gases.get("methane", 0.0)) * 0.15
	toxic += float(gases.get("ammonia", 0.0)) * 12.0
	toxic += float(gases.get("hydrogen_sulfide", 0.0)) * 30.0
	toxic += float(gases.get("sulfur_dioxide", 0.0)) * 20.0
	toxic += float(gases.get("spores", 0.0)) * 2.0
	var altitude := maxf(position.y, -1000.0)
	var pressure := maxf(float(state.get("pressure_kpa", 101.325)) * exp(-altitude / 8500.0), 1.0)
	var oxygen_partial_pressure := pressure * oxygen
	var oxygen_hazard_level := 2 if oxygen < 0.10 or oxygen_partial_pressure < 10.0 else (1 if oxygen < 0.16 or oxygen_partial_pressure < 16.0 else 0)
	var toxicity_hazard_level := 2 if toxic >= 0.08 else (1 if toxic >= 0.025 else 0)
	return {
		"region_key": key, "gases": gases.duplicate(true), "oxygen_fraction": oxygen,
		"oxygen_partial_pressure_kpa": oxygen_partial_pressure, "oxygen_hazard_level": oxygen_hazard_level, "toxicity_hazard_level": toxicity_hazard_level, "pressure_kpa": pressure,
		"temperature_c": float(state.get("temperature_c", 20.0)) - maxf(position.y, 0.0) * 0.0065,
		"atmospheric_layer": _layer_name(position.y),
		"relative_humidity": float(state.get("relative_humidity", 0.5)),
		"cloud_fraction": float(state.get("cloud_fraction", 0.0)),
		"cloud_water_mm": float(state.get("cloud_water_mm", 0.0)),
		"wind": state.get("wind", Vector2.ZERO), "toxicity_index": toxic,
		"breathable": oxygen >= 0.16 and pressure * oxygen >= 16.0 and toxic < 0.025,
		"hazard_level": maxi(oxygen_hazard_level, toxicity_hazard_level)
	}

func _safe_air() -> Dictionary:
	return {"gases": BASE_AIR.duplicate(true), "oxygen_fraction": 0.2095, "oxygen_partial_pressure_kpa": 21.2, "pressure_kpa": 101.325, "temperature_c": 20.0, "wind": Vector2.ZERO, "toxicity_index": 0.0, "oxygen_hazard_level": 0, "toxicity_hazard_level": 0, "breathable": true, "hazard_level": 0}

func _region_key(position: Vector3) -> String:
	if _region_simulation != null and _region_simulation.has_method("region_key_for_position"):
		return String(_region_simulation.call("region_key_for_position", position))
	return ""

func _create_region(key: String, position: Vector3) -> Dictionary:
	_resolve_world()
	var sample: Dictionary = _world.call("sample_biome", position) if _world != null and _world.has_method("sample_biome") else {}
	var biome := String(sample.get("name", "bloomfields"))
	var gases: Dictionary = BASE_AIR.duplicate(true)
	for species in BIOME_GAS.get(biome, {}):
		gases[species] = clampf(float(gases.get(species, 0.0)) + float(BIOME_GAS[biome][species]), 0.0, 0.95)
	var terrain: Dictionary = sample.get("terrain", {})
	var tectonics: Dictionary = terrain.get("tectonics", {})
	var volcanism := clampf(float(tectonics.get("volcanism", 0.0)), 0.0, 1.0)
	gases["sulfur_dioxide"] = clampf(float(gases["sulfur_dioxide"]) + volcanism * 0.006, 0.0, 0.1)
	gases["carbon_dioxide"] = clampf(float(gases["carbon_dioxide"]) + volcanism * 0.002, 0.0, 0.1)
	var temperature := (float(terrain.get("temperature", 0.5)) - 0.5) * 70.0
	var terrain_elevation_m := clampf(float(terrain.get("elevation", 0.0)) * 450.0, -1000.0, 6000.0)
	var surface_pressure := clampf(101.325 * exp(-terrain_elevation_m / 8500.0), 20.0, 120.0)
	var seed_value := hash("%s:%s" % [str(_world.get("planet_seed")) if _world != null else "seed", key])
	var angle := float(seed_value & 65535) / 65535.0 * TAU
	return {"region_key": key, "biome": biome, "gases": gases, "vertical_gases": [_make_vertical_profile(gases, 0.35), _make_vertical_profile(gases, 0.08)], "temperature_c": temperature, "pressure_kpa": surface_pressure, "terrain_elevation_m": terrain_elevation_m, "vent_strength": volcanism, "wind": Vector2(cos(angle), sin(angle)) * (1.0 + float((seed_value >> 16) & 7) * 0.35), "updated_at": _simulation_time}

func _step() -> void:
	# Expire leased sources even when no player is present to anchor regional transport.
	_expire_local_sources()
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var center_key := _region_key(player.global_position)
	if center_key.is_empty():
		return
	_ensure_neighborhood(center_key, player.global_position)
	var keys: Array = _regions.keys()
	keys.sort()
	var next_states: Dictionary = {}
	for key_value in keys:
		var key := String(key_value)
		var state: Dictionary = _regions[key].duplicate(true)
		var gases: Dictionary = state.get("gases", {}).duplicate(true)
		var wind: Vector2 = state.get("wind", Vector2.ZERO)
		_ensure_vertical_profiles(state, gases)
		var weather := get_node_or_null("/root/WeatherController")
		if weather != null and weather.has_method("is_storm") and weather.call("is_storm"):
			wind *= 1.8
		var neighbors := _neighbor_keys(key)
		wind = _apply_pressure_gradient_wind(key, state, neighbors, wind)
		wind = _terrain_channelled_wind(_region_center(key), wind)
		for species in SPECIES:
			var concentration := float(gases.get(String(species), 0.0))
			var neighbor_mean := concentration
			var neighbor_count := 0
			for neighbor_key in neighbors:
				var neighbor_state: Dictionary = _regions.get(neighbor_key, {})
				if neighbor_state.is_empty():
					continue
				neighbor_mean += float(neighbor_state.get("gases", {}).get(String(species), concentration))
				neighbor_count += 1
			if neighbor_count > 0:
				neighbor_mean = (neighbor_mean - concentration) / float(neighbor_count)
				concentration += (neighbor_mean - concentration) * DIFFUSION_RATE
			var upstream_key := _upwind_key(key, wind)
			var upstream: Dictionary = _regions.get(upstream_key, {})
			if not upstream.is_empty():
				var upstream_value := float(upstream.get("gases", {}).get(String(species), concentration))
				concentration += (upstream_value - concentration) * ADVECTION_RATE * clampf(wind.length() / 5.0, 0.0, 1.0)
			var biome := String(state.get("biome", "bloomfields"))
			var target_delta := float(BIOME_GAS.get(biome, {}).get(String(species), 0.0))
			var ecology := _region_ecology(key)
			if species == &"carbon_dioxide":
				target_delta += float(ecology.get("biomass", 0.0)) * 0.0000005
			elif species == &"oxygen":
				target_delta += float(ecology.get("biomass", 0.0)) * 0.00000025
			elif species == &"spores":
				var fungal_biomass_total := 0.0
				var fungal_biomass_value: Variant = ecology.get("fungal_biomass", {})
				if typeof(fungal_biomass_value) == TYPE_DICTIONARY:
					for biomass_value in fungal_biomass_value.values():
						if typeof(biomass_value) == TYPE_FLOAT or typeof(biomass_value) == TYPE_INT:
							fungal_biomass_total += maxf(float(biomass_value), 0.0)
				elif typeof(fungal_biomass_value) == TYPE_FLOAT or typeof(fungal_biomass_value) == TYPE_INT:
					fungal_biomass_total = maxf(float(fungal_biomass_value), 0.0)
				target_delta += fungal_biomass_total * 0.000002
			concentration = move_toward(concentration, clampf(float(BASE_AIR.get(String(species), 0.0)) + target_delta, 0.0, 0.95), 0.0015)
			if species == &"water_vapor":
				var temperature := float(state.get("temperature_c", 20.0))
				concentration = clampf(concentration + maxf(temperature, 0.0) * 0.000002, 0.0, 0.25)
			gases[String(species)] = clampf(concentration, 0.0, 0.95)
		# Slow oxidation and deposition reactions prevent indefinite gas accumulation.
		var methane_oxidation := minf(float(gases.get("methane", 0.0)) * 0.0008, float(gases.get("oxygen", 0.0)) * 0.0002)
		gases["methane"] = maxf(float(gases.get("methane", 0.0)) - methane_oxidation, 0.0)
		gases["oxygen"] = maxf(float(gases.get("oxygen", 0.0)) - methane_oxidation * 2.0, 0.0)
		gases["carbon_dioxide"] = clampf(float(gases.get("carbon_dioxide", 0.0)) + methane_oxidation, 0.0, 0.95)
		gases["hydrogen_sulfide"] = maxf(float(gases.get("hydrogen_sulfide", 0.0)) - 0.00003, 0.0)
		gases["sulfur_dioxide"] = maxf(float(gases.get("sulfur_dioxide", 0.0)) - 0.00002, 0.0)
		state["gases"] = gases
		state["vertical_gases"] = _advance_vertical_profiles(key, state, gases, wind)
		_advance_cloud_microphysics(state, gases)
		state["wind"] = wind.rotated(0.035).limit_length(5.0)
		state["updated_at"] = _simulation_time
		next_states[key] = state
	_regions.merge(next_states, true)
	_apply_local_source_fluxes()
	_prune_regions(center_key)

## Returns the weather baseline plus regional cloud-water precipitation.
## Cloud water is advanced on the atmosphere fixed step, then consumed by
## regional hydrology as that region receives its next ecological step.
func consume_precipitation_for_region(region_key: String, elapsed_seconds: float, weather_baseline_mm_s: float) -> float:
	var baseline := clampf(weather_baseline_mm_s, 0.0, 0.45) if is_finite(weather_baseline_mm_s) else 0.0
	if not is_finite(elapsed_seconds) or elapsed_seconds <= 0.0:
		return baseline
	var state: Dictionary = _regions.get(region_key, {})
	if state.is_empty():
		return baseline
	var pending_mm := clampf(float(state.get("pending_precipitation_mm", 0.0)), 0.0, 250.0)
	# Preserve any water that exceeds the hydrology step's rate ceiling.
	# It will be delivered on a later regional update rather than discarded.
	var available_rate := maxf(0.45 - baseline, 0.0)
	var consumed_mm := minf(pending_mm, available_rate * elapsed_seconds)
	state["pending_precipitation_mm"] = maxf(pending_mm - consumed_mm, 0.0)
	_regions[region_key] = state
	return clampf(baseline + consumed_mm / elapsed_seconds, 0.0, 0.45)

func _saturation_mixing_ratio(temperature_c: float, pressure_kpa: float) -> float:
	# Tetens saturation-vapor-pressure approximation, converted to a
	# water-vapor mixing ratio. This is intentionally a compact game model.
	var temperature := clampf(temperature_c, -60.0, 60.0)
	var saturation_hpa := 6.112 * exp((17.67 * temperature) / (temperature + 243.5))
	var pressure_hpa := maxf(pressure_kpa * 10.0, saturation_hpa + 1.0)
	var vapor_hpa := minf(saturation_hpa, pressure_hpa * 0.95)
	return clampf(0.622 * vapor_hpa / maxf(pressure_hpa - vapor_hpa, 1.0), 0.0001, 0.35)

func _advance_cloud_microphysics(state: Dictionary, gases: Dictionary) -> void:
	var temperature := float(state.get("temperature_c", 20.0))
	var pressure := maxf(float(state.get("pressure_kpa", 101.325)), 1.0)
	var saturation := _saturation_mixing_ratio(temperature, pressure)
	var vapor := clampf(float(gases.get("water_vapor", BASE_AIR["water_vapor"])), 0.0, 0.35)
	var cloud_water := clampf(float(state.get("cloud_water_mm", 0.0)), 0.0, 250.0)
	var condensation_target := saturation * 0.88
	if vapor > condensation_target:
		var condensed_ratio := minf(vapor - condensation_target, 0.0025)
		vapor -= condensed_ratio
		cloud_water = minf(cloud_water + condensed_ratio * 1000.0, 250.0)
	elif cloud_water > 0.0:
		var evaporation_ratio := minf(minf(cloud_water / 1000.0, condensation_target - vapor) * 0.04, 0.00035)
		vapor += evaporation_ratio
		cloud_water = maxf(cloud_water - evaporation_ratio * 1000.0, 0.0)
	gases["water_vapor"] = clampf(vapor, 0.0, 0.35)
	var humidity := vapor / maxf(saturation, 0.0001)
	var cloud_fraction := clampf((humidity - 0.58) / 0.42, 0.0, 1.0)
	var weather := get_node_or_null("/root/WeatherController")
	var weather_state := String(weather.get("current_weather")) if weather != null else "clear"
	var rain_eligible := weather_state == "rain" or weather_state == "storm" or weather_state == "spore_fog"
	var precipitation_rate := 0.0
	if rain_eligible and cloud_water > 0.1:
		var release_fraction := 0.12 if weather_state == "spore_fog" else (0.28 if weather_state == "storm" else 0.20)
		precipitation_rate = minf(cloud_water / STEP_SECONDS * release_fraction, 0.12)
		cloud_water = maxf(cloud_water - precipitation_rate * STEP_SECONDS, 0.0)
	elif cloud_water > 12.0:
		# Convective overflow can precipitate even after the weather state changes.
		precipitation_rate = minf((cloud_water - 12.0) / STEP_SECONDS * 0.08, 0.035)
		cloud_water = maxf(cloud_water - precipitation_rate * STEP_SECONDS, 0.0)
	state["cloud_water_mm"] = cloud_water
	state["cloud_fraction"] = cloud_fraction
	state["relative_humidity"] = clampf(humidity, 0.0, 2.0)
	state["precipitation_rate_mm_s"] = precipitation_rate
	state["pending_precipitation_mm"] = clampf(float(state.get("pending_precipitation_mm", 0.0)) + precipitation_rate * STEP_SECONDS, 0.0, 250.0)

func _make_vertical_profile(surface_gases: Dictionary, surface_influence: float) -> Dictionary:
	var profile: Dictionary = BASE_AIR.duplicate(true)
	for species in SPECIES:
		var species_key := String(species)
		profile[species_key] = lerpf(float(BASE_AIR.get(species_key, 0.0)), float(surface_gases.get(species_key, BASE_AIR.get(species_key, 0.0))), surface_influence)
	return profile

func _ensure_vertical_profiles(state: Dictionary, surface_gases: Dictionary) -> void:
	var layers: Variant = state.get("vertical_gases", null)
	if typeof(layers) == TYPE_ARRAY and layers.size() == 2:
		return
	state["vertical_gases"] = [_make_vertical_profile(surface_gases, 0.35), _make_vertical_profile(surface_gases, 0.08)]

func _advance_vertical_profiles(region_key: String, state: Dictionary, surface_gases: Dictionary, wind: Vector2) -> Array:
	_ensure_vertical_profiles(state, surface_gases)
	var old_layers: Array = state.get("vertical_gases", [])
	var next_layers: Array = []
	var previous_layer: Dictionary = surface_gases
	var neighbors := _neighbor_keys(region_key)
	var upstream_key := _upwind_key(region_key, wind)
	for layer_index in range(2):
		var current: Dictionary = old_layers[layer_index].duplicate(true)
		var upstream_state: Dictionary = _regions.get(upstream_key, {})
		var upstream_layers: Array = upstream_state.get("vertical_gases", []) if not upstream_state.is_empty() else []
		var upstream: Dictionary = upstream_layers[layer_index] if upstream_layers.size() == 2 else current
		for species in SPECIES:
			var species_key := String(species)
			var concentration := float(current.get(species_key, BASE_AIR.get(species_key, 0.0)))
			var neighbor_mean := concentration
			var neighbor_count := 0
			for neighbor_key in neighbors:
				var neighbor_state: Dictionary = _regions.get(neighbor_key, {})
				var neighbor_layers: Array = neighbor_state.get("vertical_gases", []) if not neighbor_state.is_empty() else []
				if neighbor_layers.size() != 2:
					continue
				var neighbor_gases: Dictionary = neighbor_layers[layer_index]
				neighbor_mean += float(neighbor_gases.get(species_key, concentration))
				neighbor_count += 1
			if neighbor_count > 0:
				neighbor_mean = (neighbor_mean - concentration) / float(neighbor_count)
				concentration += (neighbor_mean - concentration) * DIFFUSION_RATE * 0.7
			var upstream_value := float(upstream.get(species_key, concentration))
			concentration += (upstream_value - concentration) * ADVECTION_RATE * 0.55 * clampf(wind.length() / 5.0, 0.0, 1.0)
			var exchange_rate := 0.035 if layer_index == 0 else 0.012
			concentration += (float(previous_layer.get(species_key, concentration)) - concentration) * exchange_rate
			var biome := String(state.get("biome", "bloomfields"))
			var biome_offset := float(BIOME_GAS.get(biome, {}).get(species_key, 0.0))
			var attenuation := 0.35 if layer_index == 0 else 0.08
			var target := clampf(float(BASE_AIR.get(species_key, 0.0)) + biome_offset * attenuation, 0.0, 0.95)
			concentration = move_toward(concentration, target, 0.00045)
			if species == &"spores":
				concentration *= 0.997
			current[species_key] = clampf(concentration, 0.0, 0.95)
		next_layers.append(current)
		previous_layer = current
	return next_layers

func _sample_vertical_gases(state: Dictionary, altitude: float) -> Dictionary:
	var surface: Dictionary = state.get("gases", BASE_AIR).duplicate(true)
	var layers: Variant = state.get("vertical_gases", null)
	if typeof(layers) != TYPE_ARRAY or layers.size() != 2:
		return surface
	var boundary: Dictionary = layers[0]
	var upper: Dictionary = layers[1]
	var blend := 0.0
	var lower: Dictionary = surface
	var higher: Dictionary = boundary
	if altitude > 120.0 and altitude <= 900.0:
		blend = clampf((altitude - 120.0) / 780.0, 0.0, 1.0)
	elif altitude > 900.0:
		lower = boundary
		higher = upper
		blend = clampf((altitude - 900.0) / 1800.0, 0.0, 1.0)
	var result := {}
	for species in SPECIES:
		var species_key := String(species)
		result[species_key] = lerpf(float(lower.get(species_key, BASE_AIR.get(species_key, 0.0))), float(higher.get(species_key, BASE_AIR.get(species_key, 0.0))), blend)
	return result

func _layer_name(altitude: float) -> String:
	if altitude <= 120.0:
		return "surface"
	if altitude <= 900.0:
		return "boundary"
	return "upper"

func _ensure_region_derived_fields(region_key: String) -> void:
	if not _regions.has(region_key):
		return
	var state: Dictionary = _regions[region_key].duplicate(true)
	if state.has("vent_strength") and state.has("terrain_elevation_m"):
		return
	_resolve_world()
	if _world == null or not _world.has_method("sample_biome"):
		return
	var sample: Dictionary = _world.call("sample_biome", _region_center(region_key))
	var terrain: Dictionary = sample.get("terrain", {})
	var tectonics: Dictionary = terrain.get("tectonics", {})
	var volcanism := clampf(float(tectonics.get("volcanism", 0.0)), 0.0, 1.0)
	var elevation_m := clampf(float(terrain.get("elevation", 0.0)) * 450.0, -1000.0, 6000.0)
	state["vent_strength"] = volcanism
	state["terrain_elevation_m"] = elevation_m
	state["pressure_kpa"] = clampf(101.325 * exp(-elevation_m / 8500.0), 20.0, 120.0)
	_regions[region_key] = state

func _sync_geologic_vent_source(region_key: String, state: Dictionary) -> void:
	var source_id := "tectonic_vent:%s" % region_key
	var strength := clampf(float(state.get("vent_strength", 0.0)), 0.0, 1.0)
	if strength < 0.25:
		remove_local_source(source_id)
		return
	var emissions := {
		"sulfur_dioxide": strength * 0.00012,
		"carbon_dioxide": strength * 0.00006,
		"water_vapor": strength * 0.00008
	}
	set_local_source(source_id, _region_center(region_key), 10.0, emissions)

func _apply_pressure_gradient_wind(region_key: String, state: Dictionary, neighbors: Array, wind: Vector2) -> Vector2:
	var center := _region_center(region_key)
	var pressure := float(state.get("pressure_kpa", 101.325))
	var pressure_force := Vector2.ZERO
	var temperature := float(state.get("temperature_c", 20.0))
	var thermal_force := Vector2.ZERO
	for neighbor_key in neighbors:
		var neighbor: Dictionary = _regions.get(neighbor_key, {})
		if neighbor.is_empty():
			continue
		var neighbor_center := _region_center(String(neighbor_key))
		var direction := Vector2(neighbor_center.x - center.x, neighbor_center.z - center.z).normalized()
		var neighbor_pressure := float(neighbor.get("pressure_kpa", pressure))
		var neighbor_temperature := float(neighbor.get("temperature_c", temperature))
		# Pressure force points from the current region toward lower pressure.
		pressure_force += direction * (pressure - neighbor_pressure)
		# A small thermal circulation term biases air toward warmer neighboring columns.
		thermal_force += direction * (neighbor_temperature - temperature)
	return (wind + pressure_force * 0.075 + thermal_force * 0.0015).limit_length(5.0)

func _terrain_channelled_wind(position: Vector3, wind: Vector2) -> Vector2:
	_resolve_world()
	if _world == null or not _world.has_method("sample_biome") or wind.length_squared() <= 0.0001:
		return wind
	var sample_distance := 4.0
	var east := _terrain_elevation_at(position + Vector3(sample_distance, 0.0, 0.0))
	var west := _terrain_elevation_at(position - Vector3(sample_distance, 0.0, 0.0))
	var south := _terrain_elevation_at(position + Vector3(0.0, 0.0, sample_distance))
	var north := _terrain_elevation_at(position - Vector3(0.0, 0.0, sample_distance))
	var gradient := Vector2(east - west, south - north) / (sample_distance * 2.0)
	var slope := gradient.length()
	if slope < 0.015:
		return wind
	# Flow preferentially follows contour lines while retaining a reduced
	# cross-slope component, rather than being unrealistically stopped by ridges.
	var cross_slope := gradient.normalized()
	var along_contour := Vector2(-cross_slope.y, cross_slope.x)
	var channelled := along_contour * wind.dot(along_contour) + cross_slope * wind.dot(cross_slope) * 0.22
	if channelled.length_squared() <= 0.0001:
		channelled = along_contour * wind.length()
	else:
		channelled = channelled.normalized() * wind.length()
	var influence := clampf(slope * 4.0, 0.0, 0.55)
	return wind.lerp(channelled, influence).limit_length(5.0)

func _terrain_elevation_at(position: Vector3) -> float:
	var sample_position := position
	if _world != null and _world.has_method("wrap_coordinate"):
		sample_position.x = float(_world.call("wrap_coordinate", sample_position.x))
		sample_position.z = float(_world.call("wrap_coordinate", sample_position.z))
	var sample: Dictionary = _world.call("sample_biome", sample_position)
	var terrain: Dictionary = sample.get("terrain", {})
	return float(terrain.get("elevation", 0.0))

func _apply_local_source_fluxes() -> void:
	# Emitters feed the regional gas field as well as the near-field sample.
	# This lets wind advection and neighbor diffusion carry their emissions away.
	for source_id in _local_sources:
		var source: Dictionary = _local_sources[source_id]
		var source_position := _decode_position(source.get("position", []))
		var key := _region_key(source_position)
		if key.is_empty() or not _regions.has(key):
			continue
		var radius := float(source.get("radius", 1.0))
		var center := _region_center(key)
		var distance := Vector2(source_position.x, source_position.z).distance_to(Vector2(center.x, center.z))
		if distance > radius:
			continue
		var falloff := 1.0 - distance / radius
		var state: Dictionary = _regions[key].duplicate(true)
		var gases: Dictionary = state.get("gases", {}).duplicate(true)
		var emissions: Dictionary = source.get("emissions", {})
		for species in emissions:
			var next_value := float(gases.get(species, BASE_AIR.get(species, 0.0))) + float(emissions[species]) * STEP_SECONDS * falloff
			gases[species] = clampf(next_value, 0.0, 0.95)
		state["gases"] = gases
		_regions[key] = state

func _ensure_neighborhood(center_key: String, center_position: Vector3) -> void:
	if not _regions.has(center_key):
		_regions[center_key] = _create_region(center_key, center_position)
	_ensure_region_derived_fields(center_key)
	_sync_geologic_vent_source(center_key, _regions[center_key])
	for neighbor_key in _neighbor_keys(center_key):
		if not _regions.has(neighbor_key):
			var position := _region_center(neighbor_key)
			_regions[neighbor_key] = _create_region(neighbor_key, position)
		_ensure_region_derived_fields(neighbor_key)
		_sync_geologic_vent_source(neighbor_key, _regions[neighbor_key])

func _region_ecology(key: String) -> Dictionary:
	if _region_simulation == null or not _region_simulation.has_method("get_region_state"):
		return {}
	return _region_simulation.call("get_region_state", key)

func _local_concentration_delta(position: Vector3) -> Dictionary:
	var result := {}
	for source_id in _local_sources:
		var source: Dictionary = _local_sources[source_id]
		var source_position := _decode_position(source.get("position", []))
		var distance := position.distance_to(source_position)
		var radius := float(source.get("radius", 1.0))
		if distance > radius:
			continue
		var falloff := 1.0 - distance / radius
		for species in source.get("emissions", {}):
			result[species] = float(result.get(species, 0.0)) + float(source["emissions"][species]) * falloff * 10.0
	return result

func _expire_local_sources() -> void:
	for source_id in _local_sources.keys():
		var source: Dictionary = _local_sources[source_id]
		var expires_at := float(source.get("expires_at", -1.0))
		if expires_at >= 0.0 and expires_at <= _simulation_time:
			_local_sources.erase(source_id)

func _resolve_world() -> void:
	if _world == null or not is_instance_valid(_world):
		_world = get_tree().get_first_node_in_group("planetary_world")
	if _region_simulation == null or not is_instance_valid(_region_simulation):
		_region_simulation = get_node_or_null("/root/RegionSimulation")

func _upwind_key(key: String, wind: Vector2) -> String:
	var parts := key.split(":")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return ""
	var offset := Vector2i.ZERO
	if absf(wind.x) >= absf(wind.y):
		offset.x = -1 if wind.x >= 0.0 else 1
	else:
		offset.y = -1 if wind.y >= 0.0 else 1
	var nx := int(parts[0]) + offset.x
	var nz := int(parts[1]) + offset.y
	var half := float(_world.get("world_half_extent")) if _world != null else 18.0
	var count := maxi(ceili((half * 2.0) / 8.0), 1)
	nx = posmod(nx, count)
	nz = posmod(nz, count)
	return "%d:%d" % [nx, nz]

func _neighbor_keys(key: String) -> Array[String]:
	var parts := key.split(":")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return []
	var x := int(parts[0])
	var z := int(parts[1])
	var result: Array[String] = []
	var count := 0
	if _world != null:
		count = maxi(ceili(float(_world.get("world_half_extent") * 2.0) / 8.0), 1)
	for offset in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
		var nx: int = x + int(offset.x)
		var nz: int = z + int(offset.y)
		if count > 0:
			nx = posmod(nx, count)
			nz = posmod(nz, count)
		var candidate := "%d:%d" % [nx, nz]
		if candidate != key:
			result.append(candidate)
	return result

func _region_center(key: String) -> Vector3:
	var parts := key.split(":")
	var half := float(_world.get("world_half_extent")) if _world != null else 18.0
	var count := maxi(ceili((half * 2.0) / 8.0), 1)
	var cell_size := (half * 2.0) / float(count)
	return Vector3(-half + (float(int(parts[0])) + 0.5) * cell_size, 0.0, -half + (float(int(parts[1])) + 0.5) * cell_size)

func _prune_regions(center_key: String) -> void:
	if _regions.size() <= MAX_REGIONS:
		return
	var keep: Dictionary = {center_key: true}
	for key in _neighbor_keys(center_key):
		keep[key] = true
	var candidates: Array = _regions.keys()
	candidates.sort_custom(func(a: Variant, b: Variant) -> bool:
		return float(_regions[a].get("updated_at", 0.0)) < float(_regions[b].get("updated_at", 0.0))
	)
	for key in candidates:
		if _regions.size() <= MAX_REGIONS:
			break
		if not keep.has(key):
			_regions.erase(key)
			remove_local_source("tectonic_vent:%s" % String(key))

func get_snapshot() -> Dictionary:
	var regions_snapshot := _regions.duplicate(true)
	for key in regions_snapshot:
		var state: Dictionary = regions_snapshot[key]
		var wind: Vector2 = state.get("wind", Vector2.ZERO)
		state["wind"] = [wind.x, wind.y]
		regions_snapshot[key] = state
	return {"schema": SAVE_SCHEMA, "simulation_time": _simulation_time, "accumulator": _accumulator, "regions": regions_snapshot, "local_sources": _local_sources.duplicate(true)}

func validate_snapshot(snapshot: Dictionary) -> bool:
	if snapshot.is_empty():
		return true
	if int(snapshot.get("schema", 0)) != SAVE_SCHEMA:
		return false
	var simulation_time := float(snapshot.get("simulation_time", -1.0))
	var accumulator := float(snapshot.get("accumulator", -1.0))
	var regions: Variant = snapshot.get("regions", null)
	var local_sources: Variant = snapshot.get("local_sources", {})
	if typeof(local_sources) != TYPE_DICTIONARY or local_sources.size() > 128:
		return false
	for source_id in local_sources:
		var source: Variant = local_sources[source_id]
		if typeof(source_id) != TYPE_STRING or typeof(source) != TYPE_DICTIONARY or typeof(source.get("emissions", null)) != TYPE_DICTIONARY:
			return false
		var source_position: Variant = source.get("position", null)
		if typeof(source_position) != TYPE_ARRAY or source_position.size() != 3:
			return false
		for coordinate in source_position:
			if not is_finite(float(coordinate)):
				return false
		var source_emissions: Dictionary = source.get("emissions", {})
		for species in source_emissions:
			var rate := float(source_emissions[species])
			if not SPECIES.has(StringName(str(species))) or not is_finite(rate) or absf(rate) > 0.02:
				return false
		var expires_at := float(source.get("expires_at", -1.0))
		if not is_finite(expires_at):
			return false
		if not is_finite(float(source.get("radius", 0.0))) or float(source.get("radius", 0.0)) <= 0.0 or float(source.get("radius", 0.0)) > 256.0:
			return false
	if not is_finite(simulation_time) or simulation_time < 0.0 or not is_finite(accumulator) or accumulator < 0.0 or accumulator >= STEP_SECONDS:
		return false
	if typeof(regions) != TYPE_DICTIONARY or regions.size() > MAX_REGIONS:
		return false
	for key in regions:
		var state: Variant = regions[key]
		if typeof(key) != TYPE_STRING or typeof(state) != TYPE_DICTIONARY or not _valid_region_key(String(key)):
			return false
		var gases: Variant = state.get("gases", null)
		if typeof(gases) != TYPE_DICTIONARY:
			return false
		var vertical_layers: Variant = state.get("vertical_gases", null)
		if vertical_layers != null:
			if typeof(vertical_layers) != TYPE_ARRAY or vertical_layers.size() != 2:
				return false
			for layer_gases in vertical_layers:
				if typeof(layer_gases) != TYPE_DICTIONARY:
					return false
				for species in SPECIES:
					var layer_value := float(layer_gases.get(String(species), -1.0))
					if not is_finite(layer_value) or layer_value < 0.0 or layer_value > 0.95:
						return false
		for species in SPECIES:
			var value := float(gases.get(String(species), -1.0))
			if not is_finite(value) or value < 0.0 or value > 0.95:
				return false
		var cloud_water := float(state.get("cloud_water_mm", 0.0))
		var cloud_fraction := float(state.get("cloud_fraction", 0.0))
		var relative_humidity := float(state.get("relative_humidity", 0.5))
		var precipitation_rate := float(state.get("precipitation_rate_mm_s", 0.0))
		var pending_precipitation := float(state.get("pending_precipitation_mm", 0.0))
		var vent_strength := float(state.get("vent_strength", 0.0))
		var pressure_kpa := float(state.get("pressure_kpa", 101.325))
		var terrain_elevation_m := float(state.get("terrain_elevation_m", 0.0))
		if not is_finite(cloud_water) or cloud_water < 0.0 or cloud_water > 250.0:
			return false
		if not is_finite(cloud_fraction) or cloud_fraction < 0.0 or cloud_fraction > 1.0:
			return false
		if not is_finite(relative_humidity) or relative_humidity < 0.0 or relative_humidity > 2.0:
			return false
		if not is_finite(precipitation_rate) or precipitation_rate < 0.0 or precipitation_rate > 0.12:
			return false
		if not is_finite(pending_precipitation) or pending_precipitation < 0.0 or pending_precipitation > 250.0:
			return false
		if not is_finite(vent_strength) or vent_strength < 0.0 or vent_strength > 1.0:
			return false
		if not is_finite(pressure_kpa) or pressure_kpa < 20.0 or pressure_kpa > 120.0:
			return false
		if not is_finite(terrain_elevation_m) or terrain_elevation_m < -1000.0 or terrain_elevation_m > 6000.0:
			return false
	return true

func restore(snapshot: Dictionary) -> bool:
	if not validate_snapshot(snapshot):
		return false
	if snapshot.is_empty():
		_regions.clear()
		_local_sources.clear()
		_simulation_time = 0.0
		_accumulator = 0.0
		return true
	_regions = snapshot.get("regions", {}).duplicate(true)
	for key in _regions:
		var state: Dictionary = _regions[key]
		var wind_value: Variant = state.get("wind", [0.0, 0.0])
		if typeof(wind_value) == TYPE_ARRAY and wind_value.size() == 2:
			state["wind"] = Vector2(float(wind_value[0]), float(wind_value[1]))
		else:
			state["wind"] = Vector2.ZERO
		_regions[key] = state
	_local_sources = snapshot.get("local_sources", {}).duplicate(true)
	_simulation_time = float(snapshot.get("simulation_time", 0.0))
	_accumulator = float(snapshot.get("accumulator", 0.0))
	return true

func _valid_region_key(key: String) -> bool:
	var parts := key.split(":")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return false
	var half := float(_world.get("world_half_extent")) if _world != null else 18.0
	var count := maxi(ceili((half * 2.0) / 8.0), 1)
	return int(parts[0]) >= 0 and int(parts[0]) < count and int(parts[1]) >= 0 and int(parts[1]) < count
