shader_type spatial;
render_mode cull_back, specular_schlick_ggx;
#include "res://assets/shaders/comun.gdshaderinc"
// Arcane crystal / glowing glass: faceted, fake parallax interior, fresnel rim.

uniform vec3 color : source_color = vec3(1.0, 0.184, 0.702);
uniform vec3 cuerpo : source_color = vec3(0.07, 0.04, 0.09);
uniform bool ventana = false;
uniform float energia = 3.5;
uniform float interior_escala = 0.55;
uniform float pulso = 0.25;
uniform float facetas : hint_range(0.0, 1.0) = 1.0;
uniform float rugosidad = 0.07;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

varying vec3 o_pos;
varying vec3 o_cam;
varying float fase;

void vertex() {
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	o_pos = VERTEX * sc;
	o_cam = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz * sc;
	fase = dot(MODEL_MATRIX[3].xyz, vec3(1.3, 0.7, 2.1));
}

void fragment() {
	vec3 flat_n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	if (dot(flat_n, VIEW) < 0.0) flat_n = -flat_n;
	NORMAL = normalize(mix(NORMAL, flat_n, facetas));
	vec3 ray = normalize(o_pos - o_cam);
	float inner = 0.0;
	float light_scale = 1.0;
	vec3 glass_tint = vec3(1.0);
	if (ventana) {
		// Cada casa prende a una hora ligeramente distinta.
		float offset = sin(fase) * 0.5;
		// Apagado de 7 a 18.
		float night = 1.0 - smoothstep(6.0, 6.5, g_tiempo_dia + offset)
			+ smoothstep(18.5, 19.5, g_tiempo_dia + offset);
		light_scale = mix(0.015, 0.92 + 0.18 * cos(fase), night);
		// Vidrio emplomado en rombos y una cortina detrás del plano del vidrio.
		float across = o_pos.x + o_pos.z;
		vec2 diamond = (across + vec2(o_pos.y, -o_pos.y) * 0.68) * 3.4;
		vec2 seam = abs(fract(diamond + 0.5) - 0.5);
		vec2 px = max(fwidth(diamond), vec2(0.001));
		vec2 lead = (1.0 - smoothstep(vec2(0.012), vec2(0.025) + px, seam))
			* (1.0 - smoothstep(vec2(0.05), vec2(0.28), px));
		vec3 inside = o_pos + ray * 0.36;
		vec4 drape = ruido(vec2((inside.x + inside.z) * 0.68, inside.y * 0.09));
		inner = 0.15 + 0.54 * smoothstep(0.21, 0.78, drape.r);
		light_scale *= 1.0 - 0.88 * max(lead.x, lead.y);
		glass_tint = mix(vec3(1.0, 0.73, 0.56), vec3(1.0, 1.04, 1.24), 0.5 + 0.5 * sin(fase + 2.1));
	} else {
		for (int i = 1; i <= 3; i++) {
			vec3 p = (o_pos + ray * 0.22 * float(i)) * interior_escala;
			float a = ruido(p.xy + vec2(p.z * 0.6, TIME * 0.015 * float(i))).r;
			float b = ruido(p.zy * 1.3 - vec2(TIME * 0.011, p.x * 0.5)).g;
			inner += smoothstep(0.50, 0.85, a * 0.6 + b * 0.55) / float(i);
		}
	}
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	float beat = 1.0 + sin(TIME * 1.7 + fase) * pulso;
	// Facet-dependent value so each face reads separately.
	float face = fract(dot(floor(flat_n * 3.0 + 0.5), vec3(0.37, 0.61, 0.23))) ;
	if (ventana) face = 0.42;
	ALBEDO = cuerpo + color * 0.08;
	// Proyección local por cara para no depender de tangentes ni UV del cristal procedural.
	vec3 axis = abs(cross(dFdx(o_pos), dFdy(o_pos)));
	vec2 uv = (axis.x > max(axis.y, axis.z) ? o_pos.zy : (axis.y > axis.z ? o_pos.xz : o_pos.xy)) * 0.72;
	vec2 dx = dFdx(uv), dy = dFdy(uv);
	vec3 px = dFdx(VERTEX), py = dFdy(VERTEX);
	float close_up = 1.0 - smoothstep(8.0, 22.0, -VERTEX.z);
	ROUGHNESS = rugosidad;
	if (close_up > 0.0 && !IN_SHADOW_PASS) {
		vec3 orm = textureGrad(orm_tex, uv, dx, dy).rgb;
		vec2 nm = textureGrad(normal_tex, uv, dx, dy).rg;
		float detail = close_up * (ventana ? 0.25 : 1.0);
		NORMAL = relieve_normal(NORMAL, ejes_uv(px, py, dx, dy, NORMAL), nm, 0.18 * detail);
		ROUGHNESS = clamp(rugosidad + (orm.g - 0.35) * 0.13 * detail, 0.04, 1.0);
		AO = mix(1.0, orm.r, detail * 0.35);
	}
	SPECULAR = 0.8;
	// Núcleo saturado y borde Fresnel; el blanco queda para el brillo especular.
	float core = ventana ? 0.0 : pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = glass_tint * light_scale * color * (0.05 + face * 0.18 + inner * 0.45 + core * 0.35 + fres * 0.6) * energia * beat;
}
