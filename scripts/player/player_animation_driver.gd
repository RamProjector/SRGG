class_name SeedriftPlayerAnimationDriver
extends Node
## Maps one authoritative player snapshot to two optional AnimationTree presentations.

@export_node_path("Node") var third_person_tree_path: NodePath
@export_node_path("Node") var first_person_tree_path: NodePath
@export_node_path("Node3D") var third_person_visual_path: NodePath
@export_node_path("Node3D") var first_person_arms_path: NodePath

var _third_person_tree: AnimationTree
var _first_person_tree: AnimationTree
var _third_person_visual: Node3D
var _first_person_arms: Node3D
var _last_snapshot: Dictionary = {}

func _ready() -> void:
    _third_person_tree = _get_animation_tree(third_person_tree_path)
    _first_person_tree = _get_animation_tree(first_person_tree_path)
    _third_person_visual = get_node_or_null(third_person_visual_path) as Node3D
    _first_person_arms = get_node_or_null(first_person_arms_path) as Node3D
    _apply_visibility(&"first_person")

func bind_state(state: SeedriftPlayerAnimationState) -> void:
    state.snapshot_changed.connect(_on_snapshot_changed)
    state.action_started.connect(_on_action_started)
    state.action_cancelled.connect(_on_action_cancelled)
    state.action_completed.connect(_on_action_completed)
    _on_snapshot_changed(state.get_snapshot())

func apply_camera_mode(mode: StringName) -> void:
    _apply_visibility(mode)
    if not _last_snapshot.is_empty():
        _on_snapshot_changed(_last_snapshot)

func _on_snapshot_changed(snapshot: Dictionary) -> void:
    _last_snapshot = snapshot
    _set_common_parameters(_third_person_tree, snapshot, false)
    _set_common_parameters(_first_person_tree, snapshot, true)

func _on_action_started(action_id: StringName) -> void:
    _set_action_trigger(_third_person_tree, action_id, &"start")
    _set_action_trigger(_first_person_tree, action_id, &"start")

func _on_action_cancelled(action_id: StringName) -> void:
    _set_action_trigger(_third_person_tree, action_id, &"cancel")
    _set_action_trigger(_first_person_tree, action_id, &"cancel")

func _on_action_completed(action_id: StringName) -> void:
    _set_action_trigger(_third_person_tree, action_id, &"complete")
    _set_action_trigger(_first_person_tree, action_id, &"complete")

func _set_common_parameters(tree: AnimationTree, snapshot: Dictionary, first_person: bool) -> void:
    if tree == null:
        return
    tree.set("parameters/locomotion/speed_ratio", snapshot.get("move_speed_ratio", 0.0))
    tree.set("parameters/locomotion/airborne", snapshot.get("is_airborne", false))
    tree.set("parameters/action/progress", snapshot.get("interaction_progress", 0.0))
    tree.set("parameters/tool/id", String(snapshot.get("tool_id", &"scanner")))
    tree.set("parameters/splice/state", String(snapshot.get("splice_state", &"none")))
    tree.set("parameters/view/active", first_person == (snapshot.get("camera_mode", &"first_person") == &"first_person"))

func _set_action_trigger(tree: AnimationTree, action_id: StringName, suffix: StringName) -> void:
    if tree == null:
        return
    var action_name := String(action_id)
    tree.set("parameters/action/%s_%s/request" % [action_name, suffix], AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

func _apply_visibility(mode: StringName) -> void:
    if _third_person_visual != null:
        _third_person_visual.visible = mode == &"third_person"
    if _first_person_arms != null:
        _first_person_arms.visible = mode == &"first_person"

func _get_animation_tree(path: NodePath) -> AnimationTree:
    if path.is_empty():
        return null
    return get_node_or_null(path) as AnimationTree
