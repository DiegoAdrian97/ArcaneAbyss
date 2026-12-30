shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, world_vertex_coords;
#include "res://assets/shaders/comun.gdshaderinc"
// Grass blades in a MultiMesh. Instance custom data (rgb, a>0) = terrain colour under the clump.

uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap;
uniform vec3 color_base : source_color = vec3(0.17, 0.19, 0.09);
uniform vec3 color_punta : source_color = vec3(0.50, 0.52, 0.24);
uniform sampler2D detalle_tex : filter_linear_mipmap, repeat_disable;
uniform float altura = 0.55;
uniform float viento = 1.0;
uniform sampler2D rastro : hint_default_black, filter_linear, repeat_enable; // pisadas (Huellas), 32 m que se repiten

varying float h;
varying vec3 tint;
varying flat vec2 flor_uv;
global uniform vec4 g_onda_impacto;
// xyz = origen mundial, w = radio. La edad avanza con el juego incluso si se recicla la celda.
global uniform vec4 g_quema_0;
global uniform vec4 g_quema_1;
global uniform vec4 g_quema_2;
global uniform vec4 g_quema_3;
global uniform vec4 g_quema_edades;

varying vec2 burn;

// Carbón y rescoldo por mata. El borde irregular depende del lugar, no de la cámara.
vec2 scorch(vec3 root, vec4 patch_data, float age, float variation) {
	if (age <= 0.0) return vec2(0.0);
	vec3 d = root - patch_data.xyz;
	float r = patch_data.w;
	float d2 = dot(d.xz,d.xz);
	if (d2 >= r*r || abs(d.y) > 0.6 + r*0.46) return vec2(0.0);
	float radial = sqrt(d2) / max(0.01,r);
	float edge = 1.0-smoothstep(0.60+variation*0.22,1.0,radial);
	float since = age - radial*0.52 - variation*0.06;
	float charred = smoothstep(0.0,0.19,since) * (1.0-smoothstep(4.4+variation,8.0,age));
	float ember = (1.0-smoothstep(0.12,1.6+variation,since)) * (0.68 + 0.32*sin(15.0*since+variation*11.0));
	return vec2(charred,ember*charred)*edge;
}

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	h = clamp((VERTEX.y - root.y) / altura, 0.0, 1.0);
	float bend = h * h;
	flor_uv = root.xz;
	vec2 dir = g_viento.xy;
	float wave = frente_viento(root.xz, TIME);
	float sway = sin(TIME * 2.3 + root.x * 0.9 + root.z * 0.7) * 0.21 + wave * (0.58 + 0.32 * g_viento.w) - 0.09;
	VERTEX.xz += dir * sway * g_viento.z * viento * bend * altura * 0.55;
	vec2 away = root.xz - g_jugador_pos.xz;
	float d = length(away);
	float push = (1.0 - smoothstep(0.25, 1.3, d)) * step(abs(root.y - g_jugador_pos.y), 2.0);
	VERTEX.xz += away / max(d, 0.001) * push * bend * 0.55;
	VERTEX.y -= push * bend * altura * 0.5;
	// Pasto pisado: queda acostado un rato donde pasó alguien.
	float pisado = textureLod(rastro, root.xz / 32.0, 0.0).r * (1.0 - smoothstep(12.0, 15.0, d));
	VERTEX.y -= pisado * bend * altura * 0.65;
	VERTEX.xz += dir * pisado * bend * altura * 0.3;
	burn = vec2(0.0);
	if (any(greaterThan(g_quema_edades,vec4(0.0)))) {
		float seed = fract(dot(root.xz, vec2(34.17,16.39)));
		burn = max(scorch(root,g_quema_0,g_quema_edades.x,seed),scorch(root,g_quema_1,g_quema_edades.y,seed));
		burn = max(burn,scorch(root,g_quema_2,g_quema_edades.z,seed));
		burn = max(burn,scorch(root,g_quema_3,g_quema_edades.w,seed));
		VERTEX.y = mix(VERTEX.y,root.y,burn.x*(0.32+0.36*seed));
		VERTEX.xz += dir*burn.x*bend*altura*(seed-.5)*.38;
	}
	if (g_onda_impacto.w > 0.0) {
		vec3 offset = root - g_onda_impacto.xyz;
		float dist = length(offset.xz);
		float impulse = (1.0 - smoothstep(0.0, 1.15, abs(dist - g_onda_impacto.w)))
			* (1.0 - smoothstep(1.0, 2.8, abs(offset.y))) * bend;
		VERTEX.xz += offset.xz / max(dist, 0.01) * impulse * altura * .85;
		VERTEX.y -= impulse * altura * .48;
	}
	// Shrink into the ground instead of popping at the draw distance.
	float fade = 1.0 - smoothstep(g_pasto_dist * 0.65, max(0.01, g_pasto_dist), distance(root, CAMERA_POSITION_WORLD));
	VERTEX = mix(root, VERTEX, fade);
	NORMAL = normalize(vec3(dir.x * sway * 0.15 * g_viento.z, 1.0, dir.y * sway * 0.15 * g_viento.z));
	tint = mix(vec3(1.0), INSTANCE_CUSTOM.rgb * 2.0, step(0.001, INSTANCE_CUSTOM.a));
	float meadow = ruido(root.xz * 0.064).g;
	tint *= mix(vec3(0.72, 0.85, 0.98), vec3(1.34, 1.12, 0.70), smoothstep(0.2, 0.8, meadow));
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	vec3 alb = mix(color_base, color_punta, h * h * 0.6 + h * 0.4) * t.rgb * tint;
	alb = region_tint(alb, 0.4);
	vec4 e = estacion();
	float luz = dot(alb, vec3(0.2126, 0.7152, 0.0722));
	alb = mix(alb, alb * vec3(0.95, 1.2, 0.85), e.x);
	alb = mix(alb, vec3(2.0, 1.25, 0.45) * luz, e.z * 0.85);
	alb = mix(alb, vec3(1.3, 1.15, 0.9) * luz, e.w * 0.8);
	// Florcitas en las puntas durante la primavera.
	float flor = e.x * step(0.82, h) * step(0.66, ruido(flor_uv * 0.9).a);
	alb = mix(alb, vec3(0.85, 0.7, 0.75), flor);
	float cover = max(g_nieve, g_ceniza);
	alb = mix(alb, mix(vec3(0.14, 0.13, 0.12), vec3(0.7, 0.75, 0.82), g_nieve / max(g_nieve + g_ceniza, 0.001)), cover * h * 0.75);
	alb *= 1.0 - g_humedad * 0.3;
	vec3 ash = mix(vec3(0.009,0.006,0.004), vec3(0.088,0.069,0.058),h*h*h);
	alb = mix(alb,ash*(0.43+0.57*t.rgb),burn.x);
	EMISSION = vec3(2.25,0.34,0.035)*burn.y*smoothstep(0.24,0.94,h)*(1.0-0.65*g_humedad);
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	ALBEDO = alb;
	// Evitar otra lectura por fragmento lejano y atenuar el relieve de la hoja bajo la nieve.
	float near_blade = (1.0 - smoothstep(3.0, 11.0, -VERTEX.z)) * (1.0 - cover);
	vec2 dx = dFdx(UV), dy = dFdy(UV);
	vec3 px = dFdx(VERTEX), py = dFdy(VERTEX);
	float rough = 0.9;
	if (near_blade > 0.0 && !IN_SHADOW_PASS) {
		vec3 blade = textureGrad(detalle_tex, UV, dx, dy).rgb;
		NORMAL = relieve_normal(NORMAL, ejes_uv(px, py, dx, dy, NORMAL), blade.rg, near_blade * 0.42);
		rough = mix(rough, blade.b, near_blade);
	}
	ROUGHNESS = mix(rough - g_humedad * 0.17, 0.97, burn.x);
	AO = mix(0.35, 1.0, h);
	AO_LIGHT_AFFECT = 0.7;
	BACKLIGHT = alb * (0.26 + 0.54 * h) * (1.0 - cover * 0.7);
}
