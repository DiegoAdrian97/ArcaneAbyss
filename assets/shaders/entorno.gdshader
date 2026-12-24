shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
#include "res://assets/shaders/comun.gdshaderinc"
// All architecture and props. Vertex colour: R AO, G accumulation mask, B edge wear (A = 0 on rigid meshes).

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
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

varying vec3 w_pos;
varying vec3 w_nor;

void vertex() {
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
	float near = detalle * (1.0 - smoothstep(3.0, 10.0, length(VERTEX)));
	if (near > 0.001) {
		nm += (textureGrad(normal_tex, uv * 4.7, dFdx(uv) * 4.7, dFdy(uv) * 4.7).rg - 0.5) * near;
	}
	albedo = macro_var(albedo, w_pos, variacion);
	float rough = clamp(orm.g * rugosidad, 0.04, 1.0);
	float ao = orm.r * v_ao;
	float wear = v_wear * smoothstep(0.3, 0.7, ruido(w_pos.xz * 0.9 + w_pos.y * 1.3).g);
	albedo = mix(albedo, albedo * 1.7 + 0.025, wear);
	rough = mix(rough, rough * 0.75, wear);
	albedo *= mix(0.55, 1.0, ao);

	float cover;
	float up = w_nor.y + (nm.g - 0.5) * 0.5;
	accumulate(w_pos, up, v_mask, acumula, albedo, rough, cover);
	float puddle = wetness(w_pos, w_nor.y, mojable, albedo, rough);

	ALBEDO = albedo;
	ROUGHNESS = rough;
	METALLIC = orm.b * metal * (1.0 - cover);
	SPECULAR = 0.45;
	AO = ao;
	AO_LIGHT_AFFECT = 0.45;
	NORMAL_MAP = vec3(nm, 1.0);
	NORMAL_MAP_DEPTH = normal_fuerza * (1.0 - puddle * 0.95) * (1.0 - cover * 0.6);
	EMISSION = emision * emision_energia * texture(emision_mascara, uv).r;
}
