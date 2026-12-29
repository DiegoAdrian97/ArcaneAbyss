shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Vacío: materia negra opaca con un filo violeta en los bordes.
#include "vfx.gdshaderinc"
instance uniform vec3 col : source_color = vec3(0.45, 0.14, 0.75);
instance uniform float fade = 1.0;
instance uniform float grow = 1.0;

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float flat_edge = smoothstep(0.55, 1.0, abs(UV.y - 0.5) * 2.0);
	float swirl = nz(UV * 2.0 + vec2(TIME * 0.2, -TIME * 0.35)).g;
	float rim = clamp(max(flat_edge, pow(1.0 - facing, 3.0)) + smoothstep(0.62, 0.75, swirl) * 0.35, 0.0, 1.0);
	ALBEDO = mix(vec3(0.006, 0.0, 0.014), col * 2.4, rim);
	ALPHA = step(UV.x, grow * 1.001) * fade * 0.94 * smoothstep(0.15, 0.45, -VERTEX.z);
}
