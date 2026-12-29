shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Humo en bocanadas de tinta aguada: contorno grumoso, dos tonos planos y luz en el borde de arriba.
#include "vfx.gdshaderinc"
instance uniform vec3 col_a : source_color = vec3(0.16, 0.16, 0.18);
instance uniform vec3 col_b : source_color = vec3(0.62, 0.62, 0.65);
instance uniform float semilla = 0.0;
instance uniform float disolver = 0.0;
instance uniform float fade = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
		INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float n = nz(UV * 0.7 + vec2(semilla, TIME * 0.06)).r;
	float n2 = nz(UV * 1.9 - vec2(TIME * 0.09, semilla)).g;
	float d = length(p) + (n - 0.5) * 0.9 + (n2 - 0.5) * 0.35;
	ALBEDO = mix(col_a, col_b, step(0.25, -p.y * 0.6 + d * 0.55 - 0.1));
	ALPHA = (1.0 - smoothstep(0.7, 0.82, d)) * step(disolver, n2 + 0.02) * 0.9 * fade * near_fade(-VERTEX.z);
}
