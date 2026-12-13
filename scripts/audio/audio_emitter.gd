class_name SeedriftAudioEmitter
extends Node3D
## Reusable spatial audio emitter for world objects (creatures, structures,
## props). Attach it as a child, point it at a registered event, and it keeps a
## single looping voice alive while the object is on screen and within range.
##
## This is the only sanctioned way for a world object to own a continuous sound:
## it never creates an AudioStreamPlayer itself, it asks the AudioDirector for a
## budgeted voice and releases it when the object sleeps.

@export var event_id: StringName = &"SFX/Structure/Beacon_Hum"
@export var autoplay := true
@export var max_audible_distance := 20.0
## When true the emitter pauses its voice while the parent is off screen.
@export var cull_offscreen := true

var _voice_id := -1
var _notifier: VisibleOnScreenNotifier3D
var _on_screen := true
var _active := false

func _ready() -> void:
	add_to_group("audio_emitters")
	if cull_offscreen:
		_notifier = VisibleOnScreenNotifier3D.new()
		_notifier.aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4))
		_notifier.screen_entered.connect(func(): _on_screen = true)
		_notifier.screen_exited.connect(func(): _on_screen = false)
		add_child(_notifier)
	if autoplay:
		start()

func start() -> void:
	if _active:
		return
	_active = true
	_voice_id = SeedriftAudio.singleton.play_loop(event_id, global_position)

func stop() -> void:
	if not _active:
		return
	_active = false
	if _voice_id >= 0:
		SeedriftAudio.singleton.stop_voice(_voice_id)
		_voice_id = -1

func _process(_delta: float) -> void:
	if not _active:
		return
	if cull_offscreen and not _on_screen:
		if _voice_id >= 0:
			SeedriftAudio.singleton.stop_voice(_voice_id)
			_voice_id = -1
		return
	if _voice_id < 0:
		_voice_id = SeedriftAudio.singleton.play_loop(event_id, global_position)

func _exit_tree() -> void:
	stop()
