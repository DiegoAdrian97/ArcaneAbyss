shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D heights : filter_linear, repeat_disable;
uniform sampler2D satellite : source_color, filter_linear_mipmap, repeat_disable;
uniform float vertical = 1.5;
uniform sampler2D levels : filter_nearest, repeat_disable;
uniform sampler2D survey : filter_nearest, repeat_disable;
uniform sampler2D sky_height : filter_linear, repeat_disable;
uniform bool show_all = false;
uniform bool wet = false;
uniform bool sky_layer = false;
uniform vec4 bounds = vec4(-4096.,-3328.,8192.,8192.);
varying vec3 world_pos;
varying float depth_m;
float cell(sampler2D mask, ivec2 p) {
	p = clamp(p, ivec2(0), ivec2(2047));
	int b = int(round(texelFetch(mask, ivec2(p.x >> 2, p.y), 0).r * 255.0));
	return 0.5 * float((b >> ((p.x & 3) * 2)) & 3);
}

float reveal(sampler2D mask, vec2 pos) {
	vec2 q = pos * 0.25 - 0.5;
	ivec2 p = ivec2(floor(q));
	vec2 u = smoothstep(vec2(0.0), vec2(1.0), fract(q));
	return mix(mix(cell(mask, p), cell(mask, p + ivec2(1,0)), u.x),
		mix(cell(mask, p + ivec2(0,1)), cell(mask, p + ivec2(1,1)), u.x), u.y);
}

float hash21(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float cloud(vec2 p) {
	vec2 i = floor(p);
	vec2 t = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(hash21(i), hash21(i + vec2(1,0)), t.x),
		mix(hash21(i + vec2(0,1)), hash21(i + vec2(1,1)), t.x), t.y);
}


void vertex(){
	world_pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	UV = (world_pos.xz + vec2(4096.,3328.)) / 8192.;
	vec2 raw = textureLod(heights, UV + vec2(1.5/8192.), 0.).rg;
	float h = dot(raw,vec2(2.55,652.8)) - 40.;
	depth_m = 0.;
	if (sky_layer) {
		vec2 coord = (world_pos.xz - bounds.xy + 0.5) / (bounds.zw + 1.);
		h = textureLod(sky_height,coord,0.).r;
	} else if (wet && distance(world_pos.xz,vec2(2150.,1450.)) >= 100.) {
		vec2 level = textureLod(levels,(UV * 1024. + 0.5) / 1025.,0.).rg;
		float water_y = dot(level,vec2(2.55,652.8)) - 40.;
		depth_m = max(0.,water_y - h);
		h += depth_m;
	}
	float explored = show_all ? 1. : reveal(survey,UV * 8192.);
	// Hundir el relieve desconocido bajo una cubierta opaca, incluso de perfil.
	float cover = 48. + cloud(world_pos.xz / 140.) * 15.;
	VERTEX.y = mix(cover,h * vertical,smoothstep(0.,0.5,explored));
	world_pos.y = VERTEX.y;
}
void fragment(){
	vec3 n = normalize(cross(dFdx(world_pos),dFdy(world_pos)));
	n *= sign(n.y);
	float light = clamp(0.68 + 0.42 * dot(n,normalize(vec3(-0.4,0.85,0.35))),0.45,1.1);
	vec2 coords = (world_pos.xz - bounds.xy) / bounds.zw;
	if (any(lessThan(coords,vec2(0.))) || any(greaterThan(coords,vec2(1.)))) discard;
	vec3 land = texture(satellite,coords).rgb * light;
	if (depth_m > 0.01) {
		float wave = cloud(world_pos.xz/14. + TIME * vec2(0.09,0.035));
		vec3 water = mix(land,vec3(0.012,0.096,0.135),0.3 + 0.4*smoothstep(0.,12.,depth_m));
		water += vec3(0.06,0.11,0.12) * (wave - 0.34 + 0.7*(1.-smoothstep(0.,1.,depth_m)));
		land = mix(land,water,smoothstep(0.,0.45,depth_m));
	}
	float progress = show_all ? 1. : reveal(survey,UV * 8192.);
	vec2 wind = vec2(0.025,-0.013)*TIME;
	float haze = 0.6*cloud(world_pos.xz/185.+wind)+0.28*cloud(world_pos.xz/63.-wind)+0.12*cloud(world_pos.xz/22.+wind);
	vec3 clouds = mix(vec3(0.012,0.02,0.045),vec3(0.16,0.22,0.33),haze);
	vec3 outline = clouds * 0.65 + vec3(0.05,0.09,0.12)*light;
	ALBEDO = mix(mix(clouds,outline,smoothstep(0.,0.5,progress)),land,smoothstep(0.51,1.,progress));

}
