// Shared by unit.gdshader and unit_outline.gdshader (one MultiMesh per unit type).
// Per instance (MultiMesh):
//   COLOR            rgb = team colour (enemy base colour or ally gold),
//                    a   = absorption flash (0 = none, 1 = full), set by CrowdManager
//   INSTANCE_CUSTOM  x = animation phase (0..1),
//                    y = team + 2 * (level - 1): team 1 = enemy, 0 = ally; level 1..3,
//                    zw = facing direction on the ground plane (x, z), not normalised
// The instance transform holds position and level scale only; facing is applied here.

uniform vec3 guardian_position = vec3(0.0);
uniform float aura_radius = 4.0;
uniform float hop_height = 0.08;
uniform float hop_speed = 9.0;
uniform float squash_amount = 0.06;

float unit_is_enemy(vec4 custom) {
	return mod(floor(custom.y + 0.5), 2.0);
}

// 1, 2 or 3 (veterans made by fusion, design section 6.2).
float unit_level(vec4 custom) {
	return floor((custom.y + 0.5) * 0.5) + 1.0;
}

// 0 = ally, 1 = enemy inside the aura (convertible), 2 = enemy outside the aura.
float unit_state(vec4 custom, vec3 world_origin) {
	if (unit_is_enemy(custom) < 0.5) {
		return 0.0;
	}
	return distance(world_origin.xz, guardian_position.xz) <= aura_radius ? 1.0 : 2.0;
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
	vec3 v = vertex;
	v.y *= 1.0 + squash_amount * wave;
	v.xz *= 1.0 - squash_amount * 0.5 * wave;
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
