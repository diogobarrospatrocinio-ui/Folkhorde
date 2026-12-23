// The brook: a ribbon over the ground, shallow and clear, with the bed in sight, so that nobody
// takes it for a barrier. UV.x = metres from its middle, UV.y = metres along it.
shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert, shadows_disabled;

uniform sampler2D earth_tile : repeat_enable, filter_linear_mipmap;
uniform sampler2D noise_tile : repeat_enable, filter_linear_mipmap;
uniform float half_width = 0.9;
uniform float flow_speed = 0.55;
uniform vec3 shallow_color : source_color = vec3(0.4, 0.68, 0.62);
uniform vec3 deep_color : source_color = vec3(0.12, 0.36, 0.4);
uniform vec3 light_color : source_color = vec3(0.82, 0.96, 0.94);
uniform float light_amount = 0.5;

varying vec2 ground;

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 at = UV;
	float shore = texture(noise_tile, ground / 5.0).g - 0.5;
	// 0 at the shore, 1 in the middle.
	float inside = half_width - abs(at.x) + shore * 0.42;
	if (inside < 0.0) {
		discard;
	}
	float depth = clamp(inside / half_width, 0.0, 1.0);
	vec2 wave = vec2(texture(noise_tile, vec2(at.x * 0.3, at.y * 0.11 - TIME * flow_speed * 0.12)).g - 0.5, 0.0);
	vec3 bed = texture(earth_tile, ground / 2.6 + wave * 0.05).rgb * 1.25;
	vec3 color = mix(bed * shallow_color * 1.5, deep_color, smoothstep(0.15, 1.0, depth) * 0.62);
	// Two nets of light that slide with the water.
	float net = texture(noise_tile, vec2(at.x * 0.34 + wave.x * 0.3, at.y * 0.16 - TIME * flow_speed * 0.16)).b;
	float net_b = texture(noise_tile, vec2(at.x * 0.5 - wave.x * 0.4 + 0.3, at.y * 0.23 - TIME * flow_speed * 0.27)).b;
	float light = smoothstep(0.35, 0.95, net) * 0.6 + smoothstep(0.5, 0.95, net_b) * 0.5;
	// Foam along the shore.
	float foam = 1.0 - smoothstep(0.03, 0.13, inside + (net - 0.5) * 0.08);
	color = mix(color, light_color, clamp(light * light_amount * (0.35 + 0.65 * depth) + foam * 0.32, 0.0, 0.9));
	ALBEDO = color;
	EMISSION = color * 0.12;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
