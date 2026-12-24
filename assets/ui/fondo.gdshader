shader_type canvas_item;
render_mode unshaded;
// Menu / loading backdrop: the spell that is still being cast, torn by the Fracture.

uniform float intensity = 1.0;
uniform float fracture_x = 0.68;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p = p * 2.03 + 11.7;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 p = vec2(UV.x * aspect, UV.y);
	float cx = fracture_x * aspect;
	float t = TIME * 0.035;
	float smoke = fbm(p * 2.6 + vec2(t, -t * 1.7) + fbm(p * 4.0 - t));
	vec3 col = mix(vec3(0.020, 0.022, 0.032), vec3(0.085, 0.090, 0.125), smoke);
	// fracture: a torn vertical seam
	float jag = (noise(vec2(p.y * 7.0, 3.0)) - 0.5) * 0.17 + (noise(vec2(p.y * 31.0, 9.0)) - 0.5) * 0.035 + (p.y - 0.5) * -0.22;
	float d = abs(p.x - cx - jag);
	float open = smoothstep(0.02, 0.35, p.y) * smoothstep(1.0, 0.55, p.y);
	float pulse = 0.85 + 0.15 * sin(TIME * 0.9);
	float core = smoothstep(0.011 * open, 0.0, d);
	float halo = exp(-d / (0.035 + 0.05 * open)) * open * pulse;
	col += vec3(1.0, 0.18, 0.70) * (halo * 0.42 * (0.5 + smoke) + core * 0.9) * intensity;
	col += vec3(1.0, 0.85, 0.95) * smoothstep(0.0028 * open, 0.0, d) * intensity;
	// unfinished incantation circle around it, rune ticks on its rim
	vec2 q = p - vec2(cx, 0.5);
	float r = length(q);
	float ang = atan(q.y, q.x) / TAU + 0.5;
	for (int k = 0; k < 2; k++) {
		float rad = k == 0 ? 0.36 : 0.415;
		float a = fract(ang + TIME * (k == 0 ? 0.008 : -0.005) + float(k) * 0.4);
		float line = smoothstep(0.0016, 0.0, abs(r - rad)) * step(a, k == 0 ? 0.78 : 0.55);
		col = mix(col, vec3(0.69, 0.56, 0.35), line * 0.55 * intensity);
	}
	float cell = fract(ang + TIME * 0.008) * 48.0;
	float mark = step(0.55, hash(vec2(floor(cell), 4.0))) * smoothstep(0.08, 0.04, abs(fract(cell) - 0.5))
		* step(0.375, r) * step(r, 0.375 + 0.028 * hash(vec2(floor(cell), 1.0)));
	col = mix(col, vec3(0.69, 0.56, 0.35), mark * 0.5 * intensity);
	// rising ash
	vec2 g = p * 26.0 + vec2(sin(p.y * 9.0 + TIME * 0.3) * 0.6, TIME * 0.45);
	vec2 id = floor(g);
	float spark = step(0.93, hash(id)) * smoothstep(0.09, 0.0, length(fract(g) - vec2(hash(id + 3.0), hash(id + 7.0))));
	col += mix(vec3(0.6, 0.55, 0.45), vec3(1.0, 0.3, 0.75), halo) * spark * 0.55;
	col *= 1.0 - 0.55 * smoothstep(0.35, 1.0, length((UV - 0.5) * vec2(1.1, 1.0)));
	col *= mix(0.55, 1.0, smoothstep(0.0, 0.5, UV.x));
	COLOR = vec4(col, 1.0);
}
