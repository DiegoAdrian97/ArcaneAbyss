shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://assets/shaders/comun.gdshaderinc"
uniform sampler2D albedo_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D normal_tex : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D orm_tex : repeat_enable, filter_linear_mipmap;
void fragment(){
	vec3 surf = texture(albedo_tex,UV).rgb;
	vec3 orm = texture(orm_tex,UV).rgb;
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	float fade = 1.0-smoothstep(8.0,26.0,-VERTEX.z);
	vec3 px = dFdx(VERTEX), py = dFdy(VERTEX);
	vec2 dx = dFdx(UV), dy = dFdy(UV);
	if(fade>0.0 && !IN_SHADOW_PASS){
		vec2 nm = textureGrad(normal_tex,UV,dx,dy).rg;
		n = relieve_normal(n, ejes_uv(px,py,dx,dy,n), nm,fade*0.65);
	}
	NORMAL = n;
	ALBEDO = COLOR.rgb*(0.62+1.5*surf);
	ROUGHNESS = clamp(orm.g-0.12*g_humedad,0.19,0.93);
	AO = orm.r;
	METALLIC = orm.b;
	EMISSION = COLOR.rgb*COLOR.a*1.75;
}
