shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Acero, sangre y sombra del Asesino: forma plana y seca. UV.x = largo 0..1, UV.y = -1..1 del centro al filo.
#include "vfx.gdshaderinc"
instance uniform vec3 col_a : source_color = vec3(0.9);
instance uniform vec3 col_b : source_color = vec3(0.2);
instance uniform float avance = 1.0; // hasta dónde se dibujó
instance uniform float cola = 2.0;   // cuánto queda detrás de la punta (>1 = todo)
instance uniform float brillo = 1.0;
instance uniform float fade = 1.0;

void fragment() {
	float y = abs(UV.y);
	float a = step(UV.x, avance) * smoothstep(avance - cola - 0.08, avance - cola + 0.08, UV.x);
	ALBEDO = mix(col_a, col_b, smoothstep(0.35, 0.9, y)) * brillo;
	// Destello que corre por la punta.
	ALBEDO += vec3(0.6) * smoothstep(0.1, 0.0, avance - UV.x) * step(avance, 1.0);
	ALPHA = a * (1.0 - 0.6 * smoothstep(0.85, 1.0, y)) * fade * near_fade(-VERTEX.z);
}
