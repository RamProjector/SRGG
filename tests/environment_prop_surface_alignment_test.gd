extends SceneTree
## Verifies that generated environment props and biome patches follow the
## visible local clipmap surface rather than a fixed world-space ground Y.
## Run: godot --headless --path . --script res://tests/environment_prop_surface_alignment_test.gd

const MAIN_SCENE := "res://scenes/main/main.tscn"
const SURFACE_TOLERANCE := 0.002
const CLIMATE_PATCH_SUBDIVISIONS := 8
const CLIMATE_PATCH_LIFT := 0.015
const PROP_PREFIXES := [
    "Rock_",
    "TideglassCluster_",
    "VeilReed_",
    "RelayObelisk_",
    "GiantFungus_",
    "RootArch_",
    "LuminousPool_",
    "SporeMotes_",
]

var _checks := 0
var _failures := 0
var _shared_ground_cover_mesh: Mesh
var _shared_ground_cover_material: Material


func _initialize() -> void:
    call_deferred("_run_suite")


func _run_suite() -> void:
    var packed_scene := load(MAIN_SCENE) as PackedScene
    _check(packed_scene != null, "main_scene_loads", "Main scene could not be loaded")
    if packed_scene == null:
        _finish_suite()
        return

    var main: Node = packed_scene.instantiate()
    root.add_child(main)
    await process_frame
    await process_frame

    var clipmap := main.get_node_or_null("PlayableTerrain") as SeedriftPlanetaryClipmap
    var field := main.get_node_or_null("EnvironmentProps") as SeedriftEnvironmentPropField
    _check(clipmap != null, "clipmap_available", "Playable clipmap was not available")
    _check(field != null, "environment_field_available", "Environment prop field was not available")
    if clipmap == null or field == null:
        main.queue_free()
        await process_frame
        _finish_suite()
        return

    _test_clipmap_vertex_color_material(clipmap)
    _test_clipmap_initial_focus(clipmap, main)
    _test_clipmap_wrap_edges(clipmap)
    await _test_ground_y_fallback()

    var prop_count := 0
    var corridor_count := 0
    for child in field.get_children():
        var node := child as Node3D
        if node == null:
            continue
        if _is_prop_name(node.name):
            prop_count += 1
            var hover_offset := 0.8 if node.name.begins_with("SporeMotes_") else 0.0
            _check_surface_height(
                clipmap,
                node.position.x,
                node.position.z,
                node.position.y,
                hover_offset,
                "field_" + node.name
            )
        elif node.name.begins_with("BiomeCorridor_"):
            corridor_count += 1
            _test_corridor_surface(node, clipmap)

    _check(prop_count == field.get_created_prop_count(), "all_field_props_checked", "Checked %d of %d generated props" % [prop_count, field.get_created_prop_count()])
    _check(corridor_count == 12, "all_biome_corridors_present", "Expected 12 biome corridors, found %d" % corridor_count)
    main.queue_free()
    await process_frame
    _finish_suite()


func _test_clipmap_vertex_color_material(clipmap: SeedriftPlanetaryClipmap) -> void:
    var ring := clipmap.get_node_or_null("ClipmapRing_0_8") as MeshInstance3D
    _check(ring != null, "clipmap_vertex_color_ring", "Inner visual terrain ring was not created")
    if ring == null:
        return

    var material := ring.material_override as StandardMaterial3D
    _check(
        material != null and material.vertex_color_use_as_albedo,
        "clipmap_vertex_color_enabled",
        "Terrain material must use its sampler-generated vertex colors"
    )
    if material != null:
        _check(
            material.albedo_color.is_equal_approx(Color.WHITE),
            "clipmap_vertex_color_no_double_tint",
            "Biome albedo must be white so vertex colors are not multiplied by a second biome tint"
        )

    var mesh := ring.mesh as ArrayMesh
    _check(mesh != null and mesh.get_surface_count() > 0, "clipmap_vertex_color_mesh", "Inner terrain ring has no mesh surface")
    if mesh != null and mesh.get_surface_count() > 0:
        var arrays: Array = mesh.surface_get_arrays(0)
        var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
        _check(colors.size() > 0, "clipmap_vertex_color_data", "Inner terrain ring has no generated biome vertex colors")

        var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
        var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
        _check(indices.size() >= 3, "clipmap_front_face_indices", "Inner terrain ring has no triangle indices")
        if indices.size() >= 3:
            var a: Vector3 = vertices[indices[0]]
            var b: Vector3 = vertices[indices[1]]
            var c: Vector3 = vertices[indices[2]]
            # Project onto screen coordinates as viewed from +Y (screen up = -Z).
            # A negative signed area is clockwise, which Godot uses for front faces.
            var ab := Vector2(b.x - a.x, -(b.z - a.z))
            var ac := Vector2(c.x - a.x, -(c.z - a.z))
            _check(
                ab.cross(ac) < 0.0,
                "clipmap_clockwise_front_faces",
                "Top-facing clipmap triangles must use clockwise winding for Godot back-face culling"
            )


func _test_clipmap_initial_focus(clipmap: SeedriftPlanetaryClipmap, main: Node) -> void:
    var player := main.get_node_or_null("Player") as Node3D
    var ring := clipmap.get_node_or_null("ClipmapRing_0_8") as MeshInstance3D
    _check(player != null, "clipmap_initial_player", "Player was not available during clipmap initialization")
    _check(ring != null and ring.mesh != null, "clipmap_initial_ring", "Initial inner terrain ring was not created")
    if player == null or ring == null or ring.mesh == null:
        return

    var bounds := ring.mesh.get_aabb()
    var mesh_center := bounds.position + bounds.size * 0.5
    var expected_focus := Vector2(
        floor(player.global_position.x / clipmap.cell_size) * clipmap.cell_size,
        floor(player.global_position.z / clipmap.cell_size) * clipmap.cell_size
    )
    var actual_focus := Vector2(mesh_center.x, mesh_center.z)
    _check(
        actual_focus.distance_to(expected_focus) < 0.01,
        "clipmap_initial_focus_matches_player",
        "Visual ring center %s did not match player focus cell %s" % [actual_focus, expected_focus]
    )


func _test_clipmap_wrap_edges(clipmap: SeedriftPlanetaryClipmap) -> void:
    var extent := clipmap.playable_extent
    var east_height := clipmap.get_visual_surface_height_at(extent + 0.25, 0.0)
    var west_height := clipmap.get_visual_surface_height_at(-extent + 0.25, 0.0)
    var north_height := clipmap.get_visual_surface_height_at(0.0, extent + 0.25)
    var south_height := clipmap.get_visual_surface_height_at(0.0, -extent + 0.25)
    _check(
        abs(east_height - west_height) <= SURFACE_TOLERANCE,
        "clipmap_x_wrap_height_continuity",
        "Wrapped east/west samples differ: %.5f vs %.5f" % [east_height, west_height]
    )
    _check(
        abs(north_height - south_height) <= SURFACE_TOLERANCE,
        "clipmap_z_wrap_height_continuity",
        "Wrapped north/south samples differ: %.5f vs %.5f" % [north_height, south_height]
    )


func _test_ground_y_fallback() -> void:
    var fallback_parent := Node3D.new()
    root.add_child(fallback_parent)

    var fallback_field := SeedriftEnvironmentPropField.new()
    fallback_field.prop_count = 0
    fallback_field.area_radius = 10.0
    fallback_field.ground_y = 2.5
    fallback_parent.add_child(fallback_field)
    await process_frame

    var fallback_height := float(fallback_field.call("_surface_height_at", 1.0, -2.0))
    _check(
        abs(fallback_height - 2.5) <= SURFACE_TOLERANCE,
        "environment_ground_y_fallback",
        "Without a playable clipmap, expected ground_y 2.5 but found %.4f" % fallback_height
    )

    var fallback_corridor := fallback_field.get_node_or_null("BiomeCorridor_bloomfields") as Node3D
    _check(fallback_corridor != null, "environment_fallback_corridor", "Fallback environment field did not create its biome corridor")
    if fallback_corridor != null:
        _check(
            abs(fallback_corridor.position.y - 2.5) <= SURFACE_TOLERANCE,
            "environment_fallback_corridor_height",
            "Fallback corridor did not retain configured ground_y"
        )

    fallback_parent.queue_free()
    await process_frame


func _test_corridor_surface(zone: Node3D, clipmap: SeedriftPlanetaryClipmap) -> void:
    var center := zone.position
    _test_ground_cover(zone, clipmap)
    var center_height := clipmap.get_visual_surface_height_at(center.x, center.z)
    _check(
        abs(center.y - center_height) <= SURFACE_TOLERANCE,
        "corridor_center_" + zone.name,
        "Corridor center Y %.4f did not match sampled surface %.4f" % [center.y, center_height]
    )

    for child in zone.get_children():
        var prop := child as Node3D
        if prop == null or not _is_prop_name(prop.name):
            continue
        var hover_offset := 0.8 if prop.name.begins_with("SporeMotes_") else 0.0
        var world_x := center.x + prop.position.x
        var world_z := center.z + prop.position.z
        var world_y := center.y + prop.position.y
        _check_surface_height(clipmap, world_x, world_z, world_y, hover_offset, zone.name + "_" + prop.name)

    var patch := zone.get_node_or_null("ClimatePatch") as MeshInstance3D
    _check(patch != null and patch.mesh is ArrayMesh, "corridor_patch_mesh_" + zone.name, "Climate patch is not a sampled ArrayMesh")
    if patch == null or not (patch.mesh is ArrayMesh):
        return

    var patch_mesh := patch.mesh as ArrayMesh
    _check(patch_mesh.get_surface_count() == 1, "corridor_patch_surface_" + zone.name, "Climate patch should have exactly one surface")
    if patch_mesh.get_surface_count() != 1:
        return

    var surface_arrays: Array = patch_mesh.surface_get_arrays(0)
    var vertices: PackedVector3Array = surface_arrays[Mesh.ARRAY_VERTEX]
    var indices: PackedInt32Array = surface_arrays[Mesh.ARRAY_INDEX]
    var expected_vertex_count := (CLIMATE_PATCH_SUBDIVISIONS + 1) * (CLIMATE_PATCH_SUBDIVISIONS + 1)
    var expected_index_count := CLIMATE_PATCH_SUBDIVISIONS * CLIMATE_PATCH_SUBDIVISIONS * 6
    _check(vertices.size() == expected_vertex_count, "corridor_patch_vertices_" + zone.name, "Expected %d vertices, found %d" % [expected_vertex_count, vertices.size()])
    _check(indices.size() == expected_index_count, "corridor_patch_indices_" + zone.name, "Expected %d indices, found %d" % [expected_index_count, indices.size()])

    for vertex_index in range(vertices.size()):
        var vertex := vertices[vertex_index]
        var sampled_local_height := clipmap.get_visual_surface_height_at(center.x + vertex.x, center.z + vertex.z) - center.y
        var actual_local_height := patch.position.y + vertex.y
        _check(
            abs(actual_local_height - sampled_local_height - CLIMATE_PATCH_LIFT) <= SURFACE_TOLERANCE,
            "corridor_patch_vertex_%s_%d" % [zone.name, vertex_index],
            "Patch vertex did not follow sampled terrain"
        )


func _test_ground_cover(zone: Node3D, clipmap: SeedriftPlanetaryClipmap) -> void:
    var cover := zone.get_node_or_null("GroundCover") as MultiMeshInstance3D
    _check(cover != null, "ground_cover_present_" + zone.name, "Biome corridor has no instanced ground cover")
    if cover == null:
        return

    var multimesh := cover.multimesh
    _check(multimesh != null, "ground_cover_multimesh_" + zone.name, "Ground cover has no MultiMesh resource")
    if multimesh == null:
        return

    if _shared_ground_cover_mesh == null:
        _shared_ground_cover_mesh = multimesh.mesh
    else:
        _check(
            multimesh.mesh == _shared_ground_cover_mesh,
            "ground_cover_mesh_shared_" + zone.name,
            "Biome zones must reuse the shared blade mesh resource"
        )
    if _shared_ground_cover_material == null:
        _shared_ground_cover_material = cover.material_override
    else:
        _check(
            cover.material_override == _shared_ground_cover_material,
            "ground_cover_material_shared_" + zone.name,
            "Biome zones must reuse the shared wind material resource"
        )
    _check(multimesh.mesh != null, "ground_cover_blade_mesh_" + zone.name, "Ground cover blade mesh is missing")
    if multimesh.mesh != null:
        _check(
            multimesh.mesh.get_surface_count() == 1,
            "ground_cover_blade_surface_" + zone.name,
            "Crossed grass blades should use one shared mesh surface"
        )

    _check(
        multimesh.instance_count == GROUND_COVER_INSTANCE_COUNT,
        "ground_cover_instance_count_" + zone.name,
        "Expected %d instances, found %d" % [GROUND_COVER_INSTANCE_COUNT, multimesh.instance_count]
    )
    _check(multimesh.use_colors, "ground_cover_color_variation_" + zone.name, "Ground cover must use per-instance biome colors")
    _check(not multimesh.use_custom_data, "ground_cover_compact_instance_data_" + zone.name, "Wind variation should be derived from instance IDs without allocating custom data")

    var material := cover.material_override as ShaderMaterial
    _check(material != null and material.shader != null, "ground_cover_shader_" + zone.name, "Ground cover shader is missing")
    if material != null and material.shader != null:
        _check(
            material.shader.code.contains("INSTANCE_ID") and material.shader.code.contains("TIME"),
            "ground_cover_wind_animation_" + zone.name,
            "Ground cover shader must derive per-instance phase from INSTANCE_ID and use engine time"
        )

    for instance_index in range(multimesh.instance_count):
        var instance_transform := multimesh.get_instance_transform(instance_index)
        var local_position := instance_transform.origin
        _check(
            abs(local_position.x) <= GROUND_COVER_HALF_EXTENT.x
            and abs(local_position.z) <= GROUND_COVER_HALF_EXTENT.y,
            "ground_cover_bounds_%s_%d" % [zone.name, instance_index],
            "Ground cover instance lies outside its biome patch"
        )
        var sampled_height := clipmap.get_visual_surface_height_at(
            zone.position.x + local_position.x,
            zone.position.z + local_position.z
        )
        _check(
            abs(zone.position.y + local_position.y - sampled_height) <= SURFACE_TOLERANCE,
            "ground_cover_surface_%s_%d" % [zone.name, instance_index],
            "Ground cover instance is not grounded on the sampled clipmap surface"
        )


const GROUND_COVER_INSTANCE_COUNT := 144
const GROUND_COVER_HALF_EXTENT := Vector2(2.55, 2.75)


func _check_surface_height(
    clipmap: SeedriftPlanetaryClipmap,
    x: float,
    z: float,
    actual_y: float,
    hover_offset: float,
    label: String
) -> void:
    var expected_y := clipmap.get_visual_surface_height_at(x, z) + hover_offset
    _check(
        abs(actual_y - expected_y) <= SURFACE_TOLERANCE,
        "surface_alignment_" + label,
        "Expected Y %.4f, found %.4f" % [expected_y, actual_y]
    )


func _is_prop_name(node_name: String) -> bool:
    for prefix in PROP_PREFIXES:
        if node_name.begins_with(prefix):
            return true
    return false


func _check(condition: bool, name: String, detail: String) -> void:
    _checks += 1
    if condition:
        return
    _failures += 1
    push_error("FAIL: %s — %s" % [name, detail])


func _finish_suite() -> void:
    if _failures == 0:
        print("TERRAIN_PROP_SURFACE_ALIGNMENT_TESTS: PASS (%d checks)" % _checks)
        quit(0)
        return
    push_error("TERRAIN_PROP_SURFACE_ALIGNMENT_TESTS: FAIL (%d/%d checks failed)" % [_failures, _checks])
    quit(1)
