// Light outline of the Guardian, drawn in front of the horde with it (guardian.gdshader).
shader_type spatial;
// Drawn with the transparent things (ALPHA), after the marks on the ground, so they never
// cover the Guardian; it still writes its depth to hide its own back.
render_mode depth_draw_always, cull_front, unshaded, shadows_disabled;

#define IN_FRONT
#include "res://assets/shaders/prop_outline_look.gdshaderinc"
