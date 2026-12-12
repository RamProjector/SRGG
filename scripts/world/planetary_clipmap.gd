class_name SeedriftPlanetaryClipmap
extends Node3D

const PhysicalMaterials := preload("res://scripts/world/physical_material_library.gd")
const WaterPoolShader := preload("res://shaders/water_pool.gdshader")
const LIQUID_PATCH_SEGMENTS := 16
const LIQUID_SHORELINE_STEPS := 4
const WATERWAY_RIBBON_STEPS := 6
## Player-following concentric terrain rings for stable local detail and collision.

@export var planet_seed := SeedriftPlanetSampler.DEFAULT_SEED
@export_range(1, 2, 1) var generation_version := SeedriftPlanetSampler.CURRENT_GENERATION_VERSION
@export var playable_extent := 18.0
@export var cell_size := 1.5
@export var elevation_scale := 0.18
@export var collision_enabled := true
@export var rebuild_interval := 0.18
@export var rebuild_distance := 4.5
@export_range(0.2, 5.0, 0.1) var liquid_surface_refresh_interval := 0.75

const RINGS := [
    {"inner": 0.0, "outer": 8.0, "cells": 16, "collision": true},
    {"inner": 8.0, "outer": 16.0, "cells": 14, "collision": true},
    {"inner": 16.0, "outer": 40.0, "cells": 24, "collision": true},
    # A coarser outer collision band extends safe walking coverage while
    # keeping the expensive near-player rings at their original resolution.
    {"inner": 40.0, "outer": 64.0, "cells": 24, "collision": true},
]
const BIOME_COLORS := [
    Color(0.08, 0.22, 0.20), Color(0.06, 0.28, 0.31), Color(0.10, 0.18, 0.34),
    Color(0.20, 0.12, 0.28), Color(0.12, 0.28, 0.34), Color(0.30, 0.12, 0.08),
    Color(0.34, 0.27, 0.12), Color(0.16, 0.28, 0.38), Color(0.05, 0.24, 0.30),
    Color(0.03, 0.12, 0.24), Color(0.07, 0.09, 0.12), Color(0.18, 0.10, 0.28),
]

var surface_provider: SeedriftPlanetarySurfaceProvider
var _ring_nodes: Array[MeshInstance3D] = []
var _collision_proxy: Node3D
var _collision_shapes: Array[CollisionShape3D] = []
var _last_focus_cell := Vector2i(999999, 999999)
var _last_focus := Vector3.ZERO
var _rebuild_cooldown := 0.0
var _follow_initialized := false
var _rebuild_pending := false
var _rebuild_focus := Vector3.ZERO
var _rebuild_ring_index := 0
var _rebuild_count := 0
var _ring_build_count := 0
var _queued_ring_free_count := 0
var _total_ring_build_ms := 0.0
var _max_ring_build_ms := 0.0
var _liquid_refresh_timer := 0.0
var _water_surface_node: MeshInstance3D
var _ice_surface_node: MeshInstance3D
var _waterway_surface_node: MeshInstance3D
var _liquid_surface_refresh_count := 0
var _water_surface_patch_count := 0
var _ice_surface_patch_count := 0
var _waterway_segment_count := 0
var _last_waterway_signature := ""
var _last_liquid_surface_signature := ""
var _last_ring_build_ms := 0.0

func _ready() -> void:
    _sanitize_configuration()
    surface_provider = SeedriftPlanetarySurfaceProvider.new(planet_seed, generation_version, playable_extent)
    _create_collision_proxy()
    _create_liquid_surface_nodes()
    # The player adds itself to its group in _ready(). Defer initialization so
    # the first visual rings and collision proxy are centered on the real spawn.
    call_deferred("_initialize_follow")

## Runtime scripts can modify exported values after the inspector validates them.
## Keep sampling, focus quantization, and rebuild cadence finite and non-degenerate.
func _sanitize_configuration() -> void:
    if not is_finite(cell_size):
        cell_size = 1.5
    cell_size = clampf(cell_size, 0.05, 32.0)
    if not is_finite(playable_extent):
        playable_extent = 18.0
    playable_extent = clampf(playable_extent, 1.0, 100000.0)
    if not is_finite(elevation_scale):
        elevation_scale = 0.18
    elevation_scale = clampf(elevation_scale, 0.001, 10.0)
    if not is_finite(rebuild_interval):
        rebuild_interval = 0.18
    rebuild_interval = clampf(rebuild_interval, 0.02, 5.0)
    if not is_finite(rebuild_distance):
        rebuild_distance = 4.5
    rebuild_distance = clampf(rebuild_distance, 0.1, 128.0)
    if not is_finite(liquid_surface_refresh_interval):
        liquid_surface_refresh_interval = 0.75
    liquid_surface_refresh_interval = clampf(liquid_surface_refresh_interval, 0.2, 5.0)
    generation_version = clampi(generation_version, 1, SeedriftPlanetSampler.CURRENT_GENERATION_VERSION)


func _initialize_follow() -> void:
    if _follow_initialized:
        return
    var player := get_tree().get_first_node_in_group("player") as Node3D
    if player == null or not _is_finite_vector(player.global_position):
        return
    _rebuild(player.global_position)
    _follow_initialized = true

func _process(_delta: float) -> void:
    _sanitize_configuration()
    if not is_finite(_delta) or _delta < 0.0:
        return
    _rebuild_cooldown = max(_rebuild_cooldown - _delta, 0.0)
    _liquid_refresh_timer -= _delta
    if _liquid_refresh_timer <= 0.0:
        _refresh_regional_liquid_surfaces()
        _liquid_refresh_timer = clampf(liquid_surface_refresh_interval, 0.2, 5.0)
    if _rebuild_pending:
        _rebuild_next_ring()
        return
    var player := get_tree().get_first_node_in_group("player") as Node3D
    if player == null or not _is_finite_vector(player.global_position):
        return
    var focus := Vector2i(floor(player.global_position.x / cell_size), floor(player.global_position.z / cell_size))
    if not _follow_initialized:
        _rebuild(player.global_position)
        _follow_initialized = true
        return
    var focus_position := Vector3(float(focus.x) * cell_size, 0.0, float(focus.y) * cell_size)
    if focus != _last_focus_cell and focus_position.distance_to(_last_focus) >= rebuild_distance and _rebuild_cooldown <= 0.0:
        _schedule_rebuild(player.global_position)
        _rebuild_cooldown = rebuild_interval

func _rebuild(focus_position: Vector3) -> void:
    # A full rebuild supersedes any ring-by-ring rebuild already in progress.
    # Reset the pending cursor before validating/replacing the complete ring set.
    _rebuild_pending = false
    _rebuild_ring_index = 0
    if not _is_finite_vector(focus_position):
        return
    var focus_cell := Vector2i(floor(focus_position.x / cell_size), floor(focus_position.z / cell_size))
    _last_focus_cell = focus_cell
    _last_focus = Vector3(float(focus_cell.x) * cell_size, 0.0, float(focus_cell.y) * cell_size)
    for ring in _ring_nodes:
        if is_instance_valid(ring):
            ring.queue_free()
    _ring_nodes.clear()
    for ring_index in RINGS.size():
        var ring := _create_ring(RINGS[ring_index])
        _ring_nodes.append(ring)
        add_child(ring)
        _update_collision_shape(ring_index, ring.mesh)

func _schedule_rebuild(focus_position: Vector3) -> void:
    var focus_cell := Vector2i(floor(focus_position.x / cell_size), floor(focus_position.z / cell_size))
    _last_focus_cell = focus_cell
    _last_focus = Vector3(float(focus_cell.x) * cell_size, 0.0, float(focus_cell.y) * cell_size)
    _rebuild_focus = focus_position
    _rebuild_ring_index = 0
    _rebuild_pending = true
    _rebuild_count += 1

func _rebuild_next_ring() -> void:
    if _rebuild_ring_index >= RINGS.size():
        _rebuild_pending = false
        return
    var ring_definition: Dictionary = RINGS[_rebuild_ring_index]
    var replacement := _create_ring(ring_definition)
    if _rebuild_ring_index < _ring_nodes.size():
        var previous := _ring_nodes[_rebuild_ring_index]
        _ring_nodes[_rebuild_ring_index] = replacement
        add_child(replacement)
        _update_collision_shape(_rebuild_ring_index, replacement.mesh)
        if is_instance_valid(previous):
            previous.visible = false
            previous.queue_free()
            _queued_ring_free_count += 1
    else:
        _ring_nodes.append(replacement)
        add_child(replacement)
    _rebuild_ring_index += 1

func _create_ring(definition: Dictionary) -> MeshInstance3D:
    var started_usec := Time.get_ticks_usec()
    var ring := MeshInstance3D.new()
    ring.name = "ClipmapRing_%d_%d" % [int(definition["inner"]), int(definition["outer"])]
    var mesh := _build_ring_mesh(float(definition["inner"]), float(definition["outer"]), int(definition["cells"]))
    ring.mesh = mesh
    var center_sample := _sample_world(_last_focus.x, _last_focus.z)
    var material := StandardMaterial3D.new()
    var center_color: Color = BIOME_COLORS[int(center_sample["biome_index"])]
    # Vertex colors already contain the biome palette. A biome-colored albedo
    # multiplies that palette a second time and makes the terrain nearly black.
    material.albedo_color = Color.WHITE
    material.vertex_color_use_as_albedo = true
    var surface_profile := PhysicalMaterials.get_profile(StringName(center_sample.get("surface_material", &"dry_soil")))
    material.roughness = clampf(float(surface_profile.get("roughness", 0.92)), 0.04, 1.0)
    material.emission_enabled = true
    material.emission = center_color * 0.1
    material.emission_energy_multiplier = 0.7
    ring.material_override = material
    var build_ms := float(Time.get_ticks_usec() - started_usec) / 1000.0
    _ring_build_count += 1
    _total_ring_build_ms += build_ms
    _max_ring_build_ms = max(_max_ring_build_ms, build_ms)
    _last_ring_build_ms = build_ms
    return ring

func _create_liquid_surface_nodes() -> void:
    _water_surface_node = MeshInstance3D.new()
    _water_surface_node.name = "RegionalWaterSurfaces"
    _water_surface_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var water_material := ShaderMaterial.new()
    water_material.shader = WaterPoolShader
    _water_surface_node.material_override = water_material
    add_child(_water_surface_node)

    _ice_surface_node = MeshInstance3D.new()
    _ice_surface_node.name = "RegionalIceSurfaces"
    _ice_surface_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var ice_material := StandardMaterial3D.new()
    ice_material.albedo_color = Color(0.56, 0.82, 0.94, 0.86)
    ice_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    ice_material.roughness = 0.24
    ice_material.metallic = 0.04
    ice_material.emission_enabled = true
    ice_material.emission = Color(0.16, 0.42, 0.58)
    ice_material.emission_energy_multiplier = 0.22
    ice_material.cull_mode = BaseMaterial3D.CULL_DISABLED
    _ice_surface_node.material_override = ice_material
    add_child(_ice_surface_node)

    _waterway_surface_node = MeshInstance3D.new()
    _waterway_surface_node.name = "RegionalWaterwaySurfaces"
    _waterway_surface_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var waterway_material := ShaderMaterial.new()
    waterway_material.shader = WaterPoolShader
    _waterway_surface_node.material_override = waterway_material
    add_child(_waterway_surface_node)

func _refresh_regional_liquid_surfaces() -> void:
    if _water_surface_node == null or _ice_surface_node == null or _waterway_surface_node == null:
        return
    var region_simulation := get_node_or_null("/root/RegionSimulation")
    if region_simulation == null or not region_simulation.has_method("get_surface_liquid_regions"):
        _water_surface_node.mesh = null
        _ice_surface_node.mesh = null
        _waterway_surface_node.mesh = null
        _water_surface_patch_count = 0
        _ice_surface_patch_count = 0
        _last_liquid_surface_signature = ""
        _last_waterway_signature = ""
        _waterway_segment_count = 0
        return
    var regions: Array = region_simulation.call("get_surface_liquid_regions", 64)
    var signature_parts := PackedStringArray(["%d:%d:%.4f:%.2f" % [planet_seed, generation_version, elevation_scale, playable_extent]])
    for region_value in regions:
        if typeof(region_value) != TYPE_DICTIONARY:
            continue
        var region: Dictionary = region_value
        signature_parts.append("%s:%.1f:%.1f" % [String(region.get("region_key", "")), float(region.get("surface_liquid_mm", 0.0)), float(region.get("surface_ice_mm", 0.0))])
    var signature := "|".join(signature_parts)
    if signature != _last_liquid_surface_signature:
        _water_surface_node.mesh = _build_regional_liquid_mesh(regions, "surface_liquid_mm")
        _ice_surface_node.mesh = _build_regional_liquid_mesh(regions, "surface_ice_mm")
        _last_liquid_surface_signature = signature
    var waterways: Array = region_simulation.call("get_surface_waterway_edges", 64) if region_simulation.has_method("get_surface_waterway_edges") else []
    var waterway_signature_parts := PackedStringArray(["%d:%d:%.4f:%.2f" % [planet_seed, generation_version, elevation_scale, playable_extent]])
    for edge_value in waterways:
        if typeof(edge_value) != TYPE_DICTIONARY:
            continue
        var edge: Dictionary = edge_value
        waterway_signature_parts.append("%s>%s:%.1f:%.2f" % [String(edge.get("source_region", "")), String(edge.get("target_region", "")), float(edge.get("flow_mm", 0.0)), float(edge.get("world_half_extent", 0.0))])
    var waterway_signature := "|".join(waterway_signature_parts)
    if waterway_signature != _last_waterway_signature:
        _waterway_surface_node.mesh = _build_waterway_mesh(waterways)
        _last_waterway_signature = waterway_signature
    _liquid_surface_refresh_count += 1

## Build small, bounded pool/ice patches at the lowest sampled point in each
## wet region. This is a presentation approximation over regional stores, not
## a complete river/lake shoreline solver or a local fluid simulation.
func _build_regional_liquid_mesh(regions: Array, amount_key: String) -> ArrayMesh:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var indices := PackedInt32Array()
    var built_patch_count := 0
    for region_value in regions:
        if typeof(region_value) != TYPE_DICTIONARY:
            continue
        var region: Dictionary = region_value
        var amount := clampf(float(region.get(amount_key, 0.0)), 0.0, 500.0)
        if amount < 8.0:
            continue
        var center_value: Variant = region.get("center", Vector3.ZERO)
        if typeof(center_value) != TYPE_VECTOR3:
            continue
        var region_center: Vector3 = center_value
        var cell_width := clampf(float(region.get("cell_size", 7.2)), 1.0, 64.0)
        var lowest_position := Vector2(region_center.x, region_center.z)
        var lowest_height := INF
        for sample_z in range(3):
            for sample_x in range(3):
                var sample_x_position := region_center.x + (float(sample_x) - 1.0) * cell_width * 0.28
                var sample_z_position := region_center.z + (float(sample_z) - 1.0) * cell_width * 0.28
                var terrain_sample := _sample_world(sample_x_position, sample_z_position)
                var terrain_height := float(terrain_sample.get("elevation", 0.0)) * elevation_scale - 0.12
                if terrain_height < lowest_height:
                    lowest_height = terrain_height
                    lowest_position = Vector2(sample_x_position, sample_z_position)
        if not is_finite(lowest_height):
            continue
        var maximum_radius := clampf(sqrt(amount / 500.0) * cell_width * 0.38, 0.45, cell_width * 0.42)
        var depth := clampf(amount / 1000.0, 0.025, 0.5)
        var surface_height := lowest_height + depth + (0.012 if amount_key == "surface_ice_mm" else 0.018)
        var patch_vertices := PackedVector3Array()
        var patch_normals := PackedVector3Array()
        var valid_boundaries := 0
        patch_vertices.append(Vector3(lowest_position.x, surface_height, lowest_position.y))
        patch_normals.append(Vector3.UP)
        for segment in range(LIQUID_PATCH_SEGMENTS):
            var angle := TAU * float(segment) / float(LIQUID_PATCH_SEGMENTS)
            var boundary_radius := 0.0
            for shoreline_step in range(1, LIQUID_SHORELINE_STEPS + 1):
                var sample_distance := maximum_radius * float(shoreline_step) / float(LIQUID_SHORELINE_STEPS)
                var sample_x := lowest_position.x + cos(angle) * sample_distance
                var sample_z := lowest_position.y + sin(angle) * sample_distance
                var terrain_sample := _sample_world(sample_x, sample_z)
                var terrain_height := float(terrain_sample.get("elevation", 0.0)) * elevation_scale - 0.12
                if terrain_height <= surface_height + 0.004:
                    boundary_radius = sample_distance
                else:
                    break
            if boundary_radius >= 0.12:
                valid_boundaries += 1
            var x := lowest_position.x + cos(angle) * boundary_radius
            var z := lowest_position.y + sin(angle) * boundary_radius
            patch_vertices.append(Vector3(x, surface_height, z))
            patch_normals.append(Vector3.UP)
        if valid_boundaries < 4:
            continue
        built_patch_count += 1
        var base_index := vertices.size()
        vertices.append_array(patch_vertices)
        normals.append_array(patch_normals)
        for segment in range(LIQUID_PATCH_SEGMENTS):
            var current := base_index + 1 + segment
            var next := base_index + 1 + ((segment + 1) % LIQUID_PATCH_SEGMENTS)
            indices.append_array(PackedInt32Array([base_index, next, current]))
    if amount_key == "surface_liquid_mm":
        _water_surface_patch_count = built_patch_count
    elif amount_key == "surface_ice_mm":
        _ice_surface_patch_count = built_patch_count
    if vertices.is_empty():
        return null
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

## Render bounded ribbons along active regional drainage edges. Seam-crossing
## edges receive translated copies so the cyclic world remains visually joined.
func _build_waterway_mesh(edges: Array) -> ArrayMesh:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var indices := PackedInt32Array()
    var built_edges := 0
    for edge_value in edges:
        if typeof(edge_value) != TYPE_DICTIONARY:
            continue
        var edge: Dictionary = edge_value
        var from_value: Variant = edge.get("from", Vector3.ZERO)
        var to_value: Variant = edge.get("to", Vector3.ZERO)
        if typeof(from_value) != TYPE_VECTOR3 or typeof(to_value) != TYPE_VECTOR3:
            continue
        var from_position: Vector3 = from_value
        var to_position: Vector3 = to_value
        var start := Vector2(from_position.x, from_position.z)
        var delta := Vector2(to_position.x - from_position.x, to_position.z - from_position.z)
        var half_extent := maxf(float(edge.get("world_half_extent", 0.0)), 0.0)
        var span := half_extent * 2.0
        if half_extent > 0.0:
            if absf(delta.x) > half_extent:
                delta.x -= signf(delta.x) * span
            if absf(delta.y) > half_extent:
                delta.y -= signf(delta.y) * span
        var finish := start + delta
        var distance := delta.length()
        if distance < 0.1:
            continue
        var flow := clampf(float(edge.get("flow_mm", 0.0)), 24.0, 500.0)
        var ribbon_width := clampf(sqrt(flow / 500.0) * 0.36, 0.08, 0.42)
        var water_depth := clampf(flow / 1000.0, 0.02, 0.16)
        var direction := delta / distance
        var perpendicular := Vector2(-direction.y, direction.x)
        var x_offsets := [0.0]
        var z_offsets := [0.0]
        if half_extent > 0.0:
            if maxf(start.x, finish.x) > half_extent:
                x_offsets.append(-span)
            elif minf(start.x, finish.x) < -half_extent:
                x_offsets.append(span)
            if maxf(start.y, finish.y) > half_extent:
                z_offsets.append(-span)
            elif minf(start.y, finish.y) < -half_extent:
                z_offsets.append(span)
        for offset_x in x_offsets:
            for offset_z in z_offsets:
                var base_index := vertices.size()
                for step_index in range(WATERWAY_RIBBON_STEPS + 1):
                    var progress := float(step_index) / float(WATERWAY_RIBBON_STEPS)
                    var center := start.lerp(finish, progress) + Vector2(float(offset_x), float(offset_z))
                    for side in [-1.0, 1.0]:
                        var edge_position: Vector2 = center + perpendicular * ribbon_width * float(side)
                        var terrain_sample := _sample_world(edge_position.x, edge_position.y)
                        var terrain_height := float(terrain_sample.get("elevation", 0.0)) * elevation_scale - 0.12
                        vertices.append(Vector3(edge_position.x, terrain_height + water_depth + 0.02, edge_position.y))
                        normals.append(Vector3.UP)
                for step_index in range(WATERWAY_RIBBON_STEPS):
                    var left_start := base_index + step_index * 2
                    var right_start := left_start + 1
                    var left_end := left_start + 2
                    var right_end := left_start + 3
                    indices.append_array(PackedInt32Array([left_start, left_end, right_start, left_end, right_end, right_start]))
        built_edges += 1
    _waterway_segment_count = built_edges
    if vertices.is_empty():
        return null
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

func _create_collision_proxy() -> void:
    if not collision_enabled:
        return
    _collision_proxy = Node3D.new()
    _collision_proxy.name = "CollisionRing"
    var body := StaticBody3D.new()
    body.name = "TerrainCollision"
    for ring_index in RINGS.size():
        var collision_shape := CollisionShape3D.new()
        collision_shape.name = "CollisionShape_%d" % ring_index
        body.add_child(collision_shape)
        _collision_shapes.append(collision_shape)
    _collision_proxy.add_child(body)
    add_child(_collision_proxy)
    _collision_proxy.position = Vector3.ZERO

## Collision follows the same sampled inner-ring triangles as the visible surface.
## The mesh vertices are already in world-local coordinates, so the static body
## remains at the clipmap origin rather than translating the geometry twice.
func _update_collision_shape(ring_index: int, mesh: Mesh) -> void:
    if ring_index < 0 or ring_index >= _collision_shapes.size():
        return
    var collision_shape := _collision_shapes[ring_index]
    if not is_instance_valid(collision_shape):
        return
    if not collision_enabled or not bool(RINGS[ring_index].get("collision", true)):
        collision_shape.shape = null
        return
    if mesh == null or mesh.get_surface_count() <= 0:
        collision_shape.shape = null
        return
    var trimesh_shape := mesh.create_trimesh_shape()
    if trimesh_shape == null:
        collision_shape.shape = null
        return
    collision_shape.shape = trimesh_shape
    collision_shape.position = Vector3.ZERO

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
            # Godot 4 treats clockwise triangles as front-facing. The X/Z
            # grid is viewed with -Z upward, so this order keeps the terrain's
            # top faces visible with back-face culling enabled.
            indices.append_array(PackedInt32Array([a, b, c, b, d, c]))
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
    if surface_provider == null:
        surface_provider = SeedriftPlanetarySurfaceProvider.new(planet_seed, generation_version, playable_extent)
    elif not is_equal_approx(surface_provider.playable_extent, playable_extent):
        surface_provider.set_playable_extent(playable_extent)
    return surface_provider.sample_world_xz(x, z)

func _is_finite_vector(value: Vector3) -> bool:
    return is_finite(value.x) and is_finite(value.y) and is_finite(value.z)

func _wrap_surface_coordinate(value: float) -> float:
    var span := playable_extent * 2.0
    return fposmod(value + playable_extent, span) - playable_extent

## Returns the sampled clipmap surface height in this node's local X/Z space.
## Collision meshes are generated from the same sampled ring geometry.
func get_visual_surface_height_at(x: float, z: float) -> float:
    var sample := _sample_world(x, z)
    return float(sample["elevation"]) * elevation_scale - 0.12

## Update the deterministic source and rebuild local rings from the new seed.
## Deferred rebuilding lets save restoration finish placing the player first.
func set_planet_seed(value: int, world_generation_version: int = SeedriftPlanetSampler.CURRENT_GENERATION_VERSION) -> void:
    var next_version := clampi(world_generation_version, 1, SeedriftPlanetSampler.CURRENT_GENERATION_VERSION)
    if planet_seed == value and generation_version == next_version and surface_provider != null:
        return
    planet_seed = value
    generation_version = next_version
    if surface_provider == null:
        surface_provider = SeedriftPlanetarySurfaceProvider.new(planet_seed, generation_version, playable_extent)
    else:
        surface_provider.set_generation(planet_seed, generation_version)
    var player := get_tree().get_first_node_in_group("player") as Node3D
    if player != null:
        call_deferred("_rebuild", player.global_position)
    else:
        _follow_initialized = false

func get_ring_count() -> int:
    return _ring_nodes.size()

func get_collision_ring() -> Node3D:
    if _collision_proxy == null:
        return null
    return _collision_proxy

func get_streaming_metrics() -> Dictionary:
    return {
        "rebuild_count": _rebuild_count,
        "ring_build_count": _ring_build_count,
        "queued_ring_free_count": _queued_ring_free_count,
        "rebuild_pending": _rebuild_pending,
        "rebuild_ring_index": _rebuild_ring_index,
        "total_ring_build_ms": _total_ring_build_ms,
        "max_ring_build_ms": _max_ring_build_ms,
        "last_ring_build_ms": _last_ring_build_ms,
        "liquid_surface_refresh_count": _liquid_surface_refresh_count,
        "water_surface_patch_count": _water_surface_patch_count,
        "ice_surface_patch_count": _ice_surface_patch_count,
        "waterway_segment_count": _waterway_segment_count,
        "collision_coverage_radius": float(RINGS[RINGS.size() - 1]["outer"]),
    }
