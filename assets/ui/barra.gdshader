shader_type canvas_item;
render_mode unshaded;
// Resource bar: slanted ends, lit core, damage lag, brass rail that stops short.

uniform vec2 size = vec2(300.0, 20.0);
uniform float value = 1.0;
uniform float lag = 1.0;
uniform float flash = 0.0;
uniform float ticks = 4.0;
uniform vec4 color : source_color = vec4(0.7, 0.2, 0.23, 1.0);
uniform vec4 lag_color : source_color = vec4(0.91, 0.82, 0.62, 0.9);
uniform vec4 rail : source_color = vec4(0.69, 0.56, 0.35, 0.9);
varying vec2 p;

void vertex() { p = VERTEX; }

void fragment() {
	float x = p.x - (size.y - p.y) * 0.6;
	float w = size.x - size.y * 0.6;
	float inside = step(0.0, x) * step(x, w) * step(2.0, p.y) * step(p.y, size.y - 2.0);
	float t = x / w;
	float v = (p.y - 2.0) / (size.y - 4.0);
	vec4 c = vec4(0.03, 0.033, 0.045, 0.88);
	if (t <= lag) c = lag_color;
	if (t <= value) {
		float core = 1.0 - abs(v - 0.38) * 1.6;
		c = vec4(color.rgb * (0.62 + 0.55 * max(core, 0.0)), 1.0);
		c.rgb += vec3(0.35) * exp(-(value - t) * w / 9.0);
		c.rgb *= 0.94 + 0.06 * sin(x * 0.07 - TIME * 1.6);
	}
	c.rgb += flash * 0.6;
	float tick = step(fract(t * ticks), 1.5 / (w / ticks)) * step(0.02, t) * step(t, 0.98);
	c.rgb = mix(c.rgb, vec3(0.0), tick * 0.55);
	c.a *= inside;
	float bottom = step(size.y - 1.3, p.y) * step(p.x, size.x * 0.82);
	float top = step(p.y, 1.0) * step(size.y * 0.6, p.x) * step(p.x, size.x * 0.34);
	float r = max(bottom, top);
	COLOR = mix(c, rail, r);
}
