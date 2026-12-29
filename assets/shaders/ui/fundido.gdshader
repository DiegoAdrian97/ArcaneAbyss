shader_type canvas_item;
// El busto se disuelve abajo y a los costados en vez de cortarse recto.

void fragment() {
	float abajo = smoothstep(1.0, 0.72, UV.y);
	float lados = smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.92, UV.x);
	COLOR.a *= abajo * lados;
}
