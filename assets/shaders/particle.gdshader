// Pooled particles (ParticlePool): the motion is computed here, so the CPU only writes a
// particle once, when it is born. A quad that faces the camera and spins, cut in one of a few
// shapes. Per instance (MultiMesh, transform only used as data, hence skip_vertex_transform):
//   MODEL_MATRIX[3].xyz = birth position, MODEL_MATRIX[0].xyz = velocity (m/s),
//   MODEL_MATRIX[1].x   = birth time (ParticlePool clock), .y = size scale,
//   MODEL_MATRIX[1].z   = shape (ParticlePool.Shape), COLOR = colour
// A particle older than `life` collapses to a point (draws nothing).
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, skip_vertex_transform, fog_disabled;

uniform float now = 0.0;
uniform float life = 0.55;
uniform float gravity = 14.0;
uniform float size = 0.24;
uniform float ground = 0.06;

varying vec4 v_color;
varying vec2 v_place;
varying float v_shape;
varying float v_age;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	vec3 velocity = MODEL_MATRIX[0].xyz;
	float age = now - MODEL_MATRIX[1].x;
	float t = age / life;
	v_color = COLOR;
	v_place = UV * 2.0 - 1.0;
	v_shape = MODEL_MATRIX[1].z;
	v_age = t;
	NORMAL = vec3(0.0, 0.0, 1.0);
	if (t < 0.0 || t > 1.0) {
		VERTEX = (VIEW_MATRIX * vec4(origin, 1.0)).xyz;
	} else {
		// Scraps of cloth are light: they fall slowly and sway.
		float light = step(1.5, v_shape) * step(v_shape, 2.5);
		vec3 world = origin + velocity * age * mix(1.0, 0.75, light) + vec3(0.0, -0.5 * gravity * mix(1.0, 0.45, light) * age * age, 0.0);
		world.x += light * 0.18 * sin(age * 11.0 + velocity.z * 3.0);
		world.y = max(world.y, ground);
		float turn = velocity.x * 1.7 + age * (4.0 + 3.0 * fract(velocity.z * 7.31)) * (velocity.x < 0.0 ? -1.0 : 1.0);
		vec2 corner = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * VERTEX.xy;
		float shrink = size * MODEL_MATRIX[1].y * (1.0 - t * t);
		VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz + vec3(corner * shrink * 2.0, 0.0);
	}
}

void fragment() {
	vec2 p = v_place;
	vec2 q = abs(p);
	float light = 0.0;
	if (v_shape < 0.5) {
		// Shard: a cut stone, lighter on one side.
		if (q.x * 1.25 + q.y > 0.92) {
			discard;
		}
		light = 0.25 * step(p.x + p.y * 0.4, 0.0);
	} else if (v_shape < 1.5) {
		// Sparkle: a star with four long points.
		if (pow(q.x, 0.55) + pow(q.y, 0.55) > 1.0) {
			discard;
		}
		light = 1.0 - smoothstep(0.0, 0.45, length(p));
	} else if (v_shape < 2.5) {
		// A scrap of cloth, cut with pinking scissors, with a seam.
		vec2 cut = q + 0.07 * abs(fract(p.yx * 4.0) * 2.0 - 1.0);
		if (cut.x > 0.62 || cut.y > 0.8) {
			discard;
		}
		light = 0.5 * step(abs(q.y - 0.5), 0.05) * step(0.4, fract(p.x * 4.0)) + 0.14 * step(p.x, 0.0);
	} else {
		// Drop of light.
		float d = length(p);
		if (d > 0.8) {
			discard;
		}
		light = 0.8 * (1.0 - smoothstep(0.0, 0.55, d));
	}
	ALBEDO = mix(v_color.rgb, vec3(1.0), light);
}
