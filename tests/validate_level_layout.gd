extends SceneTree
## Headless level-layout validator for the Bloomfields landing slice.
##
## Run with:
##   godot --headless --script res://tests/validate_level_layout.gd
##
## Exits with code 0 when the authored layout satisfies the level-design
## readability contract, or code 1 with a printed report when it does not.

func _initialize() -> void:
    var layout := SeedriftLevelLayout.load_default()
    var report := layout.validate()

    print("=== Seedrift Level Layout Validation ===")
    print("Level:      %s (%s)" % [layout.get_display_name(), layout.get_level_id()])
    print("Source:     %s" % ("data/level_layout.json" if layout.is_loaded_from_file() else "built-in fallback"))
    print("Props:      %d" % int(report.get("prop_count", 0)))
    print("Encounters: %d" % int(report.get("encounter_count", 0)))
    print("Landmarks:  %d" % int(report.get("landmark_count", 0)))
    print("Beats:      %d" % int(report.get("beat_count", 0)))
    print("Story:      %d clusters" % int(report.get("story_cluster_count", 0)))
    print("Kinds:      %s" % str(report.get("kind_counts", {})))

    var errors: Array = report.get("errors", [])
    var warnings: Array = report.get("warnings", [])
    for warning in warnings:
        print("WARN:  %s" % warning)
    for error in errors:
        print("ERROR: %s" % error)

    if bool(report.get("ok", false)):
        print("RESULT: PASS")
        quit(0)
    else:
        print("RESULT: FAIL (%d errors)" % errors.size())
        quit(1)
