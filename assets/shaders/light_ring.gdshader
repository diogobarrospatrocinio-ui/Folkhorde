// The ring of a LightBurst: a bright border that opens over the ground and fades.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;

uniform vec4 ring_color : source_color = vec4(1.0, 0.85, 0.4, 1.0);
uniform float progress : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float d = length(UV * 2.0 - 1.0);
	float border = smoothstep(0.72, 0.93, d) * (1.0 - smoothstep(0.95, 1.0, d));
	float inside = (1.0 - smoothstep(0.0, 0.95, d)) * 0.25;
	float left = 1.0 - progress;
	ALBEDO = ring_color.rgb;
	ALPHA = clamp((border * 0.9 + inside) * left * left * 1.2, 0.0, 1.0);
}
