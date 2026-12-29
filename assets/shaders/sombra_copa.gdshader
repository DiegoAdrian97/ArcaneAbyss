shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://assets/shaders/comun.gdshaderinc"

// Usado solo para sombras. UV2 selecciona el perfil del atlas o la copa cenital.
uniform sampler2D atlas : filter_linear_mipmap, repeat_disable;
uniform sampler2D cenital : filter_linear_mipmap, repeat_disable;
uniform float caduca = 0.0;
varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 grid = vec2(0.25, 0.5);
	float lod = clamp(textureQueryLod(atlas, UV * grid).y, 0.0, 4.0);
	float inset = exp2(ceil(lod)) / (float(textureSize(atlas, 0).x) * grid.x);
	vec2 uv = clamp(UV, vec2(inset), vec2(1.0 - inset));
	float mask;
	if (UV2.y > 0.5) {
		mask = textureLod(cenital, UV, lod).a;
	} else {
		mask = textureLod(atlas, (uv + vec2(UV2.x, 0.0)) * grid, lod).a;
	}
	// El tronco sigue proyectando sombra en invierno.
	float wood = (1.0 - UV2.y) * step(0.55, UV.y) * step(abs(UV.x - 0.5), 0.12);
	float fall = hojas_caidas(caduca) * (1.0 - wood);
	if (fall > 0.0) {
		float cluster = ruido(world_pos.xz * 0.11 + world_pos.y * 0.07).g;
		mask *= step(fall, fract(ruido(UV * 1.7 + world_pos.y * 0.03).b * 9.0 + cluster * 3.0));
	}
	ALPHA = mask * (1.0 + lod * 0.22);
	ALPHA_SCISSOR_THRESHOLD = 0.45;
}
