// The toys of the horde, one MultiMesh per type. Same data per instance as the units of the game
// (unit_common.gdshaderinc: team, level, drain, statuses), so CrowdManager can feed it.
//   Enemy: the paint faded to a cold mauve, eyes that are only purple light, jerks of a puppet.
//   Ally: the bright paint of the toy, painted eyes, a thin golden outline (toy_unit_outline).
// During the conversion (drain 1 to 0) the colours come back from the top to the feet.
shader_type spatial;
render_mode cull_back, unshaded, shadows_disabled, fog_disabled;

#include "res://assets/brinquedos/shaders/toy_unit.gdshaderinc"
#include "res://assets/brinquedos/shaders/night.gdshaderinc"

group_uniforms palette;
uniform vec4 enemy_cloth : source_color = vec4(0.6, 0.53, 0.74, 1.0);
uniform float enemy_own_colour = 0.3;
uniform float enemy_dark = 1.05;
uniform vec4 enemy_eye : source_color = vec4(0.68, 0.2, 1.0, 1.0);
uniform vec4 drain_line : source_color = vec4(1.0, 0.93, 0.6, 1.0);
uniform float ally_light = 0.16;
group_uniforms;

varying vec4 v_paint;
varying vec3 v_world;
varying float v_height;
varying flat float v_kind;
varying flat float v_enemy;
varying flat float v_drain;
varying flat float v_flash;

void vertex() {
	v_kind = floor(UV.x + 0.5);
	v_paint = CUSTOM0;
	v_enemy = unit_is_enemy(INSTANCE_CUSTOM);
	v_drain = unit_drain(INSTANCE_CUSTOM);
	v_flash = COLOR.a;
	v_height = VERTEX.y / max(body_half_height, 0.001);
	if (is_kind(v_kind, KIND_SHADOW)) {
		VERTEX = unit_turn(VERTEX, INSTANCE_CUSTOM);
		VERTEX.y = (0.02 - MODEL_MATRIX[3].y) / max(length(MODEL_MATRIX[1].xyz), 0.001);
	} else if (is_kind(v_kind, KIND_PUPIL) && v_enemy > 0.5) {
		VERTEX = vec3(0.0);
	} else {
		NORMAL = toy_part(NORMAL, 0.0, v_kind, UV.y, INSTANCE_CUSTOM, TIME);
		VERTEX = toy_animate(VERTEX, v_kind, UV.y, INSTANCE_CUSTOM, TIME);
	}
	NORMAL = unit_turn(NORMAL, INSTANCE_CUSTOM);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 world_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 to_eye = normalize(CAMERA_POSITION_WORLD - v_world);
	if (is_kind(v_kind, KIND_SHADOW)) {
		ALBEDO = vec3(0.045, 0.065, 0.105) * (1.0 + 1.6 * lamp_light(v_world));
	} else {
		float grey = dot(v_paint.rgb, vec3(0.3, 0.59, 0.11));
		vec3 faded = mix(vec3(0.3 + 0.75 * grey) * enemy_cloth.rgb * 1.25, v_paint.rgb, enemy_own_colour) * enemy_dark;
		vec3 paint = v_enemy > 0.5 ? faded : v_paint.rgb;
		float glow_line = 0.0;
		if (v_enemy < 0.5 && v_drain > 0.0) {
			// The light runs down the toy: its colours are back above the line.
			float line = -1.2 + 2.6 * v_drain;
			paint = mix(v_paint.rgb * 1.12, faded, step(v_height, line));
			glow_line = 1.0 - smoothstep(0.0, 0.3, abs(v_height - line));
		}
		float shade = mix(0.55, 1.0, clamp(v_height * 0.5 + 0.55, 0.0, 1.0));
		float shine = v_paint.a * (v_enemy > 0.5 ? 0.55 : 0.8);
		vec3 color = night(paint, world_n, v_world, to_eye, shine, shade);
		if (v_enemy < 0.5) {
			color += paint * ally_light * shade;
		}
		if (is_kind(v_kind, KIND_EYE) && v_enemy > 0.5) {
			float center = clamp(dot(world_n, to_eye), 0.0, 1.0);
			color = mix(enemy_eye.rgb, vec3(0.96, 0.82, 1.0), pow(center, 6.0));
		}
		color += drain_line.rgb * glow_line;
		ALBEDO = mix(color, vec3(1.0), v_flash);
	}
}
