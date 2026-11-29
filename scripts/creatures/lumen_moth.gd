
func get_persistence_state() -> Dictionary:
    return {
        "orbit_angle": _orbit_angle,
        "wing_phase": _wing_phase,
        "orbit_origin": [_orbit_origin.x, _orbit_origin.y, _orbit_origin.z],
    }

func restore_persistence_state(data: Dictionary) -> void:
    _orbit_angle = fposmod(float(data.get("orbit_angle", _orbit_angle)), TAU)
    _wing_phase = fposmod(float(data.get("wing_phase", _wing_phase)), TAU)
    var origin: Variant = data.get("orbit_origin", [])
    if typeof(origin) == TYPE_ARRAY and origin.size() >= 3:
        _orbit_origin = Vector3(float(origin[0]), float(origin[1]), float(origin[2]))

class_name SeedriftLumenMoth
extends Node3D
## A harmless nocturnal pollinator that circles the field beacon.

@export var orbit_radius := 2.2
@export var orbit_height := 1.8
@export var orbit_speed := 0.8
@export var wing_flap_speed := 9.0
@export var orbit_center_path: NodePath = NodePath("../FieldBeacon")

var _orbit_angle := 0.0
var _center: Node3D
var _orbit_origin := Vector3.ZERO
var _wing_phase := 0.0
var _simulation_interval := 0.0
var _simulation_accumulator := 0.0

func set_simulation_interval(value: float) -> void:
    var next_interval := maxf(value, 0.0)
    if is_equal_approx(_simulation_interval, next_interval):
        return
    _simulation_interval = next_interval
    _simulation_accumulator = 0.0

func _ready() -> void:
    _orbit_origin = global_position
    _center = get_node_or_null(orbit_center_path) as Node3D
    if _center == null:
        _center = _find_nearest_beacon()
    add_to_group("creatures")
    _build_detail_model()
    if _center != null:
        var offset := global_position - _center.global_position
        _orbit_angle = atan2(offset.z, offset.x)

func _process(delta: float) -> void:
    _simulation_accumulator += delta
    if _simulation_interval > 0.0 and _simulation_accumulator < _simulation_interval:
        return
    var step_delta := _simulation_accumulator
    _simulation_accumulator = 0.0
    if _center == null or not is_instance_valid(_center):
        _center = get_node_or_null(orbit_center_path) as Node3D
        if _center == null:
            _center = _find_nearest_beacon()
    _orbit_angle = fmod(_orbit_angle + orbit_speed * step_delta, TAU)
    _wing_phase += wing_flap_speed * step_delta
    var anchor := _center.global_position if _center != null else _orbit_origin
    var center := anchor + Vector3.UP * 0.15
    var next_position := center + Vector3(cos(_orbit_angle) * orbit_radius, orbit_height + sin(_orbit_angle * 2.0) * 0.18, sin(_orbit_angle) * orbit_radius)
    var world := get_tree().get_first_node_in_group("planetary_world")
    if world != null and world.has_method("wrap_coordinate"):
        next_position.x = float(world.call("wrap_coordinate", next_position.x))
        next_position.z = float(world.call("wrap_coordinate", next_position.z))
    global_position = next_position
    look_at(center, Vector3.UP)
    var flap := 0.72 + sin(_wing_phase) * 0.18
    var left_wing := get_node_or_null("LeftWing") as Node3D
    var right_wing := get_node_or_null("RightWing") as Node3D
    if left_wing != null:
        left_wing.scale.y = flap
    if right_wing != null:
        right_wing.scale.y = flap

func _find_nearest_beacon() -> Node3D:
    var nearest: Node3D
    var nearest_distance := INF
    for candidate in get_tree().get_nodes_in_group("field_beacons"):
        var beacon := candidate as Node3D
        if beacon == null:
            continue
        var world := get_tree().get_first_node_in_group("planetary_world")
        var distance: float
        if world != null and world.has_method("wrapped_distance"):
            distance = float(world.call("wrapped_distance", global_position, beacon.global_position))
        else:
            distance = global_position.distance_to(beacon.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = beacon
    return nearest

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
    if get_node_or_null("Body") == null:
        var body := MeshInstance3D.new()
        body.name = "Body"
        var body_mesh := SphereMesh.new()
        body_mesh.radius = 0.18
        body_mesh.height = 0.36
        body.mesh = body_mesh
        body.material_override = glow_material
        add_child(body)
    for wing_name in ["LeftWing", "RightWing"]:
        if get_node_or_null(wing_name) != null:
            continue
        var wing := MeshInstance3D.new()
        wing.name = wing_name
        var wing_mesh := BoxMesh.new()
        wing_mesh.size = Vector3(0.5, 0.05, 0.22)
        wing.mesh = wing_mesh
        wing.material_override = wing_material
        wing.position = Vector3(-0.25 if wing_name == "LeftWing" else 0.25, 0.0, 0.0)
        add_child(wing)
    if get_node_or_null("Glow") == null:
        var glow := OmniLight3D.new()
        glow.name = "Glow"
        glow.light_color = Color(1.0, 0.48, 0.08, 1.0)
        glow.light_energy = 0.7
        glow.omni_range = 2.4
        add_child(glow)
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
