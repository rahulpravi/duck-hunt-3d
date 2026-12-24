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
@export var hip_gun_pos: Vector3 = Vector3(0.18, -0.17, -0.34)
@export var ads_gun_pos: Vector3 = Vector3(0.0, -0.086, -0.27)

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
@onready var barrel_pivot: Node3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot
@onready var muzzle_point: Marker3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot/MuzzlePoint
@onready var muzzle_flash: Node3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot/MuzzlePoint/MuzzleFlash
@onready var muzzle_light: OmniLight3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot/MuzzlePoint/MuzzleFlash/FlashLight
@onready var muzzle_smoke: CPUParticles3D = $YawPivot/PitchPivot/ShotgunPivot/ShotgunRoot/BarrelPivot/MuzzlePoint/MuzzleSmoke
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
var _idle_sway_time: float = 0.0
var _is_desktop: bool = false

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
var _audio_mech: AudioStreamPlayer
var _sfx_blast: AudioStreamWAV
var _sfx_open: AudioStreamWAV
var _sfx_eject: AudioStreamWAV
var _sfx_insert: AudioStreamWAV
var _sfx_close: AudioStreamWAV
var _sfx_dry: AudioStreamWAV


func _ready() -> void:
	_pitch_rad = deg_to_rad(default_pitch_deg)
	_apply_aim_transforms()

	camera.fov = hip_fov
	shotgun_pivot.position = hip_gun_pos
	muzzle_flash.visible = false
	muzzle_light.light_energy = 0.0

	_setup_audio()
	anim_player.animation_finished.connect(_on_reload_animation_finished)

	_is_desktop = not DisplayServer.is_touchscreen_available() and OS.get_name() in ["Windows", "macOS", "Linux"]
	var cfg := _get_game_config()
	if cfg != null:
		cfg.settings_changed.connect(sync_from_config)
		cfg.difficulty_changed.connect(func(_mode: int) -> void: sync_from_config())
		sync_from_config()

	set_controls_enabled(false)
	ammo_changed.emit(_shells_remaining)
	ads_changed.emit(_ads_enabled)


func _get_game_config() -> GameConfigManager:
	return get_node_or_null("/root/GameConfig") as GameConfigManager


## Syncs gyro sensitivity, invert toggles, and difficulty cone spread from GameConfig.
func sync_from_config() -> void:
	var cfg := _get_game_config()
	if cfg == null:
		return
	gyro_sensitivity = cfg.gyro_sensitivity
	invert_gyro_x = cfg.invert_gyro_x
	invert_gyro_y = cfg.invert_gyro_y

	var diff_cfg: Dictionary = cfg.get_difficulty_config()
	pellet_count = int(diff_cfg["pellet_count"])
	hip_spread_deg = float(diff_cfg["hip_spread_deg"])
	ads_spread_deg = float(diff_cfg["ads_spread_deg"])


## Enables or disables player aiming/firing controls (disabled on Home Screen & Pause).
func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	_smoothed_gyro = Vector2.ZERO
	if _is_desktop and DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if enabled else Input.MOUSE_MODE_VISIBLE)


## Resets weapon state, ammo, ADS, recoil springs, and aim for a fresh hunt.
func reset_for_hunt() -> void:
	_auto_reload_timer = -1.0
	_fire_timer = 0.0
	_reload_stage = ReloadStage.NONE
	if anim_player.is_playing():
		anim_player.stop()
	anim_player.play(&"RESET")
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
	_sfx_open = ProceduralSoundBank.create_mechanical_click(420.0, 28.0, 0.11, 0.42)
	_sfx_eject = ProceduralSoundBank.create_mechanical_click(760.0, 34.0, 0.09, 0.35)
	_sfx_insert = ProceduralSoundBank.create_mechanical_click(580.0, 38.0, 0.08, 0.38)
	_sfx_close = ProceduralSoundBank.create_mechanical_click(260.0, 24.0, 0.14, 0.55)
	_sfx_dry = ProceduralSoundBank.create_mechanical_click(1100.0, 55.0, 0.05, 0.28)

	_audio_shot = AudioStreamPlayer.new()
	_audio_shot.stream = _sfx_blast
	_audio_shot.volume_db = -3.0
	add_child(_audio_shot)

	_audio_mech = AudioStreamPlayer.new()
	_audio_mech.volume_db = -5.0
	add_child(_audio_mech)


func _unhandled_input(event: InputEvent) -> void:
	if not _controls_enabled:
		return

	if event.is_action_pressed("ui_cancel"):
		pause_requested.emit()
		return

	if _is_desktop:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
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

	if _controls_enabled:
		_update_gyroscope(dt)

	_update_ads(dt)
	_update_recoil_springs(dt)
	_update_muzzle_flash(dt)
	_update_reload_state_machine(dt)
	_apply_aim_transforms()


func _update_gyroscope(delta: float) -> void:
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
		# Tilting phone up raises pitch (+), turning phone right lowers yaw (-).
		pitch_rate = -raw_gyro.x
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
			var t := _flash_timer / 0.065
			muzzle_light.light_energy = 4.5 * t
			muzzle_flash.scale = Vector3.ONE * (0.8 + 0.5 * t)


func _update_reload_state_machine(delta: float) -> void:
	if _auto_reload_timer > 0.0:
		_auto_reload_timer -= delta
		if _auto_reload_timer <= 0.0:
			_auto_reload_timer = -1.0
			request_reload()

	if _reload_stage == ReloadStage.NONE:
		return

	var t := anim_player.current_animation_position if anim_player.is_playing() else 1.4
	var next_stage := ReloadStage.CLOSING
	if t < 0.30:
		next_stage = ReloadStage.OPENING
	elif t < 0.50:
		next_stage = ReloadStage.EJECTING
	elif t < 1.10:
		next_stage = ReloadStage.INSERTING
	else:
		next_stage = ReloadStage.CLOSING

	if next_stage != _reload_stage:
		_enter_reload_stage(next_stage)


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
			reload_stage_changed.emit(stage, "CLOSING")


func _on_reload_animation_finished(anim_name: StringName) -> void:
	if anim_name != &"reload":
		return
	_reload_stage = ReloadStage.NONE
	_shells_remaining = max_shells
	shell_top.visible = true
	shell_bottom.visible = true
	ammo_changed.emit(_shells_remaining)
	reload_stage_changed.emit(ReloadStage.NONE, "")
	if _ads_enabled:
		ads_changed.emit(true)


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
	muzzle_light.light_energy = 4.5
	_flash_timer = 0.065
	muzzle_smoke.restart()
	muzzle_smoke.emitting = true
	_audio_shot.pitch_scale = randf_range(0.95, 1.05)
	_audio_shot.play()
	if OS.has_feature("mobile") or OS.get_name() in ["Android", "iOS"]:
		Input.vibrate_handheld(45)

	var ads_recoil_scale := 0.72 if is_ads_effective() else 1.0
	_gun_kick_z_vel += kick_z_impulse * 12.0 * ads_recoil_scale
	_gun_kick_pitch_vel += deg_to_rad(kick_pitch_deg) * 11.0 * ads_recoil_scale
	_gun_kick_roll_vel += deg_to_rad(kick_roll_deg) * (1.0 if randf() > 0.5 else -1.0) * 9.5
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
		var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * max_shot_range, 3)
		query.collide_with_areas = true
		query.collide_with_bodies = true

		var result := space_state.intersect_ray(query)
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
	_enter_reload_stage(ReloadStage.OPENING)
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
	if _audio_mech == null or stream == null:
		return
	_audio_mech.stream = stream
	_audio_mech.pitch_scale = randf_range(0.96, 1.04)
	_audio_mech.play()
