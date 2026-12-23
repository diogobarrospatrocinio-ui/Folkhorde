// Outline of a unique toy (inverted hull).
#include "res://assets/brinquedos/shaders/toy_character.gdshaderinc"

uniform vec4 outline_color : source_color = vec4(1.0, 0.96, 0.86, 1.0);
// Metres seen from near_distance; it keeps the same width on the screen from further away.
uniform float outline_width = 0.03;
uniform float near_distance = 16.0;

void vertex() {
	float width = outline_width * clamp(length(MODELVIEW_MATRIX[3].xyz) / near_distance, 0.35, 2.2) / max(length(MODEL_MATRIX[1].xyz), 0.001);
	bool skip = UV.y > 0.5 || is_stuff(CUSTOM1.a, GLOW) || is_stuff(CUSTOM1.a, LINING);
	VERTEX = skip ? vec3(0.0) : bone_turn(VERTEX, 1.0, CUSTOM1) + normalize(bone_turn(NORMAL, 0.0, CUSTOM1)) * width;
#ifdef IN_FRONT
	POSITION = pull_forward(PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
#endif
}

void fragment() {
	ALBEDO = outline_color.rgb;
#ifdef IN_FRONT
	ALPHA = 1.0;
#endif
}
