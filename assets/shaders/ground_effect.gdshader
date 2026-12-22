// Zones on the ground (GroundEffects): one MultiMesh of quads. Per instance:
//   COLOR            rgb = colour of the zone's team
//   INSTANCE_CUSTOM  x = birth time, y = lifetime, z = look (0 fire, 1 footprint, 2 acid,
//                    3 magic, 4 ring, 5 roots), w = random seed
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform float now = 0.0;

varying vec4 v_color;
varying vec4 v_data;

void vertex() {
	v_color = COLOR;
	v_data = INSTANCE_CUSTOM;
}

float blob(vec2 p, vec2 center, vec2 size) {
	vec2 d = (p - center) / size;
	return 1.0 - smoothstep(0.75, 1.0, length(d));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float age = now - v_data.x;
	float left = v_data.y - age;
	float fade = clamp(age * 8.0, 0.0, 1.0) * clamp(left * 2.0, 0.0, 1.0);
	float seed = v_data.w * 6.2831853;
	float angle = atan(p.y, p.x);
	float alpha = 0.0;
	vec3 color = v_color.rgb;
	if (v_data.z < 0.5) {
		// Fire: a flickering ragged disc, hotter in the middle.
		float edge = 0.78 + 0.14 * sin(angle * 5.0 + now * 7.0 + seed) + 0.08 * sin(angle * 9.0 - now * 11.0);
		alpha = 0.75 * (1.0 - smoothstep(edge * 0.55, edge, r));
		color = mix(vec3(1.0, 0.95, 0.55), color, smoothstep(0.0, 0.7, r));
	} else if (v_data.z < 1.5) {
		// Backward footprint: heel and toes.
		float foot = blob(p, vec2(0.0, 0.25), vec2(0.34, 0.5));
		foot = max(foot, blob(p, vec2(-0.3, -0.42), vec2(0.15, 0.2)));
		foot = max(foot, blob(p, vec2(0.0, -0.52), vec2(0.15, 0.2)));
		foot = max(foot, blob(p, vec2(0.3, -0.42), vec2(0.15, 0.2)));
		alpha = max(foot * 0.95, 0.22 * (1.0 - smoothstep(0.8, 1.0, r)));
	} else if (v_data.z < 2.5) {
		// Acid pool: wobbling edge and bubbles.
		float edge = 0.86 + 0.07 * sin(angle * 4.0 + now * 2.0 + seed);
		alpha = 0.5 * (1.0 - smoothstep(edge - 0.08, edge, r));
		float bubbles = sin(p.x * 14.0 + seed + now * 3.0) * sin(p.y * 14.0 - now * 2.0);
		alpha += 0.25 * step(0.75, bubbles) * step(r, edge - 0.1);
	} else if (v_data.z > 3.5 && v_data.z < 4.5) {
		// A wave opening from the centre to the edge.
		float front = clamp(age / max(v_data.y, 0.01), 0.0, 1.0);
		alpha = 0.85 * smoothstep(front - 0.22, front, r) * (1.0 - smoothstep(front, front + 0.03, r)) * (1.0 - front * 0.6);
		fade = 1.0;
	} else if (v_data.z > 4.5) {
		// Roots: crossed crooked lines.
		float bend = 0.12 * sin(r * 14.0 + seed);
		float spokes = abs(sin(angle * 4.0 + bend * 6.0 + seed));
		alpha = 0.8 * (1.0 - smoothstep(0.1, 0.35, spokes * r * 2.0)) * (1.0 - smoothstep(0.85, 1.0, r));
	} else {
		// Magic circle: rim plus a slow swirl.
		float rim = smoothstep(0.82, 0.9, r) * (1.0 - smoothstep(0.96, 1.0, r));
		float swirl = 0.5 + 0.5 * sin(angle * 3.0 + r * 9.0 - now * 4.0);
		alpha = 0.9 * rim + 0.4 * swirl * (1.0 - smoothstep(0.9, 1.0, r));
	}
	ALBEDO = color;
	ALPHA = alpha * fade;
}
