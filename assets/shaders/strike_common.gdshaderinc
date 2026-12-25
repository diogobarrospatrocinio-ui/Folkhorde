// Flat drawings of light (Strikes), shared by the layer over the horde (strike.gdshader) and the
// one on the ground, under it (strike_ground.gdshader). One MultiMesh of quads each. The quad
// lies on XZ, so the Y column of the transform is free: x = birth, y = life, z = kind
// (Strikes.Kind). COLOR = colour. UV.y grows along the direction of the drawing.
uniform float now = 0.0;

varying vec4 v_color;
varying vec3 v_life;
// The whole way of a line, in metres.
varying vec3 v_axis;

void vertex() {
	v_life = MODEL_MATRIX[1].xyz;
	v_color = COLOR;
	v_axis = MODEL_MATRIX[2].xyz * 2.0;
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
	// Share of black (print, edges).
	float dark = 0.0;
	if (kind == 0) {
		// Streak: a needle of light whose tail goes out first.
		float along = UV.y;
		float body = 1.0 - smoothstep(0.0, 0.18 + 0.82 * pow(along, 1.6), abs(p.x));
		float head = 1.0 - smoothstep(0.0, 0.1, abs(along - 0.95));
		alpha = body * smoothstep(t * 1.15 - 0.25, t * 1.15 + 0.15, along) * left * 1.3;
		hot = clamp(1.0 - abs(p.x) * 3.0, 0.0, 1.0) * along + head * 0.5;
	} else if (kind == 13) {
		// Thread: twisted yarn, whole until its last moment.
		float twist = fract(UV.y * 2.0 + p.x * 0.35);
		alpha = (1.0 - smoothstep(0.8, 1.0, abs(p.x))) * min(left * 12.0, 1.0);
		hot = 0.55 * smoothstep(0.35, 0.5, twist) * (1.0 - smoothstep(0.7, 0.95, twist)) * (1.0 - abs(p.x));
	} else if (kind == 14) {
		// Tape measure: it unrolls, snaps and comes back. Ticks and numbers in black.
		float rolled = smoothstep(0.0, 0.22, t) * (1.0 - smoothstep(0.5, 0.95, t));
		float metres = length(v_axis);
		float along = UV.y * metres;
		float inside = step(UV.y, rolled) * step(abs(p.x), 0.82);
		float tick = step(0.78, fract(along * 2.5)) * step(p.x, mix(-0.1, 0.35, step(0.5, fract(along * 1.25))));
		float tip = step(rolled - 0.35 / metres, UV.y) * step(UV.y, rolled) * step(abs(p.x), 1.0);
		alpha = max(inside, tip);
		dark = max(tick * inside * 0.9, max(step(0.68, abs(p.x)) * inside * 0.7, 0.0));
		hot = tip;
	} else if (kind == 15) {
		// Jet of water: round, with foam that runs along it.
		float metres = length(v_axis);
		float along = UV.y * metres;
		float wide = 0.45 + 0.5 * UV.y + 0.08 * sin(along * 7.0 - now * 34.0);
		float body = 1.0 - smoothstep(wide - 0.12, wide, abs(p.x));
		float foam = noise(vec2(p.x * 3.0, along * 2.6 - now * 26.0));
		alpha = body * (0.62 + 0.38 * foam) * min(left * 8.0, 1.0) * (1.0 - smoothstep(0.94, 1.0, UV.y + 0.05 * foam));
		hot = max(smoothstep(0.6, 0.8, foam), smoothstep(wide - 0.3, wide - 0.14, abs(p.x)) * 0.8) * body;
	} else if (kind == 16) {
		// The floor shakes under the drum: three rings that jump one after the other, broken like
		// a cracked line.
		float beat = 0.0;
		for (int k = 0; k < 3; k++) {
			float front = clamp(t * 1.5 - float(k) * 0.16, 0.0, 1.0);
			float crack = 0.03 * sin(a * 21.0 + float(k) * 2.0) + 0.02 * sin(a * 47.0);
			beat = max(beat, (1.0 - smoothstep(0.03, 0.055, abs(r - front * 0.94 + crack))) * step(0.02, front) * (1.0 - front * front));
		}
		alpha = beat * min(left * 2.5, 1.0);
		hot = beat * 0.35;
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
	} else if (kind == 8) {
		// Hanger: the wire of a clothes hanger, spinning.
		float turned = (now - v_life.x) * 17.0;
		vec2 q = mat2(vec2(cos(turned), sin(turned)), vec2(-sin(turned), cos(turned))) * p;
		q.x = abs(q.x);
		float shoulder = abs(dot(q - vec2(0.0, 0.18), normalize(vec2(0.62, 0.8)))) + step(0.86, q.x) + step(0.3, q.y);
		float bar = abs(q.y + 0.5) + step(0.86, q.x);
		float hook = abs(length(vec2(q.x, q.y - 0.42)) - 0.2) + step(q.y, 0.2);
		float wire = min(min(shoulder, bar), hook);
		alpha = 1.0 - smoothstep(0.09, 0.15, wire);
		hot = 1.0 - smoothstep(0.0, 0.07, wire);
		float blur_ring = smoothstep(0.55, 0.95, r) * (1.0 - smoothstep(0.95, 1.0, r));
		alpha = max(alpha, blur_ring * 0.35);
	} else if (kind == 9) {
		// Cone of sound: arcs that run away from the mouth of the horn.
		float side = 1.0 - smoothstep(0.82, 0.98, abs(a));
		float front = 1.0 - pow(left, 2.0);
		float arcs = smoothstep(0.55, 0.8, sin((r - front) * 26.0)) * step(r, front) * smoothstep(front - 0.6, front, r);
		alpha = side * (arcs + smoothstep(front - 0.4, front, r) * step(r, front) * 0.22) * min(left * 2.0, 1.0);
		hot = arcs * 0.5;
	} else if (kind == 10) {
		// Cloud: round puffs that boil and thin out at the end.
		vec2 q = p * 2.6 + vec2(fract(v_life.x * 5.3) * 30.0, 0.0);
		float puff = noise(q + vec2(t * 1.7, 0.0)) * 0.6 + noise(q * 2.1 - vec2(0.0, t * 2.3)) * 0.4;
		float edge = 0.72 + 0.3 * puff;
		float body = 1.0 - smoothstep(edge - 0.22, edge, r);
		alpha = body * (0.34 + 0.4 * smoothstep(0.35, 0.75, puff)) * min(t * 6.0, 1.0) * min(left * 2.2, 1.0);
		hot = body * smoothstep(0.62, 0.85, puff) * 0.45;
	} else if (kind == 11) {
		// Ring: a thin circle of light with a dashed one inside, for places that count.
		float line = 1.0 - smoothstep(0.012, 0.045, abs(r - 0.955));
		float dash = (1.0 - smoothstep(0.02, 0.05, abs(r - 0.86))) * step(0.4, fract(a / TURN * 28.0 + t * 1.5));
		alpha = (line + dash * 0.7) * min(left * 3.0, 1.0) * 0.9;
		hot = line * 0.5;
	} else if (kind == 12) {
		// Pull: rings and threads that run to the middle.
		float run = fract(r * 2.2 + t * 2.6);
		float rings = smoothstep(0.72, 0.95, run) * (1.0 - smoothstep(0.9, 1.0, r));
		float threads = (1.0 - smoothstep(0.0, 0.06, abs(fract(a / TURN * 16.0) - 0.5))) * step(r, 0.96) * 0.6;
		alpha = max(rings * r, threads * smoothstep(0.1, 0.5, r)) * min(left * 2.4, 1.0) * 0.85;
		hot = rings * 0.4;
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
	ALBEDO = mix(ALBEDO, vec3(0.12, 0.08, 0.14), clamp(dark, 0.0, 1.0));
	ALPHA = clamp(alpha, 0.0, 1.0) * v_color.a;
}
