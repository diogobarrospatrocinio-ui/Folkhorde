// Cheap light and shade without lights: a flat disc or a panel whose shape is painted here.
//   mode 0 = soft dark shadow under a unique toy, 1 = beam of the moon in the air (only where the
//   window lets it through), 2 = mark of an attack on the ground
shader_type spatial;
render_mode blend_premul_alpha, depth_draw_never, cull_disabled, unshaded, shadows_disabled, fog_disabled;

#include "res://assets/brinquedos/shaders/night.gdshaderinc"

uniform int mode = 0;
uniform vec4 tint : source_color = vec4(1.0);
uniform float strength = 1.0;
// How much of the attack is loaded (0..1).
uniform float loaded = 0.5;

varying vec3 v_world;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float r = length(q);
	if (mode == 0) {
		ALBEDO = vec3(0.0);
		ALPHA = pow(clamp(1.0 - r, 0.0, 1.0), 0.8) * strength;
	} else if (mode == 1) {
		float side = smoothstep(0.0, 0.2, UV.x) * smoothstep(1.0, 0.8, UV.x);
		float dust = 0.65 + 0.35 * soft_noise(v_world.xy * 0.5 + v_world.z * 0.3 + TIME * 0.1);
		float up = smoothstep(0.0, 7.0, v_world.y) * 0.75 + 0.25;
		ALBEDO = window_color() * window_light(v_world) * strength * (1.0 + 2.2 * night_sun) * dust * side * up;
		ALPHA = 0.0;
	} else {
		float pixel = fwidth(r);
		float ring = 1.0 - smoothstep(0.02, 0.02 + pixel * 1.5, abs(r - 0.965));
		float fill = 1.0 - smoothstep(loaded - pixel, loaded + pixel, r);
		float a = atan(q.y, q.x);
		float spokes = smoothstep(0.55, 0.75, sin(a * 24.0 + r * 9.0 - TIME * 2.0));
		float body = step(r, 0.98) * (0.2 + 0.25 * fill + 0.1 * spokes * fill);
		float alpha = clamp(max(ring, body), 0.0, 1.0) * strength;
		ALBEDO = mix(tint.rgb, vec3(1.0, 0.9, 1.0), ring * 0.55) * alpha;
		ALPHA = alpha * 0.85;
	}
}
