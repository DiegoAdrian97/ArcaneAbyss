shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Ghost body (dragon, anima, hand overlay): dark see-through core, bright flowing rim.
#include "vfx.gdshaderinc"
instance uniform vec3 col_core : source_color = vec3(1.0);
instance uniform vec3 col_mid : source_color = vec3(1.0, 0.5, 0.1);
instance uniform vec3 col_dark : source_color = vec3(0.2, 0.0, 0.0);
instance uniform float fade = 1.0;
instance uniform float body = 0.55;
varying vec3 wpos;

void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float n = nz3(wpos * 0.28 + vec3(0.0, -TIME * 0.35, 0.0));
	float n2 = nz3(wpos * 0.75 + vec3(TIME * 0.2, -TIME * 0.7, 0.0));
	float rim = pow(1.0 - facing, 1.8);
	float veins = 1.0 - smoothstep(0.0, 0.05, abs(n2 - 0.5));
	float v = clamp(rim * 1.1 + veins * 0.5 + (n - 0.5) * 0.8, 0.0, 1.0);
	ALBEDO = ramp3(col_dark, col_mid, col_core, v) * (1.0 + v * 1.6);
	ALPHA = clamp(body + v * 0.6, 0.0, 1.0) * fade;
}
