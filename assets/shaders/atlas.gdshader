shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D heights : filter_linear, repeat_disable;
uniform sampler2D satellite : source_color, filter_linear_mipmap, repeat_disable;
uniform float vertical = 1.5;
varying vec3 world_pos;
void vertex(){
	world_pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	UV = (world_pos.xz + vec2(4096.,3328.)) / 8192.;
	vec2 raw = textureLod(heights, UV + vec2(1.5/8192.), 0.).rg;
	VERTEX.y = (dot(raw,vec2(2.55,652.8)) - 40.) * vertical;
	world_pos.y = VERTEX.y;
}
void fragment(){
	vec3 n = normalize(cross(dFdx(world_pos),dFdy(world_pos)));
	n *= sign(n.y);
	float light = clamp(0.68 + 0.42 * dot(n,normalize(vec3(-0.4,0.85,0.35))),0.45,1.1);
	ALBEDO = texture(satellite,UV).rgb * light;
}
