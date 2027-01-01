shader_type spatial;
// The rest of the continent, only ever seen from afar: baked colour, one noise for grain, dull water.
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

global uniform sampler2D g_ruido : filter_linear_mipmap, repeat_enable;

global uniform vec4 g_niebla : source_color; // color de la niebla (Atmosphere)
global uniform vec4 g_color_region : source_color; // a = fase de la estación

uniform sampler2D mascara : filter_nearest, repeat_disable, hint_default_black; // donde ya hay suelo de verdad
uniform vec4 mapa = vec4(0.0, 0.0, 1.0, 0.0);

varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (mapa.w > 0.5 && texture(mascara, (mundo.xz - mapa.xy) / mapa.z).r > 0.5) {
		discard;
	}
	float agua = COLOR.a;
	float grueso = texture(g_ruido, mundo.xz / 90.0).r;
	float fino = texture(g_ruido, vec2(mundo.x + mundo.y * 0.6, mundo.z - mundo.y * 0.6) / 17.0).g;
	vec3 tierra = pow(COLOR.rgb, vec3(2.2)) * (0.62 + grueso * 0.42 + fino * 0.38);
	// La tierra lejana cambia con la estación, como la cercana.
	float otono = clamp(1.0 - abs(g_color_region.a - 2.0), 0.0, 1.0);
	float invierno = clamp(1.0 - abs(g_color_region.a - 3.0), 0.0, 1.0);
	tierra *= mix(vec3(1.0), vec3(1.3, 0.95, 0.65), otono * step(tierra.b, tierra.g));
	tierra = mix(tierra, vec3(0.55, 0.6, 0.68), invierno * smoothstep(0.4, 0.65, grueso + 0.1));
	ALBEDO = mix(tierra, pow(COLOR.rgb, vec3(2.2)) * 0.8, agua);
	ROUGHNESS = mix(0.95, 0.18, agua);
	SPECULAR = mix(0.2, 0.5, agua);
	// Jirones de niebla baja entre las montañas y sobre el mar; las crestas asoman.
	float d = distance(mundo, CAMERA_POSITION_WORLD);
	float banco = texture(g_ruido, mundo.xz / 520.0 + TIME * vec2(0.0016, 0.0007)).r;
	float jiron = smoothstep(0.44, 0.68, banco) * smoothstep(430.0, 850.0, d) * (1.0 - smoothstep(4.0, 60.0, mundo.y)) * 0.85;
	// La distancia a la cámara aérea no representa la distancia al horizonte.
	if (PROJECTION_MATRIX[3][3] > 0.5 && abs(CAMERA_POSITION_WORLD.y - 3000.0) < 0.5) {
		jiron = 0.0;
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
	}
	ALBEDO *= 1.0 - jiron;
	EMISSION = g_niebla.rgb * jiron;
	ROUGHNESS = mix(ROUGHNESS, 1.0, jiron);
	SPECULAR *= 1.0 - jiron;
}
