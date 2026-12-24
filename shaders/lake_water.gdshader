shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;

// Lake reflection and atmosphere uniforms updated dynamically per round.
uniform vec4 deep_color : source_color = vec4(0.04, 0.14, 0.20, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.09, 0.26, 0.33, 1.0);
uniform vec4 sky_reflection_color : source_color = vec4(0.62, 0.72, 0.84, 1.0);
uniform vec4 sun_glint_color : source_color = vec4(1.0, 0.78, 0.48, 1.0);
uniform float wave_speed : hint_range(0.05, 2.0) = 0.42;
uniform float wave_scale : hint_range(0.05, 2.0) = 0.34;
uniform float wave_height : hint_range(0.0, 0.4) = 0.08;
uniform float normal_strength : hint_range(0.0, 1.5) = 0.55;
uniform float metallic_amount : hint_range(0.0, 1.0) = 0.25;
uniform float roughness_amount : hint_range(0.02, 0.6) = 0.09;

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

float wave_fbm(vec2 uv, float t) {
	float v = 0.0;
	v += sin(uv.x * 1.4 + t * 1.3 + uv.y * 0.6) * 0.45;
	v += cos(uv.y * 1.9 - t * 1.1 - uv.x * 0.8) * 0.35;
	v += (value_noise(uv * 2.4 + vec2(t * 0.35, -t * 0.28)) - 0.5) * 0.55;
	v += (value_noise(uv * 5.2 - vec2(t * 0.52, t * 0.41)) - 0.5) * 0.25;
	return v;
}

void vertex() {
	vec3 world_p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * wave_speed;
	float ripple = sin(world_p.x * 0.28 + t * 1.4) * cos(world_p.z * 0.24 - t * 1.1);
	ripple += sin((world_p.x + world_p.z) * 0.45 + t * 1.9) * 0.45;
	// Dampen vertex displacement near the wooden boat hull for clean intersection.
	float boat_dist = length(world_p.xz);
	float boat_damp = smoothstep(2.0, 7.5, boat_dist);
	VERTEX.y += ripple * wave_height * boat_damp;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = TIME * wave_speed;
	vec2 uv = v_world_pos.xz * wave_scale;

	// Finite-difference ripple normal in tangent space.
	float eps = 0.08;
	float h_center = wave_fbm(uv, t);
	float h_dx = wave_fbm(uv + vec2(eps, 0.0), t);
	float h_dz = wave_fbm(uv + vec2(0.0, eps), t);

	vec2 grad = vec2(h_center - h_dx, h_center - h_dz) / eps;
	vec3 tangent_n = normalize(vec3(grad.x * 0.35, grad.y * 0.35, 1.0));
	NORMAL_MAP = tangent_n * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = normal_strength;

	// Schlick Fresnel blend between deep lake water and reflected sky tint.
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 3.2);

	// Subtle boat wake rings around the hull origin.
	float dist_from_boat = length(v_world_pos.xz);
	float wake_ring = sin(dist_from_boat * 3.8 - TIME * 2.2) * 0.5 + 0.5;
	float wake_mask = smoothstep(6.0, 1.8, dist_from_boat) * smoothstep(1.0, 2.2, dist_from_boat);

	vec3 base_water = mix(shallow_color.rgb, deep_color.rgb, smoothstep(4.0, 45.0, dist_from_boat));
	vec3 reflected_col = mix(base_water, sky_reflection_color.rgb, clamp(fresnel * 0.85 + 0.12, 0.0, 1.0));
	reflected_col += sun_glint_color.rgb * (fresnel * 0.16);
	reflected_col = mix(reflected_col, sky_reflection_color.rgb * 1.08, wake_ring * wake_mask * 0.18);

	ALBEDO = reflected_col;
	METALLIC = metallic_amount;
	ROUGHNESS = mix(roughness_amount, roughness_amount + 0.08, 1.0 - fresnel);
	SPECULAR = 0.85;
}
