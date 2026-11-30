class_name SeedriftPredatorVisual
extends Node3D
## Assembled low-poly Rift stalker: a low, angular carapace with a hot red
## sensor cluster, built from native Godot meshes.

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
		_body.position.y = sin(_time * 3.1) * 0.03
		_body.rotation.z = sin(_time * 2.3) * 0.02

func _build_model() -> void:
	var carapace := _material(Color(0.09, 0.07, 0.11, 1), Color(0.22, 0.03, 0.05, 1), 0.6)
	var plate := _material(Color(0.16, 0.12, 0.16, 1), Color(0.3, 0.05, 0.06, 1), 0.8)
	var sensor := _material(Color(1.0, 0.25, 0.12, 1), Color(1.0, 0.12, 0.04, 1), 3.6)
	_body = Node3D.new()
	_body.name = "StalkerBody"
	add_child(_body)
	_add_mesh(_body, "Thorax", _sphere(0.62, 0.9), carapace, Vector3(0, 0.62, 0))
	_add_mesh(_body, "Abdomen", _sphere(0.5, 0.8), plate, Vector3(0, 0.6, 0.62))
	_add_mesh(_body, "Head", _sphere(0.34, 0.5), carapace, Vector3(0, 0.72, -0.62))
	for side in [-1.0, 1.0]:
		_add_mesh(_body, "Eye_%s" % side, _sphere(0.07, 0.14), sensor, Vector3(side * 0.15, 0.8, -0.9))
		_add_mesh(_body, "Mandible_%s" % side, _crystal(0.06, 0.34), plate, Vector3(side * 0.2, 0.6, -0.86))
		for leg_index in range(3):
			var z := -0.3 + float(leg_index) * 0.42
			_add_mesh(_body, "Leg_%s_%d" % [side, leg_index], _capsule(0.07, 0.7), carapace, Vector3(side * 0.55, 0.3, z))
	_add_mesh(_body, "SpineSpike", _crystal(0.1, 0.5), plate, Vector3(0, 1.05, 0.1))
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.2, 0.1, 1)
	glow.light_energy = 0.5
	glow.omni_range = 2.6
	glow.position = Vector3(0, 0.8, -0.7)
	_body.add_child(glow)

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
	material.roughness = 0.5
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
