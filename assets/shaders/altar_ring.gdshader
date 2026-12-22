// Circle of an Altar da Mata: edge, faint fill and the work done as an arc plus a disc that
// grows from the centre. One quad per altar.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 ring_color : source_color = vec4(1.0, 0.85, 0.35, 1.0);
uniform float progress = 0.0;
uniform float radius_m = 2.6;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float px = fwidth(r);
	float inside = 1.0 - smoothstep(1.0 - px, 1.0, r);
	float thick = 0.12 / max(radius_m, 0.2);
	float edge = inside * smoothstep(1.0 - thick - px, 1.0 - thick, r);
	float angle = atan(p.x, -p.y) / 6.2831853 + 0.5;
	float arc = inside * step(fract(angle + 0.5), progress) * smoothstep(1.0 - thick * 3.0 - px, 1.0 - thick * 3.0, r);
	float dashes = step(0.5, fract(angle * 16.0 - TIME * 0.35));
	float fill = 1.0 - smoothstep(progress - px, progress + px, r);
	float alpha = inside * 0.1 + fill * 0.16 * step(0.001, progress);
	alpha = max(alpha, edge * mix(0.45, 0.9, dashes));
	alpha = max(alpha, arc * 0.95);
	ALBEDO = mix(ring_color.rgb, vec3(1.0, 0.97, 0.85), arc * 0.6);
	ALPHA = alpha;
}
