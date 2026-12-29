shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Huellas en un MultiMesh (Huellas). COLOR = tinte y fuerza; CUSTOM.r = cuándo se pisó, g = 0 bota, 1 pezuña o pata.

uniform float ahora = 0.0;
uniform float vida = 45.0;

varying vec4 dato;
varying vec4 tono;

void vertex() {
	dato = INSTANCE_CUSTOM;
	tono = COLOR;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0; // +y del UV = talón
	float forma;
	if (dato.g < 0.5) {
		float planta = length((p - vec2(0.0, -0.3)) / vec2(0.55, 0.55));
		float talon = length((p - vec2(0.0, 0.55)) / vec2(0.45, 0.35));
		forma = 1.0 - smoothstep(0.75, 1.0, min(planta, talon));
	} else {
		float aro = length(p / vec2(0.8, 0.9));
		forma = (1.0 - smoothstep(0.8, 1.0, aro)) * smoothstep(0.3, 0.55, aro) * (1.0 - smoothstep(0.35, 0.8, p.y));
	}
	float queda = 1.0 - smoothstep(0.55, 1.0, (ahora - dato.r) / vida);
	ALBEDO = tono.rgb;
	ALPHA = forma * tono.a * queda;
}
