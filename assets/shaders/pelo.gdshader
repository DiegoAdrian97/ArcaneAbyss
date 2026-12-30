shader_type spatial;
render_mode blend_mix, cull_disabled, depth_prepass_alpha;
// Pelo en tarjetas: el centro de cada hebra es opaco y el borde se funde (sin serrucho), engorda con la distancia, brillo anisotrópico barato y color por instancia.
// Atlas: R tono de la hebra, G azar por hebra (canas), A cobertura. COLOR: r raíz..punta, g cobertura, b luz por capa.
// UV2: hondo (hacia la nuca) y alto en reposo respecto de los ojos, en metros: así no asoma por arriba de un sombrero.
// tapa = (alto del borde adelante, cuánto baja por metro hacia la nuca).

uniform sampler2D atlas : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D detalle_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float recorte = 0.38;
uniform float barba = 0.0; // en la barba la hebra sale de a poco de la piel: sin raíces cortadas a cuchillo
instance uniform vec3 color_raiz : source_color, instance_index(2) = vec3(0.16, 0.1, 0.06);
instance uniform vec3 color_punta : source_color, instance_index(3) = vec3(0.3, 0.2, 0.12);
instance uniform float canas : hint_range(0.0, 1.0), instance_index(4) = 0.0;
instance uniform vec2 tapa : instance_index(5) = vec2(9.0, 0.0);

varying vec3 hebra;
varying float veta;

uniform bool mechones = false;
void vertex() {
	if (mechones) {
		float phase = TIME * 2.9 + MODEL_MATRIX[3].z * 0.64 + UV2.x * 8.0;
		float weight = COLOR.r * COLOR.r * (1.0 - smoothstep(10.0, 24.0, length(MODELVIEW_MATRIX[3].xyz)));
		VERTEX.xz += vec2(sin(phase), 0.54 * cos(phase * 1.35)) * (0.006 * weight);
	}
}

void fragment() {
	if (UV2.y > tapa.x - tapa.y * UV2.x || (IN_SHADOW_PASS && COLOR.b > 0.999)) {
		discard; // lo que va adentro del sombrero; y los mechones de la cara no rayan la piel con su sombra
	}
	vec4 t = texture(atlas, UV);
	float lod = textureQueryLod(atlas, UV).x;
	// Donde la cobertura baja (la línea del pelo) cada hebra termina a su altura: borde de pelo, no de triángulos.
	float hebras = clamp(COLOR.g * 1.55 + (t.g + t.r - 1.0) * 0.85 * (1.0 - COLOR.g), 0.0, 1.0);
	hebras *= mix(1.0, smoothstep(0.03, 0.30, COLOR.r + (t.g - 0.5) * 0.22), barba);
	float a = t.a * hebras * (1.0 + max(lod, 0.0) * 0.2);
	// El borde ocupa siempre alrededor de un píxel, de cerca y de lejos.
	float ancho = clamp(fwidth(a) * 1.3, 0.05, 0.5);
	ALPHA *= smoothstep(recorte - ancho, recorte + ancho * 0.7, a);
	vec3 c = mix(color_raiz, color_punta, COLOR.r * COLOR.r);
	c = mix(c, vec3(0.26, 0.245, 0.23), step(t.g, canas * 0.9) * step(0.001, canas));
	// En un pelo claro la misma diferencia entre hebras se ve como rayas: cuanto más claro, menos contraste.
	float claro = smoothstep(0.04, 0.42, dot(c, vec3(0.3, 0.6, 0.1)));
	float tono = mix(0.25 + t.r * 1.45, 0.72 + t.r * 0.5, claro);
	ALBEDO = c * tono * mix(mix(0.45, 0.74, claro), 1.0, COLOR.b);
	// El atlas es lineal. Su canal B ensancha el reflejo de las hebras más oscuras.
	vec3 detail = texture(detalle_tex, UV).rgb;
	float close_up = 1.0 - smoothstep(2.0, 4.5, lod);
	ROUGHNESS = mix(0.6, clamp(detail.b, 0.42, 0.73), close_up);
	SPECULAR = 0.15;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL; // las normales ya apuntan hacia fuera de la cabeza
	}
	vec2 slope = (detail.rg * 2.0 - 1.0) * (0.4 * close_up);
	NORMAL = normalize(NORMAL + TANGENT * slope.x + BINORMAL * slope.y);
	hebra = normalize(BINORMAL);
	veta = (t.r - 0.5) * mix(1.0, 0.45, claro);
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float dif = clamp(nl * 0.65 + 0.35, 0.0, 1.0);
	vec3 luz = LIGHT_COLOR / PI * ATTENUATION;
	DIFFUSE_LIGHT += dif * luz;
	vec3 h = normalize(LIGHT + VIEW);
	float th = dot(normalize(hebra + NORMAL * veta * 0.7), h);
	float s = pow(max(1.0 - th * th, 0.0), mix(80.0, 32.0, smoothstep(0.4, 0.7, ROUGHNESS)));
	// Reflejo ancho desplazado hacia las puntas, sobre el brillo fino.
	float broad = pow(max(1.0 - (th + 0.21) * (th + 0.21), 0.0), 14.0);
	s = 0.78 * s + 0.28 * broad;
	SPECULAR_LIGHT += s * clamp(nl + 0.3, 0.0, 1.0) * luz * (ALBEDO * 1.2 + 0.004) * 0.55;
}
