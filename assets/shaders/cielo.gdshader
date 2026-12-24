shader_type sky;
render_mode use_half_res_pass;
// Painterly sky: gradient, sun/moon, sun-lit fbm clouds (half res), stars, aurora and the arcane Fracture.
#include "res://assets/shaders/comun.gdshaderinc"

uniform vec3 cenit : source_color = vec3(0.10, 0.20, 0.38);
uniform vec3 horizonte : source_color = vec3(0.45, 0.50, 0.55);
uniform vec3 suelo : source_color = vec3(0.08, 0.07, 0.06);
uniform vec3 sol_dir = vec3(0.3, 0.6, 0.3);
uniform vec3 sol_color : source_color = vec3(1.0, 0.85, 0.65);
uniform float sol_visible = 1.0;
uniform vec3 luna_dir = vec3(-0.3, 0.5, -0.4);
uniform vec3 luna_color : source_color = vec3(0.65, 0.75, 1.0);
uniform float luna_visible = 0.0;
uniform float nubes = 0.45;
uniform vec3 nube_luz : source_color = vec3(0.85, 0.82, 0.80);
uniform vec3 nube_sombra : source_color = vec3(0.22, 0.24, 0.32);
uniform float estrellas = 0.0;
uniform float aurora = 0.0;
uniform float fractura = 1.0;
uniform vec3 fractura_dir = vec3(-0.35, 0.5, -0.8);
uniform float fractura_largo = 0.75;
uniform vec3 fractura_color : source_color = vec3(1.0, 0.18, 0.70);
uniform vec3 fractura_color2 : source_color = vec3(0.42, 0.12, 0.95);
uniform float destello = 0.0;

float cloud_density(vec2 p) {
	float v = ruido(p * 0.11).r * 0.55;
	v += ruido(p * 0.27 + 0.31).g * 0.28;
	v += ruido(p * 0.67 + 0.63).b * 0.17;
	return v;
}

vec4 clouds(vec3 d) {
	if (d.y <= 0.0 || nubes <= 0.01) return vec4(0.0);
	vec2 p = d.xz / (d.y + 0.16) + vec2(TIME * 0.006, TIME * 0.0025);
	p.x *= 0.8;
	float base = cloud_density(p);
	float thr = 0.78 - nubes * 0.52;
	float a = smoothstep(thr, thr + 0.16, base);
	if (a <= 0.0) return vec4(0.0);
	vec3 l = sol_visible > 0.05 ? sol_dir : luna_dir;
	float toward = cloud_density(p + l.xz * 0.35);
	float lit = clamp(0.55 + (base - toward) * 4.0, 0.0, 1.0);
	vec3 col = mix(nube_sombra, nube_luz, lit);
	float rim = pow(max(dot(d, l), 0.0), 8.0) * (1.0 - smoothstep(thr, thr + 0.35, base));
	col += mix(luna_color * 0.3, sol_color, sol_visible) * rim * 1.6;
	a *= smoothstep(0.0, 0.14, d.y);
	return vec4(col, a * 0.95);
}

void sky() {
	vec3 d = EYEDIR;
	if (AT_HALF_RES_PASS) {
		vec4 c = clouds(d);
		COLOR = c.rgb;
		ALPHA = c.a;
	} else {
		float y = max(d.y, 0.0);
		vec3 col = mix(horizonte, cenit, pow(y, 0.55));
		col = mix(col, suelo, smoothstep(0.0, -0.18, d.y));
		float sd = dot(d, sol_dir);
		col += sol_color * (pow(max(sd, 0.0), 6.0) * 0.28 + pow(max(sd, 0.0), 90.0) * 0.6) * sol_visible;
		col += sol_color * smoothstep(0.99935, 0.99965, sd) * 12.0 * sol_visible;
		float md = dot(d, luna_dir);
		if (md > 0.999) {
			vec3 side = normalize(cross(luna_dir, vec3(0.0, 1.0, 0.0)));
			vec2 m = vec2(dot(d, side), dot(d, cross(side, luna_dir))) * 40.0;
			float crater = 0.75 + ruido(m * 0.35 + 0.2).r * 0.45;
			col = mix(col, luna_color * crater * 2.2, smoothstep(0.99945, 0.99955, md) * luna_visible);
		}
		col += luna_color * pow(max(md, 0.0), 60.0) * 0.18 * luna_visible;
		if (estrellas > 0.01 && d.y > 0.0) {
			vec3 g = d * 190.0;
			vec3 cell = floor(g);
			float h = fract(sin(dot(cell, vec3(127.1, 311.7, 74.7))) * 43758.5453);
			float pt = smoothstep(0.45, 0.1, length(fract(g) - 0.5));
			col += vec3(0.8, 0.85, 1.0) * pt * smoothstep(0.985, 1.0, h) * estrellas * 2.5 * smoothstep(0.02, 0.25, d.y);
			float band = smoothstep(0.35, 0.0, abs(dot(d, normalize(vec3(0.5, 0.3, 0.8))))) * ruido(d.xz * 1.3).g;
			col += vec3(0.05, 0.05, 0.10) * band * estrellas;
		}
		if (aurora > 0.01 && d.y > 0.02) {
			vec2 p = d.xz / (d.y + 0.25);
			float wave = ruido(vec2(p.x * 0.14 + TIME * 0.004, p.y * 0.03)).r;
			float curtain = smoothstep(0.12, 0.0, abs(p.y * 0.25 + 0.3 - wave)) + smoothstep(0.08, 0.0, abs(p.y * 0.25 + 0.8 - wave * 1.3)) * 0.6;
			float streak = 0.4 + ruido(vec2(p.x * 0.9 + TIME * 0.02, 0.3)).g;
			col += mix(vec3(0.05, 0.9, 0.55), vec3(0.45, 0.2, 0.9), smoothstep(0.1, 0.6, d.y)) * curtain * streak * aurora * 0.5 * smoothstep(0.02, 0.2, d.y);
		}
		if (fractura > 0.001) {
			vec3 f = normalize(fractura_dir);
			vec3 side = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
			vec3 up = cross(side, f);
			float z = dot(d, f);
			if (z > 0.2) {
				vec2 p = vec2(dot(d, up), dot(d, side)) / z; // x = along the scar, y = across
				float along = p.x / fractura_largo;
				float taper = clamp(1.0 - along * along, 0.0, 1.0);
				float r = length(p);
				float ang = TIME * 0.02 + (1.0 - clamp(r, 0.0, 1.0)) * 1.8;
				vec2 sw = mat2(vec2(cos(ang), sin(ang)), vec2(-sin(ang), cos(ang))) * p;
				float swirl = ruido(sw * 0.7).r;
				float jag = (ruido(vec2(p.x * 0.45 + 0.2, 0.15)).r - 0.5) * 0.30 + (ruido(vec2(p.x * 1.9, 0.7)).g - 0.5) * 0.07;
				float across = abs(p.y - jag + p.x * 0.35);
				// A torn opening: dark starry void between two ragged burning lips.
				float width = taper * taper * (0.012 + 0.085 * ruido(vec2(p.x * 1.3 + TIME * 0.006, 0.4)).b) + 0.001;
				float ragged = across + (ruido(p * 3.1).a - 0.5) * 0.025;
				float inside = smoothstep(width, width * 0.55, ragged) * step(0.001, taper);
				float lip = exp(-abs(ragged - width) * 150.0) * sqrt(taper);
				float branch = smoothstep(0.012, 0.0, abs(ruido(sw * 1.7).g - ruido(sw * 1.2 + 0.4).b)) * exp(-across * 6.0) * taper;
				float halo = exp(-max(across - width, 0.0) * 9.0) * taper;
				float nebula = exp(-across * 2.6) * smoothstep(0.3, 0.8, swirl) * sqrt(taper);
				float pulse = 0.9 + 0.1 * sin(TIME * 0.6 + p.x * 9.0);
				vec3 glow = fractura_color2 * (nebula * 0.75 + halo * 0.3) + fractura_color * (halo * 0.35 + branch * 1.3) + mix(fractura_color, vec3(1.0, 0.8, 1.0), 0.45) * lip * 2.6;
				float shown = smoothstep(0.2, 0.55, z) * smoothstep(-0.02, 0.1, d.y);
				vec3 voidc = fractura_color2 * (0.04 + smoothstep(0.45, 0.85, ruido(sw * 2.4).g) * 0.35) + vec3(smoothstep(0.82, 0.9, ruido(d.xz * 9.0).a)) * 0.5;
				col = mix(col, col * 0.4, clamp(nebula + halo, 0.0, 1.0) * 0.6 * min(fractura, 1.0));
				col = mix(col, voidc, inside * min(fractura, 1.0) * shown);
				col += glow * fractura * pulse * shown * (1.0 - inside * 0.7);
			}
		}
		vec4 c = HALF_RES_COLOR;
		col = mix(col, c.rgb, c.a * (1.0 - smoothstep(0.02, 0.0, d.y)));
		col += vec3(0.55, 0.6, 0.85) * destello * (0.4 + c.a * 1.4);
		COLOR = col;
	}
}
