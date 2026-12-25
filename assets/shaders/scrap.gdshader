shader_type spatial;
// Retalhos on the ground: a drawing of cloth turned to the camera, painted from back to front.
// UV.x says which colour: 0 = dark outline, 0.5 = cream thread, 1 = the cloth of the scrap;
// UV.y = how light the cloth is there. It leaves nothing in the depth: a mark of an attack is
// always painted over it.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 ink : source_color = vec3(0.137, 0.082, 0.227);
uniform vec3 thread : source_color = vec3(1.0, 0.965, 0.894);
// 0 = they lie still (option of fewer effects).
uniform float sway = 1.0;

void vertex() {
	// The top of the cloth moves a little, each scrap in its own time.
	float phase = float(INSTANCE_ID) * 1.7;
	VERTEX.x += sin(TIME * 2.6 + phase) * 0.16 * VERTEX.y * sway;
	VERTEX.y += (0.5 + 0.5 * sin(TIME * 2.1 + phase)) * 0.05 * sway;
}

void fragment() {
	vec3 cloth = COLOR.rgb * UV.y;
	ALBEDO = UV.x < 0.25 ? ink : (UV.x < 0.75 ? thread : cloth);
	ALPHA = 1.0;
}
