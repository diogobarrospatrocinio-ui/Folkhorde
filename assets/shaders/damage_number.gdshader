shader_type spatial;
// The damage numbers: one quad per glyph, always facing the camera and always the same size on
// the screen. INSTANCE_CUSTOM: x = glyph of the atlas, y = place along the number and z = size
// (both as parts of the distance), COLOR = tint and fade.
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;

uniform sampler2D atlas : repeat_disable, filter_linear_mipmap;
uniform float glyphs = 12.0;
uniform vec3 outline : source_color = vec3(0.09, 0.05, 0.14);

void vertex() {
	vec4 middle = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	float far = PROJECTION_MATRIX[3][3] != 0.0 ? 1.0 / PROJECTION_MATRIX[1][1] : -middle.z;
	middle.xy += (vec2(INSTANCE_CUSTOM.y, 0.0) + VERTEX.xy * INSTANCE_CUSTOM.z) * far;
	POSITION = PROJECTION_MATRIX * middle;
	UV.x = (UV.x + INSTANCE_CUSTOM.x) / glyphs;
}

void fragment() {
	vec4 seen = texture(atlas, UV);
	ALBEDO = mix(outline, COLOR.rgb, seen.r);
	ALPHA = seen.a * COLOR.a;
}
