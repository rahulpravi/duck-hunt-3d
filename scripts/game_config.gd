extends Node
class_name GameConfigManager

## Global difficulty presets, 4-tab settings, audio bus management,
## tutorial state, and persistent best scores/stars (`user://settings.cfg`).

signal settings_changed()
signal difficulty_changed(mode: int)
signal scores_reset()

enum DifficultyMode {
	EASY = 0,
	NORMAL = 1,
	HARD = 2,
}

enum QualityPreset {
	LOW = 0,
	MEDIUM = 1,
	HIGH = 2,
}

const SETTINGS_PATH: String = "user://settings.cfg"
const GAME_VERSION: String = "v1.0.0"

const DEFAULT_GYRO_SENSITIVITY: float = 1.2
const DEFAULT_ADS_SENSITIVITY: float = 0.45
const DEFAULT_INVERT_GYRO_X: bool = false
const DEFAULT_INVERT_GYRO_Y: bool = false
const DEFAULT_VIBRATION_ENABLED: bool = true
const DEFAULT_CAMERA_RECOIL_SHAKE: bool = true
const DEFAULT_TOUCH_BUTTON_SIZE: float = 1.0
const DEFAULT_TOUCH_BUTTON_OPACITY: float = 1.0
const DEFAULT_MOUSE_SENSITIVITY_SCALE: float = 1.0
const DEFAULT_FULLSCREEN_ENABLED: bool = false

const DEFAULT_MASTER_VOLUME: float = 1.0
const DEFAULT_SFX_VOLUME: float = 1.0
const DEFAULT_AMBIENCE_VOLUME: float = 1.0
const DEFAULT_MUTE_ALL: bool = false

const DEFAULT_QUALITY_PRESET: int = QualityPreset.HIGH
const DEFAULT_FPS_LIMIT: int = 60
const DEFAULT_BRIGHTNESS_EXPOSURE: float = 1.10

const DIFFICULTY_PRESETS: Dictionary = {
	DifficultyMode.EASY: {
		"key": "easy",
		"name": "EASY",
		"description": "Closer ducks (18–28m), slower flight (0.65x), and a wide forgiving spread.",
		"distance_min": 18.0,
		"distance_max": 28.0,
		"speed_mult": 0.65,
		"score_mult": 0.85,
		"pellet_count": 7,
		"hip_spread_deg": 6.0,
		"ads_spread_deg": 3.2,
		"reticle_hip_radius": 66.0,
		"reticle_ads_radius": 34.0,
		"round_quota": 5,
	},
	DifficultyMode.NORMAL: {
		"key": "normal",
		"name": "NORMAL",
		"description": "Balanced distance (24–38m), 1.0x flight speed, full-circle 7-pellet spread.",
		"distance_min": 24.0,
		"distance_max": 38.0,
		"speed_mult": 1.0,
		"score_mult": 1.0,
		"pellet_count": 7,
		"hip_spread_deg": 5.2,
		"ads_spread_deg": 2.6,
		"reticle_hip_radius": 48.0,
		"reticle_ads_radius": 26.0,
		"round_quota": 6,
	},
	DifficultyMode.HARD: {
		"key": "hard",
		"name": "HARD",
		"description": "Farther fast ducks (28–46m, 1.35x speed), pinpoint center-dot precision.",
		"distance_min": 28.0,
		"distance_max": 46.0,
		"speed_mult": 1.35,
		"score_mult": 1.35,
		"pellet_count": 3,
		"hip_spread_deg": 0.16,
		"ads_spread_deg": 0.05,
		"reticle_hip_radius": 22.0,
		"reticle_ads_radius": 14.0,
		"round_quota": 7,
	},
}

var current_difficulty: int = DifficultyMode.NORMAL
var tutorial_seen: bool = false

# Controls
var gyro_sensitivity: float = DEFAULT_GYRO_SENSITIVITY
var ads_sensitivity: float = DEFAULT_ADS_SENSITIVITY
var invert_gyro_x: bool = DEFAULT_INVERT_GYRO_X
var invert_gyro_y: bool = DEFAULT_INVERT_GYRO_Y
var vibration_enabled: bool = DEFAULT_VIBRATION_ENABLED
var camera_recoil_shake: bool = DEFAULT_CAMERA_RECOIL_SHAKE
var touch_button_size: float = DEFAULT_TOUCH_BUTTON_SIZE
var touch_button_opacity: float = DEFAULT_TOUCH_BUTTON_OPACITY
var mouse_sensitivity_scale: float = DEFAULT_MOUSE_SENSITIVITY_SCALE
var fullscreen_enabled: bool = DEFAULT_FULLSCREEN_ENABLED

# Audio
var master_volume: float = DEFAULT_MASTER_VOLUME
var sfx_volume: float = DEFAULT_SFX_VOLUME
var ambience_volume: float = DEFAULT_AMBIENCE_VOLUME
var mute_all: bool = DEFAULT_MUTE_ALL

# Graphics
var quality_preset: int = DEFAULT_QUALITY_PRESET
var fps_limit: int = DEFAULT_FPS_LIMIT
var brightness_exposure: float = DEFAULT_BRIGHTNESS_EXPOSURE

# Progression per difficulty
var best_scores: Dictionary = {
	DifficultyMode.EASY: 0,
	DifficultyMode.NORMAL: 0,
	DifficultyMode.HARD: 0,
}
var best_stars: Dictionary = {
	DifficultyMode.EASY: 0,
	DifficultyMode.NORMAL: 0,
	DifficultyMode.HARD: 0,
}


func _ready() -> void:
	_ensure_audio_buses()
	load_settings()
	apply_audio_settings()
	apply_runtime_settings()


static func is_pc_platform() -> bool:
	return OS.has_feature("pc") or OS.get_name() in ["Windows", "macOS", "Linux"]


func load_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	if err != OK:
		return

	# Controls (supports reading legacy [gyro] section transparently)
	var sens_val: Variant = cfg.get_value("controls", "gyro_sensitivity", cfg.get_value("gyro", "sensitivity", DEFAULT_GYRO_SENSITIVITY))
	gyro_sensitivity = clampf(float(sens_val), 0.4, 3.0)
	ads_sensitivity = clampf(float(cfg.get_value("controls", "ads_sensitivity", DEFAULT_ADS_SENSITIVITY)), 0.2, 0.9)
	invert_gyro_x = bool(cfg.get_value("controls", "invert_gyro_x", cfg.get_value("gyro", "invert_x", DEFAULT_INVERT_GYRO_X)))
	invert_gyro_y = bool(cfg.get_value("controls", "invert_gyro_y", cfg.get_value("gyro", "invert_y", DEFAULT_INVERT_GYRO_Y)))
	vibration_enabled = bool(cfg.get_value("controls", "vibration_enabled", DEFAULT_VIBRATION_ENABLED))
	camera_recoil_shake = bool(cfg.get_value("controls", "camera_recoil_shake", DEFAULT_CAMERA_RECOIL_SHAKE))
	touch_button_size = clampf(float(cfg.get_value("controls", "touch_button_size", DEFAULT_TOUCH_BUTTON_SIZE)), 0.8, 1.3)
	touch_button_opacity = clampf(float(cfg.get_value("controls", "touch_button_opacity", DEFAULT_TOUCH_BUTTON_OPACITY)), 0.5, 1.0)
	mouse_sensitivity_scale = clampf(float(cfg.get_value("controls", "mouse_sensitivity_scale", DEFAULT_MOUSE_SENSITIVITY_SCALE)), 0.4, 2.5)
	fullscreen_enabled = bool(cfg.get_value("controls", "fullscreen_enabled", DEFAULT_FULLSCREEN_ENABLED))

	# Audio
	master_volume = clampf(float(cfg.get_value("audio", "master_volume", DEFAULT_MASTER_VOLUME)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", DEFAULT_SFX_VOLUME)), 0.0, 1.0)
	ambience_volume = clampf(float(cfg.get_value("audio", "ambience_volume", DEFAULT_AMBIENCE_VOLUME)), 0.0, 1.0)
	mute_all = bool(cfg.get_value("audio", "mute_all", DEFAULT_MUTE_ALL))

	# Graphics
	quality_preset = clampi(int(cfg.get_value("graphics", "quality_preset", DEFAULT_QUALITY_PRESET)), QualityPreset.LOW, QualityPreset.HIGH)
	var saved_fps := int(cfg.get_value("graphics", "fps_limit", DEFAULT_FPS_LIMIT))
	fps_limit = 30 if saved_fps <= 30 else 60
	brightness_exposure = clampf(float(cfg.get_value("graphics", "brightness_exposure", DEFAULT_BRIGHTNESS_EXPOSURE)), 0.85, 1.25)

	# Gameplay & onboarding
	tutorial_seen = bool(cfg.get_value("onboarding", "tutorial_seen", false))
	var saved_diff := int(cfg.get_value("gameplay", "difficulty", DifficultyMode.NORMAL))
	if DIFFICULTY_PRESETS.has(saved_diff):
		current_difficulty = saved_diff

	for mode in DIFFICULTY_PRESETS.keys():
		var key: String = str(DIFFICULTY_PRESETS[mode]["key"])
		best_scores[mode] = maxi(0, int(cfg.get_value("best_scores", key, 0)))
		best_stars[mode] = clampi(int(cfg.get_value("best_stars", key, 0)), 0, 3)


func save_settings() -> void:
	var cfg := ConfigFile.new()

	# Controls + legacy mirror
	cfg.set_value("gyro", "sensitivity", gyro_sensitivity)
	cfg.set_value("gyro", "invert_x", invert_gyro_x)
	cfg.set_value("gyro", "invert_y", invert_gyro_y)
	cfg.set_value("controls", "gyro_sensitivity", gyro_sensitivity)
	cfg.set_value("controls", "ads_sensitivity", ads_sensitivity)
	cfg.set_value("controls", "invert_gyro_x", invert_gyro_x)
	cfg.set_value("controls", "invert_gyro_y", invert_gyro_y)
	cfg.set_value("controls", "vibration_enabled", vibration_enabled)
	cfg.set_value("controls", "camera_recoil_shake", camera_recoil_shake)
	cfg.set_value("controls", "touch_button_size", touch_button_size)
	cfg.set_value("controls", "touch_button_opacity", touch_button_opacity)
	cfg.set_value("controls", "mouse_sensitivity_scale", mouse_sensitivity_scale)
	cfg.set_value("controls", "fullscreen_enabled", fullscreen_enabled)

	# Audio
	cfg.set_value("audio", "master_volume", master_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("audio", "ambience_volume", ambience_volume)
	cfg.set_value("audio", "mute_all", mute_all)

	# Graphics
	cfg.set_value("graphics", "quality_preset", quality_preset)
	cfg.set_value("graphics", "fps_limit", fps_limit)
	cfg.set_value("graphics", "brightness_exposure", brightness_exposure)

	# Gameplay & onboarding
	cfg.set_value("onboarding", "tutorial_seen", tutorial_seen)
	cfg.set_value("gameplay", "difficulty", current_difficulty)
	for mode in DIFFICULTY_PRESETS.keys():
		var key: String = str(DIFFICULTY_PRESETS[mode]["key"])
		cfg.set_value("best_scores", key, int(best_scores.get(mode, 0)))
		cfg.set_value("best_stars", key, int(best_stars.get(mode, 0)))

	cfg.save(SETTINGS_PATH)


func _ensure_audio_buses() -> void:
	for bus_name in ["SFX", "Ambience"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, &"Master")


func apply_audio_settings() -> void:
	_ensure_audio_buses()
	_apply_bus_volume(&"Master", master_volume, mute_all)
	_apply_bus_volume(&"SFX", sfx_volume, mute_all)
	_apply_bus_volume(&"Ambience", ambience_volume, mute_all)


func _apply_bus_volume(bus_name: StringName, linear_vol: float, force_mute: bool) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var clamped := clampf(linear_vol, 0.0, 1.0)
	var muted := force_mute or clamped <= 0.001
	AudioServer.set_bus_mute(idx, muted)
	AudioServer.set_bus_volume_db(idx, -60.0 if muted else linear_to_db(clamped))


func apply_runtime_settings() -> void:
	Engine.max_fps = fps_limit
	if is_pc_platform() and DisplayServer.get_name() != "headless":
		var desired_mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen_enabled else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != desired_mode:
			DisplayServer.window_set_mode(desired_mode)


func set_difficulty(mode: int) -> void:
	if not DIFFICULTY_PRESETS.has(mode):
		return
	current_difficulty = mode
	save_settings()
	difficulty_changed.emit(current_difficulty)


func mark_tutorial_seen(seen: bool = true) -> void:
	if tutorial_seen == seen:
		return
	tutorial_seen = seen
	save_settings()


# --- Controls Setters ---
func set_gyro_sensitivity(value: float) -> void:
	gyro_sensitivity = clampf(value, 0.4, 3.0)
	save_settings()
	settings_changed.emit()


func set_ads_sensitivity(value: float) -> void:
	ads_sensitivity = clampf(value, 0.2, 0.9)
	save_settings()
	settings_changed.emit()


func set_invert_gyro_x(enabled: bool) -> void:
	invert_gyro_x = enabled
	save_settings()
	settings_changed.emit()


func set_invert_gyro_y(enabled: bool) -> void:
	invert_gyro_y = enabled
	save_settings()
	settings_changed.emit()


func set_vibration_enabled(enabled: bool) -> void:
	vibration_enabled = enabled
	save_settings()
	settings_changed.emit()


func set_camera_recoil_shake(enabled: bool) -> void:
	camera_recoil_shake = enabled
	save_settings()
	settings_changed.emit()


func set_touch_button_size(value: float) -> void:
	touch_button_size = clampf(value, 0.8, 1.3)
	save_settings()
	settings_changed.emit()


func set_touch_button_opacity(value: float) -> void:
	touch_button_opacity = clampf(value, 0.5, 1.0)
	save_settings()
	settings_changed.emit()


func set_mouse_sensitivity_scale(value: float) -> void:
	mouse_sensitivity_scale = clampf(value, 0.4, 2.5)
	save_settings()
	settings_changed.emit()


func set_fullscreen_enabled(enabled: bool) -> void:
	fullscreen_enabled = enabled
	apply_runtime_settings()
	save_settings()
	settings_changed.emit()


func reset_controls_defaults() -> void:
	gyro_sensitivity = DEFAULT_GYRO_SENSITIVITY
	ads_sensitivity = DEFAULT_ADS_SENSITIVITY
	invert_gyro_x = DEFAULT_INVERT_GYRO_X
	invert_gyro_y = DEFAULT_INVERT_GYRO_Y
	vibration_enabled = DEFAULT_VIBRATION_ENABLED
	camera_recoil_shake = DEFAULT_CAMERA_RECOIL_SHAKE
	touch_button_size = DEFAULT_TOUCH_BUTTON_SIZE
	touch_button_opacity = DEFAULT_TOUCH_BUTTON_OPACITY
	mouse_sensitivity_scale = DEFAULT_MOUSE_SENSITIVITY_SCALE
	fullscreen_enabled = DEFAULT_FULLSCREEN_ENABLED
	apply_runtime_settings()
	save_settings()
	settings_changed.emit()


# --- Audio Setters ---
func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	apply_audio_settings()
	save_settings()
	settings_changed.emit()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	apply_audio_settings()
	save_settings()
	settings_changed.emit()


func set_ambience_volume(value: float) -> void:
	ambience_volume = clampf(value, 0.0, 1.0)
	apply_audio_settings()
	save_settings()
	settings_changed.emit()


func set_mute_all(muted: bool) -> void:
	mute_all = muted
	apply_audio_settings()
	save_settings()
	settings_changed.emit()


func reset_audio_defaults() -> void:
	master_volume = DEFAULT_MASTER_VOLUME
	sfx_volume = DEFAULT_SFX_VOLUME
	ambience_volume = DEFAULT_AMBIENCE_VOLUME
	mute_all = DEFAULT_MUTE_ALL
	apply_audio_settings()
	save_settings()
	settings_changed.emit()


# --- Graphics Setters ---
func set_quality_preset(preset: int) -> void:
	quality_preset = clampi(preset, QualityPreset.LOW, QualityPreset.HIGH)
	save_settings()
	settings_changed.emit()


func set_fps_limit(limit: int) -> void:
	fps_limit = 30 if limit <= 30 else 60
	apply_runtime_settings()
	save_settings()
	settings_changed.emit()


func set_brightness_exposure(value: float) -> void:
	brightness_exposure = clampf(value, 0.85, 1.25)
	save_settings()
	settings_changed.emit()


func reset_graphics_defaults() -> void:
	quality_preset = DEFAULT_QUALITY_PRESET
	fps_limit = DEFAULT_FPS_LIMIT
	brightness_exposure = DEFAULT_BRIGHTNESS_EXPOSURE
	apply_runtime_settings()
	save_settings()
	settings_changed.emit()


func reset_all_settings_defaults() -> void:
	reset_controls_defaults()
	reset_audio_defaults()
	reset_graphics_defaults()


# --- Difficulty & Best Scores / Stars ---
func get_difficulty_config(mode: int = -1) -> Dictionary:
	var target := current_difficulty if mode < 0 else mode
	if not DIFFICULTY_PRESETS.has(target):
		target = DifficultyMode.NORMAL
	return DIFFICULTY_PRESETS[target]


func get_best_score(mode: int = -1) -> int:
	var target := current_difficulty if mode < 0 else mode
	return int(best_scores.get(target, 0))


func get_best_stars(mode: int = -1) -> int:
	var target := current_difficulty if mode < 0 else mode
	return clampi(int(best_stars.get(target, 0)), 0, 3)


func submit_score(score: int, mode: int = -1) -> bool:
	return submit_run_result(score, -1, mode)


func submit_run_result(score: int, stars: int, mode: int = -1) -> bool:
	var target := current_difficulty if mode < 0 else mode
	var prev_score := int(best_scores.get(target, 0))
	var prev_stars := int(best_stars.get(target, 0))
	var is_new_best := score > prev_score
	var changed := false

	if is_new_best:
		best_scores[target] = score
		changed = true
	if stars >= 0 and clampi(stars, 0, 3) > prev_stars:
		best_stars[target] = clampi(stars, 0, 3)
		changed = true

	if changed:
		save_settings()
	return is_new_best


func reset_best_scores() -> void:
	for mode in DIFFICULTY_PRESETS.keys():
		best_scores[mode] = 0
		best_stars[mode] = 0
	save_settings()
	scores_reset.emit()
	difficulty_changed.emit(current_difficulty)
