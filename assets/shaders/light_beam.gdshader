// Column of light over an altar or an Elite Dourada, fading upwards. Seen from afar.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform vec4 beam_color : source_color = vec4(1.0, 0.85, 0.35, 1.0);
uniform float strength = 0.5;

void fragment() {
	float up = 1.0 - UV.y * 2.0;
	// CylinderMesh: the side uses the top half of the UV, v = 0 at the top.
	float height = clamp(up, 0.0, 1.0);
	float side = pow(clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0), 1.5);
	// Starts over the head of whatever stands in it, so its colours stay readable.
	float fade = pow(1.0 - height, 1.6) * smoothstep(0.04, 0.24, height);
	ALBEDO = beam_color.rgb;
	ALPHA = clamp(strength * fade * side * (0.85 + 0.15 * sin(TIME * 3.0 - height * 9.0)), 0.0, 1.0);
}
