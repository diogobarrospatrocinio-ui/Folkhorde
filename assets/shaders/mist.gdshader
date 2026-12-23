// Low mist between the trees (never inside the clearing): flat sheets, one mesh.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform sampler2D noise_tile : repeat_enable, filter_linear_mipmap;
uniform vec3 mist_color : source_color = vec3(0.4, 0.56, 0.6);
uniform float amount = 0.5;

varying vec2 ground;

void vertex() {
	ground = VERTEX.xz;
}

void fragment() {
	float a = texture(noise_tile, ground / 23.0 + vec2(TIME * 0.011, -TIME * 0.006)).r;
	float b = texture(noise_tile, ground / 11.0 - vec2(TIME * 0.016, TIME * 0.005)).g;
	// UV = 0..1 over the sheet: it fades at its borders.
	vec2 border = smoothstep(vec2(0.0), vec2(0.3), UV) * smoothstep(vec2(0.0), vec2(0.3), 1.0 - UV);
	ALBEDO = mist_color;
	ALPHA = clamp(smoothstep(0.2, 0.8, a * 0.6 + b * 0.5) * border.x * border.y * amount, 0.0, 1.0);
}
