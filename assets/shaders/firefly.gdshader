// Fireflies: small warm lights that wander over the forest. One MultiMesh of quads.
//   INSTANCE_CUSTOM = four random numbers of the firefly
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform vec3 glow_color : source_color = vec3(0.86, 1.0, 0.42);
uniform float size = 0.17;
// 1 in the night, less at dawn (written by Arena).
uniform float night = 1.0;

varying float v_light;

void vertex() {
	vec4 r = INSTANCE_CUSTOM;
	vec3 at = MODEL_MATRIX[3].xyz;
	float t = TIME * (0.25 + 0.3 * r.y) + r.x * 40.0;
	at += vec3(sin(t) + 0.5 * sin(t * 2.3 + r.z * 6.0), 0.35 * sin(t * 1.7 + r.y * 6.0), cos(t * 0.9 + r.w * 6.0)) * (0.6 + r.w);
	// Each one blinks at its own pace.
	v_light = smoothstep(0.15, 0.8, 0.5 + 0.5 * sin(TIME * (0.9 + r.z) + r.x * 30.0)) * night;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	vec3 world = at + (right * VERTEX.x + up * VERTEX.y) * size * (0.8 + 0.5 * r.w);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world, 1.0);
}

void fragment() {
	float d = length(UV * 2.0 - 1.0);
	float glow = pow(clamp(1.0 - d, 0.0, 1.0), 2.4) * 0.8 + smoothstep(0.26, 0.14, d);
	ALBEDO = mix(glow_color, vec3(1.0), smoothstep(0.24, 0.08, d) * 0.6);
	ALPHA = clamp(glow, 0.0, 1.0) * v_light;
}
