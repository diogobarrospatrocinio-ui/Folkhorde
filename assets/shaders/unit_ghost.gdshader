// The spirits that answer an Oferenda (ActionSystem): the creature in its own colours, made of
// light, with a bright edge and a tail of light behind. No ground shadow, no crown.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_always, fog_disabled;

#include "res://assets/shaders/model_common.gdshaderinc"

uniform vec4 ghost_color : source_color = vec4(1.0, 0.82, 0.35, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 1.0;
uniform float own_color : hint_range(0.0, 1.0) = 0.45;
uniform float flame_sway = 0.08;

varying float v_top;
varying vec4 v_paint;
varying float v_glow;

void vertex() {
	float kind = floor(UV.x + 0.5);
	v_paint = CUSTOM0;
	v_glow = 0.0;
	if (is_kind(kind, KIND_SHADOW) || is_kind(kind, KIND_CROWN) || is_kind(kind, KIND_BLOOM)) {
		VERTEX = vec3(0.0);
	} else if (is_kind(kind, KIND_FLAME)) {
		VERTEX = flame_wind(VERTEX, UV.y, MODEL_MATRIX[3].x, TIME, flame_sway);
		v_glow = 1.0;
	} else if (is_kind(kind, KIND_EYE) || is_kind(kind, KIND_GLOW)) {
		v_glow = 1.0;
	}
	v_top = NORMAL.y;
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 1.7);
	vec3 body = mix(ghost_color.rgb, v_paint.rgb, own_color * v_paint.a) * (0.62 + 0.38 * v_top);
	ALBEDO = mix(body, mix(ghost_color.rgb, vec3(1.0, 1.0, 0.85), 0.5), clamp(rim + v_glow, 0.0, 1.0) * 0.8);
	ALPHA = clamp(0.68 + rim * 0.32, 0.0, 1.0) * strength;
}
