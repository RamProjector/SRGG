class_name SeedriftPerformanceDirector
extends Node
## Adaptive performance director.
##
## Watches frame time and steps a quality tier up or down so the game holds its
## frame budget on the lowest target hardware. It drives the VFX density scale,
## the LOD bias, and the terrain detail-fade distance, and exposes a single
## `quality_changed` signal for presentation systems.

signal quality_changed(tier: int, label: String)

enum Quality { LOW, MEDIUM, HIGH }

const TIER_LABELS := ["LOW", "MEDIUM", "HIGH"]
## Frame-time thresholds in milliseconds. Above `downgrade_ms` we step down;
## below `upgrade_ms` for `upgrade_hold_seconds` we step up.
const DOWNGRADE_MS := 20.0
const UPGRADE_MS := 13.0
const UPGRADE_HOLD_SECONDS := 4.0
const SAMPLE_WINDOW := 60

@export var enabled := true
@export var starting_tier: Quality = Quality.HIGH

var tier: Quality = Quality.HIGH
var _samples: Array[float] = []
var _upgrade_timer := 0.0
var _vfx_manager: SeedriftVfxManager
var _lod_manager: SeedriftLodManager

func _ready() -> void:
	add_to_group("performance_director")
	tier = starting_tier
	call_deferred("_bind_systems")

func _bind_systems() -> void:
	_vfx_manager = get_tree().get_first_node_in_group("vfx_manager") as SeedriftVfxManager
	_lod_manager = get_tree().get_first_node_in_group("lod_manager") as SeedriftLodManager
	_apply_tier()

func _process(delta: float) -> void:
	if not enabled:
		return
	_samples.append(float(Performance.get_monitor(Performance.TIME_PROCESS)) * 1000.0)
	if _samples.size() > SAMPLE_WINDOW:
		_samples.pop_front()
	if _samples.size() < SAMPLE_WINDOW:
		return
	var average := _average(_samples)
	if average > DOWNGRADE_MS and tier > Quality.LOW:
		_set_tier(tier - 1)
		_upgrade_timer = 0.0
	elif average < UPGRADE_MS and tier < Quality.HIGH:
		_upgrade_timer += delta
		if _upgrade_timer >= UPGRADE_HOLD_SECONDS:
			_set_tier(tier + 1)
			_upgrade_timer = 0.0
	else:
		_upgrade_timer = 0.0

func _set_tier(next: Quality) -> void:
	if next == tier:
		return
	tier = next
	_apply_tier()
	quality_changed.emit(tier, TIER_LABELS[tier])

func _apply_tier() -> void:
	if _vfx_manager == null or not is_instance_valid(_vfx_manager):
		_vfx_manager = get_tree().get_first_node_in_group("vfx_manager") as SeedriftVfxManager
	if _lod_manager == null or not is_instance_valid(_lod_manager):
		_lod_manager = get_tree().get_first_node_in_group("lod_manager") as SeedriftLodManager
	match tier:
		Quality.LOW:
			if _vfx_manager != null:
				_vfx_manager.density_scale = 0.5
				_vfx_manager.set_tier(SeedriftVfxManager.Tier.MOBILE)
			if _lod_manager != null:
				_lod_manager.lod_bias = 0.6
		Quality.MEDIUM:
			if _vfx_manager != null:
				_vfx_manager.density_scale = 0.8
				_vfx_manager.set_tier(SeedriftVfxManager.Tier.DESKTOP)
			if _lod_manager != null:
				_lod_manager.lod_bias = 1.0
		Quality.HIGH:
			if _vfx_manager != null:
				_vfx_manager.density_scale = 1.0
				_vfx_manager.set_tier(SeedriftVfxManager.Tier.HIGH)
			if _lod_manager != null:
				_lod_manager.lod_bias = 1.25

func get_average_frame_ms() -> float:
	return _average(_samples)

func _average(samples: Array[float]) -> float:
	if samples.is_empty():
		return 0.0
	var total := 0.0
	for sample in samples:
		total += sample
	return total / samples.size()
