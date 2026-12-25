extends Node
class_name GameConfigManager

## Global difficulty presets and persistent gyro/best-score settings (`user://settings.cfg`).

signal settings_changed()
signal difficulty_changed(mode: int)

enum DifficultyMode {
	EASY = 0,
	NORMAL = 1,
	HARD = 2,
}

const SETTINGS_PATH: String = "user://settings.cfg"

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
var gyro_sensitivity: float = 1.2
var invert_gyro_x: bool = false
var invert_gyro_y: bool = false
var best_scores: Dictionary = {
	DifficultyMode.EASY: 0,
	DifficultyMode.NORMAL: 0,
	DifficultyMode.HARD: 0,
}


func _ready() -> void:
	load_settings()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	if err != OK:
		return

	gyro_sensitivity = clampf(float(cfg.get_value("gyro", "sensitivity", 1.2)), 0.4, 3.0)
	invert_gyro_x = bool(cfg.get_value("gyro", "invert_x", false))
	invert_gyro_y = bool(cfg.get_value("gyro", "invert_y", false))

	var saved_diff := int(cfg.get_value("gameplay", "difficulty", DifficultyMode.NORMAL))
	if DIFFICULTY_PRESETS.has(saved_diff):
		current_difficulty = saved_diff

	for mode in DIFFICULTY_PRESETS.keys():
		var key: String = str(DIFFICULTY_PRESETS[mode]["key"])
		best_scores[mode] = maxi(0, int(cfg.get_value("best_scores", key, 0)))


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("gyro", "sensitivity", gyro_sensitivity)
	cfg.set_value("gyro", "invert_x", invert_gyro_x)
	cfg.set_value("gyro", "invert_y", invert_gyro_y)
	cfg.set_value("gameplay", "difficulty", current_difficulty)
	for mode in DIFFICULTY_PRESETS.keys():
		var key: String = str(DIFFICULTY_PRESETS[mode]["key"])
		cfg.set_value("best_scores", key, int(best_scores.get(mode, 0)))
	cfg.save(SETTINGS_PATH)


func set_difficulty(mode: int) -> void:
	if not DIFFICULTY_PRESETS.has(mode):
		return
	current_difficulty = mode
	save_settings()
	difficulty_changed.emit(current_difficulty)


func set_gyro_sensitivity(value: float) -> void:
	gyro_sensitivity = clampf(value, 0.4, 3.0)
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


func get_difficulty_config(mode: int = -1) -> Dictionary:
	var target := current_difficulty if mode < 0 else mode
	if not DIFFICULTY_PRESETS.has(target):
		target = DifficultyMode.NORMAL
	return DIFFICULTY_PRESETS[target]


func get_best_score(mode: int = -1) -> int:
	var target := current_difficulty if mode < 0 else mode
	return int(best_scores.get(target, 0))


## Records a completed run score for the specified mode and returns true if it set a new record.
func submit_score(score: int, mode: int = -1) -> bool:
	var target := current_difficulty if mode < 0 else mode
	var prev := int(best_scores.get(target, 0))
	if score > prev:
		best_scores[target] = score
		save_settings()
		return true
	return false
