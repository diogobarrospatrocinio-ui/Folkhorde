// Flat drawings of light (Strikes): one MultiMesh of quads. The quad lies on XZ, so the Y column
// of the transform is free: x = birth, y = life, z = kind (Strikes.Kind). COLOR = colour.
// UV.y grows along the direction of the drawing. No depth test and a low priority: it shows
// over the horde for a moment, and the marks of the attacks are always drawn over it.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;

uniform float now = 0.0;

varying vec4 v_color;
varying vec3 v_life;

void vertex() {
	v_life = MODEL_MATRIX[1].xyz;
	v_color = COLOR;
	float t = (now - v_life.x) / v_life.y;
	if (t < 0.0 || t > 1.0) {
		VERTEX = vec3(0.0);
	}
}

const float TURN = 6.2831853;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x), mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x), f.y);
}

// A star with four long thin points inside the unit circle: 1 in the middle, 0 at the edge.
float four_points(vec2 p) {
	vec2 q = pow(abs(p) + 0.0001, vec2(0.5));
	return clamp(1.0 - (q.x + q.y), 0.0, 1.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.x, p.y);
	float t = clamp((now - v_life.x) / v_life.y, 0.0, 1.0);
	float left = 1.0 - t;
	int kind = int(v_life.z + 0.5);
	float alpha = 0.0;
	// Share of white: the hottest part of each drawing.
	float hot = 0.0;
	if (kind == 0) {
		// Streak: a needle of light whose tail goes out first.
		float along = UV.y;
		float body = 1.0 - smoothstep(0.0, 0.18 + 0.82 * pow(along, 1.6), abs(p.x));
		float head = 1.0 - smoothstep(0.0, 0.1, abs(along - 0.95));
		alpha = body * smoothstep(t * 1.15 - 0.25, t * 1.15 + 0.15, along) * left * 1.3;
		hot = clamp(1.0 - abs(p.x) * 3.0, 0.0, 1.0) * along + head * 0.5;
	} else if (kind == 1) {
		// Spin: a blade that goes around and leaves its cut in the air.
		float behind = fract(t * 1.25 - a / TURN);
		float trail = pow(1.0 - behind, 2.2) * step(behind, t * 1.25 + 0.02);
		float edge = smoothstep(0.34 + 0.4 * behind, 0.97, r) * (1.0 - smoothstep(0.97, 1.0, r));
		alpha = trail * edge * min(left * 3.0, 1.0);
		hot = smoothstep(0.86, 0.96, r) * trail;
	} else if (kind == 2) {
		// Star of an impact: long and short points that shrink back.
		float reach = (0.55 + 0.45 * sin(min(t * 2.2, 1.0) * 1.5708)) * min(left * 1.6, 1.0) + 0.001;
		vec2 q = p / reach;
		vec2 diagonal = vec2(q.x + q.y, q.x - q.y) * 0.7071 / 0.6;
		float body = max(four_points(q), four_points(diagonal) * 0.8);
		body = max(body, 0.6 * (1.0 - smoothstep(0.1, 0.24, length(q))));
		alpha = smoothstep(0.0, 0.1, body);
		hot = smoothstep(0.08, 0.4, body);
	} else if (kind == 3) {
		// Flower of light: six petals that open on the ground, with a bright rim.
		float open = 1.0 - pow(left, 3.0);
		float petal = 0.5 + 0.5 * abs(cos(a * 3.0));
		float shape = r / max(open * petal, 0.001);
		alpha = ((1.0 - smoothstep(0.9, 1.0, shape)) * 0.3 + smoothstep(0.72, 0.9, shape) * (1.0 - smoothstep(0.92, 1.0, shape)) * 0.75) * min(left * 2.2, 1.0);
		alpha += (1.0 - smoothstep(0.0, 0.2 * left + 0.01, r)) * left;
		hot = (1.0 - smoothstep(0.0, 0.3, r)) * 0.8;
	} else if (kind == 4) {
		// Great wave: a drawn band (a zigzag between two lines, like the painting of a basket)
		// that opens to the full radius, and a breath of light behind it.
		float front = 1.0 - pow(left, 2.4);
		float band = r - front;
		float thick = 0.1 + 0.05 * left;
		float zig = abs(fract(a / TURN * 36.0) * 2.0 - 1.0);
		float inside = clamp((band + thick) / thick, 0.0, 1.0);
		float in_band = step(-thick, band) * step(band, 0.0);
		float drawing = 1.0 - smoothstep(0.1, 0.24, abs(inside - 0.18 - 0.64 * zig));
		float lines = max(1.0 - smoothstep(0.05, 0.12, abs(inside - 0.94)), 1.0 - smoothstep(0.04, 0.1, abs(inside - 0.06)));
		float breath = smoothstep(front - 0.55, front, r) * step(r, front);
		float rays = 0.6 + 0.4 * sin(a * 18.0);
		alpha = (in_band * max(drawing, lines) * 0.95 + breath * breath * 0.28 * rays) * min(left * 1.8, 1.0);
		hot = in_band * max(drawing, lines) * 0.45;
	} else if (kind == 5) {
		// Claws: three curved cuts.
		float bend = p.x + 0.22 * p.y * p.y;
		float cut = 0.0;
		for (int k = -1; k <= 1; k++) {
			float across = abs(bend - float(k) * 0.42);
			float reach = 0.92 - 0.16 * abs(float(k));
			float slim = 0.13 * (1.0 - pow(abs(p.y) / reach, 2.0));
			cut = max(cut, (1.0 - smoothstep(slim * 0.55, max(slim, 0.001), across)) * step(abs(p.y), reach));
		}
		alpha = cut * smoothstep(1.0 - t * 5.0, 1.2 - t * 5.0, UV.y) * min(left * 2.0, 1.0);
		hot = cut * left * 0.6;
	} else if (kind == 7) {
		// Swirl: the vortex of a Saci, three arms that close on the centre.
		float arms = 0.5 + 0.5 * sin(a * 3.0 + r * 7.0 - t * 16.0);
		alpha = smoothstep(0.55, 0.95, arms) * (1.0 - smoothstep(0.75, 1.0, r)) * smoothstep(0.05, 0.2, r) * min(left * 2.5, 1.0) * 0.7;
	} else {
		// Dust of a charge: puffs that grow and thin out, with a lighter side.
		vec2 q = vec2(p.x * 5.0, p.y * 2.0) + vec2(fract(v_life.x * 3.7) * 40.0, -t * 0.8);
		float puff = noise(q * 1.3) * 0.65 + noise(q * 2.9 + 7.0) * 0.35;
		float body = puff * (1.0 - smoothstep(0.35, 1.0, abs(p.y))) * (1.0 - smoothstep(0.6, 1.0, abs(p.x)));
		float edge = 0.2 + 0.4 * t;
		alpha = smoothstep(edge, edge + 0.12, body) * left * 0.55;
		hot = smoothstep(edge + 0.16, edge + 0.3, body) * 0.35;
	}
	ALBEDO = mix(v_color.rgb, vec3(1.0), clamp(hot, 0.0, 1.0) * 0.75);
	ALPHA = clamp(alpha, 0.0, 1.0) * v_color.a;
}
