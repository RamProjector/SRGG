class_name SeedriftLumenMoth
extends Node3D
## A harmless nocturnal pollinator that circles the field beacon.
##
## Audio: a soft spatial flutter that only plays while the moth is on screen and
## near the listener, so a swarm of moths never floods the voice budget.

@export var orbit_radius := 2.2
@export var orbit_height := 1.8
@export var orbit_speed := 0.8
@export var wing_flap_speed := 9.0
@export var orbit_center_path: NodePath = NodePath("../FieldBeacon")

var _orbit_angle := 0.0
var _center: Node3D
var _wing_phase := 0.0
var _visibility_notifier: VisibleOnScreenNotifier3D
var _is_on_screen := true
var _flutter_timer := 0.0

func _ready() -> void:
	_center = get_node_or_null(orbit_center_path) as Node3D
	add_to_group("creatures")
	_build_detail_model()
	_visibility_notifier = VisibleOnScreenNotifier3D.new()
	_visibility_notifier.aabb = AABB(Vector3(-1.0, -1.0, -1.0), Vector3(2.0, 2.0, 2.0))
	_visibility_notifier.screen_entered.connect(func(): _is_on_screen = true)
	_visibility_notifier.screen_exited.connect(func(): _is_on_screen = false)
	add_child(_visibility_notifier)
	if _center != null:
		var offset := global_position - _center.global_position
		_orbit_angle = atan2(offset.z, offset.x)

func _physics_process(delta: float) -> void:
	if not _is_on_screen:
		return
	if _center == null or not is_instance_valid(_center):
		_center = get_node_or_null(orbit_center_path) as Node3D
		return
	_orbit_angle = fmod(_orbit_angle + orbit_speed * delta, TAU)
	_wing_phase += wing_flap_speed * delta
	var center := _center.global_position + Vector3.UP * 0.15
	global_position = center + Vector3(cos(_orbit_angle) * orbit_radius, orbit_height + sin(_orbit_angle * 2.0) * 0.18, sin(_orbit_angle) * orbit_radius)
	look_at(center, Vector3.UP)
	var flap := 0.72 + sin(_wing_phase) * 0.18
	$LeftWing.scale.y = flap
	$RightWing.scale.y = flap
	_update_audio(delta)

func _update_audio(delta: float) -> void:
	_flutter_timer -= delta
	if _flutter_timer > 0.0:
		return
	_flutter_timer = randf_range(0.9, 1.8)
	var listener := get_viewport().get_camera_3d() if get_viewport() != null else null
	if listener != null and global_position.distance_to(listener.global_position) > 12.0:
		return
	SeedriftAudio.singleton.play(&"SFX/Creature/Moth_Flutter", global_position, randf_range(0.92, 1.12))

func _build_detail_model() -> void:
	var glow_material := StandardMaterial3D.new()
	glow_material.albedo_color = Color(0.95, 0.65, 0.16, 1)
	glow_material.emission_enabled = true
	glow_material.emission = Color(1.0, 0.28, 0.04, 1)
	glow_material.emission_energy_multiplier = 3.5
	var wing_material := StandardMaterial3D.new()
	wing_material.albedo_color = Color(0.18, 0.72, 0.82, 0.72)
	wing_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wing_material.emission_enabled = true
	wing_material.emission = Color(0.08, 0.45, 0.9, 1)
	wing_material.emission_energy_multiplier = 2.2
	for side in [-1.0, 1.0]:
		var antenna := MeshInstance3D.new()
		antenna.name = "Antenna_%s" % side
		var antenna_mesh := CylinderMesh.new()
		antenna_mesh.top_radius = 0.018
		antenna_mesh.bottom_radius = 0.025
		antenna_mesh.height = 0.28
		antenna.mesh = antenna_mesh
		antenna.material_override = wing_material
		antenna.position = Vector3(side * 0.08, 0.17, -0.12)
		antenna.rotation_degrees = Vector3(0, 0, side * 22.0)
		add_child(antenna)
		var tip := OmniLight3D.new()
		tip.light_color = Color(0.1, 0.75, 1.0, 1)
		tip.light_energy = 0.18
		tip.omni_range = 0.8
		tip.position = Vector3(side * 0.14, 0.29, -0.12)
		add_child(tip)
