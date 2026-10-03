class_name SeedriftPlanetaryWorld
extends Node3D
## Seamless cyclic world foundation: wraparound traversal plus blended biome bands.

signal biome_changed(name: StringName, blend: float)

@export var world_half_extent := 18.0
@export var wrap_margin := 1.0
@export var biome_cycle_offset := 0.0
@export var planet_radius := 18.0
@export var planet_seed := SeedriftPlanetSampler.DEFAULT_SEED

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
var _key_light: DirectionalLight3D
var _last_time_of_day := -1.0
var _day_ambient_color := Color(0.25, 0.42, 0.55)

func _ready() -> void:
    _sampler = SeedriftPlanetSampler.new(planet_seed)
    var floor_mesh := get_node_or_null("Floor/Mesh") as MeshInstance3D
    if floor_mesh != null:
        _floor_material = floor_mesh.material_override as StandardMaterial3D
    var world_environment := get_node_or_null("WorldEnvironment") as WorldEnvironment
    if world_environment != null:
        _environment = world_environment.environment
    _key_light = get_node_or_null("KeyLight") as DirectionalLight3D
    _refresh_biome(Vector3.ZERO)

func _process(_delta: float) -> void:
    var player := get_node_or_null("Player") as CharacterBody3D
    if player != null:
        _wrap_player(player)
        _refresh_biome(player.global_position)
    _apply_time_of_day()

func _apply_time_of_day() -> void:
    var game_state := get_node_or_null("/root/GameState")
    if game_state == null:
        return
    var time: float = float(game_state.get("time_of_day"))
    if abs(time - _last_time_of_day) < 0.005:
        return
    _last_time_of_day = time
    # Light intensity: peaks at noon, fades at night.
    var daylight: float = clamp(1.0 - abs(time - 0.32) / 0.35, 0.0, 1.0)
    daylight = pow(daylight, 0.8)
    if _key_light != null:
        _key_light.light_energy = 0.35 + daylight * 1.15
        _key_light.light_color = Color(1.0, 0.92, 0.82).lerp(Color(0.5, 0.6, 0.95), 1.0 - daylight)
    if _environment != null:
        _environment.ambient_light_energy = 0.45 + daylight * 0.65
        _environment.ambient_light_color = _day_ambient_color.lerp(Color(0.16, 0.2, 0.38), (1.0 - daylight) * 0.75)

func _wrap_player(player: CharacterBody3D) -> void:
    var position := player.global_position
    var limit := world_half_extent - wrap_margin
    var out_of_bounds: bool = abs(position.x) > limit or abs(position.z) > limit
    if not out_of_bounds:
        return
    position.x = wrap_coordinate(position.x, limit)
    position.z = wrap_coordinate(position.z, limit)
    player.global_position = position

func wrap_coordinate(value: float, limit: float = -1.0) -> float:
    var effective_limit := (world_half_extent - wrap_margin) if limit < 0.0 else limit
    var span := effective_limit * 2.0
    return fposmod(value + effective_limit, span) - effective_limit

func wrapped_distance(from_position: Vector3, to_position: Vector3) -> float:
    var limit := world_half_extent - wrap_margin
    var span := limit * 2.0
    var delta := to_position - from_position
    if abs(delta.x) > limit:
        delta.x -= sign(delta.x) * span
    if abs(delta.z) > limit:
        delta.z -= sign(delta.z) * span
    return delta.length()

func world_to_planetary(position: Vector3) -> Vector2:
    ## asin (not a linear clamp*angle) is the exact inverse of the sin() used in
    ## planetary_to_world(); a linear clamp+sine projection drifted metres on
    ## round-trip (`planetary_coordinate_round_trip`).
    var longitude: float = asin(clampf(position.x / maxf(world_half_extent, 0.001), -1.0, 1.0))
    var latitude: float = asin(clampf(position.z / maxf(world_half_extent, 0.001), -1.0, 1.0))
    return Vector2(longitude, latitude)

func planetary_to_world(coordinates: Vector2, height: float = 0.0) -> Vector3:
    var x := sin(coordinates.x) * world_half_extent
    var z := sin(coordinates.y) * world_half_extent
    return Vector3(x, height, z)

func sample_biome(position: Vector3) -> Dictionary:
    if _sampler == null:
        _sampler = SeedriftPlanetSampler.new(planet_seed)
    var coordinates := world_to_planetary(position)
    var sample := _sampler.sample(coordinates.x + biome_cycle_offset, coordinates.y)
    var index: int = sample["biome_index"]
    return {"name": BIOME_NAMES[index], "blend": float(sample["biome_blend"]), "index": index, "terrain": sample}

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
    _day_ambient_color = ambient_color
    if _environment != null:
        _environment.ambient_light_color = ambient_color
        var atmospheric_biome := biome_name == &"tidewater_expanse" or biome_name == &"deepsea_shelf" or biome_name == &"hollowroot_caverns" or biome_name == &"crystal_grotto"
        _environment.fog_enabled = atmospheric_biome
        _environment.fog_light_color = ambient_color
        # Spore Filter equipped: fog is less dense (better visibility).
        var base_density := 0.018 if biome_name == &"deepsea_shelf" or biome_name == &"hollowroot_caverns" else 0.008
        _environment.fog_density = base_density * (0.4 if _player_has_spore_filter() else 1.0)
    if biome_name != _last_biome:
        _last_biome = biome_name
        biome_changed.emit(biome_name, blend)
        # Push the new habitat to the audio director immediately so footsteps,
        # reverb, ambience and creature palette switch on the same frame.
        var habitat := get_node_or_null("/root/Habitat")
        if habitat != null:
            habitat.call("set_biome", biome_name)
        var event_bus := get_node_or_null("/root/EventBus")
        if event_bus != null:
            event_bus.call("notify", "Biome transition  •  %s" % str(biome_name).replace("_", " ").capitalize())
    var game_state := get_node_or_null("/root/GameState")
    if game_state != null:
        game_state.call("set_biome", biome_name, blend)

func _player_has_spore_filter() -> bool:
    var player := get_node_or_null("Player")
    if player == null:
        return false
    var splice_manager := player.get_node_or_null("SpliceManager")
    return splice_manager != null and splice_manager.has_method("has_equipped") and splice_manager.call("has_equipped", &"spore_filter")
