extends RefCounted
class_name ProceduralSoundBank

## Generates 16-bit PCM AudioStreamWAV effects in memory (shotgun echo, mechanical
## break-action foley, duck quacks/flaps, splashes, and seamless looping lake ambience).

const SAMPLE_RATE: int = 22050

static var _cache: Dictionary = {}


static func prewarm_all() -> void:
	create_shotgun_blast()
	create_hinge_open()
	create_shell_eject()
	create_shell_slide()
	create_barrel_snap()
	create_mechanical_click(1100.0, 55.0, 0.05, 0.28)
	create_duck_quack()
	create_wing_flap()
	create_hit_chime()
	create_water_splash()
	create_lake_ambience()


static func clear_cache() -> void:
	_cache.clear()


static func create_shotgun_blast() -> AudioStreamWAV:
	if _cache.has(&"shotgun_blast"):
		return _cache[&"shotgun_blast"] as AudioStreamWAV
	var duration := 1.15
	var samples := int(SAMPLE_RATE * duration)
	var dry := PackedFloat32Array()
	dry.resize(samples)

	var lp := 0.0
	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var main_env := exp(-t * 9.8)
		var crack_env := exp(-t * 58.0)
		var noise := randf_range(-1.0, 1.0)
		lp = lerpf(lp, noise, 0.24)
		var sub_thump := sin(TAU * (98.0 * exp(-t * 16.0) + 38.0) * t) * exp(-t * 12.5)
		dry[i] = (lp * 0.65 * main_env + noise * 0.45 * crack_env + sub_thump * 0.72) * 0.85

	# Multi-tap filtered lake reflection tail rolling back across distant ridges.
	var tap_delays: Array[int] = [int(0.145 * SAMPLE_RATE), int(0.310 * SAMPLE_RATE), int(0.520 * SAMPLE_RATE), int(0.740 * SAMPLE_RATE)]
	var tap_gains: Array[float] = [0.28, 0.16, 0.09, 0.045]

	var data := PackedByteArray()
	data.resize(samples * 2)
	var echo_lp := 0.0
	for i in range(samples):
		var s := dry[i]
		var echo := 0.0
		for k in range(tap_delays.size()):
			var idx: int = i - tap_delays[k]
			if idx >= 0:
				echo += dry[idx] * tap_gains[k]
		echo_lp = lerpf(echo_lp, echo, 0.16)
		_write_pcm16(data, i, clampf(s + echo_lp, -1.0, 1.0))

	var wav := _build_wav(data)
	_cache[&"shotgun_blast"] = wav
	return wav


static func create_hinge_open() -> AudioStreamWAV:
	if _cache.has(&"hinge_open"):
		return _cache[&"hinge_open"] as AudioStreamWAV
	var duration := 0.15
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var click1 := (sin(TAU * 620.0 * t) * 0.6 + sin(TAU * 1420.0 * t) * 0.4) * exp(-t * 42.0)
		var t2 := maxf(0.0, t - 0.045)
		var click2 := (sin(TAU * 340.0 * t2) * 0.7 + randf_range(-0.3, 0.3)) * exp(-t2 * 28.0) * (1.0 if t >= 0.045 else 0.0)
		_write_pcm16(data, i, clampf((click1 + click2) * 0.45, -1.0, 1.0))

	var wav := _build_wav(data)
	_cache[&"hinge_open"] = wav
	return wav


static func create_shell_eject() -> AudioStreamWAV:
	if _cache.has(&"shell_eject"):
		return _cache[&"shell_eject"] as AudioStreamWAV
	var duration := 0.14
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var pop := sin(TAU * (880.0 - 320.0 * minf(t * 10.0, 1.0)) * t) * exp(-t * 32.0)
		var t_clink := maxf(0.0, t - 0.038)
		var clink := sin(TAU * 1150.0 * t_clink) * exp(-t_clink * 40.0) * (0.6 if t >= 0.038 else 0.0)
		_write_pcm16(data, i, clampf((pop + clink) * 0.36, -1.0, 1.0))

	var wav := _build_wav(data)
	_cache[&"shell_eject"] = wav
	return wav


static func create_shell_slide() -> AudioStreamWAV:
	if _cache.has(&"shell_slide"):
		return _cache[&"shell_slide"] as AudioStreamWAV
	var duration := 0.18
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	var lp := 0.0
	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var n := randf_range(-1.0, 1.0)
		lp = lerpf(lp, n, 0.32)
		var scrape := lp * exp(-absf(t - 0.05) * 24.0) * 0.45
		var t_seat := maxf(0.0, t - 0.10)
		var seat := sin(TAU * 520.0 * t_seat) * exp(-t_seat * 44.0) * (0.7 if t >= 0.10 else 0.0)
		_write_pcm16(data, i, clampf((scrape + seat) * 0.48, -1.0, 1.0))

	var wav := _build_wav(data)
	_cache[&"shell_slide"] = wav
	return wav


static func create_barrel_snap() -> AudioStreamWAV:
	if _cache.has(&"barrel_snap"):
		return _cache[&"barrel_snap"] as AudioStreamWAV
	var duration := 0.17
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 24.0)
		var lock_thud := sin(TAU * 195.0 * t) * 0.72 + sin(TAU * 485.0 * t) * 0.45
		var latch := randf_range(-1.0, 1.0) * exp(-t * 58.0) * 0.4
		_write_pcm16(data, i, clampf((lock_thud * env + latch) * 0.58, -1.0, 1.0))

	var wav := _build_wav(data)
	_cache[&"barrel_snap"] = wav
	return wav


static func create_mechanical_click(base_freq: float, decay: float, duration: float, gain: float = 0.55) -> AudioStreamWAV:
	var key := "click_%.1f_%.1f_%.3f_%.2f" % [base_freq, decay, duration, gain]
	if _cache.has(key):
		return _cache[key] as AudioStreamWAV
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * decay)
		var tone := sin(TAU * base_freq * t) * 0.6 + sin(TAU * (base_freq * 2.35) * t) * 0.4
		var transient := randf_range(-1.0, 1.0) * exp(-t * decay * 2.5) * 0.35
		_write_pcm16(data, i, clampf((tone * env + transient) * gain, -1.0, 1.0))

	var wav := _build_wav(data)
	_cache[key] = wav
	return wav


static func create_duck_quack() -> AudioStreamWAV:
	if _cache.has(&"duck_quack"):
		return _cache[&"duck_quack"] as AudioStreamWAV
	var duration := 0.42
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	var starts: Array[float] = [0.0, 0.21]
	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var s := 0.0
		# Two short nasal waterfowl syllables.
		for start_t in starts:
			var lt: float = t - start_t
			if lt >= 0.0 and lt < 0.14:
				var env := sin((lt / 0.14) * PI)
				var f0 := 395.0 - 95.0 * (lt / 0.14)
				var nasal := (
					sin(TAU * f0 * lt) * 0.45
					+ sin(TAU * f0 * 2.0 * lt) * 0.55
					+ sin(TAU * f0 * 3.0 * lt) * 0.38
					+ sin(TAU * f0 * 4.0 * lt) * 0.18
				)
				s += nasal * env * 0.36
		_write_pcm16(data, i, clampf(s, -1.0, 1.0))

	var wav := _build_wav(data)
	_cache[&"duck_quack"] = wav
	return wav


static func create_wing_flap() -> AudioStreamWAV:
	if _cache.has(&"wing_flap"):
		return _cache[&"wing_flap"] as AudioStreamWAV
	var duration := 0.18
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	var lp := 0.0
	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var env := sin((t / duration) * PI) * exp(-t * 4.0)
		var n := randf_range(-1.0, 1.0)
		lp = lerpf(lp, n, 0.14)
		_write_pcm16(data, i, clampf(lp * env * 0.45, -1.0, 1.0))

	var wav := _build_wav(data)
	_cache[&"wing_flap"] = wav
	return wav


static func create_hit_chime() -> AudioStreamWAV:
	if _cache.has(&"hit_chime"):
		return _cache[&"hit_chime"] as AudioStreamWAV
	var duration := 0.18
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 18.0)
		var sig := sin(TAU * 880.0 * t) * 0.55 + sin(TAU * 1320.0 * t) * 0.35
		_write_pcm16(data, i, clampf(sig * env * 0.42, -1.0, 1.0))

	var wav := _build_wav(data)
	_cache[&"hit_chime"] = wav
	return wav


static func create_water_splash() -> AudioStreamWAV:
	if _cache.has(&"water_splash"):
		return _cache[&"water_splash"] as AudioStreamWAV
	var duration := 0.46
	var samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)

	var lp := 0.0
	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 6.8) * (1.0 - exp(-t * 85.0))
		var noise := randf_range(-1.0, 1.0)
		lp = lerpf(lp, noise, 0.25)
		var plop := sin(TAU * (260.0 - 170.0 * minf(t * 4.2, 1.0)) * t) * exp(-t * 20.0) * 0.42
		_write_pcm16(data, i, clampf((lp * env * 0.7 + plop) * 0.72, -1.0, 1.0))

	var wav := _build_wav(data)
	_cache[&"water_splash"] = wav
	return wav


static func create_lake_ambience() -> AudioStreamWAV:
	if _cache.has(&"lake_ambience"):
		return _cache[&"lake_ambience"] as AudioStreamWAV
	var duration := 3.0
	var samples := int(SAMPLE_RATE * duration)
	var raw := PackedFloat32Array()
	raw.resize(samples)

	var lp := 0.0
	for i in range(samples):
		var t := float(i) / float(SAMPLE_RATE)
		var n := randf_range(-1.0, 1.0)
		lp = lerpf(lp, n, 0.045)
		var swell := 0.55 + 0.45 * sin(TAU * (t / duration) * 2.0)
		var lap := 0.5 + 0.5 * sin(TAU * (t / duration) * 5.0)
		raw[i] = lp * (0.24 * swell + 0.12 * lap)

	# Crossfade loop boundaries so seamless looping has zero click.
	var fade_len := int(0.25 * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in range(samples):
		var sample := raw[i]
		if i < fade_len:
			var k := float(i) / float(fade_len)
			sample = lerpf(raw[samples - fade_len + i], raw[i], k)
		_write_pcm16(data, i, clampf(sample, -1.0, 1.0))

	var wav := _build_wav(data)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = samples
	_cache[&"lake_ambience"] = wav
	return wav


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
