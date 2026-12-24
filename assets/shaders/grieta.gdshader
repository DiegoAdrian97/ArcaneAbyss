shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
// Fracture vein on a flat 3 x 1.4 m quad: broken lips, a dark crevice with a hot seam deep inside, glow spill.
#include "res://assets/shaders/comun.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.18, 0.70);

varying vec3 o_pos;
varying vec3 o_view;
varying float semilla;

void vertex() {
	o_pos = VERTEX;
	o_view = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX;
	semilla = fract(dot(MODEL_MATRIX[3].xyz, vec3(0.173, 0.291, 0.137)));
}

float path(float x) {
	return (ruido(vec2(x * 0.21 + semilla, semilla)).r - 0.5) * 0.7 + (ruido(vec2(x * 0.9, semilla + 0.4)).g - 0.5) * 0.22;
}

void fragment() {
	float x = o_pos.x;
	float taper = clamp(1.0 - x * x / 2.25, 0.0, 1.0);
	float jag = (ruido(vec2(x * 2.3 + semilla, 0.7)).b - 0.5) * 0.07;
	float width = 0.085 * taper * (0.35 + ruido(vec2(x * 0.6, semilla + 0.2)).r);
	float d = abs(o_pos.z - path(x) - jag);
	// Two side cracks forking off the main one.
	for (int i = 0; i < 2; i++) {
		float x0 = -0.7 + float(i) * 1.1 + semilla * 0.4;
		float k = x - x0;
		if (k > 0.0 && k < 0.6) {
			float side = i == 0 ? 1.0 : -1.0;
			float z = path(x0) + side * k * (0.55 + semilla * 0.4) + jag * 1.6;
			float bd = abs(o_pos.z - z) + width * 0.3 + k * 0.05;
			d = min(d, bd);
		}
	}
	float crevice = 1.0 - smoothstep(width * 0.85, width * 1.15, d);
	// The seam sits below the floor: it shifts against the view, so the crack reads as deep.
	vec2 shift = o_view.xz / max(abs(o_view.y), 0.35) * 0.05;
	float seam_d = abs(o_pos.z + shift.y - path(x + shift.x) - jag);
	float seam = exp(-seam_d * seam_d / max(width * width * 0.12, 0.00001)) * taper;
	float pulse = 0.85 + 0.15 * sin(TIME * 1.7 + x * 4.0 + semilla * 6.0);
	float lip = exp(-abs(d - width) * 90.0) * taper;
	float spill = (exp(-d * 9.0) * 0.32 + exp(-d * 3.2) * 0.07) * taper * (1.0 - smoothstep(0.45, 0.7, abs(o_pos.z)));
	vec3 inside = color * 0.05 + color * seam * 3.6 + vec3(1.0, 0.75, 0.95) * seam * seam * 2.0;
	ALBEDO = mix(color * (spill + lip * 0.9), inside, crevice) * pulse;
	ALPHA = crevice * 0.96;
}
