// What the powers of the socks send through the air (SockBits): one quad each, drawn here.
//   COLOR            the colour of the thing (a = strength of the glow)
//   INSTANCE_CUSTOM  x = SockBits.Kind, y = how far it is in its life (0..1), z = the length of a
//                    thread or the number of the flag
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;

uniform vec3 ink : source_color = vec3(0.14, 0.08, 0.2);
uniform vec3 cream : source_color = vec3(1.0, 0.96, 0.86);

varying vec4 v_color;
varying flat vec3 v_data;

void vertex() {
	v_color = COLOR;
	v_data = INSTANCE_CUSTOM.xyz;
}

float heart(vec2 p) {
	p = vec2(abs(p.x), p.y + 0.45) / 1.15;
	if (p.y + p.x > 1.0) {
		return sqrt(dot(p - vec2(0.25, 0.75), p - vec2(0.25, 0.75))) - 0.3535;
	}
	vec2 a = p - vec2(0.0, 1.0);
	vec2 b = p - 0.5 * max(p.x + p.y, 0.0);
	return sqrt(min(dot(a, a), dot(b, b))) * sign(p.x - p.y);
}

float star(vec2 p, float size) {
	float a = atan(p.x, p.y);
	return length(p) * (1.0 + 0.36 * cos(a * 5.0 + 3.14159)) - size;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	p.y = -p.y;
	float kind = v_data.x;
	float u = v_data.y;
	vec3 color = v_color.rgb;
	float alpha = 0.0;
	if (kind < 0.5) {
		// Yarn: two strands around each other, darker at the edges.
		float wave = 0.22 * sin(p.x * (3.0 + v_data.z * 2.4) + TIME * 9.0);
		float d = abs(p.y - wave);
		alpha = (1.0 - smoothstep(0.42, 0.62, d)) * smoothstep(1.0, 0.9, abs(p.x));
		float strand = step(0.5, fract(p.x * v_data.z * 2.2 + p.y * 0.6));
		color = mix(color, vec3(1.0, 0.97, 0.75), strand * 0.6);
		color = mix(color, ink, smoothstep(0.24, 0.46, d) * 0.55);
	} else if (kind < 1.5) {
		float d = heart(p);
		float px = fwidth(d);
		alpha = 1.0 - smoothstep(0.1 - px, 0.1 + px, d);
		color = mix(color, cream, (1.0 - smoothstep(-0.02 - px, -0.02 + px, abs(d + 0.02) - 0.035)));
		color = mix(color, ink, smoothstep(0.03, 0.03 + px, d));
		color += 0.35 * (1.0 - smoothstep(0.1, 0.24, length(p - vec2(-0.32, 0.3))));
	} else if (kind < 2.5) {
		// A square of cloth with dots and its dashed seam.
		float edge = max(abs(p.x), abs(p.y));
		float px = fwidth(edge);
		alpha = (1.0 - smoothstep(0.78 - px, 0.78 + px, edge)) * (1.0 - smoothstep(0.7, 1.0, u));
		vec2 dots = fract(p * 2.2 + 0.5) - 0.5;
		color = mix(color, mix(color, cream, 0.75), 1.0 - smoothstep(0.16, 0.22, length(dots)));
		float along = abs(p.x) > abs(p.y) ? p.y : p.x;
		color = mix(color, cream, step(0.52, edge) * step(edge, 0.62) * step(0.4, fract(along * 4.0)));
		color = mix(color, ink, smoothstep(0.68 - px, 0.68 + px, edge));
	} else if (kind < 3.5) {
		// The balloon swells a little too much at the end.
		float size = 0.28 + 0.62 * smoothstep(0.0, 1.0, u) + 0.06 * sin(u * 9.0);
		float r = length(p) / size;
		float px = fwidth(r);
		alpha = (1.0 - smoothstep(1.0 - px, 1.0 + px, r)) * 0.96;
		color = mix(color, cream, 0.55 * smoothstep(0.9, 0.2, length(p / size - vec2(-0.25, 0.3))));
		color = mix(color, vec3(1.0), 1.0 - smoothstep(0.16, 0.2, length((p / size - vec2(-0.36, 0.42)) * vec2(1.0, 1.5))));
		color = mix(color, color * 0.72, smoothstep(0.5, 0.95, length(p / size - vec2(-0.12, 0.14))));
		color = mix(color, ink, smoothstep(0.9 - px, 0.9 + px, r));
	} else if (kind < 4.5) {
		// It bursts: a crown of gum with drops, and a ring that runs to where it hits.
		float a = atan(p.y, p.x);
		float r = length(p);
		float grow = 1.0 - pow(1.0 - u, 3.0);
		float crown = grow * (0.62 + 0.16 * sin(a * 9.0) + 0.1 * sin(a * 5.0 + 1.0));
		float hollow = crown * smoothstep(0.05, 0.75, u);
		float body = (1.0 - smoothstep(crown - 0.03, crown, r)) * smoothstep(hollow - 0.02, hollow + 0.02, r);
		float ring = 1.0 - smoothstep(0.02, 0.05, abs(r - grow * 0.93));
		float fade = 1.0 - smoothstep(0.55, 1.0, u);
		alpha = max(body * 0.9, ring * 0.85) * fade;
		color = mix(color, cream, max(ring, smoothstep(crown - 0.1, crown - 0.04, r) * 0.6));
	} else if (kind < 5.5) {
		// The flag: a pole and a cloth that waves; the number of stars is the post.
		vec2 pole = p - vec2(-0.72, 0.0);
		float stick = (1.0 - smoothstep(0.035, 0.05, abs(pole.x))) * step(p.y, 0.95);
		float rim = (1.0 - smoothstep(0.065, 0.08, abs(pole.x))) * step(p.y, 0.97);
		float along = (p.x + 0.7) / 1.55;
		float wave = 0.09 * sin(along * 6.0 - TIME * 7.0) * along;
		vec2 q = vec2(along * 2.0 - 1.0, (p.y - 0.46 - wave) / 0.44);
		// Two tails at its end.
		float tail = 1.0 - 0.34 * (1.0 - abs(q.y));
		float inside = max(abs(q.y), step(tail, along) * 2.0 + step(along, 0.0) * 2.0);
		float cloth = 1.0 - smoothstep(0.96, 1.0, inside);
		float hem = max(smoothstep(0.8, 0.84, abs(q.y)), smoothstep(tail - 0.05, tail - 0.03, along));
		color *= 0.86 + 0.22 * sin(along * 6.0 - TIME * 7.0 + 0.8);
		float count = v_data.z;
		for (float n = 0.0; n < 3.0; n += 1.0) {
			if (n < count - 0.5) {
				vec2 at = vec2((along - 0.4 - (n - (count - 1.0) * 0.5) * 0.25) * 1.55, p.y - 0.46 - wave);
				color = mix(color, cream, 1.0 - smoothstep(-0.012, 0.012, star(at, 0.15)));
			}
		}
		color = mix(color, ink, hem);
		color = mix(color, ink, rim * (1.0 - cloth));
		color = mix(color, vec3(0.85, 0.6, 0.3), stick);
		alpha = max(cloth, rim);
	} else {
		// All sewn up: rays of golden light around her.
		float r = length(p);
		float a = atan(p.y, p.x);
		float rays = 0.55 + 0.45 * sin(a * 10.0 + TIME * 1.6);
		alpha = (1.0 - smoothstep(0.35, 1.0, r)) * (0.34 + 0.3 * rays) * v_color.a * (0.9 + 0.1 * sin(TIME * 5.0));
		color = mix(color, cream, 0.35);
	}
	ALBEDO = color;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
