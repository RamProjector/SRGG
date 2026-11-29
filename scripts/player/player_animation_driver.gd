class_name SeedriftPlayerAnimationDriver
extends Node
## Drives first- and third-person AnimationTrees from one authoritative player snapshot.

@export_node_path("Node") var third_person_tree_path: NodePath
@export_node_path("Node") var first_person_tree_path: NodePath
@export_node_path("Node3D") var third_person_visual_path: NodePath
@export_node_path("Node3D") var first_person_arms_path: NodePath

var _third_person_tree: AnimationTree
var _first_person_tree: AnimationTree
var _third_person_visual: Node3D
var _first_person_arms: Node3D
var _last_snapshot: Dictionary = {}
var _was_airborne := false
var _landing_until_msec := 0

func _ready() -> void:
    _third_person_visual = get_node_or_null(third_person_visual_path) as Node3D
    _first_person_arms = get_node_or_null(first_person_arms_path) as Node3D
    _attach_animation_components(
        _first_person_arms,
        "res://data/animations/warden_first_person_library.tres",
        "res://data/animations/warden_first_person_tree.tres"
    )
    _third_person_tree = _get_animation_tree(third_person_tree_path)
    _first_person_tree = _get_animation_tree(first_person_tree_path)
    _apply_visibility(&"first_person")

func _process(_delta: float) -> void:
    if _landing_until_msec <= 0 or Time.get_ticks_msec() < _landing_until_msec:
        return
    _landing_until_msec = 0
    if not _last_snapshot.is_empty():
        _on_snapshot_changed(_last_snapshot)

func bind_state(state: SeedriftPlayerAnimationState) -> void:
    if not state.snapshot_changed.is_connected(_on_snapshot_changed):
        state.snapshot_changed.connect(_on_snapshot_changed)
    _on_snapshot_changed(state.get_snapshot())

func apply_camera_mode(mode: StringName) -> void:
    _apply_visibility(mode)
    if not _last_snapshot.is_empty():
        _on_snapshot_changed(_last_snapshot)

func _on_snapshot_changed(snapshot: Dictionary) -> void:
    var airborne := bool(snapshot.get("is_airborne", false))
    if _was_airborne and not airborne:
        _landing_until_msec = Time.get_ticks_msec() + 450
    _was_airborne = airborne
    _last_snapshot = snapshot
    _set_animation_state(_third_person_tree, _third_person_state(snapshot))
    _set_animation_state(_first_person_tree, _first_person_state(snapshot))

func _third_person_state(snapshot: Dictionary) -> StringName:
    var interaction := StringName(snapshot.get("interaction", &"none"))
    if interaction == &"scan":
        return &"scan"
    if interaction == &"sample":
        return &"sample"
    if interaction == &"splice" or interaction == &"splice_activate":
        return &"splice_activate"
    if bool(snapshot.get("is_airborne", false)):
        return &"jump_start" if float(snapshot.get("vertical_speed", 0.0)) > 0.05 else &"fall"
    if Time.get_ticks_msec() < _landing_until_msec:
        return &"land"
    var locomotion := StringName(snapshot.get("locomotion", &"idle"))
    if locomotion == &"sprint":
        return &"sprint"
    if locomotion == &"walk":
        return &"walk"
    return &"idle"

func _first_person_state(snapshot: Dictionary) -> StringName:
    var interaction := StringName(snapshot.get("interaction", &"none"))
    if interaction == &"scan":
        return &"scan"
    if interaction == &"sample":
        return &"sample"
    if interaction == &"splice" or interaction == &"splice_activate":
        return &"splice"
    if StringName(snapshot.get("health_state", &"healthy")) == &"stunned":
        return &"stunned"
    if bool(snapshot.get("is_airborne", false)):
        return &"sway" if float(snapshot.get("move_speed_ratio", 0.0)) > 0.05 else &"neutral"
    if Time.get_ticks_msec() < _landing_until_msec:
        return &"land"
    if float(snapshot.get("move_speed_ratio", 0.0)) > 0.05:
        return &"sway"
    return &"neutral"

func _set_animation_state(tree: AnimationTree, state_name: StringName) -> void:
    if tree == null or not tree.active:
        return
    var playback := tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
    if playback == null or playback.get_current_node() == state_name:
        return
    playback.start(state_name, true)

func _apply_visibility(mode: StringName) -> void:
    if _third_person_visual != null:
        _third_person_visual.visible = mode == &"third_person"
    if _first_person_arms != null:
        _first_person_arms.visible = mode == &"first_person"

func _attach_animation_components(parent: Node, library_path: String, tree_path: String) -> void:
    if parent == null or parent.get_node_or_null("AnimationTree") != null:
        return
    var library := ResourceLoader.load(library_path) as AnimationLibrary
    var tree_root := ResourceLoader.load(tree_path) as AnimationNodeStateMachine
    if library == null or tree_root == null:
        push_error("Unable to load player animation resources: %s / %s" % [library_path, tree_path])
        return

    var animation_player := AnimationPlayer.new()
    animation_player.name = "AnimationPlayer"
    animation_player.root_node = NodePath("..")
    animation_player.add_animation_library(&"", library)
    parent.add_child(animation_player)

    var animation_tree := AnimationTree.new()
    animation_tree.name = "AnimationTree"
    animation_tree.tree_root = tree_root
    animation_tree.anim_player = NodePath("../AnimationPlayer")
    parent.add_child(animation_tree)
    animation_tree.active = true


func _get_animation_tree(path: NodePath) -> AnimationTree:
    if path.is_empty():
        return null
    return get_node_or_null(path) as AnimationTree
