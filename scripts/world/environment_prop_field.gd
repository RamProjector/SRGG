class_name SeedriftEnvironmentPropField
extends Node3D
## Reusable 3D environment dressing: rocks, crystals, reeds, and relay obelisks.
## These are real MeshInstance3D assets with materials and collision bodies, not backdrop images.

@export var prop_seed: int = 731947
@export var prop_count: int = 28
@export var area_radius: float = 22.0
@export var ground_y: float = 0.0
@export var collision_for_large_props := true

const ROCK_COLOR := Color(0.075, 0.13, 0.16, 1.0)
const ROCK_EDGE := Color(0.12, 0.32, 0.34, 1.0)
const CRYSTAL_COLOR := Color(0.05, 0.68, 0.78, 1.0)
const CRYSTAL_GLOW := Color(0.02, 0.55, 0.9, 1.0)
const REED_COLOR := Color(0.08, 0.46, 0.42, 1.0)
const REED_GLOW := Color(0.18, 0.95, 0.76, 1.0)
const RELAY_COLOR := Color(0.12, 0.16, 0.19, 1.0)
const RELAY_GLOW := Color(1.0, 0.34, 0.08, 1.0)

var _rng := RandomNumberGenerator.new()
var _created_props: Array[Node3D] = []
var _rock_mesh: ArrayMesh
var _crystal_mesh: ArrayMesh
var _reed_mesh: ArrayMesh
var _relay_mesh: ArrayMesh
var _rock_material: StandardMaterial3D
var _crystal_material: StandardMaterial3D
var _reed_material: StandardMaterial3D
var _relay_material: StandardMaterial3D

func _ready() -> void:
    _rng.seed = prop_seed
    _build_resources()
    _populate_field()

func _build_resources() -> void:
    _rock_mesh = _make_rock_mesh()
    _crystal_mesh = _make_crystal_mesh()
    _reed_mesh = _make_reed_mesh()
    _relay_mesh = _make_relay_mesh()
    _rock_material = _make_material(ROCK_COLOR, ROCK_EDGE, 0.9, 0.15)
    _crystal_material = _make_material(CRYSTAL_COLOR, CRYSTAL_GLOW, 0.35, 2.4)
    _reed_material = _make_material(REED_COLOR, REED_GLOW, 0.6, 1.0)
    _relay_material = _make_material(RELAY_COLOR, RELAY_GLOW, 0.5, 1.8)

func _populate_field() -> void:
    for child in _created_props:
        if is_instance_valid(child):
            child.free()
    _created_props.clear()
    for index in range(prop_count):
        var angle := _rng.randf_range(0.0, TAU)
        var distance := _rng.randf_range(5.0, area_radius)
        var position := Vector3(cos(angle) * distance, ground_y, sin(angle) * distance)
        var kind := index % 4
        var prop: Node3D
        if kind == 0:
            prop = _create_rock(position)
        elif kind == 1:
            prop = _create_crystals(position)
        elif kind == 2:
            prop = _create_reeds(position)
        else:
            prop = _create_relay(position)
        _created_props.append(prop)
        add_child(prop)

func _create_rock(position: Vector3) -> Node3D:
    var body := StaticBody3D.new()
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
    var body := StaticBody3D.new()
    body.name = "RelayObelisk_%d" % _created_props.size()
    body.position = position
    body.scale = Vector3(0.85, 1.5, 0.85)
    var mesh := MeshInstance3D.new()
    mesh.mesh = _relay_mesh
    mesh.material_override = _relay_material
    body.add_child(mesh)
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

func _mesh_resource(mesh: PrimitiveMesh) -> ArrayMesh:
    var array_mesh := ArrayMesh.new()
    array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh.get_mesh_arrays())
    return array_mesh

func get_created_prop_count() -> int:
    return _created_props.size()
