shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Vapor venenoso: jirón vertical que sube, roído por ruido. Siempre de frente a la cámara.
#include "vfx.gdshaderinc"
instance uniform vec3 col_a : source_color = vec3(0.3, 0.7, 0.1);
instance uniform vec3 col_b : source_color = vec3(0.05, 0.15, 0.02);
instance uniform float semilla = 0.0;
instance uniform float densidad = 0.7;
instance uniform float fade = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
		INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float sube = TIME * 0.35;
	float n = nz(vec2(UV.x * 0.9 + semilla, UV.y * 0.55 + sube)).r;
	p.x += (nz(vec2(semilla * 0.7, UV.y + sube)).g - 0.5) * 0.8;
	float cuerpo = 1.0 - smoothstep(0.25, 1.0, length(p));
	ALBEDO = mix(col_b, col_a, smoothstep(0.4, 0.75, n));
	ALPHA = cuerpo * smoothstep(0.3, 0.62, n) * densidad * fade * near_fade(-VERTEX.z);
}
