shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
#include "res://assets/shaders/comun.gdshaderinc"
// Props chicos: las mismas cuentas de entorno.gdshader, con todos los materiales en un arreglo (capa en UV2.x).

uniform sampler2DArray albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 forma[16]; // uv_escala, rugosidad, metal, normal_fuerza
uniform vec4 clima_capa[16]; // variacion, acumula, mojable, desgaste
uniform vec4 patina_capa[16]; // rgb lineal, acabado (1 = mampostería)
uniform vec4 f0_capa[16]; // color del metal (lineal), fibra
uniform vec4 medio_capa[16]; // albedo_medio, detalle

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
	vec3 f0 = f0_capa[capa].rgb;
	float fibra = f0_capa[capa].w;
	vec3 albedo = texture(albedo_tex, uv).rgb;
	vec3 orm = texture(orm_tex, uv).rgb;
	vec2 nm = texture(normal_tex, uv).rg;
	if (f0.r > 0.0 && g_metal > 0.5) {
		albedo = mix(albedo, min(f0 * clamp(albedo / medio_capa[capa].rgb, vec3(0.35), vec3(1.25)), vec3(1.0)), orm.b);
	}
	float close_up = medio_capa[capa].w * 0.35 * (1.0 - smoothstep(1.2, 2.5, length(VERTEX)));
	vec2 micro_uv = uv.xy * mix(vec2(4.7), vec2(2.7, 5.5), fibra) + vec2(0.29, 0.63);
	vec2 dx = dFdx(micro_uv), dy = dFdy(micro_uv);
	if (close_up > 0.001) {
		nm += (textureGrad(normal_tex, vec3(micro_uv, uv.z), dx, dy).rg - 0.5) * close_up;
	}
	albedo = macro_var(albedo, w_pos, c.x);
	float rough = clamp(orm.g * f.y, 0.04, 1.0);
	float ao = orm.r * v_ao;
	vec4 mottling = ruido(w_pos.xz * 0.9 + w_pos.y * vec2(1.3, 0.57));
	float wear = v_wear * smoothstep(0.26, 0.72, mottling.g);
	float recess = 1.0 - smoothstep(0.42, 0.97, ao);
	float damp = smoothstep(0.15, 0.25, g_musgo) * v_mask;
	if (patina_capa[capa].w > 0.5 && damp > 0.001) {
		vec2 wall = vec2(dot(w_pos.xz, vec2(0.83, 0.71)), w_pos.y);
		vec4 stains = ruido(wall * vec2(0.65, 0.064) + 0.04 * mottling.rg);
		float runoff = smoothstep(0.49, 0.79, stains.g + 0.18 * recess) * (1.0 - abs(w_nor.y));
		float bloom = smoothstep(0.63, 0.91, mottling.b + 0.28 * recess + 0.13 * stains.r);
		albedo *= mix(vec3(1.0), vec3(0.85, 0.76, 0.69), runoff * 0.45 * damp);
		albedo = mix(albedo, vec3(0.093, 0.119, 0.054), bloom * (0.06 + 0.24 * g_musgo) * damp);
		rough = mix(rough, 0.91, bloom * 0.25 * damp);
	}
	nm = clamp(nm, vec2(0.0), vec2(1.0));
	vec3 patina = patina_capa[capa].rgb;
	float oxide = smoothstep(0.54, 0.87, mottling.r + recess * 0.32 + (mottling.a - 0.5) * 0.22)
		* step(0.001, patina.r) * (1.0 - wear);
	albedo = mix(albedo, patina, oxide * 0.72);
	albedo = mix(albedo, albedo * 1.45 + mix(vec3(0.026), vec3(0.065, 0.035, 0.012), fibra), wear);
	rough = mix(rough, 0.86, oxide);
	rough = mix(rough, rough * 0.68, wear);
	rough = clamp(rough + (mottling.a - 0.5) * 0.09 + recess * 0.07, 0.05, 1.0);
	albedo *= mix(0.72, 1.0, ao);
	float cover;
	accumulate(w_pos, w_nor.y + (nm.g - 0.5) * 0.5, v_mask, c.y, albedo, rough, cover);
	float puddle = wetness(w_pos, w_nor.y, c.z, recess, albedo, rough);
	nm = clamp(nm + ondas(w_pos, puddle) * 0.5, vec2(0.0), vec2(1.0));
	ROUGHNESS = rough;
	METALLIC = orm.b * mix(f.z, f0.r > 0.0 ? 0.95 : f.z, g_metal) * (1.0 - cover) * (1.0 - oxide);
	ALBEDO = clamp(albedo, vec3(0.02), vec3(mix(0.9, 1.0, METALLIC)));
	SPECULAR = 0.5;
	AO = ao;
	AO_LIGHT_AFFECT = 0.2;
	NORMAL_MAP = vec3(nm, 1.0);
	NORMAL_MAP_DEPTH = f.w * (1.0 - puddle * 0.7) * (1.0 - cover * 0.6);
}
