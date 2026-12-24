// The little things lost on the floor, joined in sectors by ArenaScenery. Per vertex:
//   UV, CUSTOM0 = as in model_common.gdshaderinc (CUSTOM0.a = how glossy it is)
//   COLOR       = tint of the copy, a = 1 / height up to which it is darker (in tenths)
//   UV2         = where the copy stands (x, z)
shader_type spatial;
render_mode cull_disabled, unshaded, shadows_disabled, fog_disabled;

#include "res://assets/brinquedos/shaders/night.gdshaderinc"

uniform float foot_shade = 0.7;

varying vec4 v_paint;
varying float v_shade;
varying vec3 v_world;

void vertex() {
	v_paint = vec4(CUSTOM0.rgb * COLOR.rgb * 2.0, CUSTOM0.a);
	v_shade = clamp(VERTEX.y * COLOR.a * 10.0, 0.0, 1.0);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 to_eye = normalize(CAMERA_POSITION_WORLD - v_world);
	vec3 n = normalize(cross(dFdx(v_world), dFdy(v_world)));
	n = dot(n, to_eye) < 0.0 ? -n : n;
	ALBEDO = night(v_paint.rgb, n, v_world, to_eye, v_paint.a, mix(foot_shade, 1.0, v_shade));
}
