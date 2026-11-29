extends SceneTree
## Regression test for the camera rig's serialized initial look state.
## Run: godot --headless --path . --script res://tests/camera_initial_orientation_test.gd

const MAIN_SCENE := "res://scenes/main/main.tscn"

var _checks := 0
var _failures := 0

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var packed_scene := load(MAIN_SCENE) as PackedScene
    if packed_scene == null:
        _check(false, "main_scene_load", "Main scene could not be loaded")
        _finish()
        return

    var main := packed_scene.instantiate()
    root.add_child(main)
    await process_frame

    var player := main.get_node_or_null("Player") as Node3D
    _check(player != null, "player_present", "Main scene did not create Player")
    if player == null:
        _finish()
        return

    var camera_rig := player.get_node_or_null("CameraRig") as SeedriftCameraRig
    _check(camera_rig != null, "camera_rig_present", "Player did not create CameraRig")
    if camera_rig == null:
        _finish()
        return

    _check(
        is_equal_approx(camera_rig.rotation.x, camera_rig.pitch),
        "initial_pitch_applied",
        "Camera rig transform pitch %.4f did not match stored pitch %.4f" % [camera_rig.rotation.x, camera_rig.pitch]
    )
    _check(
        is_equal_approx(player.rotation.y, camera_rig.yaw),
        "initial_yaw_applied",
        "Player yaw %.4f did not match stored camera yaw %.4f" % [player.rotation.y, camera_rig.yaw]
    )
    _check(
        camera_rig.first_person.current and not camera_rig.third_person.current,
        "first_person_default",
        "First-person camera was not the active default camera"
    )

    camera_rig.apply_look(Vector2(20.0, -10.0))
    _check(
        is_equal_approx(camera_rig.rotation.x, camera_rig.pitch),
        "mouse_look_pitch_applied",
        "Mouse-look pitch was not synchronized to the camera-rig transform"
    )
    _check(
        is_equal_approx(player.rotation.y, camera_rig.yaw),
        "mouse_look_yaw_applied",
        "Mouse-look yaw was not synchronized to the player transform"
    )

    print("CAMERA_INITIAL_PITCH_DEGREES: %.2f" % rad_to_deg(camera_rig.rotation.x))
    _finish()

func _check(passed: bool, name: String, detail: String) -> void:
    _checks += 1
    if passed:
        print("PASS: %s — %s" % [name, detail])
        return
    _failures += 1
    push_error("FAIL: %s — %s" % [name, detail])

func _finish() -> void:
    print("CAMERA_INITIAL_ORIENTATION_TESTS: %s (%d checks, %d failures)" % [
        "PASS" if _failures == 0 else "FAIL",
        _checks,
        _failures,
    ])
    quit(0 if _failures == 0 else 1)
