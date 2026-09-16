class_name SeedriftPlanetTerrainStreamer
extends Node3D
## Streams deterministic spherical terrain patches around a longitude/latitude focus.

@export var planet_radius := 6.2
@export var planet_seed := SeedriftPlanetSampler.DEFAULT_SEED
@export var chunk_longitude_segments := 12
@export var chunk_latitude_segments := 8
@export var stream_radius := 1
@export var elevation_scale := 0.32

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
    stream_at(_focus)

func stream_at(coordinates: Vector2) -> void:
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
