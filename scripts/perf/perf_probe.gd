class_name SeedriftPerfProbe
extends CanvasLayer
## Lightweight in-engine performance probe overlay.
##
## Toggle with F3. Shows frame time, FPS, draw calls, active VFX particles and
## overdraw, LOD group count and the current adaptive quality tier. Intended for
## the profiling scene and for QA passes, not for shipping builds.

@export var visible_on_start := false

var _label: Label
var _vfx_manager: SeedriftVfxManager
var _lod_manager: SeedriftLodManager
var _director: SeedriftPerformanceDirector
var _accumulator := 0.0

func _ready() -> void:
	layer = 100
	_label = Label.new()
	_label.position = Vector2(12, 12)
	_label.add_theme_font_size_override("font_size", 14)
	_label.add_theme_color_override("font_color", Color(0.6, 1.0, 0.85, 1.0))
	add_child(_label)
	visible = visible_on_start

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F3:
		visible = not visible

func _process(delta: float) -> void:
	if not visible:
		return
	_accumulator += delta
	if _accumulator < 0.25:
		return
	_accumulator = 0.0
	if _vfx_manager == null or not is_instance_valid(_vfx_manager):
		_vfx_manager = get_tree().get_first_node_in_group("vfx_manager") as SeedriftVfxManager
	if _lod_manager == null or not is_instance_valid(_lod_manager):
		_lod_manager = get_tree().get_first_node_in_group("lod_manager") as SeedriftLodManager
	if _director == null or not is_instance_valid(_director):
		_director = get_tree().get_first_node_in_group("performance_director") as SeedriftPerformanceDirector
	var frame_ms := float(Performance.get_monitor(Performance.TIME_PROCESS)) * 1000.0
	var draw_calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var particles := _vfx_manager.get_active_particle_count() if _vfx_manager != null else 0
	var overdraw := _vfx_manager.get_active_overdraw() if _vfx_manager != null else 0
	var lod_groups := _lod_manager.get_group_count() if _lod_manager != null else 0
	var tier_label: String = SeedriftPerformanceDirector.TIER_LABELS[_director.tier] if _director != null else "n/a"
	_label.text = "PERF  %.2f ms  |  %d FPS  |  %d draws\nVFX  %d particles  |  %d overdraw layers\nLOD  %d groups  |  QUALITY %s" % [
		frame_ms, Engine.get_frames_per_second(), draw_calls, particles, overdraw, lod_groups, tier_label,
	]
