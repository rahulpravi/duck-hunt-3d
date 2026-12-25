shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// Lightweight drifting low-lying marsh mist sheet hovering over distant trees and water.
uniform vec4 mist_color : source_color = vec4(0.95, 0.88, 0.82, 1.0);
uniform float mist_opacity : hint_range(0.0, 0.8) = 0.34;
uniform float drift_speed : hint_range(0.0, 0.3) = 0.035;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 19.19);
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

void fragment() {
	vec2 uv = UV * vec2(4.0, 2.0) + vec2(TIME * drift_speed, 0.0);
	float n = noise2(uv) * 0.65 + noise2(uv * 2.3 - vec2(TIME * drift_speed * 0.6, 0.8)) * 0.35;
	// Soft fade on all four edges so mist sheets never show hard rectangle seams.
	float edge_x = smoothstep(0.0, 0.25, UV.x) * smoothstep(1.0, 0.75, UV.x);
	float edge_y = smoothstep(0.0, 0.35, UV.y) * smoothstep(1.0, 0.55, UV.y);
	float alpha = smoothstep(0.28, 0.78, n) * edge_x * edge_y * mist_opacity;

	ALBEDO = mist_color.rgb;
	ALPHA = alpha;
}
