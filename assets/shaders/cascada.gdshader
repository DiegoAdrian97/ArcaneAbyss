shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_schlick_ggx, shadows_disabled;
#include "res://assets/shaders/comun.gdshaderinc"
// Falling water: UV.x in metres across, UV.y in seconds of fall. COLOR.r = distance to the ribbon's edge, COLOR.g = depth of the fall 0..1.

uniform vec3 color_agua : source_color = vec3(0.17, 0.29, 0.31);
uniform vec3 color_espuma : source_color = vec3(0.74, 0.81, 0.84);
uniform float densidad = 1.0;
uniform float desfase = 0.0;

void vertex() {
	float t = TIME * 1.1;
	VERTEX += NORMAL * (texture(g_ruido, vec2(UV.x * 0.11 + desfase, UV.y * 0.35 - t * 0.5)).r - 0.5) * 0.5 * COLOR.g;
}

void fragment() {
	float t = TIME;
	float strands = ruido(vec2(UV.x * 0.21 + desfase, UV.y * 0.22 - t * 0.55)).r;
	float fine = ruido(vec2(UV.x * 0.62 + desfase * 2.0, UV.y * 0.42 - t * 0.92)).a;
	float slow = ruido(vec2(UV.x * 0.13 - desfase, UV.y * 0.1 - t * 0.24)).g;
	float body = strands * 0.5 + fine * 0.32 + slow * 0.3;
	float white = smoothstep(0.42 - COLOR.g * 0.12, 0.74, body);
	float edge = smoothstep(0.0, 0.35, COLOR.r + (fine - 0.5) * 0.3);
	float holes = smoothstep(0.24 + COLOR.g * 0.14, 0.5, body + COLOR.r * 0.12);
	ALBEDO = region_tint(mix(color_agua, color_espuma, white), 0.15);
	ROUGHNESS = mix(0.12, 0.75, white);
	SPECULAR = 0.5;
	EMISSION = color_espuma * white * 0.025;
	BACKLIGHT = vec3(0.35) * white;
	ALPHA = clamp(edge * mix(0.92, holes, smoothstep(0.0, 0.25, COLOR.g)) * densidad, 0.0, 1.0);
}
