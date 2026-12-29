shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
#include "res://assets/shaders/comun.gdshaderinc"
// All architecture and props. Vertex colour: R AO, G accumulation mask, B edge wear (A = 0 on rigid meshes).

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
// Los techos y los herrajes comparten una superficie en las casas de las Agujas.
uniform float alero = 10.2;
uniform float teja_brillo = 0.0;
uniform vec3 pizarra : source_color = vec3(0.0);
uniform sampler2D teja_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D teja_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D teja_orm : filter_linear_mipmap, repeat_enable;
uniform vec3 patina : source_color = vec3(0.0);
uniform float fibra = 0.0;
uniform int acabado = 0; // 1 mampostería
uniform vec3 tinte : source_color = vec3(1.0);
uniform float uv_escala = 1.0;
uniform float rugosidad = 1.0;
uniform float metal = 0.0;
uniform float normal_fuerza = 1.0;
uniform float detalle : hint_range(0.0, 2.0) = 0.7;
uniform float variacion : hint_range(0.0, 1.0) = 1.0;
uniform float acumula : hint_range(0.0, 1.0) = 1.0;
uniform float mojable : hint_range(0.0, 1.0) = 1.0;
uniform float desgaste : hint_range(0.0, 1.0) = 1.0;
uniform vec3 emision : source_color = vec3(0.0);
uniform float emision_energia = 0.0;
uniform sampler2D emision_mascara : hint_default_white, filter_linear_mipmap, repeat_enable;

varying float altura_local;
varying vec3 w_pos;
varying vec3 w_nor;

void vertex() {
	altura_local = VERTEX.y;
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nor = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec2 uv = UV * uv_escala;
	// Meshes without vertex colours read as white: A = 1 flags it.
	float vc = 1.0 - step(0.99, COLOR.a);
	float v_ao = mix(1.0, COLOR.r, vc);
	float v_mask = mix(1.0, COLOR.g, vc);
	float v_wear = COLOR.b * vc * desgaste;

	vec3 albedo = texture(albedo_tex, uv).rgb * tinte;
	vec3 orm = texture(orm_tex, uv).rgb;
	vec2 nm = texture(normal_tex, uv).rg;
	float roof = 0.0;
	if (pizarra.r > 0.0) {
		roof = smoothstep(alero - 0.24, alero, altura_local);
		vec3 tiles = texture(teja_albedo, uv).rgb;
		float value = dot(tiles, vec3(0.2126, 0.7152, 0.0722));
		albedo = mix(albedo, mix(vec3(value), tiles, 0.2) * pizarra * 1.55, roof);
		nm = mix(nm, texture(teja_normal, uv).rg, roof);
		orm = mix(orm, texture(teja_orm, uv).rgb, roof);
	}
	// Grano fino solo de cerca: relieve, nunca color.
	float close_up = detalle * 0.35 * (1.0 - roof) * (1.0 - smoothstep(1.2, 2.5, length(VERTEX)));
	vec2 micro_uv = uv * mix(vec2(4.7), vec2(2.7, 5.5), fibra) + vec2(0.29, 0.63);
	vec2 dx = dFdx(micro_uv), dy = dFdy(micro_uv);
	if (close_up > 0.001) {
		nm += (textureGrad(normal_tex, micro_uv, dx, dy).rg - 0.5) * close_up;
	}
	albedo = macro_var(albedo, w_pos, variacion);
	float rough = clamp(orm.g * rugosidad, 0.04, 1.0);
	float ao = orm.r * v_ao;
	vec4 mottling = ruido(w_pos.xz * 0.9 + w_pos.y * vec2(1.3, 0.57));
	float wear = v_wear * smoothstep(0.26, 0.72, mottling.g);
	float recess = 1.0 - smoothstep(0.42, 0.97, ao);
	// Chorreado y liquen: solo en exteriores con musgo (las cuevas y las casas quedan limpias).
	float damp = smoothstep(0.15, 0.25, g_musgo) * v_mask;
	if (acabado == 1 && damp > 0.001) {
		// Vetas de óxido de hierro y liquen en las juntas, continuas entre piezas.
		vec2 wall = vec2(dot(w_pos.xz, vec2(0.83, 0.71)), w_pos.y);
		vec4 stains = ruido(wall * vec2(0.65, 0.064) + 0.04 * mottling.rg);
		float runoff = smoothstep(0.49, 0.79, stains.g + 0.18 * recess) * (1.0 - abs(w_nor.y));
		float bloom = smoothstep(0.63, 0.91, mottling.b + 0.28 * recess + 0.13 * stains.r);
		albedo *= mix(vec3(1.0), vec3(0.85, 0.76, 0.69), runoff * 0.45 * damp);
		albedo = mix(albedo, vec3(0.093, 0.119, 0.054), bloom * (0.06 + 0.24 * g_musgo) * damp);
		rough = mix(rough, 0.91, bloom * 0.25 * damp);
	}
	nm = clamp(nm, vec2(0.0), vec2(1.0));
	float oxide = smoothstep(0.54, 0.87, mottling.r + recess * 0.32 + (mottling.a - 0.5) * 0.22)
		* step(0.001, patina.r) * (1.0 - wear) * (1.0 - roof);
	albedo = mix(albedo, patina, oxide * 0.72);
	albedo = mix(albedo, albedo * 1.45 + mix(vec3(0.026), vec3(0.065, 0.035, 0.012), fibra), wear);
	rough = mix(rough, 0.86, oxide);
	rough = mix(rough, rough * 0.68, wear);
	rough = clamp(rough + (mottling.a - 0.5) * 0.09 + recess * 0.07, 0.05, 1.0);
	albedo *= mix(0.68, 1.0, ao);

	float cover;
	float up = w_nor.y + (nm.g - 0.5) * 0.5;
	accumulate(w_pos, up, v_mask, acumula, albedo, rough, cover);
	float puddle = wetness(w_pos, w_nor.y, mojable, recess, albedo, rough);

	nm = clamp(nm + ondas(w_pos, puddle) * 0.5, vec2(0.0), vec2(1.0));

	ALBEDO = albedo;
	ROUGHNESS = rough;
	METALLIC = mix(orm.b * metal * (1.0 - cover) * (1.0 - oxide) * (1.0 - roof), teja_brillo, roof * (1.0 - cover));
	SPECULAR = 0.45;
	AO = ao;
	AO_LIGHT_AFFECT = 0.45;
	NORMAL_MAP = vec3(nm, 1.0);
	NORMAL_MAP_DEPTH = normal_fuerza * (1.0 - puddle * 0.7) * (1.0 - cover * 0.6);
	EMISSION = emision * emision_energia * texture(emision_mascara, uv).r;
}
