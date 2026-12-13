extends CanvasLayer
## Developer-only audio diagnostics overlay. Toggle with F3.
##
## Shows the live voice count against the platform budget, the active reverb
## zone, the current biome bed, the music section and the smoothed gameplay
## parameters. This is the tool used to verify the audio budget during
## profiling; it is disabled by default and costs nothing when hidden.

var _label: Label
var _visible := false

func _ready() -> void:
	layer = 100
	_label = Label.new()
	_label.position = Vector2(24, 120)
	_label.add_theme_font_size_override("font_size", 14)
	_label.add_theme_color_override("font_color", Color(0.6, 1.0, 0.85, 1.0))
	_label.visible = false
	add_child(_label)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		_visible = not _visible
		_label.visible = _visible
		SeedriftAudio.singleton.set_diagnostics_enabled(_visible)

func _process(_delta: float) -> void:
	if not _visible:
		return
	var d := SeedriftAudio.singleton.get_diagnostics()
	_label.text = "AUDIO  voices %d/%d  (3D %d  2D %d)\nreverb %s   biome %s   music %s\ntension %.2f   time %.2f   stamina %.2f\nplays %d   steals %d   cached %d" % [
		int(d["active_voices"]), int(d["voice_limit"]), int(d["active_3d"]), int(d["active_2d"]),
		String(d["reverb_zone"]), String(d["biome"]), String(d["music_section"]),
		float(d["tension"]), float(d["time_of_day"]), float(d["stamina"]),
		int(d["total_plays"]), int(d["total_steals"]), int(d["cached_streams"]),
	]
