shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_schlick_ggx;

// Lightweight vertex-sway shader for reeds, tall shoreline grass, palm fronds, and lily pads.
uniform vec4 base_color : source_color = vec4(0.18, 0.26, 0.11, 1.0);
uniform vec4 tip_color : source_color = vec4(0.32, 0.38, 0.16, 1.0);
uniform float sway_speed : hint_range(0.2, 5.0) = 1.65;
uniform float sway_strength : hint_range(0.0, 0.6) = 0.14;
uniform float bob_strength : hint_range(0.0, 0.2) = 0.025;
uniform float roughness_val : hint_range(0.2, 1.0) = 0.82;
uniform float tip_height : hint_range(0.1, 6.0) = 3.0;

varying float v_height_t;

void vertex() {
	vec3 inst_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float phase = inst_origin.x * 0.65 + inst_origin.z * 0.52;
	float height_factor = clamp((VERTEX.y + 0.2) / max(tip_height, 0.1), 0.0, 1.0);
	v_height_t = height_factor;

	float gust = sin(TIME * sway_speed + phase) * 0.7 + sin(TIME * sway_speed * 2.1 + phase * 1.7) * 0.3;
	float sway = gust * sway_strength * (height_factor * height_factor);
	VERTEX.x += sway;
	VERTEX.z += sway * 0.55;
	VERTEX.y += sin(TIME * sway_speed * 0.9 + phase) * bob_strength;
}

void fragment() {
	ALBEDO = mix(base_color.rgb, tip_color.rgb, v_height_t);
	ROUGHNESS = roughness_val;
	SPECULAR = 0.18;
}
