// Hp bar of an enemy elite (EliteBars): a camera-facing quad per elite.
// Per instance: transform origin = top of the elite, INSTANCE_CUSTOM.x = hp fraction (0..1),
// INSTANCE_CUSTOM.y = lift along the camera's up axis (so the bar sits above the silhouette
// seen from the tilted camera instead of on the elite's top face).
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_test_disabled;

uniform vec4 fill_color : source_color = vec4(0.85, 0.3, 1.0, 1.0);
uniform vec4 back_color : source_color = vec4(0.08, 0.04, 0.1, 0.85);
uniform float border = 0.08;

varying float v_fill;

void vertex() {
	// Billboard: keep the instance position, face the camera.
	vec4 origin = MODEL_MATRIX[3] + INV_VIEW_MATRIX[1] * INSTANCE_CUSTOM.y;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], origin);
	v_fill = INSTANCE_CUSTOM.x;
}

void fragment() {
	float inside = step(border * 0.25, UV.x) * step(UV.x, 1.0 - border * 0.25) * step(border, UV.y) * step(UV.y, 1.0 - border);
	vec4 c = (UV.x <= v_fill && inside > 0.5) ? fill_color : back_color;
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
