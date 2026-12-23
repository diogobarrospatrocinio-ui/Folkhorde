// Tornado of the Sacis (ActionSystem): a cone of thin ribbons of wind and leaves.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.88, 0.5, 1.0);
uniform vec4 leaf_color : source_color = vec4(0.62, 0.84, 0.36, 1.0);

void vertex() {
	float h = UV.y;
	VERTEX.x += sin(TIME * 5.0 + h * 5.0) * 0.12;
	VERTEX.z += cos(TIME * 4.0 + h * 6.0) * 0.12;
}

float ribbon(float x, float width) {
	float d = abs(fract(x) - 0.5) * 2.0;
	return smoothstep(1.0 - width, 1.0 - width * 0.4, d);
}

void fragment() {
	// Thin bands with almost nothing between them: the horde under it must stay readable (Etapa 10).
	float wide = ribbon(UV.x * 3.0 + UV.y * 2.5 - TIME * 2.4, 0.42);
	float thin = ribbon(UV.x * 5.0 + UV.y * 5.5 - TIME * 3.7, 0.2);
	// Leaves carried around: small dashes on a third set of bands.
	vec2 cell = vec2(UV.x * 9.0 - TIME * 4.6, UV.y * 6.0 + UV.x * 6.0);
	vec2 inside = fract(cell) - 0.5;
	float pick = step(0.72, fract(sin(dot(floor(cell - vec2(0.0, 0.0)), vec2(1.0, 7.31))) * 43.7));
	float leaf = pick * (1.0 - smoothstep(0.55, 0.75, length(inside * vec2(2.2, 4.4))));
	float ends = smoothstep(0.0, 0.15, UV.y) * (1.0 - smoothstep(0.9, 1.0, UV.y));
	ALBEDO = mix(mix(color.rgb * 0.9, vec3(1.0), thin * 0.7), leaf_color.rgb, leaf);
	ALPHA = clamp(0.04 + 0.5 * wide + 0.75 * thin + 0.95 * leaf, 0.0, 0.9) * ends;
}
