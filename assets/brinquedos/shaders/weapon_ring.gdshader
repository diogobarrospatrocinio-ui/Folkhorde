// The weapons that float around the sock: over the horde, like her (WeaponRing).
shader_type spatial;
render_mode depth_draw_always, cull_disabled, unshaded, shadows_disabled, fog_disabled;
#define IN_FRONT
#define WEAPON_RING
#define BONE_COUNT 18
#include "res://assets/brinquedos/shaders/toy_character_look.gdshaderinc"
