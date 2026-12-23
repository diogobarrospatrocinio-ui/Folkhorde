// Tornado of the Sacis (ActionSystem): a cone with swirling stripes.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.88, 0.5, 1.0);

void vertex() {
	float h = UV.y;
	VERTEX.x += sin(TIME * 5.0 + h * 5.0) * 0.12;
	VERTEX.z += cos(TIME * 4.0 + h * 6.0) * 0.12;
}

void fragment() {
	float stripe = 0.5 + 0.5 * sin((UV.x * 3.0 + UV.y * 2.5 - TIME * 2.4) * 6.2831853);
	// Thin bands with almost nothing between them: the horde under it must stay readable (Etapa 10).
	ALBEDO = mix(color.rgb * 0.75, vec3(1.0), stripe * 0.35);
	ALPHA = (0.03 + 0.4 * smoothstep(0.72, 0.97, stripe)) * smoothstep(0.0, 0.15, UV.y) * (1.0 - smoothstep(0.9, 1.0, UV.y));
}
