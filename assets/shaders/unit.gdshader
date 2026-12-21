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

varying vec4 v_color;
varying float v_state;

void vertex() {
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
	}
	float flash = clamp(v_color.a, 0.0, 1.0);
	ALBEDO = mix(albedo, flash_color.rgb, flash);
	EMISSION = emission + flash_color.rgb * flash * 0.8;
}
