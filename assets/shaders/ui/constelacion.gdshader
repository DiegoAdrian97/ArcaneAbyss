shader_type canvas_item;
render_mode unshaded;
// Aire de cada clase detrás del árbol. modo: 0 brasas, 1 goteo, 2 tinta, 3 estrellas, 4 ondas, 5 esporas.

uniform int modo = 0;
uniform vec3 tinte : source_color = vec3(0.85, 0.4, 0.15);
uniform vec2 camara = vec2(0.0);

float azar(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1.0, 0.0)), f.x), mix(azar(i + vec2(0.0, 1.0)), azar(i + vec2(1.0, 1.0)), f.x), f.y);
}

float motas(vec2 p, vec2 deriva, float celda, float radio) {
	vec2 q = (p + deriva) / celda;
	vec2 i = floor(q);
	vec2 f = fract(q) - 0.5;
	float h = azar(i);
	vec2 o = vec2(azar(i + 3.1), azar(i + 7.7)) - 0.5;
	float titila = 0.55 + 0.45 * sin(TIME * (1.0 + h * 2.0) + h * 6.28);
	return step(0.55, h) * smoothstep(radio / celda, 0.0, length(f - o * 0.6)) * titila;
}

void fragment() {
	vec2 px = FRAGCOORD.xy;
	vec2 p = px - camara * 0.25;
	float manchas = ruido(p / 260.0) * 0.65 + ruido(p / 70.0) * 0.35;
	vec3 base = mix(vec3(0.035, 0.036, 0.048), vec3(0.085, 0.076, 0.066), manchas);
	float brillo = 0.0;
	if (modo == 0) {
		base += tinte * 0.16 * pow(UV.y, 3.0);
		brillo = motas(p, vec2(sin(TIME * 0.4 + p.y * 0.01) * 20.0, TIME * 38.0), 90.0, 4.0);
	} else if (modo == 1) {
		brillo = motas(vec2(p.x, p.y * 0.35), vec2(0.0, -TIME * 26.0), 110.0, 4.0) * 0.8;
	} else if (modo == 2) {
		base = mix(base, base * 0.55, smoothstep(0.45, 0.75, ruido(p / 180.0 + vec2(TIME * 0.03, 0.0))));
		brillo = motas(p, vec2(TIME * 9.0, TIME * 3.0), 190.0, 2.5) * 0.5;
	} else if (modo == 3) {
		brillo = motas(p, vec2(TIME * 3.0, 0.0), 74.0, 2.2);
	} else if (modo == 4) {
		float d = length(px - camara);
		base += tinte * 0.055 * max(0.0, sin(d / 34.0 - TIME * 1.3)) * smoothstep(900.0, 80.0, d);
		brillo = motas(p, vec2(0.0, sin(TIME * 0.2) * 20.0), 150.0, 2.5) * 0.6;
	} else {
		brillo = motas(p, vec2(sin(TIME * 0.3 + p.y * 0.008) * 34.0, TIME * 12.0), 120.0, 5.0) * 0.7;
	}
	base += tinte * brillo * 0.75;
	base *= 1.0 - 0.45 * pow(length(UV - 0.5) * 1.3, 2.0);
	COLOR = vec4(base, 1.0);
}
