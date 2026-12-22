// Low-poly look of everything that is not a common unit: flat shading, the colours painted
// in the model, glowing parts and the wind. The instance colour (MultiMesh) tints it.
shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled;

#include "res://assets/shaders/prop_look.gdshaderinc"
