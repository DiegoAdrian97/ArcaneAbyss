global uniform float g_humedad;
global uniform float g_nieve;
global uniform float g_ceniza;
global uniform float g_musgo;
global uniform vec4 g_viento; // xz = direction, z = strength, w = gust
global uniform vec3 g_jugador_pos;
global uniform float g_tiempo_dia;
global uniform vec4 g_color_region : source_color; // 0.5 grey = neutral
global uniform float g_pasto_dist;
global uniform sampler2D g_ruido : filter_linear_mipmap, repeat_enable; // 4 seamless noises

vec4 ruido(vec2 uv) {
	return texture(g_ruido, uv);
}

// La misma ráfaga recorre el prado y las copas. Solo se evalúa por vértice.
float frente_viento(vec2 root, float seconds) {
	float phase = dot(root, g_viento.xy) * 0.22 - seconds * 0.98;
	return smoothstep(-0.65, 0.96, sin(phase));
}

vec3 region_tint(vec3 albedo, float amount) {
	return albedo * mix(vec3(1.0), g_color_region.rgb * 2.0, amount);
}

// Macro value/hue variation in world space: breaks texture tiling on anything.
vec3 macro_var(vec3 albedo, vec3 w, float strength) {
	vec2 p = w.xz + w.y * vec2(0.71, 0.43);
	float a = ruido(p * 0.047).r;
	float b = ruido(p * 0.011 + 0.37).g;
	albedo *= mix(1.0, 0.68 + a * 0.66, strength);
	albedo = region_tint(albedo, smoothstep(0.35, 0.75, b) * 0.6 * strength);
	return albedo * mix(vec3(1.0), vec3(1.08, 0.99, 0.9), (b - 0.5) * strength);
}

// Moss / snow / ash on up-facing surfaces.
void accumulate(vec3 w, float up, float mask, float amount, inout vec3 albedo, inout float rough, out float cover) {
	float total = max(max(g_musgo, g_nieve), g_ceniza) * amount;
	cover = 0.0;
	if (total <= 0.001) return;
	vec4 n = ruido(w.xz * 0.23 + w.y * 0.11);
	float fine = ruido(w.xz * 1.3 + w.y * 0.9).a;
	float score = up + (n.r - 0.5) * 0.7 + (fine - 0.5) * 0.35 + mask * 0.25 - 0.25;
	float thr = 1.2 - total;
	cover = smoothstep(thr, thr + 0.16, score) * smoothstep(0.0, 0.3, mask);
	float sum = max(g_musgo + g_nieve + g_ceniza, 0.001);
	vec3 moss = mix(vec3(0.030, 0.052, 0.018), vec3(0.105, 0.135, 0.040), fine);
	vec3 snow = mix(vec3(0.55, 0.62, 0.72), vec3(0.80, 0.84, 0.90), fine);
	vec3 ash = mix(vec3(0.10, 0.092, 0.088), vec3(0.22, 0.205, 0.19), fine);
	moss *= mix(vec3(0.72, 0.83, 0.93), vec3(1.32, 1.15, 0.76), n.g);
	snow *= mix(vec3(0.83, 0.91, 1.0), vec3(1.07, 1.02, 0.96), n.b);
	vec3 col = (moss * g_musgo + snow * g_nieve + ash * g_ceniza) / sum;
	albedo = mix(albedo, col, cover);
	rough = mix(rough, (0.95 * g_musgo + 0.5 * g_nieve + 1.0 * g_ceniza) / sum, cover);
}

// Rain: darker, glossier, puddles on flat ground. Returns puddle factor.
float wetness(vec3 w, float up, float amount, float pocket, inout vec3 albedo, inout float rough) {
	float h = g_humedad * amount;
	if (h <= 0.001) return 0.0;
	float expo = clamp(up * 0.5 + 0.7, 0.0, 1.0);
	albedo *= mix(1.0, 0.6, h * expo);
	rough = mix(rough, min(rough, 0.3), h * expo);
	vec4 pool = ruido(w.xz * 0.11);
	float level = pool.b + (pool.a - 0.5) * 0.14 + pocket * 0.12;
	float p = smoothstep(0.59, 0.68, level) * smoothstep(0.93, 0.99, up) * smoothstep(0.3, 0.8, h);
	albedo *= mix(1.0, 0.55, p);
	rough = mix(rough, 0.06 + pool.a * 0.045, p);
	return p;
}
