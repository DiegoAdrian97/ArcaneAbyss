shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec2 engraving;
void vertex(){
	engraving = (VERTEX.xy + vec2(.43,.71)*VERTEX.z)*2.6;
}
void fragment(){
	vec3 n = dot(NORMAL,VIEW)>0. ? NORMAL : -NORMAL;
	NORMAL = n;
	float wear = texture(grain,engraving).r;
	float metal = smoothstep(.1,.5,UV.x);
	float jewel = step(.85,UV.x);
	vec3 pigment = pow(COLOR.rgb,vec3(1.85));
	ALBEDO = pigment*(.63+.62*wear);
	METALLIC = mix(.36,.78,metal)*(1.-jewel);
	ROUGHNESS = clamp(.59-.24*metal+.27*(wear-.5),.22,.78);
	EMISSION = pigment*jewel*(.86+.12*sin(TIME*2.2)+.32*wear);
}
