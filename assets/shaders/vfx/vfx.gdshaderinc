// Shared noise for VFX. ruido_rgba: 4 independent tileable noises.
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;

// Nada pegado al ojo tapa la pantalla: se desvanece por debajo de 0,6 m.
float near_fade(float depth) { return smoothstep(0.3, 0.6, depth); }
vec4 nz(vec2 uv) { return texture(noise_tex, uv); }
// Object-space 3D noise without UV seams (two planar lookups).
float nz3(vec3 p) { return texture(noise_tex, p.xy + p.z * 0.37).r * 0.5 + texture(noise_tex, p.zy - p.x * 0.29).g * 0.5; }
// dark -> mid -> core ramp; keeps saturation in the middle so glow never washes to white.
vec3 ramp3(vec3 dark, vec3 mid, vec3 core, float t) {
	return t < 0.55 ? mix(dark, mid, smoothstep(0.0, 0.55, t)) : mix(mid, core, smoothstep(0.55, 1.0, t));
}
