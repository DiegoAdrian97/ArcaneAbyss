shader_type canvas_item;
render_mode unshaded;
// Full-screen overlay. No screen read: low-health desaturation is done by the Environment.

uniform float vineta : hint_range(0.0, 1.0) = 0.18;
uniform float grano : hint_range(0.0, 0.2) = 0.0;
uniform float vida_baja : hint_range(0.0, 1.0) = 0.0;
uniform float destello : hint_range(0.0, 1.0) = 0.0;
uniform vec3 destello_color : source_color = vec3(0.7, 0.05, 0.03);
uniform float dano : hint_range(0.0, 1.0) = 0.0; // golpe recibido: solo los bordes
uniform float maldicion : hint_range(0.0, 1.0) = 0.0;
uniform float pulso = 1.0;
uniform float sigilo : hint_range(0.0, 1.0) = 0.0; // niebla apenas visible mientras nadie te ve
global uniform sampler2D g_ruido : filter_linear_mipmap, repeat_enable;

vec4 over(vec4 top, vec4 under) {
	float a = top.a + under.a * (1.0 - top.a);
	return vec4((top.rgb * top.a + under.rgb * under.a * (1.0 - top.a)) / max(a, 0.0001), a);
}

void fragment() {
	vec2 p = UV - 0.5;
	float r = length(p * vec2(1.15, 1.0));
	vec4 c = vec4(0.0, 0.0, 0.0, smoothstep(0.38, 0.82, r) * vineta);
	float edge = smoothstep(0.22, 0.66, r);
	if (sigilo > 0.0) {
		float jirones = texture(g_ruido, UV * vec2(1.1, 0.7) + vec2(TIME * 0.012, TIME * -0.007)).r
			* texture(g_ruido, UV * vec2(0.6, 0.9) - vec2(TIME * 0.009, 0.0)).g;
		c = over(vec4(0.50, 0.52, 0.68, sigilo * (0.045 + edge * 0.10 + smoothstep(0.12, 0.45, jirones) * (0.04 + edge * 0.12))), c);
	}
	float beat = 1.0 + sin(TIME * 4.2) * 0.18 * pulso;
	c = over(vec4(0.28, 0.0, 0.01, clamp(edge * vida_baja * beat, 0.0, 0.8)), c);
	c = over(vec4(0.20, 0.02, 0.36, edge * maldicion * 0.6), c);
	c = over(vec4(0.72, 0.02, 0.015, smoothstep(0.34, 0.68, r) * dano * 0.9), c);
	c = over(vec4(destello_color, destello * (0.12 + edge * 0.7)), c);
	if (grano > 0.0) {
		float n = fract(sin(dot(FRAGCOORD.xy + fract(TIME) * 61.7, vec2(12.9898, 78.233))) * 43758.5453);
		c = over(vec4(vec3(n), grano), c);
	}
	COLOR = c;
}
