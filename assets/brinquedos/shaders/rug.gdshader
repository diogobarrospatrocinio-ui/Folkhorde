// The floor of the bedroom: one flat square. A tufted rug (the arena) over old boards, the moon
// through the window, the painted shadows of the big things and the light of the sock, whose
// edge is a running stitch of golden thread: inside it, threads are cut.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;

#include "res://assets/brinquedos/shaders/night.gdshaderinc"

uniform sampler2D shadows : repeat_disable, filter_linear_mipmap;
uniform float shadow_size = 128.0;
// Half size of the rug.
uniform vec2 rug_half = vec2(29.0, 28.0);
// 0 = the Low quality: no yarn, no wandering edges.
uniform float detail = 1.0;
group_uniforms colours;
uniform vec3 rug_base : source_color = vec3(0.23, 0.34, 0.39);
uniform vec3 rug_light : source_color = vec3(0.34, 0.45, 0.47);
uniform vec3 rug_cream : source_color = vec3(0.68, 0.62, 0.5);
uniform vec3 rug_rust : source_color = vec3(0.5, 0.27, 0.2);
uniform vec3 board : source_color = vec3(0.36, 0.25, 0.18);
uniform vec3 stitch_color : source_color = vec3(1.0, 0.82, 0.42);
group_uniforms;

varying vec3 v_world;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float box_distance(vec2 p, vec2 half_size, float corner) {
	vec2 q = abs(p) - half_size + corner;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - corner;
}

float star_shape(vec2 q, float size) {
	float a = atan(q.x, q.y);
	return length(q) * (1.0 + 0.36 * cos(a * 5.0 + 3.1416)) - size;
}

float line_at(float d, float at, float wide, float soft) {
	return 1.0 - smoothstep(wide * 0.5 - soft, wide * 0.5 + soft, abs(d - at));
}

void fragment() {
	vec2 p = v_world.xz;
	float edge = -box_distance(p, rug_half, 2.2);
	float pixel = max(fwidth(p.x), fwidth(p.y));
	vec3 paint;
	// Twisted yarn sewn in rows; from far away only its average is left.
	float row_at = p.y * 6.2 + 0.35 * soft_noise(p * 0.9);
	float across = fract(row_at) - 0.5;
	float row_seed = hash21(vec2(floor(row_at), 3.0));
	float seen = detail * (1.0 - smoothstep(0.03, 0.1, pixel));
	float twist = p.x * 5.6 + row_seed * 9.0 + across * 1.15 + 0.12 * sin(across * 7.0);
	float strand = abs(fract(twist) - 0.5) * 2.0;
	float loops = sqrt(clamp(1.0 - 3.4 * across * across, 0.0, 1.0)) * (0.55 + 0.45 * smoothstep(1.0, 0.45, strand));
	float grain = 0.5;
	if (detail > 0.5) {
		grain = mix(hash21(vec2(floor(twist), floor(row_at))), soft_noise(vec2(p.x * 1.6 + row_seed * 30.0, floor(row_at))), 0.6);
	}
	float worn = soft_noise(p * 0.33) * 0.6 + soft_noise(p * 0.9 + 7.0) * 0.4;
	float soft = max(pixel, 0.06);
	float frame = 0.0;
	if (edge > 0.0) {
		// Edges wander a little, like in something made by hand.
		float wander = detail > 0.5 ? 1.0 : 0.0;
		float d = edge + (wander > 0.5 ? (soft_noise(p * 1.4) - 0.5) * 0.16 : 0.0);
		paint = mix(rug_base, rug_light, smoothstep(0.35, 0.75, worn) * 0.6);
		// Middle: a moon asleep inside a ring of rays.
		float r = length(p) + (wander > 0.5 ? (soft_noise(p * 1.1 + 3.0) - 0.5) * 0.18 : 0.0);
		float a = atan(p.y, p.x);
		float spoke = abs(fract(a / 6.2832 * 20.0) - 0.5) * 2.0 * 0.157 * r;
		float rays = smoothstep(7.5 - soft, 7.5 + soft, r) * (1.0 - smoothstep(-soft, soft, spoke - 0.62 * (1.0 - (r - 7.5) / 2.3)));
		paint = mix(paint, rug_rust * 1.05, rays * 0.42);
		paint = mix(paint, rug_cream * 0.72, line_at(r, 6.9, 0.4, soft) * 0.6);
		float crescent = (1.0 - smoothstep(5.2 - soft, 5.2 + soft, r)) * smoothstep(4.4 - soft, 4.4 + soft, length(p - vec2(1.9, -0.9)));
		paint = mix(paint, rug_cream * 0.8, crescent * 0.55);
		// Small stars all over the field.
		vec2 g = p / 5.2;
		g.x += 0.5 * mod(floor(g.y), 2.0);
		vec2 cell = floor(g);
		vec2 q = (fract(g) - 0.5) * 5.2;
		q -= (vec2(hash21(cell), hash21(cell + 4.0)) - 0.5) * 1.6;
		float little = 1.0 - smoothstep(-soft, soft, star_shape(q, 0.42 + 0.25 * hash21(cell + 8.0)));
		paint = mix(paint, rug_cream * 0.8, little * 0.5 * smoothstep(10.6, 11.2, r) * step(4.6, d));
		// Border: cream, a rust band of diamonds, cream, and the cord of the edge.
		float band = smoothstep(4.0 + soft, 4.0 - soft, d) * smoothstep(1.3 - soft, 1.3 + soft, d);
		float along = abs(p.x) / rug_half.x > abs(p.y) / rug_half.y ? p.y : p.x;
		float diamond = abs(fract(along / 2.4) - 0.5) * 2.4 + abs(d - 2.65);
		paint = mix(paint, rug_rust, band * 0.85);
		paint = mix(paint, rug_cream, band * (1.0 - smoothstep(0.75 - soft, 0.75 + soft, diamond)) * 0.85);
		paint = mix(paint, rug_base * 0.8, band * (1.0 - smoothstep(0.32 - soft, 0.32 + soft, diamond)));
		paint = mix(paint, rug_cream, max(line_at(d, 4.25, 0.45, soft), line_at(d, 1.05, 0.45, soft)) * 0.85);
		paint = mix(paint, rug_base * 0.7, smoothstep(0.75, 0.6, d));
		paint *= mix(1.0, 0.5 + 0.56 * loops + 0.2 * grain, seen);
		paint *= 0.95 + 0.1 * grain * (1.0 - smoothstep(0.1, 0.3, pixel));
	} else {
		// Boards along X.
		float row = floor(p.y / 2.6);
		float x = p.x + hash21(vec2(row, 1.0)) * 17.0;
		float plank = floor(x / 17.0);
		float tone = hash21(vec2(row, plank));
		float fibre = soft_noise(vec2(p.x * 0.35 + tone * 40.0, p.y * 7.0)) * 0.6 + soft_noise(vec2(p.x * 1.3, p.y * 21.0)) * 0.4 * (1.0 - smoothstep(0.03, 0.1, pixel));
		paint = board * mix(0.74, 1.12, tone) * (0.72 + 0.5 * fibre);
		float gap = min(abs(fract(p.y / 2.6) - 0.5) * -2.6 + 1.3, abs(fract(x / 17.0) - 0.5) * -17.0 + 8.5);
		paint *= mix(0.3, 1.0, smoothstep(0.03, 0.06 + pixel, gap));
		// Fringe of the rug on its two short sides, and its own small shadow.
		float out_x = abs(p.x) - rug_half.x;
		if (out_x > 0.0 && out_x < 1.5 && abs(p.y) < rug_half.y - 0.8) {
			float tassel = fract(p.y * 2.6 + 0.35 * sin(out_x * 3.0 + floor(p.y * 2.6) * 2.0));
			float yarn = (1.0 - smoothstep(0.26, 0.34, abs(tassel - 0.5))) * step(out_x, 1.05 + 0.4 * hash21(vec2(floor(p.y * 2.6), 5.0)));
			paint = mix(paint, rug_cream * 0.9, yarn);
		}
		frame = exp(edge * 2.2) * 0.45;
	}
	vec4 shadow = texture(shadows, p / shadow_size + 0.5);
	float shade = (1.0 - 0.8 * shadow.g) * (1.0 - frame);
	vec3 n = vec3(0.0, 1.0, 0.0);
	vec3 to_eye = normalize(CAMERA_POSITION_WORLD - v_world);
	// The moon does not reach the shadows; the light of the sock does.
	vec3 color = night(paint, n, v_world, to_eye, edge > 0.0 ? 0.0 : 0.16, shade);
	color -= paint * window_color() * (0.3 + 0.62 * window_light(v_world)) * 0.6 * shadow.r * shade;
	// The edge of the light: a running stitch that turns slowly.
	vec2 from = p - night_lamp.xz;
	float reach = length(from);
	float turn = atan(from.y, from.x) + TIME * 0.05;
	float many = floor(night_lamp_radius * 6.2832 / 0.85);
	float dash = abs(fract(turn / 6.2832 * many) - 0.5);
	float thread_wide = max(0.05, pixel * 0.9);
	float sewn = (1.0 - smoothstep(thread_wide, thread_wide + pixel + 0.01, abs(reach - night_lamp_radius))) * (1.0 - smoothstep(0.27, 0.32, dash));
	color = mix(color, stitch_color, sewn * 0.95);
	float hole = (1.0 - smoothstep(0.05, 0.09, abs(reach - night_lamp_radius))) * (1.0 - smoothstep(0.02, 0.05, abs(dash - 0.36)));
	color *= 1.0 - 0.6 * hole * (1.0 - smoothstep(0.03, 0.08, pixel));
	ALBEDO = color;
}
