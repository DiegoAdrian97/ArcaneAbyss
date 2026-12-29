shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Sin cull: varios modelos traen partes con las caras al revés, y con cull_back quedaban sin efecto.
// Estados sobre la piel misma del enemigo. Cada canal va de 0 a 1 y se pueden sumar.
#include "vfx.gdshaderinc"
uniform float fuego = 0.0;
uniform float hielo = 0.0;
uniform float rayo = 0.0;
uniform float sombra = 0.0;
uniform float veneno = 0.0;
uniform float sangre = 0.0;
uniform float borde = 0.0;
uniform vec3 borde_color : source_color = vec3(1.0);
uniform float alto = 1.8;
varying vec3 p;
varying vec3 up_n;

void vertex() {
	p = VERTEX * 1.8 / alto;
	up_n = NORMAL;
	VERTEX += normalize((inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX) * 0.005 * alto;
}

void over(inout vec4 acc, vec3 c, float a) {
	a = clamp(a, 0.0, 1.0);
	acc = vec4(mix(acc.rgb, c, a / max(a + acc.a * (1.0 - a), 0.001)), a + acc.a * (1.0 - a));
}

void fragment() {
	float rim = pow(1.0 - min(abs(dot(NORMAL, VIEW)), 1.0), 2.0);
	float h = clamp(p.y / 1.8, 0.0, 1.0);
	float slow = nz3(p * 0.55);
	vec4 acc = vec4(0.0);
	if (sombra > 0.001) {
		float v = nz3(p * 0.6 + vec3(0.0, -TIME * 0.12, TIME * 0.05));
		float vein = 1.0 - smoothstep(0.0, 0.045, abs(v - 0.5));
		over(acc, vec3(0.03, 0.0, 0.06), sombra * 0.55);
		over(acc, vec3(0.55, 0.15, 1.0) * (1.0 + rim * 1.5), sombra * (vein * 0.9 + rim * 0.5));
	}
	if (veneno > 0.001) { // la piel se enferma y las venas se marcan; unas gotas chorrean
		float d = nz(vec2(p.x * 2.3 + p.z * 1.9, p.y * 0.5 + TIME * 0.07)).r;
		float vein = 1.0 - smoothstep(0.0, 0.05, abs(nz3(p * 0.9) - 0.5));
		float beat = 0.6 + 0.4 * sin(TIME * 3.0 + slow * 20.0);
		over(acc, vec3(0.05, 0.11, 0.02), veneno * (0.3 + rim * 0.25));
		over(acc, vec3(0.12, 0.3, 0.03), veneno * smoothstep(0.58, 0.7, d) * 0.6);
		over(acc, vec3(0.4, 0.95, 0.12), veneno * vein * beat * 0.75);
		// corrosión: manchas que se agrandan y se comen la armadura, con el borde ácido
		float eat = nz3(p * 1.35 + vec3(7.3));
		float grown = 0.66 - 0.08 * veneno - 0.03 * sin(TIME * 0.8);
		float hole = smoothstep(grown, grown + 0.02, eat);
		float lip = smoothstep(grown - 0.035, grown, eat) - hole;
		over(acc, vec3(0.015, 0.02, 0.0), veneno * hole * 0.92);
		over(acc, vec3(0.75, 1.3, 0.1), veneno * lip);
	}
	if (sangre > 0.001) {
		float d = nz(vec2(p.x * 1.7 - p.z * 1.4, p.y * 0.22 + TIME * 0.03)).g;
		over(acc, vec3(0.32, 0.0, 0.01) * (0.6 + rim), sangre * smoothstep(0.5, 0.58, d) * 0.9);
	}
	if (hielo > 0.001) { // la escarcha entra por lo que mira arriba y por los pies
		float grow = max(up_n.y * 0.5 + 0.35, 1.0 - h * 1.6) + (slow - 0.5) * 1.1;
		float frost = smoothstep(1.05 - hielo, 1.3 - hielo, grow + 0.25);
		float grain = nz3(p * 3.2);
		vec3 c = mix(vec3(0.22, 0.52, 0.78), vec3(0.82, 0.96, 1.0), smoothstep(0.4, 0.7, grain) * 0.7 + rim * 0.5);
		over(acc, c, frost * (0.55 + grain * 0.4));
		over(acc, vec3(0.5, 0.9, 1.25), hielo * rim * 0.6);
	}
	if (fuego > 0.001) { // carbón con grietas al rojo y lenguas que suben por la piel
		float up = nz3(vec3(p.x * 0.75, p.y * 0.42 - TIME * 0.55, p.z * 0.75)) * 0.65 + nz3(vec3(p.x * 1.7, p.y * 0.9 - TIME * 1.0, p.z * 1.7)) * 0.35;
		float crack = 1.0 - smoothstep(0.0, 0.05, abs(slow - 0.5));
		float heat = smoothstep(0.46, 0.68, up + rim * 0.12 - (1.0 - fuego) * 0.3);
		over(acc, vec3(0.05, 0.018, 0.01), fuego * 0.5);
		over(acc, vec3(1.9, 0.42, 0.04), fuego * crack * (0.55 + 0.45 * sin(TIME * 5.0 + slow * 30.0)));
		over(acc, ramp3(vec3(0.6, 0.06, 0.01), vec3(1.7, 0.5, 0.06), vec3(2.4, 1.6, 0.6), heat), fuego * heat * 0.92);
	}
	if (rayo > 0.001) {
		float t = floor(TIME * 18.0);
		float a = nz3(p * 0.8 + vec3(t * 0.37, t * 0.61, t * 0.17));
		float b = nz3(p * 1.5 - vec3(t * 0.53, t * 0.29, t * 0.41));
		float arc = max(1.0 - smoothstep(0.0, 0.018, abs(a - 0.5)), (1.0 - smoothstep(0.0, 0.014, abs(b - 0.5))) * 0.8);
		over(acc, vec3(0.45, 0.4, 1.3), rayo * (rim * 0.45 + 0.06));
		over(acc, vec3(1.6, 1.6, 2.6), rayo * arc);
	}
	over(acc, borde_color * 1.8, borde * (rim * 0.9 + 0.18));
	ALBEDO = acc.rgb;
	ALPHA = acc.a;
}
