// The sock during the game: always over the horde, like the Guardian (guardian.gdshader).
shader_type spatial;
render_mode depth_draw_always, cull_disabled, unshaded, shadows_disabled, fog_disabled;
#define IN_FRONT
#include "res://assets/brinquedos/shaders/toy_character_look.gdshaderinc"
