// Mark on the ground under the Guardian: a bright ring with four ticks that turns slowly. It is
// drawn over the horde (Etapa 8: the Guardian is always found at a glance).
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;

uniform vec4 marker_color : source_color = vec4(0.62, 0.98, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(0.02, 0.1, 0.16, 1.0);
uniform float turn_speed = 0.7;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float px = fwidth(r);
	float angle = atan(p.y, p.x) + TIME * turn_speed;
	// Four arcs with a gap between them.
	float gap = smoothstep(0.1, 0.16, abs(fract(angle / 6.2831853 * 4.0) - 0.5) * 2.0);
	float ring = smoothstep(0.78 - px, 0.78 + px, r) * (1.0 - smoothstep(0.9 - px, 0.9 + px, r)) * gap;
	float dark = smoothstep(0.7 - px, 0.7 + px, r) * (1.0 - smoothstep(0.98 - px, 0.98 + px, r)) * gap;
	float glow = (1.0 - smoothstep(0.0, 0.85, r)) * 0.28;
	ALBEDO = mix(mix(marker_color.rgb, rim_color.rgb, dark), marker_color.rgb, ring);
	ALPHA = max(max(ring, dark * 0.55), glow);
}
