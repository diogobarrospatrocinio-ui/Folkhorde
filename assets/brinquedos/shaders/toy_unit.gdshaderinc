// Movement of the toys of the horde, shared by the body and the outline: everything of the
// units of the game (unit_common.gdshaderinc) plus the key, the spinning wedges and the jerks
// of a toy that hangs from a thread.
#include "res://assets/shaders/unit_common.gdshaderinc"

const float KIND_KEY = 10.0;
const float KIND_SPIN = 11.0;
const float KIND_PUPIL = 12.0;

group_uniforms toy;
// The key turns around this axis (from the middle of the body).
uniform vec3 key_origin = vec3(0.0);
uniform vec3 key_axis = vec3(0.0, 1.0, 0.0);
uniform float key_speed = 5.0;
uniform float spin_speed = 0.0;
// A spinning top never stands straight.
uniform float wobble = 0.0;
// How far a puppet leans when its thread is pulled.
uniform float jerk = 0.2;
group_uniforms;

vec3 around(vec3 v, vec3 axis, float angle) {
	float c = cos(angle);
	return v * c + cross(axis, v) * sin(angle) + axis * dot(axis, v) * (1.0 - c);
}

// Turns the parts that turn; w = 1 for a point, 0 for a direction.
vec3 toy_part(vec3 v, float w, float kind, vec4 custom, float time) {
	float phase = custom.x * 6.2831853;
	if (is_kind(kind, KIND_KEY)) {
		return around(v - key_origin * w, key_axis, time * key_speed + phase) + key_origin * w;
	}
	if (is_kind(kind, KIND_SPIN)) {
		return around(v, vec3(0.0, 1.0, 0.0), -time * spin_speed - phase);
	}
	return v;
}

vec3 toy_animate(vec3 v, float kind, float weight, vec4 custom, float time) {
	float phase = custom.x * 6.2831853;
	v = toy_part(v, 1.0, kind, custom, time);
	float feet = v.y + body_half_height;
	v.x += feet * wobble * sin(time * 4.3 + phase);
	v.z += feet * wobble * cos(time * 4.3 + phase);
	if (unit_is_enemy(custom) > 0.5) {
		// Pulled from side to side in quick snaps, like by an impatient hand.
		float s = sin(time * 3.1 + phase * 3.0);
		s = s / (abs(s) + 0.22);
		float q = sin(time * 2.3 + phase * 5.0);
		q = q / (abs(q) + 0.22);
		v.x += feet * jerk * s;
		v.z += feet * jerk * 0.6 * q;
	}
	return unit_animate(v, kind, weight, custom, time);
}
