// Sparks of golden light and bits of thread, one MultiMesh, turned to the camera.
//   COLOR = colour and brightness (a), INSTANCE_CUSTOM.x = angle, y = shape (0 star, 1 bit of thread,
//   2 tuft of stuffing)
shader_type spatial;
render_mode blend_premul_alpha, depth_draw_never, cull_disabled, unshaded, shadows_disabled, fog_disabled;

varying flat vec4 v_custom;

void vertex() {
	v_custom = INSTANCE_CUSTOM;
	float size = length(MODEL_MATRIX[0].xyz);
	float c = cos(INSTANCE_CUSTOM.x);
	float s = sin(INSTANCE_CUSTOM.x);
	vec2 at = mat2(vec2(c, s), vec2(-s, c)) * VERTEX.xy * size;
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0) + vec4(at, 0.0, 0.0));
}

void fragment() {
	vec2 q = abs(UV * 2.0 - 1.0);
	float light;
	if (v_custom.y < 0.5) {
		light = clamp(0.055 / (q.x + 0.02) * (1.0 - q.y) * 0.5, 0.0, 1.0) * (1.0 - q.y) + clamp(0.055 / (q.y + 0.02) * (1.0 - q.x) * 0.5, 0.0, 1.0) * (1.0 - q.x);
		light = clamp(light, 0.0, 1.0) + 0.5 * pow(clamp(1.0 - length(q), 0.0, 1.0), 2.0);
	} else {
		light = (1.0 - smoothstep(0.07, 0.14, abs(q.y - 0.1 * sin(UV.x * 6.0)))) * (1.0 - smoothstep(0.85, 1.0, q.x));
	}
	if (v_custom.y > 1.5) {
		// A tuft: three soft lumps, lit from above.
		vec2 c = UV * 2.0 - 1.0;
		float a = atan(c.y, c.x) + v_custom.x;
		float d = length(c) * (1.0 + 0.16 * cos(a * 3.0) + 0.08 * cos(a * 7.0));
		float inside = 1.0 - smoothstep(0.62, 0.72, d);
		vec2 lit = vec2(-0.25, -0.35);
		ALBEDO = COLOR.rgb * mix(1.0, 0.55, smoothstep(0.1, 0.95, length(c - lit))) * inside * COLOR.a;
		ALPHA = inside * COLOR.a;
		light = 0.0;
	} else {
	light *= COLOR.a;
	ALBEDO = mix(COLOR.rgb, vec3(1.0), clamp(light - 0.6, 0.0, 1.0)) * light;
	ALPHA = light * 0.4;
	}
}
