// Zones on the ground (GroundEffects): one MultiMesh of quads. Per instance:
//   COLOR            rgb = colour of the zone's team
//   INSTANCE_CUSTOM  x = birth time, y = lifetime, z = look (0 fire, 1 footprint, 2 acid,
//                    3 magic, 4 ring, 5 rope of the Boleadeira, 6 roots of the forest),
//                    w = random seed
// The marks of the attacks (HazardSystem) are always drawn over them.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform float now = 0.0;

varying vec4 v_color;
varying vec4 v_data;
// Radius in metres: the drawings keep their size on a small and on a great wave.
varying float v_radius;

const float TURN = 6.2831853;

void vertex() {
	v_color = COLOR;
	v_data = INSTANCE_CUSTOM;
	v_radius = max(length(MODEL_MATRIX[0].xyz), 0.01);
}

float blob(vec2 p, vec2 center, vec2 size) {
	vec2 d = (p - center) / size;
	return 1.0 - smoothstep(0.75, 1.0, length(d));
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x), mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x), f.y);
}

// A line of half width w around 0, soft at the edges.
float line(float d, float w) {
	return 1.0 - smoothstep(w * 0.6, w, abs(d));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float age = now - v_data.x;
	float left = v_data.y - age;
	float fade = clamp(age * 8.0, 0.0, 1.0) * clamp(left * 2.0, 0.0, 1.0);
	float seed = v_data.w * TURN;
	float angle = atan(p.y, p.x);
	float alpha = 0.0;
	vec3 color = v_color.rgb;
	if (v_data.z < 0.5) {
		// Fire: tongues that lick outwards from burnt ground, in flat steps like a drawing.
		vec2 q = p * 2.4 + vec2(seed, seed * 0.7);
		float tongues = noise(q * 1.5 + vec2(sin(angle) * 0.6, -now * 2.6)) * 0.62 + noise(q * 3.4 - vec2(now * 0.7, now * 4.2)) * 0.38;
		float heat = (1.0 - r * 0.95) + (tongues - 0.5) * 1.5;
		heat *= 1.0 - smoothstep(0.8, 1.0, r);
		// Our own fire is mostly burnt ground with small flames: the horde that stands on it
		// keeps its colours. The purple fire of the enemies hurts, so it burns whole.
		float ours = step(v_color.b, v_color.g);
		heat -= 0.3 * ours;
		float burnt = mix(0.45, 0.5, ours) * (1.0 - smoothstep(0.5, 0.92, r));
		float flame = smoothstep(0.36, 0.42, heat);
		color = mix(color * 0.12, color * mix(0.8, 0.72, ours), flame);
		color = mix(color, v_color.rgb * 1.1, smoothstep(0.62, 0.68, heat));
		color = mix(color, mix(v_color.rgb, vec3(1.0, 0.98, 0.72), 0.6), smoothstep(1.0, 1.06, heat));
		alpha = max(burnt, flame * 0.88);
	} else if (v_data.z < 1.5) {
		// Backward footprint: heel and toes pressed into the ground, with a glowing edge.
		float foot = blob(p, vec2(0.0, 0.25), vec2(0.34, 0.5));
		foot = max(foot, blob(p, vec2(-0.3, -0.42), vec2(0.15, 0.2)));
		foot = max(foot, blob(p, vec2(0.0, -0.52), vec2(0.15, 0.2)));
		foot = max(foot, blob(p, vec2(0.3, -0.42), vec2(0.15, 0.2)));
		float heart = blob(p, vec2(0.0, 0.27), vec2(0.2, 0.34));
		color = mix(color, color * 0.45, heart);
		alpha = max(foot * 0.85, 0.1 * (1.0 - smoothstep(0.5, 1.0, r)));
	} else if (v_data.z < 2.5) {
		// Acid pool: a thick liquid with a bright shore and bubbles that swell and burst.
		float shore = 0.8 + 0.08 * sin(angle * 3.0 + now * 1.6 + seed) + 0.05 * sin(angle * 7.0 - now * 1.1);
		float body = 1.0 - smoothstep(shore - 0.03, shore, r);
		float rim = body * smoothstep(shore - 0.17, shore - 0.05, r);
		vec2 grid = p * 3.2 + vec2(seed);
		vec2 cell = floor(grid);
		float phase = fract(now * 0.8 + hash(cell) * 5.0);
		vec2 middle = vec2(0.3) + 0.4 * vec2(hash(cell + 3.1), hash(cell + 7.7));
		float d = length(fract(grid) - middle);
		float size = 0.27 * phase;
		float bubble = line(d - size, 0.07) * (1.0 - phase * phase) + (1.0 - smoothstep(0.0, 0.07, length(fract(grid) - middle + vec2(size * 0.4)))) * 0.8;
		color = mix(color * 0.6, color, 0.4 + 0.6 * noise(p * 4.0 + vec2(now * 0.3, seed)));
		color = mix(color, mix(v_color.rgb, vec3(1.0), 0.45), clamp(rim + bubble * step(r, shore - 0.15), 0.0, 1.0));
		alpha = body * (0.6 + 0.3 * clamp(rim + bubble, 0.0, 1.0));
	} else if (v_data.z > 3.5 && v_data.z < 4.5) {
		// A wave of sound: a front, a zigzag drawn behind it and echoes that fade.
		float front = clamp(age / max(v_data.y, 0.01), 0.0, 1.0);
		front = 1.0 - pow(1.0 - front, 1.6);
		float metres = (front - r) * v_radius;
		float zig = abs(fract(angle / TURN * max(floor(v_radius * front * 5.0 + 6.0), 6.0)) * 2.0 - 1.0);
		float drawing = max(line(metres - 0.1, 0.12), line(metres - 0.42 - 0.3 * zig, 0.1));
		drawing = max(drawing, line(metres - 0.98, 0.07));
		float wake = step(0.0, metres) * exp(-max(metres, 0.0) * 1.1) * 0.35;
		float echo = line(metres - 1.9, 0.1) * 0.35;
		color = mix(color, vec3(1.0), drawing * 0.35);
		alpha = clamp(drawing * 0.95 + wake + echo, 0.0, 1.0) * (1.0 - pow(front, 3.0)) * (1.0 - smoothstep(0.98, 1.0, r));
		fade = 1.0;
	} else if (v_data.z > 4.5 && v_data.z < 5.5) {
		// Boleadeira: three turns of rope and the three stones that close them.
		float turning = angle + min(age, 0.35) * 14.0;
		float rope = 0.0;
		for (int k = 0; k < 3; k++) {
			float wobble = 0.05 * sin(angle * 2.0 + float(k) * 2.1 + seed);
			rope = max(rope, line(r - 0.44 - 0.13 * float(k) - wobble, 0.05));
		}
		float braid = 0.65 + 0.35 * step(0.5, fract(angle * 7.0 + r * 6.0));
		float third = mod(turning + seed, TURN / 3.0) - TURN / 6.0;
		vec2 to_stone = vec2(cos(third), sin(third)) * r - vec2(0.8, 0.0);
		float stone = 1.0 - smoothstep(0.13, 0.17, length(to_stone));
		float shine = 1.0 - smoothstep(0.02, 0.08, length(to_stone - vec2(0.04, 0.04)));
		color = mix(color * braid, mix(vec3(0.55, 0.54, 0.5), vec3(1.0), shine), stone);
		alpha = max(rope, stone) * 0.95;
	} else if (v_data.z > 5.5) {
		// Roots of the forest: they run from the centre, split and flower, then sink back.
		float reach = clamp(age * 2.6, 0.0, 1.0);
		float metres = r * v_radius;
		float roots = 0.0;
		float bark = 0.0;
		for (int k = 0; k < 2; k++) {
			float many = k == 0 ? 11.0 : 24.0;
			float bend = (noise(vec2(metres * 0.32 + float(k) * 9.0, seed)) - 0.5) * 0.7 + (noise(vec2(metres * 1.1, seed + 4.0)) - 0.5) * 0.16;
			float turn = angle / TURN * many + bend * (k == 0 ? 1.6 : 2.6) + float(k) * 0.5;
			float across = abs(fract(turn) - 0.5) / many * TURN * metres;
			float thick = (k == 0 ? 0.42 : 0.2) * (1.0 - 0.75 * r) * (0.7 + 0.6 * hash(vec2(floor(turn), float(k))));
			float begin = k == 0 ? 0.0 : 0.16;
			float one = (1.0 - smoothstep(thick * 0.7, thick, across)) * step(begin, r);
			roots = max(roots, one);
			bark = max(bark, one * (1.0 - smoothstep(0.0, thick * 0.55, across)));
		}
		// Small flowers beside the roots.
		vec2 grid = p * v_radius * 0.55;
		vec2 cell = floor(grid);
		vec2 place = fract(grid) - 0.3 - 0.4 * vec2(hash(cell), hash(cell + 5.0));
		float petals = 0.13 + 0.06 * cos(atan(place.y, place.x) * 5.0);
		float bloom = step(0.8, hash(cell + 11.0)) * (1.0 - smoothstep(petals * 0.8, petals, length(place) * clamp(1.6 - age, 0.8, 9.0)));
		float shown = 1.0 - smoothstep(reach - 0.04, reach, r);
		float front = line((reach - r) * v_radius - 0.4, 0.5) * (1.0 - reach);
		color = mix(color * 0.5, mix(color, vec3(1.0, 1.0, 0.7), 0.25), bark);
		color = mix(color, vec3(1.0, 0.92, 0.72), max(bloom, front));
		alpha = max(max(roots * 0.9, bloom) * shown, front * 0.7) * (1.0 - smoothstep(0.94, 1.0, r));
	} else {
		// Magic circle: two rims, a turning star between them and a slow swirl.
		float rim = max(line(r - 0.93, 0.05), line(r - 0.66, 0.025));
		float star_angle = mod(angle + now * 0.7, TURN / 5.0) - TURN / 10.0;
		float star = line(r * cos(abs(star_angle) - TURN / 5.0 + 0.0) + 0.0 - 0.21, 0.03) * step(r, 0.66);
		float ticks = step(0.7, fract((angle - now * 0.5) / TURN * 20.0)) * step(0.72, r) * step(r, 0.86);
		float swirl = 0.5 + 0.5 * sin(angle * 3.0 + r * 9.0 - now * 4.0);
		color = mix(color, vec3(1.0), 0.35 * max(rim, max(star, ticks)));
		alpha = clamp(0.95 * rim + 0.75 * star + 0.7 * ticks + (0.22 + 0.22 * swirl) * (1.0 - smoothstep(0.92, 1.0, r)), 0.0, 1.0);
	}
	ALBEDO = color;
	ALPHA = alpha * fade;
}
