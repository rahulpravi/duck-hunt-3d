shader_type sky;

// High-contrast dawn/morning/dusk sky shader with controlled horizon glow so targets stay sharp.
uniform vec4 sky_top_color : source_color = vec4(0.08, 0.14, 0.28, 1.0);
uniform vec4 sky_mid_color : source_color = vec4(0.32, 0.28, 0.42, 1.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.84, 0.44, 0.20, 1.0);
uniform vec4 ground_bottom_color : source_color = vec4(0.08, 0.10, 0.16, 1.0);
uniform vec4 cloud_lit_color : source_color = vec4(0.92, 0.58, 0.30, 1.0);
uniform vec4 cloud_shadow_color : source_color = vec4(0.24, 0.24, 0.36, 1.0);
uniform vec4 sun_disc_color : source_color = vec4(1.0, 0.78, 0.42, 1.0);
uniform float cloud_coverage : hint_range(0.0, 1.0) = 0.40;
uniform float cloud_speed : hint_range(0.0, 0.2) = 0.010;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float cloud_fbm(vec2 p) {
	float v = 0.0;
	v += noise2(p) * 0.52;
	v += noise2(p * 2.13 + vec2(3.1, 1.7)) * 0.28;
	v += noise2(p * 4.37 - vec2(1.9, 4.2)) * 0.14;
	v += noise2(p * 8.11 + vec2(0.7, 2.3)) * 0.06;
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float h = clamp(dir.y, 0.0, 1.0);

	// 3-stop high-contrast dusk/dawn gradient without overexposed center wash.
	vec3 col = mix(sky_horizon_color.rgb, sky_mid_color.rgb, smoothstep(0.0, 0.24, h));
	col = mix(col, sky_top_color.rgb, smoothstep(0.20, 0.85, h));

	if (dir.y < 0.0) {
		col = mix(sky_horizon_color.rgb, ground_bottom_color.rgb, clamp(-dir.y * 3.8, 0.0, 1.0));
	}

	// Focused solar disc & restrained warm halo aligned to LIGHT0_DIRECTION.
	float sun_dot = 0.0;
	if (LIGHT0_ENABLED) {
		sun_dot = max(dot(dir, normalize(LIGHT0_DIRECTION)), 0.0);
		float wide_glow = pow(sun_dot, 5.5) * 0.22;
		float mid_halo = pow(sun_dot, 36.0) * 0.42;
		float core_flare = pow(sun_dot, 220.0) * 0.95;
		float disc = smoothstep(0.9990, 0.9996, sun_dot) * 1.85;
		col += sun_disc_color.rgb * (wide_glow + mid_halo + core_flare + disc);
	}

	// Painted alto-stratus cloud banks with crisp dark underside contrast.
	if (dir.y > 0.015 && cloud_coverage > 0.01) {
		vec2 cloud_uv = dir.xz / (dir.y + 0.16) * 1.08;
		cloud_uv += vec2(TIME * cloud_speed, TIME * cloud_speed * 0.42);
		float d1 = cloud_fbm(cloud_uv);
		float d2 = cloud_fbm(cloud_uv * 1.65 - vec2(TIME * cloud_speed * 0.5, 1.4));
		float density = d1 * 0.68 + d2 * 0.32;

		float thresh = mix(0.75, 0.35, cloud_coverage);
		float mask = smoothstep(thresh, thresh + 0.21, density) * smoothstep(0.015, 0.16, dir.y);

		float rim = pow(sun_dot, 3.5) * 0.55 + smoothstep(0.45, 0.85, density - d2 * 0.25) * 0.35;
		vec3 cloud_col = mix(cloud_shadow_color.rgb, cloud_lit_color.rgb, clamp(rim + 0.22, 0.0, 1.0));
		cloud_col += sun_disc_color.rgb * pow(sun_dot, 12.0) * 0.28;
		col = mix(col, cloud_col, mask * 0.84);
	}

	COLOR = col;
}
