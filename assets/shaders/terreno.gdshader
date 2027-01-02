shader_type spatial;
render_mode cull_back, diffuse_burley;
#include "res://assets/shaders/comun.gdshaderinc"
// Heightmap terrain: up to 16 layers in procedural sectors; only the 3 heaviest are sampled.
// Terrain mesh must not be rotated. Vertex colour R = vegetation shade / AO.

uniform sampler2DArray terreno_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray terreno_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray terreno_orm : filter_linear_mipmap, repeat_enable;
uniform sampler2D control0 : hint_default_black, filter_linear, repeat_disable;
uniform sampler2D control1 : hint_default_transparent, filter_linear, repeat_disable;
uniform int capas[8];
uniform bool usar_extra = false;
uniform sampler2D control2 : hint_default_transparent, filter_linear, repeat_disable;
uniform sampler2D control3 : hint_default_transparent, filter_linear, repeat_disable;
uniform int capas_extra[8];
uniform int capa_acantilado = 5;
uniform bool mezclar_roca = false;
uniform sampler2D pesos_roca : filter_linear, repeat_disable;
uniform vec2 centro_roca;
varying vec3 mezcla_roca;
uniform vec2 terreno_origen = vec2(-128.0);
uniform vec2 terreno_tam = vec2(256.0);
uniform float metros_por_textura = 3.0;

varying vec3 w_pos;
varying vec3 w_nor;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nor = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	mezcla_roca = vec3(1.0, 0.0, 0.0);
	if (mezclar_roca) {
		// Centrar los extremos de los 256 m en los texeles 0 y 32.
		vec2 texel = (w_pos.xz - centro_roca) / 8.0 + 16.5;
		mezcla_roca = textureLod(pesos_roca, texel / 33.0, 0.0).rgb;
	}
}

void fragment() {
	vec2 cuv = (w_pos.xz - terreno_origen) / terreno_tam;
	vec4 c0 = texture(control0, cuv);
	vec4 c1 = texture(control1, cuv);
	vec4 c2 = vec4(0.0);
	vec4 c3 = vec4(0.0);
	if (usar_extra) {
		c2 = texture(control2, cuv);
		c3 = texture(control3, cuv);
	}
	float w[16] = { c0.r, c0.g, c0.b, c0.a, c1.r, c1.g, c1.b, c1.a,
		c2.r, c2.g, c2.b, c2.a, c3.r, c3.g, c3.b, c3.a };
	ivec3 id = ivec3(0);
	vec3 wt = vec3(0.0);
	for (int i = 0; i < (usar_extra ? 16 : 8); i++) {
		if (w[i] > wt.x) {
			wt = vec3(w[i], wt.x, wt.y);
			id = ivec3(i, id.x, id.y);
		} else if (w[i] > wt.y) {
			wt = vec3(wt.x, w[i], wt.y);
			id = ivec3(id.x, i, id.y);
		} else if (w[i] > wt.z) {
			wt.z = w[i];
			id.z = i;
		}
	}
	if (wt.x <= 0.01) wt.x = 1.0;
	for (int i = 0; i < 3; i++) {
		int slot = id[i];
		id[i] = slot < 8 ? capas[slot] : capas_extra[slot - 8];
	}

	vec2 uv = w_pos.xz / metros_por_textura;
	// Gentle warp so straight tile rows never line up.
	vec4 ground = ruido(w_pos.xz * 0.031);
	uv += (ground.rg - 0.5) * 0.6;
	vec2 dx = dFdx(uv);
	vec2 dy = dFdy(uv);
	float cam_dist = length(VERTEX);

	vec3 alb = vec3(0.0);
	vec3 orm = vec3(0.0);
	vec2 nrm = vec2(0.0);
	float hs[3];
	vec3 als[3];
	vec3 orms[3];
	vec2 nrms[3];
	float top = 0.0;
	for (int k = 0; k < 3; k++) {
		hs[k] = -10.0;
		if (wt[k] > 0.01) {
			vec3 t = vec3(uv, float(id[k]));
			// Cobble sits a bit darker than the pale source set.
			als[k] = textureGrad(terreno_albedo, t, dx, dy).rgb * (id[k] == 7 ? 0.8 : 1.0);
			orms[k] = textureGrad(terreno_orm, t, dx, dy).rgb;
			nrms[k] = textureGrad(terreno_normal, t, dx, dy).rg * 2.0 - 1.0;
			hs[k] = wt[k] * 1.6 + orms[k].b * 0.7;
			top = max(top, hs[k]);
		}
	}
	float sum = 0.0;
	for (int k = 0; k < 3; k++) {
		float b = max(hs[k] - (top - 0.25), 0.0);
		if (b > 0.0) {
			alb += als[k] * b;
			orm += orms[k] * b;
			nrm += nrms[k] * b;
			sum += b;
		}
	}
	alb /= sum;
	orm /= sum;
	nrm /= sum;

	// Far away, modulate with a much larger rescale of the dominant layer to kill repetition.
	float far_mix = smoothstep(12.0, 55.0, cam_dist);
	float dominance = smoothstep(0.0, 0.32, wt.x - wt.y);
	vec3 big = alb;
	if (far_mix * dominance > 0.0) {
		big = textureGrad(terreno_albedo, vec3(uv.yx * 0.17, float(id.x)), dx.yx * 0.17, dy.yx * 0.17).rgb;
	}
	// Solo modular valor: un cambio de capa dominante no debe cambiar el color a distancia.
	float lightness = dot(big, vec3(0.2126, 0.7152, 0.0722));
	float local_value = dot(alb, vec3(0.2126, 0.7152, 0.0722));
	alb *= mix(1.0, clamp((lightness + 0.025) / (local_value + 0.025), 0.6, 1.5), far_mix * dominance * 0.55);
	nrm *= mix(0.85, 0.4, far_mix);

	vec3 n = normalize(w_nor);
	vec3 n_top = normalize(vec3(n.x + nrm.x, n.y, n.z - nrm.y));
	float cliff = 1.0 - smoothstep(0.62, 0.80, n.y + (ruido(w_pos.xz * 0.19).g - 0.5) * 0.18);
	float m = metros_por_textura * 1.6;
	vec2 ux = vec2(w_pos.z, -w_pos.y) / m;
	vec2 uz = vec2(w_pos.x, -w_pos.y) / m;
	vec2 ddx_x = dFdx(ux), ddy_x = dFdy(ux), ddx_z = dFdx(uz), ddy_z = dFdy(uz);
	if (cliff > 0.001) {
		vec2 bw = pow(abs(n.xz), vec2(4.0));
		bw /= max(bw.x + bw.y, 0.001);
		vec3 ca = vec3(0.0);
		vec3 co = vec3(0.0);
		vec2 tx = vec2(0.0);
		vec2 tz = vec2(0.0);
		vec3 pesos = mezcla_roca / max(dot(mezcla_roca, vec3(1.0)), 0.001);
		vec3 capas_roca = mezclar_roca ? vec3(5.0, 10.0, 12.0) : vec3(float(capa_acantilado));
		for (int i = 0; i < 3; i++) {
			if (pesos[i] <= 0.0) continue;
			vec3 px = vec3(ux, capas_roca[i]);
			vec3 pz = vec3(uz, capas_roca[i]);
			ca += pesos[i] * (textureGrad(terreno_albedo, px, ddx_x, ddy_x).rgb * bw.x + textureGrad(terreno_albedo, pz, ddx_z, ddy_z).rgb * bw.y);
			tx += pesos[i] * (textureGrad(terreno_normal, px, ddx_x, ddy_x).rg * 2.0 - 1.0);
			tz += pesos[i] * (textureGrad(terreno_normal, pz, ddx_z, ddy_z).rg * 2.0 - 1.0);
			co += pesos[i] * (textureGrad(terreno_orm, px, ddx_x, ddy_x).rgb * bw.x + textureGrad(terreno_orm, pz, ddx_z, ddy_z).rgb * bw.y);
		}
		vec3 n_side = normalize(n + vec3(0.0, tx.y, tx.x) * bw.x + vec3(tz.x, tz.y, 0.0) * bw.y);
		// Horizontal strata give cliffs a readable, painted structure.
		float strata = ruido(vec2(w_pos.y * 0.09, (w_pos.x + w_pos.z) * 0.006)).r;
		ca *= mix(vec3(0.70, 0.74, 0.80), vec3(1.35, 1.26, 1.15), strata);
		alb = mix(alb, ca, cliff);
		orm = mix(orm, co, cliff);
		n_top = normalize(mix(n_top, n_side, cliff));
	}

	alb = macro_var(alb, w_pos, 0.8);
	// El suelo con pasto acompaña a la estación.
	float verde = smoothstep(0.0, 0.04, alb.g - alb.b) * (1.0 - cliff);
	vec4 e = estacion();
	alb *= mix(vec3(1.0), vec3(1.35, 0.95, 0.6), e.z * verde);
	alb *= mix(vec3(1.0), vec3(0.95, 1.12, 0.9), e.x * verde);
	float rough = clamp(orm.g, 0.05, 1.0);
	float shade = COLOR.r;
	float ao = orm.r * shade;
	float crevice = (1.0 - smoothstep(0.15, 0.56, orm.b)) * (1.0 - far_mix) * (1.0 - cliff);
	alb *= mix(0.64, 1.0, ao) * mix(vec3(1.0), vec3(0.81, 0.84, 0.90), crevice);
	rough = mix(rough, 0.94, crevice * 0.42);
	// Sedimento ocre expuesto y tierra oscura entre las piedras al llover.
	float sediment = smoothstep(0.39, 0.77, ground.b + 0.16 * (ground.a - 0.5));
	float silt = sediment * (1.0 - cliff) * (0.26 + 0.74 * crevice);
	alb *= mix(vec3(1.0), mix(vec3(1.24, 1.06, 0.82), vec3(0.72, 0.70, 0.66), g_humedad), silt);
	float cover;
	accumulate(w_pos, n_top.y, 0.6, 0.85, alb, rough, cover);
	float puddle = wetness(w_pos, n.y, 1.0, crevice, alb, rough);
	n_top = normalize(mix(n_top, n, puddle * 0.95));
	vec2 gotas = ondas(w_pos, puddle);
	n_top = normalize(n_top + vec3(gotas.x, 0.0, gotas.y) * 0.45);

	ALBEDO = clamp(alb, vec3(0.02), vec3(0.9));
	ROUGHNESS = rough;
	SPECULAR = 0.5;
	AO = ao;
	AO_LIGHT_AFFECT = 0.15;
	NORMAL = normalize((VIEW_MATRIX * vec4(n_top, 0.0)).xyz);
}
