class_name SeedriftEnvironmentPropField
extends Node3D

const PhysicalMaterials := preload("res://scripts/world/physical_material_library.gd")
## Reusable 3D environment dressing: rocks, crystals, reeds, relay obelisks,
## giant fungi, root arches, luminous pools, and floating spore motes.
## These are real MeshInstance3D assets with materials and collision bodies, not backdrop images.

@export var prop_seed: int = 731947
@export var prop_count: int = 40
@export var area_radius: float = 22.0
@export var ground_y: float = 0.0
## Decorative formations stay visual-only by default; gameplay collision belongs
## to authored interactables and the persistent clipmap proxy.
@export var collision_for_large_props := false
@export var protected_spawn_radius: float = 3.0
@export var protected_spawn_position := Vector3(0.0, 0.0, 6.0)

const ROCK_COLOR := Color(0.075, 0.13, 0.16, 1.0)
const ROCK_EDGE := Color(0.12, 0.32, 0.34, 1.0)
const CRYSTAL_COLOR := Color(0.05, 0.68, 0.78, 1.0)
const CRYSTAL_GLOW := Color(0.02, 0.55, 0.9, 1.0)
const REED_COLOR := Color(0.08, 0.46, 0.42, 1.0)
const REED_GLOW := Color(0.18, 0.95, 0.76, 1.0)
const RELAY_COLOR := Color(0.12, 0.16, 0.19, 1.0)
const RELAY_GLOW := Color(1.0, 0.34, 0.08, 1.0)
const FUNGUS_COLOR := Color(0.16, 0.34, 0.38, 1.0)
const FUNGUS_GLOW := Color(0.25, 0.08, 0.85, 1.0)
const ROOT_COLOR := Color(0.16, 0.22, 0.18, 1.0)
const ROOT_GLOW := Color(0.05, 0.34, 0.28, 1.0)
const POOL_COLOR := Color(0.04, 0.42, 0.5, 0.72)
const POOL_GLOW := Color(0.02, 0.75, 0.85, 1.0)

var _rng := RandomNumberGenerator.new()
var _sampler: SeedriftPlanetSampler
var _clipmap: SeedriftPlanetaryClipmap
var _created_props: Array[Node3D] = []
var _corridor_nodes: Array[Node3D] = []
var _rock_mesh: ArrayMesh
var _crystal_mesh: ArrayMesh
var _reed_mesh: ArrayMesh
var _relay_mesh: ArrayMesh
var _fungus_stalk_mesh: ArrayMesh
var _fungus_cap_mesh: ArrayMesh
var _root_mesh: ArrayMesh
var _pool_mesh: ArrayMesh
var _spore_mesh: ArrayMesh
var _ground_cover_mesh: ArrayMesh
var _rock_material: StandardMaterial3D
var _crystal_material: StandardMaterial3D
var _reed_material: StandardMaterial3D
var _relay_material: StandardMaterial3D
var _fungus_material: StandardMaterial3D
var _root_material: StandardMaterial3D
var _pool_material: StandardMaterial3D
var _ground_cover_material: ShaderMaterial

func _ready() -> void:
    add_to_group("planet_generation_consumers")
    _rng.seed = prop_seed
    var world := get_parent() as SeedriftPlanetaryWorld
    if world != null:
        _sampler = SeedriftPlanetSampler.new(world.planet_seed, world.generation_version)
        _clipmap = world.get_node_or_null("PlayableTerrain") as SeedriftPlanetaryClipmap
    else:
        _sampler = SeedriftPlanetSampler.new(prop_seed)
    _build_resources()
    _populate_field()

## Rebuild deterministic environmental dressing when a save restores a
## different planet seed or terrain-generation version.
func set_planet_generation(world_seed: int, generation_version: int) -> void:
    var next_version := clampi(generation_version, 1, SeedriftPlanetSampler.CURRENT_GENERATION_VERSION)
    if _sampler != null and _sampler.seed == world_seed and _sampler.generation_version == next_version:
        return
    _sampler = SeedriftPlanetSampler.new(world_seed, next_version)
    _rng.seed = prop_seed
    _populate_field()

func _build_resources() -> void:
    _rock_mesh = _make_rock_mesh()
    _crystal_mesh = _make_crystal_mesh()
    _reed_mesh = _make_reed_mesh()
    _relay_mesh = _make_relay_mesh()
    _fungus_stalk_mesh = _make_fungus_stalk_mesh()
    _fungus_cap_mesh = _make_fungus_cap_mesh()
    _root_mesh = _make_root_mesh()
    _pool_mesh = _make_pool_mesh()
    _spore_mesh = _make_spore_mesh()
    _rock_material = _make_material(ROCK_COLOR, ROCK_EDGE, 0.9, 0.15)
    _crystal_material = _make_material(CRYSTAL_COLOR, CRYSTAL_GLOW, 0.35, 2.4)
    _reed_material = _make_material(REED_COLOR, REED_GLOW, 0.6, 1.0)
    _relay_material = _make_material(RELAY_COLOR, RELAY_GLOW, 0.5, 1.8)
    _fungus_material = _make_material(FUNGUS_COLOR, FUNGUS_GLOW, 0.42, 2.0)
    _root_material = _make_material(ROOT_COLOR, ROOT_GLOW, 0.8, 0.55)
    _pool_material = _make_material(POOL_COLOR, POOL_GLOW, 0.18, 1.5)
    _apply_physical_roughness(_rock_material, &"stone")
    _apply_physical_roughness(_crystal_material, &"crystal")
    _apply_physical_roughness(_reed_material, &"organic")
    _apply_physical_roughness(_relay_material, &"metal")
    _apply_physical_roughness(_fungus_material, &"organic")
    _apply_physical_roughness(_root_material, &"organic")
    _apply_physical_roughness(_pool_material, &"water")
    _pool_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _ground_cover_mesh = _make_ground_cover_blade_mesh()
    _ground_cover_material = _make_ground_cover_material()

func _apply_physical_roughness(material: StandardMaterial3D, material_id: StringName) -> void:
    if material == null:
        return
    var profile := PhysicalMaterials.get_profile(material_id)
    material.roughness = clampf(float(profile.get("roughness", 0.8)), 0.04, 1.0)

func _populate_field() -> void:
    for child in _created_props:
        if is_instance_valid(child):
            child.queue_free()
    _created_props.clear()
    for index in range(prop_count):
        var position := _next_clear_position()
        var kind := index % 8
        var category := _category_for_position(position, index)
        var prop: Node3D
        if index >= 8 and category == &"rock":
            prop = _create_rock(position)
        elif index >= 8 and category == &"crystal":
            prop = _create_crystals(position)
        elif index >= 8 and category == &"reed":
            prop = _create_reeds(position)
        elif index >= 8 and category == &"relay":
            prop = _create_relay(position)
        elif index >= 8 and category == &"fungus":
            prop = _create_giant_fungus(position)
        elif index >= 8 and category == &"root_arch":
            prop = _create_root_arch(position)
        elif index >= 8 and category == &"pool":
            prop = _create_luminous_pool(position)
        elif index >= 8:
            prop = _create_spore_motes(position)
        elif kind == 0:
            prop = _create_rock(position)
        elif kind == 1:
            prop = _create_crystals(position)
        elif kind == 2:
            prop = _create_reeds(position)
        elif kind == 3:
            prop = _create_relay(position)
        elif kind == 4:
            prop = _create_giant_fungus(position)
        elif kind == 5:
            prop = _create_root_arch(position)
        elif kind == 6:
            prop = _create_luminous_pool(position)
        else:
            prop = _create_spore_motes(position)
        _created_props.append(prop)
        add_child(prop)
    _build_biome_corridor()

func _build_biome_corridor() -> void:
    for node in _corridor_nodes:
        if is_instance_valid(node):
            node.queue_free()
    _corridor_nodes.clear()
    _create_corridor_zone(&"aurora_tundra", Vector3(-15.0, ground_y, -4.0), Color(0.16, 0.34, 0.52, 1.0), Color(0.35, 0.82, 1.0, 1.0), [&"rock", &"crystal", &"crystal", &"relay", &"rock"])
    _create_corridor_zone(&"crystal_canopy", Vector3(-9.0, ground_y, -4.0), Color(0.11, 0.28, 0.30, 1.0), Color(0.18, 0.85, 0.78, 1.0), [&"crystal", &"crystal", &"root_arch", &"spore_motes", &"crystal"])
    _create_corridor_zone(&"fungal_wetland", Vector3(-3.0, ground_y, -4.0), Color(0.14, 0.25, 0.24, 1.0), Color(0.55, 0.22, 0.86, 1.0), [&"fungus", &"pool", &"reed", &"fungus", &"spore_motes"])
    _create_corridor_zone(&"tidewater_expanse", Vector3(3.0, ground_y, -4.0), Color(0.04, 0.24, 0.34, 1.0), Color(0.12, 0.72, 0.94, 1.0), [&"pool", &"reed", &"pool", &"crystal", &"reed"])
    _create_corridor_zone(&"saltwind_dunes", Vector3(9.0, ground_y, -4.0), Color(0.42, 0.30, 0.12, 1.0), Color(0.95, 0.48, 0.12, 1.0), [&"rock", &"rock", &"crystal", &"relay", &"rock"])
    _create_corridor_zone(&"hollowroot_caverns", Vector3(15.0, ground_y, -4.0), Color(0.10, 0.08, 0.16, 1.0), Color(0.56, 0.18, 0.88, 1.0), [&"root_arch", &"fungus", &"spore_motes", &"root_arch", &"fungus"])
    _create_corridor_zone(&"bloomfields", Vector3(-15.0, ground_y, 4.0), Color(0.16, 0.34, 0.20, 1.0), Color(0.35, 0.95, 0.52, 1.0), [&"reed", &"rock", &"spore_motes", &"root_arch", &"reed"])
    _create_corridor_zone(&"relay_scar", Vector3(-9.0, ground_y, 4.0), Color(0.20, 0.18, 0.16, 1.0), Color(1.0, 0.32, 0.08, 1.0), [&"relay", &"rock", &"crystal", &"relay", &"rock"])
    _create_corridor_zone(&"twilight_ridge", Vector3(-3.0, ground_y, 4.0), Color(0.20, 0.18, 0.30, 1.0), Color(0.56, 0.34, 0.95, 1.0), [&"rock", &"crystal", &"root_arch", &"rock", &"crystal"])
    _create_corridor_zone(&"ember_mire", Vector3(3.0, ground_y, 4.0), Color(0.30, 0.14, 0.12, 1.0), Color(0.96, 0.20, 0.06, 1.0), [&"fungus", &"rock", &"pool", &"fungus", &"relay"])
    _create_corridor_zone(&"deepsea_shelf", Vector3(9.0, ground_y, 4.0), Color(0.03, 0.13, 0.24, 1.0), Color(0.10, 0.48, 0.98, 1.0), [&"pool", &"crystal", &"pool", &"reed", &"crystal"])
    _create_corridor_zone(&"crystal_grotto", Vector3(15.0, ground_y, 4.0), Color(0.12, 0.10, 0.24, 1.0), Color(0.42, 0.20, 1.0, 1.0), [&"crystal", &"fungus", &"root_arch", &"spore_motes", &"crystal"])

func _create_corridor_zone(biome: StringName, center: Vector3, ground_color: Color, glow_color: Color, categories: Array) -> void:
    center.y = _surface_height_at(center.x, center.z)
    var profile: Dictionary = SeedriftBiomeAssetRegistry.profile_for(biome)
    var ecology: Dictionary = SeedriftBiomeAssetRegistry.ecology_for(biome)
    ground_color = profile["ground"]
    glow_color = profile["glow"]
    var zone := Node3D.new()
    zone.name = "BiomeCorridor_%s" % String(biome)
    zone.position = center
    zone.set_meta("biome", biome)
    zone.set_meta("display_name", profile["display"])
    zone.set_meta("climate_tagline", profile["tagline"])
    zone.set_meta("fauna_roster", ecology["fauna"])
    zone.set_meta("flora_roster", ecology["flora"])
    zone.set_meta("resource_type", ecology["resource"])
    zone.set_meta("hazard", ecology["hazard"])
    zone.set_meta("landmark_role", ecology["landmark"])
    var patch := MeshInstance3D.new()
    patch.name = "ClimatePatch"
    var patch_size := Vector2(5.6, 6.0)
    patch.mesh = _create_surface_patch_mesh(center, patch_size)
    var patch_material := StandardMaterial3D.new()
    patch_material.albedo_color = ground_color
    patch_material.roughness = 0.96
    patch_material.emission_enabled = true
    patch_material.emission = glow_color * 0.08
    patch_material.emission_energy_multiplier = 0.7
    patch.material_override = patch_material
    patch.position.y = 0.015
    zone.add_child(patch)
    zone.add_child(_create_biome_ground_cover(center, biome, ground_color, glow_color))
    _add_zone_edge(zone, Vector3(0.0, 0.04, -2.98), Vector3(5.45, 0.08, 0.06), glow_color)
    _add_zone_edge(zone, Vector3(0.0, 0.04, 2.98), Vector3(5.45, 0.08, 0.06), glow_color)
    var title := Label3D.new()
    title.name = "BiomeLabel"
    title.text = String(profile["display"]).to_upper()
    title.font_size = 32
    title.outline_size = 8
    title.modulate = glow_color
    title.position = Vector3(0.0, 2.7, 0.0)
    title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    zone.add_child(title)
    var subtitle := Label3D.new()
    subtitle.name = "ClimateTagline"
    subtitle.text = String(profile["tagline"])
    subtitle.font_size = 16
    subtitle.outline_size = 5
    subtitle.modulate = Color(glow_color, 0.82)
    subtitle.position = Vector3(0.0, 2.25, 0.0)
    subtitle.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    zone.add_child(subtitle)
    var ecology_readout := Label3D.new()
    ecology_readout.name = "EcologyReadout"
    ecology_readout.text = "FAUNA  %s\nFLORA  %s\nHAZARD  %s" % [String(ecology["fauna"][0]), String(ecology["flora"][0]), String(ecology["hazard"])]
    ecology_readout.font_size = 11
    ecology_readout.outline_size = 4
    ecology_readout.modulate = Color(glow_color, 0.70)
    ecology_readout.position = Vector3(0.0, 1.72, 0.0)
    ecology_readout.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    zone.add_child(ecology_readout)
    for index in range(categories.size()):
        var angle := TAU * float(index) / float(categories.size())
        var local_position := Vector3(cos(angle) * 2.25, 0.0, sin(angle) * 1.35)
        local_position.y = _surface_height_at(center.x + local_position.x, center.z + local_position.z) - center.y
        var prop := _create_corridor_prop(StringName(categories[index]), local_position)
        _make_corridor_visual_only(prop)
        zone.add_child(prop)
    add_child(zone)
    _corridor_nodes.append(zone)

const GROUND_COVER_INSTANCE_COUNT := 144
const GROUND_COVER_HALF_EXTENT := Vector2(2.55, 2.75)

func _create_biome_ground_cover(center: Vector3, biome: StringName, ground_color: Color, glow_color: Color) -> MultiMeshInstance3D:
    var cover := MultiMeshInstance3D.new()
    cover.name = "GroundCover"

    var multimesh := MultiMesh.new()
    multimesh.transform_format = MultiMesh.TRANSFORM_3D
    multimesh.use_colors = true
    multimesh.mesh = _ground_cover_mesh
    multimesh.instance_count = GROUND_COVER_INSTANCE_COUNT

    var cover_rng := RandomNumberGenerator.new()
    cover_rng.seed = int(hash(String(biome))) ^ prop_seed
    for instance_index in range(GROUND_COVER_INSTANCE_COUNT):
        var local_x := cover_rng.randf_range(-GROUND_COVER_HALF_EXTENT.x, GROUND_COVER_HALF_EXTENT.x)
        var local_z := cover_rng.randf_range(-GROUND_COVER_HALF_EXTENT.y, GROUND_COVER_HALF_EXTENT.y)
        var surface_y := _surface_height_at(center.x + local_x, center.z + local_z) - center.y
        var width := cover_rng.randf_range(0.05, 0.095)
        var height := cover_rng.randf_range(0.28, 0.58)
        var rotation := cover_rng.randf_range(0.0, TAU)
        var basis := Basis(Vector3.UP, rotation).scaled(Vector3(width, height, width))
        multimesh.set_instance_transform(instance_index, Transform3D(basis, Vector3(local_x, surface_y, local_z)))
        multimesh.set_instance_color(
            instance_index,
            ground_color.lerp(glow_color, cover_rng.randf_range(0.08, 0.24))
        )

    cover.multimesh = multimesh
    cover.material_override = _ground_cover_material
    return cover


func _make_ground_cover_material() -> ShaderMaterial:
    var material := ShaderMaterial.new()
    material.shader = load("res://shaders/ground_cover_wind.gdshader") as Shader
    return material


func _make_ground_cover_blade_mesh() -> ArrayMesh:
    var vertices := PackedVector3Array([
        Vector3(-0.5, 0.0, 0.0),
        Vector3(0.0, 1.0, 0.0),
        Vector3(0.5, 0.0, 0.0),
        Vector3(0.0, 0.0, -0.5),
        Vector3(0.0, 1.0, 0.0),
        Vector3(0.0, 0.0, 0.5),
    ])
    var normals := PackedVector3Array([
        Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD,
        Vector3.RIGHT, Vector3.RIGHT, Vector3.RIGHT,
    ])
    var indices := PackedInt32Array([0, 1, 2, 3, 4, 5])
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh


const CLIMATE_PATCH_SUBDIVISIONS := 8

func _create_surface_patch_mesh(center: Vector3, size: Vector2) -> ArrayMesh:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var indices := PackedInt32Array()
    var subdivisions := CLIMATE_PATCH_SUBDIVISIONS
    var step_x := size.x / float(subdivisions)
    var step_z := size.y / float(subdivisions)

    for z in range(subdivisions + 1):
        for x in range(subdivisions + 1):
            var local_x := -size.x * 0.5 + float(x) * step_x
            var local_z := -size.y * 0.5 + float(z) * step_z
            var surface_height := _surface_height_at(center.x + local_x, center.z + local_z)
            vertices.append(Vector3(local_x, surface_height - center.y, local_z))
            normals.append(Vector3.UP)

    var row := subdivisions + 1
    for z in range(subdivisions):
        for x in range(subdivisions):
            var a := z * row + x
            var b := a + 1
            var c := a + row
            var d := c + 1
            indices.append_array(PackedInt32Array([a, c, b, b, c, d]))

    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

func _add_zone_edge(zone: Node3D, position: Vector3, size: Vector3, color: Color) -> void:
    var edge := MeshInstance3D.new()
    edge.name = "ClimateEdge"
    var mesh := BoxMesh.new()
    mesh.size = size
    edge.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.emission_enabled = true
    material.emission = color
    material.emission_energy_multiplier = 1.2
    material.roughness = 0.55
    edge.material_override = material
    edge.position = position
    zone.add_child(edge)

func _create_corridor_prop(category: StringName, local_position: Vector3) -> Node3D:
    if category == &"crystal":
        return _create_crystals(local_position)
    if category == &"fungus":
        return _create_giant_fungus(local_position)
    if category == &"reed":
        return _create_reeds(local_position)
    if category == &"root_arch":
        return _create_root_arch(local_position)
    if category == &"pool":
        return _create_luminous_pool(local_position)
    if category == &"spore_motes":
        return _create_spore_motes(local_position)
    if category == &"relay":
        return _create_relay(local_position)
    return _create_rock(local_position)

func _make_corridor_visual_only(root: Node) -> void:
    if root is CollisionObject3D:
        var collision_object := root as CollisionObject3D
        collision_object.collision_layer = 0
        collision_object.collision_mask = 0
    for child in root.get_children():
        if child is CollisionShape3D:
            (child as CollisionShape3D).disabled = true
        _make_corridor_visual_only(child)

func _surface_height_at(x: float, z: float) -> float:
    if _clipmap != null:
        return _clipmap.get_visual_surface_height_at(x, z)
    return ground_y

func _category_for_position(position: Vector3, index: int) -> StringName:
    if _sampler == null:
        return &"rock"
    var longitude: float = atan2(position.z, position.x)
    var latitude: float = clamp(position.z / max(area_radius, 0.001), -1.0, 1.0) * (PI * 0.5)
    var sample := _sampler.sample(longitude, latitude)
    var biome_names: Array[StringName] = [&"bloomfields", &"fungal_wetland", &"relay_scar", &"twilight_ridge", &"crystal_canopy", &"ember_mire", &"saltwind_dunes", &"aurora_tundra", &"tidewater_expanse", &"deepsea_shelf", &"hollowroot_caverns", &"crystal_grotto"]
    var biome := biome_names[int(sample["biome_index"])]
    var random_value := fposmod(float(index) * 0.6180339 + float(sample["temperature"]) * 0.37, 1.0)
    return SeedriftBiomeAssetRegistry.choose_category(biome, random_value, index % 5 == 0)

func _next_clear_position() -> Vector3:
    var candidate := Vector3.ZERO
    for _attempt in range(24):
        var angle := _rng.randf_range(0.0, TAU)
        var distance := _rng.randf_range(5.0, area_radius)
        candidate = Vector3(cos(angle) * distance, 0.0, sin(angle) * distance)
        candidate.y = _surface_height_at(candidate.x, candidate.z)
        var protected_position := Vector3(protected_spawn_position.x, candidate.y, protected_spawn_position.z)
        if candidate.distance_to(protected_position) >= protected_spawn_radius:
            return candidate
    var fallback := Vector3(area_radius, 0.0, area_radius)
    fallback.y = _surface_height_at(fallback.x, fallback.z)
    return fallback

func _create_rock(position: Vector3) -> Node3D:
    var body: Node3D = StaticBody3D.new() if collision_for_large_props else Node3D.new()
    body.name = "Rock_%d" % _created_props.size()
    body.position = position
    body.rotation.y = _rng.randf_range(0.0, TAU)
    body.scale = Vector3(_rng.randf_range(0.8, 1.8), _rng.randf_range(0.65, 1.3), _rng.randf_range(0.8, 1.5))
    var mesh := MeshInstance3D.new()
    mesh.mesh = _rock_mesh
    mesh.material_override = _rock_material
    body.add_child(mesh)
    if collision_for_large_props:
        var collision := CollisionShape3D.new()
        var shape := ConvexPolygonShape3D.new()
        shape.points = PackedVector3Array([Vector3(-0.9, -0.35, -0.7), Vector3(0.9, -0.35, -0.7), Vector3(-0.8, -0.35, 0.7), Vector3(0.8, -0.35, 0.7), Vector3(0.0, 1.0, 0.0), Vector3(-0.45, 0.55, -0.35), Vector3(0.45, 0.55, 0.35)])
        collision.shape = shape
        body.add_child(collision)
    return body

func _create_crystals(position: Vector3) -> Node3D:
    var root := Node3D.new()
    root.name = "TideglassCluster_%d" % _created_props.size()
    root.position = position
    for shard_index in range(3):
        var shard := MeshInstance3D.new()
        shard.mesh = _crystal_mesh
        shard.material_override = _crystal_material
        shard.position = Vector3(_rng.randf_range(-0.45, 0.45), 0.55, _rng.randf_range(-0.45, 0.45))
        shard.rotation_degrees = Vector3(_rng.randf_range(-8.0, 8.0), _rng.randf_range(0.0, 360.0), _rng.randf_range(-8.0, 8.0))
        shard.scale = Vector3.ONE * _rng.randf_range(0.65, 1.25)
        root.add_child(shard)
    var glow := OmniLight3D.new()
    glow.light_color = CRYSTAL_GLOW
    glow.light_energy = 0.55
    glow.omni_range = 2.8
    glow.position.y = 0.65
    root.add_child(glow)
    return root

func _create_reeds(position: Vector3) -> Node3D:
    var root := Node3D.new()
    root.name = "VeilReed_%d" % _created_props.size()
    root.position = position
    for reed_index in range(5):
        var reed := MeshInstance3D.new()
        reed.mesh = _reed_mesh
        reed.material_override = _reed_material
        reed.position = Vector3(_rng.randf_range(-0.7, 0.7), 0.45, _rng.randf_range(-0.7, 0.7))
        reed.rotation_degrees = Vector3(_rng.randf_range(-12.0, 12.0), _rng.randf_range(0.0, 360.0), _rng.randf_range(-12.0, 12.0))
        reed.scale = Vector3.ONE * _rng.randf_range(0.7, 1.35)
        root.add_child(reed)
    return root

func _create_relay(position: Vector3) -> Node3D:
    var body: Node3D = StaticBody3D.new() if collision_for_large_props else Node3D.new()
    body.name = "RelayObelisk_%d" % _created_props.size()
    body.position = position
    body.scale = Vector3(0.85, 1.5, 0.85)
    var mesh := MeshInstance3D.new()
    mesh.mesh = _relay_mesh
    mesh.material_override = _relay_material
    body.add_child(mesh)
    if collision_for_large_props:
        var collision := CollisionShape3D.new()
        var shape := CylinderShape3D.new()
        shape.radius = 0.48
        shape.height = 2.0
        collision.shape = shape
        body.add_child(collision)
    var glow := OmniLight3D.new()
    glow.light_color = RELAY_GLOW
    glow.light_energy = 0.7
    glow.omni_range = 4.0
    glow.position.y = 1.2
    body.add_child(glow)
    return body

func _create_giant_fungus(position: Vector3) -> Node3D:
    var root: Node3D = StaticBody3D.new() if collision_for_large_props else Node3D.new()
    root.name = "GiantFungus_%d" % _created_props.size()
    root.position = position
    root.scale = Vector3.ONE * _rng.randf_range(0.8, 1.35)
    var stalk := MeshInstance3D.new()
    stalk.mesh = _fungus_stalk_mesh
    stalk.material_override = _fungus_material
    stalk.position.y = 0.72
    root.add_child(stalk)
    var cap := MeshInstance3D.new()
    cap.mesh = _fungus_cap_mesh
    cap.material_override = _fungus_material
    cap.position.y = 1.45
    cap.scale = Vector3(1.35, 0.62, 1.35)
    root.add_child(cap)
    if collision_for_large_props:
        var collision := CollisionShape3D.new()
        var shape := CylinderShape3D.new()
        shape.radius = 0.65
        shape.height = 1.7
        collision.shape = shape
        collision.position.y = 0.85
        root.add_child(collision)
    var glow := OmniLight3D.new()
    glow.light_color = FUNGUS_GLOW
    glow.light_energy = 0.75
    glow.omni_range = 3.5
    glow.position.y = 1.35
    root.add_child(glow)
    return root

func _create_root_arch(position: Vector3) -> Node3D:
    var root: Node3D = StaticBody3D.new() if collision_for_large_props else Node3D.new()
    root.name = "RootArch_%d" % _created_props.size()
    root.position = position
    root.rotation.y = _rng.randf_range(0.0, TAU)
    var left := MeshInstance3D.new()
    left.mesh = _root_mesh
    left.material_override = _root_material
    left.position = Vector3(-0.8, 0.85, 0)
    left.rotation.z = deg_to_rad(-25.0)
    root.add_child(left)
    var right := MeshInstance3D.new()
    right.mesh = _root_mesh
    right.material_override = _root_material
    right.position = Vector3(0.8, 0.85, 0)
    right.rotation.z = deg_to_rad(25.0)
    root.add_child(right)
    var crown := MeshInstance3D.new()
    crown.mesh = _root_mesh
    crown.material_override = _root_material
    crown.position = Vector3(0, 1.6, 0)
    crown.rotation.z = PI * 0.5
    crown.scale = Vector3(0.8, 1.0, 0.8)
    root.add_child(crown)
    return root

func _create_luminous_pool(position: Vector3) -> Node3D:
    var root := Node3D.new()
    root.name = "LuminousPool_%d" % _created_props.size()
    root.position = position
    var pool := MeshInstance3D.new()
    pool.mesh = _pool_mesh
    pool.material_override = _pool_material
    pool.scale = Vector3(_rng.randf_range(1.2, 2.4), 1.0, _rng.randf_range(0.8, 1.5))
    pool.position.y = 0.035
    root.add_child(pool)
    var glow := OmniLight3D.new()
    glow.light_color = POOL_GLOW
    glow.light_energy = 0.45
    glow.omni_range = 2.6
    glow.position.y = 0.1
    root.add_child(glow)
    return root

func _create_spore_motes(position: Vector3) -> Node3D:
    var root := Node3D.new()
    root.name = "SporeMotes_%d" % _created_props.size()
    root.position = position + Vector3.UP * 0.8
    for mote_index in range(7):
        var mote := MeshInstance3D.new()
        mote.mesh = _spore_mesh
        mote.material_override = _fungus_material
        mote.position = Vector3(_rng.randf_range(-1.2, 1.2), _rng.randf_range(0.0, 1.6), _rng.randf_range(-1.2, 1.2))
        mote.scale = Vector3.ONE * _rng.randf_range(0.35, 0.8)
        root.add_child(mote)
    return root

func _make_material(base: Color, emission: Color, roughness: float, energy: float) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = base
    material.roughness = roughness
    material.emission_enabled = true
    material.emission = emission
    material.emission_energy_multiplier = energy
    return material

func _make_rock_mesh() -> ArrayMesh:
    var mesh := PrismMesh.new()
    mesh.size = Vector3(1.7, 1.5, 1.5)
    mesh.left_to_right = 0.35
    return _mesh_resource(mesh)

func _make_crystal_mesh() -> ArrayMesh:
    var mesh := PrismMesh.new()
    mesh.size = Vector3(0.42, 1.8, 0.42)
    mesh.left_to_right = 0.72
    return _mesh_resource(mesh)

func _make_reed_mesh() -> ArrayMesh:
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.035
    mesh.bottom_radius = 0.09
    mesh.height = 1.8
    mesh.radial_segments = 7
    return _mesh_resource(mesh)

func _make_relay_mesh() -> ArrayMesh:
    var mesh := PrismMesh.new()
    mesh.size = Vector3(0.8, 2.0, 0.8)
    mesh.left_to_right = 0.5
    return _mesh_resource(mesh)

func _make_fungus_stalk_mesh() -> ArrayMesh:
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.28
    mesh.bottom_radius = 0.5
    mesh.height = 1.45
    mesh.radial_segments = 12
    return _mesh_resource(mesh)

func _make_fungus_cap_mesh() -> ArrayMesh:
    var mesh := SphereMesh.new()
    mesh.radius = 1.0
    mesh.height = 0.75
    mesh.radial_segments = 16
    mesh.rings = 6
    return _mesh_resource(mesh)

func _make_root_mesh() -> ArrayMesh:
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.18
    mesh.bottom_radius = 0.42
    mesh.height = 1.9
    mesh.radial_segments = 9
    return _mesh_resource(mesh)

func _make_pool_mesh() -> ArrayMesh:
    var mesh := CylinderMesh.new()
    mesh.top_radius = 1.0
    mesh.bottom_radius = 1.05
    mesh.height = 0.06
    mesh.radial_segments = 24
    return _mesh_resource(mesh)

func _make_spore_mesh() -> ArrayMesh:
    var mesh := SphereMesh.new()
    mesh.radius = 0.12
    mesh.height = 0.24
    mesh.radial_segments = 8
    mesh.rings = 4
    return _mesh_resource(mesh)

func _mesh_resource(mesh: PrimitiveMesh) -> ArrayMesh:
    var array_mesh := ArrayMesh.new()
    array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh.get_mesh_arrays())
    return array_mesh

func get_created_prop_count() -> int:
    return _created_props.size()
