// Rays of the rising sun over the whole screen, from the top (JuiceOverlay, victory).
shader_type canvas_item;
render_mode blend_add, unshaded;

uniform vec3 sun_color : source_color = vec3(1.0, 0.72, 0.32);
uniform float amount : hint_range(0.0, 1.0) = 0.0;
// Width of the screen divided by its height.
uniform float aspect = 1.777;

void fragment() {
	vec2 p = vec2((UV.x - 0.5) * aspect, UV.y + 0.12);
	float angle = atan(p.x, p.y);
	float far = length(p);
	float rays = 0.5 + 0.5 * sin(angle * 17.0 + TIME * 0.35);
	rays *= 0.5 + 0.5 * sin(angle * 7.0 - TIME * 0.22 + 1.3);
	float disc = 1.0 - smoothstep(0.0, 0.55, far);
	float light = disc * 0.75 + rays * 0.34 * (1.0 - smoothstep(0.1, 1.25, far));
	COLOR = vec4(mix(sun_color, vec3(1.0, 0.95, 0.78), disc), clamp(light * amount, 0.0, 1.0));
}
