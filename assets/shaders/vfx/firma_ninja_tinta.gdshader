shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Pincelada del Ninja: negro con borde claro, borde deshilachado y cerda seca al final.
#include "vfx.gdshaderinc"
instance uniform vec3 col_a : source_color = vec3(0.02);
instance uniform vec3 col_b : source_color = vec3(0.9, 0.87, 0.8);
instance uniform float avance = 1.0;
instance uniform float cola = 2.0;
instance uniform float fade = 1.0;

void fragment() {
	float y = abs(UV.y);
	float borde = 1.0 - nz(vec2(UV.x * 2.7, UV.y * 0.15 + 0.2)).r * 0.4;
	float cerda = nz(vec2(UV.x * 0.35, UV.y * 2.1)).g;
	float seco = step(cerda, 0.42 + 0.35 * (1.0 - smoothstep(0.6, 1.0, UV.x)) + 0.25 * (1.0 - y));
	float a = step(y, borde) * seco * step(UV.x, avance) * step(avance - cola, UV.x);
	ALBEDO = mix(col_a, col_b, step(borde - 0.24, y));
	ALPHA = a * fade * near_fade(-VERTEX.z);
}
