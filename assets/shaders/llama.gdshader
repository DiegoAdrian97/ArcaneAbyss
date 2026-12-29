shader_type spatial;
render_mode blend_mix, unshaded, depth_draw_never, cull_back, shadows_disabled;
// Flame over the existing cone meshes: soft silhouette, yellow core, orange rim, tip that fades and sways.

uniform vec3 nucleo : source_color = vec3(1.0, 0.86, 0.42);
uniform vec3 borde : source_color = vec3(1.0, 0.40, 0.04);
uniform float energia = 2.2;

varying float arriba;
varying float fase;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	fase = dot(MODEL_MATRIX[3].xyz, vec3(3.1, 1.7, 5.3)) + w.x * 23.0 + w.z * 31.0;
	arriba = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
	// Los conos vienen fundidos en una malla: el vaivén es en centímetros, no depende del origen.
	float punta = clamp(arriba * 0.5 + 0.6, 0.0, 1.0);
	VERTEX.x += sin(TIME * 11.0 + fase) * 0.006 * punta;
	VERTEX.z += cos(TIME * 8.3 + fase) * 0.004 * punta;
	VERTEX.y += sin(TIME * 13.7 + fase) * 0.008 * punta;
}

void fragment() {
	float frente = clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0);
	float centro = smoothstep(0.45, 0.98, frente);
	ALBEDO = mix(borde, nucleo, centro * (1.0 - 0.6 * smoothstep(0.3, 0.9, arriba)))
		* energia * (0.92 + 0.08 * sin(TIME * 17.0 + fase));
	ALPHA = smoothstep(0.05, 0.65, frente) * (1.0 - 0.55 * smoothstep(0.35, 0.95, arriba));
}
