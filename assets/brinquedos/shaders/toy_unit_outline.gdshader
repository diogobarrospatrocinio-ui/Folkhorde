// Outline of the toys (inverted hull, next pass). Allies: a thin golden line. Enemies: a thin
// dark one, that only separates them; inside the light of the sock (convertible) it is pale.
shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled, fog_disabled;

#include "res://assets/brinquedos/shaders/toy_unit.gdshaderinc"

uniform vec4 ally_color : source_color = vec4(1.0, 0.77, 0.28, 1.0);
uniform vec4 enemy_line : source_color = vec4(0.09, 0.05, 0.15, 1.0);
uniform vec4 convertible_line : source_color = vec4(0.93, 0.8, 1.0, 1.0);
uniform float ally_width = 0.026;
uniform float enemy_width = 0.022;
uniform float near_distance = 16.0;

varying flat float v_state;

void vertex() {
	float kind = floor(UV.x + 0.5);
	v_state = unit_state(INSTANCE_CUSTOM, MODEL_MATRIX[3].xyz);
	if (is_kind(kind, KIND_SHADOW) || is_kind(kind, KIND_EYE) || is_kind(kind, KIND_PUPIL)) {
		VERTEX = vec3(0.0);
	} else {
		float width = (v_state < 0.5 ? ally_width : enemy_width) * clamp(length(MODELVIEW_MATRIX[3].xyz) / near_distance, 0.45, v_state < 0.5 ? 1.5 : 1.8);
		VERTEX = toy_animate(VERTEX + NORMAL * width, kind, UV.y, INSTANCE_CUSTOM, TIME);
	}
}

void fragment() {
	ALBEDO = v_state < 0.5 ? ally_color.rgb : (v_state < 1.5 ? convertible_line.rgb : enemy_line.rgb);
}
