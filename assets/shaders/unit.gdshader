// Shared shader for every common unit type (one ShaderMaterial per type).
// Per instance (MultiMesh):
//   COLOR            team colour (enemy base colour or ally gold)
//   INSTANCE_CUSTOM  x = animation phase (0..1), y = 1 for enemies / 0 for allies,
//                    zw = facing direction on the ground plane (x, z), not normalised
// The instance transform holds position and level scale only; facing is applied here.
shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled;

uniform vec3 guardian_position = vec3(0.0);
uniform float aura_radius = 4.0;
uniform vec4 convertible_glow : source_color = vec4(1.0, 0.78, 0.3, 1.0);
uniform float glow_strength = 0.9;
// Enemies inside the aura lean toward gold; outside they are desaturated toward grey.
uniform float inside_gold_amount = 0.8;
uniform float outside_grey_amount = 0.85;
uniform float outside_darken = 1.0;
uniform float ally_emission = 0.18;
uniform float hop_height = 0.08;
uniform float hop_speed = 9.0;
uniform float squash_amount = 0.06;

varying vec4 v_color;
// 0 = ally, 1 = enemy inside the aura (convertible), 2 = enemy outside the aura.
varying float v_state;

void vertex() {
	vec4 custom = INSTANCE_CUSTOM;
	float phase = custom.x * 6.2831853;
	vec2 dir = custom.zw;
	float len = length(dir);
	dir = len > 0.0001 ? dir / len : vec2(0.0, -1.0);
	// Rotation around Y that makes local -Z point along dir.
	float s = -dir.x;
	float c = -dir.y;
	float wave = sin(TIME * hop_speed + phase);
	vec3 v = VERTEX;
	v.y *= 1.0 + squash_amount * wave;
	v.xz *= 1.0 - squash_amount * 0.5 * wave;
	VERTEX = vec3(c * v.x + s * v.z, v.y + hop_height * max(wave, 0.0), -s * v.x + c * v.z);
	NORMAL = vec3(c * NORMAL.x + s * NORMAL.z, NORMAL.y, -s * NORMAL.x + c * NORMAL.z);
	v_color = COLOR;
	vec3 world = MODEL_MATRIX[3].xyz;
	float inside = step(distance(world.xz, guardian_position.xz), aura_radius);
	v_state = custom.y > 0.5 ? (inside > 0.5 ? 1.0 : 2.0) : 0.0;
}

void fragment() {
	vec3 albedo = v_color.rgb;
	if (v_state > 1.5) {
		float grey = dot(albedo, vec3(0.3, 0.59, 0.11));
		albedo = mix(albedo, vec3(grey), outside_grey_amount) * outside_darken;
		ALBEDO = albedo;
	} else if (v_state > 0.5) {
		float pulse = 0.75 + 0.25 * sin(TIME * 6.0);
		ALBEDO = mix(albedo, convertible_glow.rgb, inside_gold_amount);
		EMISSION = convertible_glow.rgb * glow_strength * pulse;
	} else {
		ALBEDO = albedo;
		EMISSION = albedo * ally_emission;
	}
}
