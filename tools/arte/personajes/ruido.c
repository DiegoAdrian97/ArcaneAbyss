// El mismo ruido de geo.vnoise y caras_piel.cells, en C (geo.py lo compila solo si hay gcc; si no, sigue con numpy).
#include <math.h>
#include <stdint.h>

static inline double v3(int64_t x, int64_t y, int64_t z) {
	uint64_t h = ((uint64_t)x * 73856093u) ^ ((uint64_t)y * 19349663u) ^ ((uint64_t)z * 83492791u);
	int64_t s = (int64_t)h;
	s = (int64_t)((uint64_t)(s ^ (s >> 13)) * 1274126177u);
	return (double)((s >> 8) & 0xffff) / 32767.5 - 1.0;
}

void vnoise(const double *p, long n, double *out) {
	for (long k = 0; k < n; k++) {
		int64_t i[3];
		double f[3];
		for (int a = 0; a < 3; a++) {
			double q = p[k * 3 + a], b = floor(q);
			i[a] = (int64_t)b;
			q -= b;
			f[a] = q * q * (3.0 - 2.0 * q);
		}
		double r = 0.0;
		for (int c = 0; c < 8; c++) {
			int o0 = c & 1, o1 = (c >> 1) & 1, o2 = (c >> 2) & 1;
			double w = (o0 ? f[0] : 1.0 - f[0]) * (o1 ? f[1] : 1.0 - f[1]) * (o2 ? f[2] : 1.0 - f[2]);
			r += v3(i[0] + o0, i[1] + o1, i[2] + o2) * w;
		}
		out[k] = r;
	}
}

// Distancia al centro celular más cercano.
void cells(const double *p, long n, double *out) {
	for (long k = 0; k < n; k++) {
		int64_t i[3];
		for (int a = 0; a < 3; a++)
			i[a] = (int64_t)floor(p[k * 3 + a]);
		double best = 9.0;
		for (int c = 0; c < 27; c++) {
			int64_t x = i[0] + c % 3 - 1, y = i[1] + c / 3 % 3 - 1, z = i[2] + c / 9 - 1;
			double a = x + v3(x, y, z) * 0.5 + 0.5 - p[k * 3];
			double b = y + v3(x + 911, y, z) * 0.5 + 0.5 - p[k * 3 + 1];
			double d = z + v3(x, y + 577, z) * 0.5 + 0.5 - p[k * 3 + 2];
			double r = a * a + b * b + d * d;
			if (r < best)
				best = r;
		}
		out[k] = sqrt(best);
	}
}
