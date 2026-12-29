shader_type spatial;
render_mode specular_disabled;
// Small ground animals in one MultiMesh. UV2.x = how far a vertex moves (metres or 0..1), UV2.y = part / 8:
// 0 body, 1 front leg, 2 hind leg, 3 ear/wing, 4 tail, 5 head, 6 throat. INSTANCE_CUSTOM: r phase, g running.

#include "res://assets/shaders/comun.gdshaderinc"
// Pelo o pluma de cerca: el juego carga el juego PBR en MaterialLibrary.shader_material().
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

varying vec3 en_modelo;

void vertex() {
	en_modelo = VERTEX;
	int part = int(UV2.y * 8.0 + 0.5);
	float w = UV2.x;
	float phase = INSTANCE_CUSTOM.r * 6.2832;
	float run = INSTANCE_CUSTOM.g;
	float stride = TIME * 14.0 + phase;
	float idle = 1.0 - run;
	VERTEX += NORMAL * 0.0025 * sin(TIME * 2.6 + phase) * step(0.02, VERTEX.y); // breathing
	if (part == 1 || part == 2) { // front and hind legs in opposite beats
		float s = stride + (part == 2 ? 2.6 : 0.0);
		VERTEX.z += w * sin(s) * run;
		VERTEX.y += w * max(cos(s), 0.0) * 0.6 * run;
	} else if (part == 3) { // ears lie back running, twitch resting
		VERTEX.z += w * (0.7 * run + 0.12 * step(0.92, sin(TIME * 1.7 + phase)) * sin(TIME * 30.0));
		VERTEX.y -= w * 0.25 * run;
	} else if (part == 4) {
		VERTEX.x += w * sin(TIME * 3.1 + phase) * 0.35;
		VERTEX.y += w * sin(stride) * 0.5 * run;
	} else if (part == 5) { // head down to feed now and then
		float feed = smoothstep(0.55, 0.9, sin(TIME * 0.7 + phase)) * idle;
		VERTEX.y -= w * feed * 2.4;
		VERTEX.z -= w * feed * 0.8;
		VERTEX.y += w * 0.4 * sin(stride) * run;
	} else if (part == 6) {
		VERTEX += NORMAL * w * max(sin(TIME * 5.0 + phase), 0.0) * 0.012 * idle;
	}
}

void fragment() {
	vec2 uv = (en_modelo.zy + en_modelo.x * vec2(0.3, 0.8)) * 7.0;
	vec2 d1 = dFdx(uv), d2 = dFdy(uv);
	NORMAL = relieve_normal(NORMAL, ejes_uv(dFdx(VERTEX), dFdy(VERTEX), d1, d2, NORMAL), textureGrad(normal_tex, uv, d1, d2).rg, 0.8);
	ALBEDO = COLOR.rgb;
	ROUGHNESS = clamp(0.92 + (textureGrad(orm_tex, uv, d1, d2).g - 0.7) * 0.6, 0.04, 1.0);
	RIM = 0.25;
	RIM_TINT = 0.8;
}
