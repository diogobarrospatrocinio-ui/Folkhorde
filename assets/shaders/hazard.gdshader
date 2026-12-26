// Attacks marked on the ground (HazardSystem): one MultiMesh of quads, drawn over the units so
// a mark is still read under a big horde. Per instance:
//   COLOR            rgb = colour, a = seconds that the blow takes to run along the line
//   INSTANCE_CUSTOM  x = part of the warning already gone (0..1), y = seconds since the blow
//                    (0 before it; below 0 = golden: minus the part of the last moment that is
//                    still left, only for the baby sock), z = 0 circle / 1 line, w = radius (circle) or
//                    length / width (line)
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;

group_uniforms fill;
// How much of the horde the mark covers: the part still to come and the part that is full.
uniform float waiting_alpha : hint_range(0.0, 1.0) = 0.46;
uniform float full_alpha : hint_range(0.0, 1.0) = 0.7;
uniform float arrow_alpha : hint_range(0.0, 1.0) = 0.5;
group_uniforms border;
// Metres; never thinner on the screen than the pixels below.
uniform float light_width = 0.17;
uniform float dark_width = 0.13;
uniform float light_pixels = 2.6;
uniform float dark_pixels = 1.8;
uniform vec3 light_color : source_color = vec3(1.0, 0.97, 0.88);
uniform vec3 gold_color : source_color = vec3(1.0, 0.74, 0.08);
// Golden: a ring closes on the border from this far outside (metres).
uniform float closing_from = 1.5;
uniform vec3 dark_color : source_color = vec3(0.1, 0.0, 0.02);
group_uniforms;

varying vec4 v_color;
varying vec4 v_data;
// Half sizes of the mark in metres.
varying flat vec2 v_half;
// How much bigger than the mark the quad is, so that the closing ring fits.
varying flat vec2 v_room;

void vertex() {
	v_color = COLOR;
	v_data = INSTANCE_CUSTOM;
	v_half = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[2].xyz));
	v_room = vec2(1.0);
	if (INSTANCE_CUSTOM.y < 0.0) {
		v_room = 1.0 + (closing_from + 0.4) / max(v_half, vec2(0.01));
		VERTEX.xz *= v_room;
	}
}

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * v_room;
	float progress = v_data.x;
	float after = max(v_data.y, 0.0);
	float gold = step(v_data.y, -0.001);
	bool line = v_data.z > 0.5;
	// Blinks faster as the blow comes closer.
	float blink = 0.5 + 0.5 * sin(progress * progress * 42.0);
	vec3 color = v_color.rgb;
	// Metres from here to the border, inwards.
	float inwards = line
			? min((1.0 - abs(p.x)) * v_half.x, (1.0 - abs(p.y)) * v_half.y)
			: (1.0 - length(p)) * v_half.x;
	float px = max(fwidth(inwards), 0.0001);
	float inside = smoothstep(0.0, px, inwards);
	// The black line outside keeps the light one apart from a golden horde.
	float dark = max(dark_width, dark_pixels * px);
	float light = max(light_width, light_pixels * px);
	float dark_edge = 1.0 - smoothstep(dark - px * 0.5, dark + px * 0.5, inwards);
	float light_edge = (1.0 - dark_edge) * (1.0 - smoothstep(dark + light - px * 0.5, dark + light + px * 0.5, inwards));
	float along = p.y * 0.5 + 0.5;
	float full = line ? step(along, progress) : 1.0 - smoothstep(progress - 0.02, progress, length(p));
	float alpha = mix(waiting_alpha, full_alpha, full);
	if (line) {
		// UV.y runs along the line; the plane's back edge (UV.y = 1) is +Z = forward.
		// Arrows that run along the line show where the blow comes from.
		float arrows = fract(along * v_data.w * 0.8 + abs(p.x) * 0.45 - TIME * 2.2);
		float arrow = smoothstep(0.6, 0.66, arrows) * (1.0 - smoothstep(0.94, 1.0, arrows)) * (1.0 - smoothstep(0.62, 0.7, abs(p.x)));
		color = mix(color, light_color, arrow * arrow_alpha);
		alpha = mix(alpha, 0.85, arrow * arrow_alpha);
	}
	float glow = 0.0;
	if (after > 0.0) {
		if (line) {
			float front = after / max(v_color.a, 0.05);
			glow = 1.0 - smoothstep(0.0, 0.16, abs(along - front));
			alpha = max(alpha * step(front, along), glow);
			color = mix(color, light_color, glow);
		} else {
			// The blow: a white-hot flash that fades.
			float left = clamp(1.0 - after / 0.22, 0.0, 1.0);
			alpha = left * 0.9;
			color = mix(color, light_color, left);
		}
	}
	float edge = max(dark_edge, light_edge);
	vec3 border = mix(light_color, mix(v_color.rgb, light_color, 0.35), blink * progress * 0.6);
	color = mix(color, border, light_edge * (1.0 - glow));
	color = mix(color, dark_color, dark_edge * (1.0 - glow));
	float still = after > 0.0 ? (line ? step(after / max(v_color.a, 0.05), along) : 1.0 - after / 0.22) : 1.0;
	alpha = max(alpha, edge * 0.96 * clamp(still, 0.0, 1.0));
	if (line && after > v_color.a) {
		alpha *= clamp(1.0 - (after - v_color.a) / 0.22, 0.0, 1.0);
	}
	alpha *= inside;
	if (gold > 0.5) {
		// Now is the time to leave: the whole mark is gold, with a white border, and a ring comes
		// from outside and touches the border when the blow lands.
		float beat = 0.5 + 0.5 * sin(TIME * 34.0);
		vec3 lit = mix(gold_color, vec3(1.0, 0.95, 0.6), 0.25 + 0.3 * beat);
		color = mix(lit, light_color, light_edge);
		color = mix(color, dark_color, dark_edge);
		alpha = max(mix(0.62, 0.74, beat), edge * 0.98) * inside;
		vec2 far = (abs(p) - 1.0) * v_half;
		float outwards = line ? length(max(far, 0.0)) : (length(p) - 1.0) * v_half.x;
		float thick = max(0.13, 2.4 * px);
		float ring = 1.0 - smoothstep(thick, thick + px, abs(outwards - closing_from * -v_data.y));
		float rim = 1.0 - smoothstep(thick * 1.9, thick * 1.9 + px, abs(outwards - closing_from * -v_data.y));
		float beyond = (1.0 - inside) * step(0.0, outwards);
		color = mix(color, mix(dark_color, vec3(1.0, 0.86, 0.3), ring), beyond);
		alpha = max(alpha, rim * beyond);
	}
	ALBEDO = color;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
