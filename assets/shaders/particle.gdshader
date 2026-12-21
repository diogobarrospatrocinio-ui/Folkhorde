// Pooled death / conversion particles (ParticlePool): the motion is computed here, so the CPU
// only writes a particle once, when it is born. Per instance (MultiMesh, transform only
// used as data, hence skip_vertex_transform):
//   MODEL_MATRIX[3].xyz = birth position, MODEL_MATRIX[0].xyz = velocity (m/s),
//   MODEL_MATRIX[1].x   = birth time (ParticlePool clock), MODEL_MATRIX[1].y = size scale
//   COLOR               = colour
// A particle older than `life` collapses to a point (draws nothing).
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, skip_vertex_transform;

uniform float now = 0.0;
uniform float life = 0.55;
uniform float gravity = 14.0;
uniform float size = 0.14;
uniform float ground = 0.04;

varying vec4 v_color;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	vec3 velocity = MODEL_MATRIX[0].xyz;
	float birth = MODEL_MATRIX[1].x;
	float scale = MODEL_MATRIX[1].y;
	float age = now - birth;
	float t = age / life;
	vec3 world = origin;
	if (t < 0.0 || t > 1.0) {
		VERTEX = (VIEW_MATRIX * vec4(origin, 1.0)).xyz;
	} else {
		world = origin + velocity * age + vec3(0.0, -0.5 * gravity * age * age, 0.0);
		world.y = max(world.y, ground);
		float shrink = (1.0 - t) * size * scale;
		VERTEX = (VIEW_MATRIX * vec4(world + VERTEX * shrink, 1.0)).xyz;
	}
	NORMAL = (VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	v_color = COLOR;
}

void fragment() {
	ALBEDO = v_color.rgb;
	EMISSION = v_color.rgb * 0.6;
}
