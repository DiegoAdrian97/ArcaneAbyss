shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled, shadows_disabled;
// Far landmark shaft: Y-billboard with a soft core, drifting streaks and ends that dissolve.
#include "res://assets/shaders/comun.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.2, 0.7);

void vertex() {
	vec3 up = normalize(MODEL_MATRIX[1].xyz);
	vec3 to_cam = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
	vec3 side = normalize(cross(up, to_cam));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(side * length(MODEL_MATRIX[0].xyz), 0.0), MODEL_MATRIX[1],
		vec4(normalize(cross(side, up)), 0.0), MODEL_MATRIX[3]);
}

void fragment() {
	float x = UV.x * 2.0 - 1.0;
	float h = 1.0 - UV.y;
	float wobble = (ruido(vec2(0.3, h * 1.7 - TIME * 0.05)).r - 0.5) * 0.35;
	float d = abs(x + wobble);
	float halo = exp(-d * d * 7.0);
	float core = exp(-d * d * 60.0);
	float streak = 0.55 + ruido(vec2(x * 0.5 + 0.2, h * 1.4 - TIME * 0.09)).g * 0.9;
	float wisp = ruido(vec2(x * 1.3 - TIME * 0.015, h * 3.0 - TIME * 0.16)).b;
	float ends = smoothstep(0.0, 0.22, h) * (1.0 - smoothstep(0.35, 1.0, h));
	float border = 1.0 - smoothstep(0.65, 1.0, abs(x));
	ALBEDO = color * (1.0 + core * 1.2);
	ALPHA = clamp((halo * 0.3 * (0.4 + wisp) + core * 0.45) * streak * ends * border, 0.0, 1.0);
}
