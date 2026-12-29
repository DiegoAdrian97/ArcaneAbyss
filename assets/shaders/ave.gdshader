shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Birds and butterflies in one MultiMesh. UV.x = distance to the body (0..1); INSTANCE_CUSTOM: flap phase, flap amount, folded, beats per second / 16.

uniform float brillo = 0.0;

varying vec3 tono;

#include "res://assets/shaders/comun.gdshaderinc"
// Pelo o pluma de cerca: el juego carga el juego PBR en MaterialLibrary.shader_material().
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

varying vec3 en_modelo;

void vertex() {
	en_modelo = VERTEX;
	float wing = UV.x;
	float beat = sin(TIME * INSTANCE_CUSTOM.a * 16.0 * 6.2832 + INSTANCE_CUSTOM.r * 6.2832);
	float angle = mix(beat * 0.95 * INSTANCE_CUSTOM.g + 0.12, -1.0, INSTANCE_CUSTOM.b); // folded, the wings hang along the flanks
	float side = sign(VERTEX.x);
	float reach = abs(VERTEX.x) * mix(1.0, 0.3, INSTANCE_CUSTOM.b * step(0.01, wing));
	VERTEX.x = side * reach * cos(angle * step(0.01, wing));
	VERTEX.y += reach * sin(angle * step(0.01, wing)) * (0.7 + wing * 0.5);
	tono = COLOR.rgb;
}

void fragment() {
	vec2 uv = (en_modelo.zy + en_modelo.x * vec2(0.3, 0.8)) * 7.0;
	vec2 d1 = dFdx(uv), d2 = dFdy(uv);
	NORMAL = relieve_normal(NORMAL, ejes_uv(dFdx(VERTEX), dFdy(VERTEX), d1, d2, NORMAL), textureGrad(normal_tex, uv, d1, d2).rg, 0.8);
	ALBEDO = tono * mix(1.0, 0.7, UV.x);
	EMISSION = tono * brillo;
	ROUGHNESS = clamp(0.9 + (textureGrad(orm_tex, uv, d1, d2).g - 0.7) * 0.6, 0.04, 1.0);
	BACKLIGHT = tono * 0.25;
}
