extends Node3D
class_name DuckSpawner

const DUCK_SCENE: PackedScene = preload("res://scenes/Duck.tscn")

enum GameState {
	HOME,
	PLAYING,
	PAUSED,
	GAME_OVER,
}

@export_group("Scene References")
@export var player_path: NodePath = NodePath("../BoatRoot/PlayerRig")
@export var hud_path: NodePath = NodePath("../HUD")
@export var world_env_path: NodePath = NodePath("../WorldEnvironment")
@export var sun_light_path: NodePath = NodePath("../SunLight")
@export var water_mesh_path: NodePath = NodePath("../LakeWater/WaterMesh")
@export var boat_root_path: NodePath = NodePath("../BoatRoot")
@export var env_props_path: NodePath = NodePath("../EnvironmentProps")

@export_group("Atmosphere & HDRI")
@export_range(-360.0, 360.0, 0.1) var hdri_yaw_degrees: float = 192.6:
	set(value):
		hdri_yaw_degrees = wrapf(value, -360.0, 360.0) if absf(value) > 360.0 else value
		if is_node_ready():
			_apply_hdri_rotation()

@export_group("Round & Wave Tuning")
@export var ducks_per_round: int = 10
@export var inter_wave_delay: float = 1.4
@export var inter_round_delay: float = 2.6
@export var atmosphere_blend_speed: float = 0.85
@export var multi_kill_window_sec: float = 0.65

@onready var player: PlayerController = get_node(player_path) as PlayerController
@onready var hud: GameHUD = get_node(hud_path) as GameHUD
@onready var world_env: WorldEnvironment = get_node(world_env_path) as WorldEnvironment
@onready var sun_light: DirectionalLight3D = get_node(sun_light_path) as DirectionalLight3D
@onready var water_mesh: MeshInstance3D = get_node(water_mesh_path) as MeshInstance3D
@onready var boat_root: Node3D = get_node(boat_root_path) as Node3D
@onready var env_props: Node3D = get_node_or_null(env_props_path) as Node3D

var _ducks_container: Node3D
var _splash_container: Node3D

var _game_state: GameState = GameState.HOME
var _current_round_idx: int = 0
var _round_ducks_spawned: int = 0
var _round_ducks_resolved: int = 0
var _round_hits: int = 0
var _round_quota: int = 6
var _round_start_score: int = 0
var _round_start_hits: int = 0
var _round_start_shots: int = 0
var _round_start_ducks_flown: int = 0
var _duck_statuses: Array[int] = []
var _active_ducks: Array[DuckController] = []
var _ambient_ducks: Array[DuckController] = []

var _score: int = 0
var _streak: int = 0
var _best_streak: int = 0
var _total_hits: int = 0
var _total_shots: int = 0
var _total_ducks_flown: int = 0

var _multi_kill_timer: float = 0.0
var _multi_kill_count: int = 0
var _pending_wave_timer: float = 0.0
var _pending_next_round_timer: float = -1.0
var _ambient_spawn_timer: float = 0.0
var _ambient_quack_timer: float = 3.2
var _boat_bob_time: float = 0.0
var _water_impact_age: float = 10.0
var _has_custom_hdri: bool = false
var _hdri_horizon_color: Color = Color(0.56, 0.40, 0.32)

const SFX_POOL_SIZE: int = 8
const SPLASH_POOL_SIZE: int = 6

var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_pool_idx: int = 0
var _audio_ambience: AudioStreamPlayer
var _sfx_hit: AudioStreamWAV
var _sfx_splash: AudioStreamWAV
var _sfx_quack: AudioStreamWAV
var _sfx_flap: AudioStreamWAV

var _splash_pool: Array[CPUParticles3D] = []
var _splash_pool_idx: int = 0
var _splash_shared_mesh: SphereMesh
var _prewarm_duck: DuckController = null

@onready var _game_config: GameConfigManager = get_node_or_null("/root/GameConfig") as GameConfigManager
@onready var _viewport_cache: Viewport = get_viewport()

# Crisp bright morning/dawn/dusk lighting & water palettes (Ravile daylight tuning).
var _round_configs: Array[Dictionary] = [
	{
		"name": "Dawn • Fajar",
		"subtitle": "Crisp Morning Horizon • Calm Pace",
		"sky_top": Color(0.14, 0.28, 0.52),
		"sky_mid": Color(0.42, 0.50, 0.64),
		"sky_horizon": Color(0.90, 0.64, 0.42),
		"ground_bottom": Color(0.12, 0.16, 0.22),
		"cloud_lit": Color(0.96, 0.80, 0.58),
		"cloud_shadow": Color(0.38, 0.42, 0.52),
		"cloud_coverage": 0.38,
		"fog_color": Color(0.42, 0.44, 0.44),
		"fog_density": 0.0020,
		"hdri_energy": 0.85,
		"mist_color": Color(0.84, 0.84, 0.84),
		"mist_opacity": 0.16,
		"sun_color": Color(1.0, 0.95, 0.86),
		"sun_energy": 1.85,
		"sun_rot_deg": Vector3(-22.0, 144.0, 0.0),
		"water_deep": Color(0.045, 0.062, 0.058),
		"water_shallow": Color(0.082, 0.105, 0.090),
		"water_sky": Color(0.52, 0.56, 0.58),
		"speed_range": Vector2(10.0, 12.6),
		"wave_size_max": 2,
		"score_mult": 1.0,
	},
	{
		"name": "Morning • Pagi",
		"subtitle": "Bright Sunlit Sky • Brisk Flight",
		"sky_top": Color(0.16, 0.44, 0.80),
		"sky_mid": Color(0.40, 0.64, 0.88),
		"sky_horizon": Color(0.68, 0.82, 0.92),
		"ground_bottom": Color(0.14, 0.22, 0.28),
		"cloud_lit": Color(0.95, 0.97, 1.0),
		"cloud_shadow": Color(0.55, 0.68, 0.80),
		"cloud_coverage": 0.42,
		"fog_color": Color(0.54, 0.62, 0.68),
		"fog_density": 0.0016,
		"hdri_energy": 0.95,
		"mist_color": Color(0.86, 0.92, 0.96),
		"mist_opacity": 0.12,
		"sun_color": Color(1.0, 0.97, 0.90),
		"sun_energy": 1.95,
		"sun_rot_deg": Vector3(-40.0, 146.0, 0.0),
		"water_deep": Color(0.042, 0.072, 0.078),
		"water_shallow": Color(0.078, 0.122, 0.118),
		"water_sky": Color(0.54, 0.64, 0.72),
		"speed_range": Vector2(12.5, 15.6),
		"wave_size_max": 2,
		"score_mult": 1.2,
	},
	{
		"name": "Dusk • Senja",
		"subtitle": "Warm Sunset Channel • Fast Crossing",
		"sky_top": Color(0.12, 0.10, 0.26),
		"sky_mid": Color(0.44, 0.26, 0.36),
		"sky_horizon": Color(0.88, 0.44, 0.24),
		"ground_bottom": Color(0.09, 0.08, 0.14),
		"cloud_lit": Color(0.96, 0.60, 0.36),
		"cloud_shadow": Color(0.28, 0.20, 0.34),
		"cloud_coverage": 0.40,
		"fog_color": Color(0.46, 0.36, 0.34),
		"fog_density": 0.0024,
		"hdri_energy": 0.78,
		"mist_color": Color(0.82, 0.64, 0.56),
		"mist_opacity": 0.18,
		"sun_color": Color(1.0, 0.78, 0.56),
		"sun_energy": 1.50,
		"sun_rot_deg": Vector3(-14.0, 208.0, 0.0),
		"water_deep": Color(0.036, 0.052, 0.064),
		"water_shallow": Color(0.072, 0.092, 0.098),
		"water_sky": Color(0.52, 0.42, 0.38),
		"speed_range": Vector2(14.5, 18.0),
		"wave_size_max": 3,
		"score_mult": 1.5,
	},
]

var _target_palette: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_ducks_container = Node3D.new()
	_ducks_container.name = "DucksContainer"
	_ducks_container.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_ducks_container)

	_splash_container = Node3D.new()
	_splash_container.name = "SplashContainer"
	_splash_container.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_splash_container)

	if boat_root != null:
		boat_root.process_mode = Node.PROCESS_MODE_PAUSABLE

	_try_load_custom_hdri()
	_try_swap_custom_environment_glbs()
	_setup_audio()
	_init_splash_pool()
	_connect_signals()
	_apply_palette_immediate(_round_configs[0])
	_apply_graphics_settings()

	if _game_config != null:
		_game_config.settings_changed.connect(_apply_graphics_settings)

	call_deferred("_begin_app_boot")


func _setup_audio() -> void:
	ProceduralSoundBank.prewarm_all()
	_sfx_hit = ProceduralSoundBank.create_hit_chime()
	_sfx_splash = ProceduralSoundBank.create_water_splash()
	_sfx_quack = ProceduralSoundBank.create_duck_quack()
	_sfx_flap = ProceduralSoundBank.create_wing_flap()

	for i in range(SFX_POOL_SIZE):
		var sfx_player := AudioStreamPlayer.new()
		sfx_player.bus = &"SFX"
		add_child(sfx_player)
		_sfx_pool.append(sfx_player)

	_audio_ambience = AudioStreamPlayer.new()
	_audio_ambience.stream = ProceduralSoundBank.create_lake_ambience()
	_audio_ambience.bus = &"Ambience"
	_audio_ambience.volume_db = -18.5
	add_child(_audio_ambience)
	_audio_ambience.play()


func _init_splash_pool() -> void:
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.92, 0.96, 0.99, 0.78)
	mat.roughness = 0.22

	_splash_shared_mesh = SphereMesh.new()
	_splash_shared_mesh.material = mat
	_splash_shared_mesh.radius = 0.09
	_splash_shared_mesh.height = 0.18
	_splash_shared_mesh.radial_segments = 6
	_splash_shared_mesh.rings = 4

	for i in range(SPLASH_POOL_SIZE):
		var splash := CPUParticles3D.new()
		splash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		splash.mesh = _splash_shared_mesh
		splash.amount = 18
		splash.lifetime = 0.78
		splash.one_shot = true
		splash.explosiveness = 0.95
		splash.direction = Vector3(0.0, 1.0, 0.0)
		splash.spread = 34.0
		splash.gravity = Vector3(0.0, -14.5, 0.0)
		splash.scale_amount_min = 0.65
		splash.scale_amount_max = 1.65
		splash.emitting = false
		_splash_container.add_child(splash)
		_splash_pool.append(splash)


func _play_pooled_sfx(stream: AudioStreamWAV, vol_db: float, pitch: float = 1.0) -> void:
	if stream == null or _sfx_pool.is_empty():
		return
	var chosen: AudioStreamPlayer = null
	for i in range(_sfx_pool.size()):
		var idx := (_sfx_pool_idx + i) % _sfx_pool.size()
		if not _sfx_pool[idx].playing:
			chosen = _sfx_pool[idx]
			_sfx_pool_idx = (idx + 1) % _sfx_pool.size()
			break
	if chosen == null:
		chosen = _sfx_pool[_sfx_pool_idx]
		_sfx_pool_idx = (_sfx_pool_idx + 1) % _sfx_pool.size()
	chosen.stream = stream
	chosen.volume_db = vol_db
	chosen.pitch_scale = pitch
	chosen.play()


func _exit_tree() -> void:
	OS.low_processor_usage_mode = false
	_free_prewarm_duck()
	if _audio_ambience != null:
		_audio_ambience.stop()
		_audio_ambience.stream = null
	for sfx_player in _sfx_pool:
		if sfx_player != null:
			sfx_player.stop()
			sfx_player.stream = null
	_splash_shared_mesh = null
	ProceduralSoundBank.clear_cache()
	DuckController.clear_shared_caches()


func _connect_signals() -> void:
	if player != null:
		player.shot_fired.connect(_on_player_shot_fired)
		player.ammo_changed.connect(func(shells: int) -> void:
			if hud != null:
				hud.set_ammo(shells)
		)
		player.ads_changed.connect(func(active: bool) -> void:
			if hud != null:
				hud.set_ads_state(active)
		)
		player.reload_stage_changed.connect(func(stage: int, stage_name: String) -> void:
			if hud != null:
				hud.set_reload_stage(stage, stage_name)
		)
		player.water_pellet_hit.connect(_on_water_pellet_hit)
		player.pause_requested.connect(pause_game)

	if hud != null:
		hud.fire_pressed.connect(func() -> void:
			if player != null and _game_state == GameState.PLAYING:
				player.request_fire()
		)
		hud.ads_toggled.connect(func() -> void:
			if player != null and _game_state == GameState.PLAYING:
				player.toggle_ads()
		)
		hud.reload_pressed.connect(func() -> void:
			if player != null and _game_state == GameState.PLAYING:
				player.request_reload()
		)
		hud.recenter_pressed.connect(func() -> void:
			if player != null and _game_state == GameState.PLAYING:
				player.recenter_gyro()
		)
		hud.touch_aim_dragged.connect(func(delta_px: Vector2) -> void:
			if player != null and _game_state == GameState.PLAYING:
				player.apply_touch_drag_delta(delta_px)
		)
		hud.pause_pressed.connect(pause_game)
		hud.play_pressed.connect(start_new_game)
		hud.play_again_pressed.connect(start_new_game)
		hud.retry_round_pressed.connect(retry_current_round)
		hud.next_round_pressed.connect(advance_to_next_round)
		hud.restart_round_pressed.connect(retry_current_round)
		hud.resume_pressed.connect(resume_game)
		hud.home_pressed.connect(enter_home)
		hud.exit_pressed.connect(func() -> void: get_tree().quit())
		hud.splash_finished.connect(enter_home)


func _begin_app_boot() -> void:
	OS.low_processor_usage_mode = false
	get_tree().paused = false
	_clear_all_ducks()
	_game_state = GameState.HOME
	_pending_next_round_timer = -1.0
	_target_palette = _round_configs[0]

	if player != null:
		player.set_controls_enabled(false)
		player.reset_for_hunt()
		player.prewarm_fx()

	# Pre-warm water splash + duck GLB/feathers shaders while opaque Splash covers the screen.
	_spawn_water_splash(Vector3(0.0, 0.0, -35.0), false)
	_prewarm_duck = DUCK_SCENE.instantiate() as DuckController
	if _prewarm_duck != null:
		_prewarm_duck.scale = Vector3.ONE * 0.001
		_ducks_container.add_child(_prewarm_duck)
		_prewarm_duck.global_position = Vector3(0.0, 2.0, -12.0)
		_prewarm_duck.prewarm_death_feathers()

	_spawn_ambient_flock(3)
	if hud != null:
		if not hud.is_splash_active():
			hud.start_splash_sequence()
	else:
		enter_home()


func _free_prewarm_duck() -> void:
	if is_instance_valid(_prewarm_duck):
		_prewarm_duck.queue_free()
	_prewarm_duck = null


## Enters the live animated 3D lake Home Screen with ambient ducks.
func enter_home() -> void:
	OS.low_processor_usage_mode = false
	_free_prewarm_duck()
	get_tree().paused = false
	_clear_all_ducks()
	_game_state = GameState.HOME
	_pending_next_round_timer = -1.0
	_target_palette = _round_configs[0]

	if player != null:
		player.set_controls_enabled(false)
		player.reset_for_hunt()

	if hud != null:
		hud.show_home_screen()

	_spawn_ambient_flock(3)


## Advances cleanly from Round Complete result screen to the next round.
func advance_to_next_round() -> void:
	if _current_round_idx + 1 >= _round_configs.size():
		return
	OS.low_processor_usage_mode = false
	_free_prewarm_duck()
	get_tree().paused = false
	_clear_all_ducks()
	_game_state = GameState.PLAYING
	_streak = 0
	_multi_kill_count = 0
	_multi_kill_timer = 0.0
	_pending_next_round_timer = -1.0

	if player != null:
		player.sync_from_config()
		player.reset_for_hunt()
		player.set_controls_enabled(true)

	if hud != null:
		hud.hide_summary()
		hud.show_gameplay_hud()
		hud.update_score(_score, _streak, _total_hits, _total_shots)

	_start_round(_current_round_idx + 1)


## Transitions from Home Screen or Summary into Round 1 gameplay.
func start_new_game() -> void:
	OS.low_processor_usage_mode = false
	_free_prewarm_duck()
	get_tree().paused = false
	_clear_all_ducks()
	_game_state = GameState.PLAYING

	_score = 0
	_streak = 0
	_best_streak = 0
	_total_hits = 0
	_total_shots = 0
	_total_ducks_flown = 0
	_multi_kill_count = 0
	_multi_kill_timer = 0.0
	_pending_next_round_timer = -1.0

	if player != null:
		player.sync_from_config()
		player.reset_for_hunt()
		player.set_controls_enabled(true)

	if hud != null:
		hud.show_gameplay_hud()
		hud.update_score(_score, _streak, _total_hits, _total_shots)

	_start_round(0)


## Retries the current failed round without resetting earlier completed rounds.
func retry_current_round() -> void:
	OS.low_processor_usage_mode = false
	get_tree().paused = false
	_clear_all_ducks()
	_game_state = GameState.PLAYING

	_score = _round_start_score
	_total_hits = _round_start_hits
	_total_shots = _round_start_shots
	_total_ducks_flown = _round_start_ducks_flown
	_streak = 0
	_multi_kill_count = 0
	_multi_kill_timer = 0.0
	_pending_next_round_timer = -1.0

	if player != null:
		player.sync_from_config()
		player.reset_for_hunt()
		player.set_controls_enabled(true)

	if hud != null:
		hud.show_gameplay_hud()
		hud.update_score(_score, _streak, _total_hits, _total_shots)

	_start_round(_current_round_idx)


func pause_game() -> void:
	if _game_state != GameState.PLAYING:
		return
	_game_state = GameState.PAUSED
	if player != null:
		player.set_controls_enabled(false)
	get_tree().paused = true
	OS.low_processor_usage_mode = true
	if hud != null:
		hud.show_pause_menu(_score)


func resume_game() -> void:
	if _game_state != GameState.PAUSED:
		return
	OS.low_processor_usage_mode = false
	get_tree().paused = false
	_game_state = GameState.PLAYING
	if hud != null:
		hud.hide_pause_and_settings()
	if player != null:
		player.sync_from_config()
		player.set_controls_enabled(true)


func get_game_state() -> GameState:
	return _game_state


func _clear_all_ducks() -> void:
	for duck in _active_ducks:
		if is_instance_valid(duck):
			duck.queue_free()
	_active_ducks.clear()

	for duck in _ambient_ducks:
		if is_instance_valid(duck):
			duck.queue_free()
	_ambient_ducks.clear()


func _start_round(round_idx: int) -> void:
	_current_round_idx = round_idx
	_round_ducks_spawned = 0
	_round_ducks_resolved = 0
	_round_hits = 0
	_round_start_score = _score
	_round_start_hits = _total_hits
	_round_start_shots = _total_shots
	_round_start_ducks_flown = _total_ducks_flown

	var diff_cfg: Dictionary = _game_config.get_difficulty_config() if _game_config != null else {}
	_round_quota = mini(ducks_per_round, int(diff_cfg.get("round_quota", 6)))

	_duck_statuses.clear()
	for i in range(ducks_per_round):
		_duck_statuses.append(0)

	var cfg: Dictionary = _round_configs[_current_round_idx]
	_target_palette = cfg

	if hud != null:
		hud.setup_round_tracker(_current_round_idx + 1, str(cfg["name"]), _duck_statuses, _round_hits, _round_quota)
		hud.show_round_banner(
			"ROUND %d  •  %s" % [_current_round_idx + 1, str(cfg["name"]).to_upper()],
			"Target: Hit %d / %d Ducks • %s" % [_round_quota, ducks_per_round, str(cfg["subtitle"])],
			2.3
		)

	_pending_wave_timer = 1.25


func _process(delta: float) -> void:
	if get_tree().paused:
		return

	var dt := minf(delta, 0.05)

	if hud != null and player != null:
		hud.set_ads_blend(player.get_ads_blend())

	_update_boat_bob(dt)
	_update_atmosphere_transition(dt)
	_update_water_impact_age(dt)

	if _game_state == GameState.HOME:
		if _ambient_ducks.size() < 3:
			_ambient_spawn_timer -= dt
			if _ambient_spawn_timer <= 0.0:
				_spawn_ambient_flock(1)
				_ambient_spawn_timer = 1.2
		_ambient_quack_timer -= dt
		if _ambient_quack_timer <= 0.0:
			_play_distant_quack(-16.0)
			_ambient_quack_timer = randf_range(4.0, 7.5)
		return

	if _game_state != GameState.PLAYING:
		return

	if _multi_kill_timer > 0.0:
		_multi_kill_timer -= dt
		if _multi_kill_timer <= 0.0:
			_multi_kill_count = 0

	if _pending_next_round_timer > 0.0:
		_pending_next_round_timer -= dt
		if _pending_next_round_timer <= 0.0:
			_pending_next_round_timer = -1.0
			_start_round(_current_round_idx + 1)
		return

	if _round_ducks_spawned < ducks_per_round and _active_ducks.is_empty():
		_pending_wave_timer -= dt
		if _pending_wave_timer <= 0.0:
			_spawn_next_wave()


func _update_boat_bob(delta: float) -> void:
	_boat_bob_time += delta
	if boat_root != null:
		boat_root.position.y = sin(_boat_bob_time * 1.35) * 0.028
		boat_root.rotation.z = sin(_boat_bob_time * 0.95) * deg_to_rad(0.65)
		boat_root.rotation.x = cos(_boat_bob_time * 1.15) * deg_to_rad(0.45)


func _update_water_impact_age(delta: float) -> void:
	if _water_impact_age < 2.6:
		_water_impact_age += delta
		if water_mesh != null and water_mesh.material_override is ShaderMaterial:
			(water_mesh.material_override as ShaderMaterial).set_shader_parameter(&"impact_age", _water_impact_age)


func _spawn_ambient_flock(count: int) -> void:
	for i in range(count):
		var duck := DUCK_SCENE.instantiate() as DuckController
		_ducks_container.add_child(duck)
		var dir_sign := 1.0 if randf() > 0.5 else -1.0
		var z_a := -randf_range(32.0, 52.0)
		var z_b := -randf_range(30.0, 50.0)
		var span := randf_range(38.0, 52.0)
		var start_pos := Vector3(-dir_sign * span, randf_range(5.0, 11.0), z_a)
		var control_pos := Vector3(randf_range(-10.0, 10.0), randf_range(8.5, 14.5), -randf_range(28.0, 44.0))
		var end_pos := Vector3(dir_sign * span, randf_range(6.0, 12.0), z_b)
		duck.setup_flight(start_pos, control_pos, end_pos, randf_range(8.5, 11.5), 1.0, true)
		duck.escaped.connect(_on_ambient_duck_finished)
		_ambient_ducks.append(duck)


func _on_ambient_duck_finished(duck: DuckController) -> void:
	_ambient_ducks.erase(duck)


func _spawn_next_wave() -> void:
	var cfg: Dictionary = _round_configs[_current_round_idx]
	var diff_cfg: Dictionary = _game_config.get_difficulty_config() if _game_config != null else {}
	var speed_mult := float(diff_cfg.get("speed_mult", 1.0))
	var diff_score_mult := float(diff_cfg.get("score_mult", 1.0))
	var dist_min := float(diff_cfg.get("distance_min", 24.0))
	var dist_max := float(diff_cfg.get("distance_max", 38.0))

	var remaining := ducks_per_round - _round_ducks_spawned
	var max_wave: int = int(cfg["wave_size_max"])
	var wave_count := mini(remaining, randi_range(1, max_wave))
	var speed_range: Vector2 = cfg["speed_range"]
	var score_mult: float = float(cfg["score_mult"]) * diff_score_mult

	for i in range(wave_count):
		var duck_index := _round_ducks_spawned
		_round_ducks_spawned += 1
		_total_ducks_flown += 1

		var duck := DUCK_SCENE.instantiate() as DuckController
		_ducks_container.add_child(duck)
		duck.set_meta("round_index", duck_index)

		var flight := _generate_curved_flight_path(i, wave_count, dist_min, dist_max)
		var spd := randf_range(speed_range.x, speed_range.y) * speed_mult
		duck.setup_flight(flight["start"], flight["control"], flight["end"], spd, score_mult, false)

		duck.killed.connect(_on_duck_killed)
		duck.escaped.connect(_on_duck_escaped)
		duck.splashed_water.connect(_spawn_water_splash.bind(true))
		_active_ducks.append(duck)

	_play_distant_quack(-6.5)
	_play_pooled_sfx(_sfx_flap, -14.0, randf_range(0.9, 1.15))

	_pending_wave_timer = inter_wave_delay


func _play_distant_quack(vol_db: float) -> void:
	_play_pooled_sfx(_sfx_quack, vol_db, randf_range(0.92, 1.12))


func _generate_curved_flight_path(slot_idx: int, wave_count: int, dist_min: float, dist_max: float) -> Dictionary:
	var dir_sign := 1.0 if ((slot_idx + randi() % 2) % 2 == 0) else -1.0
	var depth_start := -randf_range(dist_min, dist_max)
	var depth_end := -randf_range(dist_min, dist_max)
	var lateral_span := clampf(dist_max * 1.05, 24.0, 50.0) + randf_range(-3.0, 4.0)

	var y_start := randf_range(5.2, 8.2) + float(slot_idx) * 0.45
	var y_peak := randf_range(7.5, 11.2)
	var y_end := randf_range(5.5, 9.0)

	var start_pos := Vector3(-dir_sign * lateral_span, y_start, depth_start)
	var end_pos := Vector3(dir_sign * lateral_span, y_end, depth_end)
	var curve_z := -randf_range(dist_min * 0.9, dist_max) - float(slot_idx) * 1.5
	var curve_x := randf_range(-9.0, 9.0) + (float(slot_idx - wave_count / 2) * 3.0)
	var control_pos := Vector3(curve_x, y_peak, curve_z)

	return {
		"start": start_pos,
		"control": control_pos,
		"end": end_pos,
	}


func _on_player_shot_fired(_shells_remaining: int, pellets_hit_count: int) -> void:
	if _game_state != GameState.PLAYING:
		return
	_total_shots += 1
	if pellets_hit_count <= 0:
		_streak = 0

	if hud != null:
		hud.trigger_shot_feedback(pellets_hit_count)
		hud.update_score(_score, _streak, _total_hits, _total_shots)


func _on_duck_killed(duck: DuckController, base_points: int, distance_m: float, hit_world_pos: Vector3) -> void:
	_active_ducks.erase(duck)
	_round_ducks_resolved += 1
	_round_hits += 1
	_total_hits += 1
	_streak += 1
	_best_streak = maxi(_best_streak, _streak)

	if _multi_kill_timer > 0.0:
		_multi_kill_count += 1
	else:
		_multi_kill_count = 1
	_multi_kill_timer = multi_kill_window_sec

	var bonus_tag := ""
	var bonus_points := 0
	if _multi_kill_count == 2:
		bonus_points = 500
		bonus_tag = "DOUBLE KILL! +500"
	elif _multi_kill_count >= 3:
		bonus_points = 1000
		bonus_tag = "TRIPLE KILL! +1000"
	elif _streak >= 3:
		bonus_points = mini(_streak - 2, 5) * 150
		bonus_tag = "STREAK x%d (+%d)" % [_streak, bonus_points]

	var total_points := base_points + bonus_points
	_score += total_points

	if duck.has_meta("round_index"):
		var idx := int(duck.get_meta("round_index"))
		if idx >= 0 and idx < _duck_statuses.size():
			_duck_statuses[idx] = 1
		if hud != null:
			hud.update_duck_status(idx, 1)

	_play_pooled_sfx(_sfx_hit, -6.0, 1.0 + minf(float(_multi_kill_count - 1) * 0.14, 0.35))

	if hud != null:
		hud.update_round_quota(_round_hits, _round_quota)
		hud.update_score(_score, _streak, _total_hits, _total_shots)
		var cam := player.camera if player != null else null
		hud.spawn_score_popup(cam, hit_world_pos, total_points, distance_m, bonus_tag)

	_check_round_completion()


func _on_duck_escaped(duck: DuckController) -> void:
	_active_ducks.erase(duck)
	_round_ducks_resolved += 1
	_streak = 0

	if duck.has_meta("round_index"):
		var idx := int(duck.get_meta("round_index"))
		if idx >= 0 and idx < _duck_statuses.size():
			_duck_statuses[idx] = -1
		if hud != null:
			hud.update_duck_status(idx, -1)

	if hud != null:
		hud.update_score(_score, _streak, _total_hits, _total_shots)

	_check_round_completion()


func _compute_round_stars(hits: int, quota: int) -> int:
	if hits < quota:
		return 0
	if hits >= ducks_per_round - 1:
		return 3
	if hits >= mini(ducks_per_round - 2, quota + 2):
		return 2
	return 1


func _compute_hunt_stars(total_hits: int, min_total_quota: int) -> int:
	if total_hits < min_total_quota:
		return 0
	if total_hits >= 26:
		return 3
	if total_hits >= mini(25, min_total_quota + 4):
		return 2
	return 1


func _check_round_completion() -> void:
	if _round_ducks_resolved < ducks_per_round:
		return

	var round_shots := _total_shots - _round_start_shots
	var game_cfg := _game_config

	# Enforce round target quota before advancing.
	if _round_hits < _round_quota:
		_game_state = GameState.GAME_OVER
		if player != null:
			player.set_controls_enabled(false)
		if game_cfg != null and _score > 0:
			game_cfg.submit_score(_score)
		if hud != null:
			hud.show_round_failed(_current_round_idx + 1, _round_hits, _round_quota, _score, round_shots)
		return

	if _current_round_idx + 1 < _round_configs.size():
		_game_state = GameState.GAME_OVER
		if player != null:
			player.set_controls_enabled(false)
		var round_stars := _compute_round_stars(_round_hits, _round_quota)
		if game_cfg != null:
			game_cfg.submit_run_result(_score, round_stars)
		if hud != null:
			hud.show_round_complete(_current_round_idx + 1, _score, _round_hits, ducks_per_round, round_shots, round_stars)
	else:
		_game_state = GameState.GAME_OVER
		if player != null:
			player.set_controls_enabled(false)
		var hunt_stars := _compute_hunt_stars(_total_hits, _round_quota * _round_configs.size())
		var is_new_best := false
		var best := _score
		if game_cfg != null:
			is_new_best = game_cfg.submit_run_result(_score, hunt_stars)
			best = game_cfg.get_best_score()
		if hud != null:
			hud.show_game_summary(_score, best, is_new_best, _total_hits, _total_ducks_flown, _best_streak, _total_shots, hunt_stars)


func _on_water_pellet_hit(world_pos: Vector3) -> void:
	_spawn_water_splash(world_pos, false)


func _spawn_water_splash(world_pos: Vector3, play_sound: bool) -> void:
	if play_sound:
		_play_pooled_sfx(_sfx_splash, -6.5, randf_range(0.92, 1.08))

	_water_impact_age = 0.0
	if water_mesh != null and water_mesh.material_override is ShaderMaterial:
		var wmat := water_mesh.material_override as ShaderMaterial
		wmat.set_shader_parameter(&"impact_origin", world_pos)
		wmat.set_shader_parameter(&"impact_age", 0.0)

	if _splash_pool.is_empty():
		return
	var splash := _splash_pool[_splash_pool_idx]
	_splash_pool_idx = (_splash_pool_idx + 1) % _splash_pool.size()
	if splash == null:
		return

	var is_low := _game_config != null and _game_config.quality_preset == GameConfigManager.QualityPreset.LOW
	var target_amt := (10 if play_sound else 5) if is_low else (22 if play_sound else 9)
	if splash.amount != target_amt:
		splash.amount = target_amt
	splash.lifetime = 0.78 if play_sound else 0.55
	splash.initial_velocity_min = 3.6 if play_sound else 2.2
	splash.initial_velocity_max = 7.4 if play_sound else 4.0
	splash.global_position = Vector3(world_pos.x, 0.08, world_pos.z)
	splash.restart()
	splash.emitting = true


func _apply_palette_immediate(cfg: Dictionary) -> void:
	_target_palette = cfg
	var fog_col: Color = _hdri_horizon_color if _has_custom_hdri else cfg["fog_color"]
	var water_sky_col: Color = _hdri_horizon_color if _has_custom_hdri else cfg["water_sky"]

	if world_env != null and world_env.environment != null:
		var env := world_env.environment
		env.sky_custom_fov = 0.0
		env.fog_light_color = fog_col
		env.fog_density = float(cfg["fog_density"])
		env.fog_depth_begin = 85.0
		if _has_custom_hdri and env.sky != null and env.sky.sky_material is PanoramaSkyMaterial:
			(env.sky.sky_material as PanoramaSkyMaterial).energy_multiplier = float(cfg.get("hdri_energy", 1.15))
		elif not _has_custom_hdri and env.sky != null and env.sky.sky_material is ShaderMaterial:
			var smat := env.sky.sky_material as ShaderMaterial
			smat.set_shader_parameter(&"sky_top_color", cfg["sky_top"])
			smat.set_shader_parameter(&"sky_mid_color", cfg["sky_mid"])
			smat.set_shader_parameter(&"sky_horizon_color", cfg["sky_horizon"])
			smat.set_shader_parameter(&"ground_bottom_color", cfg["ground_bottom"])
			smat.set_shader_parameter(&"cloud_lit_color", cfg["cloud_lit"])
			smat.set_shader_parameter(&"cloud_shadow_color", cfg["cloud_shadow"])
			smat.set_shader_parameter(&"sun_disc_color", cfg["sun_color"])
			smat.set_shader_parameter(&"cloud_coverage", float(cfg["cloud_coverage"]))

	if sun_light != null:
		sun_light.light_color = cfg["sun_color"]
		sun_light.light_energy = float(cfg["sun_energy"])
		sun_light.rotation_degrees = cfg["sun_rot_deg"]

	if water_mesh != null and water_mesh.material_override is ShaderMaterial:
		var wmat := water_mesh.material_override as ShaderMaterial
		wmat.set_shader_parameter(&"deep_color", cfg["water_deep"])
		wmat.set_shader_parameter(&"shallow_color", cfg["water_shallow"])
		wmat.set_shader_parameter(&"sky_reflection_color", water_sky_col)
		wmat.set_shader_parameter(&"sun_glint_color", cfg["sun_color"])
		wmat.set_shader_parameter(&"fog_horizon_color", fog_col)
		if sun_light != null:
			wmat.set_shader_parameter(&"sun_direction", sun_light.global_transform.basis.z.normalized())


func _update_atmosphere_transition(delta: float) -> void:
	if _target_palette.is_empty():
		return
	var t := minf(1.0, delta * atmosphere_blend_speed)
	var target_fog_col: Color = _hdri_horizon_color if _has_custom_hdri else _target_palette["fog_color"]
	var target_fog_density: float = float(_target_palette["fog_density"])
	var target_water_sky: Color = _hdri_horizon_color if _has_custom_hdri else _target_palette["water_sky"]

	if world_env != null and world_env.environment != null:
		var env := world_env.environment
		env.fog_light_color = env.fog_light_color.lerp(target_fog_col, t)
		env.fog_density = lerpf(env.fog_density, target_fog_density, t)
		if _has_custom_hdri and env.sky != null and env.sky.sky_material is PanoramaSkyMaterial:
			var pmat := env.sky.sky_material as PanoramaSkyMaterial
			pmat.energy_multiplier = lerpf(pmat.energy_multiplier, float(_target_palette.get("hdri_energy", 1.15)), t)
		elif not _has_custom_hdri and env.sky != null and env.sky.sky_material is ShaderMaterial:
			var smat := env.sky.sky_material as ShaderMaterial
			var cur_top: Color = smat.get_shader_parameter(&"sky_top_color")
			var cur_mid: Color = smat.get_shader_parameter(&"sky_mid_color")
			var cur_hor: Color = smat.get_shader_parameter(&"sky_horizon_color")
			var cur_gnd: Color = smat.get_shader_parameter(&"ground_bottom_color")
			var cur_clit: Color = smat.get_shader_parameter(&"cloud_lit_color")
			var cur_csh: Color = smat.get_shader_parameter(&"cloud_shadow_color")
			var cur_sdisc: Color = smat.get_shader_parameter(&"sun_disc_color")
			var cur_ccov: float = float(smat.get_shader_parameter(&"cloud_coverage"))

			smat.set_shader_parameter(&"sky_top_color", cur_top.lerp(_target_palette["sky_top"], t))
			smat.set_shader_parameter(&"sky_mid_color", cur_mid.lerp(_target_palette["sky_mid"], t))
			smat.set_shader_parameter(&"sky_horizon_color", cur_hor.lerp(_target_palette["sky_horizon"], t))
			smat.set_shader_parameter(&"ground_bottom_color", cur_gnd.lerp(_target_palette["ground_bottom"], t))
			smat.set_shader_parameter(&"cloud_lit_color", cur_clit.lerp(_target_palette["cloud_lit"], t))
			smat.set_shader_parameter(&"cloud_shadow_color", cur_csh.lerp(_target_palette["cloud_shadow"], t))
			smat.set_shader_parameter(&"sun_disc_color", cur_sdisc.lerp(_target_palette["sun_color"], t))
			smat.set_shader_parameter(&"cloud_coverage", lerpf(cur_ccov, float(_target_palette["cloud_coverage"]), t))

	if sun_light != null:
		sun_light.light_color = sun_light.light_color.lerp(_target_palette["sun_color"], t)
		sun_light.light_energy = lerpf(sun_light.light_energy, float(_target_palette["sun_energy"]), t)
		sun_light.rotation_degrees = sun_light.rotation_degrees.lerp(_target_palette["sun_rot_deg"], t)

	if water_mesh != null and water_mesh.material_override is ShaderMaterial:
		var wmat := water_mesh.material_override as ShaderMaterial
		var cur_deep: Color = wmat.get_shader_parameter(&"deep_color")
		var cur_shallow: Color = wmat.get_shader_parameter(&"shallow_color")
		var cur_sky: Color = wmat.get_shader_parameter(&"sky_reflection_color")
		var cur_glint: Color = wmat.get_shader_parameter(&"sun_glint_color")
		var cur_fog: Color = wmat.get_shader_parameter(&"fog_horizon_color")
		wmat.set_shader_parameter(&"deep_color", cur_deep.lerp(_target_palette["water_deep"], t))
		wmat.set_shader_parameter(&"shallow_color", cur_shallow.lerp(_target_palette["water_shallow"], t))
		wmat.set_shader_parameter(&"sky_reflection_color", cur_sky.lerp(target_water_sky, t))
		wmat.set_shader_parameter(&"sun_glint_color", cur_glint.lerp(_target_palette["sun_color"], t))
		wmat.set_shader_parameter(&"fog_horizon_color", cur_fog.lerp(target_fog_col, t))
		if sun_light != null:
			wmat.set_shader_parameter(&"sun_direction", sun_light.global_transform.basis.z.normalized())


## Automatically loads `res://assets/hdri/dawn.hdr` into PanoramaSkyMaterial if present.
func _try_load_custom_hdri(hdri_path: String = "res://assets/hdri/dawn.hdr") -> void:
	if world_env == null or world_env.environment == null:
		return
	var hdr_tex := AssetLoaderUtil.load_hdr_texture(hdri_path)
	if hdr_tex == null:
		return

	var pano := PanoramaSkyMaterial.new()
	pano.panorama = hdr_tex
	pano.energy_multiplier = float(_round_configs[0].get("hdri_energy", 0.85))
	if world_env.environment.sky == null:
		world_env.environment.sky = Sky.new()
	world_env.environment.sky.sky_material = pano
	world_env.environment.sky_custom_fov = 0.0
	world_env.environment.ambient_light_sky_contribution = 0.78
	world_env.environment.fog_depth_begin = 85.0
	_hdri_horizon_color = _sample_hdri_horizon_color(hdr_tex)
	_has_custom_hdri = true
	_apply_hdri_rotation()


func _apply_hdri_rotation() -> void:
	if _has_custom_hdri and world_env != null and world_env.environment != null:
		world_env.environment.sky_rotation = Vector3(0.0, deg_to_rad(hdri_yaw_degrees), 0.0)


func _apply_graphics_settings() -> void:
	var cfg := _game_config
	if cfg == null:
		return

	if _viewport_cache != null:
		_viewport_cache.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		if cfg.quality_preset == GameConfigManager.QualityPreset.LOW:
			_viewport_cache.msaa_3d = Viewport.MSAA_DISABLED
			_viewport_cache.scaling_3d_scale = 0.85
		elif cfg.quality_preset == GameConfigManager.QualityPreset.MEDIUM:
			_viewport_cache.msaa_3d = Viewport.MSAA_DISABLED
			_viewport_cache.scaling_3d_scale = 1.0
		else:
			_viewport_cache.msaa_3d = Viewport.MSAA_2X
			_viewport_cache.scaling_3d_scale = 1.0

	if world_env != null and world_env.environment != null:
		var env := world_env.environment
		env.tonemap_exposure = cfg.brightness_exposure
		if cfg.quality_preset == GameConfigManager.QualityPreset.LOW:
			env.glow_enabled = false
		elif cfg.quality_preset == GameConfigManager.QualityPreset.MEDIUM:
			env.glow_enabled = true
			env.glow_intensity = 0.14
			env.glow_bloom = 0.02
		else:
			env.glow_enabled = true
			env.glow_intensity = 0.20
			env.glow_bloom = 0.04

	if sun_light != null:
		if cfg.quality_preset == GameConfigManager.QualityPreset.LOW:
			sun_light.shadow_enabled = false
			RenderingServer.directional_shadow_atlas_set_size(512, false)
		elif cfg.quality_preset == GameConfigManager.QualityPreset.MEDIUM:
			sun_light.shadow_enabled = true
			RenderingServer.directional_shadow_atlas_set_size(1024, false)
		else:
			sun_light.shadow_enabled = true
			RenderingServer.directional_shadow_atlas_set_size(2048, false)

	if water_mesh != null and water_mesh.material_override is ShaderMaterial:
		var wmat := water_mesh.material_override as ShaderMaterial
		wmat.set_shader_parameter(&"quality_level", cfg.quality_preset)
		if cfg.quality_preset == GameConfigManager.QualityPreset.LOW:
			wmat.set_shader_parameter(&"wave_height", 0.0)
			wmat.set_shader_parameter(&"normal_strength", 0.16)
		elif cfg.quality_preset == GameConfigManager.QualityPreset.MEDIUM:
			wmat.set_shader_parameter(&"wave_height", 0.008)
			wmat.set_shader_parameter(&"normal_strength", 0.25)
		else:
			wmat.set_shader_parameter(&"wave_height", 0.012)
			wmat.set_shader_parameter(&"normal_strength", 0.34)


func _unhandled_input(event: InputEvent) -> void:
	if _game_state == GameState.PAUSED and event.is_action_pressed("ui_cancel"):
		if hud != null:
			if hud.is_hud_layout_editor_open():
				hud.cancel_hud_layout_editor()
			elif hud.is_settings_open() and hud.settings_overlay != null:
				if hud.settings_overlay.is_confirm_dialog_open():
					hud.settings_overlay.close_confirm_dialog()
				else:
					hud._on_settings_back()
			elif hud.is_pause_open():
				resume_game()
		get_viewport().set_input_as_handled()
		return

	if not (OS.get_name() in ["Windows", "macOS", "Linux"]):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kev := event as InputEventKey
		if kev.keycode == KEY_BRACKETLEFT:
			hdri_yaw_degrees = wrapf(hdri_yaw_degrees - 15.0, 0.0, 360.0)
			_apply_hdri_rotation()
			print("HDRI Yaw (deg): %.1f" % hdri_yaw_degrees)
			get_viewport().set_input_as_handled()
		elif kev.keycode == KEY_BRACKETRIGHT:
			hdri_yaw_degrees = wrapf(hdri_yaw_degrees + 15.0, 0.0, 360.0)
			_apply_hdri_rotation()
			print("HDRI Yaw (deg): %.1f" % hdri_yaw_degrees)
			get_viewport().set_input_as_handled()


func _sample_hdri_horizon_color(tex: Texture2D) -> Color:
	var img := tex.get_image()
	if img == null or img.is_empty():
		return Color(0.50, 0.44, 0.42)
	if img.is_compressed():
		if img.decompress() != OK:
			return Color(0.50, 0.44, 0.42)
	var w := img.get_width()
	var h := img.get_height()
	var hy := clampi(int(float(h) * 0.47), 0, maxi(0, h - 1))
	var acc := Color(0.0, 0.0, 0.0, 1.0)
	var samples := 16
	for i in range(samples):
		var hx := int((float(i) + 0.5) / float(samples) * float(w)) % maxi(1, w)
		var px := img.get_pixel(hx, hy)
		# Keep shoreline fog tint balanced olive-slate/sky tone rather than pure white.
		acc.r += clampf(px.r * 0.78, 0.0, 0.75)
		acc.g += clampf(px.g * 0.78, 0.0, 0.76)
		acc.b += clampf(px.b * 0.78, 0.0, 0.76)
	acc.r /= float(samples)
	acc.g /= float(samples)
	acc.b /= float(samples)
	return acc


## Automatically swaps optional environment `.glb` props (`boat.glb`, `hut.glb`, `tree.glb`) if present.
func _try_swap_custom_environment_glbs(
	boat_path: String = "res://assets/models/boat.glb",
	hut_path: String = "res://assets/models/hut.glb",
	tree_path: String = "res://assets/models/tree.glb"
) -> void:
	# 1. Optional player Boat GLB
	if boat_root != null:
		var custom_boat := AssetLoaderUtil.instantiate_glb(boat_path)
		if custom_boat != null:
			var old_geom := boat_root.get_node_or_null("BoatGeometry")
			if old_geom != null:
				old_geom.visible = false
			var boat_anchor := Node3D.new()
			boat_anchor.name = "CustomBoatGLB"
			boat_root.add_child(boat_anchor)
			boat_anchor.add_child(custom_boat)

			var box := AssetLoaderUtil.compute_local_aabb(custom_boat)
			if box.size.length_squared() > 0.0001:
				var yaw_fix := _detect_boat_bow_yaw_to_neg_z(custom_boat, box)
				boat_anchor.rotation.y = yaw_fix
				var length_horiz := maxf(0.05, maxf(box.size.x, box.size.z))
				var s := 4.2 / length_horiz
				boat_anchor.scale = Vector3.ONE * s
				var center := box.get_center()
				var min_y := box.position.y
				var rot_center := Basis(Vector3.UP, yaw_fix) * center
				boat_anchor.position = Vector3(-rot_center.x * s, -0.22 - min_y * s, -0.35 - rot_center.z * s)

	var props_parent := env_props if env_props != null else self

	# 2. Optional Stilt Hut GLB (spawns ONLY if res://assets/models/hut.glb exists)
	var custom_hut := AssetLoaderUtil.instantiate_glb(hut_path)
	if custom_hut != null:
		var hut_anchor := Node3D.new()
		hut_anchor.name = "CustomHutGLB"
		hut_anchor.position = Vector3(-19.5, 0.0, -34.0)
		hut_anchor.rotation.y = deg_to_rad(18.0)
		props_parent.add_child(hut_anchor)

		var hut_norm := Node3D.new()
		hut_norm.name = "NormalizedHut"
		hut_anchor.add_child(hut_norm)
		hut_norm.add_child(custom_hut)

		var hbox := AssetLoaderUtil.compute_local_aabb(custom_hut)
		if hbox.size.length_squared() > 0.0001:
			var footprint := maxf(0.05, maxf(hbox.size.x, hbox.size.z))
			var hs := 7.5 / footprint
			hut_norm.scale = Vector3.ONE * hs
			var hc := hbox.get_center()
			hut_norm.position = Vector3(-hc.x * hs, -hbox.position.y * hs, -hc.z * hs)

	# 3. Optional Shoreline Tree GLB (spawns ONLY if res://assets/models/tree.glb exists)
	var tree_template := AssetLoaderUtil.instantiate_glb(tree_path)
	if tree_template != null:
		var tbox := AssetLoaderUtil.compute_local_aabb(tree_template)
		var ts := 10.0 / maxf(0.1, tbox.size.y) if tbox.size.y > 0.01 else 1.0
		var trees_holder := Node3D.new()
		trees_holder.name = "CustomTreesGLB"
		props_parent.add_child(trees_holder)

		var rng := RandomNumberGenerator.new()
		rng.seed = 4082027
		var tree_count := 14
		for i in range(tree_count):
			var t_inst := tree_template if i == 0 else (tree_template.duplicate() as Node3D)
			trees_holder.add_child(t_inst)
			var px := lerpf(-66.0, 66.0, float(i) / float(tree_count - 1)) + rng.randf_range(-2.5, 2.5)
			var pz := -rng.randf_range(46.0, 74.0)
			if absf(px) < 14.0:
				pz -= 16.0
			var h_var := rng.randf_range(0.82, 1.32)
			t_inst.scale = Vector3.ONE * (ts * h_var)
			t_inst.rotation.y = rng.randf_range(0.0, TAU)
			t_inst.position = Vector3(px, -tbox.position.y * ts * h_var, pz)


## Detects the narrower tapered bow end of any boat GLB and returns a Y-rotation aiming the bow toward `-Z`.
func _detect_boat_bow_yaw_to_neg_z(boat_root_node: Node3D, box: AABB) -> float:
	var along_x := box.size.x > box.size.z
	var min_main := box.position.x if along_x else box.position.z
	var max_main := box.end.x if along_x else box.end.z
	var span_main := maxf(0.001, max_main - min_main)
	var lo_thresh := min_main + span_main * 0.25
	var hi_thresh := max_main - span_main * 0.25

	var lo_lat_max := 0.0
	var hi_lat_max := 0.0
	for m in boat_root_node.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var xf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != boat_root_node:
			if cur is Node3D:
				xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		for surf in range(mi.mesh.get_surface_count()):
			var mdt := MeshDataTool.new()
			if mdt.create_from_surface(mi.mesh, surf) != OK:
				continue
			var step := maxi(1, mdt.get_vertex_count() / 600)
			for vi in range(0, mdt.get_vertex_count(), step):
				var v := xf * mdt.get_vertex(vi)
				var main_coord := v.x if along_x else v.z
				var lat_coord := absf(v.z) if along_x else absf(v.x)
				if main_coord < lo_thresh:
					lo_lat_max = maxf(lo_lat_max, lat_coord)
				elif main_coord > hi_thresh:
					hi_lat_max = maxf(hi_lat_max, lat_coord)

	if lo_lat_max > 0.0 and hi_lat_max > 0.0:
		if along_x:
			return -PI * 0.5 if lo_lat_max < hi_lat_max else PI * 0.5
		else:
			return 0.0 if lo_lat_max <= hi_lat_max else PI

	return PI * 0.5 if along_x else 0.0
