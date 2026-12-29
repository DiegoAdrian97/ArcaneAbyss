shader_type spatial;
render_mode unshaded, cull_back, blend_mix, shadows_disabled;
// Projectile / area hearts. mode: 0 fire crust, 1 void, 2 plasma, 3 arcane, 4 gravity, 5 rock.
#include "vfx.gdshaderinc"
uniform int mode = 0;
instance uniform vec3 col_core : source_color = vec3(1.0);
instance uniform vec3 col_mid : source_color = vec3(1.0, 0.5, 0.1);
instance uniform vec3 col_dark : source_color = vec3(0.1);
instance uniform float fade = 1.0;
instance uniform float boost = 2.0;
instance uniform float seed = 0.0;
varying vec3 opos;

void vertex() {
	opos = normalize(VERTEX);
	float t = TIME;
	float n = textureLod(noise_tex, opos.xy * 0.45 + opos.z * 0.2 + vec2(t * 0.25, seed), 0.0).r - 0.5;
	float amp = mode == 0 ? 0.28 : mode == 1 ? 0.45 : mode == 2 ? 0.35 : mode == 5 ? 0.7 : mode == 3 ? 0.0 : 0.08;
	VERTEX *= 1.0 + n * amp;
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float t = TIME;
	vec3 p = opos;
	vec3 c = col_mid;
	float a = 1.0;
	if (mode == 0 || mode == 5) {
		// Rolling crust with hot cracks.
		float n = nz3(p * 0.55 + vec3(0.0, t * (mode == 0 ? 0.22 : 0.02), seed));
		float n2 = nz3(p * 1.3 - vec3(t * (mode == 0 ? 0.3 : 0.02), 0.0, seed));
		float crack = 1.0 - smoothstep(0.0, 0.09, abs(n - 0.5 + (n2 - 0.5) * 0.35));
		vec3 crust = mode == 0 ? mix(col_dark * 0.5, col_mid * 0.8, smoothstep(0.4, 0.75, n2)) : col_dark * (0.3 + 0.5 * n2 + 0.3 * facing);
		c = mix(crust, mix(col_mid, col_core, crack * crack) * boost, crack);
		if (mode == 0) c += col_mid * pow(1.0 - facing, 2.0) * boost * 0.9;
		else c += col_mid * pow(1.0 - facing, 3.0) * boost * 0.6;
	} else if (mode == 1) {
		// Light-eating heart: black centre, violet fresnel, inward swirls.
		float n = nz3(p * 0.7 + vec3(t * 0.18, -t * 0.25, seed));
		float rim = smoothstep(0.35, 1.0, 1.0 - facing + (n - 0.5) * 0.9);
		c = mix(vec3(0.004, 0.0, 0.01), col_mid * boost * 0.9, rim);
		c = mix(c, col_core * boost, smoothstep(0.75, 1.0, rim) * smoothstep(0.55, 0.8, n));
		a = smoothstep(0.02, 0.3, facing + (n - 0.5) * 0.6);
	} else if (mode == 2) {
		float n = nz3(p * 0.9 + vec3(t * 0.9, t * 0.6, seed));
		float fil = 1.0 - smoothstep(0.0, 0.07, abs(n - 0.5));
		c = ramp3(col_dark, col_mid, col_core, clamp(pow(facing, 3.0) + fil, 0.0, 1.0)) * boost;
		a = clamp(pow(facing, 1.5) * 1.3 + fil, 0.0, 1.0);
	} else if (mode == 3) {
		// Faceted arcane prism with lit edges.
		vec3 fn = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
		float l = abs(dot(fn, normalize(vec3(0.4, 0.8, 0.45))));
		float edge = smoothstep(0.02, 0.0, min(min(abs(p.x), abs(p.y)), abs(p.z)));
		c = ramp3(col_dark, col_mid, col_core, clamp(l * l * 0.8 + edge + pow(1.0 - facing, 2.0) * 0.6, 0.0, 1.0)) * boost * 0.85;
	} else {
		float rim = pow(1.0 - facing, 1.6);
		float n = nz3(p * 0.6 + vec3(0.0, 0.0, t * 0.4));
		c = mix(vec3(0.0, 0.0, 0.012), col_mid * boost, rim) + col_core * boost * pow(rim, 4.0) * n * 2.0;
	}
	ALBEDO = c;
	ALPHA = a * fade * near_fade(-VERTEX.z);
}
