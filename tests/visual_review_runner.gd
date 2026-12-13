extends SceneTree
## Rendered smoke test for visual review under Xvfb.
## Captures the actual main scene instead of relying only on headless assertions.

const MAIN_SCENE := "res://scenes/main/main.tscn"
const OUTPUT_DIR := "user://visual_review"
const REPORT_PATH := OUTPUT_DIR + "/visual_review_report.json"
const VIEWPORT_SIZE := Vector2i(1280, 720)

var _main: Node
var _captures: Array[Dictionary] = []

func _initialize() -> void:
    call_deferred("_run_review")

func _run_review() -> void:
    var user_dir := DirAccess.open("user://")
    if user_dir != null:
        user_dir.make_dir_recursive("visual_review")
    get_root().size = VIEWPORT_SIZE
    _main = load(MAIN_SCENE).instantiate()
    root.add_child(_main)
    await _wait_frames(5)
    await _wait_frames(60)
    _capture("startup")

    var player := _main.get_node_or_null("Player") as Node3D
    var world := _main as SeedriftPlanetaryWorld
    if player != null and world != null:
        player.global_position.x = world.world_half_extent
        await _wait_frames(5)
        _capture("planetary_wrap")

    if player != null:
        Input.action_press("move_forward")
        await _wait_frames(45)
        Input.action_release("move_forward")
        await _wait_frames(10)
        _capture("movement")

    _write_report()
    if _main != null:
        root.remove_child(_main)
        _main.queue_free()
        _main = null
        await _wait_frames(2)
    quit(0)

func _capture(label: String) -> void:
    var viewport_texture := get_root().get_texture()
    if viewport_texture == null:
        _captures.append({"name": label, "saved": false, "reason": "viewport texture unavailable"})
        return
    var image := viewport_texture.get_image()
    if image == null or image.is_empty():
        _captures.append({"name": label, "saved": false, "reason": "empty viewport image"})
        return
    var output_path := OUTPUT_DIR + "/" + label + ".png"
    var error := image.save_png(output_path)
    _captures.append({
        "name": label,
        "saved": error == OK,
        "path": output_path,
        "width": image.get_width(),
        "height": image.get_height(),
        "error": error,
    })

func _write_report() -> void:
    var report := {
        "project": "ISOVYRA",
        "runner": "tests/visual_review_runner.gd",
        "viewport": {"width": VIEWPORT_SIZE.x, "height": VIEWPORT_SIZE.y},
        "captures": _captures,
        "rendering_intent": "Compatibility renderer under Xvfb",
    }
    var file := FileAccess.open(REPORT_PATH, FileAccess.WRITE)
    if file != null:
        file.store_string(JSON.stringify(report, "  "))
        file.close()
    print("VISUAL_REVIEW: " + JSON.stringify(report))

func _wait_frames(count: int) -> void:
    for _i in range(count):
        await process_frame
