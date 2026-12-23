// Shared by prop.gdshader and prop_outline.gdshader: everything that is not a common unit
// (Guardian, bosses, cauldrons, trees, rocks). A character with a rig gets one matrix per part
// of its body (CharacterPose writes them).

#include "res://assets/shaders/model_common.gdshaderinc"

group_uniforms movement;
uniform float rigged = 0.0;
uniform mat4 bones[13];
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
	if (is_kind(kind, KIND_TAIL)) {
		v.x += weight * wind_amount * sin(time * wind_speed + phase);
		v.z += weight * wind_amount * 0.6 * cos(time * wind_speed * 0.8 + phase);
	} else if (is_kind(kind, KIND_FLAME)) {
		v = flame_wind(v, weight, phase, time, flame_sway);
	}
	return v;
}

// Turns a point (w = 1) or a direction (w = 0) with its part of the body.
vec3 rig_turn(vec3 v, float w, float part) {
	return rigged > 0.5 ? (bones[int(part)] * vec4(v, w)).xyz : v;
}
