shader_type spatial;
render_mode cull_disabled, specular_disabled, world_vertex_coords;
#include "res://assets/shaders/comun.gdshaderinc"
// Ocho perfiles y una copa cenital en coordenadas del árbol. Una sola tarjeta opaca con recorte.

uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D cenital : source_color, filter_linear_mipmap, repeat_disable;
uniform bool con_copa = false;
uniform float lado = 8.0;
uniform float base_y = 0.0;
uniform float centro_y = 3.5;
uniform float hoja = 1.0;
uniform vec3 translucidez : source_color = vec3(0.45, 0.55, 0.2);
uniform float corte = 0.45;
uniform float caduca = 0.0;

varying flat vec3 v_right;
varying flat vec3 v_view;
varying flat vec3 v_up;
varying flat float overhead;
varying vec2 uv_top;
varying flat vec2 tile_a;
varying flat vec2 tile_b;
varying flat float blend;
varying flat vec3 instance_tint;
varying vec3 w_pos;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float v_scale = max(length(MODEL_MATRIX[1].xyz), 0.00001);
	vec3 local_x = normalize(MODEL_MATRIX[0].xyz);
	vec3 local_z = normalize(MODEL_MATRIX[2].xyz);
	vec3 eye = CAMERA_POSITION_WORLD - root - vec3(0.0, centro_y * v_scale, 0.0);
	float ground = length(eye.xz);
	vec3 d = ground > 0.001 ? vec3(eye.x, 0.0, eye.z) / ground : local_z;
	float elevation = clamp(eye.y / max(length(eye), 0.001), 0.0, 1.0);
	overhead = con_copa ? smoothstep(0.38, 0.85, elevation) : 0.0;
	// Al sobrevolar el tronco la tarjeta queda horizontal, incluso si falla la captura.
	float tilt = smoothstep(0.18, 0.94, elevation) * 1.57079633;
	v_right = vec3(d.z, 0.0, -d.x);
	v_up = vec3(0.0, cos(tilt), 0.0) - d * sin(tilt);
	v_view = cross(v_right, v_up);
	vec3 flat_offset = v_right * (UV.x - 0.5) + d * (UV.y - 0.5);
	uv_top = vec2(0.5) + vec2(dot(flat_offset, local_x), dot(flat_offset, local_z));
	float angle = atan(dot(d, local_x), dot(d, local_z));
	float f = mod(angle / TAU * 8.0, 8.0);
	float a = mod(floor(f), 8.0);
	float b = mod(a + 1.0, 8.0);
	tile_a = vec2(mod(a, 4.0), floor(a / 4.0));
	tile_b = vec2(mod(b, 4.0), floor(b / 4.0));
	blend = smoothstep(0.25, 0.75, fract(f));
	float center = mix(base_y + lado * 0.5, centro_y, overhead);
	VERTEX = root + (vec3(0.0, center, 0.0) + (v_right * (UV.x - 0.5) + v_up * (0.5 - UV.y)) * lado) * v_scale;
	// Viento apenas perceptible: la copa se mece, el pie queda quieto.
	VERTEX.xz += g_viento.xy * sin(TIME * 1.1 + dot(root.xz, vec2(0.37, 0.21))) * g_viento.z * mix(1.0 - UV.y, 0.7, overhead) * 0.08 * v_scale;
	w_pos = VERTEX;
	float semilla = fract(sin(dot(root.xz, vec2(12.9898, 78.233))) * 43758.5453);
	vec3 tint = mix(vec3(1.0), vec3(1.25, 1.02, 0.62), (semilla - 0.5) * hoja);
	tint *= mix(1.0, 0.8 + fract(semilla * 7.31) * 0.4, hoja);
	instance_tint = region_tint(tint, 0.35);
}

void fragment() {
	// Limitar la huella del mip al interior del perfil. Evita filtrar colores de la celda contigua.
	vec2 grid = vec2(0.25, 0.5);
	float lod = clamp(textureQueryLod(atlas, UV * grid).y, 0.0, 4.0);
	float inset = exp2(ceil(lod)) / (float(textureSize(atlas, 0).x) * grid.x);
	vec2 uv = clamp(UV, vec2(inset), vec2(1.0 - inset));
	vec4 paint = vec4(0.0);
	if (overhead < 1.0) {
		vec4 a = textureLod(atlas, (tile_a + uv) * grid, lod);
		vec4 b = textureLod(atlas, (tile_b + uv) * grid, lod);
		paint = mix(vec4(a.rgb * a.a, a.a), vec4(b.rgb * b.a, b.a), blend);
	}
	if (overhead > 0.0) {
		vec4 top = textureLod(cenital, uv_top, lod);
		paint = mix(paint, vec4(top.rgb * top.a, top.a), overhead);
	}
	ALPHA = paint.a * (1.0 + lod * 0.22);
	ALPHA_SCISSOR_THRESHOLD = corte;
	vec3 alb = paint.rgb / max(paint.a, 0.001) * instance_tint;

	// Normal redondeada alrededor del centro de la copa, igual que la malla cercana.
	float x = (UV.x - 0.5) * lado;
	float y = (0.5 - UV.y) * lado + (base_y + lado * 0.5 - centro_y) * (1.0 - overhead);
	float z = sqrt(max(lado * lado * 0.16 - x * x - y * y * 0.5, 0.0));
	vec3 n = normalize(normalize(v_right * x + v_up * y + v_view * z) + vec3(0.0, 0.5, 0.0));

	vec4 canopy = ruido(w_pos.xz * 0.11 + w_pos.y * 0.07);
	alb *= mix(vec3(1.0), mix(vec3(0.82, 0.98, 1.08), vec3(1.28, 1.12, 0.7), smoothstep(0.3, 0.7, canopy.r)), hoja);
	float tips = smoothstep(0.45, 0.8, canopy.a) * hoja;
	alb *= mix(vec3(1.0), vec3(1.22, 1.12, 0.79), tips);
	float rough = 0.9 - tips * 0.13;
	float suelta = fract(ruido(mix(UV, uv_top, overhead) * 1.7 + w_pos.y * 0.03).b * 9.0 + canopy.g * 3.0);
	// El tronco (abajo y al centro) no se cae.
	float copa = 1.0 - (1.0 - overhead) * step(0.55, UV.y) * step(abs(UV.x - 0.5), 0.12);
	ALPHA *= step(hojas_caidas(caduca) * copa, suelta);
	alb = hoja_estacion(alb, caduca * hoja * copa, canopy.a);
	float cover;
	accumulate(w_pos, n.y * 0.9, 1.0, 0.85, alb, rough, cover);
	alb *= 1.0 - g_humedad * 0.25;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = alb;
	ROUGHNESS = mix(rough, 0.5, g_humedad);
	BACKLIGHT = translucidez * (1.0 - cover) * 0.85 * hoja;
}

void light() {
	float wrap = clamp((dot(NORMAL, LIGHT) + 0.6) / 1.6, 0.0, 1.0);
	float back = clamp(dot(VIEW, -LIGHT), 0.0, 1.0);
	back = back * back * back;
	float shade = LIGHT_IS_DIRECTIONAL ? mix(0.22, 1.0, ATTENUATION) : ATTENUATION;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * (wrap * shade + BACKLIGHT * (0.25 + back * 2.5) * (LIGHT_IS_DIRECTIONAL ? mix(0.4, 1.0, ATTENUATION) : ATTENUATION));
}
