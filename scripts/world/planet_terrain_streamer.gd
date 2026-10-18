class_name SeedriftPlanetTerrainStreamer
extends Node3D
## Streams deterministic spherical terrain patches around a longitude/latitude focus.

@export var planet_radius := 6.2
@export var planet_seed := SeedriftPlanetSampler.DEFAULT_SEED
@export var chunk_longitude_segments := 12
@export var chunk_latitude_segments := 8
@export var stream_radius := 1
@export var elevation_scale := 0.32
@export var playable_surface_mode := false
@export var playable_extent := 18.0
@export var collision_enabled := false
@export var surface_chunk_size := 6.0

const BIOME_COLORS := [
    Color(0.08, 0.22, 0.20), Color(0.06, 0.28, 0.31), Color(0.10, 0.18, 0.34),
    Color(0.20, 0.12, 0.28), Color(0.12, 0.28, 0.34), Color(0.30, 0.12, 0.08),
    Color(0.34, 0.27, 0.12), Color(0.16, 0.28, 0.38), Color(0.05, 0.24, 0.30),
    Color(0.03, 0.12, 0.24), Color(0.07, 0.09, 0.12), Color(0.18, 0.10, 0.28),
]

var sampler: SeedriftPlanetSampler
var _chunks: Dictionary = {}
var _focus := Vector2.ZERO
var _last_focus_chunk := Vector2i(999999, 999999)

func _ready() -> void:
    sampler = SeedriftPlanetSampler.new(planet_seed)
    if playable_surface_mode:
        stream_surface(Vector3.ZERO)
    else:
        stream_at(_focus)

func _process(_delta: float) -> void:
    if playable_surface_mode:
        var player := get_tree().get_first_node_in_group("player") as Node3D
        if player != null:
            stream_surface(player.global_position)

func stream_at(coordinates: Vector2) -> void:
    if playable_surface_mode:
        return
    _focus = Vector2(clamp(coordinates.x, -PI, PI), clamp(coordinates.y, -PI * 0.5, PI * 0.5))
    var focus_chunk := _chunk_for(_focus)
    if focus_chunk == _last_focus_chunk and not _chunks.is_empty():
        return
    _last_focus_chunk = focus_chunk
    var required := {}
    for lat_offset in range(-stream_radius, stream_radius + 1):
        for lon_offset in range(-stream_radius, stream_radius + 1):
            var chunk := Vector2i(focus_chunk.x + lon_offset, focus_chunk.y + lat_offset)
            var lat_count := int(ceil(float(PI) / chunk_latitude_size()))
            chunk.y = clamp(chunk.y, 0, lat_count - 1)
            chunk.x = _wrap_longitude_chunk(chunk.x)
            required[chunk] = true
            if not _chunks.has(chunk):
                _chunks[chunk] = _create_chunk(chunk)
    for chunk in _chunks.keys():
        if not required.has(chunk):
            _chunks[chunk].queue_free()
            _chunks.erase(chunk)

func stream_surface(position: Vector3) -> void:
    if not playable_surface_mode:
        return
    var focus := Vector2i(floor((position.x + playable_extent) / surface_chunk_size), floor((position.z + playable_extent) / surface_chunk_size))
    if focus == _last_focus_chunk and not _chunks.is_empty():
        return
    _last_focus_chunk = focus
    var required := {}
    var chunk_count := int(ceil(playable_extent * 2.0 / surface_chunk_size))
    for z_offset in range(-stream_radius, stream_radius + 1):
        for x_offset in range(-stream_radius, stream_radius + 1):
            var chunk := Vector2i(focus.x + x_offset, focus.y + z_offset)
            if chunk.x < 0 or chunk.y < 0 or chunk.x >= chunk_count or chunk.y >= chunk_count:
                continue
            required[chunk] = true
            if not _chunks.has(chunk):
                _chunks[chunk] = _create_surface_chunk(chunk, chunk_count)
    for chunk in _chunks.keys():
        if not required.has(chunk):
            _chunks[chunk].queue_free()
            _chunks.erase(chunk)

func _chunk_for(coordinates: Vector2) -> Vector2i:
    var lon_index := int(floor((coordinates.x + PI) / chunk_longitude_size()))
    var lat_index := int(floor((coordinates.y + PI * 0.5) / chunk_latitude_size()))
    return Vector2i(_wrap_longitude_chunk(lon_index), clamp(lat_index, 0, int(ceil(PI / chunk_latitude_size())) - 1))

func _wrap_longitude_chunk(index: int) -> int:
    var count := chunk_longitude_segments
    return posmod(index, count)

func chunk_longitude_size() -> float:
    return TAU / float(chunk_longitude_segments)

func chunk_latitude_size() -> float:
    return PI / float(chunk_longitude_segments / 2)

func _create_chunk(chunk: Vector2i) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.name = "TerrainChunk_%d_%d" % [chunk.x, chunk.y]
    instance.mesh = _build_chunk_mesh(chunk)
    var material := StandardMaterial3D.new()
    var center := Vector2((float(chunk.x) + 0.5) * chunk_longitude_size() - PI, (float(chunk.y) + 0.5) * chunk_latitude_size() - PI * 0.5)
    var sample := sampler.sample(center.x, center.y)
    material.albedo_color = BIOME_COLORS[int(sample["biome_index"])]
    material.roughness = 0.9
    material.emission_enabled = true
    material.emission = material.albedo_color * 0.16
    material.emission_energy_multiplier = 0.8
    instance.material_override = material
    add_child(instance)
    return instance

func _create_surface_chunk(chunk: Vector2i, chunk_count: int) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.name = "SurfaceTerrainChunk_%d_%d" % [chunk.x, chunk.y]
    var mesh := _build_surface_mesh(chunk, chunk_count)
    instance.mesh = mesh
    var material := StandardMaterial3D.new()
    var center_x := (float(chunk.x) + 0.5) * surface_chunk_size - playable_extent
    var center_z := (float(chunk.y) + 0.5) * surface_chunk_size - playable_extent
    var sample := sampler.sample(center_x / playable_extent * PI, center_z / playable_extent * (PI * 0.5))
    material.albedo_color = BIOME_COLORS[int(sample["biome_index"])]
    material.roughness = 0.94
    instance.material_override = material
    add_child(instance)
    if collision_enabled:
        var body := StaticBody3D.new()
        body.name = "Collision"
        var collision := CollisionShape3D.new()
        var shape := ConcavePolygonShape3D.new()
        shape.set_faces(mesh.get_faces())
        collision.shape = shape
        body.add_child(collision)
        instance.add_child(body)
    return instance

func _build_surface_mesh(chunk: Vector2i, chunk_count: int) -> ArrayMesh:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var indices := PackedInt32Array()
    var steps := 6
    var origin_x := float(chunk.x) * surface_chunk_size - playable_extent
    var origin_z := float(chunk.y) * surface_chunk_size - playable_extent
    for z_step in range(steps + 1):
        for x_step in range(steps + 1):
            var x := origin_x + float(x_step) / float(steps) * surface_chunk_size
            var z := origin_z + float(z_step) / float(steps) * surface_chunk_size
            var sample := sampler.sample(x / playable_extent * PI, z / playable_extent * (PI * 0.5))
            var height := float(sample["elevation"]) * elevation_scale * 0.35
            vertices.append(Vector3(x, height - 0.12, z))
            normals.append(Vector3.UP)
    var row := steps + 1
    for z_step in range(steps):
        for x_step in range(steps):
            var a := z_step * row + x_step
            var b := a + 1
            var c := a + row
            var d := c + 1
            # Clockwise winding so the collider's solid side faces +Y.
            indices.append_array(PackedInt32Array([a, b, c, b, d, c]))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

func _build_chunk_mesh(chunk: Vector2i) -> ArrayMesh:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var uvs := PackedVector2Array()
    var indices := PackedInt32Array()
    var lon_size := chunk_longitude_size()
    var lat_size := chunk_latitude_size()
    for lat_step in range(chunk_latitude_segments + 1):
        var lat := (float(chunk.y) + float(lat_step) / float(chunk_latitude_segments)) * lat_size - PI * 0.5
        for lon_step in range(chunk_longitude_segments + 1):
            var lon := (float(chunk.x) + float(lon_step) / float(chunk_longitude_segments)) * lon_size - PI
            var sample := sampler.sample(lon, lat)
            var direction := Vector3(cos(lat) * sin(lon), sin(lat), cos(lat) * cos(lon)).normalized()
            var height := float(sample["elevation"]) * elevation_scale
            vertices.append(direction * (planet_radius + height))
            normals.append(direction)
            uvs.append(Vector2(float(lon_step) / float(chunk_longitude_segments), float(lat_step) / float(chunk_latitude_segments)))
    var row := chunk_longitude_segments + 1
    for lat_step in range(chunk_latitude_segments):
        for lon_step in range(chunk_longitude_segments):
            var a := lat_step * row + lon_step
            var b := a + 1
            var c := a + row
            var d := c + 1
            indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_TEX_UV] = uvs
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh
