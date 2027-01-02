shader_type spatial;
render_mode cull_disabled;
uniform sampler2D survey : filter_nearest, repeat_disable;
uniform bool show_all = false;
uniform float vertical = 1.5;
varying vec2 at;
void vertex(){
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	at = p.xz;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(p.x,p.y*vertical,p.z,1.)).xyz;
}
void fragment(){
	ivec2 q = ivec2(floor((at+vec2(4096.,3328.))/4.));
	if (!show_all) {
		if (any(lessThan(q,ivec2(0))) || any(greaterThanEqual(q,ivec2(2048)))) discard;
		int b = int(round(texelFetch(survey,ivec2(q.x>>2,q.y),0).r*255.));
		if (((b>>((q.x&3)*2))&3)!=2) discard;
	}
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.94;
}
