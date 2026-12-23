// Drawings of light over the horde: streaks, cuts, stars and the great waves. No depth test and
// a low priority: the marks of the attacks are always drawn over them.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;

#include "res://assets/shaders/strike_common.gdshaderinc"
