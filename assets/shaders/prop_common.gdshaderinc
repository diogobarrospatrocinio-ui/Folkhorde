// Shared by prop.gdshader and prop_outline.gdshader: everything that is not a common unit
// (Guardian, bosses, cauldrons, trees, rocks). ModelLook writes the walk values.

#include "res://assets/shaders/model_common.gdshaderinc"

group_uniforms movement;
// Written by ModelLook: steps taken (radians) and how much it is walking (0..1).
uniform float walk_phase = 0.0;
uniform float walk_amount = 0.0;
uniform float hop_height = 0.0;
uniform float sway_amount = 0.0;
uniform float lean_amount = 0.0;
uniform float breathe_amount = 0.0;
uniform float leg_swing = 0.0;
uniform float flame_sway = 0.08;
// Parts that hang in the wind (leaves, hair, skirts).
uniform float wind_amount = 0.1;
uniform float wind_speed = 1.6;
group_uniforms;

#ifdef IN_FRONT
// Squeezes the depth of the model into the slice nearest to the camera: it covers everything
// else and still hides its own back.
vec4 pull_forward(vec4 clip) {
	clip.z = mix(clip.z, clip.w, 0.9);
	return clip;
}
#endif

vec3 prop_animate(vec3 v, float kind, float weight, vec3 world_origin, float time) {
	float phase = world_origin.x * 0.7 + world_origin.z * 0.9;
	float step_wave = sin(walk_phase);
	if (is_kind(kind, KIND_LEG)) {
		v.z += weight * leg_swing * step_wave * walk_amount;
		v.y += max(weight * cos(walk_phase), 0.0) * leg_swing * 0.4 * walk_amount;
	} else if (is_kind(kind, KIND_WING)) {
		// Arms swing against the legs, and move a little on their own.
		v.z -= weight * leg_swing * step_wave * walk_amount * 0.8;
		v.y += abs(weight) * breathe_amount * 2.0 * sin(time * 2.0);
	} else if (is_kind(kind, KIND_TAIL)) {
		v.x += weight * wind_amount * sin(time * wind_speed + phase);
		v.z += weight * wind_amount * 0.6 * cos(time * wind_speed * 0.8 + phase);
	} else if (is_kind(kind, KIND_FLAME)) {
		v = flame_wind(v, weight, phase, time, flame_sway);
	}
	v.x += v.y * sway_amount * step_wave * walk_amount;
	v.z -= v.y * lean_amount * walk_amount;
	v.y = v.y * (1.0 + breathe_amount * sin(time * 2.0) * (1.0 - walk_amount)) + abs(step_wave) * hop_height * walk_amount;
	return v;
}
