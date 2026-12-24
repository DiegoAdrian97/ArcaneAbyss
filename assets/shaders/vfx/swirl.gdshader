shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Portal surface and storm vortex (flat quad, UV centred).
#include "vfx.gdshaderinc"
uniform vec3 col_core : source_color = vec3(0.95, 0.85, 1.0);
uniform vec3 col_mid : source_color = vec3(0.45, 0.15, 0.9);
uniform vec3 col_dark : source_color = vec3(0.03, 0.0, 0.1);
uniform float twist = 3.0;
uniform float speed = 0.25;
uniform float rim = 1.0;        // bright border (portal) vs. soft fade (sky)
instance uniform float fade = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	float an = atan(p.y, p.x) / 6.2831;
	float sw = an + d * twist * 0.16;
	float n = nz(vec2(sw * 2.0 + TIME * speed * 0.3, d * 0.55 - TIME * speed)).r;
	float n2 = nz(vec2(sw * 3.0 - TIME * speed * 0.5, d * 1.3 - TIME * speed * 1.6)).g;
	float v = clamp((n * 0.65 + n2 * 0.35 - 0.32) * 2.2, 0.0, 1.0);
	float edge = smoothstep(0.12, 0.0, abs(d - 0.9 + (n2 - 0.5) * 0.12)) * rim;
	vec3 c = ramp3(col_dark, col_mid, col_core, v * smoothstep(0.02, 0.6, d));
	c = c * (0.6 + v) + mix(col_mid, col_core, n2) * edge * 2.6;
	// Portals fall away into a dark throat; only the lips burn.
	c *= mix(1.0, mix(0.08, 1.0, smoothstep(0.15, 0.85, d)), rim);
	float a = rim > 0.5 ? smoothstep(1.0, 0.92, d + (n - 0.5) * 0.1) : smoothstep(1.0, 0.35, d + (0.5 - n) * 0.7) * (0.45 + v * 0.55);
	ALBEDO = c;
	ALPHA = a * fade;
}
