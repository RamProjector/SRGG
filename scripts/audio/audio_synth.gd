class_name SeedriftAudioSynth
extends RefCounted
## Deterministic procedural synthesis for Seedrift's zero-asset audio bed.
##
## Every buffer is generated as 16-bit mono PCM at runtime, so the vertical
## slice ships with a complete soundscape without importing a single audio
## file. This is deliberate: the project already generates its terrain, props,
## creatures and UI art procedurally, and procedural audio keeps the repository
## small, the mix deterministic, and the memory budget predictable.
##
## All generators are pure static functions so they can be unit-tested headless
## without an audio device.

const PhysicalMaterials := preload("res://scripts/world/physical_material_library.gd")

const DEFAULT_RATE := 22050
const AMBIENCE_RATE := 16000
const MUSIC_RATE := 22050

## Adaptive music grid. 84 BPM in 4/4 keeps the exploration bed calm while
## still giving the percussion layer a clear pulse to lock transitions to.
const BPM := 84.0
const BEATS_PER_BAR := 4
const MUSIC_BARS := 2

# ---------------------------------------------------------------------------
# Grid helpers
# ---------------------------------------------------------------------------

static func beat_seconds() -> float:
	return 60.0 / BPM


static func bar_seconds() -> float:
	return beat_seconds() * float(BEATS_PER_BAR)


static func music_loop_seconds() -> float:
	return bar_seconds() * float(MUSIC_BARS)


# ---------------------------------------------------------------------------
# Buffer plumbing
# ---------------------------------------------------------------------------

static func _to_stream(samples: PackedFloat32Array, rate: int, loop: bool) -> AudioStreamWAV:
	var count := samples.size()
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var s: float = clampf(samples[i], -1.0, 1.0)
		var v := int(round(s * 32767.0))
		if v < 0:
			v += 65536
		bytes[i * 2] = v & 0xFF
		bytes[i * 2 + 1] = (v >> 8) & 0xFF
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = bytes
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = count
	else:
		stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	return stream


static func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


static func _blank(count: int) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(count)
	return samples


## Soft-clip so layered procedural sources never hard-clip the bus.
static func _soft_clip(x: float) -> float:
	return tanh(x * 1.15) * 0.92


# ---------------------------------------------------------------------------
# One-shot SFX
# ---------------------------------------------------------------------------

static func footstep(surface: StringName, variant: int, impact_strength: float = 1.0) -> AudioStreamWAV:
	var material_id := surface
	match surface:
		&"grass":
			material_id = &"organic"
		&"stone":
			material_id = &"stone"
		&"water":
			material_id = &"water"
		&"metal":
			material_id = &"metal"
	var profile := PhysicalMaterials.get_profile(material_id)
	var rate := DEFAULT_RATE
	var dur := 0.28
	var count := int(dur * rate)
	var samples := _blank(count)
	var rng := _rng(7000 + variant * 131 + String(material_id).hash())
	var density := clampf(float(profile.get("density", 1500.0)), 100.0, 10000.0)
	var density_factor := clampf(density / 2650.0, 0.2, 3.0)
	var hardness := clampf(float(profile.get("hardness", 0.3)), 0.0, 1.0)
	var roughness := clampf(float(profile.get("roughness", 0.5)), 0.0, 1.0)
	var porosity := clampf(float(profile.get("porosity", 0.3)), 0.0, 1.0)
	var elasticity := clampf(float(profile.get("elasticity", 0.2)), 0.0, 1.0)
	var damping := clampf(float(profile.get("damping", 0.5)), 0.0, 1.0)
	var grain_size := clampf(float(profile.get("grain_size", 0.3)), 0.0, 1.0)
	var friction := clampf(float(profile.get("friction", 0.6)), 0.0, 1.0)
	var water_content := clampf(float(profile.get("water_content", 0.0)), 0.0, 1.0)
	var resonance := clampf(float(profile.get("resonance_hz", 120.0)), 35.0, 1200.0)
	var tone_freq := resonance * lerpf(0.72, 1.18, hardness) / sqrt(density_factor)
	var noise_amt := clampf(roughness * 0.48 + porosity * 0.28 + grain_size * 0.22 + water_content * 0.12, 0.04, 1.0)
	var decay := 9.0 + damping * 34.0 + hardness * 7.0
	var lp_amount := clampf(0.10 + roughness * 0.52 + grain_size * 0.18 - hardness * 0.16, 0.04, 0.9)
	var impact := clampf(impact_strength, 0.15, 1.5)
	var lp := 0.0
	var body_gain := (0.28 + elasticity * 0.38 + hardness * 0.18) * lerpf(0.82, 1.16, clampf(density_factor / 2.5, 0.0, 1.0))
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-decay * t)
		var body: float = sin(TAU * tone_freq * t) * body_gain
		var overtone: float = sin(TAU * tone_freq * (1.0 + elasticity * 1.7) * t) * elasticity * 0.16
		var n: float = rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, n, lp_amount)
		var scrape: float = (rng.randf_range(-1.0, 1.0) * roughness * friction) * exp(-decay * 2.2 * t)
		samples[i] = _soft_clip((body + overtone + lp * noise_amt + scrape * 0.16) * env * impact * 0.68)
	return _to_stream(samples, rate, false)

static func impact(material_id: StringName, impulse: float, variant: int = 0) -> AudioStreamWAV:
	var profile := PhysicalMaterials.get_profile(material_id)
	var rate := DEFAULT_RATE
	var dur := 0.46
	var count := int(dur * rate)
	var samples := _blank(count)
	var rng := _rng(18211 + variant * 173 + String(material_id).hash())
	var density := clampf(float(profile.get("density", 1500.0)), 100.0, 10000.0)
	var density_factor := clampf(density / 2650.0, 0.2, 3.0)
	var hardness := clampf(float(profile.get("hardness", 0.3)), 0.0, 1.0)
	var elasticity := clampf(float(profile.get("elasticity", 0.2)), 0.0, 1.0)
	var damping := clampf(float(profile.get("damping", 0.5)), 0.0, 1.0)
	var roughness := clampf(float(profile.get("roughness", 0.5)), 0.0, 1.0)
	var porosity := clampf(float(profile.get("porosity", 0.3)), 0.0, 1.0)
	var water_content := clampf(float(profile.get("water_content", 0.0)), 0.0, 1.0)
	var resonance := clampf(float(profile.get("resonance_hz", 120.0)), 35.0, 1200.0)
	var strength := clampf(impulse / 8.0, 0.18, 1.8)
	var tone_hz := resonance * lerpf(0.75, 1.45, hardness) / sqrt(density_factor)
	var tone_decay := 7.0 + damping * 27.0
	var noise_decay := 24.0 + porosity * 22.0
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(rate)
		var body_env: float = exp(-tone_decay * t)
		var transient_env: float = exp(-noise_decay * t)
		var body: float = sin(TAU * tone_hz * t) * (0.22 + elasticity * 0.42) * lerpf(0.82, 1.18, clampf(density_factor / 2.5, 0.0, 1.0))
		var overtone: float = sin(TAU * tone_hz * (1.5 + elasticity) * t) * hardness * 0.18
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), clampf(0.08 + roughness * 0.5, 0.04, 0.8))
		var transient: float = rng.randf_range(-1.0, 1.0) * (0.2 + porosity * 0.38 + water_content * 0.32)
		var low_thump: float = sin(TAU * (42.0 + resonance * 0.12) * t) * exp(-18.0 * t) * 0.22
		samples[i] = _soft_clip((body + overtone) * body_env * strength + (transient + lp * 0.35) * transient_env * strength + low_thump * strength)
	return _to_stream(samples, rate, false)


static func fluid_splash(impact: float, variant: int = 0) -> AudioStreamWAV:
	var water_profile := PhysicalMaterials.get_profile(&"water")
	var rate := DEFAULT_RATE
	var dur := 0.38
	var count := int(dur * rate)
	var samples := _blank(count)
	var rng := _rng(29173 + variant * 211)
	var strength := clampf(impact, 0.15, 1.5)
	var damping := clampf(float(water_profile.get("damping", 0.94)), 0.0, 1.0)
	var lp := 0.0
	var hp := 0.0
	var previous_noise := 0.0
	for i in range(count):
		var t := float(i) / float(rate)
		var envelope: float = exp(-(18.0 + damping * 12.0) * t)
		var noise := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, noise, 0.22)
		hp = noise - previous_noise
		previous_noise = noise
		var droplet_frequency := 420.0 + rng.randf_range(0.0, 980.0)
		var droplet := sin(TAU * droplet_frequency * t) * exp(-32.0 * t)
		var body := sin(TAU * (48.0 + 22.0 * t) * t) * exp(-13.0 * t)
		var splash_noise := (hp * 0.52 + lp * 0.26) * envelope
		samples[i] = _soft_clip((splash_noise + droplet * 0.12 + body * 0.18) * strength * 0.72)
	return _to_stream(samples, rate, false)


static func jump() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.3
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-9.0 * t)
		var f: float = 180.0 + 260.0 * t
		samples[i] = _soft_clip(sin(TAU * f * t) * env * 0.5)
	return _to_stream(samples, rate, false)


static func land(impact: float) -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.36
	var count := int(dur * rate)
	var samples := _blank(count)
	var rng := _rng(4242)
	var lp := 0.0
	var strength: float = clampf(impact, 0.2, 1.0)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-14.0 * t)
		var thud: float = sin(TAU * (72.0 - 30.0 * t) * t) * 0.7
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.2)
		samples[i] = _soft_clip((thud + lp * 0.5) * env * strength)
	return _to_stream(samples, rate, false)


static func glide_loop() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 1.6
	var count := int(dur * rate)
	var samples := _blank(count)
	var rng := _rng(909)
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(rate)
		var fade: float = sin(PI * (t / dur))
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.06)
		var air: float = lp * 0.5 + sin(TAU * 320.0 * t) * 0.08
		samples[i] = _soft_clip(air * fade * 0.5)
	return _to_stream(samples, rate, true)


static func breath(exhale: bool) -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.7 if exhale else 0.5
	var count := int(dur * rate)
	var samples := _blank(count)
	var rng := _rng(31337 if exhale else 31338)
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(rate)
		var p: float = t / dur
		var env: float = sin(PI * p)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.12 if exhale else 0.2)
		samples[i] = _soft_clip(lp * env * (0.42 if exhale else 0.3))
	return _to_stream(samples, rate, false)


static func scan_ping() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.5
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-7.0 * t)
		var a: float = sin(TAU * 1180.0 * t)
		var b: float = sin(TAU * 1770.0 * t) * 0.4
		samples[i] = _soft_clip((a + b) * env * 0.4)
	return _to_stream(samples, rate, false)


static func scan_loop() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 1.0
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var wobble: float = sin(TAU * 6.0 * t) * 0.5 + 0.5
		var a: float = sin(TAU * 620.0 * t) * 0.3
		var b: float = sin(TAU * 930.0 * t) * 0.2 * wobble
		samples[i] = _soft_clip((a + b) * 0.5)
	return _to_stream(samples, rate, true)


static func sample_loop() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 1.0
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var a: float = sin(TAU * 220.0 * t) * 0.35
		var b: float = sin(TAU * 330.0 * t) * 0.22
		var trem: float = 0.7 + 0.3 * sin(TAU * 4.0 * t)
		samples[i] = _soft_clip((a + b) * trem * 0.5)
	return _to_stream(samples, rate, true)


static func scan_complete(quality: float) -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.9
	var count := int(dur * rate)
	var samples := _blank(count)
	var q: float = clampf(quality, 0.0, 1.0)
	var notes := [523.25, 659.25, 783.99, 1046.5]
	var note_count: int = 2 + int(round(q * 2.0))
	for i in range(count):
		var t := float(i) / float(rate)
		var value := 0.0
		for n in range(note_count):
			var start: float = float(n) * 0.11
			if t < start:
				continue
			var lt: float = t - start
			var env: float = exp(-6.0 * lt)
			value += sin(TAU * float(notes[n]) * lt) * env
		samples[i] = _soft_clip(value * 0.22)
	return _to_stream(samples, rate, false)


static func sample_complete() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.7
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-5.0 * t)
		var a: float = sin(TAU * 392.0 * t)
		var b: float = sin(TAU * 587.33 * t) * 0.5
		samples[i] = _soft_clip((a + b) * env * 0.3)
	return _to_stream(samples, rate, false)


static func splice_unlock() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 1.4
	var count := int(dur * rate)
	var samples := _blank(count)
	var notes := [261.63, 329.63, 392.0, 523.25, 659.25]
	for i in range(count):
		var t := float(i) / float(rate)
		var value := 0.0
		for n in range(notes.size()):
			var start: float = float(n) * 0.13
			if t < start:
				continue
			var lt: float = t - start
			var env: float = exp(-4.0 * lt)
			value += sin(TAU * float(notes[n]) * lt) * env
		samples[i] = _soft_clip(value * 0.2)
	return _to_stream(samples, rate, false)


static func ui_click() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.09
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-40.0 * t)
		samples[i] = _soft_clip(sin(TAU * 1400.0 * t) * env * 0.35)
	return _to_stream(samples, rate, false)


static func ui_confirm() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.28
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-12.0 * t)
		var f: float = 660.0 + 220.0 * t
		samples[i] = _soft_clip(sin(TAU * f * t) * env * 0.32)
	return _to_stream(samples, rate, false)


static func ui_warning() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.5
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var gate: float = 1.0 if fmod(t, 0.16) < 0.09 else 0.0
		var env: float = exp(-3.0 * t)
		samples[i] = _soft_clip(sin(TAU * 300.0 * t) * gate * env * 0.34)
	return _to_stream(samples, rate, false)


static func ui_notify() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.22
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-16.0 * t)
		samples[i] = _soft_clip(sin(TAU * 880.0 * t) * env * 0.28)
	return _to_stream(samples, rate, false)


static func beacon_hum() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 2.0
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var a: float = sin(TAU * 110.0 * t) * 0.4
		var b: float = sin(TAU * 165.0 * t) * 0.2
		var shimmer: float = sin(TAU * 3.0 * t) * 0.5 + 0.5
		samples[i] = _soft_clip((a + b * shimmer) * 0.5)
	return _to_stream(samples, rate, true)


static func beacon_activate() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 1.1
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-3.5 * t)
		var f: float = 220.0 + 440.0 * minf(t * 2.0, 1.0)
		samples[i] = _soft_clip(sin(TAU * f * t) * env * 0.3)
	return _to_stream(samples, rate, false)


static func creature_call(kind: StringName, variant: int, phenotype: Dictionary = {}, call_state: StringName = &"call") -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.6
	var count := int(dur * rate)
	var samples := _blank(count)
	var rng := _rng(5150 + variant * 97 + String(kind).hash())
	var thermal := clampf(float(phenotype.get("thermal", 0.5)), 0.0, 1.0)
	var moisture := clampf(float(phenotype.get("moisture", 0.5)), 0.0, 1.0)
	var mobility := clampf(float(phenotype.get("mobility", 0.5)), 0.0, 1.0)
	var resilience := clampf(float(phenotype.get("resilience", 0.5)), 0.0, 1.0)
	var base := 300.0
	var warble := 5.0
	match kind:
		&"grazer":
			base = 240.0
			warble = 4.0
		&"moth":
			base = 900.0
			warble = 11.0
		&"fungus":
			base = 150.0
			warble = 2.0
		_:
			pass
	base *= lerpf(0.86, 1.14, thermal)
	warble *= lerpf(0.72, 1.42, mobility)
	if call_state == &"alert":
		base *= 1.16
		warble *= 1.24
	elif call_state == &"flee":
		base *= 1.28
		warble *= 1.55
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = pow(maxf(sin(PI * (t / dur)), 0.0), lerpf(0.72, 1.25, resilience))
		var frequency := base * (1.0 + 0.12 * sin(TAU * warble * t)) + rng.randf_range(-6.0, 6.0)
		phase += TAU * frequency / float(rate)
		var breath_noise := rng.randf_range(-1.0, 1.0) * moisture * 0.055
		var amplitude := 0.24 + resilience * 0.12
		samples[i] = _soft_clip((sin(phase) * 0.3 + breath_noise) * env * amplitude)
	return _to_stream(samples, rate, false)

static func creature_alert() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.45
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-6.0 * t)
		var f: float = 420.0 + 180.0 * sin(TAU * 9.0 * t)
		samples[i] = _soft_clip(sin(TAU * f * t) * env * 0.32)
	return _to_stream(samples, rate, false)


static func creature_flee() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.5
	var count := int(dur * rate)
	var samples := _blank(count)
	var rng := _rng(777)
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-5.0 * t)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.3)
		var thump: float = sin(TAU * 90.0 * t) * 0.4
		samples[i] = _soft_clip((thump + lp * 0.4) * env * 0.5)
	return _to_stream(samples, rate, false)


static func moth_flutter() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.35
	var count := int(dur * rate)
	var samples := _blank(count)
	var rng := _rng(2024)
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = sin(PI * (t / dur))
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.5)
		samples[i] = _soft_clip(lp * env * 0.22)
	return _to_stream(samples, rate, false)


static func inventory_full() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.4
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-8.0 * t)
		var f: float = 200.0 - 60.0 * t
		samples[i] = _soft_clip(sin(TAU * f * t) * env * 0.35)
	return _to_stream(samples, rate, false)


static func save_chime() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.6
	var count := int(dur * rate)
	var samples := _blank(count)
	var notes := [587.33, 880.0]
	for i in range(count):
		var t := float(i) / float(rate)
		var value := 0.0
		for n in range(notes.size()):
			var start: float = float(n) * 0.12
			if t < start:
				continue
			var lt: float = t - start
			value += sin(TAU * float(notes[n]) * lt) * exp(-7.0 * lt)
		samples[i] = _soft_clip(value * 0.26)
	return _to_stream(samples, rate, false)


static func load_chime() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.6
	var count := int(dur * rate)
	var samples := _blank(count)
	var notes := [880.0, 587.33]
	for i in range(count):
		var t := float(i) / float(rate)
		var value := 0.0
		for n in range(notes.size()):
			var start: float = float(n) * 0.12
			if t < start:
				continue
			var lt: float = t - start
			value += sin(TAU * float(notes[n]) * lt) * exp(-7.0 * lt)
		samples[i] = _soft_clip(value * 0.26)
	return _to_stream(samples, rate, false)


static func camera_toggle() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.2
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-18.0 * t)
		var f: float = 500.0 + 700.0 * t
		samples[i] = _soft_clip(sin(TAU * f * t) * env * 0.25)
	return _to_stream(samples, rate, false)


static func map_open() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 0.45
	var count := int(dur * rate)
	var samples := _blank(count)
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = exp(-6.0 * t)
		var f: float = 300.0 + 500.0 * minf(t * 3.0, 1.0)
		samples[i] = _soft_clip(sin(TAU * f * t) * env * 0.28)
	return _to_stream(samples, rate, false)


static func biome_transition() -> AudioStreamWAV:
	var rate := DEFAULT_RATE
	var dur := 1.6
	var count := int(dur * rate)
	var samples := _blank(count)
	var rng := _rng(6060)
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(rate)
		var env: float = sin(PI * (t / dur))
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.05)
		var swell: float = sin(TAU * 180.0 * t) * 0.2
		samples[i] = _soft_clip((lp * 0.5 + swell) * env * 0.4)
	return _to_stream(samples, rate, false)


# ---------------------------------------------------------------------------
# Ambience beds (looping, one per biome)
# ---------------------------------------------------------------------------

static func ambience_bed(biome: StringName) -> AudioStreamWAV:
	var rate := AMBIENCE_RATE
	var dur := 3.0
	var count := int(dur * rate)
	var samples := _blank(count)
	var rng := _rng(9000 + String(biome).hash())
	var lp := 0.0
	var lp2 := 0.0
	var base_freq := 60.0
	var noise_amt := 0.5
	var shimmer_freq := 0.0
	var shimmer_amt := 0.0
	match biome:
		&"bloomfields":
			base_freq = 58.0
			noise_amt = 0.45
			shimmer_freq = 1400.0
			shimmer_amt = 0.05
		&"fungal_wetland":
			base_freq = 48.0
			noise_amt = 0.6
			shimmer_freq = 700.0
			shimmer_amt = 0.08
		&"relay_scar":
			base_freq = 72.0
			noise_amt = 0.4
			shimmer_freq = 2400.0
			shimmer_amt = 0.1
		&"twilight_ridge":
			base_freq = 52.0
			noise_amt = 0.5
			shimmer_freq = 1100.0
			shimmer_amt = 0.06
		&"crystal_canopy":
			base_freq = 66.0
			noise_amt = 0.42
			shimmer_freq = 3200.0
			shimmer_amt = 0.12
		&"ember_mire":
			base_freq = 44.0
			noise_amt = 0.7
			shimmer_freq = 500.0
			shimmer_amt = 0.05
		&"saltwind_dunes":
			base_freq = 62.0
			noise_amt = 0.75
			shimmer_freq = 1800.0
			shimmer_amt = 0.04
		&"aurora_tundra":
			base_freq = 40.0
			noise_amt = 0.55
			shimmer_freq = 2600.0
			shimmer_amt = 0.09
		&"tidewater_expanse":
			base_freq = 36.0
			noise_amt = 0.8
			shimmer_freq = 900.0
			shimmer_amt = 0.05
		&"deepsea_shelf":
			base_freq = 30.0
			noise_amt = 0.65
			shimmer_freq = 400.0
			shimmer_amt = 0.03
		&"hollowroot_caverns":
			base_freq = 34.0
			noise_amt = 0.5
			shimmer_freq = 300.0
			shimmer_amt = 0.02
		&"crystal_grotto":
			base_freq = 46.0
			noise_amt = 0.4
			shimmer_freq = 2800.0
			shimmer_amt = 0.11
		&"night":
			base_freq = 38.0
			noise_amt = 0.35
			shimmer_freq = 520.0
			shimmer_amt = 0.06
		_:
			pass
	for i in range(count):
		var t := float(i) / float(rate)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.02)
		lp2 = lerpf(lp2, rng.randf_range(-1.0, 1.0), 0.004)
		var drone: float = sin(TAU * base_freq * t) * 0.35
		var wind: float = lp * noise_amt
		var shimmer: float = sin(TAU * shimmer_freq * t) * shimmer_amt * (0.5 + 0.5 * sin(TAU * 0.3 * t))
		samples[i] = _soft_clip((drone + wind + shimmer + lp2 * 0.2) * 0.5)
	return _to_stream(samples, rate, true)


# ---------------------------------------------------------------------------
# Adaptive music stems
# ---------------------------------------------------------------------------

## Stem ids: pad, bass, pulse, lead, tension.
## Section ids: "explore" (A) and "discovery" (B).
static func music_stem(stem: StringName, section: StringName) -> AudioStreamWAV:
	var rate := MUSIC_RATE
	var dur := music_loop_seconds()
	var count := int(dur * rate)
	var samples := _blank(count)
	var beat := beat_seconds()
	var bar := bar_seconds()
	# A minor pentatonic-ish palette keeps every stem consonant with the others.
	var roots := [110.0, 130.81, 146.83, 98.0]
	var explore_scale := [0.0, 3.0, 5.0, 7.0, 10.0]
	var discovery_scale := [0.0, 2.0, 4.0, 7.0, 9.0]
	var scale: Array = discovery_scale if section == &"discovery" else explore_scale
	var rng := _rng(12000 + String(stem).hash() * 7 + String(section).hash())
	for i in range(count):
		var t := float(i) / float(rate)
		var beat_index := int(floor(t / beat))
		var bar_index := int(floor(t / bar)) % MUSIC_BARS
		var root: float = float(roots[bar_index % roots.size()])
		var value := 0.0
		match stem:
			&"pad":
				var p1: float = sin(TAU * root * 0.5 * t)
				var p2: float = sin(TAU * root * 0.75 * t) * 0.6
				var p3: float = sin(TAU * root * 1.5 * t) * 0.25
				var swell: float = 0.6 + 0.4 * sin(TAU * (1.0 / (bar * 2.0)) * t)
				value = (p1 + p2 + p3) * 0.22 * swell
			&"bass":
				var note: float = root * 0.5
				var local: float = fmod(t, beat)
				var env: float = exp(-3.5 * local)
				value = sin(TAU * note * t) * env * 0.4
			&"pulse":
				var local: float = fmod(t, beat * 0.5)
				var env: float = exp(-22.0 * local)
				var n: float = rng.randf_range(-1.0, 1.0)
				var body: float = sin(TAU * 180.0 * local) * 0.4
				value = (n * 0.5 + body) * env * 0.3
			&"lead":
				var step: int = beat_index % scale.size()
				var note: float = root * pow(2.0, float(scale[step]) / 12.0) * 2.0
				var local: float = fmod(t, beat)
				var env: float = exp(-4.5 * local)
				value = sin(TAU * note * t) * env * 0.24
			&"tension":
				var step: int = (beat_index * 2) % scale.size()
				var note: float = root * pow(2.0, float(scale[step]) / 12.0) * 4.0
				var local: float = fmod(t, beat * 0.5)
				var env: float = exp(-9.0 * local)
				var detune: float = sin(TAU * (note + 3.0) * t) * 0.5
				value = (sin(TAU * note * t) + detune) * env * 0.14
			_:
				pass
		samples[i] = _soft_clip(value)
	return _to_stream(samples, rate, true)
