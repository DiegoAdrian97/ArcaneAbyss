shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Nube de tierra (Guerrero): el color y el apagado salen de la partícula.
#include "vfx.gdshaderinc"

void vertex() {
	float a = INSTANCE_CUSTOM.x;
	mat4 cam = INV_VIEW_MATRIX;
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(cam[0] * s, cam[1] * s, cam[2] * s, MODEL_MATRIX[3]);
	VERTEX.xy = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy;
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float n = nz(UV * 0.7 + COLOR.a).r;
	float d = length(q) + (n - 0.5) * 0.8;
	ALBEDO = COLOR.rgb * (0.75 + 0.5 * n);
	ALPHA = (1.0 - smoothstep(0.35, 0.95, d)) * COLOR.a * smoothstep(0.2, 0.9, -VERTEX.z);
}
