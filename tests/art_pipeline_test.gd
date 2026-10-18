extends SceneTree
## Thin wrapper so the art-pipeline validator runs alongside the existing
## automated test suite convention.
##
## Run:
##   godot --headless --path <project> --script res://tests/art_pipeline_test.gd
##
## Exit code 0 = pass, 1 = at least one failure (mirrors the validator itself).

func _initialize() -> void:
	var validator_script := load("res://tools/validate_art_pipeline.gd")
	if validator_script == null:
		push_error("art_pipeline_test: could not load validator")
		quit(1)
		return
	# The validator extends SceneTree, so instantiating it creates a detached
	# tree whose own quit() cannot end the running one. Run its checks, then
	# propagate the result to THIS tree so the wrapper exits instead of hanging.
	var validator = validator_script.new()
	validator._initialize()
	var failures: Array = validator._failures
	# Free the detached tree explicitly: it still owns the viewports, cull
	# scenarios and fonts it created, and letting the process exit with them
	# alive reports RID/resource leaks at shutdown.
	validator.free()
	quit(1 if not failures.is_empty() else 0)
