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
        15,
        [&"neutral", &"sway", &"scanner", &"scan", &"sample", &"land", &"stunned", &"splice"]
    )
    _test_animation_library(
        "res://data/animations/warden_third_person_library.tres",
        [&"RESET", &"idle", &"walk", &"sprint", &"jump_start", &"fall", &"land", &"scan", &"sample", &"splice_activate"]
    )
    _test_state_machine(
        "res://data/animations/warden_third_person_tree.tres",
        &"idle",
        17,
        [&"idle", &"walk", &"sprint", &"jump_start", &"fall", &"land", &"scan", &"sample", &"splice_activate"]
    )
    await _test_player_scene_integration()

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
        if library.has_animation(animation_name):
            var animation := library.get_animation(animation_name)
            _check(
                animation != null and animation.get_track_count() > 0,
                "%s animation %s has at least one authored keyframe track" % [path.get_file(), String(animation_name)]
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


func _test_player_scene_integration() -> void:
    var packed_scene := ResourceLoader.load("res://scenes/main/main.tscn") as PackedScene
    _check(packed_scene != null, "main player scene loads for animation integration")
    if packed_scene == null:
        return

    var main := packed_scene.instantiate()
    root.add_child(main)
    await process_frame
    await process_frame

    var player := main.get_node_or_null("Player") as CharacterBody3D
    _check(player != null, "main scene contains the playable CharacterBody3D")
    if player == null:
        main.queue_free()
        return

    var visual := player.get_node_or_null("Visual") as Node3D
    var arms := player.get_node_or_null("FirstPersonArms") as Node3D
    var third_tree := player.get_node_or_null("Visual/AnimationTree") as AnimationTree
    var first_tree := player.get_node_or_null("FirstPersonArms/AnimationTree") as AnimationTree
    var third_player := player.get_node_or_null("Visual/AnimationPlayer") as AnimationPlayer
    var first_player := player.get_node_or_null("FirstPersonArms/AnimationPlayer") as AnimationPlayer

    _check(third_tree != null and first_tree != null, "both first- and third-person AnimationTrees are present")
    _check(third_player != null and first_player != null, "both AnimationPlayers are present")
    if third_tree == null or first_tree == null or third_player == null or first_player == null:
        main.queue_free()
        return

    _check(third_tree.active and first_tree.active, "both AnimationTrees are active")
    _check(third_tree.tree_root is AnimationNodeStateMachine, "third-person tree uses its state machine resource")
    _check(first_tree.tree_root is AnimationNodeStateMachine, "first-person tree uses its state machine resource")
    _check(third_tree.anim_player == NodePath("../AnimationPlayer"), "third-person tree targets its sibling AnimationPlayer")
    _check(first_tree.anim_player == NodePath("../AnimationPlayer"), "first-person tree targets its sibling AnimationPlayer")
    _check(third_tree.get_node_or_null(third_tree.anim_player) == third_player, "third-person tree resolves its AnimationPlayer node")
    _check(first_tree.get_node_or_null(first_tree.anim_player) == first_player, "first-person tree resolves its AnimationPlayer node")
    _check(third_player.has_animation(&"idle"), "third-person AnimationPlayer has its idle animation")
    _check(first_player.has_animation(&"neutral"), "first-person AnimationPlayer has its neutral animation")
    _check(third_player.root_node == NodePath(".."), "third-person AnimationPlayer targets the Visual root")
    _check(first_player.root_node == NodePath(".."), "first-person AnimationPlayer targets the arms pivot")
    _check(visual != null and arms != null, "both animated visual roots are present")
    if visual == null or arms == null:
        main.queue_free()
        return

    _check(not visual.visible and arms.visible, "first-person visibility is applied at startup")

    var third_playback := third_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
    var first_playback := first_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
    var left_leg := visual.get_node_or_null("SuitBody/LeftLeg") as Node3D
    var right_arm := visual.get_node_or_null("SuitBody/RightArm") as Node3D
    _check(left_leg != null and right_arm != null, "third-person animation targets exist in the generated suit rig")
    _check(third_playback != null and first_playback != null, "both AnimationTrees expose state-machine playback")
    if third_playback == null or first_playback == null:
        main.queue_free()
        return

    for frame_index in range(60):
        await physics_frame
    _check(player.is_on_floor(), "player settles on the clipmap collision proxy before animation-state checks")
    _check(first_playback.get_current_node() == &"neutral", "first-person tree starts in neutral")
    _check(third_playback.get_current_node() == &"idle", "third-person tree starts in idle")

    var animation_state := player.get_node_or_null("PlayerAnimationState")
    _check(animation_state != null, "player has an authoritative animation state")
    if animation_state == null:
        main.queue_free()
        return

    _check(bool(animation_state.call("begin_action", &"scan")), "scan action starts for animation integration")
    await process_frame
    await process_frame
    _check(first_playback.get_current_node() == &"scan", "first-person tree enters scan loop")
    _check(third_playback.get_current_node() == &"scan", "third-person tree enters scan pose")
    _check(abs(arms.rotation.x) > 0.1, "first-person scan keyframes animate the arms transform")
    if right_arm != null:
        _check(abs(right_arm.rotation.x) > 0.2, "third-person scan keyframes animate the right arm")

    animation_state.call("cancel_action")
    await process_frame
    await process_frame

    player.velocity = Vector3(0, 0, -3.0)
    animation_state.call("update_from_player", player, 4.5, 7.0, false)
    await process_frame
    await process_frame
    _check(first_playback.get_current_node() == &"sway", "first-person tree enters locomotion sway")
    _check(third_playback.get_current_node() == &"walk", "third-person tree enters walk cycle")
    if left_leg != null:
        _check(abs(left_leg.rotation.x) > 0.1, "third-person walk keyframes animate the left leg")

    player.velocity = Vector3(0, 0, -7.0)
    animation_state.call("update_from_player", player, 4.5, 7.0, true)
    await process_frame
    await process_frame
    _check(third_playback.get_current_node() == &"sprint", "third-person tree enters sprint cycle")

    var camera_rig := player.get_node_or_null("CameraRig")
    _check(camera_rig != null, "player camera rig is present")
    if camera_rig != null:
        camera_rig.call("toggle_mode")
        await process_frame
        _check(visual.visible and not arms.visible, "third-person mode shows body and hides first-person arms")

    main.queue_free()
    await process_frame


func _check(condition: bool, label: String) -> void:
    _checks += 1
    if condition:
        return
    _failures += 1
    push_error("FAIL: " + label)
