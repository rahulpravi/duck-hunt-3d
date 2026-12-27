extends Node3D
class_name PlayerController

## Emitted whenever the player fires a shell (hits reported separately per downed duck).
signal shot_fired(shells_remaining: int, pellets_hit_count: int)
## Emitted when ammo count changes.
signal ammo_changed(shells_remaining: int)
## Emitted when ADS state toggles or changes.
signal ads_changed(is_ads: bool)
## Emitted when the 4-stage break-action reload begins, advances stages, or finishes.
signal reload_stage_changed(stage: int, stage_name: String)
## Emitted when pellets strike the lake surface instead of a duck.
signal water_pellet_hit(world_pos: Vector3)
## Emitted when the player presses Escape/Pause while active.
signal pause_requested()

enum ReloadStage {
	NONE = 0,
	OPENING = 1,
	EJECTING = 2,
	INSERTING = 3,
	CLOSING = 4,
}

@export_group("Aiming & Gyroscope")
@export var gyro_sensitivity: float = 1.2
@export var ads_gyro_multiplier: float = 0.45
@export var gyro_deadzone_rad: float = 0.015
@export var gyro_low_pass_speed: float = 22.0
@export var invert_gyro_x: bool = false
@export var invert_gyro_y: bool = false
@export var mouse_sensitivity: float = 0.0024
@export var ads_mouse_multiplier: float = 0.45
@export var yaw_limit_deg: float = 95.0
@export var pitch_min_deg: float = -18.0
@export var pitch_max_deg: float = 68.0
@export var default_pitch_deg: float = 9.0

@export_group("Scope / ADS")
@export var hip_fov: float = 70.0
@export var ads_fov: float = 38.0
@export var ads_lerp_speed: float = 12.0
@export var hip_gun_pos: Vector3 = Vector3(0.19, -0.155, -0.34)
@export var ads_gun_pos: Vector3 = Vector3(0.0, -0.108, -0.29)

@export_group("Shotgun Combat")
@export var max_shells: int = 2
@export var pellet_count: int = 7
@export var hip_spread_deg: float = 5.2
@export var ads_spread_deg: float = 2.6
@export var max_shot_range: float = 160.0
@export var fire_cooldown: float = 0.22
@export var auto_reload_delay: float = 0.22

@export_group("Spring-Damper Recoil")
@export var recoil_stiffness: float = 210.0
@export var recoil_damping: float = 21.0
@export var cam_recoil_stiffness: float = 150.0
@export var cam_recoil_damping: float = 19.0
@export var kick_z_impulse: float = 0.095
@export var kick_pitch_deg: float = 11.5
@export var kick_roll_deg: float = 5.5
@export var cam_kick_pitch_deg: float = 2.2

@onready var yaw_pivot: Node3D = $YawPivot
@onready var pitch_pivot: Node3D = $YawPivot/PitchPivot
@onready var camera_pivot: Node3D = $YawPivot/PitchPivot/CameraPivot
@onready var camera: Camera3D = $YawPivot/PitchPivot/CameraPivot/Camera3D
@onready var shotgun_pivot: Node3D = $YawPivot/PitchPivot/ShotgunPivot
@onready var shotgun_root: Node3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot
@onready var custom_model_anchor: Node3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/CustomModelAnchor
@onready var barrel_pivot: Node3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot
@onready var muzzle_point: Marker3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot/MuzzlePoint
@onready var muzzle_flash: Node3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot/MuzzlePoint/MuzzleFlash
@onready var muzzle_light: OmniLight3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot/MuzzlePoint/MuzzleFlash/FlashLight
@onready var muzzle_smoke: CPUParticles3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot/MuzzlePoint/MuzzleSmoke
@onready var barrel_wisps: CPUParticles3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot/MuzzlePoint/BarrelWisps
@onready var shell_top: Node3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot/ChamberAnchor/ShellTop
@onready var shell_bottom: Node3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot/ChamberAnchor/ShellBottom
@onready var anim_player: AnimationPlayer = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/AnimationPlayer

var _yaw_rad: float = 0.0
var _pitch_rad: float = 0.0
var _smoothed_gyro: Vector2 = Vector2.ZERO
var _sensors_screen_aligned: bool = true
var _reverse_landscape: bool = false
var _controls_enabled: bool = false

var _shells_remaining: int = 2
var _ads_enabled: bool = false
var _ads_blend: float = 0.0
var _reload_stage: ReloadStage = ReloadStage.NONE
var _fire_timer: float = 0.0
var _auto_reload_timer: float = -1.0
var _flash_timer: float = 0.0
var _wisp_timer: float = 0.0
var _idle_sway_time: float = 0.0
var _is_desktop: bool = false
var _is_touchscreen_device: bool = false
var _has_custom_shotgun: bool = false
var _vibration_enabled: bool = true
var _camera_recoil_shake: bool = true
const BASE_MOUSE_SENSITIVITY: float = 0.0024
var _custom_reload_anim_name: StringName = &""
var _procedural_reload_timer: float = -1.0
var _custom_barrel_pivot: Node3D = null
var _custom_release_pivot: Node3D = null
var _custom_chamber_anchor: Node3D = null
var _custom_shell_a: Node3D = null
var _custom_shell_b: Node3D = null
var _custom_shell_a_rest: Vector3 = Vector3(-0.013, 0.0, 0.0)
var _custom_shell_b_rest: Vector3 = Vector3(0.013, 0.0, 0.0)
var _second_insert_sfx_played: bool = false
var _reload_anim_connected: bool = false
var _aim_mode: int = GameConfigManager.DEFAULT_AIM_MODE
var _touch_aim_sensitivity: float = GameConfigManager.DEFAULT_TOUCH_AIM_SENSITIVITY

# Spring-damper state variables for realistic procedural recoil recovery.
var _gun_kick_z: float = 0.0
var _gun_kick_z_vel: float = 0.0
var _gun_kick_pitch: float = 0.0
var _gun_kick_pitch_vel: float = 0.0
var _gun_kick_roll: float = 0.0
var _gun_kick_roll_vel: float = 0.0
var _cam_kick_pitch: float = 0.0
var _cam_kick_pitch_vel: float = 0.0

var _audio_shot: AudioStreamPlayer
var _mech_audio_pool: Array[AudioStreamPlayer] = []
var _mech_pool_idx: int = 0
var _pellet_ray_query: PhysicsRayQueryParameters3D
var _prewarm_frames_left: int = 0
@onready var _game_config: GameConfigManager = get_node_or_null("/root/GameConfig") as GameConfigManager
var _sfx_blast: AudioStreamWAV
var _sfx_open: AudioStreamWAV
var _sfx_eject: AudioStreamWAV
var _sfx_insert: AudioStreamWAV
var _sfx_close: AudioStreamWAV
var _sfx_dry: AudioStreamWAV


func _ready() -> void:
	_pitch_rad = deg_to_rad(default_pitch_deg)
	_apply_aim_transforms()

	_pellet_ray_query = PhysicsRayQueryParameters3D.new()
	_pellet_ray_query.collision_mask = 3
	_pellet_ray_query.collide_with_areas = true
	_pellet_ray_query.collide_with_bodies = true

	camera.fov = hip_fov
	shotgun_pivot.position = hip_gun_pos
	muzzle_flash.visible = false
	muzzle_light.light_energy = 0.0

	_setup_audio()
	_try_swap_custom_shotgun_glb()
	anim_player.animation_finished.connect(_on_reload_animation_finished)

	_is_touchscreen_device = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	_is_desktop = not _is_touchscreen_device and OS.get_name() in ["Windows", "macOS", "Linux"]
	if _game_config != null:
		_game_config.settings_changed.connect(sync_from_config)
		_game_config.difficulty_changed.connect(func(_mode: int) -> void: sync_from_config())
		sync_from_config()

	set_controls_enabled(false)
	ammo_changed.emit(_shells_remaining)
	ads_changed.emit(_ads_enabled)


## Pre-warms muzzle flash, smoke particles, and shell shaders invisibly behind Splash.
func prewarm_fx() -> void:
	_prewarm_frames_left = 3
	muzzle_flash.visible = true
	muzzle_flash.scale = Vector3.ONE * 0.001
	muzzle_light.light_energy = 0.01
	muzzle_smoke.restart()
	muzzle_smoke.emitting = true
	barrel_wisps.emitting = true
	_set_custom_shells_pose(true, _custom_shell_a_rest, _custom_shell_b_rest, Vector3.ZERO, Vector3.ZERO)


## Syncs gyro sensitivity, invert toggles, and difficulty cone spread from GameConfig.
func sync_from_config() -> void:
	var cfg := _game_config
	if cfg == null:
		return
	gyro_sensitivity = cfg.gyro_sensitivity
	ads_gyro_multiplier = cfg.ads_sensitivity
	ads_mouse_multiplier = cfg.ads_sensitivity
	mouse_sensitivity = BASE_MOUSE_SENSITIVITY * cfg.mouse_sensitivity_scale
	invert_gyro_x = cfg.invert_gyro_x
	invert_gyro_y = cfg.invert_gyro_y
	_vibration_enabled = cfg.vibration_enabled
	_camera_recoil_shake = cfg.camera_recoil_shake
	_aim_mode = cfg.aim_mode
	_touch_aim_sensitivity = cfg.touch_aim_sensitivity
	if _aim_mode == GameConfigManager.AimMode.TOUCH_DRAG:
		_smoothed_gyro = Vector2.ZERO

	var diff_cfg: Dictionary = cfg.get_difficulty_config()
	pellet_count = int(diff_cfg["pellet_count"])
	hip_spread_deg = float(diff_cfg["hip_spread_deg"])
	ads_spread_deg = float(diff_cfg["ads_spread_deg"])

	var target_smoke := 6 if cfg.quality_preset == GameConfigManager.QualityPreset.LOW else (10 if cfg.quality_preset == GameConfigManager.QualityPreset.MEDIUM else 16)
	var target_wisps := 4 if cfg.quality_preset == GameConfigManager.QualityPreset.LOW else (8 if cfg.quality_preset == GameConfigManager.QualityPreset.MEDIUM else 12)
	if muzzle_smoke != null and muzzle_smoke.amount != target_smoke:
		muzzle_smoke.amount = target_smoke
	if barrel_wisps != null and barrel_wisps.amount != target_wisps:
		barrel_wisps.amount = target_wisps


## Enables or disables player aiming/firing controls (disabled on Home Screen & Pause).
func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	_smoothed_gyro = Vector2.ZERO
	if _is_desktop and DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if enabled else Input.MOUSE_MODE_VISIBLE)


## Resets weapon state, ammo, ADS, recoil springs, and aim for a fresh hunt.
func reset_for_hunt() -> void:
	_auto_reload_timer = -1.0
	_procedural_reload_timer = -1.0
	_second_insert_sfx_played = false
	_fire_timer = 0.0
	_reload_stage = ReloadStage.NONE
	if anim_player != null:
		if anim_player.is_playing():
			anim_player.stop()
		if anim_player.has_animation(&"RESET"):
			anim_player.play(&"RESET")
	_reset_custom_reload_poses()
	_shells_remaining = max_shells
	shell_top.visible = true
	shell_bottom.visible = true
	_ads_enabled = false
	_ads_blend = 0.0
	_gun_kick_z = 0.0
	_gun_kick_z_vel = 0.0
	_gun_kick_pitch = 0.0
	_gun_kick_pitch_vel = 0.0
	_gun_kick_roll = 0.0
	_gun_kick_roll_vel = 0.0
	_cam_kick_pitch = 0.0
	_cam_kick_pitch_vel = 0.0
	recenter_gyro()
	ammo_changed.emit(_shells_remaining)
	ads_changed.emit(false)
	reload_stage_changed.emit(ReloadStage.NONE, "")


func _setup_audio() -> void:
	_sfx_blast = ProceduralSoundBank.create_shotgun_blast()
	_sfx_open = ProceduralSoundBank.create_hinge_open()
	_sfx_eject = ProceduralSoundBank.create_shell_eject()
	_sfx_insert = ProceduralSoundBank.create_shell_slide()
	_sfx_close = ProceduralSoundBank.create_barrel_snap()
	_sfx_dry = ProceduralSoundBank.create_mechanical_click(1100.0, 55.0, 0.05, 0.28)

	_audio_shot = AudioStreamPlayer.new()
	_audio_shot.stream = _sfx_blast
	_audio_shot.bus = &"SFX"
	_audio_shot.volume_db = -3.0
	add_child(_audio_shot)

	for i in range(3):
		var mech_p := AudioStreamPlayer.new()
		mech_p.bus = &"SFX"
		mech_p.volume_db = -5.0
		add_child(mech_p)
		_mech_audio_pool.append(mech_p)


func _exit_tree() -> void:
	if _audio_shot != null:
		_audio_shot.stop()
		_audio_shot.stream = null
	for mech_p in _mech_audio_pool:
		if mech_p != null:
			mech_p.stop()
			mech_p.stream = null


func _is_mobile_or_touchscreen() -> bool:
	return _is_touchscreen_device or OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()


func _unhandled_input(event: InputEvent) -> void:
	if not _controls_enabled:
		return

	if event.is_echo():
		return

	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		pause_requested.emit()
		return

	# Never trigger shooting, ADS, or look actions from raw screen touches or drags.
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		return

	# Never trigger firing or ADS from emulated touch mouse events or on mobile/touchscreens.
	var is_touch_device := _is_mobile_or_touchscreen()
	if event is InputEventMouseButton or event is InputEventMouseMotion:
		if is_touch_device or event.device == InputEvent.DEVICE_ID_EMULATION:
			return

	if not _is_desktop or OS.has_feature("mobile"):
		return

	# Reject emulated input devices (device == -1) on desktop as well.
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return

	if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		var next_mode := Input.MOUSE_MODE_VISIBLE if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		Input.set_mouse_mode(next_mode)
		return

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		var sens_mult := ads_mouse_multiplier if is_ads_effective() else 1.0
		_yaw_rad -= event.relative.x * mouse_sensitivity * sens_mult
		_pitch_rad -= event.relative.y * mouse_sensitivity * sens_mult
		_clamp_aim()
		return

	# Clicking the 3D viewport when cursor is visible recaptures mouse look.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED and DisplayServer.get_name() != "headless":
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			return

	# Desktop-only genuine hardware mouse/keyboard actions.
	if not (event is InputEventMouseButton or event is InputEventKey):
		return

	if event.is_action_pressed("fire"):
		request_fire()
	elif event.is_action_pressed("ads"):
		toggle_ads()
	elif event.is_action_pressed("reload"):
		request_reload()
	elif event.is_action_pressed("recenter_gyro"):
		recenter_gyro()


func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	_idle_sway_time += dt
	_fire_timer = maxf(0.0, _fire_timer - dt)

	if _prewarm_frames_left > 0:
		_prewarm_frames_left -= 1
		if _prewarm_frames_left <= 0:
			muzzle_flash.visible = false
			muzzle_flash.scale = Vector3.ONE
			muzzle_light.light_energy = 0.0
			muzzle_smoke.emitting = false
			barrel_wisps.emitting = false
			_set_custom_shells_pose(false, _custom_shell_a_rest, _custom_shell_b_rest, Vector3.ZERO, Vector3.ZERO)

	if _controls_enabled:
		_update_gyroscope(dt)

	_update_ads(dt)
	_update_recoil_springs(dt)
	_update_muzzle_flash(dt)
	_update_reload_state_machine(dt)
	_apply_aim_transforms()


func is_gyro_enabled() -> bool:
	return _aim_mode != GameConfigManager.AimMode.TOUCH_DRAG


func is_touch_drag_enabled() -> bool:
	return _aim_mode != GameConfigManager.AimMode.GYROSCOPE


func apply_touch_drag_delta(delta_px: Vector2) -> void:
	if not _controls_enabled:
		return
	if _aim_mode == GameConfigManager.AimMode.GYROSCOPE:
		return
	var vp := get_viewport()
	var vp_h := 720.0
	if vp != null:
		vp_h = maxf(320.0, vp.get_visible_rect().size.y)
	var sens_mult := ads_gyro_multiplier if is_ads_effective() else 1.0
	var rad_per_px := (1.85 / vp_h) * _touch_aim_sensitivity * sens_mult
	_yaw_rad -= delta_px.x * rad_per_px
	_pitch_rad -= delta_px.y * rad_per_px
	_clamp_aim()
	_apply_aim_transforms()


func _update_gyroscope(delta: float) -> void:
	if _aim_mode == GameConfigManager.AimMode.TOUCH_DRAG:
		_smoothed_gyro = Vector2.ZERO
		return
	var raw_gyro: Vector3 = Input.get_gyroscope()
	if raw_gyro == Vector3.ZERO and _smoothed_gyro == Vector2.ZERO:
		return

	# Detect whether Android reports screen-rotated or raw portrait hardware sensor axes.
	var orientation := DisplayServer.screen_get_orientation()
	var gravity := Input.get_gravity()
	if gravity.length_squared() > 4.0:
		if absf(gravity.y) > absf(gravity.x) + 1.5:
			# Screen-aligned gravity (0, -9.8, 0): Godot Android already aligned sensors to screen.
			_sensors_screen_aligned = true
		elif absf(gravity.x) > absf(gravity.y) + 1.5:
			# Raw portrait hardware gravity (+-9.8, 0, 0) while held in landscape.
			_sensors_screen_aligned = false
			if gravity.x > 3.5:
				_reverse_landscape = true
			elif gravity.x < -3.5:
				_reverse_landscape = false
	elif orientation == DisplayServer.SCREEN_REVERSE_LANDSCAPE:
		_reverse_landscape = true
	elif orientation == DisplayServer.SCREEN_LANDSCAPE:
		_reverse_landscape = false

	var yaw_rate := 0.0
	var pitch_rate := 0.0
	if _sensors_screen_aligned:
		# Screen-aligned Android frame: X = horizontal pitch axis, Y = vertical yaw axis.
		# Default invert_gyro_y = false matches physical tilt-up -> aim-up on Android devices.
		pitch_rate = raw_gyro.x
		yaw_rate = raw_gyro.y
	else:
		# Unrotated hardware portrait frame rotated 90 deg into landscape / reverse landscape.
		yaw_rate = -raw_gyro.x if _reverse_landscape else raw_gyro.x
		pitch_rate = raw_gyro.y if _reverse_landscape else -raw_gyro.y

	if invert_gyro_x:
		yaw_rate = -yaw_rate
	if invert_gyro_y:
		pitch_rate = -pitch_rate

	# Exponential low-pass smoothing filter eliminates high-frequency sensor jitter.
	var alpha := 1.0 - exp(-gyro_low_pass_speed * delta)
	_smoothed_gyro = _smoothed_gyro.lerp(Vector2(yaw_rate, pitch_rate), alpha)

	# Radial deadzone (0.015 rad/s) prevents stationary drift with smooth threshold entry.
	var mag := _smoothed_gyro.length()
	var filtered_rate := Vector2.ZERO
	if mag > gyro_deadzone_rad:
		filtered_rate = _smoothed_gyro * ((mag - gyro_deadzone_rad) / mag)

	var sens_mult := ads_gyro_multiplier if is_ads_effective() else 1.0
	_yaw_rad += filtered_rate.x * gyro_sensitivity * sens_mult * delta
	_pitch_rad += filtered_rate.y * gyro_sensitivity * sens_mult * delta
	_clamp_aim()


func _clamp_aim() -> void:
	var yaw_lim := deg_to_rad(yaw_limit_deg)
	_yaw_rad = clampf(_yaw_rad, -yaw_lim, yaw_lim)
	_pitch_rad = clampf(_pitch_rad, deg_to_rad(pitch_min_deg), deg_to_rad(pitch_max_deg))


func _apply_aim_transforms() -> void:
	yaw_pivot.rotation.y = _yaw_rad
	pitch_pivot.rotation.x = _pitch_rad
	camera_pivot.rotation.x = _cam_kick_pitch

	var sway_scale := lerpf(1.0, 0.32, _ads_blend)
	var sway_x := sin(_idle_sway_time * 1.4) * 0.0035 * sway_scale
	var sway_y := cos(_idle_sway_time * 2.1) * 0.0030 * sway_scale
	var base_pos := hip_gun_pos.lerp(ads_gun_pos, _ads_blend)

	shotgun_pivot.position = base_pos + Vector3(sway_x, sway_y, _gun_kick_z)
	shotgun_pivot.rotation = Vector3(_gun_kick_pitch, 0.0, _gun_kick_roll)


func _update_ads(delta: float) -> void:
	var target_blend := 1.0 if is_ads_effective() else 0.0
	_ads_blend = lerpf(_ads_blend, target_blend, minf(1.0, delta * ads_lerp_speed))
	camera.fov = lerpf(hip_fov, ads_fov, _ads_blend)


func _update_recoil_springs(delta: float) -> void:
	var az := -recoil_stiffness * _gun_kick_z - recoil_damping * _gun_kick_z_vel
	_gun_kick_z_vel += az * delta
	_gun_kick_z += _gun_kick_z_vel * delta

	var ap := -recoil_stiffness * _gun_kick_pitch - recoil_damping * _gun_kick_pitch_vel
	_gun_kick_pitch_vel += ap * delta
	_gun_kick_pitch += _gun_kick_pitch_vel * delta

	var ar := -recoil_stiffness * _gun_kick_roll - recoil_damping * _gun_kick_roll_vel
	_gun_kick_roll_vel += ar * delta
	_gun_kick_roll += _gun_kick_roll_vel * delta

	if not _camera_recoil_shake:
		_cam_kick_pitch = 0.0
		_cam_kick_pitch_vel = 0.0
	else:
		var ac := -cam_recoil_stiffness * _cam_kick_pitch - cam_recoil_damping * _cam_kick_pitch_vel
		_cam_kick_pitch_vel += ac * delta
		_cam_kick_pitch += _cam_kick_pitch_vel * delta


func _update_muzzle_flash(delta: float) -> void:
	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _flash_timer <= 0.0:
			muzzle_flash.visible = false
			muzzle_light.light_energy = 0.0
		else:
			var t := _flash_timer / 0.07
			muzzle_light.light_energy = 5.6 * t
			muzzle_flash.scale = Vector3.ONE * (0.85 + 0.55 * t)

	if _wisp_timer > 0.0:
		_wisp_timer -= delta
		if _wisp_timer <= 0.0:
			barrel_wisps.emitting = false


func _update_reload_state_machine(delta: float) -> void:
	if _auto_reload_timer > 0.0:
		_auto_reload_timer -= delta
		if _auto_reload_timer <= 0.0:
			_auto_reload_timer = -1.0
			request_reload()

	if _reload_stage == ReloadStage.NONE:
		return

	var t := 0.0
	if _procedural_reload_timer >= 0.0:
		_procedural_reload_timer += delta
		t = _procedural_reload_timer
		_animate_custom_model_reload(t)
		if t >= 0.80 and not _second_insert_sfx_played:
			_second_insert_sfx_played = true
			_play_mech(_sfx_insert)
		if t >= 1.4:
			_procedural_reload_timer = -1.0
			_finish_reload()
			return
	else:
		var use_anim := _custom_reload_anim_name if (_has_custom_shotgun and _custom_reload_anim_name != &"") else &"reload"
		t = anim_player.current_animation_position if anim_player.is_playing() and anim_player.current_animation == use_anim else 1.4

	var next_stage := ReloadStage.CLOSING
	if t < 0.30:
		next_stage = ReloadStage.OPENING
	elif t < 0.55:
		next_stage = ReloadStage.EJECTING
	elif t < 1.10:
		next_stage = ReloadStage.INSERTING
	else:
		next_stage = ReloadStage.CLOSING

	if next_stage != _reload_stage:
		_enter_reload_stage(next_stage)


func _smoothstep01(x: float) -> float:
	var c := clampf(x, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)


func _animate_custom_model_reload(t: float) -> void:
	if custom_model_anchor == null:
		return

	var target_pos := Vector3.ZERO
	var target_rot := Vector3.ZERO
	var barrel_pitch_deg := 0.0
	var lever_yaw_deg := 0.0

	if t < 0.30:
		# Stage 1 (0.0s - 0.30s): Tilt gun inward, swing release lever, hinge barrel -38 deg open.
		var k := _smoothstep01(t / 0.30)
		target_pos = Vector3(-0.065 * k, -0.055 * k, 0.055 * k)
		target_rot = Vector3(deg_to_rad(-18.0 * k), deg_to_rad(24.0 * k), deg_to_rad(28.0 * k))
		barrel_pitch_deg = -38.0 * k
		lever_yaw_deg = 28.0 * k
		_set_custom_shells_pose(t > 0.08, _custom_shell_a_rest + Vector3(0.0, 0.0, 0.022 * k), _custom_shell_b_rest + Vector3(0.0, 0.0, 0.022 * k), Vector3.ZERO, Vector3.ZERO)
	elif t < 0.55:
		# Stage 2 (0.30s - 0.55s): Ejector kick + 2 spent red shells spin out in a parabolic arc.
		var u := clampf((t - 0.30) / 0.25, 0.0, 1.0)
		var bump := sin(u * PI)
		target_pos = Vector3(-0.068, -0.062 - 0.018 * bump, 0.062 + 0.015 * bump)
		target_rot = Vector3(deg_to_rad(-21.0 - 4.0 * bump), deg_to_rad(25.0), deg_to_rad(30.0))
		barrel_pitch_deg = -38.0 - 3.5 * bump
		lever_yaw_deg = 28.0

		var arc_y_a := sin(u * PI) * 0.11 - u * u * 0.08
		var arc_y_b := sin(u * PI) * 0.085 - u * u * 0.095
		var p_a := _custom_shell_a_rest + Vector3(-0.03 * u, arc_y_a, 0.022 + 0.26 * u)
		var p_b := _custom_shell_b_rest + Vector3(0.04 * u, arc_y_b, 0.022 + 0.23 * u)
		var r_a := Vector3(-1.35 * u, 0.45 * u, -0.8 * u)
		var r_b := Vector3(-1.15 * u, -0.55 * u, 0.9 * u)
		_set_custom_shells_pose(u < 0.90, p_a, p_b, r_a, r_b)
	elif t < 1.10:
		# Stage 3 (0.55s - 1.10s): Slide 2 fresh shells cleanly into twin chambers sequentially.
		var u := clampf((t - 0.55) / 0.55, 0.0, 1.0)
		var rock := sin(u * TAU) * 0.012
		target_pos = Vector3(-0.055, -0.045 + rock, 0.065)
		target_rot = Vector3(deg_to_rad(-15.0 + rock * 140.0), deg_to_rad(22.0), deg_to_rad(26.0))
		barrel_pitch_deg = -38.0
		lever_yaw_deg = 24.0

		var k_a := _smoothstep01((t - 0.55) / 0.26)
		var k_b := _smoothstep01((t - 0.80) / 0.28)
		var start_a := _custom_shell_a_rest + Vector3(-0.02, 0.06, 0.16)
		var start_b := _custom_shell_b_rest + Vector3(0.02, 0.06, 0.16)
		var p_a := start_a.lerp(_custom_shell_a_rest, k_a)
		var p_b := start_b.lerp(_custom_shell_b_rest, k_b)
		var r_a := Vector3(lerpf(-0.35, 0.0, k_a), 0.0, lerpf(0.22, 0.0, k_a))
		var r_b := Vector3(lerpf(-0.35, 0.0, k_b), 0.0, lerpf(-0.22, 0.0, k_b))
		_set_custom_shells_pose(true, p_a, p_b, r_a, r_b)
		if _custom_shell_b != null:
			_custom_shell_b.visible = t >= 0.78
	else:
		# Stage 4 (1.10s - 1.40s): Snap barrel sharply shut & return gun to firing pose.
		var u := clampf((t - 1.10) / 0.30, 0.0, 1.0)
		var snap := _smoothstep01(minf(1.0, (t - 1.10) / 0.18))
		var settle := _smoothstep01(u)
		target_pos = Vector3(-0.055 * (1.0 - settle), -0.045 * (1.0 - settle), 0.065 * (1.0 - settle))
		target_rot = Vector3(deg_to_rad(-15.0 * (1.0 - settle)), deg_to_rad(22.0 * (1.0 - settle)), deg_to_rad(26.0 * (1.0 - settle)))
		barrel_pitch_deg = -38.0 * (1.0 - snap)
		lever_yaw_deg = 24.0 * (1.0 - snap)
		_set_custom_shells_pose(snap < 0.70, _custom_shell_a_rest, _custom_shell_b_rest, Vector3.ZERO, Vector3.ZERO)

	custom_model_anchor.position = target_pos
	custom_model_anchor.rotation = target_rot
	if _custom_barrel_pivot != null:
		_custom_barrel_pivot.rotation.x = deg_to_rad(barrel_pitch_deg)
	if _custom_release_pivot != null:
		_custom_release_pivot.rotation.y = deg_to_rad(lever_yaw_deg)


func _set_custom_shells_pose(vis: bool, pos_a: Vector3, pos_b: Vector3, rot_a: Vector3, rot_b: Vector3) -> void:
	if _custom_shell_a != null:
		_custom_shell_a.visible = vis
		_custom_shell_a.position = pos_a
		_custom_shell_a.rotation = rot_a
	if _custom_shell_b != null:
		_custom_shell_b.visible = vis
		_custom_shell_b.position = pos_b
		_custom_shell_b.rotation = rot_b


func _enter_reload_stage(stage: ReloadStage) -> void:
	_reload_stage = stage
	match stage:
		ReloadStage.OPENING:
			_play_mech(_sfx_open)
			reload_stage_changed.emit(stage, "OPENING")
		ReloadStage.EJECTING:
			_play_mech(_sfx_eject)
			reload_stage_changed.emit(stage, "EJECTING")
		ReloadStage.INSERTING:
			_play_mech(_sfx_insert)
			reload_stage_changed.emit(stage, "LOADING")
		ReloadStage.CLOSING:
			_play_mech(_sfx_close)
			if _camera_recoil_shake:
				_cam_kick_pitch_vel -= deg_to_rad(1.1) * 8.0
			_gun_kick_pitch_vel += deg_to_rad(2.0) * 8.0
			reload_stage_changed.emit(stage, "CLOSING")


func _on_reload_animation_finished(anim_name: StringName) -> void:
	var expected := _custom_reload_anim_name if (_has_custom_shotgun and _custom_reload_anim_name != &"") else &"reload"
	if anim_name != expected:
		return
	_finish_reload()


func _finish_reload() -> void:
	_reload_stage = ReloadStage.NONE
	_shells_remaining = max_shells
	shell_top.visible = true
	shell_bottom.visible = true
	_reset_custom_reload_poses()
	ammo_changed.emit(_shells_remaining)
	reload_stage_changed.emit(ReloadStage.NONE, "")
	if _ads_enabled:
		ads_changed.emit(true)


func _reset_custom_reload_poses() -> void:
	if custom_model_anchor != null:
		custom_model_anchor.position = Vector3.ZERO
		custom_model_anchor.rotation = Vector3.ZERO
	if _custom_barrel_pivot != null:
		_custom_barrel_pivot.rotation = Vector3.ZERO
	if _custom_release_pivot != null:
		_custom_release_pivot.rotation = Vector3.ZERO
	_set_custom_shells_pose(false, _custom_shell_a_rest, _custom_shell_b_rest, Vector3.ZERO, Vector3.ZERO)


## Fires one shotgun shell with a difficulty-scaled cone raycast, recoil, flash, smoke, and haptics.
func request_fire() -> bool:
	if not _controls_enabled:
		return false
	if _reload_stage != ReloadStage.NONE or _fire_timer > 0.0:
		return false

	if _shells_remaining <= 0:
		_play_mech(_sfx_dry)
		request_reload()
		return false

	_shells_remaining -= 1
	_fire_timer = fire_cooldown
	ammo_changed.emit(_shells_remaining)

	muzzle_flash.visible = true
	muzzle_flash.rotation.z = randf_range(0.0, TAU)
	muzzle_light.light_energy = 5.6
	_flash_timer = 0.07
	muzzle_smoke.restart()
	muzzle_smoke.emitting = true
	barrel_wisps.emitting = true
	_wisp_timer = 1.35
	_audio_shot.pitch_scale = randf_range(0.95, 1.05)
	_audio_shot.play()
	if _vibration_enabled and (OS.has_feature("mobile") or OS.get_name() in ["Android", "iOS"]):
		Input.vibrate_handheld(45)

	var ads_recoil_scale := 0.72 if is_ads_effective() else 1.0
	_gun_kick_z_vel += kick_z_impulse * 12.0 * ads_recoil_scale
	_gun_kick_pitch_vel += deg_to_rad(kick_pitch_deg) * 11.0 * ads_recoil_scale
	_gun_kick_roll_vel += deg_to_rad(kick_roll_deg) * (1.0 if randf() > 0.5 else -1.0) * 9.5
	if _camera_recoil_shake:
		_cam_kick_pitch_vel += deg_to_rad(cam_kick_pitch_deg) * 10.5 * ads_recoil_scale

	var kills := _fire_pellet_cone_raycast()
	shot_fired.emit(_shells_remaining, kills)

	if _shells_remaining <= 0:
		_auto_reload_timer = auto_reload_delay

	return true


func _fire_pellet_cone_raycast() -> int:
	var world_3d := get_world_3d()
	if world_3d == null:
		return 0
	var space_state := world_3d.direct_space_state
	if space_state == null:
		return 0

	var cam_xf := camera.global_transform
	var origin := cam_xf.origin
	var forward := -cam_xf.basis.z
	var right := cam_xf.basis.x
	var up := cam_xf.basis.y

	var spread_rad := deg_to_rad(ads_spread_deg if is_ads_effective() else hip_spread_deg)
	var downed_ducks := 0
	var ring_count := maxi(1, pellet_count - 1)

	for i in range(pellet_count):
		var offset_x := 0.0
		var offset_y := 0.0
		if i > 0 and spread_rad > 0.0001:
			var angle := (float(i - 1) / float(ring_count)) * TAU + randf_range(-0.22, 0.22)
			# Spread pellets smoothly up to the crosshair circle perimeter.
			var radial_frac := randf_range(0.45, 0.98)
			var radius := radial_frac * tan(spread_rad)
			offset_x = cos(angle) * radius
			offset_y = sin(angle) * radius

		var dir := (forward + right * offset_x + up * offset_y).normalized()
		_pellet_ray_query.from = origin
		_pellet_ray_query.to = origin + dir * max_shot_range

		var result := space_state.intersect_ray(_pellet_ray_query)
		if result.is_empty():
			continue

		var collider: Object = result.get("collider")
		if collider is Area3D and collider.has_meta("duck"):
			var duck := collider.get_meta("duck") as DuckController
			if duck != null and duck.register_hit(result.get("position", duck.global_position), origin):
				downed_ducks += 1
		elif collider is Node and (collider as Node).is_in_group("water"):
			water_pellet_hit.emit(result.get("position", Vector3.ZERO))

	return downed_ducks


## Starts the 4-stage 1.4s break-action reload when chambers are not full.
func request_reload() -> bool:
	if not _controls_enabled:
		return false
	if _reload_stage != ReloadStage.NONE:
		return false
	if _shells_remaining >= max_shells:
		return false

	_auto_reload_timer = -1.0
	_second_insert_sfx_played = false
	_enter_reload_stage(ReloadStage.OPENING)
	if _has_custom_shotgun:
		if _custom_reload_anim_name != &"" and anim_player != null:
			_procedural_reload_timer = -1.0
			anim_player.play(_custom_reload_anim_name)
		else:
			_procedural_reload_timer = 0.0
	else:
		_procedural_reload_timer = -1.0
		anim_player.play(&"reload")
	if _ads_enabled:
		ads_changed.emit(false)
	return true


func toggle_ads() -> void:
	if not _controls_enabled:
		return
	set_ads(not _ads_enabled)


func set_ads(enabled: bool) -> void:
	if _ads_enabled == enabled:
		return
	_ads_enabled = enabled
	ads_changed.emit(is_ads_effective())


## Recenters yaw/pitch toward the forward hunting horizon and clears residual gyro smoothing.
func recenter_gyro() -> void:
	_yaw_rad = 0.0
	_pitch_rad = deg_to_rad(default_pitch_deg)
	_smoothed_gyro = Vector2.ZERO
	_apply_aim_transforms()


func is_ads_effective() -> bool:
	return _ads_enabled and _reload_stage == ReloadStage.NONE


func is_reloading() -> bool:
	return _reload_stage != ReloadStage.NONE


func get_shells_remaining() -> int:
	return _shells_remaining


func get_ads_blend() -> float:
	return _ads_blend


func _play_mech(stream: AudioStreamWAV) -> void:
	if _mech_audio_pool.is_empty() or stream == null:
		return
	var p := _mech_audio_pool[_mech_pool_idx]
	_mech_pool_idx = (_mech_pool_idx + 1) % _mech_audio_pool.size()
	p.stream = stream
	p.pitch_scale = randf_range(0.96, 1.04)
	p.play()


## Automatically swaps placeholder meshes if `res://assets/models/shotgun.glb` is present.
func _try_swap_custom_shotgun_glb(custom_path: String = "res://assets/models/shotgun.glb") -> void:
	if custom_model_anchor == null:
		return
	var custom_root := AssetLoaderUtil.instantiate_glb(custom_path)
	if custom_root == null:
		return

	for old_child in custom_model_anchor.get_children():
		old_child.queue_free()

	var norm_pivot := Node3D.new()
	norm_pivot.name = "NormalizedShotgun"
	custom_model_anchor.add_child(norm_pivot)
	norm_pivot.add_child(custom_root)

	# Hide procedural gun and hand meshes while preserving BarrelPivot/MuzzlePoint for VFX.
	for hide_name in ["StockAndReceiver", "LeftHandRig"]:
		var n := shotgun_root.get_node_or_null(hide_name)
		if n != null:
			n.visible = false
	for b_child in barrel_pivot.get_children():
		if b_child.name != "MuzzlePoint":
			b_child.visible = false

	# Inspect AABB and part centers to orient muzzle forward (-Z) and normalize length to ~0.85m.
	var box := AssetLoaderUtil.compute_local_aabb(custom_root)
	if box.size.length_squared() > 0.0001:
		var yaw_fix := _detect_shotgun_yaw_to_neg_z(custom_root, box)
		norm_pivot.rotation.y = yaw_fix

		var rot_basis := Basis(Vector3.UP, yaw_fix)
		var rot_box := _rotate_aabb(box, rot_basis)
		var max_len := maxf(0.05, maxf(rot_box.size.x, maxf(rot_box.size.y, rot_box.size.z)))
		var scale_factor := 0.85 / max_len
		norm_pivot.scale = Vector3.ONE * scale_factor

		# Center horizontally, place front bead cleanly below center dot in ADS without occluding HUD.
		var offset_x := -rot_box.get_center().x * scale_factor
		var offset_y := 0.052 - (rot_box.end.y * scale_factor)
		var offset_z := -0.58 - (rot_box.position.z * scale_factor)
		norm_pivot.position = Vector3(offset_x, offset_y, offset_z)

		# Position MuzzlePoint at real barrel tip so flash and smoke wisps align accurately.
		barrel_pivot.position = Vector3.ZERO
		barrel_pivot.rotation = Vector3.ZERO
		muzzle_point.position = Vector3(0.0, 0.036, -0.58)

		# Dynamically bind separate barrel/forearm/chambers into CustomBarrelPivot at the breech hinge pin.
		_setup_custom_shotgun_break_rig(custom_root, norm_pivot, rot_basis, scale_factor)

	var custom_muzzle := custom_root.find_child("MuzzlePoint", true, false) as Marker3D
	if custom_muzzle != null:
		muzzle_point.position = shotgun_root.to_local(custom_muzzle.global_position)

	_has_custom_shotgun = true
	_custom_reload_anim_name = &""
	var anim_info := AssetLoaderUtil.find_animation(custom_root, PackedStringArray(["reload"]), false)
	if not anim_info.is_empty():
		var custom_ap := anim_info["player"] as AnimationPlayer
		if custom_ap != null:
			if anim_player != null and anim_player.animation_finished.is_connected(_on_reload_animation_finished):
				anim_player.animation_finished.disconnect(_on_reload_animation_finished)
			anim_player = custom_ap
			_custom_reload_anim_name = anim_info["name"]
			if not anim_player.animation_finished.is_connected(_on_reload_animation_finished):
				anim_player.animation_finished.connect(_on_reload_animation_finished)


func _setup_custom_shotgun_break_rig(custom_root: Node3D, norm_pivot: Node3D, rot_basis: Basis, scale_factor: float) -> void:
	_custom_barrel_pivot = null
	_custom_release_pivot = null
	_custom_chamber_anchor = null
	_custom_shell_a = null
	_custom_shell_b = null

	# Collect top-most movable barrel/forearm/chambers parts and release lever.
	var barrel_parts: Array[Node3D] = []
	_collect_top_matching_nodes(custom_root, PackedStringArray(["barrel", "forearm", "forend", "chamber", "rib", "sight"]), barrel_parts)
	var release_node := _find_first_by_keywords(custom_root, PackedStringArray(["release", "toplever", "lever"])) as Node3D

	var hinge_y := 0.025
	var hinge_z := -0.145
	var breech_center_y := 0.044
	var breech_back_z := -0.095
	var side_by_side := false

	var chambers_node := _find_first_by_keywords(custom_root, PackedStringArray(["chamber"])) as Node3D
	var ref_node := chambers_node if chambers_node != null else (barrel_parts[0] if not barrel_parts.is_empty() else null)
	if ref_node != null:
		var ref_root_box := AssetLoaderUtil.compute_descendant_aabb_in_ancestor(custom_root, ref_node)
		var ref_rot_box := _rotate_aabb(ref_root_box, rot_basis)
		var ref_min := ref_rot_box.position * scale_factor + norm_pivot.position
		var ref_max := ref_rot_box.end * scale_factor + norm_pivot.position
		breech_center_y = (ref_min.y + ref_max.y) * 0.5
		breech_back_z = ref_max.z
		hinge_z = breech_back_z - 0.048
		hinge_y = ref_min.y - 0.012
		side_by_side = (ref_max.x - ref_min.x) > (ref_max.y - ref_min.y) * 1.15

	_custom_barrel_pivot = Node3D.new()
	_custom_barrel_pivot.name = "CustomBarrelPivot"
	_custom_barrel_pivot.position = Vector3(0.0, hinge_y, hinge_z)
	custom_model_anchor.add_child(_custom_barrel_pivot)

	if is_inside_tree() and not barrel_parts.is_empty():
		for bp in barrel_parts:
			bp.reparent(_custom_barrel_pivot, true)

	if release_node != null and is_inside_tree():
		var rel_box := _rotate_aabb(AssetLoaderUtil.compute_descendant_aabb_in_ancestor(custom_root, release_node), rot_basis)
		var rel_center := rel_box.get_center() * scale_factor + norm_pivot.position
		_custom_release_pivot = Node3D.new()
		_custom_release_pivot.name = "CustomReleasePivot"
		_custom_release_pivot.position = rel_center
		custom_model_anchor.add_child(_custom_release_pivot)
		release_node.reparent(_custom_release_pivot, true)

	# Build visible red-and-brass 3D shells attached inside CustomBarrelPivot right at the breech face.
	_custom_chamber_anchor = Node3D.new()
	_custom_chamber_anchor.name = "CustomChamberAnchor"
	var shell_parent: Node3D = _custom_barrel_pivot if (_custom_barrel_pivot != null and not barrel_parts.is_empty()) else custom_model_anchor
	shell_parent.add_child(_custom_chamber_anchor)
	_custom_chamber_anchor.scale = Vector3.ONE * 0.84
	if shell_parent == _custom_barrel_pivot:
		_custom_chamber_anchor.position = Vector3(0.0, breech_center_y - hinge_y, (breech_back_z - hinge_z) + 0.032)
	else:
		_custom_chamber_anchor.position = Vector3(0.0, breech_center_y, breech_back_z + 0.032)

	_custom_shell_a_rest = Vector3(-0.013, 0.0, 0.0) if side_by_side else Vector3(0.0, 0.015, 0.0)
	_custom_shell_b_rest = Vector3(0.013, 0.0, 0.0) if side_by_side else Vector3(0.0, -0.015, 0.0)

	if shell_top != null:
		_custom_shell_a = shell_top.duplicate() as Node3D
		_custom_shell_a.name = "CustomShellA"
		_custom_chamber_anchor.add_child(_custom_shell_a)
	if shell_bottom != null:
		_custom_shell_b = shell_bottom.duplicate() as Node3D
		_custom_shell_b.name = "CustomShellB"
		_custom_chamber_anchor.add_child(_custom_shell_b)
	_set_custom_shells_pose(false, _custom_shell_a_rest, _custom_shell_b_rest, Vector3.ZERO, Vector3.ZERO)


func _collect_top_matching_nodes(node: Node, keywords: PackedStringArray, out: Array[Node3D]) -> void:
	for child in node.get_children():
		var cname := child.name.to_lower()
		var matched := false
		for kw in keywords:
			if cname.contains(kw):
				matched = true
				break
		if matched and child is Node3D:
			out.append(child as Node3D)
		else:
			_collect_top_matching_nodes(child, keywords, out)


func _detect_shotgun_yaw_to_neg_z(root_node: Node3D, box: AABB) -> float:
	var along_x := box.size.x >= box.size.z
	var barrel_node := _find_first_by_keywords(root_node, PackedStringArray(["barrel", "muzzle"]))
	var stock_node := _find_first_by_keywords(root_node, PackedStringArray(["stock", "butt"]))
	if barrel_node != null and stock_node != null:
		var b_center := AssetLoaderUtil.compute_descendant_aabb_in_ancestor(root_node, barrel_node).get_center()
		var s_center := AssetLoaderUtil.compute_descendant_aabb_in_ancestor(root_node, stock_node).get_center()
		if along_x:
			return PI * 0.5 if b_center.x >= s_center.x else -PI * 0.5
		else:
			return PI if b_center.z > s_center.z else 0.0
	return PI * 0.5 if along_x else 0.0


func _find_first_by_keywords(root_node: Node, keywords: PackedStringArray) -> Node:
	for kw in keywords:
		for node in root_node.find_children("*", "Node", true, false):
			if node.name.to_lower().contains(kw):
				return node
	return null


func _rotate_aabb(box: AABB, basis: Basis) -> AABB:
	var corners := [
		box.position,
		box.position + Vector3(box.size.x, 0.0, 0.0),
		box.position + Vector3(0.0, box.size.y, 0.0),
		box.position + Vector3(0.0, 0.0, box.size.z),
		box.position + Vector3(box.size.x, box.size.y, 0.0),
		box.position + Vector3(box.size.x, 0.0, box.size.z),
		box.position + Vector3(0.0, box.size.y, box.size.z),
		box.position + box.size,
	]
	var out := AABB(basis * corners[0], Vector3.ZERO)
	for i in range(1, corners.size()):
		out = out.expand(basis * corners[i])
	return out
