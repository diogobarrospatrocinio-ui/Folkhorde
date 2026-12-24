// The purple threads of the Marionetista: one MultiMesh for all of them (one draw call). Each
// instance is a strip that turns to the camera, brighter near the toy and gone at the top.
//   instance origin = the toy on the ground, COLOR.a = brightness, COLOR.r = 1: marked by a
//   poster (this toy joins the crew wherever it falls): a wide golden thread that trembles
//   INSTANCE_CUSTOM: x = phase, y = cut (0 whole .. 1 gone), z = height of the knot, w = length
//   UV: x = side (-1..1), y = height along the thread (0..1), UV2.x = 0 below the cut, 1 above
shader_type spatial;
render_mode blend_premul_alpha, depth_draw_never, cull_disabled, unshaded, shadows_disabled, fog_disabled;

uniform vec4 core_color : source_color = vec4(0.88, 0.62, 1.0, 1.0);
uniform vec4 halo_color : source_color = vec4(0.58, 0.18, 0.95, 1.0);
uniform vec4 burn_color : source_color = vec4(1.0, 0.85, 0.45, 1.0);
// Metres; never thinner than min_pixels on the screen.
uniform float width = 0.03;
uniform float min_pixels = 1.3;
uniform float halo = 5.0;
uniform float halo_strength = 0.4;
uniform float marked_width = 2.4;

varying vec2 v_at;
varying flat vec4 v_custom;
varying flat float v_light;
varying flat float v_above;
varying flat float v_marked;

void vertex() {
	v_at = UV;
	v_custom = INSTANCE_CUSTOM;
	v_light = COLOR.a;
	v_above = UV2.x;
	v_marked = COLOR.r;
	float cut = INSTANCE_CUSTOM.y;
	float phase = INSTANCE_CUSTOM.x * 6.2831853;
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 world = MODEL_MATRIX[3].xyz + vec3(0.0, INSTANCE_CUSTOM.z, 0.0);
	float h = UV.y * INSTANCE_CUSTOM.w;
	vec3 eye = CAMERA_POSITION_WORLD - world;
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), eye));
	float away = sin(h * 0.7 + TIME * 1.3 + phase) * 0.035 * h + v_marked * sin(TIME * 31.0 + UV.y * 40.0 + phase) * 0.05;
	if (cut > 0.0) {
		if (UV2.x > 0.5) {
			// The end that was cut whips and is pulled up.
			float loose = 1.0 - smoothstep(0.2, 0.75, UV.y);
			h += cut * cut * INSTANCE_CUSTOM.w * 0.45 + cut * 0.35 * loose;
			away += loose * (0.55 * cut * sin(UV.y * 26.0 - cut * 9.0 + phase) + 0.5 * cut);
		} else {
			// What is left on the toy falls and burns away.
			float up = h;
			h = up * cos(cut * 1.7);
			away -= up * sin(cut * 1.7);
		}
	}
	world += vec3(0.0, h, 0.0) + side * away;
	float pixel = 2.0 * length(CAMERA_POSITION_WORLD - world) / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
	world += side * UV.x * max(width * size, pixel * min_pixels) * mix(1.0, marked_width, v_marked) * 0.5 * halo;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world, 1.0);
}

void fragment() {
	float x = abs(v_at.x) * halo;
	float core = 1.0 - smoothstep(0.55, 1.15, x);
	float soft = pow(clamp(1.0 - abs(v_at.x), 0.0, 1.0), 2.2);
	float fade = pow(1.0 - v_at.y, 1.25);
	float cut = v_custom.y;
	vec3 color = core_color.rgb;
	float burn = v_marked;
	if (cut > 0.0) {
		burn = v_above > 0.5 ? (1.0 - smoothstep(0.24, 0.24 + 0.22 * (1.0 - cut), v_at.y)) : 1.0;
		fade *= v_above > 0.5 ? 1.0 - smoothstep(0.35, 1.0, cut) : 1.0 - smoothstep(0.55, 1.0, cut);
	}
	color = mix(color, burn_color.rgb, burn);
	vec3 around = mix(halo_color.rgb, burn_color.rgb * 0.8, burn);
	float a = core * fade * v_light;
	ALBEDO = color * a + around * soft * halo_strength * fade * v_light;
	ALPHA = a;
}
