shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, specular_schlick_ggx;

// Natural dark lake olive-slate reflecting morning sky with smooth shoreline alpha fade.
uniform vec4 deep_color : source_color = vec4(0.045, 0.062, 0.058, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.082, 0.105, 0.090, 1.0);
uniform vec4 sky_reflection_color : source_color = vec4(0.52, 0.56, 0.58, 1.0);
uniform vec4 sun_glint_color : source_color = vec4(1.0, 0.90, 0.66, 1.0);
uniform vec4 fog_horizon_color : source_color = vec4(0.42, 0.44, 0.44, 1.0);
uniform vec3 sun_direction = vec3(0.545, 0.375, -0.750);
uniform vec3 impact_origin = vec3(0.0, 0.0, -25.0);
uniform float impact_age = 10.0;
uniform float wave_speed : hint_range(0.05, 2.0) = 0.35;
uniform float wave_scale : hint_range(0.05, 3.0) = 0.92;
uniform float wave_height : hint_range(0.0, 0.4) = 0.012;
uniform float normal_strength : hint_range(0.0, 1.5) = 0.34;
uniform float metallic_amount : hint_range(0.0, 1.0) = 0.08;
uniform float roughness_amount : hint_range(0.02, 0.6) = 0.15;
uniform int quality_level : hint_range(0, 2) = 2;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// Fine multi-frequency world-space capillary ripples (no view-space dependencies).
float wave_fbm(vec2 world_uv, float t) {
	float v = 0.0;
	v += sin(world_uv.x * 1.45 + t * 1.2 + world_uv.y * 0.65) * 0.24;
	v += cos(world_uv.y * 2.25 - t * 1.05 - world_uv.x * 0.85) * 0.20;
	v += (value_noise(world_uv * 2.8 + vec2(t * 0.42, -t * 0.34)) - 0.5) * 0.48;
	if (quality_level >= 1) {
		v += (value_noise(world_uv * 6.4 - vec2(t * 0.58, t * 0.48)) - 0.5) * 0.32;
	}
	if (quality_level >= 2) {
		v += (value_noise(world_uv * 12.8 + vec2(-t * 0.35, t * 0.52)) - 0.5) * 0.16;
	}
	return v;
}

void vertex() {
	vec3 world_p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * wave_speed;
	float ripple = sin(world_p.x * 0.35 + t * 1.3) * cos(world_p.z * 0.30 - t * 1.05);
	float boat_dist = length(world_p.xz);
	float swell_mask = smoothstep(2.0, 7.0, boat_dist) * smoothstep(68.0, 26.0, boat_dist);
	VERTEX.y += ripple * wave_height * swell_mask;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = TIME * wave_speed;
	vec2 uv = v_world_pos.xz * wave_scale;

	float eps = 0.06;
	float h_center = wave_fbm(uv, t);
	float h_dx = wave_fbm(uv + vec2(eps, 0.0), t);
	float h_dz = wave_fbm(uv + vec2(0.0, eps), t);

	vec2 grad = vec2(h_center - h_dx, h_center - h_dz) / eps;
	vec3 tangent_n = normalize(vec3(grad.x * 0.24, grad.y * 0.24, 1.0));
	NORMAL_MAP = tangent_n * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = normal_strength;

	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 3.0);
	float dist_from_boat = length(v_world_pos.xz);

	float wake_ring = sin(dist_from_boat * 5.2 - TIME * 2.1) * 0.5 + 0.5;
	float wake_mask = smoothstep(5.5, 1.8, dist_from_boat) * smoothstep(1.1, 2.2, dist_from_boat);

	float impact_ring = 0.0;
	if (impact_age >= 0.0 && impact_age < 2.2) {
		float idist = length(v_world_pos.xz - impact_origin.xz);
		float irad = impact_age * 4.5;
		impact_ring = exp(-abs(idist - irad) * 3.0) * (1.0 - impact_age / 2.2) * (0.5 + 0.5 * sin(idist * 6.5 - impact_age * 14.0));
	}

	vec3 cam_to_frag = normalize(v_world_pos - CAMERA_POSITION_WORLD);
	vec3 ripple_world_n = normalize(vec3(grad.x * 0.18, 1.0, grad.y * 0.18));
	vec3 sun_dir_n = normalize(sun_direction);
	vec3 refl_dir = reflect(cam_to_frag, ripple_world_n);

	float sun_align = max(dot(refl_dir, sun_dir_n), 0.0);
	vec2 frag_dir_xz = normalize(v_world_pos.xz - CAMERA_POSITION_WORLD.xz + vec2(0.0001));
	vec2 sun_dir_xz = normalize(sun_dir_n.xz + vec2(0.0001));
	float path_align = max(dot(frag_dir_xz, sun_dir_xz), 0.0);
	float sparkle_chop = quality_level >= 1 ? smoothstep(-0.04, 0.44, sin(h_center * 8.0 + v_world_pos.z * 1.1 - TIME * 2.0)) : 0.25;
	float sun_column = pow(path_align, 32.0) * (0.24 + 0.65 * sparkle_chop) * smoothstep(5.0, 24.0, dist_from_boat);
	float sun_glint = pow(sun_align, 48.0) * 0.72 + pow(sun_align, 12.0) * 0.09;

	vec3 base_water = mix(shallow_color.rgb, deep_color.rgb, smoothstep(5.0, 62.0, dist_from_boat));
	vec3 reflected_col = mix(base_water, sky_reflection_color.rgb, clamp(fresnel * 0.68 + 0.10, 0.0, 0.78));
	reflected_col += sun_glint_color.rgb * clamp(fresnel * 0.06 + sun_glint * 0.28 + sun_column * 0.28, 0.0, 0.58);
	reflected_col = mix(reflected_col, sky_reflection_color.rgb * 1.04, clamp(wake_ring * wake_mask * 0.09 + impact_ring * 0.42, 0.0, 0.65));

	// Darken & fade perimeter smoothly toward horizon (650m-800m on 1600m plane) so shoreline meets HDRI treeline seamlessly.
	float shore_blend = smoothstep(140.0, 580.0, dist_from_boat);
	reflected_col = mix(reflected_col, fog_horizon_color.rgb, shore_blend * 0.62);
	float edge_alpha = smoothstep(800.0, 650.0, dist_from_boat);

	ALBEDO = clamp(reflected_col, vec3(0.0), vec3(1.05));
	ALPHA = edge_alpha;
	METALLIC = metallic_amount;
	ROUGHNESS = mix(roughness_amount, roughness_amount + 0.08, 1.0 - fresnel);
	SPECULAR = 0.52;
}
