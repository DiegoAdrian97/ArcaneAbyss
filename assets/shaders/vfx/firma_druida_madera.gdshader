shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Madera, piedra y carne vegetal del Druida: corteza con surcos y savia en las grietas. UV.y = largo (para crecer).
#include "vfx.gdshaderinc"
instance uniform vec3 tinte : source_color = vec3(0.28, 0.17, 0.08);
instance uniform vec3 savia : source_color = vec3(0.55, 0.9, 0.25);
instance uniform float brillo = 0.6;
instance uniform float crecer = 1.0;
instance uniform float fade = 1.0;
varying vec3 opos;
varying vec3 wn;

void vertex() {
	opos = VERTEX;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (UV.y > crecer || fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) > fade) discard;
	vec2 g = nz(vec2(UV.x * 2.0, UV.y * 0.35) + opos.xz * 0.2).rg;
	float surco = smoothstep(0.06, 0.0, abs(g.r - 0.5));
	float luz = 0.45 + 0.75 * clamp(dot(wn, normalize(vec3(0.3, 0.8, 0.45))) * (FRONT_FACING ? 1.0 : -1.0), 0.0, 1.0);
	float late = 0.7 + 0.3 * sin(TIME * 3.0 - UV.y * 9.0);
	ALBEDO = tinte * luz * (0.75 + 0.5 * g.g) * (1.0 - surco * 0.6) + savia * surco * brillo * late * 2.0
		+ savia * smoothstep(crecer - 0.08, crecer, UV.y) * step(crecer, 0.999) * 2.0;
}
