// Next pass of the unit material: an outline (inverted hull) around enemies only.
// Outside the Aura de Luz it is thin and grey; inside it is thick, pulsing and gold, so a
// convertible enemy (purple + gold outline) never looks like an ally (gold all over), even in
// the middle of the crowd. Allies collapse to a point and draw nothing here.
shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;

#include "res://assets/shaders/unit_common.gdshaderinc"

uniform vec4 convertible_outline_color : source_color = vec4(1.0, 0.82, 0.25, 1.0);
uniform vec4 outside_outline_color : source_color = vec4(0.55, 0.55, 0.6, 1.0);
// Outline thickness as a fraction of the unit size.
uniform float convertible_outline_scale = 0.24;
uniform float outside_outline_scale = 0.1;
uniform float outline_pulse = 0.25;
// Enemy elites get a purple outline (inside the aura the gold one still wins: it converts).
uniform vec4 elite_color : source_color = vec4(0.75, 0.25, 1.0, 1.0);
uniform float elite_outline_scale = 0.16;

varying float v_state;
varying float v_elite;

void vertex() {
	v_state = unit_state(INSTANCE_CUSTOM, MODEL_MATRIX[3].xyz);
	v_elite = unit_is_elite(INSTANCE_CUSTOM);
	if (v_elite > 0.5 && v_state > 1.5) {
		float pulse = 1.0 + outline_pulse * (0.5 + 0.5 * sin(TIME * 4.0));
		VERTEX = unit_animate(VERTEX * (1.0 + elite_outline_scale * pulse), INSTANCE_CUSTOM, TIME);
	} else if (v_state > 0.5 && v_state < 1.5) {
		float pulse = 1.0 + outline_pulse * (0.5 + 0.5 * sin(TIME * 6.0));
		VERTEX = unit_animate(VERTEX * (1.0 + convertible_outline_scale * pulse), INSTANCE_CUSTOM, TIME);
	} else if (v_state > 1.5) {
		VERTEX = unit_animate(VERTEX * (1.0 + outside_outline_scale), INSTANCE_CUSTOM, TIME);
	} else {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	vec3 outside = v_elite > 0.5 ? elite_color.rgb : outside_outline_color.rgb;
	ALBEDO = v_state < 1.5 ? convertible_outline_color.rgb : outside;
}
