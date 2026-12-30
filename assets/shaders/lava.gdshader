shader_type spatial;
render_mode cull_back, world_vertex_coords;
#include "res://assets/shaders/comun.gdshaderinc"

uniform vec3 color_caliente : source_color = vec3(1.0, 0.72, 0.22);
uniform vec3 color_medio : source_color = vec3(1.0, 0.30, 0.03);
uniform vec3 color_costra : source_color = vec3(0.045, 0.03, 0.028);
uniform float energia = 5.0;
uniform float escala = 0.11;
uniform vec2 flujo = vec2(0.02, 0.008);

uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
varying vec3 w_pos;

void vertex() {
	w_pos = VERTEX;
}

void fragment() {
	vec2 p = w_pos.xz * escala + w_pos.y * escala * 0.5;
	vec2 warp = ruido(p * 0.7 + flujo * TIME * 0.4).rg - 0.5;
	float a = ruido(p + warp * 0.6 + flujo * TIME).r;
	float b = ruido(p * 1.9 - warp * 0.4 - flujo.yx * TIME * 0.6).g;
	float cracks = 1.0 - smoothstep(0.0, 0.16, abs(a - b));
	float pool = smoothstep(0.55, 0.72, a * 0.5 + b * 0.5);
	float heat = clamp(cracks + pool, 0.0, 1.0);
	float pulse = 0.85 + sin(TIME * 1.3 + a * 12.0) * 0.15;
	vec3 hot = mix(color_medio, color_caliente, smoothstep(0.6, 1.0, heat));
	ALBEDO = color_costra * (0.6 + ruido(p * 6.0).a);
	// La costra tiene la textura del basalto. Las grietas líquidas son más lisas.
	vec2 uv = p * 5.0 + flujo * TIME * 0.14;
	vec2 dx = dFdx(uv), dy = dFdy(uv);
	vec3 px = dFdx(VERTEX), py = dFdy(VERTEX);
	float crust = (1.0 - heat) * (1.0 - smoothstep(16.0, 45.0, -VERTEX.z));
	ROUGHNESS = mix(0.85, 0.31, heat);
	if (crust > 0.0 && !IN_SHADOW_PASS) {
		vec3 orm = textureGrad(orm_tex, uv, dx, dy).rgb;
		vec2 nm = textureGrad(normal_tex, uv, dx, dy).rg;
		NORMAL = relieve_normal(NORMAL, ejes_uv(px,py,dx,dy,NORMAL), nm, 0.78 * crust);
		ROUGHNESS = mix(ROUGHNESS, clamp(orm.g, 0.57, 0.96), crust);
		AO = mix(1.0, orm.r, crust);
	}
	EMISSION = hot * pow(heat, 2.2) * energia * pulse;
}
