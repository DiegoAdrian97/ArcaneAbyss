shader_type spatial;
// Mantas del vacío: las alas suben y bajan (más cuanto más lejos del lomo), cada una a su ritmo.
render_mode cull_back;

uniform sampler2D normal_tex : hint_normal;
uniform sampler2D orm_tex : hint_default_white;

void vertex() {
	float ala = clamp(abs(VERTEX.x) / 3.6, 0.0, 1.0);
	float fase = float(INSTANCE_ID) * 1.7;
	VERTEX.y += sin(TIME * 1.9 + fase - ala * 1.6) * ala * ala * 0.95
		+ sin(TIME * 1.9 + fase - VERTEX.z * 1.3) * max(VERTEX.z - 1.0, 0.0) * 0.07;
}

void fragment() {
	vec3 orm = texture(orm_tex, UV).rgb;
	ALBEDO = vec3(0.06, 0.02, 0.09);
	ROUGHNESS = orm.g;
	AO = orm.r;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	EMISSION = vec3(0.5, 0.18, 0.75) * 0.6;
}
