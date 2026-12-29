shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Mancha de Rorschach: tinta violeta simétrica que respira (quad UV).
#include "vfx.gdshaderinc"
instance uniform vec3 col : source_color = vec3(0.4, 0.12, 0.7);
instance uniform float fade = 1.0;
instance uniform float grow = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float mx = abs(p.x);
	float n = nz(vec2(mx * 0.75 + 0.13, p.y * 0.62 + TIME * 0.05)).r * 0.7 + nz(vec2(mx * 1.9, p.y * 1.7 - TIME * 0.09)).g * 0.3;
	float body = n * 1.5 - length(p) * 1.15 + (grow - 0.55);
	float edge = smoothstep(0.0, 0.05, body) - smoothstep(0.07, 0.16, body);
	ALBEDO = mix(vec3(0.02, 0.0, 0.05), col * 2.2, edge);
	ALPHA = smoothstep(0.0, 0.04, body) * 0.88 * fade * smoothstep(0.15, 0.45, -VERTEX.z);
}
