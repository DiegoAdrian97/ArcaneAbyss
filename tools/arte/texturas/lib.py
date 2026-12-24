"""Shared helpers: noise wrappers, element layouts, map derivation, painting, saving."""
import os
import zlib
import numpy as np
import cv2
import kern

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '../../..'))
PBR = os.path.join(ROOT, 'assets/textures/pbr')
VFX = os.path.join(ROOT, 'assets/textures/vfx')


class Tex:
	"""One texture canvas of n px covering `size` meters."""
	def __init__(self, name, n, size):
		self.name, self.n, self.size = name, n, size
		self.rng = np.random.default_rng(zlib.crc32(name.encode()))
		self.z = np.zeros((n, n), np.float32)

	def seed(self):
		return int(self.rng.integers(1 << 20))

	def fbm(self, f, octaves=4, gain=0.5, fy=None, warp=None, ridged=False):
		wx, wy = warp if warp is not None else (self.z, self.z)
		return kern.fbm(self.n, int(f), int(fy or f), int(octaves), gain, self.seed(), wx, wy, ridged)

	def warp(self, f, amp, octaves=3):
		return (self.fbm(f, octaves) * np.float32(amp), self.fbm(f, octaves) * np.float32(amp))

	def worley(self, gx, gy=None, jitter=0.9, warp=None):
		wx, wy = warp if warp is not None else (self.z, self.z)
		return kern.worley(self.n, int(gx), int(gy or gx), jitter, self.seed(), wx, wy)

	def stamp(self, el, warp=None, chip=None, H=None):
		"""el: list of 13-tuples (see kern.stamp). Returns dict H, id, u, v, t"""
		n = self.n
		wx, wy = warp if warp is not None else (self.z, self.z)
		m = dict(H=np.full((n, n), -1.0, np.float32) if H is None else H.astype(np.float32),
			id=np.full((n, n), -1, np.int32), u=self.z.copy(), v=self.z.copy(), t=self.z.copy())
		kern.stamp(m['H'], m['id'], m['u'], m['v'], m['t'], np.array(el, np.float64), wx, wy,
			self.z if chip is None else chip.astype(np.float32))
		return m

	def strokes(self, count, length, width, angle=0.0, spread=3.15, alpha=0.6, warp=None):
		r = self.rng
		el = np.empty((count, 7))
		el[:, 0] = r.random(count); el[:, 1] = r.random(count)
		el[:, 2] = angle + r.uniform(-spread, spread, count)
		el[:, 3] = length * r.uniform(0.6, 1.4, count); el[:, 4] = width * r.uniform(0.6, 1.4, count)
		el[:, 5] = r.uniform(-1, 1, count); el[:, 6] = alpha
		wx, wy = warp if warp is not None else self.warp(9, width * 0.6)
		return kern.strokes(self.n, el, wx, wy)

	def per_id(self, ids, lo=-1.0, hi=1.0):
		"""stable random value per element id"""
		tab = self.rng.uniform(lo, hi, 1 << 16).astype(np.float32)
		return tab[np.asarray(ids) & 0xffff]

	def facets(self, g, slope, warp=None, soft=1 / 320):
		"""chisel marks: random tilted planes per voronoi cell, height in meters"""
		_, _, edge, ids, ox, oy = self.worley(g, jitter=1.0, warp=warp)
		h = (self.per_id(ids) * ox + self.per_id(ids) * oy) * np.float32(slope * self.size)
		return blur(h, self.n * soft)


def smooth(a, b, x):
	t = np.clip((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)


def blur(a, s):
	if s <= 0.3:
		return a
	p = int(s * 3) + 1
	b = np.pad(a, [(p, p), (p, p)] + [(0, 0)] * (a.ndim - 2), mode='wrap')
	if s > 12:  # wide blurs at quarter resolution
		q = cv2.resize(b, None, fx=0.25, fy=0.25, interpolation=cv2.INTER_AREA)
		q = cv2.GaussianBlur(q, (0, 0), s / 4)
		b = cv2.resize(q, (b.shape[1], b.shape[0]), interpolation=cv2.INTER_LINEAR)
	else:
		b = cv2.GaussianBlur(b, (0, 0), s)
	return b[p:-p, p:-p].astype(np.float32)


def norm(a):
	lo, hi = np.percentile(a[::4, ::4], [1, 99])
	return np.clip((a - lo) / max(hi - lo, 1e-6), 0, 1).astype(np.float32)


def derive(t, h):
	"""h in meters -> normal (GL), ao, curvature (-1..1)"""
	n = t.n
	tx = t.size / n
	h = blur(h.astype(np.float32), 0.6 * n / 1024)
	dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / (2 * tx)
	dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / (2 * tx)
	nv = np.dstack([-dx, dy, np.ones_like(h)])
	nv /= np.linalg.norm(nv, axis=2, keepdims=True)
	k = n / 1024
	ao = kern.horizon_ao(h, tx, 28 * k)
	for s, depth in ((5 * k, 0.006), (30 * k, 0.04)):
		ao *= 1 - 0.35 * np.clip((blur(h, s) - h) / depth, 0, 1)
	c1 = h - blur(h, 3.5 * k)
	c2 = h - blur(h, 10 * k)
	curv = np.clip(c1 / 0.0025 + c2 / 0.012, -1, 1).astype(np.float32)
	return nv.astype(np.float32), np.clip(ao, 0, 1), curv


def col(hexs):
	return np.array([int(hexs[i:i + 2], 16) / 255 for i in (0, 2, 4)], np.float32)


def fill(t, c):
	return np.tile(col(c) if isinstance(c, str) else c, (t.n, t.n, 1))


def mix(a, b, m):
	if isinstance(b, str):
		b = col(b)
	return a + (b - a) * np.clip(m, 0, 1)[..., None].astype(np.float32)


def shade(a, m):
	"""multiply value; m is relative (0 = unchanged)"""
	return a * (1 + m)[..., None].astype(np.float32)


def hue(a, m, warm=(0.06, 0.0, -0.06)):
	"""m>0 warmer, m<0 cooler"""
	return a * (1 + m[..., None] * np.array(warm, np.float32))


def paint(t, a, h, ao, curv, nrm, edge=0.35, cavity=0.55, cav_tint='232026', brush=0.07, patches=0.10,
		light=0.16, edge_tint='c9bda6', stroke_len=0.035):
	"""common hand-painted pass: value patches, brush strokes, worn edges, cavities, baked top light"""
	a = shade(a, t.fbm(3, 4) * patches)
	a = hue(a, t.fbm(2, 3) * 1.2)
	if brush:
		s1 = t.strokes(int(2.2 / (stroke_len * stroke_len * 0.35)), stroke_len, stroke_len * 0.3, -0.7, 0.6)
		s2 = t.strokes(int(0.5 / (stroke_len * stroke_len * 0.04)), stroke_len * 0.35, stroke_len * 0.11, -0.7, 0.9)
		a = shade(a, s1 * brush + s2 * brush * 0.6)
		a = hue(a, blur(s1, 1) * 0.5)
	cav = np.clip((1 - ao) * 1.5 + np.clip(-curv, 0, 1) * 0.6, 0, 1)
	a = mix(a, cav_tint, cav * cavity)
	wear = smooth(0.12, 0.75, curv + t.fbm(24, 3) * 0.35)
	a = mix(a, a * 1.45 + col(edge_tint) * 0.12, wear * edge * 2)
	up = blur(nrm[..., 1], 1.0)
	a = shade(a, np.clip(up, -0.8, 0.8) * light)
	return a, wear, cav


def save_png(path, img):
	q = np.clip(img * 255 + 0.5, 0, 255).astype(np.uint8)
	if q.ndim == 3:
		q = q[..., [2, 1, 0, 3][:q.shape[2]]]
	cv2.imwrite(path, q, [cv2.IMWRITE_PNG_COMPRESSION, 6])


def write_import(path, normal=False, array=False, hq=False, extra=''):
	rel = os.path.relpath(path, ROOT)
	head = '[remap]\n\nimporter="%s"\ntype="%s"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]\n\ncompress/mode=2\n' % (
		('2d_array_texture', 'CompressedTexture2DArray', rel) if array else ('texture', 'CompressedTexture2D', rel))
	body = 'compress/high_quality=%s\nmipmaps/generate=true\n' % str(hq).lower()
	if array:
		body += 'slices/horizontal=1\nslices/vertical=16\n'
	else:
		body += 'compress/normal_map=%d\ndetect_3d/compress_to=0\n' % (1 if normal else 2) + extra
	if not os.path.exists(path + '.import'):  # Godot rewrites it after import
		open(path + '.import', 'w').write(head + body)


def finish(t, albedo, nrm, ao, rough, b=None, lo=0.12, hi=0.65):
	"""b = metal (construction) or height (terrain)"""
	a = np.clip(albedo, lo, hi)
	nm = nrm * 0.5 + 0.5
	orm = np.dstack([ao, np.clip(rough, 0.04, 1), t.z if b is None else b])
	for suf, img in (('albedo', a), ('normal', nm), ('orm', orm)):
		p = os.path.join(PBR, '%s_%s.png' % (t.name, suf))
		save_png(p, img)
		write_import(p, normal=suf == 'normal')
