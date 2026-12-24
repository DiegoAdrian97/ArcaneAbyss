shader_type canvas_item;
// Elemental form: living vignette in the element colour, centre stays clean.
uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform vec3 col_mid : source_color = vec3(1.0, 0.5, 0.1);
uniform vec3 col_dark : source_color = vec3(0.2, 0.0, 0.0);
uniform float fade = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float an = atan(p.y, p.x) / 6.2831;
	float n = texture(noise_tex, vec2(an * 4.0, length(p) * 0.6 - TIME * 0.5)).r;
	float v = smoothstep(0.78, 1.35, length(p * vec2(0.95, 1.0)) + (n - 0.5) * 0.7);
	COLOR = vec4(mix(col_dark, col_mid, n * v), v * 0.75 * fade);
}
