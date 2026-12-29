shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Eco: silueta translúcida cortada en franjas que se desfasan.
#include "vfx.gdshaderinc"
instance uniform vec3 col : source_color = vec3(0.6, 0.45, 1.0);
instance uniform float fade = 1.0;
instance uniform float grow = 1.0;
varying float alto;

void vertex() {
	alto = VERTEX.y;
	VERTEX.x += sin(floor(VERTEX.y * 14.0) * 2.4 + TIME * 6.0) * 0.012;
}

void fragment() {
	float bands = 0.55 + 0.45 * step(0.35, fract(alto * 11.0 - TIME * 1.8));
	ALBEDO = col * (1.2 + bands * 0.5);
	ALPHA = bands * 0.6 * step(UV.x, grow * 1.001) * fade * smoothstep(0.15, 0.45, -VERTEX.z);
}
