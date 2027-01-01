shader_type spatial;
render_mode cull_disabled, world_vertex_coords; // sin reflejo de ambiente: SPECULAR = 0; el brillo sale de light()
#include "res://assets/shaders/comun.gdshaderinc"
// RG normal de las nervaduras, B rugosidad, A grosor (tools/arte/texturas/relieve.py).
uniform sampler2D relieve_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool con_relieve = false;
// Leaf cards: alpha scissor, translucency, wind by COLOR.a, rounded normals, per-instance hue.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tinte : source_color = vec3(1.0);
uniform vec3 translucidez : source_color = vec3(0.45, 0.55, 0.2);
uniform float centro_y = 3.5;
uniform float esfericidad : hint_range(0.0, 1.0) = 0.85;
uniform float viento = 1.0;
uniform float corte = 0.45;
uniform float variacion = 1.0;
uniform float caduca = 1.0; // 0 en lo que no cambia con la estación
uniform float fin = 0.0; // matas: distancia a la que ya no quedan (0 = nunca)

varying vec3 w_pos;
varying float up_leaf;
varying flat vec3 instance_tint;
varying float interior;
varying float brillo_cera;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float semilla = fract(sin(dot(root.xz, vec2(12.9898, 78.233))) * 43758.5453);
	// Centro y radio en metros del modelo, iguales a los del atlas lejano.
	float model_scale = max(length(MODEL_MATRIX[1].xyz), 0.0001);
	vec3 from_center = (VERTEX - root) / model_scale - vec3(0.0, centro_y, 0.0);
	interior = smoothstep(0.0, 2.2, length(from_center));
	NORMAL = normalize(mix(NORMAL, normalize(from_center + vec3(0.0, 0.6, 0.0)), esfericidad));
	float wind_detail = 1.0 - smoothstep(38.0, 95.0, distance(root, CAMERA_POSITION_WORLD));
	if (wind_detail > 0.0) {
	float w = COLOR.a * viento * g_viento.z * wind_detail;
	float phase = dot(root.xz, vec2(0.37, 0.21));
	float gust = frente_viento(root.xz, TIME - 0.26);
	float sway = sin(TIME * 1.4 + phase + VERTEX.y * 0.35) * 0.5 + 0.5;
	vec3 dir = vec3(g_viento.x, 0.0, g_viento.y);
	VERTEX += dir * (sway * 0.6 + gust * g_viento.w) * w * 0.22;
	VERTEX += vec3(1.0, 0.6, 1.0) * sin(TIME * 5.5 + dot(VERTEX, vec3(3.1, 2.3, 4.7))) * (0.012 + 0.023 * gust) * w;
	}
	// El Map Baker ya seleccionó una sola malla por celda.
	bool mapa_aereo = PROJECTION_MATRIX[3][3] > 0.5 && abs(CAMERA_POSITION_WORLD.y - 3000.0) < 0.5;
	if (fin > 0.0 && !mapa_aereo) {
		VERTEX = mix(root, VERTEX, 1.0 - smoothstep(fin * 0.78, fin, distance(root, CAMERA_POSITION_WORLD)));
	}
	w_pos = VERTEX;
	up_leaf = NORMAL.y * 0.9;
	// Constante por planta, incluso en tarjetas de hojas que llenan la pantalla.
	instance_tint = tinte * mix(vec3(1.0), vec3(1.25, 1.02, 0.62), (semilla - 0.5) * variacion);
	instance_tint *= 0.8 + fract(semilla * 7.31) * 0.4 * variacion;
	instance_tint = region_tint(instance_tint, 0.35);
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	// Keep alpha coverage in the distance so canopies do not thin out.
	ALPHA = t.a * (1.0 + clamp(textureQueryLod(albedo_tex, UV).y, 0.0, 4.0) * 0.22);
	ALPHA_SCISSOR_THRESHOLD = corte;
	vec3 alb = t.rgb * instance_tint;
	// Painterly clumps: warm/cool drift across one canopy.
	vec4 canopy = ruido(w_pos.xz * 0.11 + w_pos.y * 0.07);
	float patch_n = canopy.r;
	alb *= mix(vec3(0.82, 0.98, 1.08), vec3(1.28, 1.12, 0.7), smoothstep(0.3, 0.7, patch_n));
	alb *= mix(0.8, 1.35, interior);
	float tips = smoothstep(0.4, 1.0, interior) * smoothstep(0.45, 0.8, canopy.a);
	alb *= mix(vec3(1.0), vec3(1.22, 1.12, 0.79), tips);
	float rough = 0.9 - tips * 0.13;
	// Las hojas se caen en manchones fijos de la copa.
	float suelta = fract(ruido(UV * 1.7 + w_pos.y * 0.03).b * 9.0 + canopy.g * 3.0);
	ALPHA *= step(hojas_caidas(caduca), suelta);
	alb = hoja_estacion(alb, caduca, canopy.a);
	float cover;
	accumulate(w_pos, up_leaf, 1.0, 0.85, alb, rough, cover);
	alb *= 1.0 - g_humedad * 0.25;
	// Double sided geometry must keep the rounded normal on back faces.
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	// De cerca: nervaduras, brillo ceroso y luz según el grosor. Desde 25 m, como siempre.
	brillo_cera = 0.0;
	float grosor_luz = 1.0;
	vec2 d1 = dFdx(UV), d2 = dFdy(UV);
	float cerca = con_relieve ? 1.0 - smoothstep(16.0, 25.0, length(VERTEX)) : 0.0;
	if (cerca > 0.0) {
		vec4 r = textureGrad(relieve_tex, UV, d1, d2);
		NORMAL = relieve_normal(NORMAL, ejes_uv(dFdx(VERTEX), dFdy(VERTEX), d1, d2, NORMAL), r.rg, 0.8 * cerca);
		rough = mix(rough, r.b, cerca);
		grosor_luz = mix(1.0, mix(1.4, 0.55, r.a), cerca);
		brillo_cera = cerca * (1.0 - cover);
	}
	ALBEDO = alb;
	ROUGHNESS = mix(rough, 0.5, g_humedad);
	SPECULAR = 0.0;
	BACKLIGHT = translucidez * grosor_luz * (1.0 - cover) * (0.64 + 0.36 * interior + 0.22 * tips);
	// Fake sky fill so the shaded side of a canopy keeps its leaf shapes.
	AO = 1.0;
}

void light() {
	float wrap = clamp((dot(NORMAL, LIGHT) + 0.6) / 1.6, 0.0, 1.0);
	// Thin leaves glow when the sun is behind them; shadowed cards still pass a little.
	float back = clamp(dot(VIEW, -LIGHT), 0.0, 1.0);
	back = back * back * back;
	float shade = LIGHT_IS_DIRECTIONAL ? mix(0.22, 1.0, ATTENUATION) : ATTENUATION;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * (wrap * shade + BACKLIGHT * (0.25 + back * 2.5) * (LIGHT_IS_DIRECTIONAL ? mix(0.4, 1.0, ATTENUATION) : ATTENUATION));
	if (brillo_cera > 0.0) {
		vec3 h = normalize(LIGHT + VIEW);
		float e = mix(4.0, 60.0, 1.0 - ROUGHNESS);
		float fres = 0.04 + 0.96 * pow(1.0 - clamp(dot(VIEW, h), 0.0, 1.0), 5.0);
		SPECULAR_LIGHT += LIGHT_COLOR / PI * pow(clamp(dot(NORMAL, h), 0.0, 1.0), e) * (e + 8.0) / 8.0 * fres
			* clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * brillo_cera;
	}
}
