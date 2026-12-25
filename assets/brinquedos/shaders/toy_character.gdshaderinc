// Unique toys (the sock, the bear) and the things of the room. Vertex data: workshop/toy_kit.gd.
//   CUSTOM0 = paint, CUSTOM1 = bone a, bone b, share of b, stuff; UV2 = fabric (stitches, row)
#include "res://assets/brinquedos/shaders/night.gdshaderinc"

const float FELT = 0.0;
const float KNIT = 1.0;
const float PLASTIC = 2.0;
const float METAL = 3.0;
const float PAPER = 4.0;
const float YARN = 5.0;
const float GLOW = 6.0;
const float FUR = 7.0;
const float WOOD = 8.0;
const float LINING = 9.0;
const float CLOTH = 10.0;
// Only in the room.
const float PAGE = 11.0;
const float QUILT = 12.0;
const float WALL = 13.0;
const float SKY = 14.0;

#ifndef BONE_COUNT
#define BONE_COUNT 16
#endif

group_uniforms movement;
uniform float rigged = 0.0;
uniform mat4 bones[BONE_COUNT];
group_uniforms;

bool is_stuff(float a, float b) {
	return abs(a - b) < 0.5;
}

vec3 bone_turn(vec3 v, float w, vec4 skin) {
	if (rigged < 0.5) {
		return v;
	}
	vec3 a = (bones[int(skin.x + 0.5)] * vec4(v, w)).xyz;
	vec3 b = (bones[int(skin.y + 0.5)] * vec4(v, w)).xyz;
	return mix(a, b, skin.z);
}

#ifdef IN_FRONT
// Same trick as the Guardian of the game: drawn over the horde, still hides its own back.
vec4 pull_forward(vec4 clip) {
	clip.z = mix(clip.z, clip.w, 0.9);
	return clip;
}
#endif
