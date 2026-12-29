shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Fuego que lame cualquier malla: el ruido sube y la come por arriba (UV.y 0 base, 1 punta).
#include "vfx.gdshaderinc"
instance uniform vec3 col : source_color = vec3(1.0, 0.42, 0.06);
instance uniform float fade = 1.0;
instance uniform float grow = 1.0;

void vertex() {
	vec2 n = textureLod(noise_tex, vec2(VERTEX.x * 0.7 + VERTEX.z, VERTEX.y * 0.5 - TIME * 0.9), 0.0).rg - 0.5;
	VERTEX.xz += n * 0.22 * UV.y;
}

void fragment() {
	float n = nz(vec2(UV.x * 1.7, UV.y * 0.9 - TIME * 1.3)).r;
	float body = n * 1.6 - UV.y * 1.05 + 0.12 - (1.0 - grow);
	float heat = clamp(body * 1.3 + (1.0 - UV.y) * 0.35, 0.0, 1.0);
	ALBEDO = mix(col * 0.55, vec3(1.0, 0.9, 0.55), heat * heat) * (1.4 + heat * 1.6);
	ALPHA = smoothstep(0.0, 0.14, body) * fade * smoothstep(0.1, 0.35, -VERTEX.z);
}
