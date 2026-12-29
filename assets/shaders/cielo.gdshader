shader_type sky;
render_mode use_half_res_pass;
// Painterly sky: gradient, sun/moon, sun-lit fbm clouds (half res), stars, aurora and the arcane Fracture.
#include "res://assets/shaders/comun.gdshaderinc"

uniform vec3 cenit : source_color = vec3(0.10, 0.20, 0.38);
uniform vec3 horizonte : source_color = vec3(0.45, 0.50, 0.55);
uniform vec3 medio : source_color = vec3(0.30, 0.36, 0.52);
uniform vec3 contraluz : source_color = vec3(0.45, 0.50, 0.55);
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
uniform float eclipse = 0.0;
uniform float meteoros = 0.0;
uniform float fractura = 1.0;
uniform vec3 fractura_dir = vec3(-0.35, 0.5, -0.8);
uniform float fractura_largo = 0.75;
uniform vec3 fractura_color : source_color = vec3(1.0, 0.18, 0.70);
uniform vec3 fractura_color2 : source_color = vec3(0.42, 0.12, 0.95);
uniform float destello = 0.0;
// Banco de niebla del horizonte: el mismo color al que llega la niebla de la geometría.
uniform vec3 niebla : source_color = vec3(0.45, 0.50, 0.55);
uniform float niebla_alto = 0.075; // alto medio del banco (seno del ángulo)
uniform vec3 brillo_sol = vec3(0.0); // lineal: lo que fog_sun_scatter suma a la niebla
uniform vec3 brillo_sol_dir = vec3(0.0, 1.0, 0.0);
uniform vec3 brillo_luna = vec3(0.0);
uniform vec3 brillo_luna_dir = vec3(0.0, 1.0, 0.0);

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
		float toward = dot(normalize(d.xz + 0.0001), normalize(sol_dir.xz + 0.0001)) * 0.5 + 0.5;
		vec3 col = mix(mix(contraluz, horizonte, toward * toward), medio, smoothstep(0.02, 0.22, y));
		col = mix(col, cenit, smoothstep(0.1, 0.46, y));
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
		float bleed = 0.0;
		if (fractura > 0.001) {
			vec3 f = normalize(fractura_dir);
			vec3 side = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
			vec3 up = cross(side, f);
			float z = dot(d, f);
			if (z > 0.2) {
				vec2 p = vec2(dot(d, up), dot(d, side)) / z; // x = along the wound, y = across
				float along = p.x / fractura_largo;
				float taper = clamp(1.0 - along * along, 0.0, 1.0);
				float ang = TIME * 0.015 + (1.0 - clamp(length(p), 0.0, 1.0)) * 1.8;
				vec2 sw = mat2(vec2(cos(ang), sin(ang)), vec2(-sin(ang), cos(ang))) * p;
				float swirl = ruido(sw * 0.7).r;
				// Domain warp: soft, organic bends instead of a zigzag.
				vec2 warp = vec2(ruido(p * 0.55 + 0.13).r, ruido(p * 0.55 + 0.57).g) - 0.5;
				float fine = ruido(p * 3.3 + warp).b - 0.5;
				float y = p.y + p.x * 0.32 + warp.y * 0.16 + fine * 0.035;
				float width = taper * sqrt(taper) * (0.02 + 0.11 * smoothstep(0.25, 0.8, ruido(vec2(p.x * 1.1 + TIME * 0.005, 0.4)).b));
				float edge = abs(y) - width;
				// Fibres torn across the lips.
				float fibre = ruido(vec2(p.x * 7.0 + warp.x * 2.0, y * 1.6 - TIME * 0.008)).a;
				float fray = smoothstep(0.45, 0.72, fibre);
				float tear = edge - fray * 0.028 * taper + fine * 0.022;
				float inside = smoothstep(0.006, -0.012, tear) * smoothstep(0.0, 0.08, taper);
				float lip = (exp(-abs(tear) * 130.0) + exp(-abs(tear) * 38.0) * fray * 0.5) * sqrt(taper);
				float halo = exp(-max(edge, 0.0) * 14.0) * taper;
				float tendril = fray * exp(-max(edge, 0.0) * 20.0) * taper;
				float veins = smoothstep(0.02, 0.0, abs(ruido(sw * 1.6).g - ruido(sw * 1.15 + 0.4).b)) * exp(-max(edge, 0.0) * 6.0) * taper;
				float nebula = exp(-abs(y) * 4.5) * smoothstep(0.3, 0.8, swirl) * sqrt(taper);
				float shown = smoothstep(0.2, 0.55, z) * smoothstep(-0.02, 0.1, d.y) * min(fractura, 1.0);
				bleed = (exp(-abs(y) * 2.0) * sqrt(taper) * 0.7 + halo * 0.5) * smoothstep(0.2, 0.7, z);

				// Depth: three parallax layers falling away behind the opening.
				float depth_t = clamp(-edge / max(width, 0.01), 0.0, 1.0);
				vec3 voidc = fractura_color2 * mix(0.4, 0.008, smoothstep(0.0, 0.45, depth_t));
				for (int i = 1; i <= 3; i++) {
					float fi = float(i);
					vec2 q = sw * (1.4 + fi * 0.9) + vec2(TIME * 0.004 * fi, fi * 0.37);
					float cl = smoothstep(0.52, 0.85, ruido(q).r * 0.6 + ruido(q * 2.3).g * 0.45);
					voidc += mix(fractura_color, fractura_color2, fi / 3.0) * cl * depth_t * (0.32 / fi);
				}
				voidc += vec3(0.9, 0.85, 1.0) * smoothstep(0.80, 0.9, ruido(d.xz * 9.0).a) * depth_t * 0.7;

				float pulse = 0.9 + 0.1 * sin(TIME * 0.6 + p.x * 9.0);
				col = mix(col, col * 0.45, clamp(nebula + halo, 0.0, 1.0) * 0.6 * shown);
				col = mix(col, voidc, inside * shown);
				vec3 glow = fractura_color2 * (nebula * 0.22 + halo * 0.3) + fractura_color * (tendril * 0.55 + halo * 0.2 + veins * 0.7)
					+ mix(fractura_color, vec3(1.0, 0.75, 1.0), 0.35) * lip * 2.4;
				col += glow * pulse * shown * fractura * (1.0 - inside * 0.75);
			}
		}
		if (eclipse > 0.001) {
			float r = length(d - sol_dir);
			col *= 1.0 - eclipse * 0.8;
			col = mix(col, vec3(0.009,0.004,0.02), eclipse * (1.0 - smoothstep(0.055,0.059,r)));
			col += vec3(1.0,0.45,0.14) * eclipse * exp(-abs(r - 0.059)*280.0);
		}
		if (meteoros > 0.01 && d.y > 0.1 && !AT_CUBEMAP_PASS) {
			vec2 uv = d.xz / (d.y + 0.25);
			float t = TIME * 0.47;
			vec2 p = uv - vec2(sin(floor(t)*21.3), cos(floor(t)*5.7));
			float tail = fract(t) * 2.8 - 1.4 - p.x;
			float line_light = exp(-abs(p.y - p.x * 0.45) * 350.0);
			col += vec3(0.65,0.82,1.0) * meteoros * line_light * step(0.0,tail) * exp(-max(tail,0.0)*8.0) * sin(fract(t)*3.14159);
		}
		vec4 c = HALF_RES_COLOR;
		// Clouds drifting past the wound catch its light.
		vec3 cloud_col = c.rgb + mix(fractura_color2, fractura_color, 0.45) * bleed * fractura * 0.55;
		col = mix(col, cloud_col, c.a * (1.0 - smoothstep(0.02, 0.0, d.y)));
		// Tapa también sol, luna, estrellas y Fractura. En los reflejos queda el suelo oscuro de siempre.
		if (!AT_CUBEMAP_PASS && d.y < niebla_alto * 1.6) {
			// d.xz y no el ángulo: da la vuelta sin costura.
			float n = ruido(d.xz * 1.1 + vec2(d.y * 2.0) + TIME * vec2(0.0012, 0.0007)).r;
			float borde = niebla_alto * clamp(1.0 + (n - 0.5) * 2.4, 0.4, 1.6);
			vec3 banco = niebla + brillo_sol * pow(max(dot(d, brillo_sol_dir), 0.0), 8.0)
				+ brillo_luna * pow(max(dot(d, brillo_luna_dir), 0.0), 8.0);
			col = mix(col, banco, 1.0 - smoothstep(0.0, borde, d.y));
		}
		col += vec3(0.55, 0.6, 0.85) * destello * (0.4 + c.a * 1.4);
		COLOR = col;
	}
}
