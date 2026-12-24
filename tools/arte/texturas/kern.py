"""Per-pixel kernels (numba). All coordinates in tile units [0,1); everything wraps."""
import numpy as np
from numba import njit

F = dict(fastmath=True, cache=True)


@njit(**F)
def _hash(ix, iy, seed):
	h = (ix * 374761393 + iy * 668265263 + seed * 1442695041) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
	return (h ^ (h >> 16)) & 0xffffff


@njit(**F)
def _rnd(ix, iy, seed):
	return _hash(ix, iy, seed) / 16777216.0


@njit(**F)
def _perlin(x, y, px, py, seed):
	x0 = int(np.floor(x)); y0 = int(np.floor(y))
	fx = x - x0; fy = y - y0
	u = fx * fx * fx * (fx * (fx * 6 - 15) + 10)
	v = fy * fy * fy * (fy * (fy * 6 - 15) + 10)
	r = 0.0
	for j in range(2):
		for i in range(2):
			a = _rnd((x0 + i) % px, (y0 + j) % py, seed) * 6.2831853
			d = np.cos(a) * (fx - i) + np.sin(a) * (fy - j)
			r += d * (u if i else 1 - u) * (v if j else 1 - v)
	return r * 1.5


@njit(**F)
def fbm(n, fx, fy, octaves, gain, seed, wx, wy, ridged):
	out = np.zeros((n, n), np.float32)
	for r in range(n):
		for c in range(n):
			x = (c + 0.5) / n + wx[r, c]; y = (r + 0.5) / n + wy[r, c]
			a = 1.0; s = 0.0; t = 0.0; px = fx; py = fy
			for o in range(octaves):
				v = _perlin(x * px, y * py, px, py, seed + o * 17)
				if ridged:
					v = 1 - 2 * abs(v)
				s += a * v; t += a; a *= gain; px *= 2; py *= 2
			out[r, c] = s / t
	return out


@njit(**F)
def worley(n, gx, gy, jitter, seed, wx, wy):
	"""returns f1, f2 (cell units), exact distance to cell border (tile units), id, dx, dy from seed (tile units)"""
	f1 = np.zeros((n, n), np.float32); f2 = np.zeros((n, n), np.float32)
	edge = np.zeros((n, n), np.float32); ids = np.zeros((n, n), np.int32)
	ox = np.zeros((n, n), np.float32); oy = np.zeros((n, n), np.float32)
	px = np.zeros(25); py = np.zeros(25)
	for r in range(n):
		for c in range(n):
			x = (c + 0.5) / n + wx[r, c]; y = (r + 0.5) / n + wy[r, c]
			cx = int(np.floor(x * gx)); cy = int(np.floor(y * gy))
			b1 = 1e9; b2 = 1e9; bk = 0; bid = 0
			k = 0
			for j in range(-2, 3):
				for i in range(-2, 3):
					ix = (cx + i) % gx; iy = (cy + j) % gy
					sx = (cx + i + 0.5 + (_rnd(ix, iy, seed) - 0.5) * jitter) / gx
					sy = (cy + j + 0.5 + (_rnd(ix, iy, seed + 1) - 0.5) * jitter) / gy
					px[k] = sx - x; py[k] = sy - y
					d = px[k] * px[k] * gx * gx + py[k] * py[k] * gy * gy
					if d < b1:
						b2 = b1; b1 = d; bk = k; bid = iy * gx + ix
					elif d < b2:
						b2 = d
					k += 1
			e = 1e9
			for k in range(25):
				if k == bk:
					continue
				ex = px[k] - px[bk]; ey = py[k] - py[bk]
				l = np.sqrt(ex * ex + ey * ey)
				if l > 1e-6:
					e = min(e, ((px[k] + px[bk]) * ex + (py[k] + py[bk]) * ey) / (2 * l))
			f1[r, c] = np.sqrt(b1); f2[r, c] = np.sqrt(b2); edge[r, c] = e; ids[r, c] = bid
			ox[r, c] = -px[bk]; oy[r, c] = -py[bk]
	return f1, f2, edge, ids, ox, oy


@njit(**F)
def stamp(H, ID, U, V, T, el, wx, wy, chip):
	"""Composite elements by max height. el rows:
	cx cy ang a b radius bevel base height tiltx tilty shape id
	a,b half sizes; shapes: 0 rounded box, 1 ellipse dome, 2 leaf, 3 tapered stick. T = inside distance."""
	n = H.shape[0]
	for e in range(el.shape[0]):
		cx, cy, ang, a, b, rad, bev, base, hh, tx, ty, shp, eid = el[e]
		ca = np.cos(ang); sa = np.sin(ang)
		ex = abs(ca) * a + abs(sa) * b + 0.04; ey = abs(sa) * a + abs(ca) * b + 0.04
		shp = int(shp)
		for r in range(int((cy - ey) * n), int((cy + ey) * n) + 1):
			rr = r % n
			for c in range(int((cx - ex) * n), int((cx + ex) * n) + 1):
				cc = c % n
				dx = (c + 0.5) / n - cx + wx[rr, cc]; dy = (r + 0.5) / n - cy + wy[rr, cc]
				lx = ca * dx + sa * dy; ly = -sa * dx + ca * dy
				if shp == 0:
					qx = abs(lx) - a + rad; qy = abs(ly) - b + rad
					mx = max(qx, 0.0); my = max(qy, 0.0)
					d = np.sqrt(mx * mx + my * my) + min(max(qx, qy), 0.0) - rad
				elif shp == 1:
					d = (np.sqrt((lx / a) ** 2 + (ly / b) ** 2) - 1) * min(a, b)
				elif shp == 2:
					u = lx / a
					w = b * max(1 - u * u, 0.0) * (1 + 0.25 * u)
					d = abs(ly) - w if abs(u) < 1 else (abs(u) - 1) * a + abs(ly)
				else:
					u = min(max(lx / a, -1.0), 1.0)
					d = np.sqrt((lx - u * a) ** 2 + ly * ly) - b * (1 - 0.45 * (u * 0.5 + 0.5))
				d += chip[rr, cc]
				if d >= 0:
					continue
				t = -d
				p = min(t / bev, 1.0) if bev > 0 else 1.0
				z = base + hh * (1 - (1 - p) * (1 - p)) + tx * lx + ty * ly
				if shp == 2:
					# midrib and side veins
					z += hh * 0.25 * (abs(ly) / b) - (hh * 0.3 if abs(ly) < b * 0.07 else 0.0)
				if z > H[rr, cc]:
					H[rr, cc] = z; ID[rr, cc] = int(eid); U[rr, cc] = lx / a; V[rr, cc] = ly / b; T[rr, cc] = t


@njit(**F)
def strokes(n, el, wx, wy):
	"""painterly brush strokes: el rows cx cy ang half_len half_w value alpha; returns canvas in value units"""
	out = np.zeros((n, n), np.float32)
	for e in range(el.shape[0]):
		cx, cy, ang, a, b, val, al = el[e]
		ca = np.cos(ang); sa = np.sin(ang)
		ex = abs(ca) * a + abs(sa) * b; ey = abs(sa) * a + abs(ca) * b
		for r in range(int((cy - ey) * n), int((cy + ey) * n) + 1):
			rr = r % n
			for c in range(int((cx - ex) * n), int((cx + ex) * n) + 1):
				cc = c % n
				dx = (c + 0.5) / n - cx + wx[rr, cc]; dy = (r + 0.5) / n - cy + wy[rr, cc]
				lx = (ca * dx + sa * dy) / a; ly = (-sa * dx + ca * dy) / b
				d = lx * lx + ly * ly
				if d < 1:
					k = al * min((1 - d) * 3.0, 1.0) * (0.75 + 0.25 * np.sin(ly * 11 + e))
					out[rr, cc] += (val - out[rr, cc]) * k
	return out


@njit(**F)
def horizon_ao(h, texel, radius_px):
	"""h in meters, texel = meters per pixel"""
	n = h.shape[0]
	out = np.zeros((n, n), np.float32)
	dirs = 8; steps = 6
	for r in range(n):
		for c in range(n):
			occ = 0.0
			jit = _rnd(c, r, 5) * 0.785
			for d in range(dirs):
				a = d * 6.2831853 / dirs + jit
				ca = np.cos(a); sa = np.sin(a); m = 0.0
				for s in range(1, steps + 1):
					t = radius_px * (s / steps) ** 2 + 1
					dh = h[int(r + sa * t) % n, int(c + ca * t) % n] - h[r, c]
					if dh > 0:
						sl = dh / (t * texel)
						sn = sl / np.sqrt(1 + sl * sl) * (1 - 0.5 * s / steps)
						m = max(m, sn)
				occ += m
			out[r, c] = 1 - occ / dirs
	return out
