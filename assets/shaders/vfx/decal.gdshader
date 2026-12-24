shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, depth_test_disabled, blend_mix, shadows_disabled;
// Box "decal": rebuilds the surface position from depth so marks hug any floor. Box is 2x2x2, scaled by the node.
// mode: 0 scorch, 1 frost, 2 crack, 3 void ink, 4 sigil, 5 gravity rings, 6 tele circle, 7 tele cone, 8 tele line, 9 zone ring
#include "vfx.gdshaderinc"
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D sigil_tex : source_color, filter_linear_mipmap;
uniform int mode = 0;
instance uniform vec3 col_core : source_color = vec3(1.0);
instance uniform vec3 col_mid : source_color = vec3(1.0, 0.5, 0.1);
instance uniform vec3 col_dark : source_color = vec3(0.1);
instance uniform float fade = 1.0;
instance uniform float grow = 1.0;   // 0..1 radial reveal (telegraph fill / frost spread)
instance uniform float heat = 1.0;   // cooling glow
instance uniform float seed = 0.0;
instance uniform float angle = 0.7;  // half angle of the cone

void fragment() {
	float depth = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	view.xyz /= view.w;
	vec3 p = (inverse(MODEL_MATRIX) * INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
	if (abs(p.x) > 1.0 || abs(p.y) > 1.0 || abs(p.z) > 1.0) discard;
	vec2 q = p.xz;
	float d = length(q);
	float an = atan(q.y, q.x);
	vec4 n = nz(q * 0.33 + seed);
	vec4 n2 = nz(q * 0.95 - seed);
	float t = TIME;
	float a = 0.0;
	vec3 c = col_mid;
	float edge = d + (n.r - 0.5) * 0.45;
	if (mode == 0) {
		a = smoothstep(grow, grow * 0.55, edge) * 0.92;
		float crack = 1.0 - smoothstep(0.0, 0.05, abs(n2.g - 0.5));
		c = col_dark * 0.12;
		c += mix(col_mid, col_core, crack) * (crack * 3.0 + smoothstep(0.5, 0.0, edge) * 0.35) * heat * smoothstep(0.95, 0.2, edge);
	} else if (mode == 1) {
		float spikes = nz(vec2(an * 1.3 + seed, d * 0.25)).b;
		a = smoothstep(grow * 1.05, grow * 0.6, d + (spikes - 0.5) * 0.7 + (n2.r - 0.5) * 0.25);
		float vein = 1.0 - smoothstep(0.0, 0.045, abs(n2.b - 0.5));
		c = mix(col_dark * 1.4, col_mid * 0.75, n2.g) + col_core * (vein * 0.9 + smoothstep(0.82, 0.9, n2.a) * 2.0);
		a *= 0.5 + 0.35 * n2.g + vein * 0.4;
	} else if (mode == 2) {
		float warped = an * 2.228 + (n.g - 0.5) * 2.6 + (n2.r - 0.5) * 0.8;
		float ray = abs(fract(warped) - 0.5);
		float crack = smoothstep(0.1 * (1.0 - d) + 0.015, 0.0, ray * d) * smoothstep(grow, grow * 0.7, edge);
		float ring = smoothstep(0.035, 0.0, abs(edge - grow * 0.45));
		float m = clamp(crack + ring * 0.7, 0.0, 1.0);
		a = max(m, smoothstep(grow * 0.7, 0.0, edge) * 0.6);
		c = mix(col_dark * 0.1, mix(col_mid, col_core, m * heat) * (0.3 + 2.5 * heat), m);
	} else if (mode == 3) {
		float sw = nz(vec2(an * 0.318 + d * 0.8 - t * 0.06, d * 0.6 + t * 0.12)).r;
		a = smoothstep(grow, grow * 0.65, d + (sw - 0.5) * 0.75);
		float vein = 1.0 - smoothstep(0.0, 0.035, abs(sw - 0.52));
		c = vec3(0.006, 0.0, 0.014) + col_mid * vein * 1.6 * smoothstep(0.15, 0.7, d) + col_mid * smoothstep(0.14, 0.0, abs(edge - grow * 0.8)) * 0.8;
		a *= 0.93;
	} else if (mode == 4) {
		float rot = t * 0.35;
		mat2 r1 = mat2(vec2(cos(rot), sin(rot)), vec2(-sin(rot), cos(rot)));
		vec4 s = texture(sigil_tex, r1 * q * 0.5 + 0.5);
		vec4 s2 = texture(sigil_tex, transpose(r1) * q * 0.92 + 0.5);
		float write = step(fract(an / 6.2831 + 0.5), grow * 1.02);
		float m = max(s.a * max(s.r, s.g), s2.a * s2.r * step(d, 0.52)) * write;
		float rim = smoothstep(0.02, 0.0, abs(d - 0.98)) + smoothstep(0.012, 0.0, abs(d - 0.9));
		a = clamp(m + rim * write + smoothstep(1.0, 0.0, d) * 0.12, 0.0, 1.0);
		c = mix(col_mid * 2.2, col_core * 2.6, smoothstep(0.7, 1.0, m));
	} else if (mode == 5) {
		float ring = pow(fract(d * 3.2 + t * 0.85), 5.0);
		float spiral = pow(0.5 + 0.5 * sin(an * 5.0 + d * 9.0 + t * 3.0), 6.0);
		a = smoothstep(1.0, 0.86, d) * clamp(ring + spiral * 0.4 + 0.55 * (1.0 - d), 0.0, 1.0) * step(d, grow);
		c = mix(vec3(0.0, 0.0, 0.02), col_mid * 2.2, ring + spiral * 0.3) + col_core * smoothstep(0.03, 0.0, abs(d - 0.93)) * 2.0;
		a = max(a, smoothstep(0.035, 0.0, abs(d - 0.93)));
	} else if (mode <= 8) {
		// Telegraph: solid rim + marching stripes + fill that grows until the hit (readable without colour).
		float shape_d; float inside;
		if (mode == 6) { shape_d = d; inside = step(d, 1.0); }
		else if (mode == 7) {
			// Cone pointing -Z, apex at the box centre.
			float off = abs(atan(q.x, -q.y));
			inside = step(off, angle) * step(d, 1.0);
			shape_d = max(d, 1.0 - (angle - off) * d * 6.0);
		} else {
			shape_d = max(abs(q.x), abs(q.y)); inside = step(shape_d, 1.0);
		}
		float travel = mode == 8 ? (1.0 - q.y) * 0.5 : (mode == 6 ? d : d);
		float rim = smoothstep(0.91, 0.94, shape_d) * inside;
		float stripes = step(0.62, fract((q.x + q.y) * 4.0 - t * 1.2));
		float fill = step(travel, grow);
		float front = smoothstep(0.05, 0.0, abs(travel - grow));
		a = inside * clamp(0.1 + stripes * 0.16 + fill * 0.24 + front * 0.6, 0.0, 1.0);
		a = max(a, rim * 0.95);
		c = col_mid * (1.0 + rim * 1.3 + front * 1.5);
		c = mix(c, vec3(0.02), smoothstep(0.97, 0.98, shape_d) * inside);
	} else {
		float ring = smoothstep(0.06, 0.0, abs(edge - 0.9 * grow));
		float wisps = smoothstep(0.55, 0.8, nz(vec2(an * 0.955 + t * 0.15, d * 1.4 - t * 0.5)).g);
		a = clamp(ring + wisps * smoothstep(1.0, 0.7, d) * smoothstep(0.3, 0.75, d) * 0.6 + smoothstep(1.0, 0.0, d) * 0.1, 0.0, 1.0) * step(d, 1.0);
		c = mix(col_dark, col_mid * 2.0, ring + wisps * 0.5) + col_core * pow(ring, 3.0);
	}
	ALBEDO = c;
	ALPHA = a * fade;
}
