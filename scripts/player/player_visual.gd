class_name SeedriftPlayerVisual
extends Node3D
## Readable low-poly explorer suit assembled from native Godot meshes.

var _time := 0.0
var _torso: Node3D
var _visor: MeshInstance3D

func _ready() -> void:
    _build_model()
    _attach_animation_tree()

func _process(delta: float) -> void:
    _time += delta
    if _visor != null:
        _visor.rotation.y = sin(_time * 0.7) * 0.04

func _attach_animation_tree() -> void:
    var animation_player := AnimationPlayer.new()
    animation_player.name = "AnimationPlayer"
    animation_player.root_node = NodePath("..")
    var library := ResourceLoader.load("res://data/animations/warden_third_person_library.tres") as AnimationLibrary
    var tree_root := ResourceLoader.load("res://data/animations/warden_third_person_tree.tres") as AnimationNodeStateMachine
    if library == null or tree_root == null:
        push_error("Unable to load third-person Warden animation resources")
        return
    animation_player.add_animation_library(&"", library)
    add_child(animation_player)

    var animation_tree := AnimationTree.new()
    animation_tree.name = "AnimationTree"
    animation_tree.tree_root = tree_root
    animation_tree.anim_player = NodePath("../AnimationPlayer")
    add_child(animation_tree)
    animation_tree.active = true


func _build_model() -> void:
    var suit := _material(Color(0.07, 0.24, 0.27, 1), Color(0.02, 0.65, 0.62, 1), 1.0)
    var armor := _material(Color(0.18, 0.38, 0.42, 1), Color(0.04, 0.35, 0.38, 1), 0.5)
    var glow := _material(Color(0.08, 0.8, 0.74, 1), Color(0.04, 1.0, 0.85, 1), 2.8)
    var visor := _material(Color(0.08, 0.16, 0.22, 1), Color(0.08, 0.72, 0.85, 1), 2.0)
    _torso = Node3D.new()
    _torso.name = "SuitBody"
    add_child(_torso)
    _add_mesh(_torso, "Torso", _capsule(0.34, 0.9), suit, Vector3(0, 0.05, 0))
    _add_mesh(_torso, "ChestPlate", _box(Vector3(0.55, 0.44, 0.18)), armor, Vector3(0, 0.18, -0.22))
    _add_mesh(_torso, "LeftShoulder", _sphere(0.18), armor, Vector3(-0.39, 0.22, 0))
    _add_mesh(_torso, "RightShoulder", _sphere(0.18), armor, Vector3(0.39, 0.22, 0))
    _add_mesh(_torso, "LeftArm", _capsule(0.11, 0.58), suit, Vector3(-0.43, -0.12, 0))
    _add_mesh(_torso, "RightArm", _capsule(0.11, 0.58), suit, Vector3(0.43, -0.12, 0))
    _add_mesh(_torso, "LeftLeg", _capsule(0.13, 0.7), suit, Vector3(-0.18, -0.68, 0))
    _add_mesh(_torso, "RightLeg", _capsule(0.13, 0.7), suit, Vector3(0.18, -0.68, 0))
    _visor = _add_mesh(_torso, "Visor", _sphere(0.25), visor, Vector3(0, 0.57, -0.08))
    _add_mesh(_torso, "ChestSeam", _box(Vector3(0.045, 0.34, 0.025)), glow, Vector3(0, 0.18, -0.33))
    _add_mesh(_torso, "Backpack", _box(Vector3(0.42, 0.5, 0.18)), armor, Vector3(0, 0.12, 0.29))
    var light := OmniLight3D.new()
    light.light_color = Color(0.05, 0.85, 0.72, 1)
    light.light_energy = 0.45
    light.omni_range = 2.2
    light.position = Vector3(0, 0.2, -0.35)
    _torso.add_child(light)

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
    material.roughness = 0.45
    material.metallic = 0.25
    material.emission_enabled = true
    material.emission = emission
    material.emission_energy_multiplier = energy
    return material

func _box(size: Vector3) -> BoxMesh:
    var mesh := BoxMesh.new()
    mesh.size = size
    return mesh

func _sphere(radius: float) -> SphereMesh:
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh.radial_segments = 12
    mesh.rings = 8
    return mesh

func _capsule(radius: float, height: float) -> CapsuleMesh:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh.radial_segments = 10
    mesh.rings = 4
    return mesh
