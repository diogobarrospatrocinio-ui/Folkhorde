// Main pass for every common unit type: the toys of the horde. See unit_common.gdshaderinc for
// the instance data and the animation, and night.gdshaderinc for the light of the bedroom.
//   Enemy: the paint faded to a cold mauve, eyes that are only purple light, jerks of a puppet.
//   Ally: the bright paint of the toy, painted eyes, a thin golden outline (unit_outline).
// During the conversion (drain 1 to 0) the colours come back from the top to the feet. Purple
// and magenta belong to the enemies only.
shader_type spatial;
render_mode cull_back, unshaded, shadows_disabled, fog_disabled;

#include "res://assets/brinquedos/shaders/toy_unit.gdshaderinc"
#include "res://assets/brinquedos/shaders/night.gdshaderinc"

group_uniforms palette;
uniform vec4 enemy_cloth : source_color = vec4(0.62, 0.52, 0.78, 1.0);
uniform float enemy_own_colour = 0.26;
uniform float enemy_dark = 1.08;
uniform vec4 enemy_eye_color : source_color = vec4(0.72, 0.22, 1.0, 1.0);
uniform float ally_light = 0.18;
// Sparks of an enemy are magenta.
uniform vec4 enemy_fire_color : source_color = vec4(1.0, 0.12, 0.75, 1.0);
uniform float veteran_glow = 0.05;
group_uniforms;
// Etapa 8: hunters are crimson all over (their COLOR) and burn at the edges, with a red
// shadow, so they stand out in a purple crowd.
uniform float hunter_tint = 0.8;
uniform float hunter_rim_strength = 0.9;
uniform vec4 hunter_shadow_color : source_color = vec4(0.85, 0.05, 0.03, 1.0);
// The toys whose thread can be cut now (inside the light) have a golden edge here plus a thick
// pulsing outline (next pass).
uniform vec4 convertible_glow : source_color = vec4(1.0, 0.8, 0.3, 1.0);
uniform float rim_strength = 0.6;
uniform float rim_power = 2.5;
// Low quality (Etapa 8): no outline pass, so the body carries the signal by itself: a light edge
// for each team and a golden pulse all over the convertible ones. Set by CrowdManager.
uniform float no_outline = 0.0;
uniform vec4 ally_edge_color : source_color = vec4(1.0, 0.76, 0.26, 1.0);
uniform vec4 enemy_edge_color : source_color = vec4(0.84, 0.74, 1.0, 1.0);
uniform float edge_strength = 0.5;
uniform float convertible_wash = 0.26;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// The purple of the type (set per material by CrowdManager).
uniform vec4 enemy_color : source_color = vec4(0.55, 0.2, 0.75, 1.0);
uniform vec4 drain_line_color : source_color = vec4(1.0, 0.95, 0.6, 1.0);
uniform float drain_line_width = 0.24;
// Elites: a pulsing purple edge on the body, plus a purple outline.
uniform vec4 elite_color : source_color = vec4(0.75, 0.25, 1.0, 1.0);
uniform float elite_rim_strength = 1.3;
// Golden elite: polished gold with a white-hot edge.
uniform vec4 golden_color : source_color = vec4(1.0, 0.8, 0.18, 1.0);
uniform float golden_rim_strength = 0.8;
// Look of the horde (Etapa 8, challenge 10): glitter that flows over the allies.
uniform float ally_look = 0.0;
uniform vec4 look_color : source_color = vec4(0.1, 0.85, 0.75, 1.0);
// The patch sewn on a Grandão (denim) and on a Chefão (red), and the thread of both.
uniform vec4 big_patch : source_color = vec4(0.24, 0.42, 0.78, 1.0);
uniform vec4 giant_patch : source_color = vec4(0.86, 0.2, 0.22, 1.0);
uniform vec4 patch_thread : source_color = vec4(1.0, 0.95, 0.8, 1.0);
uniform vec4 golden_thread : source_color = vec4(1.0, 0.78, 0.2, 1.0);
// Etapa 6: colour of the status a unit is under (held, confused, slowed).
uniform vec4 held_color : source_color = vec4(0.5, 1.0, 0.45, 1.0);
uniform vec4 confused_color : source_color = vec4(1.0, 0.45, 0.85, 1.0);
uniform vec4 slowed_color : source_color = vec4(0.4, 0.7, 1.0, 1.0);

varying vec4 v_color;
varying vec4 v_paint;
varying vec3 v_world;
varying vec3 v_model;
varying vec3 v_side;
varying float v_height;
varying flat float v_kind;
varying flat float v_state;
varying flat float v_level;
varying flat float v_drain;
varying flat float v_elite;
varying flat float v_status;
varying flat float v_hunter;
varying flat float v_golden;
varying flat float v_hidden;

void vertex() {
	v_kind = floor(UV.x + 0.5);
	v_paint = CUSTOM0;
	v_height = VERTEX.y / max(body_half_height, 0.001);
	v_model = VERTEX;
	v_side = NORMAL;
	v_level = unit_level(INSTANCE_CUSTOM);
	v_drain = unit_drain(INSTANCE_CUSTOM);
	v_elite = unit_is_elite(INSTANCE_CUSTOM);
	v_status = unit_status(INSTANCE_CUSTOM);
	v_hunter = unit_is_hunter(INSTANCE_CUSTOM);
	v_golden = unit_is_golden(INSTANCE_CUSTOM);
	v_color = COLOR;
	v_hidden = unit_in_front(INSTANCE_CUSTOM, MODEL_MATRIX[3].xyz);
	v_state = unit_state(INSTANCE_CUSTOM, MODEL_MATRIX[3].xyz);
	if (is_kind(v_kind, KIND_SHADOW)) {
		// Stays flat on the ground whatever the unit does.
		VERTEX = unit_turn(VERTEX, INSTANCE_CUSTOM);
		VERTEX.y = (0.02 - MODEL_MATRIX[3].y) / max(length(MODEL_MATRIX[1].xyz), 0.001);
	} else if (unit_part_hidden(v_kind, v_level) || (is_kind(v_kind, KIND_PUPIL) && v_state > 0.5)) {
		VERTEX = vec3(0.0);
	} else {
		NORMAL = toy_part(NORMAL, 0.0, v_kind, UV.y, INSTANCE_CUSTOM, TIME);
		VERTEX = toy_animate(VERTEX, v_kind, UV.y, INSTANCE_CUSTOM, TIME);
	}
	NORMAL = unit_turn(NORMAL, INSTANCE_CUSTOM);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// A place on the skin of the toy, seen from the side it faces most, in half heights.
vec2 cloth_place(vec3 m, vec3 n) {
	vec3 a = abs(n);
	if (a.y > a.x && a.y > a.z) {
		return m.xz;
	}
	return a.x > a.z ? m.zy : m.xy;
}

// A square patch with its dashed seam. x = patch, y = thread.
vec2 cloth_patch(vec2 q, float half_side) {
	float edge = max(abs(q.x), abs(q.y)) / half_side;
	float along = abs(q.x) > abs(q.y) ? q.y : q.x;
	float seam = step(0.62, edge) * step(edge, 0.82) * step(0.35, fract(along / half_side * 2.2));
	return vec2(step(edge, 1.0), seam);
}

// Everything in pieces of cloth of four colours, sewn with golden thread (look of the crew).
vec3 cloth_pieces(vec3 paint, vec2 q) {
	vec2 cell = floor(q * 1.25 + 0.5);
	vec2 inside = fract(q * 1.25 + 0.5) - 0.5;
	float pick = mod(cell.x * 2.0 + cell.y * 3.0, 4.0);
	vec3 cloth = pick < 0.5 ? paint : (pick < 1.5 ? vec3(0.95, 0.36, 0.3) : (pick < 2.5 ? vec3(0.2, 0.62, 0.72) : vec3(0.98, 0.74, 0.3)));
	float edge = max(abs(inside.x), abs(inside.y));
	float along = abs(inside.x) > abs(inside.y) ? inside.y : inside.x;
	vec3 color = mix(paint, cloth, 0.75);
	return mix(color, golden_thread.rgb, step(0.4, edge) * step(0.4, fract(along * 5.0)));
}

void fragment() {
	if (left_out(v_hidden, FRAGCOORD.xy)) {
		discard;
	}
	vec3 world_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 to_eye = normalize(CAMERA_POSITION_WORLD - v_world);
	if (is_kind(v_kind, KIND_SHADOW)) {
		vec3 dark = vec3(0.045, 0.065, 0.105) * (1.0 + 1.6 * lamp_light(v_world) * (1.0 - studio)) * (1.0 + 1.5 * night_sun);
		ALBEDO = v_hunter > 0.5 ? hunter_shadow_color.rgb * 0.85 : dark;
	} else {
		bool enemy = v_state > 0.5;
		bool spark = is_kind(v_kind, KIND_FLAME) || is_kind(v_kind, KIND_GLOW);
		float turned = 1.0 - clamp(dot(world_n, to_eye), 0.0, 1.0);
		float grey = dot(v_paint.rgb, vec3(0.3, 0.59, 0.11));
		vec3 faded = mix(vec3(0.3 + 0.75 * grey) * mix(enemy_cloth.rgb, v_color.rgb, enemy ? 0.16 : 0.0) * 1.25, v_paint.rgb, enemy_own_colour) * enemy_dark;
		vec3 paint = enemy ? faded : v_paint.rgb;
		if (v_hunter > 0.5) {
			paint = mix(paint, v_color.rgb * (0.45 + 0.9 * grey), hunter_tint);
		}
		if (v_golden > 0.5 && enemy) {
			paint = mix(paint, golden_color.rgb * (0.55 + 0.6 * grey), 0.88);
		}
		float drain_line = 0.0;
		if (!enemy) {
			vec2 place = cloth_place(v_model / max(body_half_height, 0.001), v_side);
			if (ally_look > 1.5) {
				if (v_kind < 0.5) {
					paint = cloth_pieces(paint, place);
				}
			} else if (ally_look > 0.5) {
				vec3 at = v_model * 5.0;
				float wave = sin(at.y * 2.2 + sin(at.x * 1.7 + TIME * 1.3) * 1.4 + sin(at.z * 1.9 - TIME) * 1.2 - TIME * 2.0);
				paint = mix(paint, look_color.rgb, smoothstep(0.62, 0.82, wave) * 0.9);
			}
			if (v_level > 1.5 && v_kind < 0.5) {
				vec2 sewn = cloth_patch(place - vec2(0.12, 0.12), 0.46);
				paint = mix(paint, v_level > 2.5 ? giant_patch.rgb : big_patch.rgb, sewn.x);
				paint = mix(paint, patch_thread.rgb, sewn.x * sewn.y);
			}
			if (v_drain > 0.0) {
				// The light runs down the toy: its colours are back above the line.
				float line = -1.2 + 2.6 * v_drain;
				paint = mix(paint * 1.12, faded, step(v_height, line));
				drain_line = 1.0 - smoothstep(0.0, drain_line_width, abs(v_height - line));
			}
		}
		if (v_status > 0.5) {
			vec3 tint = v_status < 1.5 ? held_color.rgb : (v_status < 2.5 ? confused_color.rgb : slowed_color.rgb);
			// A moving stripe up the body, so it does not depend on the colour alone.
			paint = mix(paint, tint, 0.65 * step(0.68, fract(v_height * 1.2 - TIME * 1.5)));
		}
		float shade = mix(0.55, 1.0, clamp(v_height * 0.5 + 0.55, 0.0, 1.0));
		float shine = v_paint.a * (enemy ? 0.55 : 0.8);
		vec3 color = night(paint, world_n, v_world, to_eye, shine, shade);
		if (!enemy) {
			color += paint * (ally_light + veteran_glow * (v_level - 1.0)) * shade;
			color = mix(color, ally_edge_color.rgb, no_outline * smoothstep(0.68, 0.82, turned) * 0.85);
		} else {
			float rim = pow(turned, 2.0);
			if (v_hunter > 0.5) {
				color += v_color.rgb * (0.16 + rim * hunter_rim_strength * (0.7 + 0.3 * sin(TIME * 9.0)));
			} else if (no_outline > 0.5) {
				color += enemy_edge_color.rgb * pow(turned, 3.0) * edge_strength;
			}
			if (v_state < 1.5) {
				float pulse = 0.7 + 0.3 * sin(TIME * 6.0);
				color += convertible_glow.rgb * pow(turned, rim_power) * rim_strength * pulse;
				color += convertible_glow.rgb * no_outline * convertible_wash * (0.5 + 0.5 * sin(TIME * 6.0));
			}
			if (v_golden > 0.5) {
				float shimmer = 0.7 + 0.3 * sin(TIME * 7.0 + v_height * 3.0);
				color += golden_color.rgb * 0.22 * shimmer + vec3(1.0, 0.95, 0.7) * rim * golden_rim_strength * shimmer;
			} else if (v_elite > 0.5) {
				color += elite_color.rgb * rim * elite_rim_strength * (0.75 + 0.25 * sin(TIME * 4.0));
			}
			if (is_kind(v_kind, KIND_EYE)) {
				float center = clamp(dot(world_n, to_eye), 0.0, 1.0);
				color = mix(enemy_eye_color.rgb, vec3(0.96, 0.82, 1.0), pow(center, 6.0));
			}
		}
		if (spark) {
			color = enemy ? mix(v_paint.rgb, enemy_fire_color.rgb, 0.7) : v_paint.rgb;
		}
		color += drain_line_color.rgb * drain_line;
		ALBEDO = mix(color, flash_color.rgb, clamp(v_color.a, 0.0, 1.0));
	}
}
