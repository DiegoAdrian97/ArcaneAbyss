"""VFX sprites and decals. Grayscale shapes are written as RGB=A (works with .r or .a)."""
import math
import os
import subprocess
import tempfile
import numpy as np
import cv2
import cairocffi as cairo
import kern
from lib import *

S = np.float32


def save(name, rgb, a=None, **imp):
	"""rgb: HxW or HxWx3; a: HxW (defaults to rgb)"""
	if rgb.ndim == 2:
		a = rgb if a is None else a
		rgb = np.dstack([rgb] * 3)
	p = os.path.join(VFX, name + '.png')
	save_png(p, np.dstack([rgb, a]))
	write_import(p, hq=True, **imp)


def grid(n):
	y, x = (np.mgrid[0:n, 0:n].astype(S) + 0.5) / n * 2 - 1
	return x, y


def window(n, inner=0.78):
	x, y = grid(n)
	return smooth(1.0, inner, np.maximum(np.abs(x), np.abs(y))).astype(S)


def noise(t, f, oct=5, **kw):
	return t.fbm(f, oct, **kw)


def llama(t):
	with tempfile.TemporaryDirectory() as d:
		exe = os.path.join(d, 'llama')
		src = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'llama.c')
		subprocess.run(['gcc', '-O3', '-march=native', '-ffast-math', src, '-o', exe, '-lm'], check=True)
		raw = np.frombuffer(subprocess.run([exe], capture_output=True, check=True).stdout, S)
	fr = raw.reshape(-1, 2, 256, 256)
	k = len(fr) - 64
	loop = fr[:64].copy()
	for i in range(k):  # cross-dissolve the tail into the head so frame 63 -> 0 is seamless
		w = smooth(0, 1, (i + 1) / (k + 1))
		loop[i] = fr[64 + i] * (1 - w) + fr[i] * w
	heat = loop[:, 0]
	ys, xs = np.nonzero(heat.max(0) > 0.08)
	top, bot = ys.min(), ys.max()
	half = max(bot - top, xs.max() - xs.min()) * 0.56
	cy, cx = (top + bot) / 2, 128.0
	M = np.float32([[118 / half, 0, 128 - cx * 118 / half], [0, 118 / half, 128 - cy * 118 / half]])
	atlas_c = np.zeros((2048, 2048), S); atlas_a = atlas_c.copy()
	win = window(256, 0.8)
	for i in range(64):
		h = cv2.warpAffine(heat[i], M, (256, 256), flags=cv2.INTER_CUBIC)
		h = np.clip(h + (h - blur(h, 2.0)) * 0.8, 0, None)  # crisper licks
		alpha = smooth(0.05, 0.42, h) * win
		lum = np.clip(smooth(0.05, 1.0, h) ** 0.8, 0, 1) * win
		r, c = divmod(i, 8)
		atlas_c[r * 256:r * 256 + 256, c * 256:c * 256 + 256] = lum
		atlas_a[r * 256:r * 256 + 256, c * 256:c * 256 + 256] = alpha
	save('llama', atlas_c, atlas_a)


def humo(t):
	n = 256
	rgb = np.zeros((1024, 1024), S); al = rgb.copy()
	x, y = grid(n)
	r = t.rng
	for k in range(16):
		sub = Tex('humo%d' % k, n, 1)
		w = (noise(sub, 4) * S(0.07), noise(sub, 4) * S(0.07))
		X = x + w[0] * 2; Y = y + w[1] * 2
		H = np.zeros((n, n), S)
		for i in range(int(r.integers(16, 26))):
			rad = r.uniform(0.14, 0.34)
			ang = r.uniform(0, 6.283); d = math.sqrt(r.random()) * (0.64 - rad)
			z = np.sqrt(np.clip(rad ** 2 - (X - d * math.cos(ang)) ** 2 - (Y - d * math.sin(ang) * 0.85) ** 2, 0, None))
			H = np.maximum(H, z + (z > 0) * r.uniform(0, 0.12))
		fine = noise(sub, 8, 5)
		H = blur(H, 2.5)
		dens = smooth(0.0, 0.2, H + fine * 0.09 - 0.03) * (0.72 + 0.28 * noise(sub, 5))
		gy, gx = np.gradient(blur(H, 3) * n / 2)
		nz = 1 / np.sqrt(1 + gx * gx + gy * gy)
		lit = np.clip((gx * 0.5 + gy * 0.7 + 0.6) * nz, 0, 1)  # light from upper left
		lum = 0.34 + 0.58 * lit + fine * 0.12 - np.clip(blur(H, 12) - H, 0, 1) * 1.2
		win = window(n, 0.7)
		rr, cc = divmod(k, 4)
		rgb[rr * n:(rr + 1) * n, cc * n:(cc + 1) * n] = np.clip(lum, 0.15, 1)
		al[rr * n:(rr + 1) * n, cc * n:(cc + 1) * n] = np.clip(blur(dens.astype(S), 1.2), 0, 1) * win
	save('humo', rgb, al)


def chispa(t):
	x, y = grid(512)
	core = np.exp(-((x / 0.035) ** 2 + (y / 0.42) ** 2) ** 0.8)
	halo = np.exp(-((x / 0.14) ** 2 + (y / 0.6) ** 2)) * 0.35
	cross = np.exp(-((x / 0.3) ** 2 + (y / 0.018) ** 2)) * 0.45
	save('chispa', (np.clip(core + halo + cross, 0, 1) * window(512)).astype(S))


def brillo(t):
	x, y = grid(512)
	r = np.sqrt(x * x + y * y)
	g = np.exp(-(r / 0.12) ** 2) * 0.6 + np.exp(-(r / 0.36) ** 2) * 0.4
	save('brillo', (g * smooth(0.95, 0.5, r)).astype(S))


def polar(t, n=512):
	x, y = grid(n)
	return x, y, np.sqrt(x * x + y * y), np.arctan2(y, x)


def anillo(t):
	x, y, r, a = polar(t)
	w = noise(t, 6)
	d = r - 0.72 + w * 0.025
	ring = np.exp(-(d / 0.018) ** 2) + np.exp(-((d + 0.05) / 0.09) ** 2) * 0.35 * (1 + noise(t, 12))
	save('anillo', (np.clip(ring, 0, 1) * window(512, 0.86)).astype(S))


def estela(t):
	"""u (x) = age: head at the left, fades to the right; v = across the trail"""
	x, y = grid(512)
	u = (x + 1) / 2
	wy = noise(t, 3) * S(0.05)
	fib = noise(t, 3, 4, fy=48, warp=(t.z, wy))
	wid = 0.55 * (1 - u * 0.6)
	v = (y + wy * 3) / wid
	body = np.exp(-v * v * 2.2) * (0.62 + 0.75 * fib)
	core = np.exp(-(v / 0.22) ** 2) * (1 - u) ** 1.5
	g = np.clip(body * (1 - u) ** 1.1 + core, 0, 1) * smooth(0.0, 0.05, u) * smooth(1.0, 0.85, u) * smooth(0.92, 0.65, np.abs(y))
	save('estela', g.astype(S))


class Draw:
	"""cairo canvas in [-1,1] coords, returns coverage array"""
	def __init__(self, n):
		self.s = cairo.ImageSurface(cairo.FORMAT_A8, n, n)
		self.c = c = cairo.Context(self.s)
		c.translate(n / 2, n / 2); c.scale(n / 2, n / 2)
		c.set_line_cap(cairo.LINE_CAP_ROUND); c.set_line_join(cairo.LINE_JOIN_ROUND)
		c.set_source_rgba(1, 1, 1, 1)
		self.n = n

	def line(self, pts, w, alpha=1.0, close=False, fill=False):
		c = self.c
		c.set_source_rgba(1, 1, 1, alpha)
		c.move_to(*pts[0])
		for p in pts[1:]:
			c.line_to(*p)
		if close or fill:
			c.close_path()
		if fill:
			c.fill()
		else:
			c.set_line_width(w); c.stroke()

	def taper(self, pts, w0, w1, alpha=1.0):
		m = len(pts) - 1
		for i in range(m):
			self.line(pts[i:i + 2], w0 + (w1 - w0) * i / max(m - 1, 1), alpha)

	def circle(self, x, y, r, w=0, alpha=1.0):
		c = self.c
		c.set_source_rgba(1, 1, 1, alpha)
		c.new_sub_path(); c.arc(x, y, r, 0, 2 * math.pi)
		if w:
			c.set_line_width(w); c.stroke()
		else:
			c.fill()

	def arc(self, x, y, r, a0, a1, w):
		c = self.c
		c.set_source_rgba(1, 1, 1, 1)
		c.new_sub_path(); c.arc(x, y, r, a0, a1); c.set_line_width(w); c.stroke()

	def array(self):
		self.s.flush()
		a = np.frombuffer(self.s.get_data(), np.uint8).reshape(self.n, self.s.get_stride())[:, :self.n]
		return a.astype(S) / 255


def P(r, a):
	return (r * math.cos(a), r * math.sin(a))


def glow(cov, s1=5, s2=20, k1=0.55, k2=0.35):
	return np.clip(cov + blur(cov, s1) * k1 + blur(cov, s2) * k2, 0, 1)


def bolt(rng, p0, p1, disp, depth=7):
	pts = [np.array(p0, float), np.array(p1, float)]
	for _ in range(depth):
		out = [pts[0]]
		for a, b in zip(pts, pts[1:]):
			d = b - a
			m = (a + b) / 2 + np.array([-d[1], d[0]]) * rng.uniform(-disp, disp)
			out += [m, b]
		pts = out
	return [tuple(p) for p in pts]


def rayo(t):
	d = Draw(512)
	r = t.rng
	main = bolt(r, (0.02, -0.9), (-0.03, 0.9), 0.24)
	d.taper(main, 0.038, 0.016)
	for i in r.choice(range(10, 100), 6, replace=False):
		x, y = main[i]
		side = 1 if r.random() < 0.5 else -1
		br = bolt(r, (x, y), (x + side * r.uniform(0.15, 0.42), min(y + r.uniform(0.12, 0.4), 0.88)), 0.3, 5)
		d.taper(br, 0.016, 0.003, 0.85)
	save('rayo', (glow(d.array(), 6, 22, 0.8, 0.9) * window(512, 0.86)).astype(S))


def esquirla(t):
	"""faceted ice shard, lit per facet"""
	tip, bot = (0.02, -0.86), (-0.04, 0.82)
	ring = [(-0.27, -0.28), (-0.31, 0.3), (0.26, 0.38), (0.3, -0.2)]
	ridge = [(-0.02, -0.34), (0.03, 0.28)]
	L, l0, l1, R0, R1 = ring[0], ring[1], ridge[0], ring[3], ring[2]
	faces = [((tip, L, l1), 0.95), ((tip, l1, R0), 0.62), ((L, l0, ridge[1], l1), 0.72), ((l1, ridge[1], R1, R0), 0.42),
		((l0, bot, ridge[1]), 0.5), ((ridge[1], bot, R1), 0.28)]
	rgb = np.zeros((512, 512), S); al = rgb.copy(); edges = Draw(512)
	for pts, val in faces:
		d = Draw(512); d.line(list(pts), 0, fill=True); m = d.array()
		rgb = rgb * (1 - m) + val * m; al = np.maximum(al, m)
		edges.line(list(pts), 0.012, close=True)
	e = edges.array()
	rgb = np.clip(rgb + noise(t, 9) * 0.1 + noise(t, 3) * 0.1 + blur(e, 1) * 0.45, 0, 1) * (al > 0)
	halo = blur(al, 14) * 0.45
	a = np.clip(np.maximum(al * 0.92, halo), 0, 1)
	save('esquirla', np.where(al > 0.05, np.maximum(rgb, 0.2), 0.75).astype(S), a)


def copo(t):
	d = Draw(512)
	for k in range(6):
		a = k * math.pi / 3 - math.pi / 2
		d.line([(0, 0), P(0.8, a)], 0.045)
		for rr, L in ((0.3, 0.2), (0.5, 0.26), (0.66, 0.14)):
			x, y = P(rr, a)
			for s in (-1, 1):
				dx, dy = P(L, a + s * math.pi / 3.3)
				d.line([(x, y), (x + dx, y + dy)], 0.028)
		d.circle(*P(0.8, a), 0.035)
	d.line([P(0.17, k * math.pi / 3) for k in range(6)], 0.03, close=True)
	d.circle(0, 0, 0.07)
	save('copo', glow(d.array(), 4, 16, 0.5, 0.35).astype(S))


def crack_tree(d, rng, p, ang, length, w, depth):
	pts = [p]
	steps = int(length / 0.045) + 1
	for i in range(steps):
		ang += rng.uniform(-0.55, 0.55)
		p = (p[0] + math.cos(ang) * 0.045, p[1] + math.sin(ang) * 0.045)
		if p[0] ** 2 + p[1] ** 2 > 0.8:
			break
		pts.append(p)
		if depth and rng.random() < 0.2:
			crack_tree(d, rng, p, ang + rng.choice([-1, 1]) * rng.uniform(0.6, 1.2), length * 0.4, w * (1 - i / steps) * 0.6, depth - 1)
	if len(pts) > 1:
		d.taper(pts, w, 0.002)


def grieta(t):
	d = Draw(512)
	for k in range(7):
		crack_tree(d, t.rng, (0, 0), k * 2 * math.pi / 7 + t.rng.uniform(-0.3, 0.3), t.rng.uniform(0.45, 0.95), 0.045, 2)
	for i in range(1, len(rr := [0.16, 0.33])):
		for k in range(7):
			if t.rng.random() < 0.7:
				d.taper(bolt(t.rng, P(rr[i], k * 0.9), P(rr[i] * 1.05, k * 0.9 + 0.7), 0.2, 4), 0.012, 0.004)
	c = d.array()
	save('grieta', np.clip(c + blur(c, 7) * 0.7, 0, 1).astype(S))


def alma(t):
	x, y = grid(512)
	wx = noise(t, 3) * S(0.16); wy = noise(t, 3) * S(0.16)
	rise = smooth(0.35, -0.8, y)  # tail goes up
	X = x + wx * (0.3 + rise * 1.6) + np.sin(y * 5) * 0.12 * rise
	Y = y + wy * 0.5
	head = np.exp(-((X / 0.26) ** 2 + ((Y - 0.32) / 0.26) ** 2) ** 1.4)
	tail = np.exp(-(X / (0.24 * (1 - rise * 0.75) + 0.02)) ** 2) * smooth(0.45, 0.25, Y) * smooth(-0.85, -0.1, Y)
	streak = 0.75 + 0.7 * noise(t, 9, 4, fy=3, warp=(wx, wy))
	g = np.clip(head + tail * 0.75 * streak, 0, 1)
	g = np.clip(g + blur(g.astype(S), 18) * 0.4, 0, 1)
	eyes = sum(np.exp(-(((x - sx) / 0.045) ** 2 + ((y - 0.3) / 0.07) ** 2)) for sx in (-0.09, 0.09))
	save('alma', ((g * (1 - eyes * 0.75)) * window(512, 0.8)).astype(S))


def polvo(t):
	x, y, r, a = polar(t)
	w = (noise(t, 4) * S(0.1), noise(t, 4) * S(0.1))
	body = smooth(0.85, 0.05, r + noise(t, 4, 6, warp=w) * 0.5)
	grains = np.zeros((512, 512), S)
	d = Draw(512)
	for _ in range(420):
		px, py = t.rng.normal(0, 0.3, 2)
		if px * px + py * py < 0.6:
			d.circle(px, py, t.rng.uniform(0.003, 0.012), alpha=t.rng.uniform(0.3, 1))
	grains = blur(d.array(), 0.8)
	al = np.clip(body * (0.45 + 0.7 * np.clip(noise(t, 8, 5, warp=w) + 0.3, 0, 1)) * 0.8 + grains * 0.8, 0, 1) * window(512, 0.75)
	rgb = np.clip(0.78 + noise(t, 6) * 0.25 - grains * 0.15, 0, 1)
	save('polvo', rgb.astype(S), al.astype(S))


def quemadura(t):
	x, y, r, a = polar(t)
	w = (noise(t, 4) * S(0.08), noise(t, 4) * S(0.08))
	edge = r + noise(t, 5, 6, warp=w) * 0.34 + noise(t, 3, 3) * 0.12
	rays = noise(t, 3, 4, warp=w)
	body = smooth(0.78, 0.3, edge)
	soot = smooth(0.95, 0.5, edge - rays * 0.25) * 0.55
	al = np.clip(np.maximum(body * (0.82 + noise(t, 16) * 0.3), soot), 0, 0.96) * window(512, 0.82)
	v = 0.09 + 0.12 * smooth(0.3, 0.75, edge) + noise(t, 24) * 0.05
	rgb = np.dstack([v * 1.15, v * 0.98, v * 0.9])
	ash = smooth(0.15, 0.5, noise(t, 14, 5)) * smooth(0.55, 0.2, edge)
	rgb = mix(rgb.astype(S), '57524d', ash * 0.7)
	save('quemadura', np.clip(rgb, 0, 1), al.astype(S))


def fern(d, rng, p, ang, L, w, depth):
	seg = max(int(L / 0.04), 2)
	bend = rng.uniform(-0.09, 0.09)
	x, y = p
	for i in range(seg):
		ang += bend
		nx, ny = x + math.cos(ang) * L / seg, y + math.sin(ang) * L / seg
		d.line([(x, y), (nx, ny)], w * (1 - i / seg * 0.8), 0.9)
		x, y = nx, ny
		if depth and i < seg - 1:
			for s in (-1, 1):
				fern(d, rng, (x, y), ang + s * 0.95, L * (1 - i / seg) * 0.42, w * 0.6, depth - 1)


def escarcha(t):
	"""frost creeping inwards from the rim, clear centre"""
	d = Draw(512)
	r = t.rng
	for k in range(46):
		a = k * 2 * math.pi / 46 + r.uniform(-0.1, 0.1)
		fern(d, r, P(r.uniform(0.82, 0.9), a), a + math.pi + r.uniform(-0.7, 0.7), r.uniform(0.18, 0.5), 0.014, 2)
	c = d.array()
	x, y, rad, ang = polar(t)
	haze = smooth(0.45, 0.82, rad + noise(t, 6, 5) * 0.2) * (0.3 + 0.25 * noise(t, 24, 4))
	g = np.clip(c * 0.95 + blur(c, 5) * 0.5 + haze, 0, 1) * smooth(0.97, 0.84, rad)
	save('escarcha', g.astype(S))


def salpicadura(t):
	x, y, r, a = polar(t)
	d = Draw(512)
	rg = t.rng
	for _ in range(26):
		ang = rg.uniform(0, 6.283); L = rg.uniform(0.3, 0.72)
		w = rg.uniform(0.02, 0.07)
		d.taper([P(L * 0.2 + (L * 0.8) * i / 6, ang) for i in range(7)], w * 1.5, w * 0.25)
		d.circle(*P(L + rg.uniform(0.02, 0.14), ang + rg.uniform(-0.04, 0.04)), rg.uniform(0.012, 0.038))
	for _ in range(90):
		d.circle(*P(rg.uniform(0.35, 0.88), rg.uniform(0, 6.283)), rg.uniform(0.004, 0.014))
	blob = smooth(0.4, 0.37, r + noise(t, 6, 4) * 0.2)
	c = np.maximum(d.array(), blob).astype(S)
	c = smooth(0.4, 0.6, blur(c, 3.0))  # merge into liquid shapes
	thick = blur(c.astype(S), 9)
	rgb = np.clip(0.5 + 0.35 * thick + noise(t, 10) * 0.1, 0, 1)
	save('salpicadura', rgb.astype(S), (c * window(512, 0.88)).astype(S))


def telarana(t):
	d = Draw(512)
	r = t.rng
	spokes = [k * 2 * math.pi / 15 + r.uniform(-0.12, 0.12) for k in range(15)]
	cx, cy = -0.05, 0.03
	ends = [(cx + math.cos(a) * r.uniform(0.82, 0.92), cy + math.sin(a) * r.uniform(0.82, 0.92)) for a in spokes]
	for e in ends:
		d.line([(cx, cy), e], 0.006, 0.9)
	rad = 0.06
	while rad < 0.78:
		for i in range(15):
			if r.random() < (0.9 if rad < 0.55 else 0.6):
				p0, p1 = [(cx + math.cos(spokes[j % 15]) * rad * r.uniform(0.95, 1.05),
					cy + math.sin(spokes[j % 15]) * rad * r.uniform(0.95, 1.05)) for j in (i, i + 1)]
				mx, my = (p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2
				mid = (cx + (mx - cx) * 0.9, cy + (my - cy) * 0.9 + 0.012)  # sag
				d.c.set_source_rgba(1, 1, 1, r.uniform(0.45, 0.85))
				d.c.move_to(*p0); d.c.curve_to(*mid, *mid, *p1); d.c.set_line_width(0.0042); d.c.stroke()
		rad *= 1.0 + r.uniform(0.11, 0.17)
		rad += 0.022
	c = d.array()
	save('telarana', np.clip(c + blur(c, 3) * 0.35, 0, 1).astype(S))


# ---------------------------------------------------------------- runes: one shape language per element

def glyphs(d, rng, r, count, size, style):
	"""ring of little written characters; style picks the stroke vocabulary"""
	c = d.c
	for k in range(count):
		a = k * 2 * math.pi / count
		c.save(); c.rotate(a); c.translate(0, -r); c.scale(size, size)
		grid_ = [(i * 0.5, j * 0.55) for i in (-1, 0, 1) for j in (-1, 0, 1)]
		for _ in range(int(rng.integers(2, 4))):
			i, j = rng.choice(9, 2, replace=False)
			p, q = grid_[i], grid_[j]
			c.set_source_rgba(1, 1, 1, 1); c.set_line_width(0.17)
			c.move_to(*p)
			if style == 'curve':
				c.curve_to(q[0], p[1], p[0], q[1], *q)
			elif style == 'zig':
				c.line_to((p[0] + q[0]) / 2 + 0.3, (p[1] + q[1]) / 2 - 0.2); c.line_to(*q)
			else:
				c.line_to(*q)
			c.stroke()
		if rng.random() < 0.4:
			c.arc(0, rng.choice([-0.75, 0.75]), 0.11, 0, 7); c.fill()
		c.restore()


def poly(r, n, off=0.0, step=1):
	return [P(r, -math.pi / 2 + off + i * step * 2 * math.pi / n) for i in range(n)]


def rune(t, el):
	d = Draw(1024)
	r = t.rng
	TAU = 2 * math.pi
	if el == 'fuego':  # tongues of flame licking outwards
		for rr, w in ((0.62, 0.012), (0.585, 0.005), (0.3, 0.008)):
			d.circle(0, 0, rr, w)
		for k in range(12):
			a = k * TAU / 12
			big = k % 2 == 0
			h = 0.27 if big else 0.17
			side = [P(0.63 + h * s, a - 0.17 * (1 - s) ** 1.6 + 0.11 * math.sin(s * math.pi * 1.3) * s) for s in np.linspace(0, 1, 16)]
			other = [P(0.63 + h * s, a + 0.17 * (1 - s) ** 1.6 + 0.11 * math.sin(s * math.pi * 1.3) * s) for s in np.linspace(0, 1, 16)]
			d.line(side, 0.014); d.line(other, 0.014)
			if big:
				d.line([P(0.65 + h * 0.6 * s, a + 0.05 * math.sin(s * 3.5)) for s in np.linspace(0, 1, 10)], 0.008)
		d.line(poly(0.585, 3), 0.01, close=True)
		d.line(poly(0.3, 3, math.pi), 0.008, close=True)
		for s in (-1, 1):
			d.taper([(s * 0.13 * math.sin(u * 2.9) + 0.02 * s, 0.15 - u * 0.36) for u in np.linspace(0, 1, 20)], 0.022, 0.003)
		d.taper([(0.035 * math.sin(u * 5), 0.14 - u * 0.24) for u in np.linspace(0, 1, 16)], 0.016, 0.002)
		glyphs(d, r, 0.45, 18, 0.042, 'curve')
	elif el == 'hielo':  # faceted six-fold crystal
		for k in range(6):
			a = k * TAU / 6 - math.pi / 2
			d.line([P(0.12, a), P(0.9, a)], 0.012)
			for rr, L in ((0.5, 0.13), (0.68, 0.17), (0.8, 0.08)):
				x, y = P(rr, a)
				for s in (-1, 1):
					dx, dy = P(L, a + s * math.pi / 4)
					d.line([(x, y), (x + dx, y + dy)], 0.008)
			d.line([P(0.9, a), P(0.83, a + 0.05), P(0.76, a), P(0.83, a - 0.05)], 0.008, close=True)
			b = a + TAU / 12
			d.line([P(0.62, b), P(0.74, b + 0.06), P(0.94, b), P(0.74, b - 0.06)], 0.008, close=True)
			d.line([P(0.62, b), P(0.94, b)], 0.004)
		d.line(poly(0.62, 12), 0.011, close=True); d.line(poly(0.585, 6), 0.005, close=True)
		d.line(poly(0.33, 3), 0.008, close=True); d.line(poly(0.33, 3, math.pi), 0.008, close=True)
		d.line(poly(0.16, 6, math.pi / 6), 0.01, close=True)
		for k in range(6):
			d.line([P(0.16, k * TAU / 6), P(0.33, k * TAU / 6)], 0.005)
		glyphs(d, r, 0.45, 18, 0.04, 'line')
	elif el == 'electricidad':  # broken zigzags
		def zig(r0, amp, n, w):
			d.line([P(r0 + amp * (1 if i % 2 else -1), i * TAU / n) for i in range(n)], w, close=True)
		zig(0.71, 0.028, 48, 0.012)
		d.circle(0, 0, 0.64, 0.006); d.circle(0, 0, 0.34, 0.01)
		for k in range(8):
			a = k * TAU / 8 - math.pi / 2
			d.taper(bolt(r, P(0.74, a), P(0.95, a + 0.05), 0.42, 3), 0.022, 0.004)
			b = a + TAU / 16
			d.line([P(0.79, b - 0.08), P(0.86, b + 0.01), P(0.81, b - 0.01), P(0.9, b + 0.08)], 0.008)
		star = poly(0.63, 8, 0, 3)
		for i in range(8):
			a, b = np.array(star[i]), np.array(star[(i + 1) % 8])
			m = (a + b) / 2; n_ = np.array([-(b - a)[1], (b - a)[0]]) * 0.035
			d.line([tuple(a), tuple(a + (b - a) * 0.45 + n_), tuple(a + (b - a) * 0.55 - n_), tuple(b)], 0.007)
		d.line([(0.06, -0.24), (-0.09, 0.03), (0.01, 0.02), (-0.05, 0.25), (0.11, -0.04), (0.01, -0.03)], 0.012, fill=True)
		glyphs(d, r, 0.47, 16, 0.042, 'zig')
	elif el == 'oscuridad':  # smoke with tendrils, eclipsed eye
		d.circle(0, 0, 0.6, 0.011)
		for i in range(9):
			d.arc(0, 0, 0.55, i * TAU / 9, i * TAU / 9 + 0.5, 0.007)
		for k in range(7):
			a = k * TAU / 7
			for s, L, w in ((1, 1.25, 0.03), (-1, 0.7, 0.016)):
				pts = [P(0.6 + 0.36 * math.sin(min(u, 1) * 2.2) - 0.1 * u ** 3, a + s * u * L * 0.75) for u in np.linspace(0, 1, 30)]
				d.taper(pts, w, 0.002)
				ex, ey = pts[-1]
				d.taper([(ex + 0.05 * (1 - u * 0.7) * math.cos(a + s * (1 + u * 5)) - 0.05 * math.cos(a + s),
					ey + 0.05 * (1 - u * 0.7) * math.sin(a + s * (1 + u * 5)) - 0.05 * math.sin(a + s)) for u in np.linspace(0, 1, 18)], 0.006, 0.001)
		for s in (-1, 1):
			d.line([(x, s * 0.19 * math.cos(x / 0.34 * math.pi / 2)) for x in np.linspace(-0.34, 0.34, 24)], 0.013)
			for i in range(-2, 3):
				x = i * 0.11; y0 = s * 0.19 * math.cos(x / 0.34 * math.pi / 2)
				d.taper([(x * (1 + u * 0.25), y0 + s * u * 0.09) for u in np.linspace(0, 1, 6)], 0.012, 0.002)
		d.circle(0, 0, 0.12, 0.012); d.circle(0, 0, 0.07)
		glyphs(d, r, 0.45, 13, 0.042, 'curve')
	elif el == 'arcano':  # geometry of circles and glyphs
		for rr, w in ((0.93, 0.012), (0.9, 0.004), (0.75, 0.01), (0.6, 0.004), (0.42, 0.011), (0.14, 0.008)):
			d.circle(0, 0, rr, w)
		glyphs(d, r, 0.825, 36, 0.045, 'line')
		glyphs(d, r, 0.51, 20, 0.046, 'curve')
		d.line(poly(0.6, 6, 0, 2), 0.008, close=True); d.line(poly(0.6, 6, math.pi / 3, 2), 0.008, close=True)
		for p in poly(0.6, 6):
			x, y = p
			d.c.save(); d.c.set_operator(cairo.OPERATOR_CLEAR); d.c.arc(x, y, 0.085, 0, 7); d.c.fill(); d.c.restore()
			d.circle(x, y, 0.085, 0.009); d.circle(x, y, 0.025)
		for p in poly(0.21, 6, math.pi / 6):
			d.circle(*p, 0.14, 0.004)
		d.line(poly(0.42, 4), 0.005, close=True); d.line(poly(0.42, 4, math.pi / 4), 0.005, close=True)
		d.circle(0, 0, 0.05)
		for k in range(72):
			d.line([P(0.93, k * TAU / 72), P(0.955 if k % 6 else 0.975, k * TAU / 72)], 0.005)
	else:  # gravity: nested rings, lens, orbiting debris
		for rr, w in ((0.14, 0.0), (0.2, 0.013), (0.27, 0.006), (0.37, 0.005), (0.5, 0.008), (0.66, 0.004), (0.84, 0.012)):
			d.circle(0, 0, rr, w)
		for i, (rx, ry, ang) in enumerate(((0.9, 0.3, 0.3), (0.9, 0.3, 0.3 + TAU / 3), (0.9, 0.3, 0.3 + 2 * TAU / 3))):
			c = d.c
			c.save(); c.rotate(ang); c.scale(1, ry / rx); c.new_sub_path(); c.arc(0, 0, rx, 0, TAU); c.restore()
			c.set_source_rgba(1, 1, 1, 0.8); c.set_line_width(0.006); c.stroke()
			for k in range(5):
				u = r.uniform(0, TAU)
				x, y = rx * math.cos(u), ry * math.sin(u)
				px, py = x * math.cos(ang) - y * math.sin(ang), x * math.sin(ang) + y * math.cos(ang)
				sz = r.uniform(0.014, 0.04)
				d.line([(px + q[0] * r.uniform(0.6, 1.3), py + q[1] * r.uniform(0.6, 1.3)) for q in poly(sz, 5, k)], 0, fill=True)
		for k in range(4):
			a = k * TAU / 4 + math.pi / 4
			for i in range(4):
				d.arc(0, 0, 0.91 - i * 0.075, a - 0.42 + i * 0.09, a + 0.42 - i * 0.09, 0.014 - i * 0.0025)
			d.line([P(0.62, a), P(0.56, a - 0.045), P(0.56, a + 0.045)], 0, fill=True)
		glyphs(d, r, 0.435, 22, 0.034, 'line')
		glyphs(d, r, 0.75, 8, 0.036, 'curve')
	c = d.array()
	g = np.clip(c + blur(c, 6) * 0.55 + blur(c, 26) * 0.35, 0, 1) * window(1024, 0.94)
	save('runa_' + el, g.astype(S))


def ruido_rgba(t):
	def eq(a):
		lo, hi = np.percentile(a, [0.3, 99.7])
		return np.clip((a - lo) / (hi - lo), 0, 1).astype(S)
	r = eq(t.fbm(4, 6, 0.55))
	g = eq(t.worley(12, jitter=1.0)[0])
	b = eq(t.fbm(5, 6, 0.55, warp=t.warp(3, 0.18, 4)))
	w = t.rng.random((512, 512)).astype(S)
	a = w - blur(w, 1.6)
	rank = np.argsort(np.argsort(a, axis=None)).reshape(a.shape).astype(S) / a.size  # flat histogram
	p = os.path.join(VFX, 'ruido_rgba.png')
	save_png(p, np.dstack([r, g, b, rank]))
	write_import(p, hq=True, extra='process/fix_alpha_border=false\n')


SETS = {f.__name__: (f, 512, 1) for f in (humo, llama, chispa, brillo, anillo, estela, esquirla, copo, rayo, grieta, alma,
	polvo, ruido_rgba, quemadura, escarcha, salpicadura, telarana)}
for e in ('fuego', 'hielo', 'electricidad', 'oscuridad', 'arcano', 'gravedad'):
	SETS['runa_' + e] = ((lambda e_: lambda t: rune(t, e_))(e), 1024, 1)


def sheet(out='/home/claude/prev/texturas/vfx.jpg'):
	"""alpha-composited on dark, tinted per element"""
	tint = dict(fuego='ff7a1a', hielo='4fe3ff', electricidad='a56bff', oscuridad='6a1fb0', arcano='ff2fb3', gravedad='3a3cff')
	cells = []
	for name in SETS:
		im = cv2.imread(os.path.join(VFX, name + '.png'), cv2.IMREAD_UNCHANGED)
		if im is None:
			continue
		im = cv2.resize(im, (340, 340), interpolation=cv2.INTER_AREA).astype(S) / 255
		rgb, a = im[..., 2::-1], im[..., 3:]
		if name == 'ruido_rgba':
			q = [cv2.resize(im[..., i], (170, 170)) for i in (2, 1, 0, 3)]
			c = np.dstack([np.vstack([np.hstack(q[:2]), np.hstack(q[2:])])] * 3)
		else:
			if name.startswith('runa_'):
				rgb = rgb * (0.4 + col(tint[name[5:]]))
			bg = np.full((340, 340, 3), 0.16 if name != 'quemadura' else 0.45, S)
			c = bg * (1 - a) + np.clip(rgb, 0, 1) * a
		c = np.ascontiguousarray((np.clip(c, 0, 1) * 255).astype(np.uint8))
		cv2.putText(c, name, (6, 18), 0, 0.55, (255, 255, 0), 1)
		cells.append(c[..., ::-1])
	while len(cells) % 6:
		cells.append(np.zeros_like(cells[0]))
	img = np.vstack([np.hstack(cells[i:i + 6]) for i in range(0, len(cells), 6)])
	s = 1400 / max(img.shape[:2])
	cv2.imwrite(out, cv2.resize(img, None, fx=s, fy=s, interpolation=cv2.INTER_AREA), [cv2.IMWRITE_JPEG_QUALITY, 92])
