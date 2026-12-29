shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
// Savia viva: luz verde o ámbar que corre por tallos, zarpas y siluetas. UV.y = largo.
#include "vfx.gdshaderinc"
instance uniform vec3 tinte : source_color = vec3(0.5, 0.95, 0.3);
instance uniform float brillo = 1.6;
instance uniform float crecer = 1.0;
instance uniform float fade = 1.0;

void fragment() {
	if (UV.y > crecer) discard;
	float corre = nz(vec2(UV.x * 0.8, UV.y * 0.9 - TIME * 0.7)).r;
	ALBEDO = tinte * brillo * (0.55 + 0.9 * corre);
	ALPHA = clamp(0.35 + corre, 0.0, 1.0) * fade * near_fade(-VERTEX.z);
}
