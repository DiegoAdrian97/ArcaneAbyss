shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
// Electricidad quebrada: cada 1/20 s los vértices saltan a otro lado.
#include "vfx.gdshaderinc"
instance uniform vec3 col : source_color = vec3(0.6, 0.35, 1.0);
instance uniform float fade = 1.0;
instance uniform float grow = 1.0;

void vertex() {
	float f = floor(TIME * 20.0);
	vec2 n = textureLod(noise_tex, vec2(UV.x * 3.7 + f * 0.173, f * 0.311), 0.0).rg - 0.5;
	VERTEX.xy += n * 0.16 * sin(clamp(UV.x, 0.0, 1.0) * 3.1416);
}

void fragment() {
	float x = abs(UV.y - 0.5) * 2.0;
	ALBEDO = col * 2.2 + vec3(1.0) * smoothstep(0.5, 0.0, x) * 1.4;
	ALPHA = smoothstep(1.0, 0.2, x) * step(UV.x, grow * 1.001) * fade * smoothstep(0.1, 0.3, -VERTEX.z);
}
