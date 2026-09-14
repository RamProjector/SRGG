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
var _wing_phase := 0.0

func _ready() -> void:
    _center = get_node_or_null(orbit_center_path) as Node3D
    add_to_group("creatures")
    if _center != null:
        var offset := global_position - _center.global_position
        _orbit_angle = atan2(offset.z, offset.x)

func _physics_process(delta: float) -> void:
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
