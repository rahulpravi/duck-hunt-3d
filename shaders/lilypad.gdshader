shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_schlick_ggx;

// Botanical floating lily pad shader with V-notch cutout, radial leaf veins, and gentle water bob.
uniform vec4 pad_color : source_color = vec4(0.18, 0.38, 0.14, 1.0);
uniform vec4 vein_color : source_color = vec4(0.29, 0.50, 0.19, 1.0);
uniform vec4 rim_color : source_color = vec4(0.25, 0.36, 0.12, 1.0);
uniform float bob_speed : hint_range(0.2, 4.0) = 1.4;
uniform float bob_strength : hint_range(0.0, 0.1) = 0.022;

varying vec3 v_local_pos;

void vertex() {
	v_local_pos = VERTEX;
	vec3 inst_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float phase = inst_origin.x * 0.72 + inst_origin.z * 0.61;
	VERTEX.y += sin(TIME * bob_speed + phase) * bob_strength;
}

void fragment() {
	vec2 p = v_local_pos.xz;
	float r = length(p);
	float ang = atan(p.y, p.x);

	// Classic lily-pad V-notch opening on one side.
	if (abs(ang) < 0.24 && r > 0.05) {
		discard;
	}

	float vein_wave = pow(abs(cos(ang * 9.0)), 10.0) * smoothstep(0.04, 0.35, r);
	float rim_t = smoothstep(0.32, 0.44, r);
	vec3 col = mix(pad_color.rgb, vein_color.rgb, vein_wave * 0.65);
	col = mix(col, rim_color.rgb, rim_t * 0.55);

	ALBEDO = col;
	ROUGHNESS = 0.52;
	SPECULAR = 0.38;
}
