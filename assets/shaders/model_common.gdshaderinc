// Shared by the unit and the prop shaders: the vertex data of the models made by
// scripts/art/mesh_kit.gd.
//   UV.x = kind of part + 16 * part of the body (RigData.Bone; 0 in everything without a rig),
//   UV.y = animation weight (0 at the root of the part, 1 at the tip)
//   CUSTOM0 = paint (rgb, sRGB as the Compatibility renderer expects) and how much it is its own colour (a)
//   NORMAL = smooth normal, used to push out the outline (the flat shading is computed in
//            the fragment shader)

const float KIND_EYE = 1.0;
const float KIND_FLAME = 2.0;
const float KIND_WING = 3.0;
const float KIND_LEG = 4.0;
const float KIND_TAIL = 5.0;
const float KIND_CROWN = 6.0;
const float KIND_BLOOM = 7.0;
const float KIND_SHADOW = 8.0;
const float KIND_GLOW = 9.0;

float kind_of(float uv_x) {
	return mod(floor(uv_x + 0.5), 16.0);
}

float part_of(float uv_x) {
	return floor((uv_x + 0.5) / 16.0);
}

bool is_kind(float kind, float wanted) {
	return abs(kind - wanted) < 0.5;
}

// Flames bend and lick, more at the tip.
vec3 flame_wind(vec3 v, float weight, float phase, float time, float sway) {
	v.x += weight * sway * sin(time * 9.0 + phase * 3.0 + v.z * 9.0);
	v.z += weight * sway * cos(time * 7.0 + phase * 5.0 + v.x * 9.0);
	v.y += weight * sway * 1.4 * sin(time * 13.0 + phase + v.x * 11.0);
	return v;
}
