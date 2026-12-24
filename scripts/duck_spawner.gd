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

var _ducks_container: Node3D
var _splash_container: Node3D

var _game_state: GameState = GameState.HOME
var _current_round_idx: int = 0
var _round_ducks_spawned: int = 0
var _round_ducks_resolved: int = 0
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
var _boat_bob_time: float = 0.0

var _audio_hit: AudioStreamPlayer
var _audio_splash: AudioStreamPlayer
var _sfx_hit: AudioStreamWAV
var _sfx_splash: AudioStreamWAV

# Round lighting, sky, water, and fog palettes across Dawn, Morning, and Dusk.
var _round_configs: Array[Dictionary] = [
	{
		"name": "Dawn Mist",
		"subtitle": "Early Sunrise Over Reeds • Calm Pace",
		"sky_top": Color(0.15, 0.24, 0.44),
		"sky_horizon": Color(0.90, 0.56, 0.42),
		"ground_bottom": Color(0.14, 0.16, 0.22),
		"fog_color": Color(0.76, 0.58, 0.54),
		"fog_density": 0.0085,
		"sun_color": Color(1.0, 0.72, 0.44),
		"sun_energy": 1.18,
		"sun_rot_deg": Vector3(-14.0, -28.0, 0.0),
		"water_deep": Color(0.05, 0.14, 0.22),
		"water_shallow": Color(0.11, 0.24, 0.30),
		"water_sky": Color(0.84, 0.58, 0.48),
		"speed_range": Vector2(10.0, 12.6),
		"wave_size_max": 2,
		"score_mult": 1.0,
	},
	{
		"name": "Morning Clear",
		"subtitle": "Crisp Lake Glare • Brisk Flight",
		"sky_top": Color(0.16, 0.46, 0.80),
		"sky_horizon": Color(0.68, 0.84, 0.94),
		"ground_bottom": Color(0.16, 0.24, 0.28),
		"fog_color": Color(0.68, 0.80, 0.88),
		"fog_density": 0.0052,
		"sun_color": Color(1.0, 0.95, 0.85),
		"sun_energy": 1.55,
		"sun_rot_deg": Vector3(-42.0, 18.0, 0.0),
		"water_deep": Color(0.03, 0.17, 0.27),
		"water_shallow": Color(0.09, 0.31, 0.40),
		"water_sky": Color(0.62, 0.80, 0.94),
		"speed_range": Vector2(12.5, 15.6),
		"wave_size_max": 2,
		"score_mult": 1.2,
	},
	{
		"name": "Golden Dusk",
		"subtitle": "Twilight Flock • Fast Crossing",
		"sky_top": Color(0.10, 0.11, 0.26),
		"sky_horizon": Color(0.92, 0.40, 0.20),
		"ground_bottom": Color(0.10, 0.09, 0.15),
		"fog_color": Color(0.64, 0.38, 0.34),
		"fog_density": 0.0094,
		"sun_color": Color(1.0, 0.50, 0.22),
		"sun_energy": 1.10,
		"sun_rot_deg": Vector3(-9.0, 36.0, 0.0),
		"water_deep": Color(0.04, 0.08, 0.16),
		"water_shallow": Color(0.12, 0.16, 0.24),
		"water_sky": Color(0.86, 0.44, 0.26),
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

	_setup_audio()
	_connect_signals()
	_apply_palette_immediate(_round_configs[0])
	call_deferred("enter_home")


func _setup_audio() -> void:
	_sfx_hit = ProceduralSoundBank.create_hit_chime()
	_sfx_splash = ProceduralSoundBank.create_water_splash()

	_audio_hit = AudioStreamPlayer.new()
	_audio_hit.stream = _sfx_hit
	_audio_hit.volume_db = -6.0
	add_child(_audio_hit)

	_audio_splash = AudioStreamPlayer.new()
	_audio_splash.stream = _sfx_splash
	_audio_splash.volume_db = -7.0
	add_child(_audio_splash)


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
		hud.pause_pressed.connect(pause_game)
		hud.play_pressed.connect(start_new_game)
		hud.play_again_pressed.connect(start_new_game)
		hud.resume_pressed.connect(resume_game)
		hud.home_pressed.connect(enter_home)


## Enters the live animated 3D lake Home Screen with ambient ducks.
func enter_home() -> void:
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


## Transitions from Home Screen or Summary into Round 1 gameplay.
func start_new_game() -> void:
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


func pause_game() -> void:
	if _game_state != GameState.PLAYING:
		return
	_game_state = GameState.PAUSED
	if player != null:
		player.set_controls_enabled(false)
	get_tree().paused = true
	if hud != null:
		hud.show_pause_menu(_score)


func resume_game() -> void:
	if _game_state != GameState.PAUSED:
		return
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
	_duck_statuses.clear()
	for i in range(ducks_per_round):
		_duck_statuses.append(0)

	var cfg: Dictionary = _round_configs[_current_round_idx]
	_target_palette = cfg

	if hud != null:
		hud.setup_round_tracker(_current_round_idx + 1, str(cfg["name"]), _duck_statuses)
		hud.show_round_banner(
			"ROUND %d  •  %s" % [_current_round_idx + 1, str(cfg["name"]).to_upper()],
			str(cfg["subtitle"]),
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

	if _game_state == GameState.HOME:
		if _ambient_ducks.size() < 3:
			_ambient_spawn_timer -= dt
			if _ambient_spawn_timer <= 0.0:
				_spawn_ambient_flock(1)
				_ambient_spawn_timer = 1.2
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
	if boat_root == null:
		return
	_boat_bob_time += delta
	boat_root.position.y = sin(_boat_bob_time * 1.35) * 0.028
	boat_root.rotation.z = sin(_boat_bob_time * 0.95) * deg_to_rad(0.65)
	boat_root.rotation.x = cos(_boat_bob_time * 1.15) * deg_to_rad(0.45)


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
	var game_cfg := get_node_or_null("/root/GameConfig") as GameConfigManager
	var diff_cfg: Dictionary = game_cfg.get_difficulty_config() if game_cfg != null else {}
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

	_pending_wave_timer = inter_wave_delay


func _generate_curved_flight_path(slot_idx: int, wave_count: int, dist_min: float, dist_max: float) -> Dictionary:
	var dir_sign := 1.0 if ((slot_idx + randi() % 2) % 2 == 0) else -1.0
	var depth_start := -randf_range(dist_min, dist_max)
	var depth_end := -randf_range(dist_min, dist_max)
	var lateral_span := clampf(dist_max * 1.05, 24.0, 50.0) + randf_range(-3.0, 4.0)

	var y_start := randf_range(3.8, 8.8) + float(slot_idx) * 0.9
	var y_peak := randf_range(7.8, 15.8)
	var y_end := randf_range(4.8, 12.0)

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

	if _audio_hit != null:
		_audio_hit.pitch_scale = 1.0 + minf(float(_multi_kill_count - 1) * 0.14, 0.35)
		_audio_hit.play()

	if hud != null:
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


func _check_round_completion() -> void:
	if _round_ducks_resolved < ducks_per_round:
		return

	if _current_round_idx + 1 < _round_configs.size():
		_pending_next_round_timer = inter_round_delay
		if hud != null:
			hud.show_round_banner(
				"ROUND %d COMPLETE!" % (_current_round_idx + 1),
				"Advancing to Next Time of Day...",
				2.0
			)
	else:
		_game_state = GameState.GAME_OVER
		if player != null:
			player.set_controls_enabled(false)
		var is_new_best := false
		var best := _score
		var game_cfg := get_node_or_null("/root/GameConfig") as GameConfigManager
		if game_cfg != null:
			is_new_best = game_cfg.submit_score(_score)
			best = game_cfg.get_best_score()
		if hud != null:
			hud.show_game_summary(_score, best, is_new_best, _total_hits, _total_ducks_flown, _best_streak, _total_shots)


func _on_water_pellet_hit(world_pos: Vector3) -> void:
	_spawn_water_splash(world_pos, false)


func _spawn_water_splash(world_pos: Vector3, play_sound: bool) -> void:
	if play_sound and _audio_splash != null:
		_audio_splash.pitch_scale = randf_range(0.92, 1.08)
		_audio_splash.play()

	var splash := CPUParticles3D.new()
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.88, 0.94, 0.98, 0.72)
	mat.roughness = 0.25

	var mesh := SphereMesh.new()
	mesh.material = mat
	mesh.radius = 0.08
	mesh.height = 0.16
	mesh.radial_segments = 6
	mesh.rings = 4

	splash.mesh = mesh
	splash.amount = 14 if play_sound else 7
	splash.lifetime = 0.65
	splash.one_shot = true
	splash.explosiveness = 0.95
	splash.direction = Vector3(0.0, 1.0, 0.0)
	splash.spread = 32.0
	splash.gravity = Vector3(0.0, -14.0, 0.0)
	splash.initial_velocity_min = 3.2 if play_sound else 2.2
	splash.initial_velocity_max = 6.2 if play_sound else 3.8
	splash.scale_amount_min = 0.6
	splash.scale_amount_max = 1.4

	_splash_container.add_child(splash)
	splash.global_position = Vector3(world_pos.x, 0.08, world_pos.z)
	splash.emitting = true

	var cleanup := get_tree().create_timer(1.0)
	cleanup.timeout.connect(func() -> void:
		if is_instance_valid(splash):
			splash.queue_free()
	)


func _apply_palette_immediate(cfg: Dictionary) -> void:
	_target_palette = cfg
	if world_env != null and world_env.environment != null:
		var env := world_env.environment
		env.fog_light_color = cfg["fog_color"]
		env.fog_density = float(cfg["fog_density"])
		if env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
			var sky_mat := env.sky.sky_material as ProceduralSkyMaterial
			sky_mat.sky_top_color = cfg["sky_top"]
			sky_mat.sky_horizon_color = cfg["sky_horizon"]
			sky_mat.ground_bottom_color = cfg["ground_bottom"]
			sky_mat.ground_horizon_color = cfg["sky_horizon"]

	if sun_light != null:
		sun_light.light_color = cfg["sun_color"]
		sun_light.light_energy = float(cfg["sun_energy"])
		sun_light.rotation_degrees = cfg["sun_rot_deg"]

	if water_mesh != null and water_mesh.material_override is ShaderMaterial:
		var wmat := water_mesh.material_override as ShaderMaterial
		wmat.set_shader_parameter(&"deep_color", cfg["water_deep"])
		wmat.set_shader_parameter(&"shallow_color", cfg["water_shallow"])
		wmat.set_shader_parameter(&"sky_reflection_color", cfg["water_sky"])
		wmat.set_shader_parameter(&"sun_glint_color", cfg["sun_color"])


func _update_atmosphere_transition(delta: float) -> void:
	if _target_palette.is_empty():
		return
	var t := minf(1.0, delta * atmosphere_blend_speed)

	if world_env != null and world_env.environment != null:
		var env := world_env.environment
		env.fog_light_color = env.fog_light_color.lerp(_target_palette["fog_color"], t)
		env.fog_density = lerpf(env.fog_density, float(_target_palette["fog_density"]), t)
		if env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
			var sky_mat := env.sky.sky_material as ProceduralSkyMaterial
			sky_mat.sky_top_color = sky_mat.sky_top_color.lerp(_target_palette["sky_top"], t)
			sky_mat.sky_horizon_color = sky_mat.sky_horizon_color.lerp(_target_palette["sky_horizon"], t)
			sky_mat.ground_bottom_color = sky_mat.ground_bottom_color.lerp(_target_palette["ground_bottom"], t)
			sky_mat.ground_horizon_color = sky_mat.ground_horizon_color.lerp(_target_palette["sky_horizon"], t)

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
		wmat.set_shader_parameter(&"deep_color", cur_deep.lerp(_target_palette["water_deep"], t))
		wmat.set_shader_parameter(&"shallow_color", cur_shallow.lerp(_target_palette["water_shallow"], t))
		wmat.set_shader_parameter(&"sky_reflection_color", cur_sky.lerp(_target_palette["water_sky"], t))
		wmat.set_shader_parameter(&"sun_glint_color", cur_glint.lerp(_target_palette["sun_color"], t))
