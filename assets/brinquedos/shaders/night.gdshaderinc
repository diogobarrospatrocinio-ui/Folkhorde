// The light of the bedroom from midnight to sunrise, one function for everything (toys, sock, bear, room,
// rug): the moon through the window, the blue of the night and the warm light of the sock.
// No real lights and no real shadows: it costs the same with 1 or 400 toys on the screen.
// Colours are used as painted (the Compatibility renderer shades in sRGB).

// The window: middle and half size on the wall z = WINDOW_Z; the moonlight travels along MOON.
const float WINDOW_Z = -52.0;
const vec2 WINDOW_AT = vec2(9.0, 31.0);
const vec2 WINDOW_HALF = vec2(9.5, 10.5);
const vec3 MOON = vec3(-0.1525, -0.5719, 0.8060);
const vec3 MOON_COLOR = vec3(0.62, 0.78, 1.0);
const vec3 SKY_COLOR = vec3(0.4, 0.46, 0.66);
const vec3 FLOOR_COLOR = vec3(0.27, 0.23, 0.33);
const float KNEE = 0.68;

// The same for the whole room, set by RoomLight (scripts/gameplay/room_light.gd):
// where the sock is and how far her light goes,
global uniform vec3 night_lamp;
global uniform float night_lamp_radius;
global uniform vec3 night_lamp_color;
// how close the morning is (0 = midnight, 1 = the last wave) and how much sun is in the window.
global uniform float night_dawn;
global uniform float night_sun;

uniform float night_brightness = 1.0;
// 1 = the plain light of a portrait in the menus: no window, no lamp.
uniform float studio = 0.0;

const vec3 DAWN_COLOR = vec3(1.0, 0.72, 0.58);
const vec3 SUN_COLOR = vec3(1.0, 0.8, 0.46);

vec3 window_color() {
	return mix(mix(MOON_COLOR, DAWN_COLOR, smoothstep(0.45, 1.0, night_dawn)), SUN_COLOR * 1.5, night_sun);
}

// The blue of the night opens little by little and turns gold with the sun.
vec3 open_air(float up) {
	vec3 night_air = mix(FLOOR_COLOR, SKY_COLOR, up);
	vec3 dawn_air = mix(vec3(0.33, 0.25, 0.3), vec3(0.56, 0.5, 0.6), up);
	vec3 day_air = mix(vec3(0.62, 0.48, 0.36), vec3(0.98, 0.84, 0.64), up);
	return mix(mix(night_air, dawn_air, smoothstep(0.3, 1.0, night_dawn)), day_air, night_sun);
}

// How much of the light of the window reaches a point (the shape of the panes on the floor).
float window_light(vec3 p) {
	float way = (p.z - WINDOW_Z) / MOON.z;
	vec2 q = p.xy - MOON.xy * way - WINDOW_AT;
	float soft = 0.1 + way * 0.011;
	vec2 inside = 1.0 - smoothstep(WINDOW_HALF - soft, WINDOW_HALF + soft, abs(q));
	float bars = smoothstep(0.45 - soft, 0.45 + soft, abs(q.x)) * smoothstep(0.4 - soft, 0.4 + soft, abs(q.y - 1.5));
	return inside.x * inside.y * bars;
}

// 1 inside the light of the sock, falling fast at its edge, with a faint halo beyond.
float lamp_light(vec3 p) {
	float d = distance(p.xz, night_lamp.xz) / max(night_lamp_radius, 0.01);
	return (1.0 - smoothstep(0.82, 1.03, d)) * (1.0 - 0.35 * d) + 0.2 * exp(-max(d - 0.9, 0.0) * 2.6);
}

vec3 night(vec3 paint, vec3 n, vec3 p, vec3 to_eye, float shine, float shade) {
	float up = n.y * 0.5 + 0.5;
	if (studio > 0.5) {
		vec3 front = normalize(to_eye + vec3(-0.35, 0.75, 0.0));
		vec3 plain = paint * (mix(vec3(0.42, 0.38, 0.48), vec3(0.62, 0.64, 0.72), up) * (0.6 + 0.4 * shade) + vec3(1.0, 0.92, 0.78) * clamp(dot(n, front) * 0.75 + 0.2, 0.0, 1.0) * 0.62);
		return plain * night_brightness + vec3(1.0, 0.95, 0.85) * pow(max(dot(n, front), 0.0), mix(10.0, 70.0, shine)) * shine * 0.5 * step(0.01, shine);
	}
	vec3 outside = window_color();
	vec3 light = open_air(up) * (0.45 + 0.55 * shade);
	float pane = window_light(p) * shade;
	float moon = clamp(dot(n, -MOON) * 0.8 + 0.2, 0.0, 1.0);
	light += outside * moon * (0.3 + 0.62 * pane);
	vec3 to_lamp = normalize(night_lamp + vec3(0.0, 1.7, 0.0) - p);
	float near = lamp_light(p);
	float warm = 0.42 + 0.58 * clamp(dot(n, to_lamp) * 0.7 + 0.3, 0.0, 1.0);
	light += night_lamp_color * near * warm * 0.85 * (1.0 - 0.6 * night_sun);
	vec3 color = paint * light * night_brightness;
	if (shine > 0.01) {
		vec3 h = normalize(to_eye - MOON);
		float tight = mix(10.0, 70.0, shine);
		color += outside * pow(max(dot(n, h), 0.0), tight) * shine * (0.35 + 0.55 * pane);
		h = normalize(to_eye + to_lamp);
		color += night_lamp_color * pow(max(dot(n, h), 0.0), tight) * shine * near * 0.7;
	}
	// The brightest paints bend instead of turning into flat white or yellow.
	float peak = max(color.r, max(color.g, color.b));
	if (peak > KNEE) {
		color *= (KNEE + (1.0 - KNEE) * (1.0 - exp((KNEE - peak) / (1.0 - KNEE)))) / peak;
	}
	return color;
}

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float soft_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}
