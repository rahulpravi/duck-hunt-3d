extends Control
class_name SettingsPanelController

## Manages the 4-tab neon-glass Settings panel (Controls, Audio, Graphics, About)
## and binds directly to GameConfigManager (`user://settings.cfg`).

signal back_requested()
signal resume_requested()
signal home_requested()
signal external_link_requested(url: String)
signal customize_hud_requested()

const APP_ICON_TEX: Texture2D = preload("res://icon.svg")

enum TabIndex {
	CONTROLS = 0,
	AUDIO = 1,
	GRAPHICS = 2,
	ABOUT = 3,
}

@onready var tab_buttons_row: HBoxContainer = $Center/SettingsCard/Margin/VBox/TabsRow
@onready var tab_body_holder: Control = $Center/SettingsCard/Margin/VBox/TabScroll/TabPages
@onready var back_button: Button = $Center/SettingsCard/Margin/VBox/FooterRow/BackButton
@onready var resume_button: Button = $Center/SettingsCard/Margin/VBox/FooterRow/SettingsResumeButton
@onready var home_button: Button = $Center/SettingsCard/Margin/VBox/FooterRow/SettingsHomeButton

var _tab_buttons: Array[Button] = []
var _tab_pages: Array[VBoxContainer] = []
var _active_tab: int = TabIndex.CONTROLS
var _syncing: bool = false
var _from_pause: bool = false

# Controls widgets
var aim_gyro_btn: Button
var aim_touch_btn: Button
var aim_hybrid_btn: Button
var gyro_sens_slider: HSlider
var _gyro_sens_val: Label
var touch_aim_sens_slider: HSlider
var _touch_aim_sens_val: Label
var ads_sens_slider: HSlider
var _ads_sens_val: Label
var invert_x_check: CheckButton
var invert_y_check: CheckButton
var vibration_check: CheckButton
var recoil_shake_check: CheckButton
var touch_size_slider: HSlider
var _touch_size_val: Label
var touch_opacity_slider: HSlider
var _touch_opacity_val: Label
var mouse_sens_slider: HSlider
var _mouse_sens_val: Label
var fullscreen_check: CheckButton
var customize_hud_btn: Button
var controls_reset_btn: Button
var _gyro_row: Control
var _touch_aim_row: Control

# Audio widgets
var master_vol_slider: HSlider
var _master_vol_val: Label
var sfx_vol_slider: HSlider
var _sfx_vol_val: Label
var ambience_vol_slider: HSlider
var _ambience_vol_val: Label
var mute_all_check: CheckButton
var audio_reset_btn: Button

# Graphics widgets
var quality_low_btn: Button
var quality_med_btn: Button
var quality_high_btn: Button
var fps_30_btn: Button
var fps_60_btn: Button
var brightness_slider: HSlider
var _brightness_val: Label
var graphics_reset_btn: Button

# About & Support widgets
var about_version_label: Label
var about_dev_label: Label
var about_privacy_label: Label
var about_credits_label: Label
var _about_scores_summary: Label
var coffee_btn: Button
var github_btn: Button
var feedback_btn: Button
var reset_scores_btn: Button
var confirm_reset_overlay: Control
var confirm_reset_label: Label
var confirm_cancel_btn: Button
var confirm_ok_btn: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_tabs_ui()
	_build_confirm_reset_dialog()
	_connect_actions()

	var cfg := _cfg()
	if cfg != null:
		cfg.settings_changed.connect(sync_from_config)
		cfg.scores_reset.connect(sync_from_config)

	select_tab(TabIndex.CONTROLS)
	sync_from_config()


func _cfg() -> GameConfigManager:
	return get_node_or_null("/root/GameConfig") as GameConfigManager


func open_panel(from_pause: bool) -> void:
	_from_pause = from_pause
	resume_button.visible = from_pause
	home_button.visible = from_pause
	if confirm_reset_overlay != null:
		confirm_reset_overlay.visible = false
	sync_from_config()
	visible = true


func is_confirm_dialog_open() -> bool:
	return confirm_reset_overlay != null and confirm_reset_overlay.visible


func close_confirm_dialog() -> void:
	if confirm_reset_overlay != null:
		confirm_reset_overlay.visible = false


func select_tab(tab_idx: int) -> void:
	_active_tab = clampi(tab_idx, TabIndex.CONTROLS, TabIndex.ABOUT)
	for i in range(_tab_pages.size()):
		_tab_pages[i].visible = i == _active_tab
		UIThemeHelper.apply_cyan_button(_tab_buttons[i], i == _active_tab, 10)
	if _active_tab == TabIndex.ABOUT:
		_refresh_about_scores_text()


func sync_from_config() -> void:
	var cfg := _cfg()
	if cfg == null:
		return
	_syncing = true

	UIThemeHelper.apply_cyan_button(aim_gyro_btn, cfg.aim_mode == GameConfigManager.AimMode.GYROSCOPE, 10)
	UIThemeHelper.apply_cyan_button(aim_touch_btn, cfg.aim_mode == GameConfigManager.AimMode.TOUCH_DRAG, 10)
	UIThemeHelper.apply_cyan_button(aim_hybrid_btn, cfg.aim_mode == GameConfigManager.AimMode.HYBRID, 10)
	if _gyro_row != null:
		_gyro_row.modulate.a = 0.55 if cfg.aim_mode == GameConfigManager.AimMode.TOUCH_DRAG else 1.0
	if _touch_aim_row != null:
		_touch_aim_row.modulate.a = 0.55 if cfg.aim_mode == GameConfigManager.AimMode.GYROSCOPE else 1.0

	gyro_sens_slider.value = cfg.gyro_sensitivity
	_gyro_sens_val.text = "%.2fx" % cfg.gyro_sensitivity
	touch_aim_sens_slider.value = cfg.touch_aim_sensitivity
	_touch_aim_sens_val.text = "%.2fx" % cfg.touch_aim_sensitivity
	ads_sens_slider.value = cfg.ads_sensitivity
	_ads_sens_val.text = "%.2fx" % cfg.ads_sensitivity
	invert_x_check.button_pressed = cfg.invert_gyro_x
	invert_y_check.button_pressed = cfg.invert_gyro_y
	vibration_check.button_pressed = cfg.vibration_enabled
	recoil_shake_check.button_pressed = cfg.camera_recoil_shake
	touch_size_slider.value = cfg.touch_button_size
	_touch_size_val.text = "%.2fx" % cfg.touch_button_size
	touch_opacity_slider.value = cfg.touch_button_opacity
	_touch_opacity_val.text = "%d%%" % int(roundf(cfg.touch_button_opacity * 100.0))

	if mouse_sens_slider != null:
		mouse_sens_slider.value = cfg.mouse_sensitivity_scale
		_mouse_sens_val.text = "%.2fx" % cfg.mouse_sensitivity_scale
	if fullscreen_check != null:
		fullscreen_check.button_pressed = cfg.fullscreen_enabled

	master_vol_slider.value = cfg.master_volume
	_master_vol_val.text = "%d%%" % int(roundf(cfg.master_volume * 100.0))
	sfx_vol_slider.value = cfg.sfx_volume
	_sfx_vol_val.text = "%d%%" % int(roundf(cfg.sfx_volume * 100.0))
	ambience_vol_slider.value = cfg.ambience_volume
	_ambience_vol_val.text = "%d%%" % int(roundf(cfg.ambience_volume * 100.0))
	mute_all_check.button_pressed = cfg.mute_all

	UIThemeHelper.apply_cyan_button(quality_low_btn, cfg.quality_preset == GameConfigManager.QualityPreset.LOW, 10)
	UIThemeHelper.apply_cyan_button(quality_med_btn, cfg.quality_preset == GameConfigManager.QualityPreset.MEDIUM, 10)
	UIThemeHelper.apply_cyan_button(quality_high_btn, cfg.quality_preset == GameConfigManager.QualityPreset.HIGH, 10)
	UIThemeHelper.apply_cyan_button(fps_30_btn, cfg.fps_limit <= 30, 10)
	UIThemeHelper.apply_cyan_button(fps_60_btn, cfg.fps_limit > 30, 10)
	brightness_slider.value = cfg.brightness_exposure
	_brightness_val.text = "%.2f" % cfg.brightness_exposure

	_refresh_about_scores_text()
	_syncing = false


func _refresh_about_scores_text() -> void:
	var cfg := _cfg()
	if cfg == null or _about_scores_summary == null:
		return
	var e_s := cfg.get_best_score(GameConfigManager.DifficultyMode.EASY)
	var e_st := cfg.get_best_stars(GameConfigManager.DifficultyMode.EASY)
	var n_s := cfg.get_best_score(GameConfigManager.DifficultyMode.NORMAL)
	var n_st := cfg.get_best_stars(GameConfigManager.DifficultyMode.NORMAL)
	var h_s := cfg.get_best_score(GameConfigManager.DifficultyMode.HARD)
	var h_st := cfg.get_best_stars(GameConfigManager.DifficultyMode.HARD)
	_about_scores_summary.text = (
		"Saved Records — Easy: %06d (%d/3★)  •  Normal: %06d (%d/3★)  •  Hard: %06d (%d/3★)"
		% [e_s, e_st, n_s, n_st, h_s, h_st]
	)


func _build_tabs_ui() -> void:
	var tab_names: Array[String] = ["CONTROLS", "AUDIO", "GRAPHICS", "ABOUT"]
	for i in range(tab_names.size()):
		var tbtn := Button.new()
		tbtn.name = "%sTabBtn" % tab_names[i].capitalize()
		tbtn.text = tab_names[i]
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbtn.custom_minimum_size = Vector2(0, 42)
		tbtn.add_theme_font_size_override(&"font_size", 15)
		UIThemeHelper.apply_cyan_button(tbtn, i == 0, 10)
		var captured := i
		tbtn.pressed.connect(func() -> void: select_tab(captured))
		tab_buttons_row.add_child(tbtn)
		_tab_buttons.append(tbtn)

		var page := VBoxContainer.new()
		page.name = "%sPage" % tab_names[i].capitalize()
		page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		page.add_theme_constant_override(&"separation", 10)
		page.visible = i == 0
		tab_body_holder.add_child(page)
		_tab_pages.append(page)

	_build_controls_tab(_tab_pages[TabIndex.CONTROLS])
	_build_audio_tab(_tab_pages[TabIndex.AUDIO])
	_build_graphics_tab(_tab_pages[TabIndex.GRAPHICS])
	_build_about_tab(_tab_pages[TabIndex.ABOUT])


func _build_controls_tab(page: VBoxContainer) -> void:
	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override(&"separation", 8)
	page.add_child(mode_row)
	var mode_lbl := _make_row_label("Aiming Mode")
	mode_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_row.add_child(mode_lbl)
	aim_gyro_btn = _make_pill_option("Gyroscope", 112)
	aim_touch_btn = _make_pill_option("Touch Drag", 118)
	aim_hybrid_btn = _make_pill_option("Hybrid", 96)
	mode_row.add_child(aim_gyro_btn)
	mode_row.add_child(aim_touch_btn)
	mode_row.add_child(aim_hybrid_btn)

	var s1 := _add_slider_row(page, "Gyro Sensitivity", 0.4, 3.0, 0.05, 1.2)
	_gyro_row = s1["row"] as Control
	gyro_sens_slider = s1["slider"]
	_gyro_sens_val = s1["value"]

	var st := _add_slider_row(page, "Touch Aim Sensitivity", 0.4, 2.5, 0.05, 1.0)
	_touch_aim_row = st["row"] as Control
	touch_aim_sens_slider = st["slider"]
	_touch_aim_sens_val = st["value"]

	var s2 := _add_slider_row(page, "ADS Scope Sensitivity", 0.2, 0.9, 0.05, 0.45)
	ads_sens_slider = s2["slider"]
	_ads_sens_val = s2["value"]

	invert_x_check = _add_toggle_row(page, "Invert Gyro Left / Right")
	invert_y_check = _add_toggle_row(page, "Invert Gyro Up / Down")
	vibration_check = _add_toggle_row(page, "Vibration / Haptic Feedback")
	recoil_shake_check = _add_toggle_row(page, "Camera Recoil Shake")

	var s3 := _add_slider_row(page, "Touch Button Size", 0.8, 1.3, 0.05, 1.0)
	touch_size_slider = s3["slider"]
	_touch_size_val = s3["value"]

	var s4 := _add_slider_row(page, "Touch Button Opacity", 0.5, 1.0, 0.05, 1.0)
	touch_opacity_slider = s4["slider"]
	_touch_opacity_val = s4["value"]

	var is_pc := GameConfigManager.is_pc_platform()
	var s5 := _add_slider_row(page, "Mouse Sensitivity (PC)", 0.4, 2.5, 0.05, 1.0)
	mouse_sens_slider = s5["slider"]
	_mouse_sens_val = s5["value"]
	(s5["row"] as Control).visible = is_pc

	fullscreen_check = _add_toggle_row(page, "Fullscreen Display (PC)")
	fullscreen_check.visible = is_pc

	var ctrl_actions := HBoxContainer.new()
	ctrl_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	ctrl_actions.add_theme_constant_override(&"separation", 12)
	page.add_child(ctrl_actions)

	customize_hud_btn = Button.new()
	customize_hud_btn.name = "CustomizeHudLayoutButton"
	customize_hud_btn.text = "CUSTOMIZE HUD LAYOUT"
	customize_hud_btn.custom_minimum_size = Vector2(248, 42)
	customize_hud_btn.add_theme_font_size_override(&"font_size", 15)
	UIThemeHelper.apply_cyan_button(customize_hud_btn, true, 10)
	ctrl_actions.add_child(customize_hud_btn)

	controls_reset_btn = Button.new()
	controls_reset_btn.name = "ControlsResetButton"
	controls_reset_btn.text = "RESET TO DEFAULT"
	controls_reset_btn.custom_minimum_size = Vector2(210, 42)
	controls_reset_btn.add_theme_font_size_override(&"font_size", 15)
	UIThemeHelper.apply_cyan_button(controls_reset_btn, false, 10)
	ctrl_actions.add_child(controls_reset_btn)


func _build_audio_tab(page: VBoxContainer) -> void:
	var m := _add_slider_row(page, "Master Volume", 0.0, 1.0, 0.05, 1.0)
	master_vol_slider = m["slider"]
	_master_vol_val = m["value"]

	var sfx := _add_slider_row(page, "SFX Volume (Shotgun & Ducks)", 0.0, 1.0, 0.05, 1.0)
	sfx_vol_slider = sfx["slider"]
	_sfx_vol_val = sfx["value"]

	var amb := _add_slider_row(page, "Lake Ambience Volume", 0.0, 1.0, 0.05, 1.0)
	ambience_vol_slider = amb["slider"]
	_ambience_vol_val = amb["value"]

	mute_all_check = _add_toggle_row(page, "Mute All Audio")
	audio_reset_btn = _add_reset_row(page, "RESET TO DEFAULT")


func _build_graphics_tab(page: VBoxContainer) -> void:
	var q_row := HBoxContainer.new()
	q_row.add_theme_constant_override(&"separation", 10)
	page.add_child(q_row)
	var q_lbl := _make_row_label("Quality Preset")
	q_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q_row.add_child(q_lbl)
	quality_low_btn = _make_pill_option("LOW", 92)
	quality_med_btn = _make_pill_option("MEDIUM", 102)
	quality_high_btn = _make_pill_option("HIGH", 92)
	q_row.add_child(quality_low_btn)
	q_row.add_child(quality_med_btn)
	q_row.add_child(quality_high_btn)

	var fps_row := HBoxContainer.new()
	fps_row.add_theme_constant_override(&"separation", 10)
	page.add_child(fps_row)
	var fps_lbl := _make_row_label("FPS Limit")
	fps_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fps_row.add_child(fps_lbl)
	fps_30_btn = _make_pill_option("30 FPS Battery Saver", 178)
	fps_60_btn = _make_pill_option("60 FPS", 96)
	fps_row.add_child(fps_30_btn)
	fps_row.add_child(fps_60_btn)

	var b := _add_slider_row(page, "Brightness / Exposure", 0.85, 1.25, 0.01, 1.10)
	brightness_slider = b["slider"]
	_brightness_val = b["value"]

	graphics_reset_btn = _add_reset_row(page, "RESET TO DEFAULT")


func _build_about_tab(page: VBoxContainer) -> void:
	var info_card := PanelContainer.new()
	info_card.add_theme_stylebox_override(&"panel", UIThemeHelper.make_glass_panel_style(14, 0.72, UIThemeHelper.CYAN_SOFT))
	page.add_child(info_card)

	var m := MarginContainer.new()
	m.add_theme_constant_override(&"margin_left", 16)
	m.add_theme_constant_override(&"margin_top", 12)
	m.add_theme_constant_override(&"margin_right", 16)
	m.add_theme_constant_override(&"margin_bottom", 12)
	info_card.add_child(m)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override(&"separation", 14)
	m.add_child(hdr)

	var logo_frame := PanelContainer.new()
	logo_frame.custom_minimum_size = Vector2(74, 74)
	logo_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	logo_frame.add_theme_stylebox_override(&"panel", UIThemeHelper.make_glass_panel_style(12, 0.85, UIThemeHelper.CYAN_GLOW))
	hdr.add_child(logo_frame)

	var logo_pad := MarginContainer.new()
	logo_pad.add_theme_constant_override(&"margin_left", 6)
	logo_pad.add_theme_constant_override(&"margin_top", 6)
	logo_pad.add_theme_constant_override(&"margin_right", 6)
	logo_pad.add_theme_constant_override(&"margin_bottom", 6)
	logo_frame.add_child(logo_pad)

	var logo_tex := TextureRect.new()
	logo_tex.texture = APP_ICON_TEX
	logo_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_pad.add_child(logo_tex)

	var iv := VBoxContainer.new()
	iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	iv.add_theme_constant_override(&"separation", 3)
	hdr.add_child(iv)

	var title := Label.new()
	title.text = "DUCK HUNT 3D"
	title.add_theme_font_size_override(&"font_size", 20)
	title.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_WHITE)
	iv.add_child(title)

	about_version_label = Label.new()
	about_version_label.text = "%s • Built with Godot 4" % GameHUD.APP_VERSION
	about_version_label.add_theme_font_size_override(&"font_size", 14)
	about_version_label.add_theme_color_override(&"font_color", UIThemeHelper.CYAN_GLOW)
	iv.add_child(about_version_label)

	about_dev_label = Label.new()
	about_dev_label.text = "Developed by %s • %s" % [GameHUD.DEVELOPER_NAME, GameHUD.STUDIO_NAME]
	about_dev_label.add_theme_font_size_override(&"font_size", 15)
	about_dev_label.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_WHITE)
	iv.add_child(about_dev_label)

	about_privacy_label = Label.new()
	about_privacy_label.text = "100% Offline • No ads, no tracking, zero personal data collected"
	about_privacy_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about_privacy_label.add_theme_font_size_override(&"font_size", 13)
	about_privacy_label.add_theme_color_override(&"font_color", Color(0.56, 0.94, 0.78, 0.95))
	iv.add_child(about_privacy_label)

	about_credits_label = Label.new()
	about_credits_label.text = "Sky HDRI: Poly Haven (CC0) • 3D Models: Sketchfab Creators"
	about_credits_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about_credits_label.add_theme_font_size_override(&"font_size", 12)
	about_credits_label.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_MUTED)
	iv.add_child(about_credits_label)

	# Support Indie Development Card
	var support_box := VBoxContainer.new()
	support_box.add_theme_constant_override(&"separation", 6)
	page.add_child(support_box)

	var coffee_wrap := HBoxContainer.new()
	coffee_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	support_box.add_child(coffee_wrap)

	coffee_btn = Button.new()
	coffee_btn.name = "BuyMeACoffeeButton"
	coffee_btn.text = "☕ Buy Me a Coffee"
	coffee_btn.custom_minimum_size = Vector2(310, 46)
	coffee_btn.add_theme_font_size_override(&"font_size", 17)
	UIThemeHelper.apply_amber_pill_button(coffee_btn, 23)
	coffee_wrap.add_child(coffee_btn)

	var coffee_sub := Label.new()
	coffee_sub.text = "Enjoying the game? Support indie development!"
	coffee_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coffee_sub.add_theme_font_size_override(&"font_size", 13)
	coffee_sub.add_theme_color_override(&"font_color", Color(1.0, 0.89, 0.56, 0.95))
	support_box.add_child(coffee_sub)

	var links_row := HBoxContainer.new()
	links_row.alignment = BoxContainer.ALIGNMENT_CENTER
	links_row.add_theme_constant_override(&"separation", 12)
	support_box.add_child(links_row)

	github_btn = Button.new()
	github_btn.name = "GitHubButton"
	github_btn.text = "GitHub"
	github_btn.custom_minimum_size = Vector2(150, 38)
	github_btn.add_theme_font_size_override(&"font_size", 14)
	UIThemeHelper.apply_cyan_button(github_btn, false, 10)
	links_row.add_child(github_btn)

	feedback_btn = Button.new()
	feedback_btn.name = "FeedbackButton"
	feedback_btn.text = "Contact / Feedback"
	feedback_btn.custom_minimum_size = Vector2(190, 38)
	feedback_btn.add_theme_font_size_override(&"font_size", 14)
	UIThemeHelper.apply_cyan_button(feedback_btn, false, 10)
	links_row.add_child(feedback_btn)

	_about_scores_summary = Label.new()
	_about_scores_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_about_scores_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_about_scores_summary.add_theme_font_size_override(&"font_size", 13)
	_about_scores_summary.add_theme_color_override(&"font_color", UIThemeHelper.GOLD_ACCENT)
	page.add_child(_about_scores_summary)

	var danger_row := HBoxContainer.new()
	danger_row.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_child(danger_row)

	reset_scores_btn = Button.new()
	reset_scores_btn.name = "ResetBestScoresButton"
	reset_scores_btn.text = "RESET BEST SCORES"
	reset_scores_btn.custom_minimum_size = Vector2(230, 40)
	reset_scores_btn.add_theme_font_size_override(&"font_size", 14)
	UIThemeHelper.apply_crimson_button(reset_scores_btn, 10)
	danger_row.add_child(reset_scores_btn)


func _build_confirm_reset_dialog() -> void:
	confirm_reset_overlay = Control.new()
	confirm_reset_overlay.name = "ConfirmResetDialog"
	confirm_reset_overlay.visible = false
	confirm_reset_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(confirm_reset_overlay)

	var scrim := Panel.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scrim_sb := StyleBoxFlat.new()
	scrim_sb.bg_color = Color(0.02, 0.04, 0.08, 0.72)
	scrim.add_theme_stylebox_override(&"panel", scrim_sb)
	confirm_reset_overlay.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	confirm_reset_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(430, 0)
	card.add_theme_stylebox_override(&"panel", UIThemeHelper.make_glass_panel_style(16, 0.96, UIThemeHelper.CRIMSON_GLOW))
	center.add_child(card)

	var m := MarginContainer.new()
	m.add_theme_constant_override(&"margin_left", 24)
	m.add_theme_constant_override(&"margin_top", 22)
	m.add_theme_constant_override(&"margin_right", 24)
	m.add_theme_constant_override(&"margin_bottom", 22)
	card.add_child(m)

	var v := VBoxContainer.new()
	v.add_theme_constant_override(&"separation", 16)
	m.add_child(v)

	confirm_reset_label = Label.new()
	confirm_reset_label.text = "Reset all saved scores & stars?"
	confirm_reset_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	confirm_reset_label.add_theme_font_size_override(&"font_size", 21)
	confirm_reset_label.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_WHITE)
	v.add_child(confirm_reset_label)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 14)
	v.add_child(row)

	confirm_cancel_btn = Button.new()
	confirm_cancel_btn.name = "CancelResetButton"
	confirm_cancel_btn.text = "CANCEL"
	confirm_cancel_btn.custom_minimum_size = Vector2(150, 46)
	confirm_cancel_btn.add_theme_font_size_override(&"font_size", 16)
	UIThemeHelper.apply_cyan_button(confirm_cancel_btn, false, 12)
	row.add_child(confirm_cancel_btn)

	confirm_ok_btn = Button.new()
	confirm_ok_btn.name = "ConfirmResetButton"
	confirm_ok_btn.text = "CONFIRM"
	confirm_ok_btn.custom_minimum_size = Vector2(150, 46)
	confirm_ok_btn.add_theme_font_size_override(&"font_size", 16)
	UIThemeHelper.apply_crimson_button(confirm_ok_btn, 12)
	row.add_child(confirm_ok_btn)


func _connect_actions() -> void:
	back_button.pressed.connect(func() -> void: back_requested.emit())
	resume_button.pressed.connect(func() -> void: resume_requested.emit())
	home_button.pressed.connect(func() -> void: home_requested.emit())

	aim_gyro_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().set_aim_mode(GameConfigManager.AimMode.GYROSCOPE)
	)
	aim_touch_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().set_aim_mode(GameConfigManager.AimMode.TOUCH_DRAG)
	)
	aim_hybrid_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().set_aim_mode(GameConfigManager.AimMode.HYBRID)
	)

	gyro_sens_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing and _cfg() != null:
			_gyro_sens_val.text = "%.2fx" % v
			_cfg().set_gyro_sensitivity(v)
	)
	touch_aim_sens_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing and _cfg() != null:
			_touch_aim_sens_val.text = "%.2fx" % v
			_cfg().set_touch_aim_sensitivity(v)
	)
	ads_sens_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing and _cfg() != null:
			_ads_sens_val.text = "%.2fx" % v
			_cfg().set_ads_sensitivity(v)
	)
	invert_x_check.toggled.connect(func(p: bool) -> void:
		if not _syncing and _cfg() != null:
			_cfg().set_invert_gyro_x(p)
	)
	invert_y_check.toggled.connect(func(p: bool) -> void:
		if not _syncing and _cfg() != null:
			_cfg().set_invert_gyro_y(p)
	)
	vibration_check.toggled.connect(func(p: bool) -> void:
		if not _syncing and _cfg() != null:
			_cfg().set_vibration_enabled(p)
	)
	recoil_shake_check.toggled.connect(func(p: bool) -> void:
		if not _syncing and _cfg() != null:
			_cfg().set_camera_recoil_shake(p)
	)
	touch_size_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing and _cfg() != null:
			_touch_size_val.text = "%.2fx" % v
			_cfg().set_touch_button_size(v)
	)
	touch_opacity_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing and _cfg() != null:
			_touch_opacity_val.text = "%d%%" % int(roundf(v * 100.0))
			_cfg().set_touch_button_opacity(v)
	)
	mouse_sens_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing and _cfg() != null:
			_mouse_sens_val.text = "%.2fx" % v
			_cfg().set_mouse_sensitivity_scale(v)
	)
	fullscreen_check.toggled.connect(func(p: bool) -> void:
		if not _syncing and _cfg() != null:
			_cfg().set_fullscreen_enabled(p)
	)
	customize_hud_btn.pressed.connect(func() -> void:
		customize_hud_requested.emit()
	)
	controls_reset_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().reset_controls_defaults()
	)

	master_vol_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing and _cfg() != null:
			_master_vol_val.text = "%d%%" % int(roundf(v * 100.0))
			_cfg().set_master_volume(v)
	)
	sfx_vol_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing and _cfg() != null:
			_sfx_vol_val.text = "%d%%" % int(roundf(v * 100.0))
			_cfg().set_sfx_volume(v)
	)
	ambience_vol_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing and _cfg() != null:
			_ambience_vol_val.text = "%d%%" % int(roundf(v * 100.0))
			_cfg().set_ambience_volume(v)
	)
	mute_all_check.toggled.connect(func(p: bool) -> void:
		if not _syncing and _cfg() != null:
			_cfg().set_mute_all(p)
	)
	audio_reset_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().reset_audio_defaults()
	)

	quality_low_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().set_quality_preset(GameConfigManager.QualityPreset.LOW)
	)
	quality_med_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().set_quality_preset(GameConfigManager.QualityPreset.MEDIUM)
	)
	quality_high_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().set_quality_preset(GameConfigManager.QualityPreset.HIGH)
	)
	fps_30_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().set_fps_limit(30)
	)
	fps_60_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().set_fps_limit(60)
	)
	brightness_slider.value_changed.connect(func(v: float) -> void:
		if not _syncing and _cfg() != null:
			_brightness_val.text = "%.2f" % v
			_cfg().set_brightness_exposure(v)
	)
	graphics_reset_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().reset_graphics_defaults()
	)

	coffee_btn.pressed.connect(func() -> void:
		external_link_requested.emit(GameHUD.BUY_ME_A_COFFEE_URL)
	)
	github_btn.pressed.connect(func() -> void:
		external_link_requested.emit(GameHUD.GITHUB_URL)
	)
	feedback_btn.pressed.connect(func() -> void:
		external_link_requested.emit(GameHUD.FEEDBACK_URL)
	)

	reset_scores_btn.pressed.connect(func() -> void:
		confirm_reset_overlay.visible = true
	)
	confirm_cancel_btn.pressed.connect(close_confirm_dialog)
	confirm_ok_btn.pressed.connect(func() -> void:
		if _cfg() != null:
			_cfg().reset_best_scores()
		close_confirm_dialog()
	)


func _make_row_label(text_str: String) -> Label:
	var lbl := Label.new()
	lbl.text = text_str
	lbl.add_theme_font_size_override(&"font_size", 16)
	lbl.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_WHITE)
	return lbl


func _make_pill_option(text_str: String, min_w: int) -> Button:
	var btn := Button.new()
	btn.text = text_str
	btn.custom_minimum_size = Vector2(min_w, 38)
	btn.add_theme_font_size_override(&"font_size", 14)
	UIThemeHelper.apply_cyan_button(btn, false, 10)
	return btn


func _add_slider_row(parent: VBoxContainer, label_text: String, min_v: float, max_v: float, step_v: float, def_v: float) -> Dictionary:
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 2)
	parent.add_child(box)

	var hdr := HBoxContainer.new()
	box.add_child(hdr)
	var lbl := _make_row_label(label_text)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(lbl)

	var val_lbl := Label.new()
	val_lbl.add_theme_font_size_override(&"font_size", 16)
	val_lbl.add_theme_color_override(&"font_color", UIThemeHelper.GOLD_ACCENT)
	hdr.add_child(val_lbl)

	var slider := HSlider.new()
	slider.custom_minimum_size = Vector2(0, 28)
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step_v
	slider.value = def_v
	UIThemeHelper.style_hslider(slider)
	box.add_child(slider)

	return {"row": box, "slider": slider, "value": val_lbl}


func _add_toggle_row(parent: VBoxContainer, label_text: String) -> CheckButton:
	var cb := CheckButton.new()
	cb.text = label_text
	cb.custom_minimum_size = Vector2(0, 38)
	cb.focus_mode = Control.FOCUS_NONE
	cb.add_theme_font_size_override(&"font_size", 16)
	cb.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_WHITE)
	parent.add_child(cb)
	return cb


func _add_reset_row(parent: VBoxContainer, label_text: String) -> Button:
	var wrap := HBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(wrap)

	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(230, 42)
	btn.add_theme_font_size_override(&"font_size", 15)
	UIThemeHelper.apply_cyan_button(btn, false, 10)
	wrap.add_child(btn)
	return btn
