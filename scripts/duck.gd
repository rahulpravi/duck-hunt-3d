extends Node3D
class_name DuckController

## Emitted when the duck is shot down.
signal killed(duck: DuckController, base_points: int, distance_m: float, hit_position: Vector3)
## Emitted when the duck completes its flight curve and leaves the hunting zone.
signal escaped(duck: DuckController)
## Emitted when a falling duck hits the lake surface.
signal splashed_water(splash_position: Vector3)

enum State {
	FLYING,
	DYING,
	IN_WATER,
}

@export_group("Flight")
@export var flight_speed: float = 12.0
@export var weave_amplitude: float = 1.4
@export var weave_frequency: float = 2.1
@export var vertical_bob_amplitude: float = 0.85
@export var flap_frequency: float = 8.5
@export var flap_angle_deg: float = 48.0

@export_group("Combat & Physics")
@export var death_gravity: float = 18.0
@export var water_level_y: float = 0.05
@export var base_score_min: int = 500

@onready var visual_root: Node3D = $VisualRoot
@onready var left_wing_pivot: Node3D = $VisualRoot/LeftWingPivot
@onready var left_elbow_pivot: Node3D = $VisualRoot/LeftWingPivot/ElbowPivot
@onready var right_wing_pivot: Node3D = $VisualRoot/RightWingPivot
@onready var right_elbow_pivot: Node3D = $VisualRoot/RightWingPivot/ElbowPivot
@onready var hitbox: Area3D = $Hitbox
@onready var body_collider: CollisionShape3D = $Hitbox/BodyCollider
@onready var wing_collider: CollisionShape3D = $Hitbox/WingCollider
@onready var death_feathers: CPUParticles3D = $DeathFeathers

var _state: State = State.FLYING
var _start_pos: Vector3 = Vector3.ZERO
var _control_pos: Vector3 = Vector3.ZERO
var _end_pos: Vector3 = Vector3.ZERO
var _arc_length: float = 40.0
var _progress: float = 0.0
var _flight_time: float = 0.0
var _flap_phase: float = 0.0
var _phase_offset: float = 0.0
var _bank_angle: float = 0.0
var _velocity: Vector3 = Vector3.ZERO
var _tumble_axis: Vector3 = Vector3(1.0, 0.4, 0.7)
var _tumble_speed: float = 8.5
var _sink_timer: float = 0.0
var _score_multiplier: float = 1.0
var _is_ambient: bool = false
var _has_custom_duck_glb: bool = false
var _custom_anim_player: AnimationPlayer = null

static var _glb_norm_cache: Dictionary = {}
static var _glb_material_cache: Dictionary = {}


static func clear_shared_caches() -> void:
	_glb_norm_cache.clear()
	_glb_material_cache.clear()


func _ready() -> void:
	add_to_group("ducks")
	hitbox.set_meta("duck", self)
	_flap_phase = randf_range(0.0, TAU)
	_phase_offset = randf_range(0.0, TAU)
	var cfg := get_node_or_null("/root/GameConfig") as GameConfigManager
	if cfg != null and death_feathers != null:
		var target_feathers := 10 if cfg.quality_preset == GameConfigManager.QualityPreset.LOW else (18 if cfg.quality_preset == GameConfigManager.QualityPreset.MEDIUM else 26)
		if death_feathers.amount != target_feathers:
			death_feathers.amount = target_feathers
	_try_swap_custom_duck_glb()


## Configures the curved quadratic Bezier flight path and per-round/mode scaling.
func setup_flight(
	start_pos: Vector3,
	control_pos: Vector3,
	end_pos: Vector3,
	speed: float,
	score_mult: float = 1.0,
	ambient: bool = false
) -> void:
	_start_pos = start_pos
	_control_pos = control_pos
	_end_pos = end_pos
	flight_speed = speed
	_score_multiplier = score_mult
	_is_ambient = ambient
	_arc_length = maxf(10.0, _estimate_bezier_length(_start_pos, _control_pos, _end_pos))
	global_position = _start_pos
	_progress = 0.0
	_flight_time = 0.0
	_state = State.FLYING

	hitbox.monitorable = not _is_ambient
	body_collider.disabled = _is_ambient
	wing_collider.disabled = _is_ambient

	var initial_dir := _sample_bezier(0.02) - _start_pos
	if initial_dir.length_squared() > 0.0001:
		visual_root.look_at(global_position + initial_dir.normalized(), Vector3.UP)


func _physics_process(delta: float) -> void:
	match _state:
		State.FLYING:
			_update_flying(delta)
		State.DYING:
			_update_dying(delta)
		State.IN_WATER:
			_sink_timer += delta
			global_position.y -= delta * 0.65
			if _sink_timer >= 0.45:
				queue_free()


func _update_flying(delta: float) -> void:
	_flight_time += delta
	_progress += (flight_speed * delta) / _arc_length

	if _progress >= 1.0:
		escaped.emit(self)
		queue_free()
		return

	var next_pos := _evaluate_flight_position(_progress, _flight_time)
	var prev_vel := _velocity
	_velocity = (next_pos - global_position) / maxf(delta, 0.0001)
	global_position = next_pos

	# Orient duck along flight velocity and add smooth banking roll on turns.
	if _velocity.length_squared() > 0.01:
		var forward := _velocity.normalized()
		var target_basis := Transform3D.IDENTITY.looking_at(forward, Vector3.UP).basis
		var lateral_turn := 0.0
		if prev_vel.length_squared() > 0.01:
			var flat_prev := Vector3(prev_vel.x, 0.0, prev_vel.z).normalized()
			var flat_curr := Vector3(_velocity.x, 0.0, _velocity.z).normalized()
			lateral_turn = flat_prev.cross(flat_curr).y / maxf(delta, 0.001)
		var desired_bank := clampf(lateral_turn * 0.55, -0.58, 0.58)
		_bank_angle = lerpf(_bank_angle, desired_bank, minf(1.0, delta * 6.0))
		visual_root.basis = target_basis.rotated(forward, _bank_angle)

	# Asymmetric wing flap stroke with brief gliding beats when descending.
	if _has_custom_duck_glb and _custom_anim_player != null:
		return

	var climb_factor := clampf(_velocity.y * 0.15 + 1.0, 0.72, 1.45)
	_flap_phase += delta * flap_frequency * climb_factor
	var flap_wave := sin(_flap_phase) + 0.22 * sin(_flap_phase * 2.0)
	var max_rad := deg_to_rad(flap_angle_deg)
	var wing_roll := flap_wave * max_rad
	var wing_pitch := cos(_flap_phase) * deg_to_rad(10.0)

	if left_wing_pivot != null:
		left_wing_pivot.rotation = Vector3(wing_pitch, 0.0, -wing_roll)
	if right_wing_pivot != null:
		right_wing_pivot.rotation = Vector3(wing_pitch, 0.0, wing_roll)

	# Fluid two-segment elbow whip trailing the inner shoulder stroke.
	var outer_wave := sin(_flap_phase - 0.68) * deg_to_rad(32.0)
	if left_elbow_pivot != null:
		left_elbow_pivot.rotation = Vector3(0.0, 0.0, -outer_wave)
	if right_elbow_pivot != null:
		right_elbow_pivot.rotation = Vector3(0.0, 0.0, outer_wave)


func _update_dying(delta: float) -> void:
	_velocity.x = lerpf(_velocity.x, 0.0, minf(1.0, delta * 1.1))
	_velocity.z = lerpf(_velocity.z, 0.0, minf(1.0, delta * 1.1))
	_velocity.y -= death_gravity * delta
	global_position += _velocity * delta

	visual_root.rotate(_tumble_axis, _tumble_speed * delta)
	if _has_custom_duck_glb and _custom_anim_player != null:
		_custom_anim_player.speed_scale = 0.25
	else:
		if left_wing_pivot != null:
			left_wing_pivot.rotation.z = lerpf(left_wing_pivot.rotation.z, deg_to_rad(-65.0), minf(1.0, delta * 8.0))
		if right_wing_pivot != null:
			right_wing_pivot.rotation.z = lerpf(right_wing_pivot.rotation.z, deg_to_rad(65.0), minf(1.0, delta * 8.0))
		if left_elbow_pivot != null:
			left_elbow_pivot.rotation.z = lerpf(left_elbow_pivot.rotation.z, deg_to_rad(42.0), minf(1.0, delta * 8.0))
		if right_elbow_pivot != null:
			right_elbow_pivot.rotation.z = lerpf(right_elbow_pivot.rotation.z, deg_to_rad(-42.0), minf(1.0, delta * 8.0))

	if global_position.y <= water_level_y:
		global_position.y = water_level_y
		_state = State.IN_WATER
		_sink_timer = 0.0
		splashed_water.emit(global_position)


## Called by the player's shotgun pellet raycast when any pellet intersects Hitbox.
func register_hit(hit_world_pos: Vector3, shooter_pos: Vector3) -> bool:
	if _state != State.FLYING or _is_ambient:
		return false

	_state = State.DYING
	hitbox.set_deferred("monitorable", false)
	hitbox.set_deferred("monitoring", false)
	body_collider.set_deferred("disabled", true)
	wing_collider.set_deferred("disabled", true)

	# Keep partial horizontal carry plus a slight upward hit pop before gravity drops the duck.
	_velocity = _velocity * 0.45 + Vector3(0.0, 2.2, 0.0)
	_tumble_axis = Vector3(randf_range(-1.0, 1.0), randf_range(-0.6, 0.6), randf_range(-1.0, 1.0)).normalized()
	if _tumble_axis.length_squared() < 0.01:
		_tumble_axis = Vector3.RIGHT

	if _has_custom_duck_glb and _custom_anim_player != null:
		var custom_root := visual_root.get_node_or_null("CustomDuckGLB")
		if custom_root != null:
			var hit_anim := AssetLoaderUtil.find_animation(custom_root, PackedStringArray(["hit_in_air", "dead_carry"]), false)
			if not hit_anim.is_empty():
				_custom_anim_player.play(hit_anim["name"])
				_custom_anim_player.speed_scale = 1.0

	death_feathers.global_position = hit_world_pos
	death_feathers.emitting = true

	var distance_m := shooter_pos.distance_to(global_position)
	# Distance-weighted base points (around 1000 at 25m, scaling cleanly with range).
	var raw_points := float(base_score_min) + roundf(distance_m / 5.0) * 100.0
	var base_points := int(roundf((raw_points * _score_multiplier) / 50.0) * 50.0)
	killed.emit(self, base_points, distance_m, hit_world_pos)
	return true


func is_alive() -> bool:
	return _state == State.FLYING


func _sample_bezier(t: float) -> Vector3:
	var inv_t := 1.0 - t
	return (inv_t * inv_t) * _start_pos + (2.0 * inv_t * t) * _control_pos + (t * t) * _end_pos


func _evaluate_flight_position(t: float, time_sec: float) -> Vector3:
	var base_pos := _sample_bezier(t)
	var tangent := (2.0 * (1.0 - t) * (_control_pos - _start_pos)) + (2.0 * t * (_end_pos - _control_pos))
	var flat_tangent := Vector3(tangent.x, 0.0, tangent.z)
	var lateral := Vector3.RIGHT
	if flat_tangent.length_squared() > 0.001:
		lateral = Vector3.UP.cross(flat_tangent.normalized()).normalized()

	var envelope := sin(t * PI)
	var weave := sin(time_sec * weave_frequency + _phase_offset) * weave_amplitude * envelope
	var bob := sin(time_sec * (weave_frequency * 1.45) + _phase_offset * 1.7) * vertical_bob_amplitude * envelope
	return base_pos + lateral * weave + Vector3(0.0, bob, 0.0)


func _estimate_bezier_length(p0: Vector3, p1: Vector3, p2: Vector3) -> float:
	var total := 0.0
	var prev := p0
	var steps := 12
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		var inv_t := 1.0 - t
		var pt := (inv_t * inv_t) * p0 + (2.0 * inv_t * t) * p1 + (t * t) * p2
		total += prev.distance_to(pt)
		prev = pt
	return total


## Automatically swaps placeholder meshes if `res://assets/models/duck.glb` is present.
func _try_swap_custom_duck_glb(custom_path: String = "res://assets/models/duck.glb") -> void:
	var custom_root := AssetLoaderUtil.instantiate_glb(custom_path)
	if custom_root == null:
		return
	for child in visual_root.get_children():
		child.visible = false

	var norm_pivot := Node3D.new()
	norm_pivot.name = "CustomDuckGLB"
	visual_root.add_child(norm_pivot)
	norm_pivot.add_child(custom_root)

	_has_custom_duck_glb = true
	var anim_info := AssetLoaderUtil.find_animation(custom_root, PackedStringArray(["fly_fwd", "fly_forward", "flying", "flight", "fly", "flap", "glide", "idle"]), true)
	if not anim_info.is_empty():
		var ap := anim_info["player"] as AnimationPlayer
		var anim_name: StringName = anim_info["name"]
		if ap != null:
			var anim := ap.get_animation(anim_name)
			if anim != null:
				anim.loop_mode = Animation.LOOP_LINEAR
			ap.play(anim_name)
			ap.advance(0.02)
			_custom_anim_player = ap

	var span := 0.0
	var center_offset := Vector3.ZERO
	var yaw_fix := 0.0
	if _glb_norm_cache.has(custom_path):
		var nc: Dictionary = _glb_norm_cache[custom_path]
		span = float(nc["span"])
		center_offset = nc["center"]
		yaw_fix = float(nc["yaw_fix"])
	else:
		var sk_node: Skeleton3D = null
		for cand in custom_root.find_children("*", "Skeleton3D", true, false):
			sk_node = cand as Skeleton3D
			break
		if sk_node != null and sk_node.get_bone_count() > 0:
			var b_min := Vector3(1e6, 1e6, 1e6)
			var b_max := Vector3(-1e6, -1e6, -1e6)
			var head_z_sum := 0.0
			var head_count := 0
			var tail_z_sum := 0.0
			var tail_count := 0
			var hips_pos := Vector3.ZERO
			var has_hips := false
			for bi in range(sk_node.get_bone_count()):
				var p := AssetLoaderUtil.bone_origin_in_ancestor(custom_root, sk_node, bi)
				b_min = Vector3(minf(b_min.x, p.x), minf(b_min.y, p.y), minf(b_min.z, p.z))
				b_max = Vector3(maxf(b_max.x, p.x), maxf(b_max.y, p.y), maxf(b_max.z, p.z))
				var bn := sk_node.get_bone_name(bi).to_lower()
				if "head" in bn or "beak" in bn or "bill" in bn:
					head_z_sum += p.z
					head_count += 1
				elif "tail" in bn:
					tail_z_sum += p.z
					tail_count += 1
				elif "hips" in bn or "pelvis" in bn:
					hips_pos = p
					has_hips = true
			var b_size := b_max - b_min
			span = maxf(b_size.x, b_size.z)
			if head_count > 0 and tail_count > 0 and (head_z_sum / float(head_count)) > (tail_z_sum / float(tail_count)):
				yaw_fix = PI
			center_offset = hips_pos if has_hips else ((b_min + b_max) * 0.5)
		else:
			var box := AssetLoaderUtil.compute_local_aabb(custom_root)
			span = maxf(box.size.x, box.size.z)
			center_offset = box.get_center()
		_glb_norm_cache[custom_path] = {"span": span, "center": center_offset, "yaw_fix": yaw_fix}

	if span > 0.05:
		var scale_factor := 1.20 / span
		norm_pivot.rotation.y = yaw_fix
		norm_pivot.scale = Vector3.ONE * scale_factor
		var rot_basis := Basis(Vector3.UP, yaw_fix)
		var rot_center := rot_basis * center_offset
		norm_pivot.position = -rot_center * scale_factor

	_enhance_duck_materials(custom_root)

	if _custom_anim_player != null:
		var playing_name := _custom_anim_player.current_animation
		var cur_anim := _custom_anim_player.get_animation(playing_name) if playing_name != &"" else null
		if cur_anim != null:
			_custom_anim_player.seek(randf_range(0.0, maxf(0.1, cur_anim.length)), true)
		_custom_anim_player.speed_scale = randf_range(0.92, 1.16)
	else:
		var l_wing := custom_root.find_child("LeftWingPivot", true, false) as Node3D
		var r_wing := custom_root.find_child("RightWingPivot", true, false) as Node3D
		if l_wing != null:
			left_wing_pivot = l_wing
			left_elbow_pivot = l_wing.find_child("ElbowPivot", true, false) as Node3D
		if r_wing != null:
			right_wing_pivot = r_wing
			right_elbow_pivot = r_wing.find_child("ElbowPivot", true, false) as Node3D
		if l_wing == null or r_wing == null:
			_custom_anim_player = null
			left_wing_pivot = null
			right_wing_pivot = null


func _enhance_duck_materials(root_node: Node) -> void:
	for node in root_node.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in range(mi.mesh.get_surface_count()):
			var surf_mat := mi.get_active_material(s)
			if surf_mat is BaseMaterial3D:
				var mat_id := surf_mat.get_instance_id()
				var shared_mat: BaseMaterial3D
				if _glb_material_cache.has(mat_id):
					shared_mat = _glb_material_cache[mat_id] as BaseMaterial3D
				else:
					shared_mat = (surf_mat as BaseMaterial3D).duplicate() as BaseMaterial3D
					shared_mat.disable_fog = true
					shared_mat.albedo_color = shared_mat.albedo_color.darkened(0.06)
					shared_mat.roughness = clampf(shared_mat.roughness, 0.35, 0.85)
					_glb_material_cache[mat_id] = shared_mat
				mi.set_surface_override_material(s, shared_mat)


## Pre-warms feather burst shader behind Splash so first mid-air hit has zero stutter.
func prewarm_death_feathers() -> void:
	if death_feathers != null:
		death_feathers.emitting = true
