extends SceneTree
## Focused regression test for ecosystem distances across Kharon's cyclic seam.
## Run: godot --headless --path . --script tests/ecosystem_seam_test.gd

const PlanetaryWorldScript = preload("res://scripts/world/planetary_world.gd")
const EcosystemScript = preload("res://scripts/systems/ecosystem.gd")

var _failed := false

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var world: Node3D = PlanetaryWorldScript.new()
    world.name = "TestPlanetaryWorld"
    root.add_child(world)

    var director: Node = EcosystemScript.new()
    director.name = "TestEcosystem"
    root.add_child(director)
    director.set("_world", world)
    director.set("despawn_distance", 5.0)

    var creature := Node3D.new()
    creature.name = "SeamCreature"
    world.add_child(creature)
    creature.global_position = Vector3(-16.0, 1.0, 0.0)
    director.get("_spawned").append(creature)

    var seam_distance: float = director.call("_distance_between_positions", Vector3(16.0, 1.0, 0.0), creature.global_position)
    _expect(is_equal_approx(seam_distance, 2.0), "opposite-edge distance should wrap to 2 m")
    director.call("_despawn_far", Vector3(16.0, 1.0, 0.0))
    _expect(director.get("_spawned").size() == 1, "near-seam creature should remain spawned")
    _expect(not creature.is_queued_for_deletion(), "near-seam creature should not be queued for deletion")

    creature.global_position = Vector3(-5.0, 1.0, 0.0)
    director.call("_despawn_far", Vector3(16.0, 1.0, 0.0))
    _expect(director.get("_spawned").is_empty(), "genuinely distant creature should be removed")
    _expect(creature.is_queued_for_deletion(), "distant creature should be queued for deletion")

    director.queue_free()
    world.queue_free()
    await process_frame
    quit(1 if _failed else 0)

func _expect(condition: bool, message: String) -> void:
    if condition:
        print("PASS: ", message)
    else:
        push_error("FAIL: ", message)
        _failed = true
