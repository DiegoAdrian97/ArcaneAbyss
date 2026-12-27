shader_type spatial;
render_mode blend_mix;
// Piel: luz envolvente con una franja cálida en el paso a la sombra (falsa dispersión, sin la pasada SSS).

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D rugo_tex : filter_linear_mipmap_anisotropic; // R rugosidad, G cuero cabelludo, B cejas y barba rala
// Los índices son fijos: esta malla lleva también pestañas (pelo.gdshader) y los valores por instancia se comparten.
instance uniform vec3 color_pelo : source_color, instance_index(0) = vec3(0.1, 0.06, 0.035); // raíz del pelo puesto
instance uniform float calvo : hint_range(0.0, 1.0), instance_index(1) = 0.0;

varying float skin_gloss;

void fragment() {
	vec3 r = texture(rugo_tex, UV).rgb;
	r.b = pow(r.b, 1.7); // las cejas quedan; la barba rala es una sombra, no pecas
	vec3 c = texture(albedo_tex, UV).rgb;
	vec3 cuero = mix(c * 0.55, color_pelo, 0.72);
	c = mix(c, cuero, r.g * (1.0 - calvo * 0.75));
	ALBEDO = mix(c, color_pelo * 0.85, r.b * 0.92);
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	float vello = max(r.b, r.g * (1.0 - calvo)); // cejas y barba rala no brillan como la piel
	ROUGHNESS = mix(clamp(r.r, 0.32, 0.88), 0.95, vello);
	skin_gloss = mix(1.0, 0.17, vello);
	SPECULAR = 0.35 * skin_gloss;
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	const float W = 0.35;
	float dif = clamp((nl + W) / (1.0 + W), 0.0, 1.0);
	dif *= dif * (1.0 + W) * 0.35 + 0.65;
	float franja = smoothstep(-W, 0.08, nl) * (1.0 - smoothstep(0.05, 0.55, nl));
	vec3 luz = LIGHT_COLOR / PI;
	DIFFUSE_LIGHT += (vec3(dif) + vec3(0.16, 0.035, 0.012) * franja) * luz * ATTENUATION;
	vec3 h = normalize(LIGHT + VIEW);
	float brillo = 1.0 - ROUGHNESS;
	float e = mix(6.0, 90.0, brillo * brillo);
	float fres = 0.028 + 0.97 * pow(1.0 - clamp(dot(VIEW, h), 0.0, 1.0), 5.0);
	SPECULAR_LIGHT += pow(clamp(dot(NORMAL, h), 0.0, 1.0), e) * (e + 8.0) / 8.0 * fres * skin_gloss * clamp(nl, 0.0, 1.0) * luz * ATTENUATION;
}
