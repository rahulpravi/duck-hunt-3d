extends Control
class_name SettingsPanelController

## AAA landscape two-column Settings panel (Controls, Audio, Graphics, About)
## bound directly to GameConfigManager (`user://settings.cfg`).

signal back_requested()
signal resume_requested()
signal home_requested()
signal external_link_requested(url: String)
signal customize_hud_requested()

const APP_ICON_TEX: Texture2D = preload("res://icon.svg")
const STUDIO_LOGO_TEX: Texture2D = preload("res://assets/ui/codeduck_studio_logo.svg")

enum TabIndex {
	CONTROLS = 0,
	AUDIO = 1,
	GRAPHICS = 2,
	ABOUT = 3,
}

@onready var tab_buttons_col: VBoxContainer = $SettingsCard/MainHBox/Sidebar/Margin/SidebarVBox/TabsColumn
@onready var tab_scroll: ScrollContainer = $SettingsCard/MainHBox/ContentPanel/TabScroll
@onready var tab_body_holder: Control = $SettingsCard/MainHBox/ContentPanel/TabScroll/TabPadRight/TabPages
@onready var back_button: Button = $SettingsCard/MainHBox/Sidebar/Margin/SidebarVBox/SidebarFooter/BackButton
@onready var resume_button: Button = $SettingsCard/MainHBox/Sidebar/Margin/SidebarVBox/SidebarFooter/SettingsResumeButton
@onready var home_button: Button = $SettingsCard/MainHBox/Sidebar/Margin/SidebarVBox/SidebarFooter/SettingsHomeButton

var _tab_buttons: Array[Button] = []
var _tab_bars: Array[ColorRect] = []
var _tab_icons: Array[Control] = []
var _tab_labels: Array[Label] = []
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
var invert_x_check: NeonToggleSwitch
var invert_y_check: NeonToggleSwitch
var vibration_check: NeonToggleSwitch
var recoil_shake_check: NeonToggleSwitch
var touch_size_slider: HSlider
var _touch_size_val: Label
var touch_opacity_slider: HSlider
var _touch_opacity_val: Label
var mouse_sens_slider: HSlider
var _mouse_sens_val: Label
var fullscreen_check: NeonToggleSwitch
var customize_hud_btn: Button
var controls_reset_btn: Button
var _gyro_row: Control
var _touch_aim_row: Control
var _pc_display_card: Control

# Audio widgets
var master_vol_slider: HSlider
var _master_vol_val: Label
var sfx_vol_slider: HSlider
var _sfx_vol_val: Label
var ambience_vol_slider: HSlider
var _ambience_vol_val: Label
var mute_all_check: NeonToggleSwitch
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
var studio_logo_rect: TextureRect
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
	UIThemeHelper.style_vscrollbar(tab_scroll.get_v_scroll_bar())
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
	if from_pause:
		UIThemeHelper.apply_crimson_button(resume_button, 12)
		UIThemeHelper.apply_cyan_button(home_button, false, 10)
		back_button.text = "BACK"
		back_button.custom_minimum_size = Vector2(0, 38)
		UIThemeHelper.apply_muted_reset_button(back_button, 10)
	else:
		back_button.text = "DONE"
		back_button.custom_minimum_size = Vector2(0, 44)
		UIThemeHelper.apply_crimson_button(back_button, 12)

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
		var is_active := i == _active_tab
		_tab_pages[i].visible = is_active
		_style_sidebar_tab(i, is_active)
	if tab_scroll != null:
		tab_scroll.scroll_vertical = 0
	if _active_tab == TabIndex.ABOUT:
		_refresh_about_scores_text()


func _style_sidebar_tab(idx: int, active: bool) -> void:
	var btn := _tab_buttons[idx]
	if active:
		var act_sb := StyleBoxFlat.new()
		act_sb.bg_color = UIThemeHelper.ACTIVE_TAB_BG
		act_sb.corner_radius_top_left = 8
		act_sb.corner_radius_top_right = 8
		act_sb.corner_radius_bottom_right = 8
		act_sb.corner_radius_bottom_left = 8
		act_sb.border_width_left = 1
		act_sb.border_width_top = 1
		act_sb.border_width_right = 1
		act_sb.border_width_bottom = 1
		act_sb.border_color = Color(0.22, 0.74, 0.97, 0.42)
		btn.add_theme_stylebox_override(&"normal", act_sb)
		btn.add_theme_stylebox_override(&"hover", act_sb)
		btn.add_theme_stylebox_override(&"pressed", act_sb)
		_tab_bars[idx].color = UIThemeHelper.CYAN_GLOW
		_tab_labels[idx].add_theme_color_override(&"font_color", UIThemeHelper.TEXT_WHITE)
	else:
		var idle_sb := StyleBoxEmpty.new()
		var hov_sb := StyleBoxFlat.new()
		hov_sb.bg_color = Color(0.055, 0.125, 0.215, 0.75)
		hov_sb.corner_radius_top_left = 8
		hov_sb.corner_radius_top_right = 8
		hov_sb.corner_radius_bottom_right = 8
		hov_sb.corner_radius_bottom_left = 8
		btn.add_theme_stylebox_override(&"normal", idle_sb)
		btn.add_theme_stylebox_override(&"hover", hov_sb)
		btn.add_theme_stylebox_override(&"pressed", hov_sb)
		_tab_bars[idx].color = Color(0.0, 0.0, 0.0, 0.0)
		_tab_labels[idx].add_theme_color_override(&"font_color", UIThemeHelper.TEXT_MUTED)
	btn.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	_tab_icons[idx].queue_redraw()


func sync_from_config() -> void:
	var cfg := _cfg()
	if cfg == null:
		return
	_syncing = true

	UIThemeHelper.apply_segmented_option(aim_gyro_btn, cfg.aim_mode == GameConfigManager.AimMode.GYROSCOPE, 8)
	UIThemeHelper.apply_segmented_option(aim_touch_btn, cfg.aim_mode == GameConfigManager.AimMode.TOUCH_DRAG, 8)
	UIThemeHelper.apply_segmented_option(aim_hybrid_btn, cfg.aim_mode == GameConfigManager.AimMode.HYBRID, 8)
	if _gyro_row != null:
		_gyro_row.modulate.a = 0.52 if cfg.aim_mode == GameConfigManager.AimMode.TOUCH_DRAG else 1.0
	if _touch_aim_row != null:
		_touch_aim_row.modulate.a = 0.52 if cfg.aim_mode == GameConfigManager.AimMode.GYROSCOPE else 1.0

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

	UIThemeHelper.apply_segmented_option(quality_low_btn, cfg.quality_preset == GameConfigManager.QualityPreset.LOW, 8)
	UIThemeHelper.apply_segmented_option(quality_med_btn, cfg.quality_preset == GameConfigManager.QualityPreset.MEDIUM, 8)
	UIThemeHelper.apply_segmented_option(quality_high_btn, cfg.quality_preset == GameConfigManager.QualityPreset.HIGH, 8)
	UIThemeHelper.apply_segmented_option(fps_30_btn, cfg.fps_limit <= 30, 8)
	UIThemeHelper.apply_segmented_option(fps_60_btn, cfg.fps_limit > 30, 8)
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
		"Best Records — Easy: %06d (%d/3★)  •  Normal: %06d (%d/3★)  •  Hard: %06d (%d/3★)"
		% [e_s, e_st, n_s, n_st, h_s, h_st]
	)


func _build_tabs_ui() -> void:
	var tab_names: Array[String] = ["CONTROLS", "AUDIO", "GRAPHICS", "ABOUT"]
	for i in range(tab_names.size()):
		var tbtn := Button.new()
		tbtn.name = "%sTabBtn" % tab_names[i].capitalize()
		tbtn.custom_minimum_size = Vector2(0, 46)
		tbtn.focus_mode = Control.FOCUS_NONE
		tbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		var row := HBoxContainer.new()
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override(&"separation", 10)
		tbtn.add_child(row)

		var bar := ColorRect.new()
		bar.custom_minimum_size = Vector2(4, 0)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(bar)

		var icon := Control.new()
		icon.custom_minimum_size = Vector2(22, 22)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var captured_i := i
		icon.draw.connect(func() -> void: _draw_tab_icon(_tab_icons[captured_i], captured_i, captured_i == _active_tab))
		row.add_child(icon)

		var lbl := Label.new()
		lbl.text = tab_names[i]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.add_theme_font_size_override(&"font_size", 15)
		row.add_child(lbl)

		tbtn.pressed.connect(func() -> void: select_tab(captured_i))
		tab_buttons_col.add_child(tbtn)
		_tab_buttons.append(tbtn)
		_tab_bars.append(bar)
		_tab_icons.append(icon)
		_tab_labels.append(lbl)

		var page := VBoxContainer.new()
		page.name = "%sPage" % tab_names[i].capitalize()
		page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		page.add_theme_constant_override(&"separation", 14)
		page.visible = i == 0
		tab_body_holder.add_child(page)
		_tab_pages.append(page)

	_build_controls_tab(_tab_pages[TabIndex.CONTROLS])
	_build_audio_tab(_tab_pages[TabIndex.AUDIO])
	_build_graphics_tab(_tab_pages[TabIndex.GRAPHICS])
	_build_about_tab(_tab_pages[TabIndex.ABOUT])


func _draw_tab_icon(ctrl: Control, tab_idx: int, active: bool) -> void:
	var c := ctrl.size * 0.5
	var col := UIThemeHelper.CYAN_GLOW if active else UIThemeHelper.TEXT_MUTED
	if tab_idx == TabIndex.CONTROLS:
		ctrl.draw_arc(c, 7.0, 0.0, TAU, 20, col, 1.8, true)
		ctrl.draw_circle(c, 2.0, col)
		ctrl.draw_line(c + Vector2(-9.5, 0.0), c + Vector2(-4.5, 0.0), col, 1.8, true)
		ctrl.draw_line(c + Vector2(4.5, 0.0), c + Vector2(9.5, 0.0), col, 1.8, true)
		ctrl.draw_line(c + Vector2(0.0, -9.5), c + Vector2(0.0, -4.5), col, 1.8, true)
		ctrl.draw_line(c + Vector2(0.0, 4.5), c + Vector2(0.0, 9.5), col, 1.8, true)
	elif tab_idx == TabIndex.AUDIO:
		ctrl.draw_colored_polygon(PackedVector2Array([
			c + Vector2(-8.0, -3.5),
			c + Vector2(-4.0, -3.5),
			c + Vector2(1.0, -7.5),
			c + Vector2(1.0, 7.5),
			c + Vector2(-4.0, 3.5),
			c + Vector2(-8.0, 3.5),
		]), col)
		ctrl.draw_arc(c + Vector2(1.0, 0.0), 4.5, -0.75, 0.75, 10, col, 1.8, true)
		ctrl.draw_arc(c + Vector2(1.0, 0.0), 8.0, -0.75, 0.75, 12, col, 1.8, true)
	elif tab_idx == TabIndex.GRAPHICS:
		ctrl.draw_rect(Rect2(c.x - 9.0, c.y - 7.0, 18.0, 12.0), col, false, 1.8)
		ctrl.draw_line(c + Vector2(-4.0, 8.0), c + Vector2(4.0, 8.0), col, 2.0, true)
		ctrl.draw_line(c + Vector2(0.0, 5.0), c + Vector2(0.0, 8.0), col, 1.8, true)
	elif tab_idx == TabIndex.ABOUT:
		ctrl.draw_arc(c, 8.5, 0.0, TAU, 24, col, 1.8, true)
		ctrl.draw_circle(c + Vector2(0.0, -4.0), 1.3, col)
		ctrl.draw_line(c + Vector2(0.0, -1.0), c + Vector2(0.0, 5.0), col, 2.0, true)


func _build_controls_tab(page: VBoxContainer) -> void:
	var is_pc := GameConfigManager.is_pc_platform()

	var aim_card := _add_section_card(page, "AIMING & SENSITIVITY")
	var aim_segs := _add_segmented_row(aim_card, "Aiming Mode", [
		{"text": "Gyroscope", "width": 106},
		{"text": "Touch Drag", "width": 112},
		{"text": "Hybrid", "width": 88},
	])
	aim_gyro_btn = aim_segs[0]
	aim_touch_btn = aim_segs[1]
	aim_hybrid_btn = aim_segs[2]
	_add_divider(aim_card)

	var s1 := _add_slider_row(aim_card, "Gyro Sensitivity", 0.4, 3.0, 0.05, 1.2)
	_gyro_row = s1["row"] as Control
	gyro_sens_slider = s1["slider"]
	_gyro_sens_val = s1["value"]

	var st := _add_slider_row(aim_card, "Touch Aim Sensitivity", 0.4, 2.5, 0.05, 1.0)
	_touch_aim_row = st["row"] as Control
	touch_aim_sens_slider = st["slider"]
	_touch_aim_sens_val = st["value"]

	var s2 := _add_slider_row(aim_card, "ADS Scope Sensitivity", 0.2, 0.9, 0.05, 0.45)
	ads_sens_slider = s2["slider"]
	_ads_sens_val = s2["value"]

	var s5 := _add_slider_row(aim_card, "Mouse Sensitivity (PC)", 0.4, 2.5, 0.05, 1.0)
	mouse_sens_slider = s5["slider"]
	_mouse_sens_val = s5["value"]
	(s5["row"] as Control).visible = is_pc

	var gyro_card := _add_section_card(page, "GYRO & HAPTICS")
	invert_x_check = _add_toggle_row(gyro_card, "Invert Gyro Left / Right")["toggle"] as NeonToggleSwitch
	_add_divider(gyro_card)
	invert_y_check = _add_toggle_row(gyro_card, "Invert Gyro Up / Down")["toggle"] as NeonToggleSwitch
	_add_divider(gyro_card)
	vibration_check = _add_toggle_row(gyro_card, "Vibration / Haptic Feedback")["toggle"] as NeonToggleSwitch
	_add_divider(gyro_card)
	recoil_shake_check = _add_toggle_row(gyro_card, "Camera Recoil Shake")["toggle"] as NeonToggleSwitch

	var hud_card := _add_section_card(page, "HUD LAYOUT")
	var s3 := _add_slider_row(hud_card, "Touch Button Size", 0.8, 1.3, 0.05, 1.0)
	touch_size_slider = s3["slider"]
	_touch_size_val = s3["value"]

	var s4 := _add_slider_row(hud_card, "Touch Button Opacity", 0.5, 1.0, 0.05, 1.0)
	touch_opacity_slider = s4["slider"]
	_touch_opacity_val = s4["value"]
	_add_divider(hud_card)

	var layout_desc := Label.new()
	layout_desc.text = "Reposition, resize & adjust opacity of FIRE, AIM, RELOAD, and GYRO controls on screen."
	layout_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout_desc.add_theme_font_size_override(&"font_size", 12)
	layout_desc.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_MUTED)
	hud_card.add_child(layout_desc)

	customize_hud_btn = Button.new()
	customize_hud_btn.name = "CustomizeHudLayoutButton"
	customize_hud_btn.text = "CUSTOMIZE HUD LAYOUT"
	customize_hud_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	customize_hud_btn.custom_minimum_size = Vector2(0, 44)
	customize_hud_btn.add_theme_font_size_override(&"font_size", 15)
	UIThemeHelper.apply_cyan_button(customize_hud_btn, true, 10)
	hud_card.add_child(customize_hud_btn)

	_pc_display_card = _add_section_card(page, "PC DISPLAY")
	var fs_row := _add_toggle_row(_pc_display_card, "Fullscreen Display (PC)")
	fullscreen_check = fs_row["toggle"] as NeonToggleSwitch
	fullscreen_check.visible = is_pc
	_pc_display_card.visible = is_pc

	controls_reset_btn = _add_reset_row(page, "Reset Tab to Default")
	controls_reset_btn.name = "ControlsResetButton"


func _build_audio_tab(page: VBoxContainer) -> void:
	var ch_card := _add_section_card(page, "MASTER & CHANNELS")
	var m := _add_slider_row(ch_card, "Master Volume", 0.0, 1.0, 0.05, 1.0)
	master_vol_slider = m["slider"]
	_master_vol_val = m["value"]

	var sfx := _add_slider_row(ch_card, "SFX Volume (Shotgun & Ducks)", 0.0, 1.0, 0.05, 1.0)
	sfx_vol_slider = sfx["slider"]
	_sfx_vol_val = sfx["value"]

	var amb := _add_slider_row(ch_card, "Lake Ambience Volume", 0.0, 1.0, 0.05, 1.0)
	ambience_vol_slider = amb["slider"]
	_ambience_vol_val = amb["value"]

	var mute_card := _add_section_card(page, "AUDIO OUTPUT")
	mute_all_check = _add_toggle_row(mute_card, "Mute All Audio")["toggle"] as NeonToggleSwitch

	audio_reset_btn = _add_reset_row(page, "Reset Tab to Default")


func _build_graphics_tab(page: VBoxContainer) -> void:
	var perf_card := _add_section_card(page, "DISPLAY & PERFORMANCE")
	var q_segs := _add_segmented_row(perf_card, "Quality", [
		{"text": "Low", "width": 86},
		{"text": "Medium", "width": 98},
		{"text": "High", "width": 86},
	])
	quality_low_btn = q_segs[0]
	quality_med_btn = q_segs[1]
	quality_high_btn = q_segs[2]
	_add_divider(perf_card)

	var fps_segs := _add_segmented_row(perf_card, "FPS Limit", [
		{"text": "30 FPS", "width": 106},
		{"text": "60 FPS", "width": 106},
	])
	fps_30_btn = fps_segs[0]
	fps_60_btn = fps_segs[1]

	var bright_card := _add_section_card(page, "BRIGHTNESS & EXPOSURE")
	var b := _add_slider_row(bright_card, "Brightness / Exposure", 0.85, 1.25, 0.01, 1.10)
	brightness_slider = b["slider"]
	_brightness_val = b["value"]

	graphics_reset_btn = _add_reset_row(page, "Reset Tab to Default")


func _build_about_tab(page: VBoxContainer) -> void:
	# Centered Hero Card
	var hero_card := PanelContainer.new()
	hero_card.add_theme_stylebox_override(&"panel", UIThemeHelper.make_section_card_style(14))
	page.add_child(hero_card)

	var hm := MarginContainer.new()
	hm.add_theme_constant_override(&"margin_left", 20)
	hm.add_theme_constant_override(&"margin_top", 18)
	hm.add_theme_constant_override(&"margin_right", 20)
	hm.add_theme_constant_override(&"margin_bottom", 18)
	hero_card.add_child(hm)

	var hv := VBoxContainer.new()
	hv.alignment = BoxContainer.ALIGNMENT_CENTER
	hv.add_theme_constant_override(&"separation", 8)
	hm.add_child(hv)

	var logos_row := HBoxContainer.new()
	logos_row.alignment = BoxContainer.ALIGNMENT_CENTER
	logos_row.add_theme_constant_override(&"separation", 16)
	hv.add_child(logos_row)

	var logo_frame := PanelContainer.new()
	logo_frame.custom_minimum_size = Vector2(76, 76)
	logo_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	logo_frame.add_theme_stylebox_override(&"panel", UIThemeHelper.make_glass_panel_style(14, 0.92, UIThemeHelper.CYAN_GLOW))
	logos_row.add_child(logo_frame)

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

	var logo_sep := ColorRect.new()
	logo_sep.custom_minimum_size = Vector2(1, 52)
	logo_sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	logo_sep.color = UIThemeHelper.SECTION_CARD_BORDER
	logos_row.add_child(logo_sep)

	var studio_frame := PanelContainer.new()
	studio_frame.custom_minimum_size = Vector2(218, 68)
	studio_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	studio_frame.add_theme_stylebox_override(&"panel", UIThemeHelper.make_button_style(Color(0.024, 0.047, 0.086, 0.98), Color(0.96, 0.62, 0.04, 0.45), 12, 0.14))
	logos_row.add_child(studio_frame)

	var studio_pad := MarginContainer.new()
	studio_pad.add_theme_constant_override(&"margin_left", 12)
	studio_pad.add_theme_constant_override(&"margin_top", 8)
	studio_pad.add_theme_constant_override(&"margin_right", 12)
	studio_pad.add_theme_constant_override(&"margin_bottom", 8)
	studio_frame.add_child(studio_pad)

	studio_logo_rect = TextureRect.new()
	studio_logo_rect.name = "StudioLogoTex"
	studio_logo_rect.texture = STUDIO_LOGO_TEX
	studio_logo_rect.custom_minimum_size = Vector2(192, 48)
	studio_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	studio_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	studio_pad.add_child(studio_logo_rect)

	var title := Label.new()
	title.text = "DUCK HUNT 3D"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override(&"font_size", 22)
	title.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_WHITE)
	hv.add_child(title)

	about_version_label = Label.new()
	about_version_label.text = "%s • Built with Godot 4" % GameHUD.APP_VERSION
	about_version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	about_version_label.add_theme_font_size_override(&"font_size", 14)
	about_version_label.add_theme_color_override(&"font_color", UIThemeHelper.CYAN_GLOW)
	hv.add_child(about_version_label)

	about_dev_label = Label.new()
	about_dev_label.text = "Developed by %s • %s" % [GameHUD.DEVELOPER_NAME, GameHUD.STUDIO_NAME]
	about_dev_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	about_dev_label.add_theme_font_size_override(&"font_size", 15)
	about_dev_label.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_WHITE)
	hv.add_child(about_dev_label)

	var priv_pill := PanelContainer.new()
	priv_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	priv_pill.add_theme_stylebox_override(&"panel", UIThemeHelper.make_button_style(Color(0.05, 0.20, 0.16, 0.85), Color(0.28, 0.88, 0.65, 0.65), 14, 0.0))
	hv.add_child(priv_pill)

	var pm := MarginContainer.new()
	pm.add_theme_constant_override(&"margin_left", 14)
	pm.add_theme_constant_override(&"margin_top", 5)
	pm.add_theme_constant_override(&"margin_right", 14)
	pm.add_theme_constant_override(&"margin_bottom", 5)
	priv_pill.add_child(pm)

	about_privacy_label = Label.new()
	about_privacy_label.text = "100% Offline • No ads, no tracking, zero personal data collected"
	about_privacy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	about_privacy_label.add_theme_font_size_override(&"font_size", 12)
	about_privacy_label.add_theme_color_override(&"font_color", Color(0.62, 0.96, 0.80, 1.0))
	pm.add_child(about_privacy_label)

	# Support & Links Section Card
	var support_card := _add_section_card(page, "SUPPORT & CREDITS")
	var coffee_wrap := HBoxContainer.new()
	coffee_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	support_card.add_child(coffee_wrap)

	coffee_btn = Button.new()
	coffee_btn.name = "BuyMeACoffeeButton"
	coffee_btn.text = "☕ Buy Me a Coffee"
	coffee_btn.custom_minimum_size = Vector2(310, 46)
	coffee_btn.add_theme_font_size_override(&"font_size", 16)
	UIThemeHelper.apply_amber_pill_button(coffee_btn, 23)
	coffee_wrap.add_child(coffee_btn)

	var coffee_sub := Label.new()
	coffee_sub.text = "Enjoying the game? Support indie development!"
	coffee_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coffee_sub.add_theme_font_size_override(&"font_size", 12)
	coffee_sub.add_theme_color_override(&"font_color", Color(1.0, 0.89, 0.56, 0.95))
	support_card.add_child(coffee_sub)

	var links_row := HBoxContainer.new()
	links_row.alignment = BoxContainer.ALIGNMENT_CENTER
	links_row.add_theme_constant_override(&"separation", 12)
	support_card.add_child(links_row)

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

	about_credits_label = Label.new()
	about_credits_label.text = "Sky HDRI: Poly Haven (CC0) • 3D Models: Sketchfab Creators"
	about_credits_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	about_credits_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about_credits_label.add_theme_font_size_override(&"font_size", 12)
	about_credits_label.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_MUTED)
	support_card.add_child(about_credits_label)

	# Records & Reset Card
	var data_card := _add_section_card(page, "SAVED DATA")
	_about_scores_summary = Label.new()
	_about_scores_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_about_scores_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_about_scores_summary.add_theme_font_size_override(&"font_size", 13)
	_about_scores_summary.add_theme_color_override(&"font_color", UIThemeHelper.GOLD_ACCENT)
	data_card.add_child(_about_scores_summary)

	var danger_row := HBoxContainer.new()
	danger_row.alignment = BoxContainer.ALIGNMENT_CENTER
	data_card.add_child(danger_row)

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
	scrim_sb.bg_color = Color(0.02, 0.04, 0.08, 0.78)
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


func _add_section_card(parent: VBoxContainer, header_title: String) -> VBoxContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(&"panel", UIThemeHelper.make_section_card_style(12))
	parent.add_child(card)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 16)
	margin.add_theme_constant_override(&"margin_top", 14)
	margin.add_theme_constant_override(&"margin_right", 16)
	margin.add_theme_constant_override(&"margin_bottom", 14)
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 10)
	margin.add_child(vbox)

	var hdr := Label.new()
	hdr.text = header_title.to_upper()
	hdr.add_theme_font_size_override(&"font_size", 12)
	hdr.add_theme_color_override(&"font_color", UIThemeHelper.CYAN_GLOW)
	vbox.add_child(hdr)

	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 1)
	sep.color = Color(0.118, 0.227, 0.373, 0.72)
	vbox.add_child(sep)

	return vbox


func _add_divider(card_vbox: VBoxContainer) -> void:
	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 1)
	sep.color = Color(0.118, 0.227, 0.373, 0.45)
	card_vbox.add_child(sep)


func _make_row_label(text_str: String) -> Label:
	var lbl := Label.new()
	lbl.text = text_str
	lbl.add_theme_font_size_override(&"font_size", 15)
	lbl.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_WHITE)
	return lbl


func _add_segmented_row(parent: VBoxContainer, label_text: String, options: Array) -> Array[Button]:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	parent.add_child(row)

	var lbl := _make_row_label(label_text)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(lbl)

	var capsule := PanelContainer.new()
	capsule.add_theme_stylebox_override(&"panel", UIThemeHelper.make_capsule_style(10))
	row.add_child(capsule)

	var pad := MarginContainer.new()
	pad.add_theme_constant_override(&"margin_left", 4)
	pad.add_theme_constant_override(&"margin_top", 4)
	pad.add_theme_constant_override(&"margin_right", 4)
	pad.add_theme_constant_override(&"margin_bottom", 4)
	capsule.add_child(pad)

	var segs_box := HBoxContainer.new()
	segs_box.add_theme_constant_override(&"separation", 4)
	pad.add_child(segs_box)

	var btns: Array[Button] = []
	for opt in options:
		var b := Button.new()
		b.text = str(opt["text"])
		b.custom_minimum_size = Vector2(int(opt["width"]), 34)
		b.add_theme_font_size_override(&"font_size", 13)
		UIThemeHelper.apply_segmented_option(b, false, 8)
		segs_box.add_child(b)
		btns.append(b)
	return btns


func _add_slider_row(parent: VBoxContainer, label_text: String, min_v: float, max_v: float, step_v: float, def_v: float) -> Dictionary:
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 4)
	parent.add_child(box)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override(&"separation", 10)
	box.add_child(hdr)

	var lbl := _make_row_label(label_text)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(lbl)

	var badge := PanelContainer.new()
	badge.custom_minimum_size = Vector2(72, 26)
	badge.add_theme_stylebox_override(&"panel", UIThemeHelper.make_capsule_style(8))
	hdr.add_child(badge)

	var bm := MarginContainer.new()
	bm.add_theme_constant_override(&"margin_left", 8)
	bm.add_theme_constant_override(&"margin_top", 2)
	bm.add_theme_constant_override(&"margin_right", 8)
	bm.add_theme_constant_override(&"margin_bottom", 2)
	badge.add_child(bm)

	var val_lbl := Label.new()
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	val_lbl.add_theme_font_size_override(&"font_size", 13)
	val_lbl.add_theme_color_override(&"font_color", UIThemeHelper.CYAN_GLOW)
	bm.add_child(val_lbl)

	var slider := HSlider.new()
	slider.custom_minimum_size = Vector2(0, 32)
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step_v
	slider.value = def_v
	UIThemeHelper.style_hslider(slider)
	box.add_child(slider)

	return {"row": box, "slider": slider, "value": val_lbl}


func _add_toggle_row(parent: VBoxContainer, label_text: String) -> Dictionary:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 34)
	row.add_theme_constant_override(&"separation", 12)
	parent.add_child(row)

	var lbl := _make_row_label(label_text)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(lbl)

	var toggle := NeonToggleSwitch.new()
	row.add_child(toggle)
	return {"row": row, "toggle": toggle}


func _add_reset_row(parent: VBoxContainer, label_text: String) -> Button:
	var wrap := HBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_END
	parent.add_child(wrap)

	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(210, 40)
	btn.add_theme_font_size_override(&"font_size", 14)
	UIThemeHelper.apply_muted_reset_button(btn, 10)
	wrap.add_child(btn)
	return btn
