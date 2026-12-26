// Next pass of the unit material: the outline (inverted hull: the model pushed out along its
// smooth normals, seen from inside). Allies: a thin steady golden line around their natural
// colours. Enemies outside the Aura de Luz:
// pale lilac. Inside it: thick, pulsing and gold around a purple body, so a convertible enemy
// never looks like an ally, even in the middle of the crowd.
shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled, fog_disabled;

#include "res://assets/brinquedos/shaders/toy_unit.gdshaderinc"

uniform vec4 ally_outline_color : source_color = vec4(0.98, 0.7, 0.2, 1.0);
uniform vec4 convertible_outline_color : source_color = vec4(1.0, 0.82, 0.25, 1.0);
uniform vec4 outside_outline_color : source_color = vec4(0.84, 0.74, 1.0, 1.0);
// Enemy elites get a purple outline (inside the aura the gold one still wins: it converts).
uniform vec4 elite_color : source_color = vec4(0.75, 0.25, 1.0, 1.0);
// Hunters: a wide, fast pulsing red outline (gold inside the aura, like the others).
uniform vec4 hunter_color : source_color = vec4(1.0, 0.2, 0.12, 1.0);
uniform float hunter_width = 0.06;
// Thickness in metres seen from near_distance; further away it grows with the distance, so
// it keeps the same width on the screen.
uniform float ally_width = 0.027;
// From afar the line of the allies grows less: hundreds of lines would melt into a yellow mass.
uniform float ally_far_growth = 1.3;
uniform float outside_width = 0.03;
uniform float convertible_width = 0.06;
uniform float elite_width = 0.045;
uniform float near_distance = 16.0;
uniform float outline_pulse = 0.3;
uniform float ally_far_shade = 0.82;

varying flat float v_state;
varying flat float v_elite;
varying flat float v_hunter;
varying flat float v_golden;
varying flat float v_far;
varying flat float v_hidden;

void vertex() {
	v_far = clamp(length(MODELVIEW_MATRIX[3].xyz) / near_distance - 1.0, 0.0, 1.0);
	v_hidden = unit_in_front(INSTANCE_CUSTOM, MODEL_MATRIX[3].xyz);
	float kind = floor(UV.x + 0.5);
	v_state = unit_state(INSTANCE_CUSTOM, MODEL_MATRIX[3].xyz);
	v_elite = unit_is_elite(INSTANCE_CUSTOM);
	v_hunter = unit_is_hunter(INSTANCE_CUSTOM);
	v_golden = unit_is_golden(INSTANCE_CUSTOM);
	if (is_kind(kind, KIND_SHADOW) || is_kind(kind, KIND_EYE) || is_kind(kind, KIND_PUPIL) || is_kind(kind, KIND_CROWN) || is_kind(kind, KIND_BLOOM)) {
		VERTEX = vec3(0.0);
	} else {
		float width = ally_width * (1.0 + 0.16 * march);
		if (v_elite > 0.5 && v_state > 1.5) {
			width = elite_width * (1.0 + outline_pulse * sin(TIME * 4.0));
		} else if (v_hunter > 0.5 && v_state > 1.5) {
			width = hunter_width * (1.0 + outline_pulse * sin(TIME * 9.0));
		} else if (v_state > 0.5 && v_state < 1.5) {
			width = convertible_width * (1.0 + outline_pulse * sin(TIME * 6.0));
		} else if (v_state > 1.5) {
			width = outside_width;
		}
		width *= clamp(length(MODELVIEW_MATRIX[3].xyz) / near_distance, 0.8, v_state < 0.5 ? ally_far_growth : 2.2);
		VERTEX = toy_animate(VERTEX + NORMAL * width, kind, UV.y, INSTANCE_CUSTOM, TIME);
	}
}

void fragment() {
	if (left_out(v_hidden, FRAGCOORD.xy)) {
		discard;
	}
	vec3 outside = v_elite > 0.5 ? elite_color.rgb : (v_hunter > 0.5 ? hunter_color.rgb : outside_outline_color.rgb);
	if (v_golden > 0.5) {
		outside = vec3(1.0, 0.97, 0.75);
	}
	// From far away a full horde is a wall of outlines: the gold gets darker, so that the lines
	// separate the creatures instead of joining them.
	vec3 ally = ally_outline_color.rgb * mix(1.0, ally_far_shade, v_far);
	// A livelier line for each post.
	ally = mix(ally, vec3(1.0, 0.93, 0.42), 0.27 * march);
	ALBEDO = v_state < 0.5 ? ally : (v_state < 1.5 ? convertible_outline_color.rgb : outside);
}
