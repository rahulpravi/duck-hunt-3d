extends RefCounted
class_name ProceduralSoundBank

## Generates lightweight 16-bit PCM AudioStreamWAV effects in memory so the project
## has crisp audio feedback without requiring external audio asset files.

const SAMPLE_RATE: int = 22050


static func create_shotgun_blast() -> AudioStreamWAV:
	var duration := 0.42
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	var lp := 0.0
	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 9.5)
		var crack_env := exp(-t * 48.0)
		var noise := randf_range(-1.0, 1.0)
		lp = lerpf(lp, noise, 0.28)
		var thump := sin(TAU * (115.0 * exp(-t * 14.0) + 42.0) * t) * exp(-t * 13.0)
		var sample := clampf((lp * 0.65 * env + noise * 0.45 * crack_env + thump * 0.65) * 0.85, -1.0, 1.0)
		_write_pcm16(data, i, sample)

	return _build_wav(data)


static func create_mechanical_click(base_freq: float, decay: float, duration: float, gain: float = 0.55) -> AudioStreamWAV:
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * decay)
		var tone := sin(TAU * base_freq * t) * 0.6 + sin(TAU * (base_freq * 2.35) * t) * 0.4
		var transient := randf_range(-1.0, 1.0) * exp(-t * decay * 2.5) * 0.35
		var sample := clampf((tone * env + transient) * gain, -1.0, 1.0)
		_write_pcm16(data, i, sample)

	return _build_wav(data)


static func create_hit_chime() -> AudioStreamWAV:
	var duration := 0.18
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 18.0)
		var sig := sin(TAU * 880.0 * t) * 0.55 + sin(TAU * 1320.0 * t) * 0.35
		var sample := clampf(sig * env * 0.45, -1.0, 1.0)
		_write_pcm16(data, i, sample)

	return _build_wav(data)


static func create_water_splash() -> AudioStreamWAV:
	var duration := 0.36
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	var lp := 0.0
	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 8.0) * (1.0 - exp(-t * 80.0))
		var noise := randf_range(-1.0, 1.0)
		lp = lerpf(lp, noise, 0.22)
		var plop := sin(TAU * (240.0 - 150.0 * minf(t * 4.0, 1.0)) * t) * exp(-t * 22.0) * 0.4
		var sample := clampf((lp * env * 0.65 + plop) * 0.7, -1.0, 1.0)
		_write_pcm16(data, i, sample)

	return _build_wav(data)


static func _write_pcm16(buf: PackedByteArray, index: int, value: float) -> void:
	var s16 := clampi(int(roundf(value * 32767.0)), -32768, 32767)
	buf.encode_s16(index * 2, s16)


static func _build_wav(data: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
