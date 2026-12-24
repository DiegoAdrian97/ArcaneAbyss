/* 2D flame: stable-fluids advection with buoyancy, vorticity confinement and fuel combustion.
   Writes FRAMES+BLEND frames of OUT x OUT floats (temperature, soot) to stdout. */
#include <math.h>
#include <stdio.h>
#include <string.h>

#define N 256
#define FRAMES 64
#define BLEND 24

typedef float F[N][N];
static F u, v, T, S, fuel, u0, v0, q, p, dv, w;

static float vnoise(float x, float y, float z) {
	int xi = floorf(x), yi = floorf(y), zi = floorf(z);
	float f[3] = {x - xi, y - yi, z - zi}, r = 0;
	for (int i = 0; i < 3; i++) f[i] = f[i] * f[i] * (3 - 2 * f[i]);
	for (int c = 0; c < 8; c++) {
		unsigned h = (xi + (c & 1)) * 374761393u + (yi + (c >> 1 & 1)) * 668265263u + (zi + (c >> 2)) * 1442695041u;
		h = (h ^ (h >> 13)) * 1274126177u;
		float k = (c & 1 ? f[0] : 1 - f[0]) * (c & 2 ? f[1] : 1 - f[1]) * (c & 4 ? f[2] : 1 - f[2]);
		r += k * ((h >> 16 & 0xffff) / 32767.5f - 1);
	}
	return r;
}

static float sample(F a, float x, float y) {
	x = fminf(fmaxf(x, 0), N - 1.001f); y = fminf(fmaxf(y, 0), N - 1.001f);
	int i = x, j = y; float s = x - i, t = y - j;
	return (a[j][i] * (1 - s) + a[j][i + 1] * s) * (1 - t) + (a[j + 1][i] * (1 - s) + a[j + 1][i + 1] * s) * t;
}

static void advect(F a, F uu, F vv, float dt) {
	for (int j = 0; j < N; j++) for (int i = 0; i < N; i++) q[j][i] = sample(a, i - dt * uu[j][i], j - dt * vv[j][i]);
	memcpy(a, q, sizeof(F));
}

static void project(void) {
	for (int j = 1; j < N - 1; j++) for (int i = 1; i < N - 1; i++)
		dv[j][i] = 0.5f * (u[j][i + 1] - u[j][i - 1] + v[j + 1][i] - v[j - 1][i]);
	for (int it = 0; it < 60; it++) /* SOR, warm started */
		for (int j = 1; j < N - 1; j++) for (int i = 1; i < N - 1; i++)
			p[j][i] += 1.7f * ((p[j][i - 1] + p[j][i + 1] + p[j - 1][i] + p[j + 1][i] - dv[j][i]) * 0.25f - p[j][i]);
	for (int j = 1; j < N - 1; j++) for (int i = 1; i < N - 1; i++) {
		u[j][i] -= 0.5f * (p[j][i + 1] - p[j][i - 1]);
		v[j][i] -= 0.5f * (p[j + 1][i] - p[j - 1][i]);
	}
}

static void step(int n) {
	float tm = n * 0.09f;
	/* y grows downward; source near the bottom */
	for (int j = 0; j < N; j++) for (int i = 0; i < N; i++) {
		float dx = (i - N * 0.5f) / (N * 0.13f), dy = (j - N * 0.82f) / (N * 0.05f);
		float d = dx * dx + dy * dy;
		if (d < 1) {
			float k = (1 - d) * fmaxf(0, 0.55f + 1.5f * vnoise(i * 0.07f, j * 0.07f, tm));
			fuel[j][i] = fmaxf(fuel[j][i], k);
			T[j][i] = fmaxf(T[j][i], k * 0.9f);
		}
	}
	for (int j = 1; j < N - 1; j++) for (int i = 1; i < N - 1; i++)
		w[j][i] = 0.5f * (v[j][i + 1] - v[j][i - 1] - u[j + 1][i] + u[j - 1][i]);
	for (int j = 2; j < N - 2; j++) for (int i = 2; i < N - 2; i++) {
		float gx = fabsf(w[j][i + 1]) - fabsf(w[j][i - 1]), gy = fabsf(w[j + 1][i]) - fabsf(w[j - 1][i]);
		float l = sqrtf(gx * gx + gy * gy) + 1e-5f;
		u[j][i] += 0.28f * gy / l * w[j][i];
		v[j][i] -= 0.28f * gx / l * w[j][i];
		float heat = T[j][i];
		v[j][i] -= 0.19f * heat;
		u[j][i] += heat * 0.22f * vnoise(i * 0.035f, j * 0.035f + tm * 2.2f, tm) - (i - N * 0.5f) * 0.0009f * heat;
		u[j][i] *= 0.985f; v[j][i] *= 0.985f;
	}
	project();
	memcpy(u0, u, sizeof(F)); memcpy(v0, v, sizeof(F));
	advect(u, u0, v0, 1); advect(v, u0, v0, 1);
	project();
	advect(fuel, u, v, 1); advect(T, u, v, 1); advect(S, u, v, 1);
	for (int j = 0; j < N; j++) for (int i = 0; i < N; i++) {
		float burn = fuel[j][i] * 0.11f;
		fuel[j][i] -= burn;
		T[j][i] = fminf(T[j][i] + burn * 1.5f, 1.4f) * 0.955f - 0.0035f;
		if (T[j][i] < 0) T[j][i] = 0;
		S[j][i] = (S[j][i] + burn * 0.4f) * 0.965f;
	}
}

int main(void) {
	int n = 0;
	for (; n < 260; n++) step(n);
	for (int f = 0; f < FRAMES + BLEND; f++) {
		for (int k = 0; k < 3; k++) step(n++);
		fwrite(T, sizeof(F), 1, stdout);
		fwrite(S, sizeof(F), 1, stdout);
	}
	return 0;
}
