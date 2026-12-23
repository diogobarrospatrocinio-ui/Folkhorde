// Body of prop_outline.gdshader and guardian_outline.gdshader: inverted hull.

#include "res://assets/shaders/prop_common.gdshaderinc"

uniform vec4 outline_color : source_color = vec4(0.05, 0.03, 0.08, 1.0);
// Thickness in metres seen from near_distance; it grows with the distance, so it keeps the
// same width on the screen.
uniform float outline_width = 0.035;
uniform float near_distance = 16.0;

void vertex() {
	float kind = kind_of(UV.x);
	if (is_kind(kind, KIND_SHADOW) || is_kind(kind, KIND_EYE)) {
		VERTEX = vec3(0.0);
	} else {
		float width = outline_width * clamp(length(MODELVIEW_MATRIX[3].xyz) / near_distance, 0.8, 2.2) / max(length(MODEL_MATRIX[1].xyz), 0.001);
		VERTEX = rig_turn(prop_animate(VERTEX + NORMAL * width, kind, UV.y, MODEL_MATRIX[3].xyz, TIME), 1.0, part_of(UV.x));
	}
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
