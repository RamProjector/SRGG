class_name SeedriftGrazerVisual
extends Node3D
## Assembled low-poly Bloomfields grazer visual with emissive crystal antlers.

var _time := 0.0
var _simulation_interval := 0.0
var _simulation_accumulator := 0.0

func set_simulation_interval(value: float) -> void:
    if not is_finite(value):
    	return
    _simulation_interval = clampf(value, 0.0, 1.0)
var _body: Node3D

func _ready() -> void:
    _build_model()

func _process(delta: float) -> void:
    if not is_finite(delta) or delta <= 0.0:
    	return
    _simulation_accumulator = minf(_simulation_accumulator + delta, 1.0)
    if _simulation_interval > 0.0 and _simulation_accumulator < _simulation_interval:
    	return
    var step_delta := _simulation_accumulator
    _simulation_accumulator = 0.0
    _time += step_delta
    if _body != null:
        _body.position.y = sin(_time * 2.2) * 0.035
        _body.rotation.z = sin(_time * 1.7) * 0.025

func _build_model() -> void:
    var hide := _material(Color(0.08, 0.25, 0.24, 1), Color(0.01, 0.18, 0.16, 1), 0.5)
    var moss := _material(Color(0.18, 0.47, 0.35, 1), Color(0.03, 0.32, 0.2, 1), 0.6)
    var crystal := _material(Color(0.34, 0.7, 0.78, 1), Color(0.18, 0.72, 0.95, 1), 2.4)
    var eye := _material(Color(0.9, 0.72, 0.2, 1), Color(1.0, 0.36, 0.04, 1), 3.2)
    _body = Node3D.new()
    _body.name = "GrazerBody"
    add_child(_body)
    _add_mesh(_body, "MainBody", _sphere(0.7, 1.0), moss, Vector3(0, 0.7, 0))
    _add_mesh(_body, "ShoulderArmor", _sphere(0.5, 0.75), hide, Vector3(0, 0.82, -0.38))
    _add_mesh(_body, "Head", _sphere(0.36, 0.55), moss, Vector3(0, 1.22, -0.48))
    for side in [-1.0, 1.0]:
        _add_mesh(_body, "Leg_%s_front" % side, _capsule(0.1, 0.85), hide, Vector3(side * 0.38, 0.2, -0.28))
        _add_mesh(_body, "Leg_%s_back" % side, _capsule(0.1, 0.85), hide, Vector3(side * 0.38, 0.2, 0.28))
        _add_mesh(_body, "Eye_%s" % side, _sphere(0.065, 0.13), eye, Vector3(side * 0.17, 1.31, -0.78))
        _add_mesh(_body, "Antler_%s" % side, _crystal(0.09, 0.62), crystal, Vector3(side * 0.2, 1.62, -0.42))
    for index in range(3):
        _add_mesh(_body, "SpineCrystal_%d" % index, _crystal(0.08, 0.34), crystal, Vector3(0, 1.18 + index * 0.13, 0.2 + index * 0.18))

func _add_mesh(parent: Node3D, node_name: String, mesh: PrimitiveMesh, material: Material, position: Vector3) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.name = node_name
    instance.mesh = mesh
    instance.material_override = material
    instance.position = position
    parent.add_child(instance)
    return instance

func _material(albedo: Color, emission: Color, energy: float) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = albedo
    material.roughness = 0.55
    material.emission_enabled = true
    material.emission = emission
    material.emission_energy_multiplier = energy
    return material

func _sphere(radius: float, height: float) -> SphereMesh:
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh.radial_segments = 12
    mesh.rings = 8
    return mesh

func _capsule(radius: float, height: float) -> CapsuleMesh:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh.radial_segments = 8
    mesh.rings = 3
    return mesh

func _crystal(radius: float, height: float) -> PrismMesh:
    var mesh := PrismMesh.new()
    mesh.size = Vector3(radius, height, radius)
    mesh.left_to_right = 0.7
    return mesh
