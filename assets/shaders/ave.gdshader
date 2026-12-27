shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Birds and butterflies in one MultiMesh. UV.x = distance to the body (0..1); INSTANCE_CUSTOM: flap phase, flap amount, folded, beats per second / 16.

uniform float brillo = 0.0;

varying vec3 tono;

void vertex() {
	float wing = UV.x;
	float beat = sin(TIME * INSTANCE_CUSTOM.a * 16.0 * 6.2832 + INSTANCE_CUSTOM.r * 6.2832);
	float angle = mix(beat * 0.95 * INSTANCE_CUSTOM.g + 0.12, -1.0, INSTANCE_CUSTOM.b); // folded, the wings hang along the flanks
	float side = sign(VERTEX.x);
	float reach = abs(VERTEX.x) * mix(1.0, 0.3, INSTANCE_CUSTOM.b * step(0.01, wing));
	VERTEX.x = side * reach * cos(angle * step(0.01, wing));
	VERTEX.y += reach * sin(angle * step(0.01, wing)) * (0.7 + wing * 0.5);
	tono = COLOR.rgb;
}

void fragment() {
	ALBEDO = tono * mix(1.0, 0.7, UV.x);
	EMISSION = tono * brillo;
	ROUGHNESS = 0.9;
	BACKLIGHT = tono * 0.25;
}
