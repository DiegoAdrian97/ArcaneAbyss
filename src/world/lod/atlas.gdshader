shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
#include "res://assets/shaders/comun.gdshaderinc"
// Props chicos: las mismas cuentas de entorno.gdshader, con todos los materiales en un arreglo (capa en UV2.x).

uniform sampler2DArray albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 forma[16]; // uv_escala, rugosidad, metal, normal_fuerza
uniform vec4 clima_capa[16]; // variacion, acumula, mojable, desgaste
uniform vec4 patina_capa[16]; // rgb lineal

varying vec3 w_pos;
varying vec3 w_nor;
varying flat int capa;

void vertex() {
	capa = int(UV2.x + 0.5);
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nor = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec4 f = forma[capa];
	vec4 c = clima_capa[capa];
	vec3 uv = vec3(UV * f.x, float(capa));
	float vc = 1.0 - step(0.99, COLOR.a);
	float v_ao = mix(1.0, COLOR.r, vc);
	float v_mask = mix(1.0, COLOR.g, vc);
	float v_wear = COLOR.b * vc * c.w;
	vec3 albedo = texture(albedo_tex, uv).rgb;
	vec3 orm = texture(orm_tex, uv).rgb;
	vec2 nm = texture(normal_tex, uv).rg;
	albedo = macro_var(albedo, w_pos, c.x);
	float rough = clamp(orm.g * f.y, 0.04, 1.0);
	float ao = orm.r * v_ao;
	vec4 mottling = ruido(w_pos.xz * 0.9 + w_pos.y * vec2(1.3, 0.57));
	float wear = v_wear * smoothstep(0.26, 0.72, mottling.g);
	float recess = 1.0 - smoothstep(0.42, 0.97, ao);
	vec3 patina = patina_capa[capa].rgb;
	float oxide = smoothstep(0.54, 0.87, mottling.r + recess * 0.32 + (mottling.a - 0.5) * 0.22)
		* step(0.001, patina.r) * (1.0 - wear);
	albedo = mix(albedo, patina, oxide * 0.72);
	albedo = mix(albedo, albedo * 1.45 + vec3(0.04), wear);
	rough = mix(rough, 0.86, oxide);
	rough = mix(rough, rough * 0.68, wear);
	rough = clamp(rough + (mottling.a - 0.5) * 0.09 + recess * 0.07, 0.05, 1.0);
	albedo *= mix(0.68, 1.0, ao);
	float cover;
	accumulate(w_pos, w_nor.y + (nm.g - 0.5) * 0.5, v_mask, c.y, albedo, rough, cover);
	float puddle = wetness(w_pos, w_nor.y, c.z, recess, albedo, rough);
	ALBEDO = albedo;
	ROUGHNESS = rough;
	METALLIC = orm.b * f.z * (1.0 - cover) * (1.0 - oxide);
	SPECULAR = 0.45;
	AO = ao;
	AO_LIGHT_AFFECT = 0.45;
	NORMAL_MAP = vec3(nm, 1.0);
	NORMAL_MAP_DEPTH = f.w * (1.0 - puddle * 0.7) * (1.0 - cover * 0.6);
}
