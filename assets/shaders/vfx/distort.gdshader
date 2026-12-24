shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, blend_mix, shadows_disabled;
// mode 0 shockwave shell, 1 gravity lens, 2 heat haze.
#include "vfx.gdshaderinc"
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform int mode = 0;
instance uniform vec3 col_mid : source_color = vec3(0.5);
instance uniform float fade = 1.0;
instance uniform float power = 1.0;

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	vec2 off;
	vec3 tint = vec3(0.0);
	float a = 1.0;
	if (mode == 0) {
		float rim = pow(1.0 - facing, 2.0);
		off = -NORMAL.xy * rim * 0.06 * power;
		tint = col_mid * pow(1.0 - facing, 4.0) * 1.4;
		a = smoothstep(0.0, 0.3, rim);
	} else if (mode == 1) {
		// Background bends towards the centre, strongest mid-radius.
		float b = sin(facing * 3.1416);
		off = NORMAL.xy * b * 0.14 * power;
		tint = col_mid * (pow(1.0 - facing, 3.0) * smoothstep(0.0, 0.25, facing) * 1.8);
		a = smoothstep(0.0, 0.2, facing);
	} else {
		vec2 n = nz(SCREEN_UV * 3.0 + vec2(0.0, TIME * 0.6)).rg - 0.5;
		off = n * 0.025 * power * facing;
		a = facing * facing;
	}
	ALBEDO = textureLod(screen_tex, SCREEN_UV + off * fade, 0.0).rgb + tint * fade;
	ALPHA = a * fade;
}
