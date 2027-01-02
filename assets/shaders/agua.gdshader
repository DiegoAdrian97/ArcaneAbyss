shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, world_vertex_coords;
#include "res://assets/shaders/comun.gdshaderinc"
// Water / swamp / ice: depth colour, refraction, shore foam, two scrolling normals. Sky fresnel comes from reflections.

uniform sampler2D pantalla : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D profundidad : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D normal_olas : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 color_somero : source_color = vec3(0.16, 0.30, 0.30);
uniform vec3 color_profundo : source_color = vec3(0.015, 0.05, 0.08);
uniform vec3 color_espuma : source_color = vec3(0.65, 0.72, 0.75);
uniform float claridad = 2.5; // metres until the bottom disappears
uniform float espuma_ancho = 0.35;
uniform float olas_escala = 0.14;
uniform float olas_fuerza = 0.5;
uniform vec2 flujo = vec2(0.015, 0.01);
uniform float refraccion = 0.03;
uniform float rugosidad = 0.06;
uniform float hielo : hint_range(0.0, 1.0) = 0.0;

// ReflejoPlano: la orilla vista desde abajo, HDR lineal. Solo vale en el agua que está a la altura del espejo.
uniform sampler2D reflejo_tex : filter_linear, repeat_disable;
uniform float reflejo_y = 0.0;
uniform float reflejo_fuerza : hint_range(0.0, 1.0) = 0.0;

// Pesos RGBA del sector: río, pantano, hielo y agua abierta.
// Los valores se comparten con los materiales individuales de MaterialLibrary.
uniform bool mezclar_biomas = false;
uniform vec3 rio_color_somero : source_color;
uniform vec3 rio_color_profundo : source_color;
uniform float rio_claridad;
uniform float rio_olas_fuerza;
uniform vec2 rio_flujo;
uniform float rio_espuma_ancho;
uniform vec3 pantano_color_somero : source_color;
uniform vec3 pantano_color_profundo : source_color;
uniform vec3 pantano_color_espuma : source_color;
uniform float pantano_claridad;
uniform float pantano_olas_fuerza;
uniform vec2 pantano_flujo;
uniform float pantano_espuma_ancho;
uniform float pantano_refraccion;
uniform float pantano_rugosidad;
uniform vec3 hielo_color_somero : source_color;
uniform vec3 hielo_color_profundo : source_color;
uniform vec3 hielo_color_espuma : source_color;
uniform float hielo_claridad;
uniform float hielo_olas_fuerza;
uniform float hielo_espuma_ancho;

varying vec3 w_pos;

void vertex() {
	w_pos = VERTEX;
}

float scene_depth(vec2 suv, mat4 inv_proj) {
	vec4 v = inv_proj * vec4(suv * 2.0 - 1.0, textureLod(profundidad, suv, 0.0).r, 1.0);
	return -v.z / v.w;
}

vec3 oleaje(vec2 uv, vec2 pos, vec2 velocidad, float t, float fuerza) {
	vec2 n1 = texture(normal_olas, uv + velocidad * t * 2.0).rg;
	vec2 n2 = texture(normal_olas, uv * 2.3 - velocidad.yx * t * 3.1 + 0.4).rg;
	return vec3((n1 + n2 - 1.0) * fuerza, ruido(pos * 0.7 + velocidad * t * 6.0).a);
}

void fragment() {
	vec4 w = COLOR / max(dot(COLOR, vec4(1.0)), 0.001);
	vec3 somero = color_somero;
	vec3 profundo = color_profundo;
	vec3 espuma = color_espuma;
	float alcance = claridad;
	float ancho = espuma_ancho;
	float rough = rugosidad;
	float refract_scale = refraccion;
	float ice_weight = hielo;
	if (mezclar_biomas) {
		somero = w.r * rio_color_somero + w.g * pantano_color_somero + w.b * hielo_color_somero + w.a * color_somero;
		profundo = w.r * rio_color_profundo + w.g * pantano_color_profundo + w.b * hielo_color_profundo + w.a * color_profundo;
		espuma = (w.r + w.a) * color_espuma + w.g * pantano_color_espuma + w.b * hielo_color_espuma;
		alcance = dot(w, vec4(rio_claridad, pantano_claridad, hielo_claridad, claridad));
		ancho = dot(w, vec4(rio_espuma_ancho, pantano_espuma_ancho, hielo_espuma_ancho, espuma_ancho));
		rough = mix(rugosidad, pantano_rugosidad, w.g);
		refract_scale = mix(refraccion, pantano_refraccion, w.g);
		ice_weight = w.b;
	}
	// Cámara ortográfica del Map Baker (CAMERA_HEIGHT). La profundidad
	// distingue la costa sin leer el reflejo ni la pantalla del jugador.
	if (PROJECTION_MATRIX[3][3] > 0.5 && abs(CAMERA_POSITION_WORLD.y - 3000.0) < 0.5) {
		float depth_m = max(scene_depth(SCREEN_UV, INV_PROJECTION_MATRIX) + VERTEX.z, 0.0);
		float deep = 1.0 - exp(-depth_m / max(alcance, 0.01));
		vec3 water = mix(somero, profundo, deep * 0.85);
		vec3 ice = mix(somero, espuma, 0.28);
		ALBEDO = mix(water, ice, ice_weight);
		NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
		EMISSION = vec3(0.0);
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
		ALPHA = smoothstep(0.0, 0.12, depth_m);
	} else {
		float t = TIME;
		vec2 uv = w_pos.xz * olas_escala;
		// Mezclar las muestras, no velocidades multiplicadas por TIME. Así la
		// transición no se estira con el tiempo ni mueve el hielo.
		vec3 wave = vec3(0.0);
		if (!mezclar_biomas) {
			wave = oleaje(uv, w_pos.xz, flujo, t * (1.0 - ice_weight), olas_fuerza);
		} else {
			if (w.r > 0.0) wave += w.r * oleaje(uv, w_pos.xz, rio_flujo, t, rio_olas_fuerza);
			if (w.g > 0.0) wave += w.g * oleaje(uv, w_pos.xz, pantano_flujo, t, pantano_olas_fuerza);
			if (w.b > 0.0) wave += w.b * oleaje(uv, w_pos.xz, flujo, 0.0, hielo_olas_fuerza);
			if (w.a > 0.0) wave += w.a * oleaje(uv, w_pos.xz, flujo, t, olas_fuerza);
		}
		vec2 n = wave.xy;
		if (g_humedad > 0.3 && ice_weight < 1.0) {
			n += (texture(normal_olas, w_pos.xz * 0.9 + vec2(TIME * 0.9, -TIME * 1.1)).rg - 0.5) * (g_humedad - 0.3) * 0.7 * (1.0 - ice_weight);
		}
		float surface_z = -VERTEX.z;
		float wd = max(scene_depth(SCREEN_UV, INV_PROJECTION_MATRIX) - surface_z, 0.0);
		vec2 ruv = SCREEN_UV + n * refract_scale * clamp(wd, 0.0, 1.0);
		float rd = scene_depth(ruv, INV_PROJECTION_MATRIX) - surface_z;
		if (rd < 0.0) {
			ruv = SCREEN_UV;
			rd = wd;
		}
		float absorb = 1.0 - exp(-max(rd, 0.0) / alcance);
		vec3 under = textureLod(pantalla, ruv, ice_weight * 3.0).rgb;
		vec3 body = region_tint(mix(somero, profundo, absorb), 0.25);
		float foam_n = wave.z;
		float shore = wd / max(ancho, 0.001);
		float wash = 0.86 + 0.14 * mix(sin(t * 1.8 + foam_n * 5.0), sin(foam_n * 5.0), ice_weight);
		float foam = (1.0 - smoothstep(0.0, wash, shore))
			* smoothstep(0.35, 0.65, foam_n + (1.0 - smoothstep(0.0, 0.35, shore)) * 0.5);
		if (ice_weight > 0.0) {
			float cracks = 1.0 - smoothstep(0.0, 0.035, abs(ruido(w_pos.xz * 0.17).r - ruido(w_pos.xz * 0.11 + 0.5).g));
			foam = max(foam, cracks * 0.6 * ice_weight);
			body = mix(body, somero * 1.6, smoothstep(0.4, 0.7, ruido(w_pos.xz * 0.06).b) * 0.6 * ice_weight);
		}
		NORMAL = normalize((VIEW_MATRIX * vec4(n.x, 1.0, n.y, 0.0)).xyz) * (FRONT_FACING ? 1.0 : -1.0);
		float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
		float see = (1.0 - absorb) * (1.0 - fres) * (1.0 - foam);
		ALBEDO = mix(body * (1.0 - see), espuma, foam);
		EMISSION = under * mix(vec3(1.0), somero * 2.5, clamp(absorb * 1.5, 0.0, 1.0)) * see;
		ROUGHNESS = mix(mix(rough, 0.18, ice_weight), 0.7, foam);
		SPECULAR = 0.55;
		float espejo = reflejo_fuerza * (1.0 - smoothstep(0.3, 0.9, abs(w_pos.y - reflejo_y))) * (FRONT_FACING ? 1.0 : 0.0) * (1.0 - foam);
		if (espejo > 0.0) {
			vec2 muv = clamp(vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + n * mix(0.07, 0.02, ice_weight), vec2(0.002), vec2(0.998));
			float brillo = mix(0.03, 1.0, pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0));
			EMISSION += textureLod(reflejo_tex, muv, 0.0).rgb * brillo * espejo * mix(1.0, 0.7, ice_weight);
			SPECULAR *= 1.0 - espejo * 0.85; // el cielo ya viene en el espejo
		}
		ALPHA = smoothstep(0.0, 0.06, wd);
	}
}
