extends Node
## Class handle for the AudioDirector autoload. `--script` (SceneTree) runs do
## not register autoload identifiers, so gameplay scripts reach the singleton
## through this stable class instead of the bare `AudioDirector` global.
class_name SeedriftAudio
## Seedrift AudioDirector — the single authoritative audio service.
##
## Responsibilities
##  - Owns the mixer: bus layout, sends, occlusion filters and the world reverb.
##  - Owns the event registry: every sound is triggered by a named event id with
##    an explicit bus, priority, voice limit and steal mode. No gameplay script
##    ever touches an AudioStreamPlayer directly.
##  - Owns the voice budget: a fixed pool of 2D/3D voices with priority-based
##    stealing, so a stress case can never spawn unbounded players.
##  - Owns the adaptive music engine: five tempo-locked stems, two sections,
##    horizontal re-sequencing quantised to the bar.
##  - Owns the parameter API: gameplay systems push state (tension, time of day,
##    stamina, biome, depth) and the middleware decides what that sounds like.
##
## Gameplay code should only ever call:
##   AudioDirector.play(&"SFX/Player/Footstep_Grass", global_position)
##   AudioDirector.set_parameter(&"Tension", 0.6)
##   AudioDirector.set_biome(&"fungal_wetland")

const Synth := preload("res://scripts/audio/audio_synth.gd")

## Set by _ready() so callers can do `SeedriftAudio.singleton.play(...)`.
static var singleton: SeedriftAudio

# ---------------------------------------------------------------------------
# Budget
# ---------------------------------------------------------------------------

## Voice ceilings per platform. Mobile halves the pool; the steal logic keeps
## the most important sounds alive in both cases.
const VOICE_LIMIT_DESKTOP := 48
const VOICE_LIMIT_MOBILE := 24
const VIRTUAL_VOICE_LIMIT := 96

## Priority tiers. Lower number = more important. Never stolen = 0.
const PRIORITY_UI := 0
const PRIORITY_PLAYER := 1
const PRIORITY_CREATURE := 2
const PRIORITY_AMBIENCE := 3

## Steal modes.
const STEAL_NEVER := &"never"
const STEAL_QUIETEST := &"quietest"
const STEAL_FARTHEST := &"farthest"
const STEAL_OLDEST := &"oldest"

# ---------------------------------------------------------------------------
# Bus names
# ---------------------------------------------------------------------------

const BUS_MASTER := &"Master"
const BUS_MUSIC := &"Music"
const BUS_AMBIENCE := &"Ambience"
const BUS_SFX := &"SFX"
const BUS_SFX_OCCLUDED_MID := &"SFX_Occlusion_Mid"
const BUS_SFX_OCCLUDED_HEAVY := &"SFX_Occlusion_Heavy"
const BUS_UI := &"UI"
const BUS_VO := &"VO"
const BUS_WORLD_REVERB := &"World_Reverb"

# ---------------------------------------------------------------------------
# Event registry
# ---------------------------------------------------------------------------
## Every event declares its bus, priority, voice ceiling, steal mode, spatial
## flag and mix defaults. This table is the contract between gameplay and audio.

const EVENTS := {
	# --- Player -----------------------------------------------------------
	&"SFX/Player/Footstep_Grass": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 4, "steal": STEAL_QUIETEST, "spatial": true, "volume_db": -7.0, "max_distance": 20.0, "variants": 4},
	&"SFX/Player/Footstep_Stone": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 4, "steal": STEAL_QUIETEST, "spatial": true, "volume_db": -7.0, "max_distance": 20.0, "variants": 4},
	&"SFX/Player/Footstep_Water": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 4, "steal": STEAL_QUIETEST, "spatial": true, "volume_db": -6.0, "max_distance": 20.0, "variants": 4},
	&"SFX/Player/Footstep_Metal": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 4, "steal": STEAL_QUIETEST, "spatial": true, "volume_db": -8.0, "max_distance": 20.0, "variants": 4},
	&"SFX/Player/Footstep_Material": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 4, "steal": STEAL_QUIETEST, "spatial": true, "volume_db": -7.0, "max_distance": 20.0, "variants": 4},
	&"SFX/World/Material_Impact": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 6, "steal": STEAL_QUIETEST, "spatial": true, "volume_db": -6.0, "max_distance": 24.0, "variants": 3},
	&"SFX/World/Fluid_Splash": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 4, "steal": STEAL_QUIETEST, "spatial": true, "volume_db": -7.0, "max_distance": 18.0, "variants": 3},
	&"SFX/Player/Jump": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 2, "steal": STEAL_OLDEST, "spatial": true, "volume_db": -6.0, "max_distance": 18.0, "variants": 1},
	&"SFX/Player/Land": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 2, "steal": STEAL_OLDEST, "spatial": true, "volume_db": -4.0, "max_distance": 22.0, "variants": 1},
	&"SFX/Player/Glide_Loop": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 1, "steal": STEAL_NEVER, "spatial": true, "volume_db": -12.0, "max_distance": 14.0, "variants": 1, "loop": true},
	&"SFX/Player/Breath_Exhale": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 2, "steal": STEAL_OLDEST, "spatial": false, "volume_db": -10.0, "variants": 1},
	&"SFX/Player/Breath_Inhale": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 2, "steal": STEAL_OLDEST, "spatial": false, "volume_db": -12.0, "variants": 1},
	# --- Expedition -------------------------------------------------------
	&"SFX/Expedition/Scan_Ping": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 2, "steal": STEAL_OLDEST, "spatial": false, "volume_db": -8.0, "variants": 1},
	&"SFX/Expedition/Scan_Loop": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 1, "steal": STEAL_NEVER, "spatial": false, "volume_db": -14.0, "variants": 1, "loop": true},
	&"SFX/Expedition/Sample_Loop": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 1, "steal": STEAL_NEVER, "spatial": false, "volume_db": -13.0, "variants": 1, "loop": true},
	&"SFX/Expedition/Scan_Complete": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 2, "steal": STEAL_OLDEST, "spatial": false, "volume_db": -6.0, "variants": 1},
	&"SFX/Expedition/Sample_Complete": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 2, "steal": STEAL_OLDEST, "spatial": false, "volume_db": -6.0, "variants": 1},
	&"SFX/Expedition/Splice_Unlock": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 1, "steal": STEAL_NEVER, "spatial": false, "volume_db": -5.0, "variants": 1},
	&"SFX/Expedition/Inventory_Full": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 1, "steal": STEAL_OLDEST, "spatial": false, "volume_db": -7.0, "variants": 1},
	# --- Creatures --------------------------------------------------------
	&"SFX/Creature/Grazer_Call": {"bus": BUS_SFX, "priority": PRIORITY_CREATURE, "max_voices": 3, "steal": STEAL_FARTHEST, "spatial": true, "volume_db": -9.0, "max_distance": 26.0, "variants": 3},
	&"SFX/Creature/Predator_Growl": {"bus": BUS_SFX, "priority": PRIORITY_CREATURE, "max_voices": 2, "steal": STEAL_FARTHEST, "spatial": true, "volume_db": -8.0, "max_distance": 32.0, "variants": 3},
	&"SFX/Creature/Grazer_Alert": {"bus": BUS_SFX, "priority": PRIORITY_CREATURE, "max_voices": 2, "steal": STEAL_FARTHEST, "spatial": true, "volume_db": -7.0, "max_distance": 28.0, "variants": 1},
	&"SFX/Creature/Grazer_Flee": {"bus": BUS_SFX, "priority": PRIORITY_CREATURE, "max_voices": 2, "steal": STEAL_FARTHEST, "spatial": true, "volume_db": -6.0, "max_distance": 30.0, "variants": 1},
	&"SFX/Creature/Moth_Flutter": {"bus": BUS_SFX, "priority": PRIORITY_CREATURE, "max_voices": 2, "steal": STEAL_FARTHEST, "spatial": true, "volume_db": -14.0, "max_distance": 12.0, "variants": 1},
	&"SFX/Creature/Fungus_Puff": {"bus": BUS_SFX, "priority": PRIORITY_CREATURE, "max_voices": 2, "steal": STEAL_FARTHEST, "spatial": true, "volume_db": -10.0, "max_distance": 16.0, "variants": 1},
	# --- Structures -------------------------------------------------------
	&"SFX/Structure/Beacon_Hum": {"bus": BUS_SFX, "priority": PRIORITY_AMBIENCE, "max_voices": 1, "steal": STEAL_NEVER, "spatial": true, "volume_db": -16.0, "max_distance": 18.0, "variants": 1, "loop": true},
	&"SFX/Structure/Beacon_Activate": {"bus": BUS_SFX, "priority": PRIORITY_PLAYER, "max_voices": 1, "steal": STEAL_OLDEST, "spatial": true, "volume_db": -5.0, "max_distance": 24.0, "variants": 1},
	# --- UI ---------------------------------------------------------------
	&"UI/Click": {"bus": BUS_UI, "priority": PRIORITY_UI, "max_voices": 2, "steal": STEAL_NEVER, "spatial": false, "volume_db": -8.0, "variants": 1},
	&"UI/Confirm": {"bus": BUS_UI, "priority": PRIORITY_UI, "max_voices": 2, "steal": STEAL_NEVER, "spatial": false, "volume_db": -7.0, "variants": 1},
	&"UI/Warning": {"bus": BUS_UI, "priority": PRIORITY_UI, "max_voices": 2, "steal": STEAL_NEVER, "spatial": false, "volume_db": -6.0, "variants": 1},
	&"UI/Notify": {"bus": BUS_UI, "priority": PRIORITY_UI, "max_voices": 3, "steal": STEAL_OLDEST, "spatial": false, "volume_db": -9.0, "variants": 1},
	&"UI/Map_Open": {"bus": BUS_UI, "priority": PRIORITY_UI, "max_voices": 1, "steal": STEAL_NEVER, "spatial": false, "volume_db": -7.0, "variants": 1},
	&"UI/Camera_Toggle": {"bus": BUS_UI, "priority": PRIORITY_UI, "max_voices": 1, "steal": STEAL_NEVER, "spatial": false, "volume_db": -9.0, "variants": 1},
	&"UI/Save": {"bus": BUS_UI, "priority": PRIORITY_UI, "max_voices": 1, "steal": STEAL_NEVER, "spatial": false, "volume_db": -6.0, "variants": 1},
	&"UI/Load": {"bus": BUS_UI, "priority": PRIORITY_UI, "max_voices": 1, "steal": STEAL_NEVER, "spatial": false, "volume_db": -6.0, "variants": 1},
	&"UI/Biome_Transition": {"bus": BUS_UI, "priority": PRIORITY_UI, "max_voices": 1, "steal": STEAL_NEVER, "spatial": false, "volume_db": -12.0, "variants": 1},
}

# ---------------------------------------------------------------------------
# Reverb zone presets
# ---------------------------------------------------------------------------

const REVERB_ZONES := {
	&"outdoor": {"predelay": 20.0, "decay": 0.8, "wet": 0.15, "room": 0.35, "damping": 0.6},
	&"indoor": {"predelay": 30.0, "decay": 1.5, "wet": 0.35, "room": 0.55, "damping": 0.5},
	&"cave": {"predelay": 50.0, "decay": 3.5, "wet": 0.60, "room": 0.85, "damping": 0.35},
	&"metal": {"predelay": 15.0, "decay": 1.0, "wet": 0.45, "room": 0.45, "damping": 0.25},
}

## Biome -> reverb zone. Ocean and cave biomes get long tails; open biomes stay dry.
const BIOME_REVERB := {
	&"bloomfields": &"outdoor",
	&"fungal_wetland": &"indoor",
	&"relay_scar": &"metal",
	&"twilight_ridge": &"outdoor",
	&"crystal_canopy": &"indoor",
	&"ember_mire": &"outdoor",
	&"saltwind_dunes": &"outdoor",
	&"aurora_tundra": &"outdoor",
	&"tidewater_expanse": &"outdoor",
	&"deepsea_shelf": &"cave",
	&"hollowroot_caverns": &"cave",
	&"crystal_grotto": &"cave",
}

# ---------------------------------------------------------------------------
# Music
# ---------------------------------------------------------------------------

const MUSIC_STEMS: Array[StringName] = [&"pad", &"bass", &"pulse", &"lead", &"tension"]
const MUSIC_SECTIONS: Array[StringName] = [&"explore", &"discovery", &"combat"]
## Tension threshold at which each stem becomes audible.
const STEM_TENSION_GATE := {&"pad": 0.0, &"bass": 0.12, &"pulse": 0.35, &"lead": 0.55, &"tension": 0.75}
const STEM_BASE_DB := {&"pad": -10.0, &"bass": -13.0, &"pulse": -15.0, &"lead": -16.0, &"tension": -17.0}

# ---------------------------------------------------------------------------
# State
# ---------------------------------------------------------------------------

var _voice_limit := VOICE_LIMIT_DESKTOP
var _voices: Array[Dictionary] = []
var _stream_cache: Dictionary = {}
var _music_players: Dictionary = {}
var _ambience_players: Dictionary = {}
var _active_ambience: StringName = &""
var _active_section: StringName = &"explore"
var _pending_section: StringName = &"explore"
var _section_before_combat: StringName = &"explore"
var _tension_floor := 0.0
var _ambient_call_timer := 0.0
var _biome_initialized := false
var _night_player: AudioStreamPlayer
var _music_time := 0.0
var _music_started := false
var _reverb_effect: AudioEffectReverb
var _current_reverb_zone: StringName = &"outdoor"
var _parameters: Dictionary = {
	&"Tension": 0.0,
	&"TimeOfDay": 0.25,
	&"Stamina": 1.0,
	&"Depth": 0.0,
	&"MasterVolume": 1.0,
}
var _parameter_targets: Dictionary = {}
var _occlusion_queue: Array[Dictionary] = []
var _occlusion_raycasts_this_frame := 0
var _listener: Node3D
var _planetary_world: Node
var _diagnostics_enabled := false
var _last_play_error := ""
var _total_plays := 0
var _total_steals := 0

const MAX_OCCLUSION_RAYS_PER_FRAME := 4
const OCCLUSION_PROBE_COUNT := 3
const OCCLUSION_REFRESH_INTERVAL := 0.65
const OCCLUSION_MID_CUTOFF := 2200.0
const OCCLUSION_HEAVY_CUTOFF := 800.0

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

func _ready() -> void:
	singleton = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	_voice_limit = VOICE_LIMIT_MOBILE if OS.has_feature("mobile") else VOICE_LIMIT_DESKTOP
	_build_buses()
	_build_music()
	_connect_event_bus()
	_connect_world_state()
	start_music()
	set_biome(&"bloomfields")
	set_process(true)

func _connect_event_bus() -> void:
	var event_bus := get_node_or_null("/root/EventBus")
	if event_bus == null:
		return
	_connect_signal_if_available(event_bus, &"target_scan_started", Callable(self, "_on_scan_started"))
	_connect_signal_if_available(event_bus, &"target_scan_completed", Callable(self, "_on_scan_completed"))
	_connect_signal_if_available(event_bus, &"sample_started", Callable(self, "_on_sample_started"))
	_connect_signal_if_available(event_bus, &"sample_completed", Callable(self, "_on_sample_completed"))
	_connect_signal_if_available(event_bus, &"sample_cancelled", Callable(self, "_on_sample_cancelled"))
	_connect_signal_if_available(event_bus, &"inventory_changed", Callable(self, "_on_inventory_changed"))
	_connect_signal_if_available(event_bus, &"structure_placed", Callable(self, "_on_structure_placed"))
	_connect_signal_if_available(event_bus, &"notification_requested", Callable(self, "_on_notification"))
	_connect_signal_if_available(event_bus, &"save_completed", Callable(self, "_on_save_completed"))
	_connect_signal_if_available(event_bus, &"load_completed", Callable(self, "_on_load_completed"))
	_connect_signal_if_available(event_bus, &"ui_sound_requested", Callable(self, "_on_ui_sound_requested"))

## Connect only signals actually exposed by the current project service.
## This keeps optional integrations safe in reduced test scenes and prevents
## Godot's runtime from emitting connection errors for absent contracts.
func _connect_signal_if_available(source: Object, signal_name: StringName, callback: Callable) -> void:
	if source == null or not source.has_signal(signal_name):
		return
	if not source.is_connected(signal_name, callback):
		source.connect(signal_name, callback)

## Subscribe to the authoritative world state: combat/threat, time of day and
## the habitat profile. Gameplay systems push state; the middleware decides how
## that sounds, so no gameplay script needs to know the audio graph.
func _connect_world_state() -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		_connect_signal_if_available(game_state, &"threat_changed", Callable(self, "_on_threat_changed"))
		_connect_signal_if_available(game_state, &"time_of_day_changed", Callable(self, "_on_time_of_day_changed"))
	var habitat := get_node_or_null("/root/Habitat")
	if habitat != null:
		_connect_signal_if_available(habitat, &"habitat_changed", Callable(self, "_on_habitat_changed"))

# ---------------------------------------------------------------------------
# Mixer construction
# ---------------------------------------------------------------------------

func _build_buses() -> void:
	_ensure_bus(BUS_MUSIC, BUS_MASTER)
	_ensure_bus(BUS_AMBIENCE, BUS_WORLD_REVERB)
	_ensure_bus(BUS_SFX, BUS_WORLD_REVERB)
	_ensure_bus(BUS_SFX_OCCLUDED_MID, BUS_SFX)
	_ensure_bus(BUS_SFX_OCCLUDED_HEAVY, BUS_SFX)
	_ensure_bus(BUS_UI, BUS_MASTER)
	_ensure_bus(BUS_VO, BUS_MASTER)
	_ensure_bus(BUS_WORLD_REVERB, BUS_MASTER)

	_add_low_pass(BUS_SFX_OCCLUDED_MID, OCCLUSION_MID_CUTOFF)
	_add_low_pass(BUS_SFX_OCCLUDED_HEAVY, OCCLUSION_HEAVY_CUTOFF)

	_reverb_effect = AudioEffectReverb.new()
	var reverb_bus := AudioServer.get_bus_index(BUS_WORLD_REVERB)
	if reverb_bus >= 0 and AudioServer.get_bus_effect_count(reverb_bus) == 0:
		AudioServer.add_bus_effect(reverb_bus, _reverb_effect)
	_apply_reverb_zone(&"outdoor", true)

func _ensure_bus(bus_name: StringName, send_to: StringName) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		AudioServer.add_bus()
		index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus_name)
	var send_index := AudioServer.get_bus_index(send_to)
	if send_index >= 0:
		AudioServer.set_bus_send(index, send_to)
	AudioServer.set_bus_bypass_effects(index, false)

func _add_low_pass(bus_name: StringName, cutoff: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	if AudioServer.get_bus_effect_count(index) > 0:
		return
	var filter := AudioEffectLowPassFilter.new()
	filter.cutoff_hz = cutoff
	filter.resonance = 0.6
	AudioServer.add_bus_effect(index, filter)

func _apply_reverb_zone(zone: StringName, force := false) -> void:
	if not force and zone == _current_reverb_zone:
		return
	if not REVERB_ZONES.has(zone):
		zone = &"outdoor"
	_current_reverb_zone = zone
	if _reverb_effect == null:
		return
	var preset: Dictionary = REVERB_ZONES[zone]
	_reverb_effect.predelay_msec = float(preset["predelay"])
	_reverb_effect.room_size = float(preset["room"])
	_reverb_effect.damping = float(preset["damping"])
	_reverb_effect.wet = float(preset["wet"])
	_reverb_effect.dry = 1.0 - float(preset["wet"]) * 0.5
	_reverb_effect.spread = 1.0

# ---------------------------------------------------------------------------
# Public API — playback
# ---------------------------------------------------------------------------

## Play a registered event. `position` is used when the event is spatial.
## Returns the voice id, or -1 if the event was rejected by the budget.
func play(event_id: StringName, position := Vector3.ZERO, pitch := 1.0, volume_offset_db := 0.0) -> int:
	if not EVENTS.has(event_id):
		_last_play_error = "Unknown audio event: %s" % String(event_id)
		push_warning(_last_play_error)
		return -1
	var spec: Dictionary = EVENTS[event_id]
	var variant := 0
	var variants := int(spec.get("variants", 1))
	if variants > 1:
		variant = randi() % variants
	var stream := _get_stream(event_id, variant)
	if stream == null:
		_last_play_error = "No stream for event: %s" % String(event_id)
		return -1
	var is_spatial := bool(spec.get("spatial", false))
	if is_spatial and (not is_finite(position.x) or not is_finite(position.y) or not is_finite(position.z)):
		_last_play_error = "Invalid spatial position for event: %s" % String(event_id)
		return -1
	var voice := _acquire_voice(event_id, spec, is_spatial)
	if voice.is_empty():
		return -1
	if is_spatial:
		voice["source_position"] = position
	var player: Node = voice["player"]
	player.stream = stream
	player.bus = String(spec.get("bus", BUS_SFX))
	player.volume_db = float(spec.get("volume_db", 0.0)) + volume_offset_db
	player.pitch_scale = clampf(pitch, 0.25, 4.0)
	if is_spatial:
		var player_3d := player as AudioStreamPlayer3D
		player_3d.global_position = _listener_relative_audio_position(position)
		player_3d.max_distance = float(spec.get("max_distance", 24.0))
		player_3d.unit_size = 3.0
		player_3d.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		player_3d.panning_strength = 1.0
		player_3d.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
		player_3d.max_polyphony = 1
		_queue_occlusion_check(voice["id"], player_3d)
	player.play()
	_total_plays += 1
	return int(voice["id"])

## Play a footstep synthesized from the sampled physical surface profile.
## Streams are cached by material and variant so synthesis cost is paid once.
func play_material_footstep(material_id: StringName, position: Vector3, intensity := 1.0) -> int:
	if not _is_finite_audio_position(position):
		return -1
	var event_id: StringName = &"SFX/Player/Footstep_Material"
	var spec: Dictionary = EVENTS[event_id]
	var variant := randi() % int(spec.get("variants", 1))
	var cache_key := "material_footstep|%s|%d" % [String(material_id), variant]
	var stream: AudioStreamWAV = _stream_cache.get(cache_key)
	if stream == null:
		stream = Synth.footstep(material_id, variant)
		if stream != null:
			_stream_cache[cache_key] = stream
	if stream == null:
		return -1
	var voice := _acquire_voice(event_id, spec, true)
	if voice.is_empty():
		return -1
	voice["source_position"] = position
	var player := voice["player"] as AudioStreamPlayer3D
	player.stream = stream
	player.bus = String(spec.get("bus", BUS_SFX))
	player.volume_db = float(spec.get("volume_db", -7.0)) + clampf((intensity - 1.0) * 6.0, -8.0, 3.0)
	player.pitch_scale = randf_range(0.96, 1.04)
	player.global_position = _listener_relative_audio_position(position)
	player.max_distance = float(spec.get("max_distance", 20.0))
	player.unit_size = 3.0
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	player.panning_strength = 1.0
	player.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
	player.max_polyphony = 1
	_queue_occlusion_check(voice["id"], player)
	player.play()
	_total_plays += 1
	return int(voice["id"])

## Play an impact whose transient and resonant body follow the contacted material.
func play_material_impact(material_id: StringName, position: Vector3, impulse: float) -> int:
	if not _is_finite_audio_position(position):
		return -1
	var event_id: StringName = &"SFX/World/Material_Impact"
	var spec: Dictionary = EVENTS[event_id]
	var variant := randi() % int(spec.get("variants", 1))
	var cache_key := "material_impact|%s|%d" % [String(material_id), variant]
	var stream: AudioStreamWAV = _stream_cache.get(cache_key)
	if stream == null:
		stream = Synth.impact(material_id, 8.0, variant)
		if stream != null:
			_stream_cache[cache_key] = stream
	if stream == null:
		return -1
	var voice := _acquire_voice(event_id, spec, true)
	if voice.is_empty():
		return -1
	voice["source_position"] = position
	var player := voice["player"] as AudioStreamPlayer3D
	player.stream = stream
	player.bus = String(spec.get("bus", BUS_SFX))
	player.volume_db = float(spec.get("volume_db", -6.0)) + clampf((impulse - 5.0) * 1.1, -8.0, 4.0)
	player.pitch_scale = randf_range(0.96, 1.04)
	player.global_position = _listener_relative_audio_position(position)
	player.max_distance = float(spec.get("max_distance", 24.0))
	player.unit_size = 3.0
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	player.panning_strength = 1.0
	player.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
	player.max_polyphony = 1
	_queue_occlusion_check(voice["id"], player)
	player.play()
	_total_plays += 1
	return int(voice["id"])

## Play a bounded water-contact splash at the sampled surface position.
func play_fluid_splash(position: Vector3, intensity := 1.0) -> int:
	if not _is_finite_audio_position(position):
		return -1
	var event_id: StringName = &"SFX/World/Fluid_Splash"
	var spec: Dictionary = EVENTS[event_id]
	var variant := randi() % int(spec.get("variants", 1))
	var cache_key := "fluid_splash|%d" % variant
	var stream: AudioStreamWAV = _stream_cache.get(cache_key)
	if stream == null:
		stream = Synth.fluid_splash(1.0, variant)
		if stream != null:
			_stream_cache[cache_key] = stream
	if stream == null:
		return -1
	var voice := _acquire_voice(event_id, spec, true)
	if voice.is_empty():
		return -1
	voice["source_position"] = position
	var player := voice["player"] as AudioStreamPlayer3D
	player.stream = stream
	player.bus = String(spec.get("bus", BUS_SFX))
	player.volume_db = float(spec.get("volume_db", -7.0)) + clampf((intensity - 1.0) * 6.0, -8.0, 3.0)
	player.pitch_scale = randf_range(0.96, 1.04)
	player.global_position = _listener_relative_audio_position(position)
	player.max_distance = float(spec.get("max_distance", 18.0))
	player.unit_size = 3.0
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	player.panning_strength = 1.0
	player.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
	player.max_polyphony = 1
	_queue_occlusion_check(voice["id"], player)
	player.play()
	_total_plays += 1
	return int(voice["id"])

## Creature vocal timbre is generated from a coarse, bounded phenotype
## signature so genetic variation is audible without unbounded stream caching.
func play_creature_vocalization(kind: StringName, phenotype: Dictionary, call_state: StringName, position: Vector3) -> int:
	if not _is_finite_audio_position(position):
		return -1
	var event_id: StringName = &"SFX/Creature/Predator_Growl" if kind == &"predator" else &"SFX/Creature/Grazer_Call"
	if kind != &"predator" and call_state == &"alert":
		event_id = &"SFX/Creature/Grazer_Alert"
	elif kind != &"predator" and call_state == &"flee":
		event_id = &"SFX/Creature/Grazer_Flee"
	var spec: Dictionary = EVENTS[event_id]
	var variant := randi() % int(spec.get("variants", 1))
	var thermal_band := 1 if float(phenotype.get("thermal", 0.5)) >= 0.5 else 0
	var moisture_band := 1 if float(phenotype.get("moisture", 0.5)) >= 0.5 else 0
	var mobility_band := 1 if float(phenotype.get("mobility", 0.5)) >= 0.5 else 0
	var resilience_band := 1 if float(phenotype.get("resilience", 0.5)) >= 0.5 else 0
	var phenotype_key := "%d%d%d%d" % [thermal_band, moisture_band, mobility_band, resilience_band]
	var cache_key := "creature_call|%s|%s|%s|%d" % [String(kind), String(call_state), phenotype_key, variant]
	var stream: AudioStreamWAV = _stream_cache.get(cache_key)
	if stream == null:
		var profile := {
			"thermal": float(thermal_band),
			"moisture": float(moisture_band),
			"mobility": float(mobility_band),
			"resilience": float(resilience_band),
		}
		stream = Synth.creature_call(kind, variant, profile, call_state)
		if stream != null:
			_stream_cache[cache_key] = stream
	if stream == null:
		return -1
	var voice := _acquire_voice(event_id, spec, true)
	if voice.is_empty():
		return -1
	voice["source_position"] = position
	var player := voice["player"] as AudioStreamPlayer3D
	player.stream = stream
	player.bus = String(spec.get("bus", BUS_SFX))
	player.volume_db = float(spec.get("volume_db", -9.0))
	player.pitch_scale = randf_range(0.97, 1.03)
	player.global_position = _listener_relative_audio_position(position)
	player.max_distance = float(spec.get("max_distance", 26.0))
	player.unit_size = 3.0
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	player.panning_strength = 1.0
	player.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
	player.max_polyphony = 1
	_queue_occlusion_check(voice["id"], player)
	player.play()
	_total_plays += 1
	return int(voice["id"])

## Convenience for non-spatial events (UI, player-local feedback).
func play_2d(event_id: StringName, pitch := 1.0, volume_offset_db := 0.0) -> int:
	return play(event_id, Vector3.ZERO, pitch, volume_offset_db)

## Stop a looping voice previously returned by `play`.
func stop_voice(voice_id: int, fade := 0.15) -> void:
	for i in range(_voices.size()):
		if int(_voices[i]["id"]) == voice_id:
			var player: Node = _voices[i]["player"]
			if player is AudioStreamPlayer3D:
				(player as AudioStreamPlayer3D).stop()
			elif player is AudioStreamPlayer:
				(player as AudioStreamPlayer).stop()
			_voices.remove_at(i)
			return

## Play a looping event and return its voice id so it can be stopped later.
func play_loop(event_id: StringName, position := Vector3.ZERO) -> int:
	return play(event_id, position)

# ---------------------------------------------------------------------------
# Public API — parameters
# ---------------------------------------------------------------------------

## Push a gameplay parameter. Values are smoothed toward the target each frame.
func set_parameter(parameter: StringName, value: float) -> void:
	_parameter_targets[parameter] = value
	if not _parameters.has(parameter):
		_parameters[parameter] = value
	# A direct Tension push (scan focus, creature proximity) raises a decaying
	# floor so the aggregated combat threat can never be undercut by it.
	if parameter == &"Tension":
		_tension_floor = maxf(_tension_floor, clampf(value, 0.0, 1.0))

func get_parameter(parameter: StringName) -> float:
	return float(_parameters.get(parameter, 0.0))

## Set the current biome. Drives the ambience bed and the reverb zone.
func set_biome(biome: StringName) -> void:
	if biome == _active_ambience:
		return
	var first := not _biome_initialized
	_biome_initialized = true
	_active_ambience = biome
	_apply_reverb_zone(BIOME_REVERB.get(biome, &"outdoor"))
	_crossfade_ambience(biome)
	# A short sting confirms the transition; suppressed on the initial biome.
	if not first:
		play_2d(&"UI/Biome_Transition")

## Set the music section. The switch is quantised to the next bar boundary.
func set_music_section(section: StringName) -> void:
	if not MUSIC_SECTIONS.has(section):
		return
	_pending_section = section

func get_music_section() -> StringName:
	return _active_section

func get_reverb_zone() -> StringName:
	return _current_reverb_zone

# ---------------------------------------------------------------------------
# Voice management
# ---------------------------------------------------------------------------

func _acquire_voice(event_id: StringName, spec: Dictionary, is_spatial: bool) -> Dictionary:
	_prune_finished_voices()
	var max_voices := int(spec.get("max_voices", 4))
	if _count_voices_for_event(event_id) >= max_voices:
		if not _steal_for_event(event_id, spec):
			return {}
	if _voices.size() >= _voice_limit:
		if not _steal_global(spec):
			return {}
	var player := _create_player(is_spatial)
	if player == null:
		return {}
	var voice := {
		"id": _next_voice_id(),
		"event": event_id,
		"player": player,
		"priority": int(spec.get("priority", PRIORITY_CREATURE)),
		"steal": spec.get("steal", STEAL_OLDEST),
		"started": Time.get_ticks_msec(),
		"spatial": is_spatial,
		"occlusion_timer": OCCLUSION_REFRESH_INTERVAL,
	}
	_voices.append(voice)
	return voice

var _voice_serial := 0

func _next_voice_id() -> int:
	_voice_serial += 1
	return _voice_serial

func _create_player(is_spatial: bool) -> Node:
	if is_spatial:
		var player_3d := AudioStreamPlayer3D.new()
		player_3d.name = "Voice3D_%d" % _next_voice_id()
		add_child(player_3d)
		return player_3d
	var player := AudioStreamPlayer.new()
	player.name = "Voice2D_%d" % _next_voice_id()
	add_child(player)
	return player

func _prune_finished_voices() -> void:
	var kept: Array[Dictionary] = []
	for voice in _voices:
		var player: Node = voice["player"]
		if not is_instance_valid(player):
			continue
		var playing := false
		if player is AudioStreamPlayer3D:
			playing = (player as AudioStreamPlayer3D).playing
		elif player is AudioStreamPlayer:
			playing = (player as AudioStreamPlayer).playing
		if playing:
			kept.append(voice)
		else:
			player.queue_free()
	_voices = kept

func _count_voices_for_event(event_id: StringName) -> int:
	var count := 0
	for voice in _voices:
		if voice["event"] == event_id:
			count += 1
	return count

## Higher value = more stealable. The mode decides what "least important" means.
func _stealability(voice: Dictionary, mode: StringName) -> float:
	var player: Node = voice["player"]
	match mode:
		STEAL_QUIETEST:
			var db := 0.0
			if player is AudioStreamPlayer3D:
				db = (player as AudioStreamPlayer3D).volume_db
			elif player is AudioStreamPlayer:
				db = (player as AudioStreamPlayer).volume_db
			return -db
		STEAL_FARTHEST:
			var listener := _get_listener()
			if player is AudioStreamPlayer3D and listener != null:
				return _wrapped_audio_distance(listener.global_position, (player as AudioStreamPlayer3D).global_position)
			return 0.0
		_:
			return -float(voice["started"])

func _steal_for_event(event_id: StringName, spec: Dictionary) -> bool:
	var mode: StringName = spec.get("steal", STEAL_OLDEST)
	if mode == STEAL_NEVER:
		return false
	var candidate := -1
	var candidate_score := -INF
	for i in range(_voices.size()):
		if _voices[i]["event"] != event_id:
			continue
		var score := _stealability(_voices[i], mode)
		if score > candidate_score:
			candidate_score = score
			candidate = i
	if candidate < 0:
		return false
	_release_voice(candidate)
	_total_steals += 1
	return true

func _steal_global(spec: Dictionary) -> bool:
	var incoming_priority := int(spec.get("priority", PRIORITY_CREATURE))
	var candidate := -1
	var candidate_priority := -1
	var candidate_age := INF
	for i in range(_voices.size()):
		var voice := _voices[i]
		var priority := int(voice["priority"])
		# Never steal a sound that is at least as important as the incoming one,
		# and never steal UI or player-critical voices.
		if priority < incoming_priority or priority == PRIORITY_UI:
			continue
		var age := float(voice["started"])
		if priority > candidate_priority or (priority == candidate_priority and age < candidate_age):
			candidate_priority = priority
			candidate_age = age
			candidate = i
	if candidate < 0:
		return false
	_release_voice(candidate)
	_total_steals += 1
	return true

func _release_voice(index: int) -> void:
	if index < 0 or index >= _voices.size():
		return
	var player: Node = _voices[index]["player"]
	if is_instance_valid(player):
		if player is AudioStreamPlayer3D:
			(player as AudioStreamPlayer3D).stop()
		elif player is AudioStreamPlayer:
			(player as AudioStreamPlayer).stop()
		player.queue_free()
	_voices.remove_at(index)

# ---------------------------------------------------------------------------
# Occlusion
# ---------------------------------------------------------------------------

func _queue_occlusion_check(voice_id: int, player: AudioStreamPlayer3D) -> void:
	if voice_id <= 0 or not is_instance_valid(player):
		return
	# A voice may be queued by more than one update before the ray budget
	# reaches it. Keep only the newest pending check for that voice.
	for index in range(_occlusion_queue.size() - 1, -1, -1):
		if int(_occlusion_queue[index].get("id", -1)) == voice_id:
			_occlusion_queue[index] = {"id": voice_id, "player": player}
			return
	_occlusion_queue.append({"id": voice_id, "player": player})

func _is_voice_active(voice_id: int, player: AudioStreamPlayer3D) -> bool:
	if voice_id <= 0 or not is_instance_valid(player):
		return false
	for voice in _voices:
		if int(voice.get("id", -1)) == voice_id and voice.get("player") == player:
			return true
	return false

## Keep active spatial events on the nearest periodic image of their source.
## The voice pool is bounded, so this update has a strict upper bound per frame.
func _reproject_spatial_voices() -> void:
	for voice in _voices:
		if not bool(voice.get("spatial", false)):
			continue
		var player: Node = voice.get("player")
		if not is_instance_valid(player) or not (player is AudioStreamPlayer3D) or not player.playing:
			continue
		var source_position = voice.get("source_position")
		if source_position is Vector3 and _is_finite_audio_position(source_position):
			(player as AudioStreamPlayer3D).global_position = _listener_relative_audio_position(source_position)

## Recheck active spatial voices periodically so moving listeners and sources
## do not retain an obsolete obstruction state. Queue size remains voice-bounded.
func _queue_periodic_occlusion_checks(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	for voice in _voices:
		if not bool(voice.get("spatial", false)):
			continue
		var player_value: Variant = voice.get("player")
		if not is_instance_valid(player_value):
			continue
		var player := player_value as AudioStreamPlayer3D
		if player == null or not player.playing:
			continue
		var timer := float(voice.get("occlusion_timer", OCCLUSION_REFRESH_INTERVAL)) - delta
		if timer <= 0.0:
			_queue_occlusion_check(int(voice.get("id", -1)), player)
			timer = OCCLUSION_REFRESH_INTERVAL
		voice["occlusion_timer"] = timer

func _process_occlusion() -> void:
	_occlusion_raycasts_this_frame = 0
	if _occlusion_queue.is_empty():
		return
	var listener := _get_listener()
	if listener == null:
		_occlusion_queue.clear()
		return
	var world := listener.get_world_3d()
	if world == null:
		_occlusion_queue.clear()
		return
	var space := world.direct_space_state
	var remaining: Array[Dictionary] = []
	for entry in _occlusion_queue:
		var voice_id := int(entry.get("id", -1))
		var player_value: Variant = entry.get("player")
		if not is_instance_valid(player_value):
			continue
		var player := player_value as AudioStreamPlayer3D
		if player == null:
			continue
		# Voice nodes are pooled and can be stolen/reused while a ray waits in
		# the bounded queue. Never apply an old result to a newer voice.
		if not _is_voice_active(voice_id, player) or not player.playing:
			continue
		# Three short parallel probes estimate partial obstruction around the
		# listener's centre line. Reserve the complete fan before starting so the
		# per-frame physics-query budget is never exceeded mid-sample.
		if _occlusion_raycasts_this_frame + OCCLUSION_PROBE_COUNT > MAX_OCCLUSION_RAYS_PER_FRAME:
			remaining.append(entry)
			continue
		var right := listener.global_basis.x.normalized()
		var up := listener.global_basis.y.normalized()
		var offsets: Array[Vector3] = [Vector3.ZERO, right * 0.14, up * 0.14]
		var blocked_probes := 0
		for offset in offsets:
			var query := PhysicsRayQueryParameters3D.create(listener.global_position + offset, player.global_position + offset)
			query.collision_mask = 1
			query.hit_from_inside = false
			if not space.intersect_ray(query).is_empty():
				blocked_probes += 1
		_occlusion_raycasts_this_frame += OCCLUSION_PROBE_COUNT
		if blocked_probes == 0:
			player.bus = String(BUS_SFX)
		elif blocked_probes == OCCLUSION_PROBE_COUNT:
			player.bus = String(BUS_SFX_OCCLUDED_HEAVY)
		else:
			player.bus = String(BUS_SFX_OCCLUDED_MID)
	_occlusion_queue = remaining

func _is_finite_audio_position(position: Vector3) -> bool:
	return is_finite(position.x) and is_finite(position.y) and is_finite(position.z)

func _listener_relative_audio_position(position: Vector3) -> Vector3:
	var listener := _get_listener()
	if listener == null:
		return position
	var world := _get_planetary_world()
	if world != null and world.has_method("wrapped_delta"):
		var wrapped_delta: Vector3 = world.call("wrapped_delta", listener.global_position, position)
		return listener.global_position + wrapped_delta
	return position

func _get_planetary_world() -> Node:
	if _planetary_world != null and is_instance_valid(_planetary_world) and _planetary_world.is_inside_tree():
		return _planetary_world
	_planetary_world = get_tree().get_first_node_in_group("planetary_world")
	return _planetary_world

func _wrapped_audio_distance(from_position: Vector3, to_position: Vector3) -> float:
	var world := _get_planetary_world()
	if world != null and world.has_method("wrapped_distance"):
		return float(world.call("wrapped_distance", from_position, to_position))
	return from_position.distance_to(to_position)

func _get_listener() -> Node3D:
	if _listener != null and is_instance_valid(_listener) and _listener.is_inside_tree():
		return _listener
	_listener = null
	var viewport := get_viewport()
	if viewport != null:
		var camera := viewport.get_camera_3d()
		if camera != null and is_instance_valid(camera) and camera.is_inside_tree():
			_listener = camera
			return _listener
	return null

# ---------------------------------------------------------------------------
# Ambience
# ---------------------------------------------------------------------------

func _crossfade_ambience(biome: StringName) -> void:
	var stream := Synth.ambience_bed(biome)
	var player: AudioStreamPlayer = _ambience_players.get(biome, null)
	if player == null:
		player = AudioStreamPlayer.new()
		player.name = "Ambience_%s" % String(biome)
		player.bus = String(BUS_AMBIENCE)
		player.stream = stream
		player.volume_db = -60.0
		add_child(player)
		player.play()
		_ambience_players[biome] = player
	for key in _ambience_players:
		var other: AudioStreamPlayer = _ambience_players[key]
		var target := -8.0 if key == biome else -60.0
		var tween := create_tween()
		tween.tween_property(other, "volume_db", target, 1.5)

# ---------------------------------------------------------------------------
# Adaptive music
# ---------------------------------------------------------------------------

func _build_music() -> void:
	_night_player = AudioStreamPlayer.new()
	_night_player.name = "Ambience_Night"
	_night_player.bus = String(BUS_AMBIENCE)
	_night_player.stream = Synth.ambience_bed(&"night")
	_night_player.volume_db = -60.0
	add_child(_night_player)
	_night_player.play()
	for section in MUSIC_SECTIONS:
		for stem in MUSIC_STEMS:
			var player := AudioStreamPlayer.new()
			player.name = "Music_%s_%s" % [String(stem), String(section)]
			player.bus = String(BUS_MUSIC)
			player.stream = Synth.music_stem(stem, section)
			player.volume_db = -60.0
			add_child(player)
			_music_players["%s:%s" % [String(stem), String(section)]] = player

func start_music() -> void:
	if _music_started:
		return
	_music_started = true
	_music_time = 0.0
	for key in _music_players:
		var player: AudioStreamPlayer = _music_players[key]
		player.play()
	_update_music_mix(0.0)

func stop_music() -> void:
	_music_started = false
	for key in _music_players:
		var player: AudioStreamPlayer = _music_players[key]
		player.stop()

func _process_music(delta: float) -> void:
	if not _music_started:
		return
	var bar := Synth.bar_seconds()
	var previous := _music_time
	_music_time = fmod(_music_time + delta, bar * float(Synth.MUSIC_BARS))
	# Quantise the section switch to the bar boundary.
	if _pending_section != _active_section and _crossed_bar(previous, _music_time, bar):
		_active_section = _pending_section
	_update_music_mix(delta)

func _crossed_bar(previous: float, current: float, bar: float) -> bool:
	var prev_bar := int(floor(previous / bar))
	var curr_bar := int(floor(current / bar))
	return curr_bar != prev_bar

func _update_music_mix(delta: float) -> void:
	var tension := clampf(get_parameter(&"Tension"), 0.0, 1.0)
	var time_of_day := clampf(get_parameter(&"TimeOfDay"), 0.0, 1.0)
	# Night slightly ducks the pad and lifts the shimmer stems for a colder feel.
	var night := 1.0 - clampf(1.0 - abs(time_of_day - 0.32) / 0.35, 0.0, 1.0)
	for stem in MUSIC_STEMS:
		var gate := float(STEM_TENSION_GATE.get(stem, 0.0))
		var base_db := float(STEM_BASE_DB.get(stem, -14.0))
		var target_db := -60.0
		if tension >= gate:
			var blend := clampf((tension - gate) / maxf(0.25, 1.0 - gate), 0.0, 1.0)
			target_db = base_db + (1.0 - blend) * -18.0
		if stem == &"pad":
			target_db -= night * 3.0
		var active_key := "%s:%s" % [String(stem), String(_active_section)]
		var pending_key := "%s:%s" % [String(stem), String(_pending_section)]
		var active_player: AudioStreamPlayer = _music_players.get(active_key, null)
		var pending_player: AudioStreamPlayer = _music_players.get(pending_key, null)
		if active_player != null:
			active_player.volume_db = lerpf(active_player.volume_db, target_db, clampf(delta * 2.0, 0.0, 1.0))
		if pending_player != null and pending_player != active_player:
			pending_player.volume_db = lerpf(pending_player.volume_db, -60.0, clampf(delta * 2.0, 0.0, 1.0))

# ---------------------------------------------------------------------------
# Stream cache
# ---------------------------------------------------------------------------

func _get_stream(event_id: StringName, variant: int) -> AudioStreamWAV:
	var key := "%s|%d" % [String(event_id), variant]
	if _stream_cache.has(key):
		return _stream_cache[key]
	var stream := _build_stream(event_id, variant)
	if stream != null:
		_stream_cache[key] = stream
	return stream

func _build_stream(event_id: StringName, variant: int) -> AudioStreamWAV:
	match event_id:
		&"SFX/Player/Footstep_Grass":
			return Synth.footstep(&"grass", variant)
		&"SFX/Player/Footstep_Stone":
			return Synth.footstep(&"stone", variant)
		&"SFX/Player/Footstep_Water":
			return Synth.footstep(&"water", variant)
		&"SFX/Player/Footstep_Metal":
			return Synth.footstep(&"metal", variant)
		&"SFX/Player/Jump":
			return Synth.jump()
		&"SFX/Player/Land":
			return Synth.land(0.8)
		&"SFX/Player/Glide_Loop":
			return Synth.glide_loop()
		&"SFX/Player/Breath_Exhale":
			return Synth.breath(true)
		&"SFX/Player/Breath_Inhale":
			return Synth.breath(false)
		&"SFX/Expedition/Scan_Ping":
			return Synth.scan_ping()
		&"SFX/Expedition/Scan_Loop":
			return Synth.scan_loop()
		&"SFX/Expedition/Sample_Loop":
			return Synth.sample_loop()
		&"SFX/Expedition/Scan_Complete":
			return Synth.scan_complete(0.8)
		&"SFX/Expedition/Sample_Complete":
			return Synth.sample_complete()
		&"SFX/Expedition/Splice_Unlock":
			return Synth.splice_unlock()
		&"SFX/Expedition/Inventory_Full":
			return Synth.inventory_full()
		&"SFX/Creature/Grazer_Call":
			return Synth.creature_call(&"grazer", variant)
		&"SFX/Creature/Grazer_Alert":
			return Synth.creature_alert()
		&"SFX/Creature/Grazer_Flee":
			return Synth.creature_flee()
		&"SFX/Creature/Moth_Flutter":
			return Synth.moth_flutter()
		&"SFX/Creature/Fungus_Puff":
			return Synth.creature_call(&"fungus", variant)
		&"SFX/Structure/Beacon_Hum":
			return Synth.beacon_hum()
		&"SFX/Structure/Beacon_Activate":
			return Synth.beacon_activate()
		&"UI/Click":
			return Synth.ui_click()
		&"UI/Confirm":
			return Synth.ui_confirm()
		&"UI/Warning":
			return Synth.ui_warning()
		&"UI/Notify":
			return Synth.ui_notify()
		&"UI/Map_Open":
			return Synth.map_open()
		&"UI/Camera_Toggle":
			return Synth.camera_toggle()
		&"UI/Save":
			return Synth.save_chime()
		&"UI/Load":
			return Synth.load_chime()
		&"UI/Biome_Transition":
			return Synth.biome_transition()
		_:
			return null

# ---------------------------------------------------------------------------
# Event bus reactions
# ---------------------------------------------------------------------------

func _on_scan_started(_target_id: StringName) -> void:
	play_2d(&"SFX/Expedition/Scan_Ping")
	play_2d(&"SFX/Expedition/Scan_Loop")

func _on_scan_completed(_target_id: StringName, quality: float) -> void:
	play_2d(&"SFX/Expedition/Scan_Complete", 1.0 + quality * 0.15)
	set_parameter(&"Tension", maxf(get_parameter(&"Tension"), 0.45))

func _on_sample_started(_target_id: StringName) -> void:
	play_2d(&"SFX/Expedition/Sample_Loop")

func _on_sample_completed(_target_id: StringName, _item_id: StringName, _quality: float) -> void:
	play_2d(&"SFX/Expedition/Sample_Complete")

func _on_sample_cancelled(_target_id: StringName) -> void:
	play_2d(&"UI/Click")

func _on_inventory_changed(_snapshot: Dictionary) -> void:
	play_2d(&"UI/Notify")

func _on_structure_placed(_structure_id: StringName) -> void:
	play_2d(&"UI/Confirm")

func _on_notification(_message: String, severity: StringName) -> void:
	match severity:
		&"warning":
			play_2d(&"UI/Warning")
		&"success":
			play_2d(&"UI/Confirm")
		_:
			play_2d(&"UI/Notify")

func _on_save_completed(success: bool) -> void:
	play_2d(&"UI/Save" if success else &"UI/Warning")

func _on_load_completed(success: bool) -> void:
	play_2d(&"UI/Load" if success else &"UI/Warning")

func _on_ui_sound_requested(event_id: StringName) -> void:
	play_2d(event_id)

func _on_threat_changed(level: float, in_combat: bool) -> void:
	set_parameter(&"Tension", clampf(level, 0.0, 1.0))
	if in_combat:
		if _pending_section != &"combat":
			_section_before_combat = _pending_section
		set_music_section(&"combat")
	elif _pending_section == &"combat":
		set_music_section(_section_before_combat)

func _on_time_of_day_changed(normalized: float, _label: String) -> void:
	set_parameter(&"TimeOfDay", clampf(normalized, 0.0, 1.0))

func _on_habitat_changed(biome: StringName, _profile: Dictionary) -> void:
	set_biome(biome)

# ---------------------------------------------------------------------------
# Frame loop
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	_smooth_parameters(delta)
	_reproject_spatial_voices()
	_queue_periodic_occlusion_checks(delta)
	_process_occlusion()
	_process_music(delta)
	_poll_world_state(delta)
	_process_ambient_life(delta)

## Reads the authoritative world state (biome, time of day) from GameState so
## the ambience bed, reverb zone and music mix follow the world without any
## world script needing to know the audio system exists.
func _poll_world_state(delta: float) -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		return
	var biome = game_state.get("current_biome")
	if biome != null and biome != _active_ambience:
		set_biome(biome)
	var time = game_state.get("time_of_day")
	if time != null:
		set_parameter(&"TimeOfDay", float(time))
	# Aggregated combat threat is the authoritative Tension source; the decaying
	# floor keeps short gameplay pushes (scan focus) from being stomped.
	_tension_floor = maxf(_tension_floor - delta * 0.25, 0.0)
	var threat := 0.0
	var threat_value = game_state.get("threat_level")
	if threat_value != null:
		threat = float(threat_value)
	_parameter_targets[&"Tension"] = maxf(threat, _tension_floor)
	_update_night_ambience(float(time) if time != null else 0.25)

## Fade a dedicated night bed in as the world darkens, independent of biome.
func _update_night_ambience(time_of_day: float) -> void:
	if _night_player == null:
		return
	var night := clampf(1.0 - abs(time_of_day - 0.32) / 0.35, 0.0, 1.0)
	var target := -60.0 if night > 0.35 else lerpf(-60.0, -14.0, (0.35 - night) / 0.35)
	_night_player.volume_db = lerpf(_night_player.volume_db, target, 0.05)

## Occasional diegetic creature calls drawn from the active habitat palette, so
## the field breathes with life without any creature node being present.
func _process_ambient_life(delta: float) -> void:
	var habitat := get_node_or_null("/root/Habitat")
	if habitat == null:
		return
	_ambient_call_timer -= delta
	if _ambient_call_timer > 0.0:
		return
	var density := float(habitat.call("get_creature_density", _active_ambience))
	var interval: Vector2 = habitat.call("get_ambient_call_interval", _active_ambience)
	_ambient_call_timer = randf_range(interval.x, interval.y) / maxf(density, 0.15)
	var palette: Array = habitat.call("get_creature_palette", _active_ambience)
	if palette.is_empty():
		return
	var listener := _get_listener()
	if listener == null:
		return
	var kind: StringName = palette[randi() % palette.size()]
	var angle := randf_range(0.0, TAU)
	var distance := randf_range(8.0, 20.0)
	var position := listener.global_position + Vector3(cos(angle) * distance, randf_range(0.5, 3.0), sin(angle) * distance)
	match kind:
		&"grazer":
			play(&"SFX/Creature/Grazer_Call", position, randf_range(0.9, 1.1))
		&"moth":
			play(&"SFX/Creature/Moth_Flutter", position, randf_range(0.92, 1.12))
		&"fungus":
			play(&"SFX/Creature/Fungus_Puff", position, randf_range(0.9, 1.1))

func _smooth_parameters(delta: float) -> void:
	var rate := clampf(delta * 3.0, 0.0, 1.0)
	for key in _parameter_targets:
		var current := float(_parameters.get(key, 0.0))
		var target := float(_parameter_targets[key])
		_parameters[key] = lerpf(current, target, rate)

# ---------------------------------------------------------------------------
# Diagnostics
# ---------------------------------------------------------------------------

func set_diagnostics_enabled(enabled: bool) -> void:
	_diagnostics_enabled = enabled

func is_diagnostics_enabled() -> bool:
	return _diagnostics_enabled

func get_diagnostics() -> Dictionary:
	_prune_finished_voices()
	var active_3d := 0
	var active_2d := 0
	for voice in _voices:
		if bool(voice["spatial"]):
			active_3d += 1
		else:
			active_2d += 1
	return {
		"active_voices": _voices.size(),
		"active_3d": active_3d,
		"active_2d": active_2d,
		"voice_limit": _voice_limit,
		"total_plays": _total_plays,
		"total_steals": _total_steals,
		"reverb_zone": String(_current_reverb_zone),
		"biome": String(_active_ambience),
		"music_section": String(_active_section),
		"in_combat": _pending_section == &"combat",
		"tension": get_parameter(&"Tension"),
		"time_of_day": get_parameter(&"TimeOfDay"),
		"stamina": get_parameter(&"Stamina"),
		"cached_streams": _stream_cache.size(),
		"last_error": _last_play_error,
	}

## Headless-safe self test used by the automated suite.
func run_self_test() -> Dictionary:
	var failures: Array[String] = []
	if AudioServer.get_bus_index(BUS_SFX) < 0:
		failures.append("SFX bus missing")
	if AudioServer.get_bus_index(BUS_MUSIC) < 0:
		failures.append("Music bus missing")
	if AudioServer.get_bus_index(BUS_WORLD_REVERB) < 0:
		failures.append("World_Reverb bus missing")
	if _music_players.size() != MUSIC_STEMS.size() * MUSIC_SECTIONS.size():
		failures.append("Music stem count mismatch")
	for event_id in EVENTS:
		var spec: Dictionary = EVENTS[event_id]
		if not spec.has("bus") or not spec.has("priority") or not spec.has("max_voices") or not spec.has("steal"):
			failures.append("Event missing budget fields: %s" % String(event_id))
		if _build_stream(event_id, 0) == null:
			failures.append("Event has no stream generator: %s" % String(event_id))
	return {"passed": failures.is_empty(), "failures": failures, "event_count": EVENTS.size()}
