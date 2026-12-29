shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://assets/shaders/comun.gdshaderinc"
// Edificios lejanos fundidos: color por vértice (sRGB); alfa 0 = ventana o fuego que brilla.

varying vec3 w_pos;
varying vec3 w_nor;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nor = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 albedo = pow(COLOR.rgb, vec3(2.2));
	float glow = 1.0 - COLOR.a;
	albedo = macro_var(albedo, w_pos, 1.0);
	float rough = 0.85;
	float cover;
	accumulate(w_pos, w_nor.y, 1.0 - glow, 1.0, albedo, rough, cover);
	wetness(w_pos, w_nor.y, 1.0, 0.0, albedo, rough);
	ALBEDO = albedo * 0.9;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
	EMISSION = pow(COLOR.rgb, vec3(2.2)) * glow * 1.6;
}
