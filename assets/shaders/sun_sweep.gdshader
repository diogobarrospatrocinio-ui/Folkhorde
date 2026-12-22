// The morning light that crosses the arena (SunSweep): a bright front with a warm glow behind.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;

uniform vec3 light_color : source_color = vec3(1.0, 0.78, 0.36);
// Metres along `direction` (x, z) that the light has already covered.
uniform float front = 0.0;
uniform vec2 direction = vec2(0.0, 1.0);
uniform float fade = 1.0;

varying vec2 v_ground;

void vertex() {
	v_ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 across_dir = vec2(-direction.y, direction.x);
	float across = dot(v_ground, across_dir);
	float ahead = front - dot(v_ground, direction) + sin(across * 0.45) * 0.5;
	float crest = exp(-abs(ahead) * 0.75) * step(-1.2, ahead);
	float glow = step(0.0, ahead) * (0.1 + 0.42 * exp(-max(ahead, 0.0) * 0.12));
	// Shafts of light, slightly uneven.
	float shafts = 0.75 + 0.25 * sin(across * 1.3) * sin(across * 0.37 + 1.7);
	ALBEDO = mix(light_color, vec3(1.0, 0.97, 0.85), crest);
	ALPHA = clamp((crest * 0.95 + glow * shafts) * fade, 0.0, 1.0);
}
