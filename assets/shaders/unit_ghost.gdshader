// See-through copy of a unit model in one colour (the ghosts of the Offerings): no ground
// shadow, no crown of the veterans.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;

#include "res://assets/shaders/model_common.gdshaderinc"

uniform vec4 ghost_color : source_color = vec4(1.0, 0.82, 0.35, 0.55);
uniform float flame_sway = 0.08;

varying float v_shade;

void vertex() {
	float kind = floor(UV.x + 0.5);
	if (is_kind(kind, KIND_SHADOW) || is_kind(kind, KIND_CROWN) || is_kind(kind, KIND_BLOOM)) {
		VERTEX = vec3(0.0);
	} else if (is_kind(kind, KIND_FLAME)) {
		VERTEX = flame_wind(VERTEX, UV.y, MODEL_MATRIX[3].x, TIME, flame_sway);
	}
	// The smooth normal gives a little volume to the flat colour.
	v_shade = 0.75 + 0.25 * NORMAL.y;
}

void fragment() {
	ALBEDO = ghost_color.rgb * v_shade;
	ALPHA = ghost_color.a;
}
