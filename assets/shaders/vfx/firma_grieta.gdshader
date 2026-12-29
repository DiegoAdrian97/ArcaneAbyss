shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Rajas y surcos en el piso (Guerrero): UV.x cruza la raja, UV.y 0..1 desde el golpe hacia afuera.
#include "vfx.gdshaderinc"
instance uniform vec3 tinte : source_color = vec3(0.5, 0.4, 0.28);
instance uniform float fade = 1.0;
instance uniform float avance = 1.0;

void fragment() {
	if (UV.y > avance) discard;
	float x = abs(UV.x - 0.5) * 2.0;
	float n = nz(vec2(UV.y * 3.0, UV.x)).g;
	float labio = smoothstep(0.45, 0.7, x);
	ALBEDO = mix(vec3(0.015, 0.01, 0.006), tinte * (0.7 + n), labio);
	ALPHA = (1.0 - smoothstep(0.75, 1.0, x + (n - 0.5) * 0.4)) * fade * near_fade(-VERTEX.z);
}
