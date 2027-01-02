class_name ProceduralAudio
extends RefCounted
## Generates placeholder sound effects and ambience at runtime, so the game needs no audio files yet.
## Replacement workflow: drop res://assets/audio/<key>.ogg or .wav into the project and it is used
## instead of the generated sound. Looping sounds must have Loop enabled in their import settings.
## Keys: fluorescent_hum, ventilation, rain, rumble, radio_static, compressor,
##       door_thud, door_rattle, drawer_slide, switch_click, distant_thump,
##       radio_chirp, phone_ring, computer_beep, paper_rustle, trolley_roll

const MIX_RATE := 22050
const OVERRIDE_DIR := "res://assets/audio/"

static var _cache: Dictionary = {}


static func get_stream(key: StringName) -> AudioStream:
	if _cache.has(key):
		return _cache[key]
	var stream: AudioStream = _load_override(key)
	if stream == null:
		stream = _generate(key)
	if stream == null:
		push_warning("ProceduralAudio: unknown sound '%s'." % key)
	_cache[key] = stream
	return stream


static func _load_override(key: StringName) -> AudioStream:
	for extension in ["ogg", "wav"]:
		var path := "%s%s.%s" % [OVERRIDE_DIR, key, extension]
		if ResourceLoader.exists(path):
			var loaded := load(path) as AudioStream
			if loaded != null:
				return loaded
			push_warning("ProceduralAudio: could not load '%s'." % path)
	return null


static func _generate(key: StringName) -> AudioStream:
	match key:
		&"fluorescent_hum":
			return _harmonics(1.0, [[100.0, 0.5], [200.0, 0.22], [300.0, 0.12], [400.0, 0.06]])
		&"ventilation":
			return _noise_loop(3.0, 0.05, 5.0, 101)
		&"rain":
			return _noise_loop(3.0, 0.55, 0.9, 202)
		&"rumble":
			return _noise_loop(3.0, 0.012, 14.0, 303)
		&"radio_static":
			return _noise_loop(2.0, 0.92, 0.6, 404)
		&"compressor":
			return _harmonics(2.0, [[50.0, 0.5], [100.0, 0.25], [150.0, 0.1], [25.0, 0.2]])
		&"door_thud":
			return _burst(0.5, 0.08, 0.004, 0.12, 70.0, 0.6, 4.0, 0.0, 7)
		&"door_rattle":
			return _burst(0.4, 0.5, 0.002, 0.12, 0.0, 0.0, 0.7, 22.0, 8)
		&"drawer_slide":
			return _burst(0.9, 0.2, 0.15, 0.4, 0.0, 0.0, 1.5, 0.0, 9)
		&"switch_click":
			return _burst(0.06, 0.9, 0.001, 0.015, 0.0, 0.0, 0.8, 0.0, 10)
		&"distant_thump":
			return _burst(1.6, 0.02, 0.05, 0.45, 42.0, 0.7, 8.0, 0.0, 11)
		&"radio_chirp":
			return _beeps([[1400.0, 0.06], [0.0, 0.03], [1000.0, 0.08]], 0.45)
		&"computer_beep":
			return _beeps([[880.0, 0.09], [0.0, 0.05], [1320.0, 0.09]], 0.4)
		&"phone_ring":
			return _beeps([[480.0, 0.4], [0.0, 0.2], [480.0, 0.4], [0.0, 0.6]], 0.5)
		&"paper_rustle":
			return _burst(0.35, 0.6, 0.01, 0.12, 0.0, 0.0, 1.6, 0.0, 12)
		&"trolley_roll":
			return _noise_loop(2.0, 0.12, 5.0, 505)
	return null


## Sum of sine partials. Every frequency must fit a whole number of cycles into `seconds`
## so the loop is seamless.
static func _harmonics(seconds: float, partials: Array) -> AudioStreamWAV:
	var count := int(seconds * MIX_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	for i in count:
		var t := float(i) / float(MIX_RATE)
		var value := 0.0
		for partial in partials:
			value += sin(TAU * float(partial[0]) * t) * float(partial[1])
		samples[i] = value * 0.5
	return _make_wav(samples, true)


## Low-pass filtered noise with a cross-faded seam. Smaller `smoothing` = darker sound.
static func _noise_loop(seconds: float, smoothing: float, gain: float, seed_value: int) -> AudioStreamWAV:
	var count := int(seconds * MIX_RATE)
	var fade := int(0.25 * MIX_RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var raw := PackedFloat32Array()
	raw.resize(count + fade)
	var state := 0.0
	for i in raw.size():
		state += (rng.randf_range(-1.0, 1.0) - state) * smoothing
		raw[i] = state
	var samples := PackedFloat32Array()
	samples.resize(count)
	for i in count:
		var value := raw[i]
		if i < fade:
			var blend := float(i) / float(fade)
			value = raw[i] * blend + raw[count + i] * (1.0 - blend)
		samples[i] = value * gain
	return _make_wav(samples, true)


## One-shot sound: filtered noise plus an optional low tone, shaped by an attack/decay envelope.
static func _burst(seconds: float, smoothing: float, attack: float, decay: float, tone_hz: float,
		tone_gain: float, gain: float, flutter_hz: float, seed_value: int) -> AudioStreamWAV:
	var count := int(seconds * MIX_RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var samples := PackedFloat32Array()
	samples.resize(count)
	var state := 0.0
	for i in count:
		var t := float(i) / float(MIX_RATE)
		state += (rng.randf_range(-1.0, 1.0) - state) * smoothing
		var envelope := minf(t / maxf(attack, 0.0001), 1.0) * exp(-t / decay)
		if flutter_hz > 0.0:
			envelope *= 0.55 + 0.45 * sin(TAU * flutter_hz * t)
		samples[i] = (state * gain + sin(TAU * tone_hz * t) * tone_gain) * envelope
	return _make_wav(samples, false)


## One-shot sequence of short sine beeps. Each note is [frequency_hz, seconds]; frequency 0 is silence.
static func _beeps(notes: Array, gain: float) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	for note in notes:
		var frequency: float = note[0]
		var count := int(float(note[1]) * MIX_RATE)
		for i in count:
			var t := float(i) / float(MIX_RATE)
			var remaining := float(count - i) / float(MIX_RATE)
			var edge := minf(minf(t / 0.008, remaining / 0.008), 1.0)
			if frequency > 0.0:
				samples.append(sin(TAU * frequency * t) * gain * edge)
			else:
				samples.append(0.0)
	return _make_wav(samples, false)


static func _make_wav(samples: PackedFloat32Array, looping: bool) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = data
	if looping:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = samples.size()
	return stream
