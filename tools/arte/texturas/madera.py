"""Wood and roofing sets."""
import numpy as np
import kern
from lib import *
from piedra import blocks, rows_layout, cracks, pits, S


def grain(t, ids, knots, dens=30.0, along=2):
	"""vertical wood grain flowing around knots. returns (latewood 0..1, fibers -1..1, knot mask, knot rings, cracks)"""
	n = t.n
	yy, xx = (np.mgrid[0:n, 0:n].astype(S) + 0.5) / n
	push = np.zeros((n, n), S); knot = push.copy(); kr = push.copy()
	for _ in range(knots):
		cx, cy = t.rng.random(2)
		rx = t.rng.uniform(0.012, 0.028); ry = rx * t.rng.uniform(1.4, 2.4)
		dx = (xx - cx + 0.5) % 1 - 0.5; dy = (yy - cy + 0.5) % 1 - 0.5
		d = np.sqrt((dx / rx) ** 2 + (dy / ry) ** 2)
		push -= np.sign(dx) * rx * 1.1 * np.exp(-(dx / (rx * 2.2)) ** 2 - (dy / (ry * 2.6)) ** 2)
		m = smooth(1.15, 0.85, d + t.fbm(20, 3) * 0.25).astype(S)
		knot = np.maximum(knot, m); kr += m * np.sin(d * 16).astype(S)
	wx = (push + t.fbm(2, 3, fy=2) * S(0.03) + t.fbm(7, 3, fy=3) * S(0.006) + t.per_id(ids, 0, 1) * S(7.31)).astype(S)
	wy = t.per_id(ids + 11, 0, 1).astype(S)
	wx = wx.astype(S); wy = wy.astype(S)
	g = t.fbm(dens / 3, 3, fy=along, warp=(wx, wy))
	ring = np.sin(xx * 0 + (xx + wx) * 2 * np.pi * dens * 0.62 + g * 7)
	late = (smooth(0.35, 0.95, ring) * smooth(-0.5, 0.2, t.fbm(9, 3, fy=2, warp=(wx, wy)))).astype(S)
	fib = t.fbm(160, 3, fy=7, warp=(wx, wy))
	ck = smooth(0.52, 0.66, t.fbm(44, 4, fy=2, warp=(wx, wy))) * smooth(0.0, 0.3, t.fbm(5, 3, fy=2))
	return late, fib, knot, kr, ck.astype(S)


def paint_wood(t, h, ids, late, fib, knot, kr, ck, v, stone, base='5f4830', alt=('4a3a2c', '6a5440', '54452f'),
		gray=0.35, rough=0.7, value_var=0.13):
	nrm, ao, curv = derive(t, h)
	a = fill(t, base)
	sel = t.per_id(ids, 0, 1)
	for i, c in enumerate(alt):
		a = mix(a, c, ((sel > i / (len(alt) + 1)) & (sel < (i + 1) / (len(alt) + 1))).astype(S))
	a = shade(a, t.per_id(ids + 5) * value_var - v * 0.07)
	a = mix(a, a * 0.62, late)
	a = shade(a, fib * 0.16)
	a = mix(a, '746c60', smooth(-0.05, 0.55, t.fbm(3, 5)) * gray)  # weathered patches
	a = mix(a, shade(fill(t, '33241a'), kr * 0.22), knot * 0.92)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.3, cavity=0.6, cav_tint='1f1915', brush=0.05, edge_tint='cbb08c')
	a = mix(a, '241c17', ck * 0.7)
	if stone is not None:
		a = np.where(stone[..., None] > 0, a, col('1f1a16'))
	rg = rough + late * -0.08 + t.fbm(7, 3) * 0.1 - wear * 0.18 + cav * 0.15
	return a, nrm, ao, rg


def wood_height(late, fib, knot, kr, ck):
	return late * S(0.0018) + fib * S(0.0011) - ck * S(0.005) + knot * S(0.0015) + kr * S(0.0005)


def nail(t, h, pts, rad=0.014):
	n = t.n
	yy, xx = (np.mgrid[0:n, 0:n].astype(S) + 0.5) / n
	m = np.zeros((n, n), S); dome = m.copy()
	for cx, cy in pts:
		d = np.sqrt(((xx - cx + 0.5) % 1 - 0.5) ** 2 + ((yy - cy + 0.5) % 1 - 0.5) ** 2) * t.size / rad
		k = d < 1
		m[k] = 1; dome[k] = np.sqrt(1 - d[k] ** 2)
	return np.where(m > 0, h + 0.002 + dome * S(0.006), h).astype(S), m


def madera_tabla(t):
	r, s = t.rng, t.size
	n = 7
	ws = 1 + r.uniform(-0.22, 0.22, n); ws /= ws.sum()
	layout, nails, x = [], [], 0.0
	for w in ws:
		y = r.random()
		cuts = [0.55 + r.uniform(-0.1, 0.1), 0.45] if r.random() < 0.55 else [1.0]
		for L in cuts:
			L = L / sum(cuts)
			layout.append((x + w / 2, y + L / 2, w / 2, L / 2))
			for yy in (y + 0.028, y + L - 0.028):
				nails.append(((x + w * 0.27 + r.uniform(-0.006, 0.006)) % 1, yy % 1))
				nails.append(((x + w * 0.73 + r.uniform(-0.006, 0.006)) % 1, yy % 1))
			y += L
		x += w
	m = blocks(t, layout, gap=0.004, bevel=0.015, height=0.014, tilt=0.006, rad=0.006, chip=0.003, ang=0.004, jit=0.004)
	late, fib, knot, kr, ck = grain(t, m['id'], 9)
	stone = (m['id'] >= 0).astype(S)
	end = smooth(0.93, 1.0, np.abs(m['v'])) * smooth(0.0, 0.4, t.fbm(40, 2, fy=4))
	ck = np.maximum(ck, end * stone).astype(S)
	h = np.where(stone > 0, m['H'] + wood_height(late, fib, knot, kr, ck) + t.fbm(4, 4, fy=2) * S(0.005), -0.02).astype(S)
	h, nm = nail(t, h, nails, 0.012)
	a, nrm, ao, rg = paint_wood(t, h, m['id'], late, fib, knot, kr, ck, m['v'], stone)
	rust = smooth(-0.2, 0.3, t.fbm(60, 3))
	a = mix(a, mix(fill(t, '4a4b50'), '5c3d28', rust), nm)
	rg = np.where(nm > 0, 0.45 + rust * 0.35, rg)
	finish(t, a, nrm, ao, rg, b=(nm * (1 - rust * 0.8)).astype(S))


def madera_viga(t):
	"""hewn beam: splits run only along the grain; no plate-like facets"""
	n = t.n
	ids = np.zeros((n, n), np.int32)
	late, fib, knot, kr, ck = grain(t, ids, 5, dens=22)
	# long thin fissures: strokes aligned with the grain, bent by the same low warp
	w = t.warp(3, 0.012, 3)
	el = []
	for _ in range(46):
		el.append((t.rng.random(), t.rng.random(), np.pi / 2 + t.rng.normal(0, 0.012), t.rng.uniform(0.04, 0.2),
			t.rng.uniform(0.0016, 0.0042), 1.0, 1.0))
	split = np.clip(kern.strokes(n, np.array(el), w[0], w[1]), 0, 1)
	ck = np.maximum(ck * S(0.6), split).astype(S)
	# splintered lips beside each split and shallow adze scoops
	lip = np.clip(blur(split, n / 300) * 2 - split * 2, 0, 1)
	adze = blur(t.strokes(170, 0.07, 0.035, np.pi / 2, 0.08, 1.0), n / 300)
	h = (adze * S(0.004) + wood_height(late, fib, knot, kr, ck) - split * S(0.008) + lip * S(0.0015)
		+ t.fbm(5, 4, fy=2) * S(0.006)).astype(S)
	a, nrm, ao, rg = paint_wood(t, h, ids, late, fib, knot, kr, ck, t.z, None, base='55422e', alt=(), gray=0.3, value_var=0)
	finish(t, a, nrm, ao, rg, b=t.z)


def bark_maps(t, gx, gy, warp_amp, depth, furrow):
	w = (t.fbm(5, 4) * S(warp_amp), t.fbm(3, 4) * S(warp_amp * 2))
	_, _, edge, ids, ox, oy = t.worley(gx, gy, 0.95, warp=w)
	inner = edge * t.size - 0.006 + t.fbm(40, 4, fy=12, warp=w) * S(0.012)
	plate = smooth(0.0, furrow, inner)
	ridge = t.fbm(48, 4, fy=5, warp=w, ridged=True)
	layers = t.facets(9, 0.09, warp=w, soft=1 / 200)
	h = (plate * S(depth) + ridge * S(0.006) + layers * plate + t.per_id(ids) * plate * S(0.008) + t.fbm(100, 3, fy=30) * S(0.0015)).astype(S)
	return h, plate, ids, ridge, w


def corteza(t):
	h, plate, ids, ridge, w = bark_maps(t, 9, 3, 0.03, 0.035, 0.035)
	nrm, ao, curv = derive(t, h)
	a = fill(t, '54422f')
	a = shade(a, t.per_id(ids) * 0.14)
	a = mix(a, '6b6254', smooth(-0.1, 0.5, t.fbm(5, 5)) * 0.6 * plate)
	a = shade(a, ridge * 0.14)
	a = mix(a, '2b2119', 1 - plate)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.28, cavity=0.55, cav_tint='1e1914', edge_tint='b9a383', stroke_len=0.03)
	moss = smooth(0.25, 0.55, t.fbm(3, 5) + t.fbm(40, 3) * 0.3) * smooth(0.6, 1.0, ao)
	a = mix(a, mix(fill(t, '3f4a2c'), '64663a', t.fbm(60, 3) * 1.5), moss * 0.8)
	finish(t, a, nrm, ao, 0.86 - wear * 0.14 + moss * 0.08)


def corteza_muerta(t):
	h, plate, ids, ridge, w = bark_maps(t, 7, 2, 0.04, 0.016, 0.02)
	late, fib, knot, kr, ck = grain(t, np.zeros_like(ids), 5, dens=26)
	peel = smooth(-0.02, 0.05, t.fbm(3, 5, fy=2))  # bare sun-bleached wood where bark fell
	bare = (late * S(0.001) + fib * S(0.0015) - ck * S(0.006) - 0.002).astype(S)
	h = (h * (1 - peel) + bare * peel + knot * peel * S(0.003)).astype(S)
	nrm, ao, curv = derive(t, h)
	bark = shade(mix(fill(t, '4b443c'), '5c5348', t.per_id(ids, 0, 1)), ridge * 0.15)
	bark = mix(bark, '28231f', 1 - plate)
	wood = shade(mix(fill(t, '7b7265'), '5f574d', smooth(-0.2, 0.4, t.fbm(4, 4, fy=2))), fib * 0.14 - late * 0.18)
	wood = mix(wood, '3a302a', np.maximum(knot, ck) * 0.85)
	a = mix(bark, wood, peel)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.26, cavity=0.55, edge_tint='bcb2a0')
	finish(t, a, nrm, ao, 0.82 - wear * 0.16 - peel * 0.06)


def teja(t):
	r, s = t.rng, t.size
	rows, per = 8, 6
	el = []
	for j in range(rows):
		off = r.random() / per + (j % 2) * 0.5 / per
		ws = 1 + r.uniform(-0.18, 0.18, per); ws /= ws.sum()
		x = off
		for w in ws:
			cy = (j + 0.5) / rows + r.uniform(-0.009, 0.009)
			# tile is taller than the row so the one above overlaps it; ramp raises the lower edge
			el.append(((x + w / 2) % 1, cy % 1, r.uniform(-0.035, 0.035), w / 2 - 0.0025, 0.78 / rows,
				w * 0.36, 0.012 / s, 0.02 + r.uniform(-0.004, 0.004), 0.008, r.uniform(-0.03, 0.03), 0.34, 0, len(el)))
			x += w
	chip = t.fbm(20, 4) * S(0.004) + np.clip(t.fbm(9, 3) - 0.3, 0, 1) * S(0.04)
	m = t.stamp(el, warp=t.warp(6, 0.004), chip=chip)
	stone = (m['id'] >= 0).astype(S)
	cr = cracks(t, 7, 0.003, 0.2, 0.03) * stone
	h = np.where(stone > 0, m['H'] + t.fbm(14, 4) * S(0.005) + t.fbm(80, 3) * S(0.0012) - cr * S(0.005), -0.04).astype(S)
	nrm, ao, curv = derive(t, h)
	a = fill(t, '56443c')
	sel = t.per_id(m['id'], 0, 1)
	for lo, hi_, c in ((0, .25, '474447'), (.25, .45, '65483a'), (.45, .6, '4c4f4a'), (.6, .72, '6a5848')):
		a = mix(a, c, ((sel > lo) & (sel < hi_)).astype(S))
	a = shade(a, t.per_id(m['id'] + 3) * 0.14 + m['v'] * 0.16 + t.fbm(16, 4) * 0.12)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.3, cavity=0.6, edge_tint='bca591')
	a = mix(a, '2a2321', cr * 0.6)
	moss = smooth(0.2, 0.5, t.fbm(4, 5) + (1 - ao) * 0.7 - 0.2 + t.fbm(50, 3) * 0.3)
	a = mix(a, mix(fill(t, '45502f'), '6b6a3c', t.fbm(60, 3) * 1.5), moss * 0.75)
	a = np.where(stone[..., None] > 0, a, col('221d1b'))
	finish(t, a, nrm, ao, 0.76 - wear * 0.15 + moss * 0.15 + cav * 0.1)


def paja(t):
	r = t.rng
	rows = 6
	el = []
	for k in range(9000):
		j = int(r.integers(rows))
		y = (j + 0.5) / rows + r.uniform(-0.5, 0.5) / rows * 1.15
		u = (y * rows - j)  # 0 = top of the bundle, 1 = tip
		ang = np.pi / 2 + r.normal(0, 0.11)
		el.append((r.random(), y % 1, ang, r.uniform(0.03, 0.065), r.uniform(0.0018, 0.0036), 0, 0.004,
			u * 0.028 + r.uniform(0, 0.012), 0.005, 0.02, 0, 3, k))
	m = t.stamp(el, warp=t.warp(10, 0.006))
	h = np.where(m['id'] >= 0, m['H'], -0.01).astype(S)
	h += t.fbm(5, 4) * S(0.008)
	nrm, ao, curv = derive(t, h)
	a = fill(t, '7e6a43')
	sel = t.per_id(m['id'], 0, 1)
	a = mix(a, '968155', (sel > 0.65).astype(S))
	a = mix(a, '655436', (sel < 0.3).astype(S))
	a = mix(a, '6d695c', smooth(-0.05, 0.5, t.fbm(3, 5)) * 0.6)
	a = shade(a, t.per_id(m['id'] + 9) * 0.14 + m['u'] * 0.1)
	a = shade(a, -smooth(0.6, 0.0, (np.mgrid[0:t.n, 0:t.n][0] / t.n * rows) % 1).astype(S) * 0.22)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.12, cavity=0.75, cav_tint='2a2218', brush=0.04, edge_tint='d0b87c')
	finish(t, a, nrm, ao, 0.82 + cav * 0.1 - wear * 0.1)


SETS = {
	'madera_tabla': (madera_tabla, 2048, 2), 'madera_viga': (madera_viga, 1024, 2), 'corteza': (corteza, 1024, 2),
	'corteza_muerta': (corteza_muerta, 1024, 2), 'teja': (teja, 1024, 2), 'paja': (paja, 1024, 2),
}
