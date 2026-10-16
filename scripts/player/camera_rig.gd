class_name SeedriftCameraRig
extends Node3D
## Shared camera rig. Both modes follow the same player transform and look input.

@export var mouse_sensitivity := 0.0025
@export var pitch_min := deg_to_rad(-80.0)
@export var pitch_max := deg_to_rad(70.0)
@export var third_person_distance := 4.5
## World geometry layer the spring arm resolves camera occlusion against.
const WORLD_GEOMETRY_MASK := 1

@onready var first_person: Camera3D = $FirstPerson
@onready var third_person: Camera3D = $SpringArm3D/ThirdPerson
@onready var spring_arm: SpringArm3D = $SpringArm3D

var yaw := 0.0
var pitch := deg_to_rad(-10.0)
var mode: StringName = &"first_person"
signal camera_mode_changed(mode: StringName)

func _ready() -> void:
    _apply_mode()

func apply_look(relative: Vector2) -> void:
    yaw -= relative.x * mouse_sensitivity
    pitch = clamp(pitch - relative.y * mouse_sensitivity, pitch_min, pitch_max)
    get_parent().rotation.y = yaw
    rotation.x = pitch

func toggle_mode() -> void:
    mode = &"third_person" if mode == &"first_person" else &"first_person"
    var game_state := get_node_or_null("/root/GameState")
    if game_state != null:
        game_state.call("set_camera_mode", mode)
    _apply_mode()
    camera_mode_changed.emit(mode)

func _apply_mode() -> void:
    first_person.current = mode == &"first_person"
    third_person.current = mode == &"third_person"
    spring_arm.spring_length = third_person_distance
    # The arm only needs to resolve occlusion while it is the active camera.
    # In first-person its per-frame cast against the whole world was pure waste
    # (measurably the largest single physics cost in the default view).
    spring_arm.collision_mask = WORLD_GEOMETRY_MASK if mode == &"third_person" else 0
