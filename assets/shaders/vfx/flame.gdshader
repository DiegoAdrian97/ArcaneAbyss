shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Tongue mesh (UV.y 0 base -> 1 tip): swayed by noise, eroded more the higher it goes.
#include "vfx.gdshaderinc"
instance uniform vec3 col_core : source_color = vec3(1.0, 0.95, 0.7);
instance uniform vec3 col_mid : source_color = vec3(1.0, 0.45, 0.1);
instance uniform vec3 col_dark : source_color = vec3(0.45, 0.06, 0.02);
instance uniform float seed = 0.0;
instance uniform float fade = 1.0;
instance uniform float boost = 2.2;
uniform float sway = 0.28;
uniform float speed = 1.4;

void vertex() {
	float h = UV.y;
	float t = TIME * speed + seed * 7.0;
	vec2 n = textureLod(noise_tex, vec2(seed * 0.31 + h * 0.45, t * 0.35 - h * 0.5), 0.0).rg - 0.5;
	VERTEX.xz += n * sway * 2.0 * h;
	VERTEX.y *= 0.88 + 0.3 * textureLod(noise_tex, vec2(t * 0.22, seed * 0.77), 0.0).b;
}

void fragment() {
	float h = UV.y;
	float t = TIME * speed + seed * 3.0;
	float n = nz(vec2(UV.x * 1.0 + seed, h * 0.9 - t * 0.75)).r * 0.65 + nz(vec2(UV.x * 2.0 - seed, h * 1.8 - t * 1.3)).g * 0.35;
	// Silhouette: facing ratio makes the tongue's edges break up, not look like a cone.
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float body = facing * 0.55 + n * 1.25 - h * 1.05 - (1.0 - fade) * 0.9;
	float a = smoothstep(0.08, 0.2, body);
	float heat = clamp((body - 0.1) * 1.25 + (1.0 - h) * 0.22, 0.0, 1.0);
	ALBEDO = ramp3(col_dark, col_mid, col_core, heat) * boost * (0.55 + heat * 0.6);
	ALPHA = a * smoothstep(0.0, 0.08, h) * clamp(fade * 1.5, 0.0, 1.0) * near_fade(-VERTEX.z);
}
