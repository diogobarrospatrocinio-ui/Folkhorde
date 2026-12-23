// The scenery joined in sectors by ArenaScenery (trees, flowers, ruins). Per vertex:
//   UV, CUSTOM0 = as in model_common.gdshaderinc
//   COLOR       = tint of the copy, a = 1 / height up to which it is darker (in tenths)
//   UV2         = where the copy stands (x, z): the phase of the wind
shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert, shadows_disabled;

#include "res://assets/shaders/model_common.gdshaderinc"

uniform float wind_amount = 0.12;
uniform float wind_speed = 1.6;
uniform float foot_shade = 0.55;
uniform float emission_amount = 0.1;
// Light that falls on the top of the leaves.
uniform float top_light = 0.32;
uniform float glow_amount = 1.0;

varying vec3 v_paint;
varying flat float v_kind;
varying float v_shade;
varying flat vec2 v_root;

void vertex() {
	v_kind = floor(UV.x + 0.5);
	v_paint = CUSTOM0.rgb * COLOR.rgb * 2.0;
	v_root = UV2;
	v_shade = clamp(VERTEX.y * COLOR.a * 10.0, 0.0, 1.0);
	if (is_kind(v_kind, KIND_TAIL)) {
		float phase = UV2.x * 0.7 + UV2.y * 0.9;
		// A gust crosses the whole forest now and then.
		float gust = 0.65 + 0.35 * sin(TIME * 0.45 + (UV2.x + UV2.y) * 0.06);
		VERTEX.x += UV.y * wind_amount * gust * sin(TIME * wind_speed + phase);
		VERTEX.z += UV.y * wind_amount * gust * 0.6 * cos(TIME * wind_speed * 0.8 + phase);
	}
}

void fragment() {
	vec3 normal = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = dot(normal, VIEW) < 0.0 ? -normal : normal;
	if (is_kind(v_kind, KIND_GLOW)) {
		ALBEDO = v_paint * 0.4;
		EMISSION = v_paint * glow_amount;
	} else {
		float up = clamp(dot(NORMAL, normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz)), 0.0, 1.0);
		// Each face has its own shade: leaves, not plastic.
		vec3 world = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
		float face = sin(dot(world, vec3(9.0, 5.0, 13.0)) + v_root.x + v_root.y);
		ALBEDO = v_paint * mix(foot_shade, 1.0, v_shade) * (1.0 + top_light * (up - 0.5) + 0.09 * face);
		EMISSION = ALBEDO * emission_amount;
	}
}
