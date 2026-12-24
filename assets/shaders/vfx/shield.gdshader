shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Hex ward. Strong at the silhouette / screen edges only, so it never blocks first-person view.
#include "vfx.gdshaderinc"
uniform sampler2D rune_tex : source_color, filter_linear_mipmap;
instance uniform vec3 col_core : source_color = vec3(1.0);
instance uniform vec3 col_mid : source_color = vec3(1.0, 0.2, 0.7);
instance uniform vec3 col_dark : source_color = vec3(0.3, 0.02, 0.3);
instance uniform float fade = 1.0;
instance uniform float strength = 1.0;
instance uniform vec4 hit = vec4(0.0, 0.0, 1.0, 10.0); // xyz object dir, w age
varying vec3 opos;
varying vec3 centre;

void vertex() {
	opos = normalize(VERTEX);
	centre = MODEL_MATRIX[3].xyz;
	float ang = acos(clamp(dot(opos, normalize(hit.xyz)), -1.0, 1.0));
	VERTEX += opos * 0.06 * sin(ang * 16.0 - hit.w * 30.0) * exp(-ang * 2.5) * max(0.0, 1.0 - hit.w * 2.2);
}

float hex(vec2 p) {
	vec2 r = vec2(1.0, 1.732);
	vec2 a = mod(p, r) - r * 0.5;
	vec2 b = mod(p - r * 0.5, r) - r * 0.5;
	vec2 g = dot(a, a) < dot(b, b) ? a : b;
	g = abs(g);
	return 0.5 - max(g.x, dot(g, r * 0.5));
}

void fragment() {
	vec2 sph = vec2(atan(opos.z, opos.x) / 6.2831, acos(opos.y) / 3.1416);
	float h = hex(sph * vec2(22.0, 12.7));
	float line = smoothstep(0.075, 0.015, h);
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	bool inside = distance(CAMERA_POSITION_WORLD, centre) < length(MODEL_MATRIX[0].xyz) * 1.05;
	float edge = inside ? smoothstep(0.42, 0.72, length((SCREEN_UV - 0.5) * vec2(1.25, 1.0))) : pow(1.0 - facing, 1.6);
	float ang = acos(clamp(dot(opos, normalize(hit.xyz)), -1.0, 1.0));
	float ring = smoothstep(0.14, 0.0, abs(ang - hit.w * 3.0)) * max(0.0, 1.0 - hit.w * 1.8);
	float splash = exp(-ang * 5.0) * max(0.0, 1.0 - hit.w * 4.0);
	// Crack stage grows as the absorb pool drains.
	float n = nz(sph * vec2(3.0, 2.0)).r + (nz(sph * vec2(9.0, 6.0)).g - 0.5) * 0.25;
	float crack = smoothstep(0.022, 0.004, abs(n - 0.5)) * step(nz(sph * 1.7 + 0.4).b, (1.0 - strength) * 1.15);
	float band = smoothstep(0.035, 0.0, abs(sph.y - 0.66));
	vec4 rn = texture(rune_tex, fract(vec2(sph.x * 10.0 + TIME * 0.12, (sph.y - 0.62) * 9.0)));
	float runes = rn.a * rn.r * step(0.62, sph.y) * step(sph.y, 0.73);
	float base = inside ? edge * (0.08 + line * 0.65) : 0.035 + edge * 0.45 + line * (0.14 + edge * 0.7);
	float vis = inside ? edge * 0.8 + 0.12 : 1.0;
	float a = base + (runes * 0.8 + band * 0.5) * vis + (ring + splash) * (0.3 + line) * (inside ? 0.7 : 1.0) + crack * (inside ? edge * 0.9 + 0.1 : 0.9);
	vec3 c = mix(col_dark * 1.5, col_mid * 2.0, clamp(line + edge + runes, 0.0, 1.0));
	c = mix(c, col_core * 2.4, clamp(ring + splash + crack + runes * 0.4, 0.0, 1.0));
	ALBEDO = c;
	ALPHA = clamp(a, 0.0, 0.92) * fade;
}
