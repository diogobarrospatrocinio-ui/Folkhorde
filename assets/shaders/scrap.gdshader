shader_type spatial;
// Retalhos on the ground: a card turned to the camera with a drawing of cloth
// (assets/textures/scraps.png, painted by tools/paint_scraps.sh). INSTANCE_CUSTOM.x says which
// drawing: 0 = square, 1 = bow, 2 = roll. In the picture, red = how light the cloth is there,
// green = cream thread, black = dark outline. It leaves nothing in the depth: a mark of an
// attack is always painted over it.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D drawings : filter_linear_mipmap, repeat_disable;
uniform vec3 ink : source_color = vec3(0.137, 0.082, 0.227);
uniform vec3 thread : source_color = vec3(1.0, 0.965, 0.894);
// 0 = they lie still (option of fewer effects).
uniform float sway = 1.0;

const float LIGHTEST = 1.3;
const float DRAWINGS = 3.0;

void vertex() {
	// The top of the cloth moves a little, each scrap in its own time.
	float phase = INSTANCE_CUSTOM.y * 1.7;
	VERTEX.x += sin(TIME * 2.6 + phase) * 0.16 * VERTEX.y * sway;
	VERTEX.y += (0.5 + 0.5 * sin(TIME * 2.1 + phase)) * 0.05 * sway;
	UV.x = (UV.x + INSTANCE_CUSTOM.x) / DRAWINGS;
}

void fragment() {
	vec4 drawing = texture(drawings, UV);
	float cloth = drawing.r * LIGHTEST;
	ALBEDO = ink * clamp(1.0 - cloth - drawing.g, 0.0, 1.0) + thread * drawing.g + COLOR.rgb * cloth;
	ALPHA = drawing.a;
}
