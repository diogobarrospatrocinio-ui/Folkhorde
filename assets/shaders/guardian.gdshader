// The Guardian: the look of prop.gdshader, always drawn in front of the horde (Etapa 8), so the
// player never loses it in the middle of the allies.
shader_type spatial;
// Drawn with the transparent things (ALPHA), after the marks on the ground, so they never
// cover the Guardian; it still writes its depth to hide its own back.
render_mode depth_draw_always, cull_back, diffuse_lambert, specular_disabled;

#define IN_FRONT
#include "res://assets/shaders/prop_look.gdshaderinc"
