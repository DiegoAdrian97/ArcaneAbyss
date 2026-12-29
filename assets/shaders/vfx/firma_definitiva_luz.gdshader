shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
// Luz de las definitivas: suma sin tapar.
#include "vfx.gdshaderinc"
instance uniform vec3 tinte : source_color = vec3(1.0);
instance uniform float fade = 1.0;

void fragment() {
	ALBEDO = tinte * (1.2 + 0.4 * sin(TIME * 9.0 + VERTEX.y * 4.0));
	ALPHA = 0.7 * fade * near_fade(-VERTEX.z);
}
