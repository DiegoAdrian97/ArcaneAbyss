shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, world_vertex_coords;
#include "res://assets/shaders/comun.gdshaderinc"
// Grass blades in a MultiMesh. Instance custom data (rgb, a>0) = terrain colour under the clump.

uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap;
uniform vec3 color_base : source_color = vec3(0.17, 0.19, 0.09);
uniform vec3 color_punta : source_color = vec3(0.50, 0.52, 0.24);
uniform float altura = 0.55;
uniform float viento = 1.0;

varying float h;
varying vec3 tint;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	h = clamp((VERTEX.y - root.y) / altura, 0.0, 1.0);
	float bend = h * h;
	vec2 dir = g_viento.xy;
	float wave = ruido(root.xz * 0.045 - dir * TIME * 0.16).r;
	float sway = sin(TIME * 2.3 + root.x * 0.9 + root.z * 0.7) * 0.25 + wave * 1.6 - 0.45;
	VERTEX.xz += dir * sway * g_viento.z * viento * bend * altura * 0.55;
	vec2 away = root.xz - g_jugador_pos.xz;
	float d = length(away);
	float push = smoothstep(1.3, 0.25, d) * step(abs(root.y - g_jugador_pos.y), 2.0);
	VERTEX.xz += away / max(d, 0.001) * push * bend * 0.55;
	VERTEX.y -= push * bend * altura * 0.5;
	// Shrink into the ground instead of popping at the draw distance.
	float fade = 1.0 - smoothstep(g_pasto_dist * 0.65, g_pasto_dist, distance(root.xz, CAMERA_POSITION_WORLD.xz));
	VERTEX = mix(root, VERTEX, fade);
	NORMAL = normalize(vec3(dir.x * sway * 0.15, 1.0, dir.y * sway * 0.15));
	tint = mix(vec3(1.0), INSTANCE_CUSTOM.rgb * 2.0, step(0.001, INSTANCE_CUSTOM.a));
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	vec3 alb = mix(color_base, color_punta, h * h * 0.6 + h * 0.4) * t.rgb * tint;
	alb = region_tint(alb, 0.4);
	float cover = max(g_nieve, g_ceniza);
	alb = mix(alb, mix(vec3(0.14, 0.13, 0.12), vec3(0.7, 0.75, 0.82), g_nieve / max(g_nieve + g_ceniza, 0.001)), cover * h * 0.75);
	alb *= 1.0 - g_humedad * 0.3;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	ALBEDO = alb;
	ROUGHNESS = 0.9;
	AO = mix(0.35, 1.0, h);
	AO_LIGHT_AFFECT = 0.7;
	BACKLIGHT = alb * 0.7;
}
