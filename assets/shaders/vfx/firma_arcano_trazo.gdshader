shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Geometría arcana: trazo de filo duro que se escribe (UV.x 0..1) con un brillo que lo recorre.
#include "vfx.gdshaderinc"
instance uniform vec3 col : source_color = vec3(1.0, 0.3, 0.7);
instance uniform float fade = 1.0;
instance uniform float grow = 1.0;

void fragment() {
	float x = abs(UV.y - 0.5) * 2.0;
	float glint = pow(max(sin((UV.x * 2.0 - TIME * 1.6) * 6.2831), 0.0), 12.0);
	ALBEDO = col * (1.5 + glint * 2.0) + vec3(1.0) * smoothstep(0.45, 0.0, x) * 0.8;
	ALPHA = smoothstep(1.0, 0.7, x) * step(UV.x, grow * 1.001) * fade * smoothstep(0.1, 0.3, -VERTEX.z);
}
