shader_type spatial;
render_mode cull_disabled, specular_disabled, world_vertex_coords;
#include "res://assets/shaders/comun.gdshaderinc"
// Árbol lejano: cartel girado sobre Y con 8 vistas (atlas 4x2 de TreeImpostor). La luz repite follaje.gdshader.

uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float lado = 8.0;
uniform float base_y = 0.0;
uniform float centro_y = 3.5;
uniform float hoja = 1.0;
uniform vec3 translucidez : source_color = vec3(0.45, 0.55, 0.2);
uniform float corte = 0.45;
uniform float caduca = 0.0;

varying flat vec3 v_right;
varying flat vec3 v_view;
varying flat float v_scale;
varying flat vec2 tile_a;
varying flat vec2 tile_b;
varying flat float blend;
varying flat vec3 instance_tint;
varying vec3 w_pos;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	v_scale = length(MODEL_MATRIX[1].xyz);
	vec3 d = vec3(CAMERA_POSITION_WORLD.x - root.x, 0.0, CAMERA_POSITION_WORLD.z - root.z);
	d = d / max(length(d), 0.001);
	v_view = d;
	v_right = vec3(d.z, 0.0, -d.x);
	// Ángulo de la cámara visto desde el árbol, en sus propios ejes.
	float angle = atan(dot(d, normalize(MODEL_MATRIX[0].xyz)), dot(d, normalize(MODEL_MATRIX[2].xyz)));
	float f = mod(angle / TAU * 8.0, 8.0);
	float a = mod(floor(f), 8.0);
	float b = mod(a + 1.0, 8.0);
	tile_a = vec2(mod(a, 4.0), floor(a / 4.0));
	tile_b = vec2(mod(b, 4.0), floor(b / 4.0));
	blend = smoothstep(0.25, 0.75, fract(f));
	float y = base_y + (1.0 - UV.y) * lado;
	VERTEX = root + (v_right * (UV.x - 0.5) * lado + vec3(0.0, y, 0.0)) * v_scale;
	// Viento apenas perceptible: la copa se mece, el pie queda quieto.
	VERTEX.xz += g_viento.xy * sin(TIME * 1.1 + dot(root.xz, vec2(0.37, 0.21))) * g_viento.z * (1.0 - UV.y) * 0.08 * v_scale;
	w_pos = VERTEX;
	float semilla = fract(sin(dot(root.xz, vec2(12.9898, 78.233))) * 43758.5453);
	vec3 tint = mix(vec3(1.0), vec3(1.25, 1.02, 0.62), (semilla - 0.5) * hoja);
	tint *= mix(1.0, 0.8 + fract(semilla * 7.31) * 0.4, hoja);
	instance_tint = region_tint(tint, 0.35);
}

void fragment() {
	vec2 uv = clamp(UV, vec2(0.004), vec2(0.996));
	vec2 grad_x = dFdx(UV) * vec2(0.25, 0.5);
	vec2 grad_y = dFdy(UV) * vec2(0.25, 0.5);
	vec4 a = textureGrad(atlas, (tile_a + uv) * vec2(0.25, 0.5), grad_x, grad_y);
	vec4 b = textureGrad(atlas, (tile_b + uv) * vec2(0.25, 0.5), grad_x, grad_y);
	float alpha = mix(a.a, b.a, blend);
	// Misma compensación de cobertura que las hojas cercanas: sin ella la copa raleaba a lo lejos.
	ALPHA = alpha * (1.0 + textureQueryLod(atlas, UV * vec2(0.25, 0.5)).y * 0.22);
	ALPHA_SCISSOR_THRESHOLD = corte;
	vec3 alb = mix(a.rgb * a.a, b.rgb * b.a, blend) / max(alpha, 0.001) * instance_tint;

	// Normal redondeada alrededor del centro de la copa, igual que la malla cercana.
	float x = (UV.x - 0.5) * lado;
	float y = base_y + (1.0 - UV.y) * lado - centro_y;
	float z = sqrt(max(lado * lado * 0.16 - x * x - y * y * 0.5, 0.0));
	vec3 n = normalize(normalize(v_right * x + vec3(0.0, y, 0.0) + v_view * z) + vec3(0.0, 0.5, 0.0));

	vec4 canopy = ruido(w_pos.xz * 0.11 + w_pos.y * 0.07);
	alb *= mix(vec3(1.0), mix(vec3(0.82, 0.98, 1.08), vec3(1.28, 1.12, 0.7), smoothstep(0.3, 0.7, canopy.r)), hoja);
	float rough = 0.88;
	float suelta = fract(ruido(UV * 1.7 + w_pos.y * 0.03).b * 9.0 + canopy.g * 3.0);
	// El tronco (abajo y al centro) no se cae.
	float copa = 1.0 - step(0.55, UV.y) * step(abs(UV.x - 0.5), 0.12);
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
