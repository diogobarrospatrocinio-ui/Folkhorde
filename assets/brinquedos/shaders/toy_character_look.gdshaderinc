// Body of toy_character.gdshader and toy_character_front.gdshader.
#include "res://assets/brinquedos/shaders/toy_character.gdshaderinc"

group_uniforms look;
// Knitting chart: one pixel per stitch; alpha 0 = a hole in the sock.
uniform sampler2D chart : filter_nearest, repeat_enable;
uniform vec2 chart_size = vec2(30.0, 64.0);
uniform vec4 glow_color : source_color = vec4(1.0, 0.78, 0.38, 1.0);
uniform float glow_strength = 1.0;
uniform float flash = 0.0;
uniform vec4 rim_color : source_color = vec4(0.6, 0.75, 1.0, 1.0);
uniform float rim_strength = 0.25;
// Darker near the ground, up to this height.
uniform float shade_height = 1.0;
group_uniforms;
// The game (ModelLook): a colour poured over the paint (golden look, purified boss: only over
// the purple parts), the colour of the glowing eyes and a light around the body (Fury).
group_uniforms game;
uniform vec4 tint_color : source_color = vec4(1.0);
uniform float tint_amount = 0.0;
// Paint of this copy, for things painted white (the wagons in the replay).
uniform vec3 copy_color = vec3(1.0);
uniform float tint_purple_only = 0.0;
uniform vec4 eye_color : source_color = vec4(1.0);
uniform float eye_glow = 0.0;
uniform vec4 aura_color : source_color = vec4(1.0);
uniform float aura_amount = 0.0;
group_uniforms;
// Powers of the socks: patches sewn on the Common one (how many, their colours) and the part of
// the holes of the holey one that is closed. A pixel of a hole keeps in its red the turn in which
// it closes.
group_uniforms powers;
uniform float patches = 0.0;
uniform vec4 patch_low : source_color = vec4(1.0, 0.76, 0.18, 1.0);
uniform vec4 patch_high : source_color = vec4(0.2, 0.72, 0.4, 1.0);
uniform float mended = 0.0;
uniform vec4 mend_color : source_color = vec4(1.0, 0.76, 0.16, 1.0);
group_uniforms;

varying vec3 v_paint;
varying vec3 v_rest;
varying vec3 v_world;
varying vec2 v_fabric;
varying flat float v_stuff;
#ifdef WEAPON_RING
// The weapons around the sock (WeaponRing): three bones each, and how much each one shines
// (level IV: a band of light that runs over it).
uniform float gleam[6];
varying flat float v_gleam;
#endif

void vertex() {
#ifdef WEAPON_RING
	v_gleam = gleam[int(CUSTOM1.x + 0.5) / 3];
#endif
	// COLOR = the paint of each copy (wagons of the train); white for everything else.
	v_paint = is_stuff(CUSTOM1.a, GLOW) ? CUSTOM0.rgb : CUSTOM0.rgb * COLOR.rgb * copy_color;
	v_rest = VERTEX;
	v_fabric = UV2;
	v_stuff = CUSTOM1.a;
	VERTEX = bone_turn(VERTEX, 1.0, CUSTOM1);
	NORMAL = bone_turn(NORMAL, 0.0, CUSTOM1);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
#ifdef IN_FRONT
	POSITION = pull_forward(PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
#endif
}

// Height of the wool at a point of the knit: two slanted strands per stitch, like a V.
// xy = stitch (column, row), z = height, w = how much of the detail can be seen.
vec4 knit(vec2 at) {
	float wide = max(fwidth(at.x), fwidth(at.y));
	float side = fract(at.x);
	float leg = abs(side - 0.5) * 2.0;
	float y = at.y - leg * 0.75;
	vec2 cell = vec2(floor(at.x), floor(y));
	float across = sin(3.14159 * fract(at.x * 2.0));
	float along = fract(y);
	float bead = pow(across, 0.55) * pow(sin(3.14159 * clamp(along * 0.92 + 0.04, 0.0, 1.0)), 0.4);
	return vec4(cell, bead, 1.0 - smoothstep(0.45, 1.1, wide));
}

// A square of cloth over the stitches around [middle], with dots, a dark border and a seam. The
// same patch on both sides of the leg, so that one is always in sight. a = how much of it.
vec4 sewn_patch(vec2 at, vec2 middle, vec3 cloth) {
	vec2 d = vec2(mod(at.x - middle.x + 7.5, 15.0) - 7.5, at.y - middle.y) / vec2(4.6, 5.0);
	d = mat2(vec2(0.98, 0.17), vec2(-0.17, 0.98)) * d;
	float edge = max(abs(d.x), abs(d.y));
	if (edge > 1.0) {
		return vec4(0.0);
	}
	vec2 dots = fract(d * 1.7 + 0.5) - 0.5;
	vec3 color = mix(cloth, vec3(1.0, 0.97, 0.88), step(length(dots), 0.2));
	float along = abs(d.x) > abs(d.y) ? d.y : d.x;
	color = mix(color, vec3(1.0, 0.97, 0.88), step(0.68, edge) * step(edge, 0.82) * step(0.42, fract(along * 3.0)));
	return vec4(edge > 0.88 ? vec3(0.16, 0.1, 0.2) : color, 1.0);
}

vec3 bumped(vec3 n, vec3 p, float height, float amount) {
	vec3 px = dFdx(p);
	vec3 py = dFdy(p);
	vec3 r1 = cross(py, n);
	vec3 r2 = cross(n, px);
	float det = dot(px, r1);
	vec3 slope = sign(det) * (dFdx(height) * r1 + dFdy(height) * r2);
	return normalize(abs(det) * n - slope * amount);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	if (!FRONT_FACING) {
		n = -n;
	}
	vec3 paint = v_paint;
	float shine = 0.0;
	float shade = 1.0;
	float bump = 0.0;
	float bump_size = 0.0;
	vec3 emission = vec3(0.0);
	bool inside = false;
	if (is_stuff(v_stuff, KNIT)) {
		vec4 k = knit(v_fabric);
		vec4 wool = texture(chart, (k.xy + 0.5) / chart_size);
		if (wool.a < 0.5) {
			// Golden thread darns the holes one after the other.
			if (mended * 1.05 < wool.r + 0.02) {
				discard;
			}
			vec2 weave = fract(v_fabric * 1.5) - 0.5;
			wool.rgb = mend_color.rgb * (abs(weave.x) > abs(weave.y) ? 1.0 : 0.72);
			emission = mend_color.rgb * 0.22;
		}
		paint = wool.rgb;
		// Fuzz of each stitch, and the dark between the strands.
		paint *= mix(0.92, 0.5 + 0.62 * k.z, k.w);
		paint *= 0.94 + 0.12 * hash21(k.xy);
		bump = k.z;
		bump_size = 0.016 * k.w;
		inside = !FRONT_FACING;
		if (patches > 0.5 && !inside) {
			vec4 cloth = sewn_patch(v_fabric, vec2(3.4, 13.5), patch_low.rgb);
			if (patches > 1.5 && cloth.a < 0.5) {
				cloth = sewn_patch(v_fabric, vec2(9.6, 24.0), patch_high.rgb);
			}
			paint = mix(paint, cloth.rgb, cloth.a);
			bump_size *= 1.0 - cloth.a;
			emission += cloth.rgb * cloth.a * 0.2;
		}
	} else if (is_stuff(v_stuff, PLASTIC)) {
		shine = 0.9;
	} else if (is_stuff(v_stuff, METAL)) {
		shine = 1.0;
		paint *= 0.7 + 0.5 * n.y;
	} else if (is_stuff(v_stuff, PAPER)) {
		// Lines of print, too small to read.
		vec2 line = v_rest.xy * vec2(34.0, 26.0);
		float ink = step(0.42, fract(line.y)) * step(0.28, hash21(vec2(floor(line.x * 1.3), floor(line.y)))) * step(0.12, fract(v_rest.x * 5.0));
		paint *= 1.0 - 0.42 * ink * (1.0 - smoothstep(0.3, 0.9, fwidth(line.y)));
	} else if (is_stuff(v_stuff, YARN)) {
		// Twisted strands.
		float twist = sin((v_rest.x + v_rest.y * 1.3 + v_rest.z) * 95.0);
		float seen = 1.0 - smoothstep(0.01, 0.035, length(fwidth(v_rest)));
		paint *= 1.0 + 0.2 * twist * seen;
	} else if (is_stuff(v_stuff, GLOW)) {
		float middle = pow(clamp(dot(n, VIEW), 0.0, 1.0), 4.0);
		emission = v_paint * (0.8 + 0.22 * middle + 0.12 * middle * (1.0 - v_paint)) * glow_strength;
		paint = v_paint * 0.15;
	} else if (is_stuff(v_stuff, LINING)) {
		// The light inside the sock comes out through the mouth.
		float deep = 1.0 - smoothstep(0.0, 0.7, v_fabric.y);
		paint *= 1.0 - 0.5 * deep;
		emission = mix(v_paint * 0.2, glow_color.rgb, deep * deep) * (0.2 + 0.5 * deep) * glow_strength;
	} else if (is_stuff(v_stuff, FUR)) {
		// Plush: little tufts that catch the light, longer at the edges.
		float size = 1.0 - smoothstep(0.02, 0.12, length(fwidth(v_rest)));
		float tuft = soft_noise(v_rest.xy * vec2(17.0, 9.0) + v_rest.z * 7.0) * 0.6 + soft_noise(v_rest.zy * vec2(21.0, 12.0) + v_rest.x * 9.0) * 0.4;
		float worn = soft_noise(v_rest.xy * 1.1 + v_rest.z * 0.7);
		paint *= mix(1.0, 0.68 + 0.64 * tuft, 0.35 + 0.65 * size) * mix(0.78, 1.12, worn);
		bump = tuft;
		bump_size = 0.05 * size;
		float edge = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.5);
		paint += paint * edge * 0.9 * (0.5 + tuft);
	} else if (is_stuff(v_stuff, CLOTH)) {
		float weave = sin(v_rest.x * 150.0) * sin((v_rest.y + v_rest.z) * 150.0);
		paint *= 1.0 + 0.08 * weave * (1.0 - smoothstep(0.008, 0.02, length(fwidth(v_rest))));
	} else if (is_stuff(v_stuff, WOOD)) {
		float grain = soft_noise(v_rest.xz * vec2(1.6, 9.0) + v_rest.y * 3.0);
		paint *= 0.84 + 0.3 * grain;
		shine = 0.12;
	}
	else if (is_stuff(v_stuff, PAGE)) {
		// Edges of the pages.
		float line = sin(v_rest.y * 62.0 + 1.5 * soft_noise(v_rest.xz * 2.0));
		paint *= 1.0 + 0.1 * line * (1.0 - smoothstep(0.02, 0.06, fwidth(v_rest.y)));
	} else if (is_stuff(v_stuff, QUILT)) {
		// Patchwork: each square its own cloth, sewn with a running stitch.
		vec2 at = vec2(v_fabric.x / 6.0, v_fabric.y / 2.0);
		vec2 cell = floor(at);
		vec2 in_cell = fract(at);
		float pick = hash21(cell + 3.7);
		vec3 cloth = pick < 0.2 ? vec3(0.2, 0.42, 0.46) : (pick < 0.4 ? vec3(0.72, 0.62, 0.45) : (pick < 0.58 ? vec3(0.62, 0.26, 0.2) : (pick < 0.78 ? vec3(0.24, 0.33, 0.5) : vec3(0.78, 0.55, 0.24))));
		float print_kind = hash21(cell + 9.1);
		vec2 dots = fract(in_cell * vec2(5.0, 3.0)) - 0.5;
		float motif = print_kind < 0.35 ? 1.0 - smoothstep(0.16, 0.24, length(dots)) : (print_kind < 0.65 ? step(0.62, fract(in_cell.x * 6.0)) : 0.0);
		cloth = mix(cloth, cloth * 0.6 + 0.3, motif * 0.7);
		vec2 border = min(in_cell, 1.0 - in_cell) * vec2(1.0, 0.62);
		float sewn = smoothstep(0.0, 0.05, min(border.x, border.y));
		float dash = step(0.45, fract((border.x < border.y ? in_cell.y * 9.0 : in_cell.x * 14.0))) * (1.0 - smoothstep(0.012, 0.03, abs(min(border.x, border.y) - 0.075)));
		paint *= mix(0.55, 1.0, sewn) * cloth;
		paint = mix(paint, vec3(0.9, 0.85, 0.72), dash * 0.7);
	} else if (is_stuff(v_stuff, WALL)) {
		// Faded wallpaper: stripes and small stars.
		float stripe = smoothstep(0.42, 0.5, abs(fract(v_rest.x / 7.0) - 0.5) * 2.0);
		paint *= mix(0.9, 1.06, stripe);
		vec2 g = v_rest.xy / vec2(7.0, 6.0) + vec2(0.25, 0.0);
		g.y += 0.5 * mod(floor(g.x), 2.0);
		vec2 q = (fract(g) - 0.5) * vec2(7.0, 6.0);
		float a = atan(q.y, q.x);
		float star = length(q) * (1.0 + 0.32 * cos(a * 5.0 - 1.57));
		paint = mix(paint, vec3(0.72, 0.68, 0.55), (1.0 - smoothstep(0.42, 0.5, star)) * 0.55);
	} else if (is_stuff(v_stuff, SKY)) {
		vec2 g = v_rest.xy * 0.9;
		vec2 cell = floor(g);
		vec2 q = fract(g) - 0.5 - 0.35 * (vec2(hash21(cell), hash21(cell + 7.0)) - 0.5);
		float star = (1.0 - smoothstep(0.02, 0.09, length(q))) * step(0.72, hash21(cell + 2.0));
		vec2 m = v_rest.xy - vec2(13.7, 25.9);
		float disc = 1.0 - smoothstep(2.9, 3.0, length(m));
		float crater = 0.06 * soft_noise(m * 1.3) + 0.05 * soft_noise(m * 3.1);
		vec3 sky = mix(v_paint * 1.25, v_paint * 0.65, clamp((v_rest.y - 18.0) / 26.0, 0.0, 1.0));
		// Morning: the horizon turns pink, the stars go out and the moon gives way to the sun.
		float low = 1.0 - clamp((v_rest.y - 18.0) / 26.0, 0.0, 1.0);
		sky = mix(sky, mix(vec3(0.3, 0.32, 0.55), vec3(0.95, 0.55, 0.42), low), smoothstep(0.35, 1.0, night_dawn) * 0.85);
		sky = mix(sky, mix(vec3(0.55, 0.78, 0.98), vec3(1.0, 0.86, 0.6), low), night_sun);
		sky += mix(MOON_COLOR, SUN_COLOR, night_sun) * (0.75 + 0.5 * night_sun) * exp(-max(length(m) - 2.9, 0.0) * 0.34);
		sky += vec3(0.8, 0.88, 1.0) * star * (1.0 - smoothstep(0.4, 0.95, night_dawn));
		emission = mix(sky, mix(vec3(0.97, 0.98, 0.92) - crater * 1.8, vec3(1.0, 0.95, 0.72), night_sun), disc);
		paint = vec3(0.0);
	}
	if (tint_amount > 0.0) {
		float light = dot(paint, vec3(0.3, 0.59, 0.11));
		float purple = smoothstep(0.02, 0.16, min(paint.r, paint.b) - paint.g);
		paint = mix(paint, tint_color.rgb * (0.4 + 0.95 * light), tint_amount * mix(1.0, purple, tint_purple_only));
	}
	if (eye_glow > 0.0 && is_stuff(v_stuff, GLOW)) {
		emission = eye_color.rgb * (0.75 + 0.1 * eye_glow);
	}
	if (bump_size > 0.0001) {
		n = bumped(n, VERTEX, bump, bump_size);
	}
	vec3 world_n = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);
	vec3 to_eye = normalize(CAMERA_POSITION_WORLD - v_world);
	shade *= mix(0.55, 1.0, smoothstep(0.0, shade_height, v_world.y));
	vec3 color = night(paint, world_n, v_world, to_eye, shine, shade);
	float rim = pow(1.0 - clamp(dot(world_n, to_eye), 0.0, 1.0), 3.0);
	color += rim_color.rgb * rim * rim_strength * paint;
	color += aura_color.rgb * pow(1.0 - clamp(dot(world_n, to_eye), 0.0, 1.0), 1.7) * aura_amount;
	if (inside) {
		// The back of the wool, seen through a hole or under the cuff: lit from the inside.
		color = paint * 0.35 + glow_color.rgb * 0.75 * glow_strength;
	}
	color += emission;
#ifdef WEAPON_RING
	// Small things far from the camera: a little more light than the room gives, and never dark.
	color = max(color * 1.12, paint * 0.62);
	float band = fract(TIME * 0.55 + (v_world.x + v_world.y - v_world.z) * 0.22);
	color += vec3(1.0, 0.95, 0.7) * v_gleam * (0.03 + 0.5 * smoothstep(0.82, 0.9, band) * (1.0 - smoothstep(0.92, 1.0, band)));
#endif
	ALBEDO = mix(color, vec3(1.0, 0.95, 0.9), flash * 0.75);
#ifdef IN_FRONT
	ALPHA = 1.0;
#endif
}
