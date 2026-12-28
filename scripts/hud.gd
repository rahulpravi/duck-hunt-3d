extends CanvasLayer
class_name GameHUD

signal splash_finished()
signal fire_pressed()
signal ads_toggled()
signal reload_pressed()
signal recenter_pressed()
signal touch_aim_dragged(delta_px: Vector2)
signal pause_pressed()
signal play_pressed()
signal play_again_pressed()
signal retry_round_pressed()
signal next_round_pressed()
signal restart_round_pressed()
signal resume_pressed()
signal home_pressed()
signal exit_pressed()

const APP_VERSION := "v1.0.0"
const DEVELOPER_NAME := "Rahul PR"
const STUDIO_NAME := "codeDuck"
const GITHUB_URL := "https://github.com/rahulpravi"
const BUY_ME_A_COFFEE_URL := "https://buymeacoffee.com/rahulpravi5"
const FEEDBACK_URL := "https://github.com/rahulpravi/duck-hunt-3d/issues"

const GLASS_FILL := Color(0.039, 0.082, 0.141, 0.78)
const CYAN_GLOW := Color(0.22, 0.74, 0.97, 1.0)
const RED_GLOW := Color(1.0, 0.18, 0.18, 1.0)
const RELOAD_DURATION: float = 1.4
const STUDIO_FADE_IN_DURATION: float = 0.22
const STUDIO_HOLD_DURATION: float = 1.10
const STUDIO_FADE_OUT_DURATION: float = 0.18
const STUDIO_INTRO_DURATION: float = STUDIO_FADE_IN_DURATION + STUDIO_HOLD_DURATION + STUDIO_FADE_OUT_DURATION
const GAME_LOAD_IN_DURATION: float = 0.20
const SPLASH_FILL_DURATION: float = 1.05
const GAME_CONTENT_OUT_DURATION: float = 0.18
const BACKDROP_FADE_OUT_DURATION: float = 0.20
const HOME_FADE_IN_DURATION: float = 0.25

enum SplashPhase {
	NONE = 0,
	STUDIO_INTRO = 1,
	GAME_LOAD = 2,
	GAME_CONTENT_OUT = 3,
	BACKDROP_OUT = 4,
}

const SPLASH_TIP := "Tilt phone to aim • Tap AIM for precision zoom • Tap Shells to reload"
const POPUP_POOL_SIZE: int = 8
const TICK_DIRS: Array[Vector2] = [
	Vector2(-1.0, 0.0),
	Vector2(1.0, 0.0),
	Vector2(0.0, -1.0),
	Vector2(0.0, 1.0),
]
const HIT_CORNERS: Array[Vector2] = [
	Vector2(-1.0, -1.0),
	Vector2(1.0, -1.0),
	Vector2(-1.0, 1.0),
	Vector2(1.0, 1.0),
]

# Gameplay HUD nodes
@onready var gameplay_hud: Control = $GameplayHUD
@onready var reticle: Control = $GameplayHUD/Reticle
@onready var popup_layer: Control = $GameplayHUD/PopupLayer

@onready var top_left_glass: Control = $GameplayHUD/TopLeftPanel/GlassDraw
@onready var trophy_icon: Control = $GameplayHUD/TopLeftPanel/TrophyIcon
@onready var score_label: Label = $GameplayHUD/TopLeftPanel/ScoreLabel
@onready var streak_label: Label = $GameplayHUD/TopLeftPanel/StreakLabel
@onready var accuracy_label: Label = $GameplayHUD/TopLeftPanel/AccuracyLabel

@onready var top_center_glass: Control = $GameplayHUD/TopCenterPanel/GlassDraw
@onready var round_title_label: Label = $GameplayHUD/TopCenterPanel/VBox/RoundTitleLabel
@onready var duck_tracker_row: HBoxContainer = $GameplayHUD/TopCenterPanel/VBox/DuckTrackerRow

@onready var touch_aim_pad: Control = $GameplayHUD/TouchAimPad
@onready var top_right_bar: HBoxContainer = $GameplayHUD/TopRightBar
@onready var recenter_button: Button = $GameplayHUD/RecenterButton
@onready var recenter_visual: Control = $GameplayHUD/RecenterButton/Visual
@onready var pause_button: Button = $GameplayHUD/TopRightBar/PauseButton
@onready var pause_visual: Control = $GameplayHUD/TopRightBar/PauseButton/Visual

@onready var bottom_left_controls: Control = $GameplayHUD/BottomLeftControls
@onready var ads_button: Button = $GameplayHUD/BottomLeftControls/AdsButton
@onready var ads_visual: Control = $GameplayHUD/BottomLeftControls/AdsButton/Visual

@onready var ammo_panel: Control = $GameplayHUD/AmmoPanel
@onready var ammo_glass: Control = $GameplayHUD/AmmoPanel/GlassDraw
@onready var shells_canvas: Control = $GameplayHUD/AmmoPanel/ShellsCanvas
@onready var ammo_status_label: Label = $GameplayHUD/AmmoPanel/AmmoStatusLabel
@onready var reload_bar: ProgressBar = $GameplayHUD/AmmoPanel/ReloadBar
@onready var reload_button: Button = $GameplayHUD/AmmoPanel/ReloadButton

@onready var bottom_right_controls: Control = $GameplayHUD/BottomRightControls
@onready var fire_button: Button = $GameplayHUD/BottomRightControls/FireButton
@onready var fire_visual: Control = $GameplayHUD/BottomRightControls/FireButton/Visual
@onready var dedicated_reload_controls: Control = $GameplayHUD/DedicatedReloadControls
@onready var dedicated_reload_button: Button = $GameplayHUD/DedicatedReloadControls/DedicatedReloadButton
@onready var dedicated_reload_visual: Control = $GameplayHUD/DedicatedReloadControls/DedicatedReloadButton/Visual

@onready var round_banner: PanelContainer = $GameplayHUD/RoundBanner
@onready var round_banner_title: Label = $GameplayHUD/RoundBanner/Margin/VBox/BannerTitle
@onready var round_banner_sub: Label = $GameplayHUD/RoundBanner/Margin/VBox/BannerSubtitle

# Result Screen nodes
@onready var summary_backdrop: Panel = $GameplayHUD/SummaryBackdrop
@onready var summary_panel: PanelContainer = $GameplayHUD/SummaryPanel
@onready var summary_title: Label = $GameplayHUD/SummaryPanel/Margin/VBox/SummaryTitle
@onready var new_best_badge: PanelContainer = $GameplayHUD/SummaryPanel/Margin/VBox/NewBestBadge
@onready var result_stars_canvas: Control = $GameplayHUD/SummaryPanel/Margin/VBox/StarsCanvas
@onready var summary_stats_label: Label = $GameplayHUD/SummaryPanel/Margin/VBox/StatsLabel
@onready var next_round_button: Button = $GameplayHUD/SummaryPanel/Margin/VBox/ButtonsRow/NextRoundButton
@onready var retry_round_button: Button = $GameplayHUD/SummaryPanel/Margin/VBox/ButtonsRow/RetryRoundButton
@onready var play_again_button: Button = $GameplayHUD/SummaryPanel/Margin/VBox/ButtonsRow/PlayAgainButton
@onready var summary_home_button: Button = $GameplayHUD/SummaryPanel/Margin/VBox/ButtonsRow/SummaryHomeButton

# Splash Screen nodes
@onready var splash_overlay: Control = $SplashOverlay
@onready var splash_backdrop: Panel = $SplashOverlay/Backdrop
@onready var splash_game_center: CenterContainer = $SplashOverlay/Center
@onready var splash_progress_bar: ProgressBar = $SplashOverlay/Center/VBox/SplashProgressBar
@onready var splash_tip_label: Label = $SplashOverlay/Center/VBox/SplashTipLabel
@onready var studio_intro_layer: Control = $SplashOverlay/StudioIntroLayer
@onready var studio_content: VBoxContainer = $SplashOverlay/StudioIntroLayer/StudioCenter/StudioContent

# Home Screen nodes
@onready var home_overlay: Control = $HomeOverlay
@onready var desktop_hint_label: Label = $HomeOverlay/Center/HomeCard/Margin/VBox/DesktopHintLabel
@onready var easy_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/EasyButton
@onready var normal_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/NormalButton
@onready var hard_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/HardButton
@onready var easy_best_label: Label = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/EasyButton/Margin/VBox/BestLabel
@onready var normal_best_label: Label = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/NormalButton/Margin/VBox/BestLabel
@onready var hard_best_label: Label = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/HardButton/Margin/VBox/BestLabel
@onready var easy_stars_canvas: Control = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/EasyButton/Margin/VBox/StarsCanvas
@onready var normal_stars_canvas: Control = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/NormalButton/Margin/VBox/StarsCanvas
@onready var hard_stars_canvas: Control = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeRow/HardButton/Margin/VBox/StarsCanvas
@onready var mode_desc_label: Label = $HomeOverlay/Center/HomeCard/Margin/VBox/ModeDescLabel
@onready var home_play_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ActionRow/PlayButton
@onready var home_settings_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ActionRow/HomeSettingsButton
@onready var home_help_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ActionRow/HelpButton
@onready var home_exit_button: Button = $HomeOverlay/Center/HomeCard/Margin/VBox/ActionRow/ExitButton

# Tutorial Overlay nodes
@onready var tutorial_overlay: Control = $TutorialOverlay
@onready var tut_gyro_icon: Control = $TutorialOverlay/Center/TutorialCard/Margin/VBox/CardsGrid/GyroTile/Margin/HBox/Icon
@onready var tut_aim_icon: Control = $TutorialOverlay/Center/TutorialCard/Margin/VBox/CardsGrid/AimTile/Margin/HBox/Icon
@onready var tut_fire_icon: Control = $TutorialOverlay/Center/TutorialCard/Margin/VBox/CardsGrid/FireTile/Margin/HBox/Icon
@onready var tut_reload_icon: Control = $TutorialOverlay/Center/TutorialCard/Margin/VBox/CardsGrid/ReloadTile/Margin/HBox/Icon
@onready var tutorial_skip_button: Button = $TutorialOverlay/Center/TutorialCard/Margin/VBox/ButtonsRow/TutorialSkipButton
@onready var tutorial_start_button: Button = $TutorialOverlay/Center/TutorialCard/Margin/VBox/ButtonsRow/TutorialStartButton

# Pause Overlay nodes
@onready var pause_overlay: Control = $PauseOverlay
@onready var pause_info_label: Label = $PauseOverlay/Center/PauseCard/Margin/VBox/PauseInfoLabel
@onready var pause_resume_button: Button = $PauseOverlay/Center/PauseCard/Margin/VBox/ResumeButton
@onready var pause_restart_button: Button = $PauseOverlay/Center/PauseCard/Margin/VBox/RestartRoundButton
@onready var pause_settings_button: Button = $PauseOverlay/Center/PauseCard/Margin/VBox/PauseSettingsButton
@onready var pause_home_button: Button = $PauseOverlay/Center/PauseCard/Margin/VBox/PauseHomeButton

# Settings & HUD Layout Editor Overlays
@onready var settings_overlay: SettingsPanelController = $SettingsOverlay as SettingsPanelController
@onready var hud_layout_editor: HudLayoutEditor = $HudLayoutEditorOverlay as HudLayoutEditor

var _ads_blend: float = 0.0
var _ads_active: bool = false
var _shells_count: int = 2
var _pulse_time: float = 0.0
var _fire_press_flash: float = 0.0
var _recoil_bloom: float = 0.0
var _hitmarker_timer: float = 0.0
var _banner_timer: float = 0.0
var _is_reloading: bool = false
var _reload_elapsed: float = 0.0
var _duck_badges: Array[Panel] = []
var _popup_pool: Array[Label] = []
var _active_popups: Array[Dictionary] = []
var _ammo_pulse_redraw_accum: float = 0.0

@onready var _game_config: GameConfigManager = get_node_or_null("/root/GameConfig") as GameConfigManager
@onready var _viewport_cache: Viewport = get_viewport()

var _reticle_hip_radius: float = 48.0
var _reticle_ads_radius: float = 26.0
var _is_hard_precision: bool = false
var _settings_opened_from_pause: bool = false
var _tutorial_opened_from_play: bool = false
var _result_stars_count: int = 0
var _round_header_prefix: String = "R1 • DAWN • FAJAR"

var _splash_active: bool = false
var _splash_boot_settled: bool = false
var _splash_seq_id: int = 0
var _splash_phase: int = SplashPhase.NONE
var _splash_elapsed: float = 0.0
var _splash_fading: bool = false
var _splash_fade_elapsed: float = 0.0
var _home_fade_active: bool = false
var _home_fade_elapsed: float = 0.0
var _last_opened_url: String = ""
var _touch_controls_interactive: bool = false
var _aim_drag_finger_idx: int = -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_connect_custom_draws()
	_connect_buttons()
	_init_popup_pool()

	if _game_config != null:
		_game_config.difficulty_changed.connect(func(_m: int) -> void: refresh_difficulty_ui())
		_game_config.scores_reset.connect(refresh_difficulty_ui)
		_game_config.settings_changed.connect(apply_touch_layout_settings)

	round_banner.visible = false
	summary_backdrop.visible = false
	summary_panel.visible = false
	reload_bar.visible = false
	tutorial_overlay.visible = false
	splash_overlay.visible = false

	var is_pc := GameConfigManager.is_pc_platform()
	desktop_hint_label.visible = is_pc
	home_exit_button.visible = is_pc
	var is_touch_device := OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	touch_aim_pad.mouse_filter = Control.MOUSE_FILTER_STOP if is_touch_device else Control.MOUSE_FILTER_PASS

	refresh_difficulty_ui()
	apply_touch_layout_settings()
	set_ammo(2)
	set_ads_state(false)
	update_score(0, 0, 0, 0)
	start_splash_sequence()


func _connect_custom_draws() -> void:
	reticle.draw.connect(_on_reticle_draw)
	top_left_glass.draw.connect(_on_draw_top_left_glass)
	trophy_icon.draw.connect(_on_draw_trophy_icon)
	top_center_glass.draw.connect(_on_draw_top_center_glass)
	recenter_visual.draw.connect(_on_draw_recenter_btn)
	pause_visual.draw.connect(_on_draw_pause_btn)
	ads_visual.draw.connect(_on_draw_ads_btn)
	ammo_glass.draw.connect(_on_draw_ammo_glass)
	shells_canvas.draw.connect(_on_draw_shells_icons)
	fire_visual.draw.connect(_on_draw_fire_btn)
	dedicated_reload_visual.draw.connect(_on_draw_dedicated_reload_btn)

	result_stars_canvas.draw.connect(func() -> void:
		UIThemeHelper.draw_star_row(result_stars_canvas, _result_stars_count, 16.0, 44.0)
	)
	easy_stars_canvas.draw.connect(func() -> void:
		var c := _get_game_config()
		var st := c.get_best_stars(GameConfigManager.DifficultyMode.EASY) if c != null else 0
		UIThemeHelper.draw_star_row(easy_stars_canvas, st, 8.5, 22.0)
	)
	normal_stars_canvas.draw.connect(func() -> void:
		var c := _get_game_config()
		var st := c.get_best_stars(GameConfigManager.DifficultyMode.NORMAL) if c != null else 0
		UIThemeHelper.draw_star_row(normal_stars_canvas, st, 8.5, 22.0)
	)
	hard_stars_canvas.draw.connect(func() -> void:
		var c := _get_game_config()
		var st := c.get_best_stars(GameConfigManager.DifficultyMode.HARD) if c != null else 0
		UIThemeHelper.draw_star_row(hard_stars_canvas, st, 8.5, 22.0)
	)

	tut_gyro_icon.draw.connect(_on_draw_tut_gyro)
	tut_aim_icon.draw.connect(_on_draw_tut_aim)
	tut_fire_icon.draw.connect(_on_draw_tut_fire)
	tut_reload_icon.draw.connect(_on_draw_tut_reload)


func _connect_buttons() -> void:
	# In-game touch controls
	fire_button.button_down.connect(func() -> void:
		_fire_press_flash = 1.0
		fire_visual.queue_redraw()
		fire_pressed.emit()
	)
	ads_button.button_down.connect(func() -> void: ads_toggled.emit())
	reload_button.button_down.connect(func() -> void: reload_pressed.emit())
	dedicated_reload_button.button_down.connect(func() -> void: reload_pressed.emit())
	recenter_button.button_down.connect(func() -> void: recenter_pressed.emit())
	pause_button.pressed.connect(func() -> void: pause_pressed.emit())

	# Secondary-finger touch taps (index > 0) are handled cleanly in _input(event),
	# while primary touch/mouse uses native Button signals.

	# Result Screen buttons
	next_round_button.pressed.connect(func() -> void: next_round_pressed.emit())
	retry_round_button.pressed.connect(func() -> void: retry_round_pressed.emit())
	play_again_button.pressed.connect(func() -> void: play_again_pressed.emit())
	summary_home_button.pressed.connect(func() -> void: home_pressed.emit())

	# Home Screen controls
	easy_button.pressed.connect(func() -> void: _select_difficulty(GameConfigManager.DifficultyMode.EASY))
	normal_button.pressed.connect(func() -> void: _select_difficulty(GameConfigManager.DifficultyMode.NORMAL))
	hard_button.pressed.connect(func() -> void: _select_difficulty(GameConfigManager.DifficultyMode.HARD))
	home_play_button.pressed.connect(_on_home_play_pressed)
	home_settings_button.pressed.connect(func() -> void: open_settings(false))
	home_help_button.pressed.connect(func() -> void: open_tutorial(false))
	home_exit_button.pressed.connect(func() -> void: exit_pressed.emit())

	# Tutorial buttons
	tutorial_skip_button.pressed.connect(_on_tutorial_skip)
	tutorial_start_button.pressed.connect(_on_tutorial_start_hunt)

	# Splash fast-skip handled via _input + fallback gui_input
	splash_overlay.gui_input.connect(func(ev: InputEvent) -> void:
		if _splash_active and ((ev is InputEventScreenTouch and ev.pressed) or (ev is InputEventMouseButton and ev.pressed)):
			_handle_splash_skip_input()
			splash_overlay.accept_event()
	)

	# Pause Menu controls
	pause_resume_button.pressed.connect(func() -> void: resume_pressed.emit())
	pause_restart_button.pressed.connect(func() -> void: restart_round_pressed.emit())
	pause_settings_button.pressed.connect(func() -> void: open_settings(true))
	pause_home_button.pressed.connect(func() -> void: home_pressed.emit())

	# 4-Tab Settings callbacks
	if settings_overlay != null:
		settings_overlay.back_requested.connect(_on_settings_back)
		settings_overlay.resume_requested.connect(func() -> void: resume_pressed.emit())
		settings_overlay.home_requested.connect(func() -> void: home_pressed.emit())
		settings_overlay.external_link_requested.connect(open_external_url)
		settings_overlay.customize_hud_requested.connect(open_hud_layout_editor)
	if hud_layout_editor != null:
		hud_layout_editor.editor_closed.connect(_on_hud_layout_editor_closed)


func _input(event: InputEvent) -> void:
	if _splash_active and splash_overlay.visible:
		var skip_tap := (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
		var skip_key := false
		if event is InputEventKey:
			var kev := event as InputEventKey
			if kev.pressed and not kev.echo:
				skip_key = kev.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]
		if skip_tap or skip_key:
			_handle_splash_skip_input()
			get_viewport().set_input_as_handled()
			return

	if not _touch_controls_interactive or not gameplay_hud.visible or get_tree().paused:
		_aim_drag_finger_idx = -1
		return
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			var hit_btn := _find_hud_button_at(st.position)
			if hit_btn != null:
				if st.index > 0:
					_trigger_touch_button(hit_btn)
					get_viewport().set_input_as_handled()
				return
			var cfg := _get_game_config()
			if cfg != null and cfg.aim_mode != GameConfigManager.AimMode.GYROSCOPE and _aim_drag_finger_idx == -1:
				_aim_drag_finger_idx = st.index
				get_viewport().set_input_as_handled()
		elif st.index == _aim_drag_finger_idx:
			_aim_drag_finger_idx = -1
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _aim_drag_finger_idx:
			var cfg := _get_game_config()
			if cfg != null and cfg.aim_mode != GameConfigManager.AimMode.GYROSCOPE:
				touch_aim_dragged.emit(sd.relative)
				get_viewport().set_input_as_handled()
			else:
				_aim_drag_finger_idx = -1


func _find_hud_button_at(screen_pos: Vector2) -> Button:
	var candidates: Array[Button] = [
		fire_button,
		dedicated_reload_button,
		reload_button,
		ads_button,
		recenter_button,
		pause_button,
	]
	for btn in candidates:
		if btn != null and btn.is_visible_in_tree() and btn.get_global_rect().has_point(screen_pos):
			return btn
	return null


func _trigger_touch_button(btn: Button) -> void:
	if btn.disabled:
		return
	if btn == fire_button:
		_fire_press_flash = 1.0
		fire_visual.queue_redraw()
		fire_pressed.emit()
	elif btn == ads_button:
		ads_toggled.emit()
	elif btn == reload_button or btn == dedicated_reload_button:
		reload_pressed.emit()
	elif btn == recenter_button:
		recenter_pressed.emit()
	elif btn == pause_button:
		pause_pressed.emit()


func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)

	if _splash_active:
		_update_splash(dt)

	if _home_fade_active:
		_update_home_fade(dt)

	if get_tree().paused:
		return

	_pulse_time += dt

	var need_reticle_redraw := false
	if _recoil_bloom > 0.004:
		_recoil_bloom = lerpf(_recoil_bloom, 0.0, minf(1.0, dt * 11.0))
		if _recoil_bloom <= 0.004:
			_recoil_bloom = 0.0
		need_reticle_redraw = true
	if _hitmarker_timer > 0.0:
		_hitmarker_timer = maxf(0.0, _hitmarker_timer - dt)
		need_reticle_redraw = true
	if need_reticle_redraw:
		reticle.queue_redraw()

	if _fire_press_flash > 0.004:
		_fire_press_flash = maxf(0.0, _fire_press_flash - dt * 5.0)
		if _fire_press_flash <= 0.004:
			_fire_press_flash = 0.0
		fire_visual.queue_redraw()

	if (_shells_count < 2 and not _is_reloading) or _is_reloading:
		_ammo_pulse_redraw_accum += dt
		if _ammo_pulse_redraw_accum >= 0.05:
			_ammo_pulse_redraw_accum = 0.0
			ammo_glass.queue_redraw()
			dedicated_reload_visual.queue_redraw()

	if _is_reloading:
		_reload_elapsed = minf(RELOAD_DURATION, _reload_elapsed + dt)
		reload_bar.value = (_reload_elapsed / RELOAD_DURATION) * 100.0

	if _banner_timer > 0.0:
		_banner_timer -= dt
		if _banner_timer <= 0.0:
			round_banner.visible = false

	_update_floating_popups(dt)


# ==============================================================================
# Screen Navigation: Splash / Home / Tutorial / Gameplay / Pause / Settings / Result
# ==============================================================================

func open_external_url(url: String) -> void:
	_last_opened_url = url
	if not url.is_empty() and DisplayServer.get_name() != "headless":
		OS.shell_open(url)


func start_splash_sequence() -> void:
	_splash_seq_id += 1
	var seq_id := _splash_seq_id

	gameplay_hud.visible = false
	pause_overlay.visible = false
	if settings_overlay != null:
		settings_overlay.visible = false
	tutorial_overlay.visible = false
	home_overlay.visible = false
	home_overlay.modulate.a = 1.0
	_home_fade_active = false
	_home_fade_elapsed = 0.0

	splash_tip_label.text = SPLASH_TIP
	splash_progress_bar.value = 0.0
	splash_game_center.visible = false
	splash_game_center.modulate.a = 0.0
	splash_backdrop.modulate.a = 1.0
	splash_overlay.modulate = Color(1.0, 1.0, 1.0, 1.0)
	splash_overlay.visible = true

	studio_intro_layer.visible = true
	studio_intro_layer.modulate.a = 1.0
	studio_content.modulate.a = 0.0
	studio_content.pivot_offset = studio_content.size * 0.5
	studio_content.scale = Vector2.ONE * 0.94

	_splash_active = true
	_splash_boot_settled = false
	_splash_phase = SplashPhase.STUDIO_INTRO
	_splash_fading = false
	_splash_elapsed = 0.0
	_splash_fade_elapsed = 0.0

	_await_boot_frames_and_run_splash(seq_id)


func _await_boot_frames_and_run_splash(seq_id: int) -> void:
	var tree := get_tree()
	if tree != null:
		await tree.process_frame
		await tree.process_frame
	if seq_id != _splash_seq_id or not _splash_active:
		return
	_splash_boot_settled = true
	studio_content.pivot_offset = studio_content.size * 0.5


func skip_studio_intro() -> void:
	if not _splash_active or _splash_phase != SplashPhase.STUDIO_INTRO:
		return
	_splash_boot_settled = true
	studio_content.modulate.a = 0.0
	studio_content.scale = Vector2.ONE
	studio_intro_layer.visible = false
	splash_backdrop.modulate.a = 1.0
	splash_game_center.visible = true
	splash_game_center.modulate.a = 1.0
	_splash_phase = SplashPhase.GAME_LOAD
	_splash_elapsed = 0.0
	_splash_fade_elapsed = 0.0


func skip_splash() -> void:
	if not _splash_active and not splash_overlay.visible:
		return
	_finish_splash(false)


func _handle_splash_skip_input() -> void:
	if not _splash_active:
		return
	if _splash_phase == SplashPhase.STUDIO_INTRO:
		skip_studio_intro()
	elif _splash_phase != SplashPhase.NONE:
		_finish_splash(false)


func _update_splash(dt: float) -> void:
	if not _splash_boot_settled:
		return
	if _splash_phase == SplashPhase.STUDIO_INTRO:
		_splash_elapsed += dt
		var hold_end := STUDIO_FADE_IN_DURATION + STUDIO_HOLD_DURATION
		if _splash_elapsed < STUDIO_FADE_IN_DURATION:
			var fi := clampf(_splash_elapsed / STUDIO_FADE_IN_DURATION, 0.0, 1.0)
			studio_content.modulate.a = 1.0 - pow(1.0 - fi, 2.0)
		elif _splash_elapsed < hold_end:
			studio_content.modulate.a = 1.0
		else:
			var fo := clampf((_splash_elapsed - hold_end) / STUDIO_FADE_OUT_DURATION, 0.0, 1.0)
			studio_content.modulate.a = 1.0 - fo

		var scale_ratio := clampf(_splash_elapsed / hold_end, 0.0, 1.0)
		studio_content.pivot_offset = studio_content.size * 0.5
		studio_content.scale = Vector2.ONE * lerpf(0.94, 1.0, 1.0 - pow(1.0 - scale_ratio, 2.2))

		if _splash_elapsed >= STUDIO_INTRO_DURATION:
			studio_content.modulate.a = 0.0
			studio_intro_layer.visible = false
			splash_game_center.visible = true
			splash_game_center.modulate.a = 0.0
			_splash_phase = SplashPhase.GAME_LOAD
			_splash_elapsed = 0.0
	elif _splash_phase == SplashPhase.GAME_LOAD:
		_splash_elapsed += dt
		var gi := clampf(_splash_elapsed / GAME_LOAD_IN_DURATION, 0.0, 1.0)
		splash_game_center.modulate.a = 1.0 - pow(1.0 - gi, 2.0)
		var ratio := clampf(_splash_elapsed / SPLASH_FILL_DURATION, 0.0, 1.0)
		var eased := 1.0 - pow(1.0 - ratio, 2.2)
		splash_progress_bar.value = eased * 100.0
		if _splash_elapsed >= SPLASH_FILL_DURATION:
			splash_progress_bar.value = 100.0
			splash_game_center.modulate.a = 1.0
			_splash_phase = SplashPhase.GAME_CONTENT_OUT
			_splash_fading = true
			_splash_fade_elapsed = 0.0
	elif _splash_phase == SplashPhase.GAME_CONTENT_OUT:
		_splash_fade_elapsed += dt
		var out_t := clampf(_splash_fade_elapsed / GAME_CONTENT_OUT_DURATION, 0.0, 1.0)
		splash_game_center.modulate.a = 1.0 - out_t
		if out_t >= 1.0:
			splash_game_center.modulate.a = 0.0
			splash_game_center.visible = false
			_splash_phase = SplashPhase.BACKDROP_OUT
			_splash_fade_elapsed = 0.0
	elif _splash_phase == SplashPhase.BACKDROP_OUT:
		_splash_fade_elapsed += dt
		var bd_t := clampf(_splash_fade_elapsed / BACKDROP_FADE_OUT_DURATION, 0.0, 1.0)
		splash_backdrop.modulate.a = 1.0 - bd_t
		if bd_t >= 1.0:
			_finish_splash(true)


func _update_home_fade(dt: float) -> void:
	if not home_overlay.visible:
		_home_fade_active = false
		home_overlay.modulate.a = 1.0
		return
	_home_fade_elapsed += dt
	var t := clampf(_home_fade_elapsed / HOME_FADE_IN_DURATION, 0.0, 1.0)
	home_overlay.modulate.a = 1.0 - pow(1.0 - t, 2.0)
	if t >= 1.0:
		home_overlay.modulate.a = 1.0
		_home_fade_active = false


func _finish_splash(animate_home: bool = true) -> void:
	_splash_seq_id += 1
	_splash_active = false
	_splash_boot_settled = false
	_splash_fading = false
	_splash_phase = SplashPhase.NONE
	studio_intro_layer.visible = false
	studio_intro_layer.modulate.a = 1.0
	studio_content.modulate.a = 1.0
	studio_content.scale = Vector2.ONE
	splash_game_center.visible = false
	splash_game_center.modulate.a = 0.0
	splash_backdrop.modulate.a = 1.0
	splash_overlay.visible = false
	splash_overlay.modulate.a = 1.0
	show_home_screen()
	if animate_home:
		home_overlay.modulate.a = 0.0
		_home_fade_active = true
		_home_fade_elapsed = 0.0
	else:
		home_overlay.modulate.a = 1.0
		_home_fade_active = false
	splash_finished.emit()


func is_splash_active() -> bool:
	return _splash_active


func is_studio_intro_active() -> bool:
	return _splash_active and _splash_phase == SplashPhase.STUDIO_INTRO


func show_home_screen() -> void:
	_splash_seq_id += 1
	_splash_active = false
	_splash_boot_settled = false
	_splash_fading = false
	_splash_phase = SplashPhase.NONE
	splash_overlay.visible = false
	gameplay_hud.visible = false
	pause_overlay.visible = false
	tutorial_overlay.visible = false
	if settings_overlay != null:
		settings_overlay.visible = false
	if hud_layout_editor != null:
		hud_layout_editor.visible = false
	_aim_drag_finger_idx = -1
	_set_touch_controls_interactive(false)
	summary_backdrop.visible = false
	summary_panel.visible = false
	round_banner.visible = false
	home_overlay.visible = true
	home_overlay.modulate.a = 1.0
	_home_fade_active = false
	refresh_difficulty_ui()


func _on_home_play_pressed() -> void:
	var cfg := _get_game_config()
	if cfg != null and not cfg.tutorial_seen:
		open_tutorial(true)
	else:
		play_pressed.emit()


func open_tutorial(from_play: bool) -> void:
	_tutorial_opened_from_play = from_play
	home_overlay.visible = false
	pause_overlay.visible = false
	if settings_overlay != null:
		settings_overlay.visible = false
	tutorial_overlay.visible = true


func _on_tutorial_skip() -> void:
	var cfg := _get_game_config()
	if cfg != null:
		cfg.mark_tutorial_seen(true)
	tutorial_overlay.visible = false
	if _tutorial_opened_from_play:
		play_pressed.emit()
	else:
		home_overlay.visible = true


func _on_tutorial_start_hunt() -> void:
	var cfg := _get_game_config()
	if cfg != null:
		cfg.mark_tutorial_seen(true)
	tutorial_overlay.visible = false
	play_pressed.emit()


func show_gameplay_hud() -> void:
	_splash_active = false
	splash_overlay.visible = false
	home_overlay.visible = false
	tutorial_overlay.visible = false
	pause_overlay.visible = false
	if settings_overlay != null:
		settings_overlay.visible = false
	if hud_layout_editor != null:
		hud_layout_editor.visible = false
	summary_backdrop.visible = false
	summary_panel.visible = false
	gameplay_hud.visible = true
	_set_touch_controls_interactive(true)
	refresh_difficulty_ui()
	apply_touch_layout_settings()


func _set_touch_controls_interactive(interactive: bool) -> void:
	_touch_controls_interactive = interactive
	bottom_left_controls.visible = interactive
	bottom_right_controls.visible = interactive
	dedicated_reload_controls.visible = interactive
	ammo_panel.visible = interactive
	top_right_bar.visible = interactive
	reticle.visible = interactive
	if not interactive:
		_aim_drag_finger_idx = -1
	_update_recenter_visibility()


func show_pause_menu(current_score: int) -> void:
	var mode_name := "NORMAL"
	var cfg := _get_game_config()
	if cfg != null:
		mode_name = str(cfg.get_difficulty_config()["name"])
	pause_info_label.text = "MODE: %s  •  SCORE: %06d" % [mode_name, current_score]
	pause_overlay.visible = true
	if settings_overlay != null:
		settings_overlay.visible = false


func hide_pause_and_settings() -> void:
	pause_overlay.visible = false
	if settings_overlay != null:
		settings_overlay.close_confirm_dialog()
		settings_overlay.visible = false
	if hud_layout_editor != null:
		hud_layout_editor.visible = false


func open_settings(from_pause: bool) -> void:
	_settings_opened_from_pause = from_pause
	home_overlay.visible = false
	pause_overlay.visible = false
	if hud_layout_editor != null:
		hud_layout_editor.visible = false
	if settings_overlay != null:
		settings_overlay.open_panel(from_pause)


func _on_settings_back() -> void:
	if settings_overlay != null:
		settings_overlay.visible = false
	if _settings_opened_from_pause:
		pause_overlay.visible = true
	else:
		home_overlay.visible = true


func open_hud_layout_editor() -> void:
	if settings_overlay != null:
		settings_overlay.close_confirm_dialog()
		settings_overlay.visible = false
	pause_overlay.visible = false
	home_overlay.visible = false
	if hud_layout_editor != null:
		hud_layout_editor.open_editor()


func cancel_hud_layout_editor() -> void:
	if hud_layout_editor != null and hud_layout_editor.visible:
		hud_layout_editor.visible = false
		_on_hud_layout_editor_closed(false)


func _on_hud_layout_editor_closed(saved: bool) -> void:
	if saved:
		apply_touch_layout_settings()
	if settings_overlay != null:
		settings_overlay.open_panel(_settings_opened_from_pause)
	elif _settings_opened_from_pause:
		pause_overlay.visible = true
	else:
		home_overlay.visible = true


func is_hud_layout_editor_open() -> bool:
	return hud_layout_editor != null and hud_layout_editor.visible


func is_settings_open() -> bool:
	return settings_overlay != null and settings_overlay.visible


func is_pause_open() -> bool:
	return pause_overlay.visible


func _get_game_config() -> GameConfigManager:
	return _game_config


func _select_difficulty(mode: int) -> void:
	var cfg := _get_game_config()
	if cfg != null:
		cfg.set_difficulty(mode)
	refresh_difficulty_ui()


func _is_gyro_recenter_visible() -> bool:
	var cfg := _get_game_config()
	return cfg == null or cfg.aim_mode != GameConfigManager.AimMode.TOUCH_DRAG


func _update_recenter_visibility() -> void:
	recenter_button.visible = _touch_controls_interactive and _is_gyro_recenter_visible()


func _apply_button_layout(ctrl: Control, layout_entry: Dictionary, base_sz: Vector2, global_scale: float, global_opacity: float) -> void:
	var ax := clampf(float(layout_entry.get("anchor_x", 0.5)), 0.04, 0.96)
	var ay := clampf(float(layout_entry.get("anchor_y", 0.5)), 0.05, 0.95)
	var local_scale := clampf(float(layout_entry.get("scale", 1.0)), 0.70, 1.40)
	var local_opacity := clampf(float(layout_entry.get("opacity", 1.0)), 0.40, 1.0)
	var half := base_sz * 0.5

	ctrl.anchor_left = ax
	ctrl.anchor_right = ax
	ctrl.anchor_top = ay
	ctrl.anchor_bottom = ay
	ctrl.offset_left = -half.x
	ctrl.offset_top = -half.y
	ctrl.offset_right = half.x
	ctrl.offset_bottom = half.y
	ctrl.pivot_offset = half
	ctrl.scale = Vector2.ONE * (local_scale * global_scale)
	ctrl.modulate.a = clampf(local_opacity * global_opacity, 0.1, 1.0)


func apply_touch_layout_settings() -> void:
	var cfg := _get_game_config()
	if cfg == null:
		return
	var g_scale := cfg.touch_button_size
	var g_opacity := cfg.touch_button_opacity
	var layout := cfg.hud_layout

	_apply_button_layout(bottom_right_controls, layout.get("fire", {}), Vector2(122.0, 122.0), g_scale, g_opacity)
	_apply_button_layout(bottom_left_controls, layout.get("aim", {}), Vector2(122.0, 122.0), g_scale, g_opacity)
	_apply_button_layout(dedicated_reload_controls, layout.get("reload", {}), Vector2(88.0, 88.0), g_scale, g_opacity)
	_apply_button_layout(recenter_button, layout.get("gyro", {}), Vector2(126.0, 48.0), g_scale, g_opacity)

	ammo_panel.pivot_offset = Vector2(ammo_panel.size.x * 0.5, ammo_panel.size.y)
	ammo_panel.scale = Vector2.ONE * g_scale
	ammo_panel.modulate.a = g_opacity

	top_right_bar.modulate.a = g_opacity
	_update_recenter_visibility()


func refresh_difficulty_ui() -> void:
	var game_cfg := _get_game_config()
	if game_cfg == null:
		return

	var mode: int = game_cfg.current_difficulty
	var cfg: Dictionary = game_cfg.get_difficulty_config(mode)

	_reticle_hip_radius = float(cfg["reticle_hip_radius"])
	_reticle_ads_radius = float(cfg["reticle_ads_radius"])
	_is_hard_precision = mode == GameConfigManager.DifficultyMode.HARD
	reticle.queue_redraw()

	easy_best_label.text = "BEST %06d" % game_cfg.get_best_score(GameConfigManager.DifficultyMode.EASY)
	normal_best_label.text = "BEST %06d" % game_cfg.get_best_score(GameConfigManager.DifficultyMode.NORMAL)
	hard_best_label.text = "BEST %06d" % game_cfg.get_best_score(GameConfigManager.DifficultyMode.HARD)
	easy_stars_canvas.queue_redraw()
	normal_stars_canvas.queue_redraw()
	hard_stars_canvas.queue_redraw()

	mode_desc_label.text = str(cfg["description"])

	_style_mode_button(easy_button, mode == GameConfigManager.DifficultyMode.EASY)
	_style_mode_button(normal_button, mode == GameConfigManager.DifficultyMode.NORMAL)
	_style_mode_button(hard_button, mode == GameConfigManager.DifficultyMode.HARD)


func _style_mode_button(btn: Button, selected: bool) -> void:
	UIThemeHelper.apply_cyan_button(btn, selected, 14)
	btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if selected else Color(0.86, 0.92, 0.98, 0.78)


# ==============================================================================
# Gameplay Telemetry, Ammo, Popups, Result Screens
# ==============================================================================

func set_ads_blend(blend: float) -> void:
	var snapped := clampf(blend, 0.0, 1.0)
	if snapped < 0.0005:
		snapped = 0.0
	elif snapped > 0.9995:
		snapped = 1.0
	if not is_equal_approx(_ads_blend, snapped):
		_ads_blend = snapped
		reticle.queue_redraw()


func set_ads_state(active: bool) -> void:
	_ads_active = active
	var label := ads_visual.get_node_or_null("Label") as Label
	if label != null:
		label.modulate = Color(0.42, 0.90, 1.0, 1.0) if active else Color(0.96, 0.99, 1.0, 1.0)
	ads_visual.queue_redraw()


func trigger_shot_feedback(hits_count: int) -> void:
	_recoil_bloom = 1.0
	_fire_press_flash = 1.0
	if hits_count > 0:
		_hitmarker_timer = 0.24
	reticle.queue_redraw()
	fire_visual.queue_redraw()


func set_ammo(shells: int) -> void:
	_shells_count = clampi(shells, 0, 2)
	shells_canvas.queue_redraw()
	ammo_glass.queue_redraw()
	dedicated_reload_visual.queue_redraw()
	if not _is_reloading:
		ammo_status_label.text = "%d / 2 SHELLS" % _shells_count
		ammo_status_label.modulate = Color(1.0, 0.86, 0.38, 1.0) if _shells_count < 2 else Color(0.97, 0.99, 1.0, 1.0)
		var cannot_reload := _shells_count >= 2
		reload_button.disabled = cannot_reload
		dedicated_reload_button.disabled = cannot_reload


func set_reload_stage(stage: int, stage_name: String) -> void:
	_is_reloading = stage != 0
	reload_bar.visible = _is_reloading
	if _is_reloading:
		if stage == 1:
			_reload_elapsed = 0.0
		ammo_status_label.text = "RELOADING: %s" % stage_name
		ammo_status_label.modulate = Color(0.42, 0.90, 1.0, 1.0)
		reload_button.disabled = true
		dedicated_reload_button.disabled = true
	else:
		reload_bar.value = 0.0
		set_ammo(_shells_count)
	ammo_glass.queue_redraw()
	dedicated_reload_visual.queue_redraw()


func update_score(score: int, streak: int, hits: int, shots: int) -> void:
	score_label.text = "SCORE  %06d" % score
	if streak >= 2:
		streak_label.text = "STREAK ×%d" % streak
		streak_label.modulate = Color(1.0, 0.84, 0.32, 1.0)
	else:
		streak_label.text = "STREAK ×%d" % streak
		streak_label.modulate = Color(0.90, 0.96, 1.0, 0.92)

	var acc := int(roundf((float(hits) / float(maxi(1, shots))) * 100.0)) if shots > 0 else 0
	accuracy_label.text = "HITS: %d - ACC: %d%%" % [hits, acc]


func setup_round_tracker(round_num: int, round_name: String, duck_statuses: Array[int], hits: int = 0, quota: int = 6) -> void:
	_round_header_prefix = "R%d • %s" % [round_num, round_name.to_upper()]
	update_round_quota(hits, quota)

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
		style.corner_radius_bottom_right = 4
		style.corner_radius_bottom_left = 4
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		badge.add_theme_stylebox_override(&"panel", style)
		duck_tracker_row.add_child(badge)
		_duck_badges.append(badge)
		_apply_badge_color(badge, status)


func update_round_quota(hits: int, quota: int) -> void:
	var left := maxi(0, quota - hits)
	if left <= 0:
		round_title_label.text = "%s • PASS (%d/%d)" % [_round_header_prefix, hits, quota]
		round_title_label.add_theme_color_override(&"font_color", Color(0.45, 0.96, 0.68, 1.0))
	else:
		round_title_label.text = "%s • NEED %d (%d/%d)" % [_round_header_prefix, left, hits, quota]
		round_title_label.add_theme_color_override(&"font_color", Color(0.95, 0.98, 1.0, 1.0))


func update_duck_status(index: int, status: int) -> void:
	if index < 0 or index >= _duck_badges.size():
		return
	_apply_badge_color(_duck_badges[index], status)


func _apply_badge_color(badge: Panel, status: int) -> void:
	var style := badge.get_theme_stylebox(&"panel") as StyleBoxFlat
	if style == null:
		return
	if status > 0:
		style.bg_color = Color(0.98, 0.16, 0.16, 1.0)
		style.border_color = Color(1.0, 0.45, 0.42, 0.95)
		style.shadow_color = Color(1.0, 0.16, 0.16, 0.65)
		style.shadow_size = 5
	elif status < 0:
		style.bg_color = Color(0.28, 0.12, 0.16, 0.55)
		style.border_color = Color(0.65, 0.25, 0.28, 0.45)
		style.shadow_size = 0
	else:
		style.bg_color = Color(0.42, 0.48, 0.56, 0.42)
		style.border_color = Color(0.68, 0.78, 0.88, 0.28)
		style.shadow_size = 0


func show_round_banner(title: String, subtitle: String, duration: float = 2.4) -> void:
	round_banner_title.text = title
	round_banner_sub.text = subtitle
	round_banner.visible = true
	summary_backdrop.visible = false
	summary_panel.visible = false
	_banner_timer = duration


func show_round_complete(
	round_num: int,
	score: int,
	round_hits: int,
	ducks_in_round: int,
	round_shots: int,
	stars: int
) -> void:
	var acc := int(roundf((float(round_hits) / float(maxi(1, round_shots))) * 100.0)) if round_shots > 0 else 0
	summary_title.text = "ROUND %d COMPLETE" % round_num
	summary_title.add_theme_color_override(&"font_color", Color(0.38, 0.88, 1.0, 1.0))
	new_best_badge.visible = false
	_result_stars_count = clampi(stars, 1, 3)
	result_stars_canvas.visible = true
	result_stars_canvas.queue_redraw()
	summary_stats_label.text = (
		"TOTAL SCORE: %06d\n" % score
		+ "ROUND HITS: %d / %d   •   ACCURACY: %d%%\n" % [round_hits, ducks_in_round, acc]
		+ "STARS EARNED: %d / 3" % _result_stars_count
	)
	next_round_button.visible = true
	retry_round_button.visible = false
	play_again_button.visible = false
	summary_home_button.visible = true
	summary_backdrop.visible = true
	summary_panel.visible = true
	round_banner.visible = false
	_set_touch_controls_interactive(false)


func show_round_failed(round_num: int, hits: int, quota: int, current_score: int, round_shots: int = 0) -> void:
	var acc := int(roundf((float(hits) / float(maxi(1, round_shots))) * 100.0)) if round_shots > 0 else 0
	summary_title.text = "ROUND FAILED"
	summary_title.add_theme_color_override(&"font_color", Color(1.0, 0.30, 0.28, 1.0))
	new_best_badge.visible = false
	_result_stars_count = 0
	result_stars_canvas.visible = true
	result_stars_canvas.queue_redraw()
	summary_stats_label.text = (
		"ROUND %d TARGET NOT MET\n" % round_num
		+ "ACHIEVED: %d HITS  /  NEEDED: %d HITS\n" % [hits, quota]
		+ "ACCURACY: %d%%   •   SCORE: %06d" % [acc, current_score]
	)
	next_round_button.visible = false
	retry_round_button.visible = true
	play_again_button.visible = false
	summary_home_button.visible = true
	summary_backdrop.visible = true
	summary_panel.visible = true
	round_banner.visible = false
	_set_touch_controls_interactive(false)


func show_game_summary(
	final_score: int,
	best_score: int,
	is_new_best: bool,
	total_hits: int,
	total_ducks: int,
	best_streak: int,
	shots: int,
	stars: int = 1
) -> void:
	summary_title.text = "HUNT COMPLETE"
	summary_title.add_theme_color_override(&"font_color", Color(0.38, 0.88, 1.0, 1.0))
	new_best_badge.visible = is_new_best
	_result_stars_count = clampi(stars, 1, 3)
	result_stars_canvas.visible = true
	result_stars_canvas.queue_redraw()
	var acc := int(roundf((float(total_hits) / float(maxi(1, shots))) * 100.0)) if shots > 0 else 0
	summary_stats_label.text = (
		"FINAL SCORE: %06d   •   BEST: %06d\n" % [final_score, best_score]
		+ "DUCKS BAGGED: %d / %d   •   ACCURACY: %d%%\n" % [total_hits, total_ducks, acc]
		+ "BEST STREAK: ×%d   •   STARS: %d / 3" % [best_streak, _result_stars_count]
	)
	next_round_button.visible = false
	retry_round_button.visible = false
	play_again_button.visible = true
	summary_home_button.visible = true
	summary_backdrop.visible = true
	summary_panel.visible = true
	round_banner.visible = false
	_set_touch_controls_interactive(false)


func hide_summary() -> void:
	summary_backdrop.visible = false
	summary_panel.visible = false
	_set_touch_controls_interactive(true)


func _init_popup_pool() -> void:
	for i in range(POPUP_POOL_SIZE):
		var label := Label.new()
		label.visible = false
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.custom_minimum_size = Vector2(220.0, 56.0)
		label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.07, 0.1, 0.95))
		label.add_theme_constant_override(&"outline_size", 5)
		popup_layer.add_child(label)
		_popup_pool.append(label)


func spawn_score_popup(camera: Camera3D, world_pos: Vector3, points: int, distance_m: float, bonus_tag: String) -> void:
	var screen_size := _viewport_cache.get_visible_rect().size
	var screen_pos := screen_size * 0.5
	if camera != null and not camera.is_position_behind(world_pos):
		screen_pos = camera.unproject_position(world_pos)

	screen_pos.x = clampf(screen_pos.x, 120.0, screen_size.x - 120.0)
	screen_pos.y = clampf(screen_pos.y, 90.0, screen_size.y - 130.0)

	var label: Label = null
	if not _popup_pool.is_empty():
		label = _popup_pool.pop_back() as Label
	elif not _active_popups.is_empty():
		# Recycle oldest active popup if pool is temporarily saturated.
		var recycled: Dictionary = _active_popups.pop_front()
		label = recycled["node"] as Label
	if label == null:
		return

	var text := "+%d  (%dm)" % [points, int(roundf(distance_m))]
	if not bonus_tag.is_empty():
		text += "\n%s" % bonus_tag
	label.text = text
	label.add_theme_font_size_override(&"font_size", 24 if bonus_tag.is_empty() else 28)
	label.add_theme_color_override(&"font_color", Color(1.0, 0.88, 0.28, 1.0) if bonus_tag.is_empty() else Color(1.0, 0.55, 0.18, 1.0))
	label.position = screen_pos - Vector2(110.0, 24.0)
	label.modulate.a = 1.0
	label.visible = true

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
			label.visible = false
			_popup_pool.append(label)
			_active_popups.remove_at(i)
			continue

		var t := elapsed / duration
		label.position.y = float(item["start_y"]) - (t * 62.0)
		label.modulate.a = 1.0 if t < 0.55 else lerpf(1.0, 0.0, (t - 0.55) / 0.45)


# ==============================================================================
# Custom Vector Neon-Glass HUD, Tutorial & Icon Drawing
# ==============================================================================

func _draw_glowing_closed_poly(ctrl: Control, pts: PackedVector2Array, fill_col: Color, border_col: Color, border_w: float = 2.0) -> void:
	ctrl.draw_colored_polygon(pts, fill_col)
	var closed := PackedVector2Array()
	closed.append_array(pts)
	closed.append(pts[0])
	ctrl.draw_polyline(closed, Color(border_col.r, border_col.g, border_col.b, 0.22), border_w + 5.0, true)
	ctrl.draw_polyline(closed, Color(border_col.r, border_col.g, border_col.b, 0.48), border_w + 2.2, true)
	ctrl.draw_polyline(closed, border_col, border_w, true)


func _draw_pill_glass(ctrl: Control, s: Vector2, fill_col: Color, border_col: Color, border_w: float = 2.0) -> void:
	var h := s.y
	var r := minf(h * 0.48, s.x * 0.35)
	var pts := PackedVector2Array()
	var segs := 10
	for i in range(segs + 1):
		var a := PI * 0.5 + (PI * float(i) / float(segs))
		pts.append(Vector2(r + cos(a) * (r - 2.0), h * 0.5 + sin(a) * (r - 2.0)))
	for i in range(segs + 1):
		var a := -PI * 0.5 + (PI * float(i) / float(segs))
		pts.append(Vector2(s.x - r + cos(a) * (r - 2.0), h * 0.5 + sin(a) * (r - 2.0)))
	_draw_glowing_closed_poly(ctrl, pts, fill_col, border_col, border_w)


func _on_draw_top_left_glass() -> void:
	var s := top_left_glass.size
	var cut := 14.0
	var pts := PackedVector2Array([
		Vector2(cut, 2.0),
		Vector2(s.x - cut, 2.0),
		Vector2(s.x - 2.0, cut),
		Vector2(s.x - 2.0, s.y - cut * 1.4),
		Vector2(s.x - cut * 1.6, s.y - 2.0),
		Vector2(cut, s.y - 2.0),
		Vector2(2.0, s.y - cut),
		Vector2(2.0, cut),
	])
	_draw_glowing_closed_poly(top_left_glass, pts, GLASS_FILL, CYAN_GLOW, 2.0)


func _on_draw_trophy_icon() -> void:
	var c := trophy_icon.size * 0.5
	var outer := Color(0.22, 0.76, 1.0, 0.45)
	var main := Color(0.45, 0.88, 1.0, 1.0)
	var bright := Color(0.88, 0.98, 1.0, 1.0)

	var cup := PackedVector2Array([
		c + Vector2(-12.0, -15.0),
		c + Vector2(12.0, -15.0),
		c + Vector2(9.5, 2.0),
		c + Vector2(0.0, 6.0),
		c + Vector2(-9.5, 2.0),
	])
	trophy_icon.draw_colored_polygon(cup, main)
	trophy_icon.draw_polyline(PackedVector2Array([c + Vector2(-8.0, -12.0), c + Vector2(8.0, -12.0)]), bright, 2.0, true)
	trophy_icon.draw_arc(c + Vector2(-12.0, -8.0), 6.0, PI * 0.5, PI * 1.5, 10, main, 2.4, true)
	trophy_icon.draw_arc(c + Vector2(12.0, -8.0), 6.0, -PI * 0.5, PI * 0.5, 10, main, 2.4, true)
	trophy_icon.draw_line(c + Vector2(0.0, 5.0), c + Vector2(0.0, 13.0), bright, 3.6, true)
	trophy_icon.draw_colored_polygon(PackedVector2Array([
		c + Vector2(-8.5, 13.0),
		c + Vector2(8.5, 13.0),
		c + Vector2(11.0, 18.0),
		c + Vector2(-11.0, 18.0),
	]), bright)
	trophy_icon.draw_circle(c + Vector2(0.0, -4.0), 17.0, Color(outer.r, outer.g, outer.b, 0.14))


func _on_draw_top_center_glass() -> void:
	_draw_pill_glass(top_center_glass, top_center_glass.size, GLASS_FILL, CYAN_GLOW, 2.0)


func _on_draw_recenter_btn() -> void:
	var s := recenter_visual.size
	_draw_pill_glass(recenter_visual, s, GLASS_FILL, CYAN_GLOW, 2.0)
	var c := Vector2(26.0, s.y * 0.5)
	var col := Color(0.95, 0.99, 1.0, 1.0)
	recenter_visual.draw_arc(c, 10.0, 0.0, TAU, 24, col, 2.2, true)
	recenter_visual.draw_line(c + Vector2(-14.0, 0.0), c + Vector2(-5.0, 0.0), col, 2.0, true)
	recenter_visual.draw_line(c + Vector2(5.0, 0.0), c + Vector2(14.0, 0.0), col, 2.0, true)
	recenter_visual.draw_line(c + Vector2(0.0, -14.0), c + Vector2(0.0, -5.0), col, 2.0, true)
	recenter_visual.draw_line(c + Vector2(0.0, 5.0), c + Vector2(0.0, 14.0), col, 2.0, true)
	recenter_visual.draw_circle(c, 2.4, Color(0.45, 0.88, 1.0, 1.0))


func _on_draw_pause_btn() -> void:
	var s := pause_visual.size
	_draw_pill_glass(pause_visual, s, GLASS_FILL, CYAN_GLOW, 2.0)
	var c := Vector2(26.0, s.y * 0.5)
	pause_visual.draw_circle(c, 12.0, CYAN_GLOW)
	pause_visual.draw_line(c + Vector2(-3.2, -5.5), c + Vector2(-3.2, 5.5), Color(0.98, 0.99, 1.0, 1.0), 3.0, true)
	pause_visual.draw_line(c + Vector2(3.2, -5.5), c + Vector2(3.2, 5.5), Color(0.98, 0.99, 1.0, 1.0), 3.0, true)


func _on_draw_ads_btn() -> void:
	var s := ads_visual.size
	var c := s * 0.5
	var radius := minf(s.x, s.y) * 0.45
	var fill := Color(0.05, 0.22, 0.42, 0.88) if _ads_active else Color(0.04, 0.14, 0.28, 0.80)
	var ring := Color(0.48, 0.92, 1.0, 1.0) if _ads_active else CYAN_GLOW

	ads_visual.draw_circle(c, radius, fill)
	ads_visual.draw_arc(c, radius + 3.0, 0.0, TAU, 48, Color(ring.r, ring.g, ring.b, 0.26), 6.0, true)
	ads_visual.draw_arc(c, radius, 0.0, TAU, 48, ring, 3.0, true)

	var ic := c + Vector2(0.0, -11.0)
	var icon_col := Color(0.98, 0.99, 1.0, 1.0)
	ads_visual.draw_arc(ic, 15.0, 0.0, TAU, 32, icon_col, 2.5, true)
	ads_visual.draw_line(ic + Vector2(-21.0, 0.0), ic + Vector2(-8.0, 0.0), icon_col, 2.4, true)
	ads_visual.draw_line(ic + Vector2(8.0, 0.0), ic + Vector2(21.0, 0.0), icon_col, 2.4, true)
	ads_visual.draw_line(ic + Vector2(0.0, -21.0), ic + Vector2(0.0, -8.0), icon_col, 2.4, true)
	ads_visual.draw_line(ic + Vector2(0.0, 8.0), ic + Vector2(0.0, 21.0), icon_col, 2.4, true)
	ads_visual.draw_circle(ic, 3.0, ring)


func _on_draw_fire_btn() -> void:
	var s := fire_visual.size
	var c := s * 0.5
	var radius := minf(s.x, s.y) * 0.45
	var fill := Color(0.48, 0.05, 0.06, 0.92).lerp(Color(0.75, 0.14, 0.12, 0.96), _fire_press_flash)
	var ring := RED_GLOW.lerp(Color(1.0, 0.65, 0.5, 1.0), _fire_press_flash)

	fire_visual.draw_circle(c, radius, fill)
	fire_visual.draw_arc(c, radius + 3.5, 0.0, TAU, 48, Color(ring.r, ring.g, ring.b, 0.30), 6.5, true)
	fire_visual.draw_arc(c, radius, 0.0, TAU, 48, ring, 3.2, true)

	var ic := c + Vector2(0.0, -11.0)
	var fwd := Vector2(0.707, -0.707)
	var right := Vector2(0.707, 0.707)
	var bullet := PackedVector2Array([
		ic + fwd * 17.0,
		ic + fwd * 4.0 + right * 6.0,
		ic - fwd * 12.0 + right * 6.0,
		ic - fwd * 12.0 - right * 6.0,
		ic + fwd * 4.0 - right * 6.0,
	])
	fire_visual.draw_colored_polygon(bullet, Color(0.99, 0.99, 1.0, 1.0))
	fire_visual.draw_line(ic - fwd * 15.0 + right * 6.5, ic - fwd * 15.0 - right * 6.5, Color(0.99, 0.99, 1.0, 1.0), 3.2, true)


func _on_draw_ammo_glass() -> void:
	var s := ammo_glass.size
	var cut := 18.0
	var pts := PackedVector2Array([
		Vector2(cut, 2.0),
		Vector2(s.x - cut, 2.0),
		Vector2(s.x - 2.0, s.y - cut),
		Vector2(s.x - cut, s.y - 2.0),
		Vector2(cut, s.y - 2.0),
		Vector2(2.0, s.y - cut),
	])
	var border_col := CYAN_GLOW
	if _shells_count < 2 and not _is_reloading:
		var pulse := 0.5 + 0.5 * sin(_pulse_time * 6.5)
		border_col = CYAN_GLOW.lerp(Color(1.0, 0.78, 0.25, 1.0), pulse * 0.85)
	_draw_glowing_closed_poly(ammo_glass, pts, GLASS_FILL, border_col, 2.0)


func _on_draw_shells_icons() -> void:
	var s := shells_canvas.size
	var cx := s.x * 0.5
	_draw_single_shell_vector(shells_canvas, Vector2(cx - 18.0, s.y * 0.5 + 1.0), _shells_count >= 1)
	_draw_single_shell_vector(shells_canvas, Vector2(cx + 18.0, s.y * 0.5 + 1.0), _shells_count >= 2)


func _draw_single_shell_vector(ctrl: Control, center: Vector2, loaded: bool) -> void:
	var w := 18.0
	var hw := w * 0.5
	if loaded:
		ctrl.draw_rect(Rect2(center.x - hw, center.y - 22.0, w, 31.0), Color(0.90, 0.14, 0.12, 1.0))
		ctrl.draw_rect(Rect2(center.x - hw + 3.0, center.y - 20.0, 3.5, 27.0), Color(1.0, 0.45, 0.40, 0.75))
		ctrl.draw_rect(Rect2(center.x - hw, center.y - 22.0, w, 4.0), Color(0.68, 0.08, 0.07, 1.0))
		ctrl.draw_rect(Rect2(center.x - hw - 1.0, center.y + 9.0, w + 2.0, 11.0), Color(0.92, 0.73, 0.28, 1.0))
		ctrl.draw_rect(Rect2(center.x - hw + 2.0, center.y + 10.0, 3.5, 9.0), Color(1.0, 0.90, 0.58, 0.8))
		ctrl.draw_rect(Rect2(center.x - hw - 2.0, center.y + 20.0, w + 4.0, 3.5), Color(0.82, 0.62, 0.20, 1.0))
	else:
		var empty_hull := Color(0.28, 0.34, 0.42, 0.42)
		var empty_rim := Color(0.45, 0.54, 0.64, 0.45)
		ctrl.draw_rect(Rect2(center.x - hw, center.y - 22.0, w, 31.0), empty_hull)
		ctrl.draw_rect(Rect2(center.x - hw, center.y - 22.0, w, 31.0), empty_rim, false, 1.5)
		ctrl.draw_rect(Rect2(center.x - hw - 1.0, center.y + 9.0, w + 2.0, 12.0), Color(0.32, 0.36, 0.42, 0.45))


func _on_draw_dedicated_reload_btn() -> void:
	var s := dedicated_reload_visual.size
	var c := s * 0.5
	var r := minf(s.x, s.y) * 0.5 - 4.0
	var needs_reload := _shells_count < 2 and not _is_reloading
	var pulse := 0.5 + 0.5 * sin(_pulse_time * 6.5)

	var fill_col := Color(0.039, 0.082, 0.141, 0.84)
	var ring_col := Color(0.22, 0.74, 0.97, 0.62)
	if _is_reloading:
		ring_col = Color(0.38, 0.92, 1.0, 1.0)
		fill_col = Color(0.06, 0.16, 0.28, 0.90)
	elif needs_reload:
		ring_col = CYAN_GLOW.lerp(Color(1.0, 0.74, 0.22, 1.0), 0.55 + pulse * 0.45)
		fill_col = Color(0.08, 0.11, 0.18, 0.88)

	dedicated_reload_visual.draw_circle(c, r, fill_col)
	dedicated_reload_visual.draw_arc(c, r + 1.0, 0.0, TAU, 48, Color(ring_col.r, ring_col.g, ring_col.b, 0.24), 6.0, true)
	dedicated_reload_visual.draw_arc(c, r, 0.0, TAU, 48, Color(ring_col.r, ring_col.g, ring_col.b, 0.52), 3.4, true)
	dedicated_reload_visual.draw_arc(c, r, 0.0, TAU, 48, ring_col, 2.2, true)

	# Crisp clockwise reload arrow centered above "RELOAD" text
	var ic := Vector2(c.x, c.y - 10.0)
	var arrow_r := 11.5
	var arrow_col := Color(1.0, 0.86, 0.42, 1.0) if needs_reload else (Color(0.55, 0.95, 1.0, 1.0) if _is_reloading else Color(0.88, 0.95, 1.0, 0.86))
	var a_start := -PI * 1.48
	var a_end := -PI * 0.14
	dedicated_reload_visual.draw_arc(ic, arrow_r, a_start, a_end, 22, arrow_col, 2.6, true)

	var tip_base := ic + Vector2(cos(a_end), sin(a_end)) * arrow_r
	var tangent := Vector2(-sin(a_end), cos(a_end))
	var radial := Vector2(cos(a_end), sin(a_end))
	dedicated_reload_visual.draw_colored_polygon(PackedVector2Array([
		tip_base + tangent * 5.2,
		tip_base - tangent * 2.4 + radial * 5.0,
		tip_base - tangent * 2.4 - radial * 5.0,
	]), arrow_col)

	var lbl := dedicated_reload_visual.get_node_or_null("Label") as Label
	if lbl != null:
		lbl.modulate = arrow_col


func _on_draw_tut_gyro() -> void:
	var c := tut_gyro_icon.size * 0.5
	tut_gyro_icon.draw_circle(c, 25.0, Color(0.06, 0.16, 0.30, 0.9))
	tut_gyro_icon.draw_arc(c, 25.0, 0.0, TAU, 36, CYAN_GLOW, 2.0, true)
	# Landscape phone silhouette + tilt arcs
	tut_gyro_icon.draw_rect(Rect2(c.x - 14.0, c.y - 9.0, 28.0, 18.0), Color(0.85, 0.96, 1.0, 1.0), false, 2.2)
	tut_gyro_icon.draw_arc(c, 19.0, -2.4, -0.7, 12, Color(1.0, 0.86, 0.34, 1.0), 2.0, true)
	tut_gyro_icon.draw_arc(c, 19.0, 0.7, 2.4, 12, Color(1.0, 0.86, 0.34, 1.0), 2.0, true)


func _on_draw_tut_aim() -> void:
	var c := tut_aim_icon.size * 0.5
	tut_aim_icon.draw_circle(c, 25.0, Color(0.06, 0.16, 0.30, 0.9))
	tut_aim_icon.draw_arc(c, 25.0, 0.0, TAU, 36, CYAN_GLOW, 2.0, true)
	tut_aim_icon.draw_arc(c, 12.0, 0.0, TAU, 24, Color(0.98, 0.99, 1.0, 1.0), 2.2, true)
	tut_aim_icon.draw_line(c + Vector2(-17.0, 0.0), c + Vector2(-6.0, 0.0), CYAN_GLOW, 2.0, true)
	tut_aim_icon.draw_line(c + Vector2(6.0, 0.0), c + Vector2(17.0, 0.0), CYAN_GLOW, 2.0, true)
	tut_aim_icon.draw_line(c + Vector2(0.0, -17.0), c + Vector2(0.0, -6.0), CYAN_GLOW, 2.0, true)
	tut_aim_icon.draw_line(c + Vector2(0.0, 6.0), c + Vector2(0.0, 17.0), CYAN_GLOW, 2.0, true)


func _on_draw_tut_fire() -> void:
	var c := tut_fire_icon.size * 0.5
	tut_fire_icon.draw_circle(c, 25.0, Color(0.42, 0.06, 0.08, 0.92))
	tut_fire_icon.draw_arc(c, 25.0, 0.0, TAU, 36, RED_GLOW, 2.2, true)
	var fwd := Vector2(0.707, -0.707)
	var right := Vector2(0.707, 0.707)
	tut_fire_icon.draw_colored_polygon(PackedVector2Array([
		c + fwd * 12.0,
		c + fwd * 2.0 + right * 4.5,
		c - fwd * 10.0 + right * 4.5,
		c - fwd * 10.0 - right * 4.5,
		c + fwd * 2.0 - right * 4.5,
	]), Color(1.0, 1.0, 1.0, 1.0))


func _on_draw_tut_reload() -> void:
	var c := tut_reload_icon.size * 0.5
	tut_reload_icon.draw_circle(c, 25.0, Color(0.06, 0.16, 0.30, 0.9))
	tut_reload_icon.draw_arc(c, 25.0, 0.0, TAU, 36, CYAN_GLOW, 2.0, true)
	tut_reload_icon.draw_rect(Rect2(c.x - 10.0, c.y - 11.0, 8.0, 16.0), Color(0.90, 0.14, 0.12, 1.0))
	tut_reload_icon.draw_rect(Rect2(c.x - 10.0, c.y + 5.0, 8.0, 5.0), Color(0.92, 0.73, 0.28, 1.0))
	tut_reload_icon.draw_rect(Rect2(c.x + 2.0, c.y - 11.0, 8.0, 16.0), Color(0.90, 0.14, 0.12, 1.0))
	tut_reload_icon.draw_rect(Rect2(c.x + 2.0, c.y + 5.0, 8.0, 5.0), Color(0.92, 0.73, 0.28, 1.0))


func _on_reticle_draw() -> void:
	var center := reticle.size * 0.5
	var base_radius := lerpf(_reticle_hip_radius, _reticle_ads_radius, _ads_blend) + (_recoil_bloom * 15.0)
	var ring_col := Color(0.98, 0.99, 1.0, 0.98) if _ads_blend < 0.5 else Color(0.58, 0.95, 1.0, 1.0)
	var outline_col := Color(0.02, 0.04, 0.08, 0.88)
	var glow_col := Color(0.22, 0.74, 0.97, 0.34)
	var line_w := lerpf(2.5, 2.8, _ads_blend)

	var gap := 0.24
	for q in range(4):
		var a0 := float(q) * (PI * 0.5) + gap
		var a1 := float(q + 1) * (PI * 0.5) - gap
		reticle.draw_arc(center, base_radius, a0, a1, 14, outline_col, line_w + 3.2, true)
		reticle.draw_arc(center, base_radius, a0, a1, 14, glow_col, line_w + 1.8, true)
		reticle.draw_arc(center, base_radius, a0, a1, 14, ring_col, line_w, true)

	var tick_in := base_radius * (0.38 if _is_hard_precision else 0.52)
	var tick_out := base_radius + (11.0 if _is_hard_precision else 9.0)
	for t_dir in TICK_DIRS:
		var p0 := center + t_dir * tick_in
		var p1 := center + t_dir * tick_out
		reticle.draw_line(p0, p1, outline_col, line_w + 3.2, true)
		reticle.draw_line(p0, p1, glow_col, line_w + 1.6, true)
		reticle.draw_line(p0, p1, ring_col, line_w, true)

	var dot_r := 3.6 if _is_hard_precision else 3.2
	reticle.draw_circle(center, dot_r + 1.8, outline_col)
	var dot_col := Color(1.0, 0.30, 0.16, 1.0) if (_ads_blend > 0.5 or _is_hard_precision) else Color(0.98, 0.99, 1.0, 0.98)
	reticle.draw_circle(center, dot_r, dot_col)

	if _hitmarker_timer > 0.0:
		var hm_a := clampf(_hitmarker_timer / 0.24, 0.0, 1.0)
		var hm_outline := Color(0.02, 0.04, 0.08, 0.85 * hm_a)
		var hm_col := Color(1.0, 0.28, 0.18, hm_a)
		var d1 := 8.0
		var d2 := 19.0
		for c_dir in HIT_CORNERS:
			reticle.draw_line(center + c_dir * d2, center + c_dir * d1, hm_outline, 5.4, true)
			reticle.draw_line(center + c_dir * d2, center + c_dir * d1, hm_col, 3.0, true)
