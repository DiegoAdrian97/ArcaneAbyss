// Ropa y armaduras teñibles: una textura por familia y los colores por instancia (conjuntos).
// Máscara: R tela, G ribete y gemas (brillan), B metal y cuero (solo se viran).
// tools/arte/iconos_modelos.py repite esta mezcla en 2D: si cambia acá, cambiarla allá.
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap;
uniform sampler2D orm_tex : filter_linear_mipmap;
uniform sampler2D mascara_tex : hint_default_black, filter_linear_mipmap;

global uniform float g_metal;
instance uniform vec4 tela : source_color = vec4(0.25, 0.25, 0.25, 1.0);
instance uniform vec4 ribete : source_color = vec4(0.25, 0.25, 0.25, 1.0);
instance uniform vec4 brillo : source_color = vec4(0.0);
instance uniform vec4 virado : source_color = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform float irisado = 0.0;
instance uniform vec3 tono_piel = vec3(1.0); // lineal; solo en las piezas que son todo piel: al tono de la cara elegida

// Solo los brazos de primera persona los cambian: FOV propio (0 = el de la cámara) y recorte para no atravesar paredes.
uniform float fov_propio = 0.0;
uniform bool pano_vivo = false;
uniform float recorte_z = 1.0;

varying vec3 en_modelo;

void vertex() {
	en_modelo = VERTEX;
	if (pano_vivo && fov_propio == 0.0) {
		float hem = 1.0 - smoothstep(0.18, 0.75, VERTEX.y);
		float wave = TIME * 2.6 + MODEL_MATRIX[3].x * 0.54 + VERTEX.x * 7.0;
		VERTEX.z += hem * (0.009 * sin(wave) + 0.004 * sin(wave * 2.4));
	}
	// Las mismas cuentas que genera Godot para fov_override y z_clip_scale de BaseMaterial3D.
	Z_CLIP_SCALE = recorte_z;
	if (fov_propio > 0.0 && !IN_SHADOW_PASS) {
		float flip_y = sign(PROJECTION_MATRIX[1][1]);
		float aspect = PROJECTION_MATRIX[1][1] / PROJECTION_MATRIX[0][0];
		float f = flip_y / tan(fov_propio * PI / 360.0);
		PROJECTION_MATRIX[0][0] = f / aspect;
		PROJECTION_MATRIX[1][1] = f;
	}
}

void fragment() {
	vec3 a = texture(albedo_tex, UV).rgb;
	vec3 m = texture(mascara_tex, UV).rgb;
	float l = dot(a, vec3(0.2126, 0.7152, 0.0722)) / 0.25; // las zonas teñibles se hornean en gris medio
	vec3 t = tela.rgb;
	vec3 r = ribete.rgb;
	if (irisado > 0.0) {
		float h = en_modelo.y * 1.4 + en_modelo.x * 0.9 + dot(NORMAL, VIEW) * 0.6;
		vec3 iris = 0.5 + 0.5 * cos(6.2832 * (h + vec3(0.0, 0.33, 0.67)));
		r = mix(r, iris * 0.6, irisado);
		t = mix(t, iris * 0.06, irisado * 0.7);
	}
	a = mix(a, t * l, m.r);
	a = mix(a, r * l, m.g);
	a = mix(a, a * virado.rgb / max(max(virado.r, virado.g), max(virado.b, 0.01)), m.b * virado.a);
	vec3 orm = texture(orm_tex, UV).rgb;
	ALBEDO = a * tono_piel;
	AO = orm.r;
	float cloth = m.r * (1.0 - orm.b);
	float trim = m.g * orm.b;
	ROUGHNESS = clamp(mix(orm.g, max(orm.g, 0.78), cloth) - 0.09 * trim, 0.12, 1.0);
	float rim = 1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	ALBEDO *= 1.0 + 0.16 * cloth * rim * rim;
	METALLIC = orm.b * mix(0.75, 0.95, g_metal); // sin sondas, el metal puro se ve negro
	// El metal horneado oscuro sube al rango real (lineal) cuando hay qué reflejar.
	float claro = dot(ALBEDO, vec3(0.2126, 0.7152, 0.0722));
	ALBEDO = mix(ALBEDO, min(ALBEDO * mix(2.8, 1.0, smoothstep(0.08, 0.45, claro)), vec3(0.95)), orm.b * g_metal);
	ALBEDO = clamp(ALBEDO, vec3(0.02), vec3(0.95));
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	vec3 glow = irisado > 0.0 ? r : brillo.rgb;
	EMISSION = glow * (m.g * l * l * brillo.a);
}
