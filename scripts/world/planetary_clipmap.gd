class_name SeedriftPlanetaryClipmap
extends Node3D
## Player-following concentric terrain rings for stable local detail and collision.
## Rebuilds only when the player crosses into a new "coarse" focus cell, not every cell —
## this dramatically reduces mesh regeneration cost for the same visual result.
##
## Art pipeline: rings use the shared SeedriftShaderLibrary terrain biome shader
## instead of a per-ring StandardMaterial3D, so biome banding, distance detail fade
## and night bioluminescence stay consistent with the cube-sphere terrain and can be
## driven globally by time-of-day or SeedriftPerformanceDirector.

@export var planet_seed := SeedriftPlanetSampler.DEFAULT_SEED
@export var playable_extent := 18.0
@export var cell_size := 1.5
@export var elevation_scale := 0.18
@export var collision_enabled := true
## How many focus-cell moves before the inner ring rebuilds.
@export var inner_rebuild_every_cells := 1
## How many focus-cell moves before the mid ring rebuilds (2 = every 2 cell moves).
@export var mid_rebuild_every_cells := 3
## How many focus-cell moves before the outer ring rebuilds.
@export var outer_rebuild_every_cells := 6

const RINGS := [
    {"inner": 0.0, "outer": 8.0, "cells": 16, "collision": true},
    {"inner": 8.0, "outer": 16.0, "cells": 14, "collision": false},
    {"inner": 16.0, "outer": 25.0, "cells": 12, "collision": false},
]
const BIOME_COLORS := [
    Color(0.08, 0.22, 0.20), Color(0.06, 0.28, 0.31), Color(0.10, 0.18, 0.34),
    Color(0.20, 0.12, 0.28), Color(0.12, 0.28, 0.34), Color(0.30, 0.12, 0.08),
    Color(0.34, 0.27, 0.12), Color(0.16, 0.28, 0.38), Color(0.05, 0.24, 0.30),
    Color(0.03, 0.12, 0.24), Color(0.07, 0.09, 0.12), Color(0.18, 0.10, 0.28),
]

var sampler: SeedriftPlanetSampler
var _ring_nodes: Array[MeshInstance3D] = []
var _last_focus_cell := Vector2i(999999, 999999)
var _last_focus := Vector3.ZERO
var _cells_moved := 0
var _ring_materials: Array[ShaderMaterial] = []
var _night_glow := 0.0

func _ready() -> void:
    sampler = SeedriftPlanetSampler.new(planet_seed)
    _rebuild(Vector3.ZERO)

func _process(_delta: float) -> void:
    var player := get_tree().get_first_node_in_group("player") as Node3D
    if player == null:
        return
    var focus := Vector2i(floor(player.global_position.x / cell_size), floor(player.global_position.z / cell_size))
    if focus == _last_focus_cell:
        return
    var dx: int = abs(focus.x - _last_focus_cell.x)
    var dz: int = abs(focus.y - _last_focus_cell.y)
    var moved: int = max(dx, dz)
    if moved == 999999:
        # First frame after _ready() already built — skip.
        _last_focus_cell = focus
        return
    _cells_moved += moved
    var needs_rebuild := false
    if _cells_moved >= outer_rebuild_every_cells:
        needs_rebuild = true
    elif _cells_moved >= mid_rebuild_every_cells:
        needs_rebuild = true
    elif _cells_moved >= inner_rebuild_every_cells:
        needs_rebuild = true
    if needs_rebuild:
        _rebuild(player.global_position)
        _cells_moved = 0
    _last_focus_cell = focus

func _rebuild(focus_position: Vector3) -> void:
    var focus_cell := Vector2i(floor(focus_position.x / cell_size), floor(focus_position.z / cell_size))
    _last_focus_cell = focus_cell
    _last_focus = Vector3(float(focus_cell.x) * cell_size, 0.0, float(focus_cell.y) * cell_size)
    for i in _ring_nodes.size():
        var ring := _ring_nodes[i]
        if is_instance_valid(ring):
            ring.queue_free()
    _ring_nodes.clear()
    _ring_materials.clear()
    for ring_definition in RINGS:
        var ring := _create_ring(ring_definition)
        _ring_nodes.append(ring)
        add_child(ring)

func _create_ring(definition: Dictionary) -> MeshInstance3D:
    var ring := MeshInstance3D.new()
    ring.name = "ClipmapRing_%d_%d" % [int(definition["inner"]), int(definition["outer"])]
    var mesh := _build_ring_mesh(float(definition["inner"]), float(definition["outer"]), int(definition["cells"]))
    ring.mesh = mesh
    var center_sample := _sample_world(_last_focus.x, _last_focus.z)
    var material := SeedriftShaderLibrary.terrain_material(BIOME_COLORS[int(center_sample["biome_index"])])
    material.set_shader_parameter("night_glow", _night_glow)
    ring.material_override = material
    _ring_materials.append(material)
    if collision_enabled and bool(definition["collision"]):
        var body := StaticBody3D.new()
        body.name = "Collision"
        var shape := CollisionShape3D.new()
        var concave := ConcavePolygonShape3D.new()
        concave.set_faces(mesh.get_faces())
        shape.shape = concave
        body.add_child(shape)
        ring.add_child(body)
    return ring

func _build_ring_mesh(inner: float, outer: float, cells: int) -> ArrayMesh:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var colors := PackedColorArray()
    var indices := PackedInt32Array()
    var half := outer
    var step := (outer * 2.0) / float(cells)
    for z in range(cells + 1):
        for x in range(cells + 1):
            var local_x := -half + float(x) * step
            var local_z := -half + float(z) * step
            var distance := Vector2(local_x, local_z).length()
            var height := 0.0
            if distance >= inner - step * 0.8 and distance <= outer + step * 0.8:
                var sample := _sample_world(_last_focus.x + local_x, _last_focus.z + local_z)
                height = float(sample["elevation"]) * elevation_scale
                var biome_index: int = sample["biome_index"]
                var next_biome := (biome_index + 1) % BIOME_COLORS.size()
                colors.append(BIOME_COLORS[biome_index].lerp(BIOME_COLORS[next_biome], float(sample["biome_blend"])))
            else:
                colors.append(Color(0.03, 0.09, 0.11, 1.0))
            vertices.append(Vector3(_last_focus.x + local_x, height - 0.12, _last_focus.z + local_z))
            normals.append(Vector3.UP)
    for z in range(cells):
        for x in range(cells):
            var center := Vector2(-half + (float(x) + 0.5) * step, -half + (float(z) + 0.5) * step)
            if center.length() < inner or center.length() > outer:
                continue
            var row := cells + 1
            var a := z * row + x
            var b := a + 1
            var c := a + row
            var d := c + 1
            indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_COLOR] = colors
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

func _sample_world(x: float, z: float) -> Dictionary:
    var wrapped_x := _wrap_surface_coordinate(x)
    var wrapped_z := _wrap_surface_coordinate(z)
    var longitude: float = wrapped_x / max(playable_extent, 0.001) * PI
    var latitude: float = wrapped_z / max(playable_extent, 0.001) * (PI * 0.5)
    return sampler.sample(longitude, latitude)

func _wrap_surface_coordinate(value: float) -> float:
    var span := playable_extent * 2.0
    return fposmod(value + playable_extent, span) - playable_extent

## Drives the bioluminescent emissive term on every ring (0 = day, 1 = night).
func set_night_glow(value: float) -> void:
    _night_glow = clampf(value, 0.0, 1.0)
    for material in _ring_materials:
        if is_instance_valid(material):
            material.set_shader_parameter("night_glow", _night_glow)

func get_ring_materials() -> Array[ShaderMaterial]:
    return _ring_materials

func get_ring_count() -> int:
    return _ring_nodes.size()

func get_collision_ring() -> MeshInstance3D:
    if _ring_nodes.is_empty():
        return null
    return _ring_nodes[0]
