// Main pass for every common unit type. See unit_common.gdshaderinc for the instance data
// and the animation. Fixed palette: allies have the natural colours of the creature and a thin
// golden outline; enemies are purple and magenta with glowing eyes. Accents (red cap, fire, leaves) keep
// their own colour, pulled a little towards the team. Outside the Aura de Luz enemies get a
// grey outline and look a little dull; inside it they get a gold rim here plus a thick
// pulsing gold outline (unit_outline.gdshader, next pass), the "convertible" signal.
shader_type spatial;
// Etapa 8: the team colours never change with the light of the wave. The units answer to the
// direction of the light but use their own fixed colour for it, and ignore the fog.
render_mode cull_back, specular_disabled, ambient_light_disabled, fog_disabled;

#include "res://assets/shaders/unit_common.gdshaderinc"

group_uniforms team_light;
// sRGB values, as the Compatibility renderer shades.
uniform vec3 key_light = vec3(0.777, 0.756, 1.05);
uniform vec3 fill_light = vec3(0.55, 0.55, 0.946);
// The purified ones: a clean light, so that green is green and brown is brown.
uniform vec3 ally_key_light = vec3(0.86, 0.83, 0.74);
uniform vec3 ally_fill_light = vec3(0.6, 0.62, 0.62);
group_uniforms;

group_uniforms palette;
// Etapa 10: low, so that a full horde is a crowd of creatures and not a glowing stain.
uniform float ally_emission = 0.24;
uniform float ally_brighten = 1.04;
// Natural colours of this type as an ally: body, belly (the light parts of the paint) and spots,
// folds (the dark parts). Never purple or magenta. Alpha 0 of the body = the plain gold of the
// team. Set in the material of each type.
uniform vec4 ally_body : source_color = vec4(1.0, 0.72, 0.2, 0.0);
uniform vec4 ally_belly : source_color = vec4(1.0, 0.92, 0.7, 1.0);
uniform vec4 ally_dark : source_color = vec4(0.25, 0.14, 0.06, 1.0);
uniform float enemy_emission = 0.22;
// How much the accents take from the team colour.
uniform float ally_tint = 0.12;
uniform float enemy_tint = 0.38;
// The eyes of the corrupted glow; purified ones are dark and alive.
uniform vec4 enemy_eye_color : source_color = vec4(1.0, 0.62, 1.0, 1.0);
uniform float enemy_eye_glow = 2.4;
// Corrupted fire is magenta.
uniform vec4 enemy_fire_color : source_color = vec4(1.0, 0.12, 0.75, 1.0);
uniform float fire_glow = 0.8;
uniform float foot_shade = 0.62;
uniform float ally_foot_shade = 0.5;
uniform float veteran_glow = 0.03;
group_uniforms;
// Etapa 8: hunters are crimson all over (their COLOR) and burn at the edges, with a red
// shadow, so they stand out in a purple crowd.
uniform float hunter_tint = 0.85;
uniform float hunter_rim_strength = 1.6;
uniform vec4 hunter_shadow_color : source_color = vec4(0.85, 0.05, 0.03, 1.0);
uniform vec4 convertible_glow : source_color = vec4(1.0, 0.8, 0.3, 1.0);
// Fresnel rim on convertible enemies (edges only, the body stays its own colour).
uniform float rim_strength = 1.3;
uniform float rim_power = 2.5;
// Low quality (Etapa 8): no outline pass, so the body carries the signal by itself: a light edge
// for each team and a golden pulse all over the convertible ones. Set by CrowdManager.
uniform float no_outline = 0.0;
// (the allies a golden one). In both qualities a darker fold just inside the golden line keeps
// each creature apart from the next, so that a full horde is not one yellow stain.
uniform vec4 ally_edge_color : source_color = vec4(1.0, 0.76, 0.26, 1.0);
uniform float ally_edge_dark = 0.5;
uniform vec4 enemy_edge_color : source_color = vec4(0.84, 0.74, 1.0, 1.0);
uniform float edge_strength = 0.75;
uniform float convertible_wash = 0.38;
// Convertible enemies are lifted a little so they read as "lit by the aura".
uniform float inside_brighten = 1.25;
uniform float outside_grey_amount = 0.2;
uniform float outside_darken = 0.9;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// Etapa 5. enemy_color = the type's purple (set per material by CrowdManager): a freshly
// converted ally is purple below a gold line that sweeps down the body ("o roxo escorre").
uniform vec4 enemy_color : source_color = vec4(0.55, 0.2, 0.75, 1.0);
uniform vec4 drain_line_color : source_color = vec4(1.0, 0.95, 0.6, 1.0);
uniform float drain_line_width = 0.18;
// The colours come back stronger just above the line, then settle.
uniform float bloom_height = 0.9;
uniform float bloom_amount = 0.75;
// Elites: a pulsing purple aura (fresnel rim) on the body, plus a purple outline.
uniform vec4 elite_color : source_color = vec4(0.75, 0.25, 1.0, 1.0);
uniform float elite_rim_strength = 2.2;
// Elite Dourada: polished gold with a white-hot rim (allies are matt gold and never glow so).
uniform vec4 golden_color : source_color = vec4(1.0, 0.8, 0.18, 1.0);
uniform float golden_rim_strength = 1.1;
// Look "Horda Encantada" (Etapa 8, challenge 10): body paint of moonlight that flows over the
// allies. The body stays gold, so the team still reads.
uniform float ally_look = 0.0;
uniform vec4 look_color : source_color = vec4(0.1, 0.85, 0.75, 1.0);
// Etapa 6: colour of the status a unit is under (held, confused, slowed).
uniform vec4 held_color : source_color = vec4(0.5, 1.0, 0.45, 1.0);
uniform vec4 confused_color : source_color = vec4(1.0, 0.45, 0.85, 1.0);
uniform vec4 slowed_color : source_color = vec4(0.4, 0.7, 1.0, 1.0);

varying vec4 v_color;
varying vec4 v_paint;
varying flat float v_kind;
varying flat float v_state;
varying flat float v_level;
varying float v_height;
varying vec3 v_model;
varying flat float v_drain;
varying flat float v_elite;
varying flat float v_status;
varying flat float v_hunter;
varying flat float v_golden;

void vertex() {
	v_kind = floor(UV.x + 0.5);
	v_paint = CUSTOM0;
	v_height = VERTEX.y / max(body_half_height, 0.001);
	v_model = VERTEX;
	v_level = unit_level(INSTANCE_CUSTOM);
	v_drain = unit_drain(INSTANCE_CUSTOM);
	v_elite = unit_is_elite(INSTANCE_CUSTOM);
	v_status = unit_status(INSTANCE_CUSTOM);
	v_hunter = unit_is_hunter(INSTANCE_CUSTOM);
	v_golden = unit_is_golden(INSTANCE_CUSTOM);
	v_color = COLOR;
	v_state = unit_state(INSTANCE_CUSTOM, MODEL_MATRIX[3].xyz);
	if (is_kind(v_kind, KIND_SHADOW)) {
		// Stays flat on the ground whatever the unit does.
		VERTEX = unit_turn(VERTEX, INSTANCE_CUSTOM);
		VERTEX.y = (0.02 - MODEL_MATRIX[3].y) / max(length(MODEL_MATRIX[1].xyz), 0.001);
	} else if (unit_part_hidden(v_kind, v_level)) {
		VERTEX = vec3(0.0);
	} else {
		VERTEX = unit_animate(VERTEX, v_kind, UV.y, INSTANCE_CUSTOM, TIME);
	}
	NORMAL = unit_turn(NORMAL, INSTANCE_CUSTOM);
}

void fragment() {
	vec3 smooth_normal = normalize(NORMAL);
	// Flat shading: the normal of the triangle itself, turned to the viewer.
	vec3 flat_normal = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = dot(flat_normal, VIEW) < 0.0 ? -flat_normal : flat_normal;
	if (is_kind(v_kind, KIND_SHADOW)) {
		ALBEDO = v_hunter > 0.5 ? hunter_shadow_color.rgb : v_paint.rgb;
		EMISSION = v_hunter > 0.5 ? hunter_shadow_color.rgb * 0.8 : v_paint.rgb * ally_fill_light;
	} else {
		bool enemy = v_state > 0.5;
		bool fire = is_kind(v_kind, KIND_FLAME) || is_kind(v_kind, KIND_GLOW);
		vec3 team = enemy ? v_color.rgb : mix(v_color.rgb, ally_body.rgb, ally_body.a);
		vec3 own = v_paint.rgb;
		if (enemy && fire) {
			own = mix(own, enemy_fire_color.rgb, 0.7);
		} else {
			own = mix(own, team, v_hunter > 0.5 ? hunter_tint : (enemy ? enemy_tint : ally_tint));
		}
		vec3 shade = team * v_paint.rgb * 2.0;
		if (!enemy && ally_body.a > 0.5) {
			// The grey of the paint chooses between the three colours of the creature.
			float g = v_paint.r * 2.0;
			shade = g < 1.0 ? mix(ally_dark.rgb, ally_body.rgb, smoothstep(0.1, 0.95, g)) : mix(ally_body.rgb, ally_belly.rgb, clamp((g - 1.0) * 2.2, 0.0, 1.0));
		}
		vec3 albedo = mix(shade, own, v_paint.a);
		// Darker near the ground: the body reads as a volume from above.
		albedo *= mix(enemy ? foot_shade : ally_foot_shade, 1.08, clamp(v_height * 0.5 + 0.5, 0.0, 1.0));
		if (!enemy) {
			albedo *= ally_brighten;
		}
		vec3 emission = albedo * (enemy ? enemy_emission : ally_emission);
		if (no_outline > 0.5 && v_hunter < 0.5) {
			float edge = pow(1.0 - clamp(dot(smooth_normal, VIEW), 0.0, 1.0), 3.0);
			if (enemy) {
				emission += enemy_edge_color.rgb * edge * edge_strength;
			}
		}
		if (!enemy) {
			float turned = 1.0 - clamp(dot(smooth_normal, VIEW), 0.0, 1.0);
			float keep = 1.0 - ally_edge_dark * smoothstep(0.42, 0.72, turned);
			albedo *= keep;
			emission *= keep;
			float line = no_outline * smoothstep(0.7, 0.82, turned);
			albedo = mix(albedo, ally_edge_color.rgb, line * 0.8);
			emission += ally_edge_color.rgb * line * 0.35;
		}
		if (v_hunter > 0.5) {
			float rim = pow(1.0 - clamp(dot(smooth_normal, VIEW), 0.0, 1.0), 2.0);
			emission += v_color.rgb * (0.35 + rim * hunter_rim_strength * (0.7 + 0.3 * sin(TIME * 9.0)));
		}
		if (v_state > 1.5 && v_hunter > 0.5) {
			// Not greyed outside the aura: it must be seen coming.
		} else if (v_state > 1.5) {
			float grey = dot(albedo, vec3(0.3, 0.59, 0.11));
			albedo = mix(albedo, vec3(grey), outside_grey_amount) * outside_darken;
		} else if (enemy) {
			float pulse = 0.7 + 0.3 * sin(TIME * 6.0);
			float rim = pow(1.0 - clamp(dot(smooth_normal, VIEW), 0.0, 1.0), rim_power);
			albedo = albedo * inside_brighten;
			emission += convertible_glow.rgb * rim * rim_strength * pulse;
			emission += convertible_glow.rgb * no_outline * convertible_wash * (0.5 + 0.5 * sin(TIME * 6.0));
		} else {
			if (v_level > 1.5) {
				emission += v_color.rgb * veteran_glow * (v_level - 1.0) * (0.75 + 0.25 * sin(TIME * 3.0));
			}
			if (ally_look > 0.5) {
				vec3 at = v_model * 5.0;
				float wave = sin(at.y * 2.2 + sin(at.x * 1.7 + TIME * 1.3) * 1.4 + sin(at.z * 1.9 - TIME) * 1.2 - TIME * 2.0);
				float line = smoothstep(0.62, 0.82, wave);
				albedo = mix(albedo, look_color.rgb, line * 0.9);
				emission = mix(emission, look_color.rgb * 0.45, line);
			}
			if (v_drain > 0.0) {
				// The gold line moves from the top (drain 1) to the feet (drain 0).
				float line = -1.25 + 2.5 * v_drain;
				float below = step(v_height, line);
				albedo = mix(albedo, enemy_color.rgb, below);
				emission = mix(emission, enemy_color.rgb * 0.35, below);
				float back = (1.0 - below) * (1.0 - smoothstep(0.0, bloom_height, v_height - line)) * smoothstep(0.0, 0.2, v_drain);
				float soft = dot(albedo, vec3(0.3, 0.59, 0.11));
				albedo = max(mix(vec3(soft), albedo, 1.0 + bloom_amount * back), vec3(0.0));
				emission += albedo * back * bloom_amount * 0.7;
				float edge = 1.0 - smoothstep(0.0, drain_line_width, abs(v_height - line));
				emission += drain_line_color.rgb * edge * 1.5;
			}
		}
		if (fire) {
			// Fire makes its own light: the moon barely changes it.
			albedo *= 0.25;
			emission = own * fire_glow;
		} else if (is_kind(v_kind, KIND_BLOOM) || is_kind(v_kind, KIND_CROWN)) {
			// The veteran's crown and flower: seen, but not a white dot that hides the creature.
			albedo *= 0.82;
			emission = albedo * 0.2;
		} else if (is_kind(v_kind, KIND_EYE) && enemy) {
			albedo = enemy_eye_color.rgb;
			emission = enemy_eye_color.rgb * enemy_eye_glow;
		}
		if (v_golden > 0.5 && enemy) {
			float rim = pow(1.0 - clamp(dot(smooth_normal, VIEW), 0.0, 1.0), 1.6);
			float shine = 0.7 + 0.3 * sin(TIME * 7.0 + v_height * 3.0);
			if (!is_kind(v_kind, KIND_EYE)) {
				albedo = mix(albedo, golden_color.rgb, 0.85);
			}
			emission += golden_color.rgb * 0.12 * shine + vec3(1.0, 0.95, 0.7) * rim * golden_rim_strength * shine;
		} else if (v_elite > 0.5 && enemy) {
			float rim = pow(1.0 - clamp(dot(smooth_normal, VIEW), 0.0, 1.0), 2.0);
			float pulse = 0.75 + 0.25 * sin(TIME * 4.0);
			emission += elite_color.rgb * rim * elite_rim_strength * pulse;
		}
		if (v_status > 0.5) {
			vec3 tint = v_status < 1.5 ? held_color.rgb : (v_status < 2.5 ? confused_color.rgb : slowed_color.rgb);
			// A moving stripe up the body, so it does not depend on the colour alone.
			// Mixed, not added: gold plus blue would turn white and hide the team.
			float stripe = 0.65 * step(0.68, fract(v_height * 1.2 - TIME * 1.5));
			albedo = mix(albedo, tint, stripe);
			emission = mix(emission, tint * 0.45, stripe);
		}
		float flash = clamp(v_color.a, 0.0, 1.0);
		ALBEDO = mix(albedo, flash_color.rgb, flash);
		EMISSION = emission + ALBEDO * (enemy ? fill_light : ally_fill_light) + flash_color.rgb * flash * 0.8;
	}
}

void light() {
	DIFFUSE_LIGHT += (v_state > 0.5 ? key_light : ally_key_light) * clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
}
