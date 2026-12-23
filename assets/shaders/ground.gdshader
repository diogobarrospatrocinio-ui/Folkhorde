// The floor of the forest: one flat square. The map (GroundMap) says where the trails, the
// brook and the paving are; the tiles give the detail. Only looks, always under everything.
shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert, shadows_disabled;

uniform sampler2D map : repeat_disable, filter_linear_mipmap;
uniform sampler2D grass_tile : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D earth_tile : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D leaves_tile : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D stones_tile : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D noise_tile : repeat_enable, filter_linear_mipmap;
group_uniforms place;
// Written by ArenaScenery.
uniform float map_size = 120.0;
uniform float half_size = 30.0;
group_uniforms look;
uniform vec3 grass_light : source_color = vec3(1.16, 1.12, 0.86);
uniform vec3 grass_dark : source_color = vec3(0.66, 0.84, 0.84);
uniform vec3 outside_tint : source_color = vec3(0.52, 0.56, 0.52);
uniform vec3 border_color : source_color = vec3(0.5, 0.62, 0.34);
uniform float border_width = 0.32;
uniform float leaves_inside = 0.5;
uniform float leaves_outside = 1.0;
uniform float grass_size = 5.0;
uniform float brightness = 1.0;
group_uniforms mist;
// Low mist that crawls over the ground, thicker outside the clearing. Written by Arena.
uniform vec3 mist_color : source_color = vec3(0.4, 0.56, 0.6);
uniform float mist_inside = 0.1;
uniform float mist_outside = 0.34;
group_uniforms;
// 0 = Low quality: fewer readings of the textures.
uniform float detail = 1.0;

varying vec2 ground;

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

vec2 turned(vec2 p) {
	return vec2(p.x * 0.83 - p.y * 0.557, p.x * 0.557 + p.y * 0.83);
}

void fragment() {
	vec4 m = texture(map, ground / map_size + 0.5);
	vec3 wide = texture(noise_tile, ground / 31.0).rgb;
	float fine = texture(noise_tile, turned(ground) / 6.5).g;
	float edge = (fine - 0.5) * 0.2;
	vec2 far = abs(ground) - half_size;
	float outwards = max(far.x, far.y);
	float outside = smoothstep(-0.2, 1.6, outwards + (fine - 0.5) * 1.6);

	vec3 color = texture(grass_tile, ground / grass_size).rgb;
	if (detail > 0.5) {
		// The same tile, turned and larger: the repetition disappears.
		color = mix(color, texture(grass_tile, turned(ground) / (grass_size * 1.7)).rgb, smoothstep(0.4, 0.6, wide.g));
	}
	color *= mix(grass_dark, grass_light, smoothstep(0.25, 0.75, wide.r));

	// Bare earth: the trails, some worn spots, the banks of the brook and the forest floor.
	vec3 earth = texture(earth_tile, ground / 4.2).rgb;
	float bare = smoothstep(0.44, 0.56, m.r + edge);
	bare = max(bare, smoothstep(0.7, 0.8, wide.r * 0.6 + fine * 0.42) * 0.75);
	bare = max(bare, outside * smoothstep(0.42, 0.62, wide.g + edge) * 0.8);
	float bank = smoothstep(0.12, 0.3, m.g + edge * 0.6);
	color = mix(color, earth, max(bare, bank));
	// The grass is darker where it meets the earth.
	color *= 1.0 - 0.28 * smoothstep(0.3, 0.44, m.r + edge) * (1.0 - bare);
	color *= mix(vec3(1.0), vec3(0.62, 0.66, 0.68), smoothstep(0.24, 0.46, m.g + edge * 0.4));

	// Old paving: whole in the middle, stone by stone missing towards its border.
	if (m.b > 0.02) {
		vec4 slab = texture(stones_tile, ground / 6.0);
		float there = smoothstep(0.0, 0.05, (m.b - 0.36) * 1.5 - slab.a);
		color = mix(color, slab.rgb, there * 0.82);
	}

	// Fallen leaves, in drifts.
	float drift = mix(leaves_inside * smoothstep(0.5, 0.74, wide.g), leaves_outside, outside);
	vec4 litter = texture(leaves_tile, turned(ground) / 4.6);
	color = mix(color, litter.rgb, litter.a * drift * (1.0 - bank));
	if (detail > 0.5 && outside > 0.01) {
		litter = texture(leaves_tile, ground.yx / 3.7 + 0.37);
		color = mix(color, litter.rgb * 0.85, litter.a * outside * (1.0 - bank));
	}
	color *= mix(vec3(1.0), outside_tint, outside);

	// The border of the clearing: a broken line of light moss.
	float line = 1.0 - smoothstep(border_width * 0.5, border_width * 0.5 + 0.12, abs(outwards - border_width * 0.5 + (fine - 0.5) * 0.35));
	color = mix(color, border_color, line * (0.55 + 0.3 * fine) * step(outwards, 1.0));
	color *= m.a * brightness;

	float crawl = texture(noise_tile, ground / 24.0 + vec2(TIME * 0.007, TIME * 0.004)).r * texture(noise_tile, ground / 13.0 - vec2(TIME * 0.009, 0.0)).g;
	float mist = mix(mist_inside, mist_outside, outside) * smoothstep(0.12, 0.5, crawl);
	ALBEDO = color * (1.0 - mist);
	EMISSION = mist_color * mist;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
