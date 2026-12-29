shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Camera-facing strip: NORMAL = segment tangent, UV.x side 0..1, UV.y metres along, UV2.x half width, UV2.y 0..1 along.
#include "vfx.gdshaderinc"
instance uniform vec3 col_core : source_color = vec3(1.0);
instance uniform vec3 col_mid : source_color = vec3(0.6, 0.4, 1.0);
instance uniform vec3 col_dark : source_color = vec3(0.15, 0.05, 0.4);
instance uniform float fade = 1.0;
instance uniform float boost = 2.4;
uniform float core = 0.22;      // bright centre, fraction of half width
uniform float flow = 0.0;       // 0 = clean line, 1 = fully noise-driven
uniform float speed = 2.0;
uniform float tail = 0.0;       // 1 = fades towards UV2.y = 1
uniform float nscale = 0.35;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wt = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz + vec3(1e-5));
	vec3 side = normalize(cross(wt, CAMERA_POSITION_WORLD - wp) + vec3(1e-5));
	wp += side * (UV.x - 0.5) * 2.0 * UV2.x;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
}

void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float n = nz(vec2(UV.y * nscale - TIME * speed, UV.x * 0.6)).r;
	float n2 = nz(vec2(UV.y * nscale * 2.3 - TIME * speed * 1.7, UV.x * 0.9 + 0.3)).g;
	float nn = (n + n2) - 1.0;
	float xx = x + nn * flow * 1.3;
	float c = 1.0 - smoothstep(core * 0.6, core * 1.4, xx);
	float g = pow(clamp(1.0 - xx, 0.0, 1.0), 1.6);
	float along = 1.0 - tail * smoothstep(0.0, 1.0, UV2.y);
	float eroded = tail > 0.0 ? smoothstep(0.0, 0.25, along + nn * 0.8 - 0.1) : 1.0;
	ALBEDO = mix(mix(col_dark, col_mid, g) * boost * 0.8, col_core * boost, c);
	ALPHA = clamp(c + g * (0.75 + nn * flow), 0.0, 1.0) * along * eroded * fade * near_fade(-VERTEX.z);
}
