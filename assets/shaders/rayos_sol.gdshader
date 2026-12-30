shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
// Rayos del sol en pantalla: desde cada píxel se camina hacia el sol y se cuenta cuánto cielo se ve.
// Lo dibuja RayosSol, solo con el sol cerca del cuadro.

uniform sampler2D profundidad : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec2 sol = vec2(0.5); // posición en pantalla, 0 a 1 (puede quedar afuera)
uniform vec3 color = vec3(1.0, 0.8, 0.6);
uniform float fuerza = 0.0;
uniform int muestras = 12;

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

void fragment() {
	vec2 hacia = sol - SCREEN_UV;
	float lejos = length(hacia * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0));
	float cerca = exp(-lejos * 2.1);
	float suma = 0.0;
	float total = 0.0001;
	if (cerca * fuerza > 0.004) {
		vec2 paso = hacia * 0.9 / float(muestras);
		// El ruido cambia por cuadro: FSR2 lo alisa.
		float ruido = fract(52.9829189 * fract(dot(FRAGCOORD.xy + mod(floor(TIME * 60.0), 64.0) * 5.588238, vec2(0.06711056, 0.00583715))));
		vec2 uv = SCREEN_UV + paso * ruido;
		float peso = 1.0;
		for (int i = 0; i < muestras; i++) {
			if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
				break;
			}
			float z = textureLod(profundidad, uv, 0.0).r;
			vec4 v = INV_PROJECTION_MATRIX * vec4(0.0, 0.0, z, 1.0);
			// Lo que ya se perdió en la niebla cuenta como cielo.
			suma += smoothstep(160.0, 340.0, -v.z / v.w) * peso;
			total += peso;
			peso *= 0.94;
			uv += paso;
		}
	}
	float luz = suma / total;
	ALBEDO = color * (luz * luz * cerca * fuerza);
	ALPHA = 1.0;
}
