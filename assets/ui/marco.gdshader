shader_type canvas_item;
render_mode unshaded;
// The unfinished spell: brass linework drawn clockwise from the top-right corner that never closes.

uniform vec2 size = vec2(200.0);
uniform float progress = 1.0;
uniform float gap = 64.0;
uniform float crack = 0.0;
uniform vec4 fill_top : source_color = vec4(0.10, 0.11, 0.15, 0.96);
uniform vec4 fill_bottom : source_color = vec4(0.05, 0.055, 0.075, 0.96);
uniform vec4 line_color : source_color = vec4(0.69, 0.56, 0.35, 1.0);
uniform vec4 crack_color : source_color = vec4(1.0, 0.18, 0.70, 1.0);
varying vec2 p;

void vertex() { p = VERTEX; }

// x = distance to the rectangle outline inset by k, y = arc length from the top-right corner.
vec2 edge(vec2 q, float k) {
	float w = size.x - 2.0 * k;
	float h = size.y - 2.0 * k;
	vec2 c = q - vec2(k);
	float x = clamp(c.x, 0.0, w);
	float y = clamp(c.y, 0.0, h);
	vec2 best = vec2(length(c - vec2(x, 0.0)), w - x);
	float d = length(c - vec2(0.0, y));
	if (d < best.x) best = vec2(d, w + y);
	d = length(c - vec2(x, h));
	if (d < best.x) best = vec2(d, w + h + x);
	d = length(c - vec2(w, y));
	if (d < best.x) best = vec2(d, 2.0 * w + h + (h - y));
	return best;
}

float seg(vec2 q, vec2 a, vec2 b) {
	vec2 ab = b - a;
	return length(q - a - ab * clamp(dot(q - a, ab) / dot(ab, ab), 0.0, 1.0));
}

void fragment() {
	float grain = fract(sin(dot(floor(p), vec2(12.9898, 78.233))) * 43758.5453);
	vec4 c = mix(fill_top, fill_bottom, p.y / size.y);
	c.rgb += (grain - 0.5) * 0.018;
	float total = 2.0 * (size.x + size.y);
	float reach = progress * (total - gap);
	vec2 o = edge(p, 1.5);
	float width = 0.9 + 0.35 * sin(o.y * 0.017);
	float a = (1.0 - smoothstep(width - 0.4, width + 0.6, o.x)) * step(o.y, reach);
	vec2 i = edge(p, 7.0);
	float it = i.y / total;
	float inner = step(it, 0.16) + step(0.47, it) * step(it, 0.70);
	a = max(a, (1.0 - smoothstep(0.2, 1.1, i.x)) * inner * step(i.y, reach) * 0.55);
	vec2 bl = p - vec2(1.5, size.y - 1.5);
	vec2 tl = p - vec2(1.5);
	a = max(a, step(abs(bl.x) + abs(bl.y), 7.0) * step(size.x + size.y, reach));
	a = max(a, step(abs(tl.x) + abs(tl.y), 5.0) * step(size.x, reach));
	c.rgb = mix(c.rgb, line_color.rgb, a);
	c.a = max(c.a, a);
	// pen tip while the line is being written
	if (progress < 0.999) {
		float tip = exp(-o.x * o.x / 14.0 - pow(o.y - reach, 2.0) / 900.0);
		c.rgb = mix(c.rgb, crack_color.rgb, tip);
		c.a = max(c.a, tip);
	}
	if (crack > 0.0) {
		vec2 s = vec2(size.x - 1.5, 1.5);
		vec2 q1 = s + vec2(-18.0, 13.0) * crack;
		vec2 q2 = s + vec2(-13.0, 25.0) * crack;
		vec2 q3 = s + vec2(-34.0, 47.0) * crack;
		float d = min(seg(p, s + vec2(-gap * 0.55, 0.0), q1), min(seg(p, q1, q2), seg(p, q2, q3)));
		float k = 1.0 - smoothstep(0.3, 1.6, d);
		float glow = exp(-d / 7.0) * 0.35;
		c.rgb = mix(c.rgb, crack_color.rgb, max(k, glow));
		c.a = max(c.a, k);
	}
	COLOR = c;
}
