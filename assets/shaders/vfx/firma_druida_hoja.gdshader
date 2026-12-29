shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Hojas y pétalos: el contorno sale de las UV (x a lo ancho, y a lo largo), con nervadura.
instance uniform vec3 tinte : source_color = vec3(0.25, 0.6, 0.18);
instance uniform float lobulos = 0.0;
instance uniform float fade = 1.0;

void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float ancho = pow(max(sin(UV.y * 3.14159), 0.0), 0.65) * (1.0 - lobulos * abs(sin(UV.y * 15.7)));
	if (x > ancho || fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) > fade) discard;
	float nervio = smoothstep(0.08, 0.0, x) + smoothstep(0.1, 0.0, abs(fract(UV.y * 5.0 - x * 1.4) - 0.5)) * 0.4;
	ALBEDO = tinte * (0.65 + 0.45 * UV.y + nervio * 0.6) * (FRONT_FACING ? 1.0 : 0.75);
}
