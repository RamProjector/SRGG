extends SceneTree
## Thin wrapper so the art-pipeline validator runs alongside the existing
## automated test suite convention.
##
## Run:
##   godot --headless --path <project> --script res://tests/art_pipeline_test.gd

func _initialize() -> void:
	var validator := load("res://tools/validate_art_pipeline.gd")
	if validator == null:
		push_error("art_pipeline_test: could not load validator")
		quit(1)
		return
	# The validator is itself a SceneTree script; run its checks directly.
	var instance = validator.new()
	instance._initialize()
