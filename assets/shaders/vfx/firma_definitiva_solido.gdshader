shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Cuerpos de las definitivas (acero, tinta, piedra, cristal): luz falsa, filo en el borde.
instance uniform vec3 tinte : source_color = vec3(0.5);
instance uniform vec3 borde : source_color = vec3(1.0);
instance uniform float fade = 1.0;
varying vec3 wn;

void vertex() { wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }

void fragment() {
	if (fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) > fade) discard;
	float luz = 0.4 + 0.8 * abs(dot(wn, normalize(vec3(0.35, 0.8, 0.45))));
	float filo = pow(1.0 - abs(dot(NORMAL, VIEW)), 3.0);
	ALBEDO = tinte * luz + borde * filo * 1.4;
}
