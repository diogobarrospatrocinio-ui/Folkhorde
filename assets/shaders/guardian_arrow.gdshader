// The arrow over the sock when her crew is big. It always faces the camera, keeps its size on the
// screen and is drawn over everything.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;

uniform vec4 arrow_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(0.05, 0.09, 0.2, 1.0);
// Half of its side, for each metre between it and the camera.
uniform float size = 0.027;
uniform float amount = 1.0;

void vertex() {
	vec4 at = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	float side = size * -at.z * amount;
	at.xy += VERTEX.xy * side;
	at.y += side * (1.35 + 0.28 * sin(TIME * 5.0));
	POSITION = PROJECTION_MATRIX * at;
}

// Distance to a triangle that points down.
float arrow(vec2 p) {
	p.y = -p.y;
	float top = p.y - 0.42;
	float side = dot(vec2(abs(p.x), p.y), normalize(vec2(0.95, -0.62))) - 0.32;
	return max(top, side);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = arrow(p);
	float px = max(fwidth(d), 0.001);
	float inside = 1.0 - smoothstep(-px, px, d);
	float rim = 1.0 - smoothstep(-px, px, d - 0.17);
	ALBEDO = mix(rim_color.rgb, arrow_color.rgb, inside);
	ALPHA = rim;
}
