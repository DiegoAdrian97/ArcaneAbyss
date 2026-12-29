shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
// Nada pegado al ojo tapa la pantalla.
#include "vfx.gdshaderinc"
// Billboarded glow with optional star spikes (flashes, muzzle, glints).
instance uniform vec3 col_core : source_color = vec3(1.0);
instance uniform vec3 col_mid : source_color = vec3(1.0, 0.5, 0.1);
instance uniform vec3 col_dark : source_color = vec3(0.2, 0.0, 0.0);
instance uniform float fade = 1.0;
instance uniform float spikes = 0.0;
instance uniform float power = 1.0;

void vertex() {
	mat4 m = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * m * mat4(vec4(s, 0, 0, 0), vec4(0, s, 0, 0), vec4(0, 0, s, 0), vec4(0, 0, 0, 1));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	float g = pow(clamp(1.0 - d, 0.0, 1.0), 2.2);
	float st = spikes * pow(clamp(1.0 - abs(p.x * p.y) * 30.0, 0.0, 1.0), 2.0) * clamp(1.0 - d, 0.0, 1.0);
	float a = clamp(g + st, 0.0, 1.0);
	ALBEDO = mix(col_mid, col_core, smoothstep(0.45, 1.0, a)) * power;
	ALPHA = a * fade * near_fade(-VERTEX.z);
}
