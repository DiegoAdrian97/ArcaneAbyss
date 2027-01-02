shader_type canvas_item;
render_mode unshaded;
uniform sampler2D survey : filter_nearest, repeat_disable;
uniform sampler2D previous : filter_nearest, repeat_disable;
uniform float fade = 1.0;
uniform vec2 origin;
uniform float ppm;
varying vec2 metres;

void vertex() {
	metres = (VERTEX - origin) / max(ppm, 0.0001);
}

float cell(sampler2D mask, ivec2 p) {
	p = clamp(p, ivec2(0), ivec2(2047));
	int b = int(round(texelFetch(mask, ivec2(p.x >> 2, p.y), 0).r * 255.0));
	return 0.5 * float((b >> ((p.x & 3) * 2)) & 3);
}

float reveal(sampler2D mask, vec2 pos) {
	vec2 q = pos * 0.25 - 0.5;
	ivec2 p = ivec2(floor(q));
	vec2 u = smoothstep(vec2(0.0), vec2(1.0), fract(q));
	return mix(mix(cell(mask, p), cell(mask, p + ivec2(1,0)), u.x),
		mix(cell(mask, p + ivec2(0,1)), cell(mask, p + ivec2(1,1)), u.x), u.y);
}

float hash21(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float cloud(vec2 p) {
	vec2 i = floor(p);
	vec2 t = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(hash21(i), hash21(i + vec2(1,0)), t.x),
		mix(hash21(i + vec2(0,1)), hash21(i + vec2(1,1)), t.x), t.y);
}

void fragment() {
	vec2 wind = vec2(TIME * 0.024, -TIME * 0.014);
	float mist = cloud(metres / 180.0 + wind) * 0.55 + cloud(metres / 68.0 - wind) * 0.3
		+ cloud(metres / 22.0 + wind) * 0.15;
	vec2 sample_pos = metres + vec2(mist - 0.5, cloud(metres / 45.0) - 0.5) * 10.0;
	float visibility = reveal(survey, sample_pos);
	if (fade < 1.0) {
		visibility = mix(reveal(previous, sample_pos), visibility, fade);
	}
	vec3 fog = mix(vec3(0.046, 0.065, 0.105), vec3(0.26, 0.345, 0.415), mist);
	float grey = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	vec3 glimpse = fog * 0.74 + vec3(0.21, 0.26, 0.3) * grey;
	vec3 veil = mix(fog, glimpse, smoothstep(0.0, 0.5, visibility));
	COLOR = vec4(mix(veil, COLOR.rgb, smoothstep(0.52, 1.0, visibility)), 1.0);
}
