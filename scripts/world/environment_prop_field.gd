class_name SeedriftEnvironmentPropField
extends Node3D
## Reusable 3D environment dressing: rocks, crystals, reeds, relay obelisks,
## giant fungi, root arches, luminous pools, floating spore motes, and the
## survey-camp story props (crates, tripod, vial, equipment plate).
##
## These are real MeshInstance3D assets with materials and collision bodies, not backdrop images.
##
## Placement is AUTHORED, not random. The field reads a hand-authored
## hub-and-spoke layout (data/levels/bloomfields_layout.json via
## SeedriftLevelLayout) so the level has a legible critical path, framed
## encounters, and environmental-story clusters. Set `use_authored_layout`
## to false to fall back to the legacy random scatter.

@export var prop_seed: int = 731947
@export var prop_count: int = 40
@export var area_radius: float = 22.0
@export var ground_y: float = 0.0
@export var collision_for_large_props := true
@export var protected_spawn_radius: float = 3.0
@export var protected_spawn_position := Vector3(0.0, 0.0, 6.0)
## When true, props are placed from the authored level layout instead of a random scatter.
@export var use_authored_layout := true
@export var layout_path: String = "res://data/levels/bloomfields_layout.json"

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
const CRATE_COLOR := Color(0.22, 0.24, 0.26, 1.0)
const CRATE_EDGE := Color(0.9, 0.55, 0.12, 1.0)
const PLATE_COLOR := Color(0.14, 0.17, 0.2, 1.0)
const PLATE_EDGE := Color(0.1, 0.5, 0.55, 1.0)
const VIAL_GLOW := Color(0.35, 0.95, 0.85, 1.0)

var _rng := RandomNumberGenerator.new()
var _created_props: Array[Node3D] = []
var _layout: SeedriftLevelLayout
var _rock_mesh: ArrayMesh
var _crystal_mesh: ArrayMesh
var _reed_mesh: ArrayMesh
var _relay_mesh: ArrayMesh
var _fungus_stalk_mesh: ArrayMesh
var _fungus_cap_mesh: ArrayMesh
var _root_mesh: ArrayMesh
var _pool_mesh: ArrayMesh
var _spore_mesh: ArrayMesh
var _crate_mesh: ArrayMesh
var _tripod_mesh: ArrayMesh
var _vial_mesh: ArrayMesh
var _plate_mesh: ArrayMesh
var _rock_material: StandardMaterial3D
var _crystal_material: StandardMaterial3D
var _reed_material: StandardMaterial3D
var _relay_material: StandardMaterial3D
var _fungus_material: StandardMaterial3D
var _root_material: StandardMaterial3D
var _pool_material: StandardMaterial3D
var _crate_material: StandardMaterial3D
var _plate_material: StandardMaterial3D
var _vial_material: StandardMaterial3D

func _ready() -> void:
    _rng.seed = prop_seed
    _build_resources()
    if use_authored_layout:
        _populate_from_layout()
    else:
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
    _crate_mesh = _make_crate_mesh()
    _tripod_mesh = _make_tripod_mesh()
    _vial_mesh = _make_vial_mesh()
    _plate_mesh = _make_plate_mesh()
    _rock_material = _make_material(ROCK_COLOR, ROCK_EDGE, 0.9, 0.15)
    _crystal_material = _make_material(CRYSTAL_COLOR, CRYSTAL_GLOW, 0.35, 2.4)
    _reed_material = _make_material(REED_COLOR, REED_GLOW, 0.6, 1.0)
    _relay_material = _make_material(RELAY_COLOR, RELAY_GLOW, 0.5, 1.8)
    _fungus_material = _make_material(FUNGUS_COLOR, FUNGUS_GLOW, 0.42, 2.0)
    _root_material = _make_material(ROOT_COLOR, ROOT_GLOW, 0.8, 0.55)
    _pool_material = _make_material(POOL_COLOR, POOL_GLOW, 0.18, 1.5)
    _pool_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _crate_material = _make_material(CRATE_COLOR, CRATE_EDGE, 0.7, 0.35)
    _plate_material = _make_material(PLATE_COLOR, PLATE_EDGE, 0.55, 0.4)
    _vial_material = _make_material(Color(0.1, 0.3, 0.3, 0.85), VIAL_GLOW, 0.2, 2.2)
    _vial_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

## Authored placement: read the level layout and build each prop at its
## hand-placed position, rotation, and scale. This is the level-design path.
func _populate_from_layout() -> void:
    _clear_props()
    _layout = SeedriftLevelLayout.load_default()
    var props: Array = _layout.get_props()
    for index in range(props.size()):
        var spec: Dictionary = props[index] as Dictionary
        var kind := String(spec.get("kind", "rock"))
        var position := _to_vector3(spec.get("position", [0.0, ground_y, 0.0]))
        position.y = ground_y
        var rotation_degrees := float(spec.get("rotation_degrees", 0.0))
        var scale := float(spec.get("scale", 1.0))
        # Deterministic per-prop variation so the authored layout still looks organic.
        _rng.seed = prop_seed + index * 7919
        var prop := _build_prop(kind, position, index)
        if prop == null:
            continue
        prop.rotation_degrees.y += rotation_degrees
        prop.scale *= Vector3.ONE * scale
        _created_props.append(prop)
        add_child(prop)

## Legacy random scatter, retained as a fallback when authored layout is disabled.
func _populate_field() -> void:
    _clear_props()
    for index in range(prop_count):
        var position := _next_clear_position()
        var kind := index % 8
        var prop: Node3D
        if kind == 0:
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

func _clear_props() -> void:
    for child in _created_props:
        if is_instance_valid(child):
            child.free()
    _created_props.clear()

func _build_prop(kind: String, position: Vector3, index: int) -> Node3D:
    match kind:
        "rock":
            return _create_rock(position)
        "crystals":
            return _create_crystals(position)
        "reeds":
            return _create_reeds(position)
        "relay":
            return _create_relay(position)
        "giant_fungus":
            return _create_giant_fungus(position)
        "root_arch":
            return _create_root_arch(position)
        "luminous_pool":
            return _create_luminous_pool(position)
        "spore_motes":
            return _create_spore_motes(position)
        "crate":
            return _create_crate(position, index)
        "tripod":
            return _create_tripod(position)
        "vial":
            return _create_vial(position)
        "equipment_plate":
            return _create_equipment_plate(position)
        _:
            push_warning("SeedriftEnvironmentPropField: unknown prop kind '%s'" % kind)
            return null

func _next_clear_position() -> Vector3:
    var candidate := Vector3.ZERO
    for _attempt in range(24):
        var angle := _rng.randf_range(0.0, TAU)
        var distance := _rng.randf_range(5.0, area_radius)
        candidate = Vector3(cos(angle) * distance, ground_y, sin(angle) * distance)
        if candidate.distance_to(Vector3(protected_spawn_position.x, ground_y, protected_spawn_position.z)) >= protected_spawn_radius:
            return candidate
    return Vector3(area_radius, ground_y, area_radius)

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

func _create_giant_fungus(position: Vector3) -> Node3D:
    var root := StaticBody3D.new()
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
    var root := StaticBody3D.new()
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

## --- Survey-camp story props (environmental storytelling) ---

func _create_crate(position: Vector3, index: int) -> Node3D:
    ## A supply crate from the abandoned survey camp. Slight tilt reads as "dropped".
    var body := StaticBody3D.new()
    body.name = "SurveyCrate_%d" % index
    body.position = position
    body.rotation_degrees = Vector3(_rng.randf_range(-4.0, 4.0), _rng.randf_range(0.0, 360.0), _rng.randf_range(-6.0, 6.0))
    var mesh := MeshInstance3D.new()
    mesh.mesh = _crate_mesh
    mesh.material_override = _crate_material
    mesh.position.y = 0.3
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(0.7, 0.6, 0.7)
    collision.shape = shape
    collision.position.y = 0.3
    body.add_child(collision)
    return body

func _create_tripod(position: Vector3) -> Node3D:
    ## A fallen survey tripod: three legs splayed, the head resting on the ground.
    var root := Node3D.new()
    root.name = "SurveyTripod_%d" % _created_props.size()
    root.position = position
    root.rotation_degrees = Vector3(72.0, _rng.randf_range(0.0, 360.0), 0.0)
    for leg_index in range(3):
        var leg := MeshInstance3D.new()
        leg.mesh = _tripod_mesh
        leg.material_override = _crate_material
        leg.rotation_degrees = Vector3(0.0, float(leg_index) * 120.0, 18.0)
        leg.position = Vector3(0.0, 0.0, 0.0)
        root.add_child(leg)
    return root

func _create_vial(position: Vector3) -> Node3D:
    ## A dropped sample vial, still faintly glowing. The smallest story prop.
    var root := Node3D.new()
    root.name = "SampleVial_%d" % _created_props.size()
    root.position = position
    root.rotation_degrees = Vector3(88.0, _rng.randf_range(0.0, 360.0), 0.0)
    var vial := MeshInstance3D.new()
    vial.mesh = _vial_mesh
    vial.material_override = _vial_material
    vial.position.y = 0.12
    root.add_child(vial)
    var glow := OmniLight3D.new()
    glow.light_color = VIAL_GLOW
    glow.light_energy = 0.35
    glow.omni_range = 1.4
    glow.position.y = 0.15
    root.add_child(glow)
    return root

func _create_equipment_plate(position: Vector3) -> Node3D:
    ## A half-buried equipment plate the basin reeds grow through.
    var root := Node3D.new()
    root.name = "EquipmentPlate_%d" % _created_props.size()
    root.position = position
    root.rotation_degrees = Vector3(_rng.randf_range(-3.0, 3.0), _rng.randf_range(0.0, 360.0), _rng.randf_range(-3.0, 3.0))
    var plate := MeshInstance3D.new()
    plate.mesh = _plate_mesh
    plate.material_override = _plate_material
    plate.position.y = 0.06
    root.add_child(plate)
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

func _make_crate_mesh() -> ArrayMesh:
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.7, 0.6, 0.7)
    return _mesh_resource(mesh)

func _make_tripod_mesh() -> ArrayMesh:
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.03
    mesh.bottom_radius = 0.05
    mesh.height = 1.1
    mesh.radial_segments = 6
    return _mesh_resource(mesh)

func _make_vial_mesh() -> ArrayMesh:
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.05
    mesh.bottom_radius = 0.07
    mesh.height = 0.24
    mesh.radial_segments = 8
    return _mesh_resource(mesh)

func _make_plate_mesh() -> ArrayMesh:
    var mesh := BoxMesh.new()
    mesh.size = Vector3(1.6, 0.12, 1.1)
    return _mesh_resource(mesh)

func _mesh_resource(mesh: PrimitiveMesh) -> ArrayMesh:
    var array_mesh := ArrayMesh.new()
    array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh.get_mesh_arrays())
    return array_mesh

func _to_vector3(value: Variant) -> Vector3:
    if value is Array and (value as Array).size() >= 3:
        var arr := value as Array
        return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
    return Vector3.ZERO

func get_created_prop_count() -> int:
    return _created_props.size()

## Expose the loaded layout so tests and tooling can validate it.
func get_layout() -> SeedriftLevelLayout:
    return _layout

func get_layout_report() -> Dictionary:
    if _layout == null:
        return {"ok": false, "errors": ["No layout loaded."], "warnings": []}
    return _layout.validate()
