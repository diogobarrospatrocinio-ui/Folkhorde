// Shared by unit.gdshader and unit_outline.gdshader (one MultiMesh per unit type).
// Per instance (MultiMesh):
//   COLOR            rgb = team colour (enemy base colour or ally gold),
//                    a   = absorption flash (0 = none, 1 = full), set by CrowdManager
//   INSTANCE_CUSTOM  x = animation phase (0..1),
//                    y = code + drain: code (integer part) = team + 2 * (level - 1) + 8 * elite
//                        + 16 * blessed + 32 * status shown (0 none, 1 held by a stun or
//                        root, 2 confused, 3 slowed) (team 1 = enemy, 0 = ally; level 1..3; elite 0 or 1;
//                        blessed 1 = a Totem's enemy, convertible anywhere)
//                        + 128 * hunter (Etapa 8: ignores the horde, crimson)
//                        + 256 * golden elite,
//                        drain (fractional part, 0..0.98) = time left of the conversion
//                        "purple drains into gold" effect (Etapa 5), 0 = none,
//                    zw = velocity on the ground plane (x, z) while it moves; a unit that
//                         stopped keeps only a short vector with its facing direction
// The Compatibility renderer stores custom data as half floats: the integer code stays
// exact and the drain keeps about 1/128 of precision, plenty for a 0.4–0.9 s effect.
// The instance transform holds position and level scale only; facing is applied here.
// All animation of the units is here: no skeletons, no AnimationPlayer.

#include "res://assets/shaders/model_common.gdshaderinc"

uniform vec3 guardian_position = vec3(0.0);
uniform float aura_radius = 4.0;
// How much of an ally that stands between the camera and the sock disappears (a full crew).
uniform float front_fade = 0.0;
// Post of the crew (0 = none): above 0 the allies march in step (CrewPosts).
uniform float march = 0.0;
const float MARCH_SPEED = 7.4;
const float MARCH_HOP = 0.2;
// Half of the body height: the model is centred on it (set per type by CrowdManager).
uniform float body_half_height = 0.3;
group_uniforms movement;
uniform float hop_height = 0.12;
uniform float hop_speed = 7.0;
uniform float squash_amount = 0.09;
// Side to side roll and forward lean while it walks (tangent of the angle).
uniform float sway_amount = 0.1;
uniform float lean_amount = 0.12;
// Breathing of a unit that stands still.
uniform float breathe_amount = 0.035;
uniform float leg_swing = 0.14;
uniform float tail_swing = 0.12;
uniform float wing_flap = 0.28;
uniform float wing_speed = 13.0;
uniform float flame_sway = 0.07;
group_uniforms;
// Conversion pop (squash and stretch while the drain runs).
uniform float conversion_pop = 0.35;

float unit_code(vec4 custom) {
	return floor(custom.y + 0.001);
}

// 1 = the conversion just happened, falling to 0 when the effect ends.
float unit_drain(vec4 custom) {
	return clamp((custom.y - unit_code(custom)) / 0.98, 0.0, 1.0);
}

float unit_is_enemy(vec4 custom) {
	return mod(unit_code(custom), 2.0);
}

// 1, 2 or 3 (veterans made by fusion, design section 6.2).
float unit_level(vec4 custom) {
	return floor(mod(unit_code(custom), 8.0) * 0.5) + 1.0;
}

// Elites (design section 8): 3x size, purple aura.
float unit_is_elite(vec4 custom) {
	return mod(floor(unit_code(custom) / 8.0), 2.0);
}

float unit_is_blessed(vec4 custom) {
	return mod(floor(unit_code(custom) / 16.0), 2.0);
}

// 0 none, 1 held (stun / root), 2 confused, 3 slowed.
float unit_status(vec4 custom) {
	return mod(floor(unit_code(custom) / 32.0), 4.0);
}

// Etapa 8: an enemy that only chases the Guardian.
float unit_is_hunter(vec4 custom) {
	return mod(floor(unit_code(custom) / 128.0), 2.0);
}

// Etapa 8: Elite Dourada (an enemy elite that shines like gold).
float unit_is_golden(vec4 custom) {
	return floor(unit_code(custom) / 256.0);
}

// 0 = ally, 1 = enemy inside the aura (convertible), 2 = enemy outside the aura. Gold is only for
// the light: an enemy marked by a poster (blessed) keeps the colours of an enemy and shows it in
// its thread, which is golden and about to snap (thread.gdshader).
float unit_state(vec4 custom, vec3 world_origin) {
	if (unit_is_enemy(custom) < 0.5) {
		return 0.0;
	}
	return distance(world_origin.xz, guardian_position.xz) <= aura_radius ? 1.0 : 2.0;
}

// The camera looks from +z: allies in this patch in front of the sock hide the ground where she
// stands. 0 = drawn whole.
float unit_in_front(vec4 custom, vec3 world_origin) {
	vec2 d = world_origin.xz - guardian_position.xz;
	float along = smoothstep(-0.3, 0.7, d.y) * (1.0 - smoothstep(3.2, 4.8, d.y));
	return front_fade * along * (1.0 - smoothstep(1.4, 2.6, abs(d.x))) * (1.0 - unit_is_enemy(custom));
}

// Leaves out an even pattern of pixels: no transparency to sort, and nothing drawn twice.
bool left_out(float hidden, vec2 pixel) {
	if (hidden < 0.01) {
		return false;
	}
	ivec2 p = ivec2(pixel) % 4;
	const int order[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(order[p.y * 4 + p.x]) + 0.5) / 16.0 < hidden;
}

// Parts that only veterans show (leaf crown at level 2, flower at level 3).
bool unit_part_hidden(float kind, float level) {
	return (is_kind(kind, KIND_CROWN) && level < 1.5) || (is_kind(kind, KIND_BLOOM) && level < 2.5);
}

vec2 unit_facing(vec4 custom) {
	float len = length(custom.zw);
	return len > 0.0001 ? custom.zw / len : vec2(0.0, -1.0);
}

// Rotation around Y that makes local -Z point along the facing direction.
vec3 unit_turn(vec3 v, vec4 custom) {
	vec2 dir = unit_facing(custom);
	return vec3(-dir.y * v.x - dir.x * v.z, v.y, dir.x * v.x - dir.y * v.z);
}

// Walk (hop, roll, lean, legs), breathing, wings, tail, flames and statuses, in model space.
vec3 unit_animate(vec3 v, float kind, float weight, vec4 custom, float time) {
	float phase = custom.x * 6.2831853;
	float moving = smoothstep(0.4, 1.8, length(custom.zw));
	float t = time * hop_speed + phase;
	// The crew of the General: everybody on the same foot.
	bool marching = march > 0.5 && unit_is_enemy(custom) < 0.5;
	if (marching) {
		t = time * MARCH_SPEED;
	}
	float status = unit_status(custom);
	if (status > 0.5 && status < 1.5) {
		// Held: no walk, a small shiver.
		moving = 0.0;
		v.x += 0.03 * sin(time * 40.0 + phase);
	}
	if (is_kind(kind, KIND_LEG)) {
		v.z += weight * leg_swing * sin(t) * moving;
		v.y += max(weight * cos(t), 0.0) * leg_swing * 0.4 * moving;
	} else if (is_kind(kind, KIND_WING)) {
		float flap = sin(time * wing_speed + phase);
		v.y += weight * weight * flap * wing_flap;
		v.x *= 1.0 - 0.14 * weight * abs(flap);
	} else if (is_kind(kind, KIND_TAIL)) {
		v.x += weight * tail_swing * sin(time * 3.0 + phase);
	} else if (is_kind(kind, KIND_FLAME)) {
		v = flame_wind(v, weight, phase, time, flame_sway);
		v.z += weight * 0.16 * moving;
	}
	float hop = abs(sin(t)) * moving;
	float feet = v.y + body_half_height;
	v.x += feet * sway_amount * sin(t) * moving;
	v.z -= feet * lean_amount * moving;
	if (status > 1.5 && status < 2.5) {
		// Confused: rocks from side to side.
		v.x += feet * 0.4 * sin(time * 8.0 + phase);
	}
	// Stretch, then squash, fading out as the conversion drain ends.
	float drain = unit_drain(custom);
	float pop = sin((1.0 - drain) * 6.2831853) * drain * conversion_pop;
	float tall = 1.0 + squash_amount * (2.0 * hop - 1.0) * moving + breathe_amount * sin(time * 2.4 + phase) * (1.0 - moving) + pop;
	v.y = feet * tall - body_half_height + hop * (marching ? max(hop_height, MARCH_HOP) : hop_height);
	v.xz *= 1.0 - 0.5 * (tall - 1.0);
	return unit_turn(v, custom);
}
