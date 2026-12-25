// What the weapons throw (WeaponProps): needles, pins, buttons, bubbles... One MultiMesh per
// shape. COLOR multiplies the white parts; everything else keeps its own paint. Over the horde
// and under the marks of the attacks.
shader_type spatial;
render_mode depth_draw_always, cull_disabled, unshaded, shadows_disabled, fog_disabled;
#define IN_FRONT
#include "res://assets/brinquedos/shaders/toy_character.gdshaderinc"

varying vec3 v_paint;
varying vec3 v_world;
varying flat float v_glow;

void vertex() {
	bool white = min(CUSTOM0.r, min(CUSTOM0.g, CUSTOM0.b)) > 0.985;
	v_paint = white ? COLOR.rgb : CUSTOM0.rgb;
	v_glow = is_stuff(CUSTOM1.a, GLOW) ? 1.0 : 0.0;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	POSITION = pull_forward(PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
}

void fragment() {
	vec3 n = normalize(FRONT_FACING ? NORMAL : -NORMAL);
	vec3 world_n = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);
	vec3 to_eye = normalize(CAMERA_POSITION_WORLD - v_world);
	vec3 color = night(v_paint, world_n, v_world, to_eye, 0.9, 1.0);
	// A dark edge, so that it stands out against the light parts of the floor.
	float edge = 1.0 - smoothstep(0.12, 0.42, dot(n, VIEW));
	color = max(color * 1.2, v_paint * 0.78);
	ALBEDO = mix(mix(color, v_paint * 0.18, edge * 0.8), v_paint * 1.2, v_glow);
	ALPHA = 1.0;
}
