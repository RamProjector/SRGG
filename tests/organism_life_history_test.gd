extends SceneTree
## Individual predator and pollinator life-history regression tests.

const PredatorScript = preload("res://scripts/creatures/predator.gd")
const MothScript = preload("res://scripts/creatures/lumen_moth.gd")

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var predator: Node = PredatorScript.new()
	root.add_child(predator)
	predator.set("energy", 90.0)
	predator.set("health", 50.0)
	predator.call("_advance_physiology", 10.0)
	_check(float(predator.get("health")) > 50.0, "predator_energy_supported_recovery", "Fed predator did not recover health")
	_check(StringName(predator.call("get_life_stage")) == &"juvenile", "predator_juvenile_stage", "New predator was not juvenile")
	predator.set("age_seconds", 200.0)
	_check(StringName(predator.call("get_life_stage")) == &"adult", "predator_adult_stage", "Mature predator did not enter adult stage")
	predator.set("age_seconds", 1900.0)
	_check(StringName(predator.call("get_life_stage")) == &"senescent", "predator_senescent_stage", "Old predator did not enter senescent stage")
	var fast_scale := float(predator.call("get_energy_speed_scale"))
	predator.set("energy", 0.0)
	var low_energy_scale := float(predator.call("get_energy_speed_scale"))
	_check(low_energy_scale < fast_scale, "predator_energy_scales_speed", "Low-energy predator retained full movement speed")
	predator.set("health", 80.0)
	predator.call("_advance_physiology", 5.0)
	_check(float(predator.get("health")) < 80.0, "predator_starvation_damage", "Starving predator did not lose health")
	var predator_state: Dictionary = predator.call("get_persistence_state")
	var predator_clone: Node = PredatorScript.new()
	root.add_child(predator_clone)
	predator_clone.call("restore_persistence_state", predator_state)
	_check(is_equal_approx(float(predator_clone.get("health")), float(predator.get("health"))) and is_equal_approx(float(predator_clone.get("age_seconds")), float(predator.get("age_seconds"))), "predator_life_history_persists", "Predator health or age changed across persistence restore")

	var moth: Node = MothScript.new()
	root.add_child(moth)
	moth.set("nectar_energy", 90.0)
	moth.set("health", 20.0)
	moth.call("_advance_physiology", 10.0)
	_check(float(moth.get("health")) > 20.0, "moth_nectar_supported_recovery", "Fed moth did not recover health")
	_check(StringName(moth.call("get_life_stage")) == &"juvenile", "moth_juvenile_stage", "New moth was not juvenile")
	moth.set("age_seconds", 60.0)
	_check(StringName(moth.call("get_life_stage")) == &"adult", "moth_adult_stage", "Mature moth did not enter adult stage")
	moth.set("age_seconds", 260.0)
	_check(StringName(moth.call("get_life_stage")) == &"senescent", "moth_senescent_stage", "Old moth did not enter senescent stage")
	var full_flight_scale := float(moth.call("get_flight_speed_scale"))
	moth.set("nectar_energy", 0.0)
	var depleted_flight_scale := float(moth.call("get_flight_speed_scale"))
	_check(depleted_flight_scale < full_flight_scale, "moth_energy_scales_flight", "Low-energy moth retained full flight speed")
	moth.set("health", 30.0)
	moth.call("_advance_physiology", 5.0)
	_check(float(moth.get("health")) < 30.0, "moth_starvation_damage", "Moth starvation did not damage health")
	var moth_state: Dictionary = moth.call("get_persistence_state")
	var moth_clone: Node = MothScript.new()
	root.add_child(moth_clone)
	moth_clone.call("restore_persistence_state", moth_state)
	_check(is_equal_approx(float(moth_clone.get("health")), float(moth.get("health"))) and is_equal_approx(float(moth_clone.get("age_seconds")), float(moth.get("age_seconds"))), "moth_life_history_persists", "Moth health or age changed across persistence restore")
	moth.set("health", 0.1)
	moth.set("nectar_energy", 0.0)
	_check(not bool(moth.call("_advance_physiology", 1.0)), "moth_starvation_death", "Moth with depleted health did not die")

	predator.queue_free()
	predator_clone.queue_free()
	moth.queue_free()
	moth_clone.queue_free()
	print("LIFE_HISTORY_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, name: String, detail: String) -> void:
	checks += 1
	if condition:
		print("PASS: %s — %s" % [name, detail])
	else:
		failures += 1
		push_error("FAIL: %s — %s" % [name, detail])
