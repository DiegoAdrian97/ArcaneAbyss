shader_type spatial;
// The rest of the continent, only ever seen from afar: baked colour, one noise for grain, dull water.
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

global uniform sampler2D g_ruido : filter_linear_mipmap, repeat_enable;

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
}
