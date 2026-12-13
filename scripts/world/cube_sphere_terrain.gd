class_name SeedriftCubeSphereTerrain
extends Node3D

const PhysicalMaterials := preload("res://scripts/world/physical_material_library.gd")
## Cube-sphere planetary terrain with quadtree tiles and distance-based LOD.

@export var planet_radius := 6.2
@export var planet_seed := SeedriftPlanetSampler.DEFAULT_SEED
@export_range(1, 2, 1) var generation_version := SeedriftPlanetSampler.CURRENT_GENERATION_VERSION
@export var max_level := 2
@export var root_level := 0
@export var tile_resolution := 8
@export var detail_scale := 0.32

const FACE_NORMALS := [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]
const BIOME_COLORS := [
    Color(0.08, 0.22, 0.20), Color(0.06, 0.28, 0.31), Color(0.10, 0.18, 0.34),
    Color(0.20, 0.12, 0.28), Color(0.12, 0.28, 0.34), Color(0.30, 0.12, 0.08),
    Color(0.34, 0.27, 0.12), Color(0.16, 0.28, 0.38), Color(0.05, 0.24, 0.30),
    Color(0.03, 0.12, 0.24), Color(0.07, 0.09, 0.12), Color(0.18, 0.10, 0.28),
]

var sampler: SeedriftPlanetSampler
var _tiles: Dictionary = {}
var _focus_direction := Vector3(0, 0, 1)
var _last_focus := Vector3.ZERO

func _ready() -> void:
    # Keep exported tessellation settings inside a predictable generation budget.
    max_level = clampi(max_level, 0, 6)
    root_level = clampi(root_level, 0, max_level)
    tile_resolution = clampi(tile_resolution, 2, 64)
    add_to_group("planet_generation_consumers")
    sampler = SeedriftPlanetSampler.new(planet_seed, generation_version)
    stream_at(Vector3(0, 0, 1))

func set_planet_generation(world_seed: int, next_generation_version: int) -> void:
    var next_version := clampi(next_generation_version, 1, SeedriftPlanetSampler.CURRENT_GENERATION_VERSION)
    if planet_seed == world_seed and generation_version == next_version and sampler != null:
        return
    planet_seed = world_seed
    generation_version = next_version
    sampler = SeedriftPlanetSampler.new(planet_seed, generation_version)
    for tile in _tiles.values():
        if is_instance_valid(tile):
            tile.queue_free()
    _tiles.clear()
    _last_focus = Vector3.ZERO
    stream_at(_focus_direction)

func stream_at(direction: Vector3) -> void:
    if not _is_finite_vector(direction):
        return
    var direction_length_squared := direction.length_squared()
    if not is_finite(direction_length_squared):
        return
    _focus_direction = direction / sqrt(direction_length_squared) if direction_length_squared > 0.001 else Vector3(0, 0, 1)
    if _last_focus.distance_squared_to(_focus_direction) < 0.0004 and not _tiles.is_empty():
        return
    _last_focus = _focus_direction
    var required := {}
    for face in range(6):
        _select_tile(face, root_level, 0, 0, required)
    for key in _tiles.keys():
        if not required.has(key):
            _tiles[key].queue_free()
            _tiles.erase(key)

func _select_tile(face: int, level: int, tile_x: int, tile_y: int, required: Dictionary) -> void:
    var key := "%d:%d:%d:%d" % [face, level, tile_x, tile_y]
    var center := _tile_direction(face, level, tile_x, tile_y, 0.5, 0.5)
    var facing := center.dot(_focus_direction)
    var should_split := level < max_level and facing > 0.18 + float(level) * 0.16
    if should_split:
        for child_y in range(2):
            for child_x in range(2):
                _select_tile(face, level + 1, tile_x * 2 + child_x, tile_y * 2 + child_y, required)
        return
    required[key] = true
    if not _tiles.has(key):
        _tiles[key] = _create_tile(face, level, tile_x, tile_y)

func _create_tile(face: int, level: int, tile_x: int, tile_y: int) -> MeshInstance3D:
    var tile := MeshInstance3D.new()
    tile.name = "CubeSphereTile_%d_%d_%d_%d" % [face, level, tile_x, tile_y]
    tile.mesh = _build_tile_mesh(face, level, tile_x, tile_y)
    var material := StandardMaterial3D.new()
    var center := _tile_direction(face, level, tile_x, tile_y, 0.5, 0.5)
    var sample := _sample_direction(center)
    material.albedo_color = BIOME_COLORS[int(sample["biome_index"])]
    material.vertex_color_use_as_albedo = true
    var material_profile := PhysicalMaterials.get_profile(StringName(sample.get("surface_material", &"dry_soil")))
    material.roughness = clampf(float(material_profile.get("roughness", 0.88)), 0.04, 1.0)
    material.emission_enabled = true
    material.emission = material.albedo_color * 0.14
    material.emission_energy_multiplier = 0.8
    tile.material_override = material
    add_child(tile)
    return tile

func _build_tile_mesh(face: int, level: int, tile_x: int, tile_y: int) -> ArrayMesh:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var colors := PackedColorArray()
    var uvs := PackedVector2Array()
    var indices := PackedInt32Array()
    var steps := tile_resolution
    for y in range(steps + 1):
        for x in range(steps + 1):
            var local_u := (float(x) + 0.0) / float(steps)
            var local_v := (float(y) + 0.0) / float(steps)
            var direction := _tile_direction(face, level, tile_x, tile_y, local_u, local_v)
            var sample := _sample_direction(direction)
            var vertex := direction * (planet_radius + float(sample["elevation"]) * detail_scale)
            vertices.append(vertex)
            normals.append(direction)
            var biome_index: int = sample["biome_index"]
            var next_biome := (biome_index + 1) % BIOME_COLORS.size()
            colors.append(BIOME_COLORS[biome_index].lerp(BIOME_COLORS[next_biome], float(sample["biome_blend"])))
            uvs.append(Vector2(local_u, local_v))
    var row := steps + 1
    for y in range(steps):
        for x in range(steps):
            var a := y * row + x
            var b := a + 1
            var c := a + row
            var d := c + 1
            indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_COLOR] = colors
    arrays[Mesh.ARRAY_TEX_UV] = uvs
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

func _tile_direction(face: int, level: int, tile_x: int, tile_y: int, local_u: float, local_v: float) -> Vector3:
    var axis_u: Vector3
    var axis_v: Vector3
    var normal: Vector3 = FACE_NORMALS[face]
    if abs(normal.y) > 0.5:
        axis_u = Vector3(1, 0, 0)
        axis_v = Vector3(0, 0, -1) if normal.y > 0 else Vector3(0, 0, 1)
    elif abs(normal.x) > 0.5:
        axis_u = Vector3(0, 0, -1) if normal.x > 0 else Vector3(0, 0, 1)
        axis_v = Vector3(0, 1, 0)
    else:
        axis_u = Vector3(1, 0, 0) if normal.z > 0 else Vector3(-1, 0, 0)
        axis_v = Vector3(0, 1, 0)
    var scale := pow(2.0, level)
    var u := ((float(tile_x) + local_u) / scale) * 2.0 - 1.0
    var v := ((float(tile_y) + local_v) / scale) * 2.0 - 1.0
    return (normal + axis_u * u + axis_v * v).normalized()

func _is_finite_vector(value: Vector3) -> bool:
    return is_finite(value.x) and is_finite(value.y) and is_finite(value.z)

func _sample_direction(direction: Vector3) -> Dictionary:
    var longitude := atan2(direction.z, direction.x)
    var latitude := asin(clamp(direction.y, -1.0, 1.0))
    return sampler.sample(longitude, latitude)

func get_active_tile_count() -> int:
    return _tiles.size()

func get_active_tile_keys() -> Array:
    return _tiles.keys()
