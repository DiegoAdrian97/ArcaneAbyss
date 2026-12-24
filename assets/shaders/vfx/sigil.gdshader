shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Standing magic circle that writes itself.
uniform sampler2D tex : source_color, filter_linear_mipmap;
instance uniform vec3 col_core : source_color = vec3(1.0);
instance uniform vec3 col_mid : source_color = vec3(1.0, 0.2, 0.7);
instance uniform vec3 col_dark : source_color = vec3(0.3, 0.0, 0.3);
instance uniform float fade = 1.0;
instance uniform float grow = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	vec4 s = texture(tex, UV);
	float m = s.a * max(s.r, max(s.g, s.b)) * step(atan(p.x, p.y) / 6.2831 + 0.5, grow * 1.02);
	ALBEDO = mix(col_mid * 2.0, col_core * 2.2, smoothstep(0.75, 1.0, m));
	ALPHA = m * fade;
}
