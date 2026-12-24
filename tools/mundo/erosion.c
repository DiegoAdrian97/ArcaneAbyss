// Hydraulic (droplet) + thermal erosion on a square heightmap, 1 sample per metre.
#include <math.h>
#include <stdlib.h>
static unsigned long long s = 0x9E3779B97F4A7C15ULL;
static float rnd(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (float)(s >> 40) / 16777216.0f; }

void hydraulic(float *h, int n, int drops) {
	for (int d = 0; d < drops; d++) {
		float x = rnd() * (n - 3) + 1, y = rnd() * (n - 3) + 1, dx = 0, dy = 0, speed = 1, water = 1, sed = 0;
		for (int step = 0; step < 48; step++) {
			int ix = (int)x, iy = (int)y, i = iy * n + ix;
			float fx = x - ix, fy = y - iy;
			float a = h[i], b = h[i + 1], c = h[i + n], e = h[i + n + 1];
			float gx = (b - a) * (1 - fy) + (e - c) * fy, gy = (c - a) * (1 - fx) + (e - b) * fx;
			float old = a * (1 - fx) * (1 - fy) + b * fx * (1 - fy) + c * (1 - fx) * fy + e * fx * fy;
			dx = dx * 0.08f - gx * 0.92f; dy = dy * 0.08f - gy * 0.92f;
			float l = sqrtf(dx * dx + dy * dy);
			if (l < 1e-6f) break;
			dx /= l; dy /= l; x += dx; y += dy;
			if (x < 1 || y < 1 || x >= n - 2 || y >= n - 2) break;
			int jx = (int)x, jy = (int)y, j = jy * n + jx;
			float gxf = x - jx, gyf = y - jy;
			float nh = h[j] * (1 - gxf) * (1 - gyf) + h[j + 1] * gxf * (1 - gyf) + h[j + n] * (1 - gxf) * gyf + h[j + n + 1] * gxf * gyf;
			float dh = nh - old;
			float cap = fmaxf(-dh, 0.01f) * speed * water * 4.0f;
			float amount;
			if (sed > cap || dh > 0) {
				amount = dh > 0 ? fminf(dh, sed) : (sed - cap) * 0.3f;
				sed -= amount;
			} else {
				amount = -fminf((cap - sed) * 0.3f, -dh);
				sed -= amount;
			}
			h[i] += amount * (1 - fx) * (1 - fy); h[i + 1] += amount * fx * (1 - fy);
			h[i + n] += amount * (1 - fx) * fy; h[i + n + 1] += amount * fx * fy;
			speed = sqrtf(fmaxf(speed * speed - dh * 4.0f, 0.0f));
			water *= 0.98f;
		}
	}
}

void thermal(float *h, int n, int iters, float talus) {
	float *d = calloc((size_t)n * n, sizeof(float));
	for (int it = 0; it < iters; it++) {
		for (int y = 1; y < n - 1; y++)
			for (int x = 1; x < n - 1; x++) {
				int i = y * n + x, o[4] = {i - 1, i + 1, i - n, i + n};
				for (int k = 0; k < 4; k++) {
					float diff = h[i] - h[o[k]] - talus;
					if (diff > 0) { d[i] -= diff * 0.12f; d[o[k]] += diff * 0.12f; }
				}
			}
		for (int i = 0; i < n * n; i++) { h[i] += d[i]; d[i] = 0; }
	}
	free(d);
}
