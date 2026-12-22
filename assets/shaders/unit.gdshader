// Main pass for every common unit type. See unit_common.gdshaderinc for the instance data.
// Allies are gold all over. Enemies always keep their purple body (design: "aliados
// dourados, inimigos roxos"): outside the Aura de Luz they get a grey outline and look a
// little dull; inside it they get a gold rim here plus a thick pulsing gold outline
// (unit_outline.gdshader, next pass), the "convertible" signal (design section 2).
shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled;

#include "res://assets/shaders/unit_common.gdshaderinc"

uniform vec4 convertible_glow : source_color = vec4(1.0, 0.8, 0.3, 1.0);
// Fresnel rim on convertible enemies (edges only, the body stays its own colour).
uniform float rim_strength = 1.6;
uniform float rim_power = 2.5;
// Convertible enemies are lifted a little so they read as "lit by the aura".
uniform float inside_brighten = 1.25;
uniform float outside_grey_amount = 0.3;
uniform float outside_darken = 0.85;
uniform float ally_emission = 0.75;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// Level marker of veterans: one bright band (level 2) or two (level 3) near the top.
// body_half_height is set per unit type by CrowdManager (model space, before level scale).
uniform float body_half_height = 0.3;
uniform vec4 level_band_color : source_color = vec4(1.0, 1.0, 0.85, 1.0);
uniform float level_band_width = 0.16;
// Etapa 5. enemy_color = the type's purple (set per material by CrowdManager): a freshly
// converted ally is purple below a gold line that sweeps down the body ("o roxo escorre").
uniform vec4 enemy_color : source_color = vec4(0.55, 0.2, 0.75, 1.0);
uniform vec4 drain_line_color : source_color = vec4(1.0, 0.95, 0.6, 1.0);
uniform float drain_line_width = 0.18;
// Elites: a pulsing purple aura (fresnel rim) on the body, plus a purple outline.
uniform vec4 elite_color : source_color = vec4(0.75, 0.25, 1.0, 1.0);
uniform float elite_rim_strength = 2.2;
// Etapa 6: colour of the status a unit is under (held, confused, slowed).
uniform vec4 held_color : source_color = vec4(0.5, 1.0, 0.45, 1.0);
uniform vec4 confused_color : source_color = vec4(1.0, 0.45, 0.85, 1.0);
uniform vec4 slowed_color : source_color = vec4(0.4, 0.7, 1.0, 1.0);

varying vec4 v_color;
varying float v_state;
varying float v_level;
varying float v_height;
varying float v_drain;
varying float v_elite;
varying float v_status;

void vertex() {
	v_height = VERTEX.y / max(body_half_height, 0.001);
	v_level = unit_level(INSTANCE_CUSTOM);
	v_drain = unit_drain(INSTANCE_CUSTOM);
	v_elite = unit_is_elite(INSTANCE_CUSTOM);
	v_status = unit_status(INSTANCE_CUSTOM);
	VERTEX = unit_animate(VERTEX, INSTANCE_CUSTOM, TIME);
	NORMAL = unit_rotate_normal(NORMAL, INSTANCE_CUSTOM);
	v_color = COLOR;
	v_state = unit_state(INSTANCE_CUSTOM, MODEL_MATRIX[3].xyz);
}

void fragment() {
	vec3 albedo = v_color.rgb;
	vec3 emission = vec3(0.0);
	if (v_state > 1.5) {
		float grey = dot(albedo, vec3(0.3, 0.59, 0.11));
		albedo = mix(albedo, vec3(grey), outside_grey_amount) * outside_darken;
	} else if (v_state > 0.5) {
		float pulse = 0.7 + 0.3 * sin(TIME * 6.0);
		float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
		albedo = albedo * inside_brighten;
		emission = convertible_glow.rgb * rim * rim_strength * pulse;
	} else {
		emission = albedo * ally_emission;
		if (v_drain > 0.0) {
			// The gold line moves from the top (drain 1) to the feet (drain 0).
			float line = -1.25 + 2.5 * v_drain;
			float below = step(v_height, line);
			albedo = mix(albedo, enemy_color.rgb, below);
			emission = mix(emission, enemy_color.rgb * 0.35, below);
			float edge = 1.0 - smoothstep(0.0, drain_line_width, abs(v_height - line));
			emission += drain_line_color.rgb * edge * 1.5;
		}
	}
	if (v_elite > 0.5 && v_state > 0.5) {
		float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
		float pulse = 0.75 + 0.25 * sin(TIME * 4.0);
		emission += elite_color.rgb * rim * elite_rim_strength * pulse;
	}
	if (v_status > 0.5) {
		vec3 tint = v_status < 1.5 ? held_color.rgb : (v_status < 2.5 ? confused_color.rgb : slowed_color.rgb);
		// A moving stripe up the body, so it does not depend on the colour alone.
		float stripe = step(0.6, fract(v_height * 1.2 - TIME * 1.5));
		emission += tint * (0.12 + 0.55 * stripe);
	}
	if (v_level > 1.5) {
		float band = step(abs(v_height - 0.55), level_band_width);
		if (v_level > 2.5) {
			band = max(band, step(abs(v_height - 0.1), level_band_width));
		}
		albedo = mix(albedo, level_band_color.rgb, band);
		emission += level_band_color.rgb * band * 0.9;
	}
	float flash = clamp(v_color.a, 0.0, 1.0);
	ALBEDO = mix(albedo, flash_color.rgb, flash);
	EMISSION = emission + flash_color.rgb * flash * 0.8;
}
