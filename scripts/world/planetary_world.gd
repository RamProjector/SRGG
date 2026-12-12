class_name SeedriftPlanetaryWorld
extends Node3D
## Seamless cyclic world foundation: wraparound traversal plus blended biome bands.

signal biome_changed(name: StringName, blend: float)

@export var world_half_extent := 18.0
@export var wrap_margin := 1.0
@export var biome_cycle_offset := 0.0
@export var planet_radius := 18.0
@export var planet_seed := SeedriftPlanetSampler.DEFAULT_SEED
@export_range(1, 2, 1) var generation_version := SeedriftPlanetSampler.CURRENT_GENERATION_VERSION

const TerrainEditJournal = preload("res://scripts/world/terrain_edit_journal.gd")

const BIOME_NAMES: Array[StringName] = [&"bloomfields", &"fungal_wetland", &"relay_scar", &"twilight_ridge", &"crystal_canopy", &"ember_mire", &"saltwind_dunes", &"aurora_tundra", &"tidewater_expanse", &"deepsea_shelf", &"hollowroot_caverns", &"crystal_grotto"]
const BIOME_COLORS := [
    Color(0.08, 0.22, 0.20),
    Color(0.06, 0.28, 0.31),
    Color(0.10, 0.18, 0.34),
    Color(0.20, 0.12, 0.28),
    Color(0.12, 0.28, 0.34),
    Color(0.30, 0.12, 0.08),
    Color(0.34, 0.27, 0.12),
    Color(0.16, 0.28, 0.38),
    Color(0.05, 0.24, 0.30),
    Color(0.03, 0.12, 0.24),
    Color(0.07, 0.09, 0.12),
    Color(0.18, 0.10, 0.28),
]
const BIOME_AMBIENT := [
    Color(0.25, 0.42, 0.55),
    Color(0.20, 0.48, 0.56),
    Color(0.26, 0.34, 0.62),
    Color(0.46, 0.28, 0.56),
    Color(0.28, 0.52, 0.62),
    Color(0.62, 0.25, 0.14),
    Color(0.58, 0.42, 0.20),
    Color(0.32, 0.56, 0.70),
    Color(0.16, 0.52, 0.68),
    Color(0.10, 0.24, 0.52),
    Color(0.12, 0.13, 0.18),
    Color(0.40, 0.20, 0.62),
]

var _last_biome: StringName = &""
var _floor_material: StandardMaterial3D
var _environment: Environment
var _sampler: SeedriftPlanetSampler

## Canonical editable-terrain ledger. Render and collision remain derived/unchanged.
var terrain_edit_journal: RefCounted = TerrainEditJournal.new()

func _ready() -> void:
    add_to_group("planetary_world")
    _sampler = SeedriftPlanetSampler.new(planet_seed, generation_version)
    var floor_mesh := get_node_or_null("Floor/Mesh") as MeshInstance3D
    if floor_mesh != null:
        _floor_material = floor_mesh.material_override as StandardMaterial3D
    var world_environment := get_node_or_null("WorldEnvironment") as WorldEnvironment
    if world_environment != null:
        _environment = world_environment.environment
    _refresh_biome(Vector3.ZERO)

func _process(_delta: float) -> void:
    var player := get_node_or_null("Player") as CharacterBody3D
    if player == null:
        return
    _wrap_player(player)
    _refresh_biome(player.global_position)

func _wrap_player(player: CharacterBody3D) -> void:
    var position := player.global_position
    position.x = wrap_coordinate(position.x, world_half_extent - wrap_margin)
    position.z = wrap_coordinate(position.z, world_half_extent - wrap_margin)
    player.global_position = position

func wrap_coordinate(value: float, limit: float = -1.0) -> float:
    var effective_limit := (world_half_extent - wrap_margin) if limit < 0.0 else limit
    var span := effective_limit * 2.0
    return fposmod(value + effective_limit, span) - effective_limit

func wrapped_delta(from_position: Vector3, to_position: Vector3) -> Vector3:
    var limit := world_half_extent - wrap_margin
    var span := limit * 2.0
    var delta := to_position - from_position
    if abs(delta.x) > limit:
        delta.x -= sign(delta.x) * span
    if abs(delta.z) > limit:
        delta.z -= sign(delta.z) * span
    return delta

func wrapped_distance(from_position: Vector3, to_position: Vector3) -> float:
    return wrapped_delta(from_position, to_position).length()

func world_to_planetary(position: Vector3) -> Vector2:
    var longitude: float = clamp(position.x / max(world_half_extent, 0.001), -1.0, 1.0) * PI
    var latitude: float = clamp(position.z / max(world_half_extent, 0.001), -1.0, 1.0) * (PI * 0.5)
    return Vector2(longitude, latitude)

func planetary_to_world(coordinates: Vector2, height: float = 0.0) -> Vector3:
    var x := coordinates.x / PI * world_half_extent
    var z := coordinates.y / (PI * 0.5) * world_half_extent
    return Vector3(x, height, z)

func sample_biome(position: Vector3) -> Dictionary:
    if _sampler == null:
        _sampler = SeedriftPlanetSampler.new(planet_seed, generation_version)
    var coordinates := world_to_planetary(position)
    var sample := _sampler.sample(coordinates.x + biome_cycle_offset, coordinates.y)
    var index: int = sample["biome_index"]
    return {"name": BIOME_NAMES[index], "blend": float(sample["biome_blend"]), "index": index, "terrain": sample}

func validate_world_definition(definition: Dictionary, supported_generation_version: int = SeedriftPlanetSampler.CURRENT_GENERATION_VERSION) -> bool:
    var generation_version := int(definition.get("generation_version", 0))
    var seed_value: Variant = definition.get("planet_seed", null)
    if generation_version < 1 or generation_version > supported_generation_version:
        return false
    # JSON numeric decoding may represent a large integral seed as a float.
    # Accept only exactly integral, safely representable numeric values so a
    # save/load round trip does not reject an otherwise valid world definition.
    var seed_is_valid := typeof(seed_value) == TYPE_INT
    if typeof(seed_value) == TYPE_FLOAT:
        seed_is_valid = is_finite(seed_value) and absf(seed_value) <= 9007199254740991.0 and is_equal_approx(seed_value, roundf(seed_value))
    if not seed_is_valid:
        return false
    var radius := float(definition.get("planet_radius", planet_radius))
    var half_extent := float(definition.get("world_half_extent", world_half_extent))
    var margin := float(definition.get("wrap_margin", wrap_margin))
    return is_finite(radius) and radius > 0.0 and radius <= 100000.0 and is_finite(half_extent) and half_extent > 1.0 and half_extent <= 10000.0 and is_finite(margin) and margin >= 0.0 and margin < half_extent

func apply_world_definition(definition: Dictionary) -> bool:
    if not validate_world_definition(definition):
        return false
    planet_seed = int(definition.get("planet_seed", planet_seed))
    generation_version = clampi(int(definition.get("generation_version", 1)), 1, SeedriftPlanetSampler.CURRENT_GENERATION_VERSION)
    planet_radius = float(definition.get("planet_radius", planet_radius))
    world_half_extent = float(definition.get("world_half_extent", world_half_extent))
    wrap_margin = float(definition.get("wrap_margin", wrap_margin))
    _sampler = SeedriftPlanetSampler.new(planet_seed, generation_version)
    var playable_terrain := get_node_or_null("PlayableTerrain")
    if playable_terrain != null and playable_terrain.has_method("set_planet_seed"):
        playable_terrain.call("set_planet_seed", planet_seed, generation_version)
    for consumer in get_tree().get_nodes_in_group("planet_generation_consumers"):
        if is_instance_valid(consumer) and consumer.has_method("set_planet_generation"):
            consumer.call("set_planet_generation", planet_seed, generation_version)
    _refresh_biome(Vector3.ZERO)
    return true

## Returns the regional freshwater state at a world position together with
## the resolved contact material. Water quantities are water-equivalent mm;
## this is a regional contact approximation, not a local fluid-depth sample.
func get_liquid_state_at(position: Vector3) -> Dictionary:
    var sample := sample_biome(position)
    var terrain: Dictionary = sample.get("terrain", {})
    var material_id := StringName(terrain.get("surface_material", &"dry_soil"))
    var region_simulation := get_node_or_null("/root/RegionSimulation")
    if region_simulation == null or not region_simulation.has_method("region_key_for_position"):
        return {
            "region_key": "",
            "fluid_id": &"water",
            "surface_liquid_mm": 0.0,
            "surface_ice_mm": 0.0,
            "groundwater_mm": 0.0,
            "surface_phase": &"none",
            "temperature_c": 20.0,
            "salinity_ppt": 0.0,
            "surface_material": material_id,
            "is_surface_wet": false,
            "is_surface_frozen": false,
        }
    var region_key := String(region_simulation.call("region_key_for_position", position))
    var liquid_state: Dictionary = {}
    if region_simulation.has_method("get_liquid_state"):
        liquid_state = region_simulation.call("get_liquid_state", region_key)
    elif region_simulation.has_method("get_region_state"):
        var legacy_state: Dictionary = region_simulation.call("get_region_state", region_key)
        if not legacy_state.is_empty():
            liquid_state = {
                "fluid_id": &"water",
                "surface_liquid_mm": maxf(float(legacy_state.get("surface_water_mm", 0.0)), 0.0),
                "surface_ice_mm": maxf(float(legacy_state.get("surface_ice_mm", 0.0)), 0.0),
                "groundwater_mm": maxf(float(legacy_state.get("groundwater_storage_mm", 0.0)), 0.0),
                "surface_phase": &"none",
                "temperature_c": float(legacy_state.get("temperature", 20.0)),
                "salinity_ppt": 0.0,
            }
    if liquid_state.is_empty():
        liquid_state = {
            "fluid_id": &"water",
            "surface_liquid_mm": 0.0,
            "surface_ice_mm": 0.0,
            "groundwater_mm": 0.0,
            "surface_phase": &"none",
            "temperature_c": 20.0,
            "salinity_ppt": 0.0,
        }
    var surface_water := maxf(float(liquid_state.get("surface_liquid_mm", 0.0)), 0.0)
    var surface_ice := maxf(float(liquid_state.get("surface_ice_mm", 0.0)), 0.0)
    var region_state: Dictionary = region_simulation.call("get_region_state", region_key) if region_simulation.has_method("get_region_state") else {}
    var soil_water := maxf(float(region_state.get("water_storage_mm", 0.0)), 0.0)
    var soil_capacity := 90.0 + clampf(float(region_state.get("soil_porosity", 0.48)), 0.0, 1.0) * 180.0
    var saturation := clampf(soil_water / maxf(soil_capacity, 1.0), 0.0, 1.0)
    var resolved_material := material_id
    if surface_ice >= 8.0:
        resolved_material = &"ice"
    elif surface_water >= 8.0:
        resolved_material = &"water"
    elif surface_ice >= 0.15 or surface_water >= 0.15 or saturation >= 0.78:
        resolved_material = &"wet_soil"
    liquid_state["region_key"] = region_key
    liquid_state["surface_material"] = resolved_material
    liquid_state["is_surface_wet"] = surface_water >= 8.0
    liquid_state["is_surface_frozen"] = surface_ice >= 8.0
    return liquid_state

## Shared gameplay contact material used by traction, footsteps and impacts.
func get_surface_material_at(position: Vector3) -> StringName:
    return StringName(get_liquid_state_at(position).get("surface_material", &"dry_soil"))

func _refresh_biome(position: Vector3) -> void:
    var sample := sample_biome(position)
    var index: int = sample["index"]
    var blend: float = sample["blend"]
    var next_index := (index + 1) % BIOME_NAMES.size()
    var biome_name := BIOME_NAMES[index]
    var floor_color: Color = BIOME_COLORS[index].lerp(BIOME_COLORS[next_index], blend)
    var ambient_color: Color = BIOME_AMBIENT[index].lerp(BIOME_AMBIENT[next_index], blend)
    if _floor_material != null:
        _floor_material.albedo_color = floor_color
    if _environment != null:
        _environment.ambient_light_color = ambient_color
        var atmospheric_biome := biome_name == &"tidewater_expanse" or biome_name == &"deepsea_shelf" or biome_name == &"hollowroot_caverns" or biome_name == &"crystal_grotto"
        _environment.fog_enabled = atmospheric_biome
        _environment.fog_light_color = ambient_color
        _environment.fog_density = 0.018 if biome_name == &"deepsea_shelf" or biome_name == &"hollowroot_caverns" else 0.008
    if biome_name != _last_biome:
        _last_biome = biome_name
        biome_changed.emit(biome_name, blend)
        var event_bus := get_node_or_null("/root/EventBus")
        if event_bus != null:
            event_bus.call("notify", "Biome transition  •  %s" % str(biome_name).replace("_", " ").capitalize())
    var game_state := get_node_or_null("/root/GameState")
    if game_state != null:
        game_state.call("set_biome", biome_name, blend)
