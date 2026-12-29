shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Acero en movimiento (Guerrero): UV.x 0 lomo .. 1 filo, UV.y 0..1 a lo largo del golpe.
#include "vfx.gdshaderinc"
instance uniform vec3 tinte : source_color = vec3(0.62, 0.66, 0.72);
instance uniform float fade = 1.0;
instance uniform float avance = 1.0; // hasta dónde llegó el filo
instance uniform float cola = 1.0;   // cuánto queda atrás

void fragment() {
	float detras = avance - UV.y;
	if (detras < 0.0 || detras > cola) discard;
	float k = 1.0 - detras / cola;
	float veta = nz(vec2(UV.x * 3.1, UV.y * 0.35)).r;
	float filo = smoothstep(0.82, 0.95, UV.x);
	float lomo = smoothstep(0.0, 0.35, UV.x);
	ALBEDO = tinte * (0.35 + veta * 0.9 + k * 0.35) + vec3(2.2, 2.3, 2.5) * filo;
	ALPHA = clamp(lomo * (0.25 + 0.55 * veta) + filo, 0.0, 1.0) * k * fade * smoothstep(0.12, 0.3, -VERTEX.z);
}
