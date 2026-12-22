// Shared by unit.gdshader and unit_outline.gdshader (one MultiMesh per unit type).
// Per instance (MultiMesh):
//   COLOR            rgb = team colour (enemy base colour or ally gold),
//                    a   = absorption flash (0 = none, 1 = full), set by CrowdManager
//   INSTANCE_CUSTOM  x = animation phase (0..1),
//                    y = code + drain: code (integer part) = team + 2 * (level - 1) + 8 * elite
//                        + 16 * blessed + 32 * status shown (0 none, 1 held by a stun or
//                        root, 2 confused, 3 slowed) (team 1 = enemy, 0 = ally; level 1..3; elite 0 or 1;
//                        blessed 1 = a Totem's enemy, convertible anywhere),
//                        drain (fractional part, 0..0.98) = time left of the conversion
//                        "purple drains into gold" effect (Etapa 5), 0 = none,
//                    zw = facing direction on the ground plane (x, z), not normalised
// The Compatibility renderer stores custom data as half floats: the integer code stays
// exact and the drain keeps about 1/128 of precision, plenty for a 0.4–0.9 s effect.
// The instance transform holds position and level scale only; facing is applied here.

uniform vec3 guardian_position = vec3(0.0);
uniform float aura_radius = 4.0;
uniform float hop_height = 0.08;
uniform float hop_speed = 9.0;
uniform float squash_amount = 0.06;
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
	return floor(unit_code(custom) / 32.0);
}

// 0 = ally, 1 = enemy inside the aura (convertible), 2 = enemy outside the aura.
float unit_state(vec4 custom, vec3 world_origin) {
	if (unit_is_enemy(custom) < 0.5) {
		return 0.0;
	}
	bool inside = distance(world_origin.xz, guardian_position.xz) <= aura_radius;
	return (inside || unit_is_blessed(custom) > 0.5) ? 1.0 : 2.0;
}

// Facing rotation and hop / squash animation, in model space.
vec3 unit_animate(vec3 vertex, vec4 custom, float time) {
	float phase = custom.x * 6.2831853;
	vec2 dir = custom.zw;
	float len = length(dir);
	dir = len > 0.0001 ? dir / len : vec2(0.0, -1.0);
	// Rotation around Y that makes local -Z point along dir.
	float s = -dir.x;
	float c = -dir.y;
	float wave = sin(time * hop_speed + phase);
	float drain = unit_drain(custom);
	// Stretch, then squash, fading out as the drain ends.
	float pop = sin((1.0 - drain) * 6.2831853) * drain * conversion_pop;
	vec3 v = vertex;
	float status = unit_status(custom);
	if (status > 0.5 && status < 1.5) {
		// Held: no hop, a small shiver.
		wave = 0.0;
		v.x += 0.03 * sin(time * 40.0 + phase);
	} else if (status > 1.5 && status < 2.5) {
		// Confused: rocks from side to side.
		float a = 0.35 * sin(time * 8.0 + phase);
		v.xy = vec2(cos(a) * v.x - sin(a) * v.y, sin(a) * v.x + cos(a) * v.y);
	}
	v.y *= (1.0 + squash_amount * wave) * (1.0 + pop);
	v.xz *= (1.0 - squash_amount * 0.5 * wave) * (1.0 - 0.5 * pop);
	return vec3(c * v.x + s * v.z, v.y + hop_height * max(wave, 0.0), -s * v.x + c * v.z);
}

vec3 unit_rotate_normal(vec3 normal, vec4 custom) {
	vec2 dir = custom.zw;
	float len = length(dir);
	dir = len > 0.0001 ? dir / len : vec2(0.0, -1.0);
	float s = -dir.x;
	float c = -dir.y;
	return vec3(c * normal.x + s * normal.z, normal.y, -s * normal.x + c * normal.z);
}
