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

varying vec3 w_pos;

void vertex() {
	w_pos = VERTEX;
}

float scene_depth(vec2 suv, mat4 inv_proj) {
	vec4 v = inv_proj * vec4(suv * 2.0 - 1.0, textureLod(profundidad, suv, 0.0).r, 1.0);
	return -v.z / v.w;
}

void fragment() {
	// Cámara ortográfica del Map Baker (CAMERA_HEIGHT). La profundidad
	// distingue la costa sin leer el reflejo ni la pantalla del jugador.
	if (PROJECTION_MATRIX[3][3] > 0.5 && abs(CAMERA_POSITION_WORLD.y - 3000.0) < 0.5) {
		float depth_m = max(scene_depth(SCREEN_UV, INV_PROJECTION_MATRIX) + VERTEX.z, 0.0);
		float deep = 1.0 - exp(-depth_m / max(claridad, 0.01));
		vec3 water = mix(color_somero, color_profundo, deep * 0.85);
		vec3 ice = mix(color_somero, color_espuma, 0.28);
		ALBEDO = mix(water, ice, hielo);
		NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
		EMISSION = vec3(0.0);
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
		ALPHA = smoothstep(0.0, 0.12, depth_m);
	} else {
		float t = TIME * (1.0 - hielo);
		vec2 uv = w_pos.xz * olas_escala;
		vec2 n1 = texture(normal_olas, uv + flujo * t * 2.0).rg;
		vec2 n2 = texture(normal_olas, uv * 2.3 - flujo.yx * t * 3.1 + 0.4).rg;
		vec2 n = (n1 + n2 - 1.0) * olas_fuerza;
		if (g_humedad > 0.3 && hielo < 0.5) {
			n += (texture(normal_olas, w_pos.xz * 0.9 + vec2(TIME * 0.9, -TIME * 1.1)).rg - 0.5) * (g_humedad - 0.3) * 0.7;
		}
		float surface_z = -VERTEX.z;
		float wd = max(scene_depth(SCREEN_UV, INV_PROJECTION_MATRIX) - surface_z, 0.0);
		vec2 ruv = SCREEN_UV + n * refraccion * clamp(wd, 0.0, 1.0);
		float rd = scene_depth(ruv, INV_PROJECTION_MATRIX) - surface_z;
		if (rd < 0.0) {
			ruv = SCREEN_UV;
			rd = wd;
		}
		float absorb = 1.0 - exp(-max(rd, 0.0) / claridad);
		vec3 under = textureLod(pantalla, ruv, hielo * 3.0).rgb;
		vec3 body = region_tint(mix(color_somero, color_profundo, absorb), 0.25);
		float foam_n = ruido(w_pos.xz * 0.7 + flujo * t * 6.0).a;
		float shore = wd / max(espuma_ancho, 0.001);
		float wash = 0.86 + 0.14 * sin(t * 1.8 + foam_n * 5.0);
		float foam = (1.0 - smoothstep(0.0, wash, shore))
			* smoothstep(0.35, 0.65, foam_n + (1.0 - smoothstep(0.0, 0.35, shore)) * 0.5);
		if (hielo > 0.0) {
			float cracks = 1.0 - smoothstep(0.0, 0.035, abs(ruido(w_pos.xz * 0.17).r - ruido(w_pos.xz * 0.11 + 0.5).g));
			foam = max(foam, cracks * 0.6);
			body = mix(body, color_somero * 1.6, smoothstep(0.4, 0.7, ruido(w_pos.xz * 0.06).b) * 0.6);
		}
		NORMAL = normalize((VIEW_MATRIX * vec4(n.x, 1.0, n.y, 0.0)).xyz) * (FRONT_FACING ? 1.0 : -1.0);
		float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
		float see = (1.0 - absorb) * (1.0 - fres) * (1.0 - foam);
		ALBEDO = mix(body * (1.0 - see), color_espuma, foam);
		EMISSION = under * mix(vec3(1.0), color_somero * 2.5, clamp(absorb * 1.5, 0.0, 1.0)) * see;
		ROUGHNESS = mix(mix(rugosidad, 0.18, hielo), 0.7, foam);
		SPECULAR = 0.55;
		float espejo = reflejo_fuerza * (1.0 - smoothstep(0.3, 0.9, abs(w_pos.y - reflejo_y))) * (FRONT_FACING ? 1.0 : 0.0) * (1.0 - foam);
		if (espejo > 0.0) {
			vec2 muv = clamp(vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + n * mix(0.07, 0.02, hielo), vec2(0.002), vec2(0.998));
			float brillo = mix(0.03, 1.0, pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0));
			EMISSION += textureLod(reflejo_tex, muv, 0.0).rgb * brillo * espejo * mix(1.0, 0.7, hielo);
			SPECULAR *= 1.0 - espejo * 0.85; // el cielo ya viene en el espejo
		}
		ALPHA = smoothstep(0.0, 0.06, wd);
	}
}
