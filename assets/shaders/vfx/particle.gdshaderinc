// Procedural particle sprites. COLOR comes from the process material ramp.
#include "vfx.gdshaderinc"
uniform int shape = 0;          // 0 glow dot, 1 streak, 2 smoke/mist, 3 shard, 4 ring, 5 texture, 6 flipbook 8x8, 7 rock
uniform bool billboard = true;
uniform float boost = 1.0;
uniform sampler2D sprite : source_color, filter_linear_mipmap;
varying float pseed;
varying float plife;

void vertex() {
	pseed = fract(float(INSTANCE_ID) * 0.61803);
	plife = INSTANCE_CUSTOM.y;
	if (billboard) {
		mat4 m = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
		float s = length(MODEL_MATRIX[0].xyz);
		float ang = shape == 2 || shape == 3 ? pseed * 6.283 + INSTANCE_CUSTOM.x : 0.0;
		mat4 rs = mat4(vec4(cos(ang) * s, -sin(ang) * s, 0.0, 0.0), vec4(sin(ang) * s, cos(ang) * s, 0.0, 0.0), vec4(0.0, 0.0, s, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
		MODELVIEW_MATRIX = VIEW_MATRIX * m * rs;
		MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	}
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	float a = 0.0;
	vec3 c = COLOR.rgb;
	if (shape == 0) {
		a = pow(clamp(1.0 - d, 0.0, 1.0), 1.7);
		c *= 0.8 + 1.6 * pow(clamp(1.0 - d * 1.8, 0.0, 1.0), 2.0);
	} else if (shape == 1) {
		a = clamp(1.0 - abs(p.x) * 1.2 - p.y * p.y, 0.0, 1.0);
		c *= 1.0 + 1.5 * a * a;
	} else if (shape == 2) {
		float n = nz(UV * 0.55 + vec2(pseed, pseed * 1.7 + plife * 0.12)).r;
		float n2 = nz(UV * 1.3 - vec2(pseed * 2.1, plife * 0.2)).g;
		a = smoothstep(0.0, 0.45, (1.0 - d) * 1.3 + (n + n2 - 1.0) * 1.5 - 0.15);
		c *= 0.65 + 0.7 * n2 - p.y * -0.2;
	} else if (shape == 3) {
		float k = abs(p.x) * 2.6 + abs(p.y);
		a = smoothstep(1.0, 0.9, k);
		c *= (p.x > 0.0 ? 1.5 : 0.75) + 0.6 * smoothstep(0.75, 0.95, k);
	} else if (shape == 4) {
		a = smoothstep(0.14, 0.02, abs(d - 0.8));
	} else if (shape == 5) {
		vec4 t = texture(sprite, UV);
		a = t.a * max(t.r, max(t.g, t.b));
		c *= t.rgb;
	} else if (shape == 6) {
		float f = floor(clamp(plife + pseed * 0.2, 0.0, 0.999) * 64.0);
		vec4 t = texture(sprite, (UV + vec2(mod(f, 8.0), floor(f / 8.0))) / 8.0);
		a = t.a;
		c *= t.rgb;
	} else {
		float n = nz(UV * 0.5 + pseed).r;
		a = step(d, 0.55 + n * 0.45);
		c *= 0.5 + nz(UV + pseed * 3.0).g - p.y * 0.4;
	}
	ALBEDO = c * boost;
	ALPHA = a * COLOR.a * near_fade(-VERTEX.z);
}
