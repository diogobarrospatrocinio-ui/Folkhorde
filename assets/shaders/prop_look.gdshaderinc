// Body of prop.gdshader and guardian.gdshader (the same look; the Guardian is drawn in front of
// the horde).

#include "res://assets/shaders/prop_common.gdshaderinc"

group_uniforms look;
// Team colour poured over the paint (a boss that joined the legion turns gold).
uniform vec4 tint_color : source_color = vec4(1.0, 0.72, 0.2, 1.0);
uniform float tint_amount = 0.0;
// 1 = only over the purple and magenta parts: the natural colours come back, the teeth stay white.
uniform float tint_purple_only = 0.0;
uniform float emission_amount = 0.1;
uniform vec4 eye_color : source_color = vec4(1.0, 0.85, 0.2, 1.0);
uniform float eye_glow = 2.0;
uniform float fire_glow = 1.0;
uniform vec4 fire_color : source_color = vec4(1.0, 0.7, 0.2, 1.0);
uniform float fire_color_amount = 0.0;
// Extra light over everything (fury).
uniform vec4 aura_color : source_color = vec4(1.0, 0.2, 0.1, 1.0);
uniform float aura_amount = 0.0;
uniform float flash = 0.0;
// Darkening near the ground, up to shade_height metres.
uniform float foot_shade = 0.7;
uniform float shade_height = 2.0;
group_uniforms;

varying vec4 v_paint;
varying vec3 v_color;
varying flat float v_kind;
varying float v_height;

void vertex() {
	v_kind = kind_of(UV.x);
	v_paint = CUSTOM0;
	v_color = COLOR.rgb;
	v_height = VERTEX.y;
	if (is_kind(v_kind, KIND_SHADOW)) {
		VERTEX.y = (0.02 - MODEL_MATRIX[3].y) / max(length(MODEL_MATRIX[1].xyz), 0.001);
	} else {
		VERTEX = rig_turn(prop_animate(VERTEX, v_kind, UV.y, MODEL_MATRIX[3].xyz, TIME), 1.0, part_of(UV.x));
		NORMAL = rig_turn(NORMAL, 0.0, part_of(UV.x));
	}
#ifdef IN_FRONT
	POSITION = pull_forward(PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
#endif
}

void fragment() {
	vec3 smooth_normal = normalize(NORMAL);
	vec3 flat_normal = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = dot(flat_normal, VIEW) < 0.0 ? -flat_normal : flat_normal;
	if (is_kind(v_kind, KIND_SHADOW)) {
		ALBEDO = v_paint.rgb;
	} else {
		bool fire = is_kind(v_kind, KIND_FLAME) || is_kind(v_kind, KIND_GLOW);
		vec3 paint = v_paint.rgb * v_color;
		float light = dot(paint, vec3(0.3, 0.59, 0.11));
		vec3 albedo = mix(paint, tint_color.rgb * (0.35 + 1.3 * light), tint_amount * mix(1.0, clamp((min(paint.r, paint.b) - paint.g) * 9.0, 0.0, 1.0), tint_purple_only));
		albedo *= mix(foot_shade, 1.05, clamp(v_height / shade_height, 0.0, 1.0));
		vec3 emission = albedo * emission_amount;
		if (fire) {
			vec3 hot = mix(paint, fire_color.rgb, fire_color_amount);
			albedo = hot * 0.25;
			emission = hot * fire_glow;
		} else if (is_kind(v_kind, KIND_EYE)) {
			albedo = eye_color.rgb;
			emission = eye_color.rgb * eye_glow;
		}
		float rim = pow(1.0 - clamp(dot(smooth_normal, VIEW), 0.0, 1.0), 2.0);
		emission += aura_color.rgb * aura_amount * rim;
		ALBEDO = mix(albedo, vec3(1.0), flash * 0.7);
		EMISSION = emission + vec3(flash * 0.8);
	}
#ifdef IN_FRONT
	ALPHA = 1.0;
#endif
}
