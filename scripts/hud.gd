extends CanvasLayer
class_name GameHUD

signal fire_pressed()
signal ads_toggled()
signal reload_pressed()
signal recenter_pressed()
signal play_again_pressed()

@onready var root_control: Control = $RootControl
@onready var reticle: Control = $RootControl/Reticle
@onready var popup_layer: Control = $RootControl/PopupLayer

@onready var score_label: Label = $RootControl/TopLeftPanel/Margin/VBox/ScoreLabel
@onready var streak_label: Label = $RootControl/TopLeftPanel/Margin/VBox/StreakLabel
@onready var accuracy_label: Label = $RootControl/TopLeftPanel/Margin/VBox/AccuracyLabel

@onready var round_title_label: Label = $RootControl/TopCenterPanel/Margin/VBox/RoundTitleLabel
@onready var duck_tracker_row: HBoxContainer = $RootControl/TopCenterPanel/Margin/VBox/DuckTrackerRow

@onready var recenter_button: Button = $RootControl/TopRightBar/RecenterButton
@onready var ads_button: Button = $RootControl/BottomLeftControls/AdsButton
@onready var reload_button: Button = $RootControl/BottomRightControls/ReloadRow/ReloadButton
@onready var fire_button: Button = $RootControl/BottomRightControls/FireButton

@onready var shell_1_fill: ColorRect = $RootControl/AmmoPanel/Margin/VBox/ShellsRow/Shell1/Hull
@onready var shell_2_fill: ColorRect = $RootControl/AmmoPanel/Margin/VBox/ShellsRow/Shell2/Hull
@onready var ammo_status_label: Label = $RootControl/AmmoPanel/Margin/VBox/AmmoStatusLabel
@onready var reload_bar: ProgressBar = $RootControl/AmmoPanel/Margin/VBox/ReloadBar

@onready var round_banner: PanelContainer = $RootControl/RoundBanner
@onready var round_banner_title: Label = $RootControl/RoundBanner/Margin/VBox/BannerTitle
@onready var round_banner_sub: Label = $RootControl/RoundBanner/Margin/VBox/BannerSubtitle

@onready var summary_panel: PanelContainer = $RootControl/SummaryPanel
@onready var summary_stats_label: Label = $RootControl/SummaryPanel/Margin/VBox/StatsLabel
@onready var play_again_button: Button = $RootControl/SummaryPanel/Margin/VBox/PlayAgainButton
@onready var desktop_hint_label: Label = $RootControl/DesktopHintLabel

var _ads_blend: float = 0.0
var _recoil_bloom: float = 0.0
var _hitmarker_timer: float = 0.0
var _banner_timer: float = 0.0
var _is_reloading: bool = false
var _reload_elapsed: float = 0.0
var _duck_badges: Array[Panel] = []
var _active_popups: Array[Dictionary] = []

const RELOAD_DURATION: float = 1.4


func _ready() -> void:
	reticle.draw.connect(_on_reticle_draw)

	fire_button.button_down.connect(func() -> void: fire_pressed.emit())
	ads_button.button_down.connect(func() -> void: ads_toggled.emit())
	reload_button.button_down.connect(func() -> void: reload_pressed.emit())
	recenter_button.button_down.connect(func() -> void: recenter_pressed.emit())
	play_again_button.pressed.connect(func() -> void: play_again_pressed.emit())

	# Support secondary touch fingers directly while another finger touches the screen.
	_wire_secondary_touch(fire_button, fire_pressed)
	_wire_secondary_touch(ads_button, ads_toggled)
	_wire_secondary_touch(reload_button, reload_pressed)
	_wire_secondary_touch(recenter_button, recenter_pressed)

	round_banner.visible = false
	summary_panel.visible = false
	reload_bar.visible = false

	var is_desktop := not DisplayServer.is_touchscreen_available() and OS.get_name() in ["Windows", "macOS", "Linux"]
	desktop_hint_label.visible = is_desktop

	set_ammo(2)
	set_ads_state(false)
	update_score(0, 0, 0, 0)


func _wire_secondary_touch(btn: Button, sig: Signal) -> void:
	btn.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventScreenTouch and event.pressed and event.index > 0:
			sig.emit()
			btn.accept_event()
	)


func _process(delta: float) -> void:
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
	round_title_label.text = "ROUND %d  •  %s" % [round_num, round_name.to_upper()]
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


func show_game_summary(final_score: int, total_hits: int, total_ducks: int, best_streak: int, shots: int) -> void:
	var acc := int(roundf((float(total_hits) / float(maxi(1, shots))) * 100.0)) if shots > 0 else 0
	summary_stats_label.text = (
		"FINAL SCORE: %06d\n" % final_score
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
	var base_radius := lerpf(48.0, 25.0, _ads_blend) + (_recoil_bloom * 18.0)
	var ring_color := Color(1.0, 0.86, 0.36, 0.88) if _ads_blend > 0.5 else Color(0.95, 0.98, 1.0, 0.78)
	var line_width := lerpf(2.0, 2.5, _ads_blend)

	# Outer shotgun spread ring & directional crosshair ticks.
	reticle.draw_arc(center, base_radius, 0.0, TAU, 48, ring_color, line_width, true)
	var tick_inner := base_radius * 0.55
	var tick_outer := base_radius + 10.0
	reticle.draw_line(center + Vector2(-tick_outer, 0.0), center + Vector2(-tick_inner, 0.0), ring_color, line_width, true)
	reticle.draw_line(center + Vector2(tick_inner, 0.0), center + Vector2(tick_outer, 0.0), ring_color, line_width, true)
	reticle.draw_line(center + Vector2(0.0, -tick_outer), center + Vector2(0.0, -tick_inner), ring_color, line_width, true)
	reticle.draw_line(center + Vector2(0.0, tick_inner), center + Vector2(0.0, tick_outer), ring_color, line_width, true)

	# Center precision dot.
	var dot_col := Color(1.0, 0.42, 0.14, 0.95) if _ads_blend > 0.5 else Color(1.0, 0.95, 0.75, 0.92)
	reticle.draw_circle(center, 3.0, dot_col)

	# Hitmarker X flash on downed duck.
	if _hitmarker_timer > 0.0:
		var hm_alpha := clampf(_hitmarker_timer / 0.24, 0.0, 1.0)
		var hm_col := Color(1.0, 0.36, 0.16, hm_alpha)
		var d1 := 8.0
		var d2 := 19.0
		reticle.draw_line(center + Vector2(-d2, -d2), center + Vector2(-d1, -d1), hm_col, 3.0, true)
		reticle.draw_line(center + Vector2(d2, -d2), center + Vector2(d1, -d1), hm_col, 3.0, true)
		reticle.draw_line(center + Vector2(-d2, d2), center + Vector2(-d1, d1), hm_col, 3.0, true)
		reticle.draw_line(center + Vector2(d2, d2), center + Vector2(d1, d1), hm_col, 3.0, true)
