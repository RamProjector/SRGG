extends SceneTree
## Verifies the standalone Warden AnimationLibrary and StateMachine resources load
## correctly in the project's Godot 4.3 baseline.
## Run: godot --headless --path . --script res://tests/warden_animation_resource_test.gd

var _checks := 0
var _failures := 0


func _initialize() -> void:
    call_deferred("_run_suite")


func _run_suite() -> void:
    _test_animation_library(
        "res://data/animations/warden_first_person_library.tres",
        [&"RESET", &"neutral", &"locomotion_sway", &"scanner_pose", &"scan_loop", &"sample_loop", &"landing_impulse", &"stunned", &"splice_activation"]
    )
    _test_state_machine(
        "res://data/animations/warden_first_person_tree.tres",
        &"neutral",
        8,
        [&"neutral", &"sway", &"scanner", &"scan", &"sample", &"land", &"stunned", &"splice"]
    )
    _test_animation_library(
        "res://data/animations/warden_third_person_library.tres",
        [&"RESET", &"idle", &"walk", &"sprint", &"jump_start", &"fall", &"land", &"scan", &"sample", &"splice_activate"]
    )
    _test_state_machine(
        "res://data/animations/warden_third_person_tree.tres",
        &"idle",
        9,
        [&"idle", &"walk", &"sprint", &"jump_start", &"fall", &"land", &"scan", &"sample", &"splice_activate"]
    )

    if _failures == 0:
        print("WARDEN_ANIMATION_RESOURCE_TESTS: PASS (%d checks)" % _checks)
        quit(0)
    else:
        push_error("WARDEN_ANIMATION_RESOURCE_TESTS: FAIL (%d/%d checks failed)" % [_failures, _checks])
        quit(1)


func _test_animation_library(path: String, expected_animations: Array[StringName]) -> void:
    var resource: Resource = ResourceLoader.load(path)
    _check(resource != null, "%s loads as a resource" % path)
    if resource == null:
        return

    _check(resource is AnimationLibrary, "%s has AnimationLibrary type" % path)
    if not resource is AnimationLibrary:
        return

    var library := resource as AnimationLibrary
    for animation_name in expected_animations:
        _check(
            library.has_animation(animation_name),
            "%s contains animation %s" % [path.get_file(), String(animation_name)]
        )


func _test_state_machine(
    path: String,
    expected_first_state: StringName,
    expected_transition_count: int,
    expected_nodes: Array[StringName]
) -> void:
    var resource: Resource = ResourceLoader.load(path)
    _check(resource != null, "%s loads as a resource" % path)
    if resource == null:
        return

    _check(resource is AnimationNodeStateMachine, "%s has AnimationNodeStateMachine type" % path)
    if not resource is AnimationNodeStateMachine:
        return

    var state_machine := resource as AnimationNodeStateMachine
    _check(state_machine.has_node(&"Start"), "%s contains Godot's built-in Start state" % path.get_file())
    _check(state_machine.has_node(&"End"), "%s contains Godot's built-in End state" % path.get_file())
    _check(
        state_machine.has_transition(&"Start", expected_first_state),
        "%s connects Start to initial state %s" % [path.get_file(), String(expected_first_state)]
    )
    _check(
        state_machine.get_transition_count() == expected_transition_count,
        "%s has expected transition count %d" % [path.get_file(), expected_transition_count]
    )
    for node_name in expected_nodes:
        _check(
            state_machine.has_node(node_name),
            "%s contains state %s" % [path.get_file(), String(node_name)]
        )


func _check(condition: bool, label: String) -> void:
    _checks += 1
    if condition:
        return
    _failures += 1
    push_error("FAIL: " + label)
