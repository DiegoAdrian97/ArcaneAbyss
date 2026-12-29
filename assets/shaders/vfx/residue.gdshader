shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
uniform int family;
instance uniform float elapsed = 0.0;
uniform vec3 mid : source_color;
uniform vec3 core : source_color;
varying float opacity;
varying vec3 tint;

void vertex() {
	float t = clamp(elapsed, 0.0, 1.0);
	float seed = float(INSTANCE_ID) + 1.0;
	float u = fract(seed * 0.618034);
	float a = seed * 2.39996;
	float k = t * (2.0 - t);
	vec3 dir = vec3(cos(a), sin(a), 0.0);
	vec3 offset = dir * k * (0.3 + u);
	vec3 size = vec3(0.034, 0.034, 0.08);
	tint = mix(mid, core, u);
	if (family == 0) { // brasas
		offset.y += t * 1.2;
		offset.x += 0.12 * sin(seed + t*6.0);
	} else if (family == 1 || family == 2) { // cristal o chispa radial
		size = family == 1 ? vec3(0.05,0.05,0.24) : vec3(0.012,0.012,0.23);
		offset.y -= t*t*0.55;
	} else if (family == 3) { // burbujas
		offset = vec3(cos(a)*0.55, t*(u+0.5), sin(a)*0.55);
		size = vec3(0.04 + u*0.09);
	} else if (family == 4 || family == 5) { // gravedad y sombras
		a += t*4.0;
		offset = vec3(cos(a), u-0.5, sin(a)) * (1.0 - t*0.9);
		if (family == 5) { tint *= 0.08; size *= 2.6; }
	} else if (family == 6) { // hojas y flor
		offset = vec3(dir.xy,0.0) * (int(INSTANCE_ID) < 6 ? 0.22 : 0.9) * k;
		size = vec3(0.08,0.025,0.19);
		tint = int(INSTANCE_ID) < 6 ? vec3(1.0,0.64,0.32) : vec3(0.13,0.68,0.12);
	} else { // gotas
		offset = vec3(dir.xy*0.38*k, k*(0.4+u));
		offset.y -= t*t*0.8;
		size = vec3(0.032,0.032,0.12);
	}
	vec3 v = VERTEX * size;
	if (family != 7) { v = vec3(v.z*cos(a)-v.x*sin(a), v.z*sin(a)+v.x*cos(a), v.y); }
	VERTEX = offset + v;
	opacity = (1.0-smoothstep(0.48,1.0,t))*smoothstep(0.0,0.07,t);
}
void fragment() {
	ALBEDO = tint;
	ALPHA = opacity * (family == 3 ? 0.28 + 0.7*pow(1.0-abs(dot(normalize(NORMAL),VIEW)),2.0) : 0.92);
}
