shader_type spatial;
// The rest of the continent, only ever seen from afar: baked colour, one noise for grain, dull water.
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

global uniform sampler2D g_ruido : filter_linear_mipmap, repeat_enable;

global uniform vec4 g_niebla : source_color; // color de la niebla (Atmosphere)

varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float agua = COLOR.a;
	float grueso = texture(g_ruido, mundo.xz / 90.0).r;
	float fino = texture(g_ruido, vec2(mundo.x + mundo.y * 0.6, mundo.z - mundo.y * 0.6) / 17.0).g;
	vec3 tierra = pow(COLOR.rgb, vec3(2.2)) * (0.62 + grueso * 0.42 + fino * 0.38);
	ALBEDO = mix(tierra, pow(COLOR.rgb, vec3(2.2)) * 0.8, agua);
	ROUGHNESS = mix(0.95, 0.18, agua);
	SPECULAR = mix(0.2, 0.5, agua);
	// Jirones de niebla baja entre las montañas y sobre el mar; las crestas asoman.
	float d = distance(mundo, CAMERA_POSITION_WORLD);
	float banco = texture(g_ruido, mundo.xz / 520.0 + TIME * vec2(0.0016, 0.0007)).r;
	float jiron = smoothstep(0.44, 0.68, banco) * smoothstep(430.0, 850.0, d) * (1.0 - smoothstep(4.0, 60.0, mundo.y)) * 0.85;
	ALBEDO *= 1.0 - jiron;
	EMISSION = g_niebla.rgb * jiron;
	ROUGHNESS = mix(ROUGHNESS, 1.0, jiron);
	SPECULAR *= 1.0 - jiron;
}
