shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_always, shadows_disabled;
// Faceted refractive ice (shards and freeze shell).
#include "vfx.gdshaderinc"
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float opacity = 0.9;
instance uniform vec3 col_core : source_color = vec3(0.9, 0.99, 1.0);
instance uniform vec3 col_mid : source_color = vec3(0.3, 0.89, 1.0);
instance uniform vec3 col_dark : source_color = vec3(0.04, 0.22, 0.43);
instance uniform float fade = 1.0;
instance uniform float seed = 0.0;
varying vec3 opos;

void vertex() { opos = VERTEX; }

void fragment() {
	vec3 fn = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	if (dot(fn, VIEW) < 0.0) fn = -fn;
	float facing = clamp(dot(fn, normalize(VIEW)), 0.0, 1.0);
	float l = clamp(dot(fn, normalize(vec3(-0.35, 0.75, 0.55))), 0.0, 1.0);
	float frost = nz(opos.xy * 0.9 + opos.z * 0.4 + seed).b;
	vec3 behind = textureLod(screen_tex, SCREEN_UV + fn.xy * 0.035, 1.0).rgb;
	float spec = pow(l, 6.0);
	vec3 c = mix(col_dark, col_mid * 0.75, l * 0.85 + frost * 0.25);
	c = mix(behind * col_mid * 1.6 + c * 0.6, c, 0.55);
	c += col_mid * pow(1.0 - facing, 2.5) * 1.5 + col_core * spec * 1.6;
	// Twinkling glints on a few facets.
	float g = nz(opos.xy * 3.1 + opos.z * 2.3 + seed).a;
	c += col_core * smoothstep(0.78, 0.9, g) * pow(max(sin(TIME * 3.0 + g * 40.0), 0.0), 8.0) * 4.0;
	ALBEDO = c;
	ALPHA = clamp(opacity + pow(1.0 - facing, 2.0) * 0.4 + (frost - 0.5) * 0.2, 0.0, 1.0) * fade;
}
