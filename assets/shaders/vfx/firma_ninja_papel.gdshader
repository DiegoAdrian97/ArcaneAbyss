shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, blend_mix, shadows_disabled;
// Papel, metal mate y hojas del Ninja: plano con fibra y filo marcado; "quema" lo come con brasa.
#include "vfx.gdshaderinc"
instance uniform vec3 col_a : source_color = vec3(0.85, 0.8, 0.68);
instance uniform vec3 col_b : source_color = vec3(0.3, 0.26, 0.2);
instance uniform float quema = 0.0;
instance uniform float fade = 1.0;

void fragment() {
	float fibra = nz(vec2(UV.x * 3.0, UV.y * 0.7)).b;
	float n = nz(vec2(UV.x * 0.8 + 0.3, UV.y * 0.4)).r;
	vec3 c = mix(col_a, col_b, smoothstep(0.55, 0.95, abs(UV.y))) * (0.82 + 0.36 * fibra);
	float brasa = step(n, quema + 0.08) * step(0.001, quema);
	ALBEDO = mix(c, vec3(2.4, 0.7, 0.1), brasa);
	ALPHA = step(quema, n) * fade * near_fade(-VERTEX.z);
}
