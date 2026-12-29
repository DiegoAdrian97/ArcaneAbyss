shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled;
// Hierro, piedra, madera y tela (Guerrero): opaco, con luz falsa; se desvanece tramado.
#include "vfx.gdshaderinc"
instance uniform vec3 tinte : source_color = vec3(0.4, 0.36, 0.3);
instance uniform float fade = 1.0;
instance uniform float metal = 0.0;
uniform float grano = 2.2;
varying vec3 p;

void vertex() {
	p = VERTEX;
}

void fragment() {
	if (fade < fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453)) discard;
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);
	if (dot(n, VIEW) < 0.0) wn = -wn;
	float luz = 0.45 + 0.75 * clamp(dot(wn, normalize(vec3(0.4, 0.8, 0.3))), 0.0, 1.0);
	float g = nz3(p * grano);
	float brillo = pow(1.0 - abs(dot(n, VIEW)), 3.0) + smoothstep(0.62, 0.75, g) * 0.35;
	ALBEDO = tinte * luz * (0.7 + 0.6 * g) + vec3(0.9, 0.95, 1.0) * brillo * metal;
}
