shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// El aire se deforma: el fondo se corre y queda un filo frío apenas visible.
#include "vfx.gdshaderinc"
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
instance uniform vec3 col : source_color = vec3(0.45, 0.5, 1.0);
instance uniform float fade = 1.0;
instance uniform float grow = 1.0;

void fragment() {
	float x = abs(UV.y - 0.5) * 2.0;
	float wave = sin(x * 9.0 - TIME * 7.0 + UV.x * 12.0);
	vec2 off = (NORMAL.xy + vec2(wave, -wave) * 0.35) * 0.035 * (1.0 - x * x);
	vec3 behind = textureLod(screen_tex, SCREEN_UV + off * fade, 0.0).rgb;
	float rim = smoothstep(0.62, 0.92, x);
	ALBEDO = behind * 1.12 + col * (rim * 1.3 + 0.07);
	ALPHA = step(UV.x, grow * 1.001) * fade * smoothstep(1.0, 0.9, x) * smoothstep(0.15, 0.4, -VERTEX.z);
}
