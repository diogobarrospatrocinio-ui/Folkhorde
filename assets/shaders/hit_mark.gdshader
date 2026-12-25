// The marks of the blows on the floor (HitMarks): small drawings of cloth, ink and slime.
// Y column of the transform: x = birth, y = life, z = kind (HitMarks.Kind).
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
	} else {
		// It lands with a little jump.
		VERTEX.xz *= mix(1.35, 1.0, smoothstep(0.0, 0.14, t));
	}
}

float segment(vec2 p, vec2 a, vec2 b) {
	vec2 q = p - a;
	vec2 d = b - a;
	return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0));
}

float line(float d, float w) {
	return 1.0 - smoothstep(w * 0.75, w, d);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float t = clamp((now - v_life.x) / v_life.y, 0.0, 1.0);
	float fade = min((1.0 - t) * 3.5, 1.0);
	float seed = fract(v_life.x * 7.31) * 6.2831853;
	int kind = int(v_life.z + 0.5);
	float body = 0.0;
	// Lighter parts, and the dark line around the drawing.
	float light = 0.0;
	float ink = 0.0;
	if (kind == 1) {
		// Cross-stitch.
		float d = min(segment(p, vec2(-0.55), vec2(0.55)), segment(p, vec2(-0.55, 0.55), vec2(0.55, -0.55)));
		body = line(d, 0.2);
		ink = line(d, 0.32) - body;
		light = line(d, 0.07);
	} else if (kind == 2) {
		// Cut of the pinking shears: a zigzag from side to side.
		float zig = abs(fract(p.x * 2.6) * 2.0 - 1.0) * 0.36 - 0.18;
		float d = abs(p.y - zig);
		float ends = 1.0 - smoothstep(0.8, 0.95, abs(p.x));
		float open = smoothstep(-0.05, 0.1, t * 6.0 - (p.x + 1.0) * 0.5);
		body = line(d, 0.13) * ends * open;
		ink = (line(d, 0.27) - line(d, 0.13)) * ends * open;
		light = 1.0;
	} else if (kind == 3) {
		// Prick: a dot and four short rays.
		float ray = step(0.45, r) * step(r, 0.85) * line(min(abs(p.x), abs(p.y)), 0.09);
		body = max(line(r, 0.24), ray);
		ink = line(r, 0.36) - line(r, 0.24);
	} else if (kind == 4) {
		// Button print: a ring with two holes.
		float d = abs(r - 0.62);
		body = max(line(d, 0.16), line(length(vec2(abs(p.x) - 0.2, p.y)), 0.12));
		ink = max(line(d, 0.27) - line(d, 0.16), 0.0);
	} else if (kind == 5) {
		// Splash of slime.
		float edge = 0.6 + 0.16 * sin(a * 5.0 + seed) + 0.1 * sin(a * 9.0 - seed);
		body = line(r, edge);
		ink = line(r, edge + 0.12) - body;
		light = line(length(p - vec2(-0.18, -0.2)), 0.16);
	} else if (kind == 6) {
		// Musical note: it rises off the floor.
		vec2 q = p + vec2(0.1 * sin(t * 9.0), 0.0);
		float head = length((q - vec2(-0.2, 0.42)) * vec2(1.0, 1.35)) - 0.3;
		float stem = segment(q, vec2(0.06, 0.4), vec2(0.06, -0.62)) - 0.08;
		float flag = segment(q, vec2(0.06, -0.62), vec2(0.52, -0.28)) - 0.11;
		float d = min(head, min(stem, flag));
		body = 1.0 - smoothstep(-0.02, 0.02, d);
		ink = 1.0 - smoothstep(0.1, 0.14, d) - body;
	} else if (kind == 7) {
		// Thump: somebody was flattened here.
		float star = 0.62 + 0.2 * step(0.5, fract(a / 6.2831853 * 9.0 + seed));
		body = line(r, star) * step(0.4, r);
		ink = line(r, star + 0.12) - line(r, star);
		light = step(r, 0.5);
	} else if (kind == 8) {
		// Drop of wax.
		float edge = 0.5 + 0.09 * sin(a * 4.0 + seed);
		body = line(r, edge);
		ink = line(r, edge + 0.13) - body;
		light = line(length(p - vec2(-0.14, -0.16)), 0.18);
	} else if (kind == 9) {
		// Wet: ripples.
		float d = min(abs(r - 0.35 - 0.4 * t), abs(r - 0.1 - 0.4 * t));
		body = line(d, 0.09);
		light = 0.6;
	} else if (kind == 10) {
		// A stretch of the tape measure.
		float band = step(abs(p.y), 0.26) * step(abs(p.x), 0.9);
		float tick = step(0.7, fract(p.x * 3.5)) * step(-0.26, p.y) * step(p.y, 0.05);
		body = band;
		ink = step(abs(p.y), 0.36) * step(abs(p.x), 0.96) - band + band * tick;
	} else if (kind == 11) {
		// Loops of string around somebody.
		float d = min(abs(length(p * vec2(1.0, 1.5)) - 0.72), abs(length((p - vec2(0.05, 0.1)) * vec2(1.0, 1.7)) - 0.55));
		body = line(d, 0.085);
		ink = line(d, 0.17) - body;
	} else if (kind == 12) {
		// Spark of the ballerina: a small star.
		vec2 q = pow(abs(p) + 0.0001, vec2(0.55));
		body = smoothstep(0.0, 0.08, 0.95 - (q.x + q.y));
		ink = smoothstep(0.0, 0.08, 1.1 - (q.x + q.y)) - body;
		light = body * (1.0 - r);
	} else {
		// Bump: three short lines where two of them met.
		float d = min(segment(p, vec2(-0.7, 0.2), vec2(-0.4, -0.3)), min(segment(p, vec2(0.0, -0.1), vec2(0.0, -0.75)), segment(p, vec2(0.7, 0.2), vec2(0.4, -0.3))));
		body = line(d, 0.13);
		ink = line(d, 0.24) - body;
	}
	body = clamp(body, 0.0, 1.0);
	ink = clamp(ink, 0.0, 1.0);
	vec3 color = mix(v_color.rgb, vec3(1.0), clamp(light, 0.0, 1.0) * 0.6);
	ALBEDO = mix(color, vec3(0.1, 0.06, 0.13), ink / max(ink + body, 0.001));
	ALPHA = max(body, ink * 0.75) * fade * v_color.a;
}
