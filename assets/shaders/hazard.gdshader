// Attacks marked on the ground (HazardSystem): one MultiMesh of quads, drawn over the units so
// a mark is still read under a big horde. Per instance:
//   COLOR            rgb = colour, a = seconds that the blow takes to run along the line
//   INSTANCE_CUSTOM  x = part of the warning already gone (0..1), y = seconds since the blow
//                    (0 before it), z = 0 circle / 1 line, w = radius (circle) or
//                    length / width (line)
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;

varying vec4 v_color;
varying vec4 v_data;

void vertex() {
	v_color = COLOR;
	v_data = INSTANCE_CUSTOM;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float progress = v_data.x;
	float after = v_data.y;
	// Blinks faster as the blow comes closer.
	float blink = 0.5 + 0.5 * sin(progress * progress * 42.0);
	vec3 color = v_color.rgb;
	float alpha = 0.0;
	float edge = 0.0;
	float fill = 0.0;
	if (v_data.z < 0.5) {
		float r = length(p);
		float px = fwidth(r);
		float inside = 1.0 - smoothstep(1.0 - px, 1.0, r);
		edge = inside * smoothstep(1.0 - 0.16 / max(v_data.w, 0.2) - px, 1.0 - 0.13 / max(v_data.w, 0.2), r);
		fill = inside * (1.0 - smoothstep(progress - px, progress + px, r));
		alpha = inside * 0.16 + fill * 0.26;
	} else {
		// UV.y runs along the line; the plane's back edge (UV.y = 1) is +Z = forward.
		float along = p.y * 0.5 + 0.5;
		float border = max(abs(p.x), 1.0 - (1.0 - abs(p.y)) * v_data.w);
		edge = smoothstep(0.86, 0.9, border);
		// Arrows that run along the line show where the blow comes from.
		float arrows = fract(along * v_data.w * 0.8 + abs(p.x) * 0.45 - TIME * 2.2);
		float arrow = smoothstep(0.62, 0.7, arrows) * (1.0 - smoothstep(0.92, 1.0, arrows)) * (1.0 - smoothstep(0.7, 0.8, abs(p.x)));
		fill = step(along, progress);
		alpha = 0.16 + fill * 0.2 + arrow * 0.3;
		if (after > 0.0) {
			float front = after / max(v_color.a, 0.05);
			float glow = 1.0 - smoothstep(0.0, 0.16, abs(along - front));
			alpha = max(alpha * step(front, along), glow);
			color = mix(color, vec3(1.0, 0.95, 0.8), glow);
		}
	}
	alpha = max(alpha, edge * (0.75 + 0.25 * blink));
	color = mix(color, vec3(1.0, 0.95, 0.85), clamp(edge * 0.8 + fill * 0.15 * blink, 0.0, 1.0));
	if (after > 0.0 && v_data.z < 0.5) {
		// The blow: a white-hot flash that fades.
		float left = clamp(1.0 - after / 0.22, 0.0, 1.0);
		alpha = step(length(p), 1.0) * left * 0.85;
		color = mix(color, vec3(1.0, 0.95, 0.8), left);
	} else if (after > v_color.a) {
		alpha *= clamp(1.0 - (after - v_color.a) / 0.22, 0.0, 1.0);
	}
	ALBEDO = color;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
