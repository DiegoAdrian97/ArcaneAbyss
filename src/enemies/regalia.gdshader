shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float patina : hint_range(-1.0, 1.0) = 0.0;

void fragment(){
	vec3 n = dot(NORMAL,VIEW)>0. ? NORMAL : -NORMAL;
	NORMAL = n;
	float wear = texture(grain, UV2).r;
	float brush = texture(grain, UV2 * vec2(2.0, 12.0)).r;
	float metal = smoothstep(0.1, 0.5, UV.x);
	float jewel = step(0.85, UV.x);
	// El borde grabado conserva su ancho aparente y se atenúa al alejarse.
	float px = max(0.001, fwidth(UV.y));
	float groove = (1.0 - smoothstep(0.018, 0.018 + px, abs(UV.y - 0.155))) * (1.0 - smoothstep(0.06, 0.32, px));
	vec3 pigment = pow(COLOR.rgb, vec3(1.85));
	vec3 tarnish = mix(vec3(0.82, 0.93, 1.08), vec3(1.14, 0.90, 0.74), 0.5 + 0.5 * patina);
	pigment *= mix(vec3(1.0), tarnish, abs(patina) * (1.0 - jewel));
	float polish = clamp(0.62 * wear + 0.38 * brush - 0.07 * patina, 0.0, 1.0);
	ALBEDO = pigment * (0.64 + 0.72 * polish) * (1.0 - 0.56 * groove);
	METALLIC = mix(0.12, 0.84, metal) * (1.0 - jewel);
	ROUGHNESS = clamp(0.73 - 0.33 * metal - 0.38 * (polish - 0.5) + 0.12 * groove, 0.23, 0.86);
	AO = 1.0 - groove * 0.42;
	EMISSION = pigment * jewel * (0.82 + 0.12 * sin(TIME * 2.2 + patina) + 0.35 * wear);
}
