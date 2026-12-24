extends CanvasLayer
class_name GameHUD

signal fire_pressed()
signal ads_toggled()
signal reload_pressed()
signal recenter_pressed()
signal pause_pressed()
signal play_pressed()
signal play_again_pressed()
signal resume_pressed()
signal home_pressed()

# Gameplay HUD nodes
@onready var gameplay_hud: Control = $GameplayHUD
@onready var reticle: Control = $GameplayHUD/Reticle
@onready var popup_layer: Control = $GameplayHUD/PopupLayer

@onready var score_label: Label = $GameplayHUD/TopLeftPanel/Margin/VBox/ScoreLabel
@onready var streak_label: Label = $GameplayHUD/TopLeftPanel/Margin/VBox/StreakLabel
@onready var accuracy_label: Label = $GameplayHUD/TopLeftPanel/Margin/VBox/AccuracyLabel

@onready var round_title_label: Label = $GameplayHUD/TopCenterPanel/Margin/VBox/RoundTitleLabel
@onready var duck_tracker_row: HBoxContainer = $GameplayHUD/TopCenterPanel/Margin/VBox/DuckTrackerRow

@onready var recenter_button: Button = $GameplayHUD/TopRightBar/RecenterButton
@onready var pause_button: Button = $GameplayHUD/TopRightBar/PauseButton
@onready var ads_button: Button = $GameplayHUD/BottomLeftControls/AdsButton
@onready var reload_button: Button = $GameplayHUD/BottomRightControls/ReloadRow/ReloadButton
@onready var fire_button: Button = $GameplayHUD/BottomRightControls/FireButton

@onready var shell_1_fill: ColorRect = $GameplayHUD/AmmoPanel/Margin/VBox/ShellsRow/Shell1/Hull
@onready var shell_2_fill: ColorRect = $GameplayHUD/AmmoPanel/Margin/VBox/ShellsRow/Shell2/Hull
@onready var ammo_status_label: Label = $GameplayHUD/AmmoPanel/Margin/VBox/AmmoStatusLabel
@onready var reload_bar: ProgressBar = $GameplayHUD/AmmoPanel/Margin/VBox/ReloadBar

@onready var round_banner: PanelContainer = $GameplayHUD/RoundBanner
@onready var round_banner_title: Label = $GameplayHUD/RoundBanner/Margin/VBox/BannerTitle
@onready var round_banner_sub: Label = $GameplayHUD/RoundBanner/Margin/VBox/BannerSubtitle

@onready var summary_panel: PanelContainer = $GameplayHUD/SummaryPanel
@onready var summary_stats_label: Label = $GameplayHUD/SummaryPanel/Margin/VBox/StatsLabel
@onready var play_again_button: Button = $GameplayHUD/SummaryPanel/Margin/VBox/ButtonsRow/PlayAgainButton
@onready var summary_home_button: Button = $GameplayHUD/SummaryPanel/Margin/VBox/ButtonsRow/SummaryHomeButton
@onready var desktop_hint_label: Label = $GameplayHUD/DesktopHintLabel

# Home Screen nodes
@onready var home_overlay: Control = $HomeOverlay
@onready var home_best_score_label: Label = $HomeOverlay/Center/HomeCard/Margin/VBox/BestScoreLabel
@onready var easy_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/EasyButton
@onready var normal_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/NormalButton
@onready var hard_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/HardButton
@onready var mode_desc_label: Label = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeDescLabel
@onready var home_play_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ActionRow/PlayButton
@onready var home_settings_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ActionRow/HomeSettingsButton

# Pause Overlay nodes
@onready var pause_overlay: Control = $PauseOverlay
@onready var pause_info_label: Label = $PauseOverlay/Center/PauseCard/Margin/VBox/PauseInfoLabel
@onready var pause_resume_button: Button = $PauseOverlay/Center/PauseCard/Margin/VBox/ResumeButton
@onready var pause_settings_button: Button = $PauseOverlay/Center/PauseCard/Margin/VBox/PauseSettingsButton
@onready var pause_home_button: Button = $PauseOverlay/Center/PauseCard/Margin/VBox/PauseHomeButton

# Settings Overlay nodes
@onready var settings_overlay: Control = $SettingsOverlay
@onready var sensitivity_value_label: Label = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SensHeader/SensValueLabel
@onready var sensitivity_slider: HSlider = $SettingsOverlay/Center/SettingsCard/Margin/VBox/SensitivitySlider
@onready var invert_x_check: CheckButton = $SettingsOverlay/Center/SettingsCard/Margin/VBox/InvertXCheck
@onready var invert_y_check: CheckButton = $SettingsOverlay/Center/SettingsCard/Margin/VBox/InvertYCheck
@onready var settings_back_button: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/ButtonsRow/BackButton
@onready var settings_resume_button: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/ButtonsRow/SettingsResumeButton
@onready var settings_home_button: Button = $SettingsOverlay/Center/SettingsCard/Margin/VBox/ButtonsRow/SettingsHomeButton

var _ads_blend: float = 0.0
var _recoil_bloom: float = 0.0
var _hitmarker_timer: float = 0.0
var _banner_timer: float = 0.0
var _is_reloading: bool = false
var _reload_elapsed: float = 0.0
var _duck_badges: Array[Panel] = []
var _active_popups: Array[Dictionary] = []

var _reticle_hip_radius: float = 48.0
var _reticle_ads_radius: float = 26.0
var _is_hard_precision: bool = false
var _settings_opened_from_pause: bool = false
var _syncing_ui: bool = false

const RELOAD_DURATION: float = 1.4


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	reticle.draw.connect(_on_reticle_draw)

	# In-game touch controls
	fire_button.button_down.connect(func() -> void: fire_pressed.emit())
	ads_button.button_down.connect(func() -> void: ads_toggled.emit())
	reload_button.button_down.connect(func() -> void: reload_pressed.emit())
	recenter_button.button_down.connect(func() -> void: recenter_pressed.emit())
	pause_button.pressed.connect(func() -> void: pause_pressed.emit())
	play_again_button.pressed.connect(func() -> void: play_again_pressed.emit())
	summary_home_button.pressed.connect(func() -> void: home_pressed.emit())

	_wire_secondary_touch(fire_button, fire_pressed)
	_wire_secondary_touch(ads_button, ads_toggled)
	_wire_secondary_touch(reload_button, reload_pressed)
	_wire_secondary_touch(recenter_button, recenter_pressed)

	# Home Screen controls
	easy_button.pressed.connect(func() -> void: _select_difficulty(GameConfigManager.DifficultyMode.EASY))
	normal_button.pressed.connect(func() -> void: _select_difficulty(GameConfigManager.DifficultyMode.NORMAL))
	hard_button.pressed.connect(func() -> void: _select_difficulty(GameConfigManager.DifficultyMode.HARD))
	home_play_button.pressed.connect(func() -> void: play_pressed.emit())
	home_settings_button.pressed.connect(func() -> void: open_settings(false))

	# Pause Menu controls
	pause_resume_button.pressed.connect(func() -> void: resume_pressed.emit())
	pause_settings_button.pressed.connect(func() -> void: open_settings(true))
	pause_home_button.pressed.connect(func() -> void: home_pressed.emit())

	# Settings controls
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	invert_x_check.toggled.connect(_on_invert_x_toggled)
	invert_y_check.toggled.connect(_on_invert_y_toggled)
	settings_back_button.pressed.connect(_on_settings_back)
	settings_resume_button.pressed.connect(func() -> void: resume_pressed.emit())
	settings_home_button.pressed.connect(func() -> void: home_pressed.emit())

	var cfg := _get_game_config()
	if cfg != null:
		cfg.difficulty_changed.connect(func(_m: int) -> void: refresh_difficulty_ui())
		cfg.settings_changed.connect(refresh_settings_ui)

	round_banner.visible = false
	summary_panel.visible = false
	reload_bar.visible = false

	var is_desktop := not DisplayServer.is_touchscreen_available() and OS.get_name() in ["Windows", "macOS", "Linux"]
	desktop_hint_label.visible = is_desktop

	refresh_difficulty_ui()
	refresh_settings_ui()
	set_ammo(2)
	set_ads_state(false)
	update_score(0, 0, 0, 0)
	show_home_screen()


func _wire_secondary_touch(btn: Button, sig: Signal) -> void:
	btn.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventScreenTouch and event.pressed and event.index > 0:
			sig.emit()
			btn.accept_event()
	)


func _process(delta: float) -> void:
	if get_tree().paused:
		return

	var dt := minf(delta, 0.05)

	var need_redraw := false
	if _recoil_bloom > 0.001:
		_recoil_bloom = lerpf(_recoil_bloom, 0.0, minf(1.0, dt * 11.0))
		need_redraw = true
	if _hitmarker_timer > 0.0:
		_hitmarker_timer = maxf(0.0, _hitmarker_timer - dt)
		need_redraw = true
	if need_redraw:
		reticle.queue_redraw()

	if _is_reloading:
		_reload_elapsed = minf(RELOAD_DURATION, _reload_elapsed + dt)
		reload_bar.value = (_reload_elapsed / RELOAD_DURATION) * 100.0

	if _banner_timer > 0.0:
		_banner_timer -= dt
		if _banner_timer <= 0.0:
			round_banner.visible = false

	_update_floating_popups(dt)


func show_home_screen() -> void:
	gameplay_hud.visible = false
	pause_overlay.visible = false
	settings_overlay.visible = false
	summary_panel.visible = false
	round_banner.visible = false
	home_overlay.visible = true
	refresh_difficulty_ui()


func show_gameplay_hud() -> void:
	home_overlay.visible = false
	pause_overlay.visible = false
	settings_overlay.visible = false
	summary_panel.visible = false
	gameplay_hud.visible = true
	refresh_difficulty_ui()


func _get_game_config() -> GameConfigManager:
	return get_node_or_null("/root/GameConfig") as GameConfigManager


func show_pause_menu(current_score: int) -> void:
	var mode_name := "NORMAL"
	var cfg := _get_game_config()
	if cfg != null:
		mode_name = str(cfg.get_difficulty_config()["name"])
	pause_info_label.text = "MODE: %s   •   SCORE: %06d" % [mode_name, current_score]
	settings_overlay.visible = false
	pause_overlay.visible = true


func hide_pause_and_settings() -> void:
	pause_overlay.visible = false
	settings_overlay.visible = false


func open_settings(from_pause: bool) -> void:
	_settings_opened_from_pause = from_pause
	refresh_settings_ui()
	settings_resume_button.visible = from_pause
	settings_home_button.visible = from_pause
	settings_back_button.text = "BACK" if from_pause else "DONE"

	home_overlay.visible = false
	pause_overlay.visible = false
	settings_overlay.visible = true


func _on_settings_back() -> void:
	settings_overlay.visible = false
	if _settings_opened_from_pause:
		pause_overlay.visible = true
	else:
		home_overlay.visible = true


func _select_difficulty(mode: int) -> void:
	var cfg := _get_game_config()
	if cfg != null:
		cfg.set_difficulty(mode)
	refresh_difficulty_ui()


func refresh_difficulty_ui() -> void:
	var game_cfg := _get_game_config()
	if game_cfg == null:
		return
	var mode: int = game_cfg.current_difficulty
	var cfg: Dictionary = game_cfg.get_difficulty_config(mode)
	var best: int = game_cfg.get_best_score(mode)

	_reticle_hip_radius = float(cfg["reticle_hip_radius"])
	_reticle_ads_radius = float(cfg["reticle_ads_radius"])
	_is_hard_precision = mode == GameConfigManager.DifficultyMode.HARD
	reticle.queue_redraw()

	home_best_score_label.text = "BEST SCORE (%s): %06d" % [str(cfg["name"]), best]
	mode_desc_label.text = str(cfg["description"])

	_style_mode_button(easy_button, mode == GameConfigManager.DifficultyMode.EASY)
	_style_mode_button(normal_button, mode == GameConfigManager.DifficultyMode.NORMAL)
	_style_mode_button(hard_button, mode == GameConfigManager.DifficultyMode.HARD)


func _style_mode_button(btn: Button, selected: bool) -> void:
	btn.modulate = Color(1.0, 0.86, 0.34, 1.0) if selected else Color(0.84, 0.90, 0.96, 0.72)


func refresh_settings_ui() -> void:
	var cfg := _get_game_config()
	if cfg == null:
		return
	_syncing_ui = true
	sensitivity_slider.value = cfg.gyro_sensitivity
	sensitivity_value_label.text = "%.2fx" % cfg.gyro_sensitivity
	invert_x_check.button_pressed = cfg.invert_gyro_x
	invert_y_check.button_pressed = cfg.invert_gyro_y
	_syncing_ui = false


func _on_sensitivity_changed(val: float) -> void:
	var cfg := _get_game_config()
	if _syncing_ui or cfg == null:
		return
	sensitivity_value_label.text = "%.2fx" % val
	cfg.set_gyro_sensitivity(val)


func _on_invert_x_toggled(pressed: bool) -> void:
	var cfg := _get_game_config()
	if _syncing_ui or cfg == null:
		return
	cfg.set_invert_gyro_x(pressed)


func _on_invert_y_toggled(pressed: bool) -> void:
	var cfg := _get_game_config()
	if _syncing_ui or cfg == null:
		return
	cfg.set_invert_gyro_y(pressed)


func set_ads_blend(blend: float) -> void:
	if not is_equal_approx(_ads_blend, blend):
		_ads_blend = clampf(blend, 0.0, 1.0)
		reticle.queue_redraw()


func set_ads_state(active: bool) -> void:
	ads_button.text = "SCOPE\nON" if active else "SCOPE\nADS"
	ads_button.modulate = Color(1.0, 0.86, 0.35, 1.0) if active else Color(0.92, 0.96, 1.0, 0.9)


func trigger_shot_feedback(hits_count: int) -> void:
	_recoil_bloom = 1.0
	if hits_count > 0:
		_hitmarker_timer = 0.24
	reticle.queue_redraw()


func set_ammo(shells: int) -> void:
	shell_1_fill.color = Color(0.86, 0.14, 0.12, 1.0) if shells >= 1 else Color(0.22, 0.22, 0.25, 0.65)
	shell_2_fill.color = Color(0.86, 0.14, 0.12, 1.0) if shells >= 2 else Color(0.22, 0.22, 0.25, 0.65)
	if not _is_reloading:
		ammo_status_label.text = "%d / 2 SHELLS" % shells
		reload_button.disabled = shells >= 2
		reload_button.modulate = Color(1.0, 1.0, 1.0, 0.45) if shells >= 2 else Color(1.0, 0.84, 0.36, 1.0)


func set_reload_stage(stage: int, stage_name: String) -> void:
	_is_reloading = stage != 0
	reload_bar.visible = _is_reloading
	if _is_reloading:
		if stage == 1:
			_reload_elapsed = 0.0
		ammo_status_label.text = "RELOAD: %s" % stage_name
		reload_button.text = stage_name
		reload_button.disabled = true
	else:
		reload_button.text = "RELOAD"
		reload_bar.value = 0.0


func update_score(score: int, streak: int, hits: int, shots: int) -> void:
	score_label.text = "SCORE  %06d" % score
	if streak >= 2:
		streak_label.text = "STREAK  x%d" % streak
		streak_label.modulate = Color(1.0, 0.82, 0.28, 1.0)
	else:
		streak_label.text = "STREAK  x%d" % streak
		streak_label.modulate = Color(0.82, 0.90, 0.95, 0.88)

	var acc := int(roundf((float(hits) / float(maxi(1, shots))) * 100.0)) if shots > 0 else 0
	accuracy_label.text = "HITS %d  •  ACC %d%%" % [hits, acc]


## Builds or resets the classic round duck-tracker icons (0=pending, 1=hit, -1=missed).
func setup_round_tracker(round_num: int, round_name: String, duck_statuses: Array[int]) -> void:
	var mode_tag := "NORMAL"
	var game_cfg := _get_game_config()
	if game_cfg != null:
		mode_tag = str(game_cfg.get_difficulty_config()["name"])
	round_title_label.text = "R%d • %s [%s]" % [round_num, round_name.to_upper(), mode_tag]

	for child in duck_tracker_row.get_children():
		child.queue_free()
	_duck_badges.clear()

	for status in duck_statuses:
		var badge := Panel.new()
		badge.custom_minimum_size = Vector2(20, 16)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style := StyleBoxFlat.new()
		style.corner_radius_top_left = 4
		style.corner_radius_top_right = 4
		style.corner_radius_bottom_left = 4
		style.corner_radius_bottom_right = 4
		badge.add_theme_stylebox_override(&"panel", style)
		duck_tracker_row.add_child(badge)
		_duck_badges.append(badge)
		_apply_badge_color(badge, status)


func update_duck_status(index: int, status: int) -> void:
	if index < 0 or index >= _duck_badges.size():
		return
	_apply_badge_color(_duck_badges[index], status)


func _apply_badge_color(badge: Panel, status: int) -> void:
	var style := badge.get_theme_stylebox(&"panel") as StyleBoxFlat
	if style == null:
		return
	if status > 0:
		style.bg_color = Color(0.98, 0.78, 0.22, 1.0)
	elif status < 0:
		style.bg_color = Color(0.75, 0.22, 0.22, 0.65)
	else:
		style.bg_color = Color(0.72, 0.78, 0.85, 0.28)


func show_round_banner(title: String, subtitle: String, duration: float = 2.4) -> void:
	round_banner_title.text = title
	round_banner_sub.text = subtitle
	round_banner.visible = true
	summary_panel.visible = false
	_banner_timer = duration


func show_game_summary(
	final_score: int,
	best_score: int,
	is_new_best: bool,
	total_hits: int,
	total_ducks: int,
	best_streak: int,
	shots: int
) -> void:
	var acc := int(roundf((float(total_hits) / float(maxi(1, shots))) * 100.0)) if shots > 0 else 0
	var best_line := "NEW BEST RECORD! (%06d)" % best_score if is_new_best else "BEST SCORE: %06d" % best_score
	summary_stats_label.text = (
		"FINAL SCORE: %06d\n" % final_score
		+ "%s\n" % best_line
		+ "DUCKS BAGGED: %d / %d\n" % [total_hits, total_ducks]
		+ "ACCURACY: %d%%   •   BEST STREAK: x%d" % [acc, best_streak]
	)
	summary_panel.visible = true
	round_banner.visible = false


func hide_summary() -> void:
	summary_panel.visible = false


## Spawns an animated floating score popup projected from the 3D hit location.
func spawn_score_popup(camera: Camera3D, world_pos: Vector3, points: int, distance_m: float, bonus_tag: String) -> void:
	var screen_size := get_viewport().get_visible_rect().size
	var screen_pos := screen_size * 0.5
	if camera != null and not camera.is_position_behind(world_pos):
		screen_pos = camera.unproject_position(world_pos)

	screen_pos.x = clampf(screen_pos.x, 120.0, screen_size.x - 120.0)
	screen_pos.y = clampf(screen_pos.y, 90.0, screen_size.y - 130.0)

	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var text := "+%d  (%dm)" % [points, int(roundf(distance_m))]
	if not bonus_tag.is_empty():
		text += "\n%s" % bonus_tag
	label.text = text
	label.add_theme_font_size_override(&"font_size", 24 if bonus_tag.is_empty() else 28)
	label.add_theme_color_override(&"font_color", Color(1.0, 0.88, 0.28, 1.0) if bonus_tag.is_empty() else Color(1.0, 0.55, 0.18, 1.0))
	label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.07, 0.1, 0.95))
	label.add_theme_constant_override(&"outline_size", 5)

	popup_layer.add_child(label)
	label.position = screen_pos - Vector2(110.0, 24.0)
	label.custom_minimum_size = Vector2(220.0, 56.0)

	_active_popups.append({
		"node": label,
		"elapsed": 0.0,
		"duration": 1.15,
		"start_y": label.position.y,
	})


func _update_floating_popups(delta: float) -> void:
	for i in range(_active_popups.size() - 1, -1, -1):
		var item: Dictionary = _active_popups[i]
		var label: Label = item["node"]
		if not is_instance_valid(label):
			_active_popups.remove_at(i)
			continue
		var elapsed := float(item["elapsed"]) + delta
		var duration := float(item["duration"])
		item["elapsed"] = elapsed

		if elapsed >= duration:
			label.queue_free()
			_active_popups.remove_at(i)
			continue

		var t := elapsed / duration
		label.position.y = float(item["start_y"]) - (t * 62.0)
		label.modulate.a = 1.0 if t < 0.55 else lerpf(1.0, 0.0, (t - 0.55) / 0.45)


func _on_reticle_draw() -> void:
	var center := reticle.size * 0.5
	var base_radius := lerpf(_reticle_hip_radius, _reticle_ads_radius, _ads_blend) + (_recoil_bloom * 16.0)
	var ring_color := Color(1.0, 0.86, 0.36, 0.9) if _ads_blend > 0.5 else Color(0.95, 0.98, 1.0, 0.8)
	var line_width := lerpf(2.0, 2.4, _ads_blend)

	reticle.draw_arc(center, base_radius, 0.0, TAU, 48, ring_color, line_width, true)
	var tick_inner := base_radius * (0.42 if _is_hard_precision else 0.55)
	var tick_outer := base_radius + (12.0 if _is_hard_precision else 10.0)
	reticle.draw_line(center + Vector2(-tick_outer, 0.0), center + Vector2(-tick_inner, 0.0), ring_color, line_width, true)
	reticle.draw_line(center + Vector2(tick_inner, 0.0), center + Vector2(tick_outer, 0.0), ring_color, line_width, true)
	reticle.draw_line(center + Vector2(0.0, -tick_outer), center + Vector2(0.0, -tick_inner), ring_color, line_width, true)
	reticle.draw_line(center + Vector2(0.0, tick_inner), center + Vector2(0.0, tick_outer), ring_color, line_width, true)

	var dot_radius := 3.6 if _is_hard_precision else 3.0
	var dot_col := Color(1.0, 0.32, 0.12, 0.98) if (_ads_blend > 0.5 or _is_hard_precision) else Color(1.0, 0.95, 0.75, 0.92)
	reticle.draw_circle(center, dot_radius, dot_col)

	if _hitmarker_timer > 0.0:
		var hm_alpha := clampf(_hitmarker_timer / 0.24, 0.0, 1.0)
		var hm_col := Color(1.0, 0.36, 0.16, hm_alpha)
		var d1 := 8.0
		var d2 := 19.0
		reticle.draw_line(center + Vector2(-d2, -d2), center + Vector2(-d1, -d1), hm_col, 3.0, true)
		reticle.draw_line(center + Vector2(d2, -d2), center + Vector2(d1, -d1), hm_col, 3.0, true)
		reticle.draw_line(center + Vector2(-d2, d2), center + Vector2(-d1, d1), hm_col, 3.0, true)
		reticle.draw_line(center + Vector2(d2, d2), center + Vector2(d1, d1), hm_col, 3.0, true)
