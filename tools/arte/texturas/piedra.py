"""Stone, brick and plaster sets."""
import numpy as np
from lib import *

S = np.float32


def rows_layout(t, nrows, per_row, hvar=0.15, wvar=0.3):
	"""irregular running-bond: returns (cx, cy, halfw, halfh) wrapping in both axes"""
	r = t.rng
	hs = 1 + r.uniform(-hvar, hvar, nrows); hs /= hs.sum()
	y = 0.0; out = []
	off = r.random()
	for i, h in enumerate(hs):
		k = per_row + int(r.integers(0, 2))
		ws = 1 + r.uniform(-wvar, wvar, k); ws /= ws.sum()
		off += 0.5 / per_row + r.uniform(-0.04, 0.04)
		x = off
		for w in ws:
			out.append((x + w / 2, y + h / 2, w / 2, h / 2))
			x += w
		y += h
	return out


def blocks(t, layout, gap, bevel, height, tilt, rad=0.012, chip=0.006, ang=0.018, jit=0.012):
	"""stamp hewn blocks in meters. returns stamp dict, H in meters (-1 = joint)"""
	r, s = t.rng, t.size
	el = []
	for i, (cx, cy, hw, hh) in enumerate(layout):
		el.append((cx % 1, cy % 1, r.uniform(-ang, ang), hw - gap / s * r.uniform(0.6, 1.4), hh - gap / s * r.uniform(0.6, 1.4),
			rad / s * r.uniform(0.5, 2.5), bevel / s * r.uniform(0.7, 1.4), r.uniform(-jit, jit), height,
			r.uniform(-tilt, tilt) * s, r.uniform(-tilt, tilt) * s, 0, i))
	cn = t.fbm(14, 4, 0.55) * S(chip / s) + np.clip(t.fbm(6, 3) - 0.25, 0, 1) * S(chip * 6 / s)
	return t.stamp(el, warp=t.warp(5, 0.006), chip=cn)


def cracks(t, g=4, width=0.0035, keep=0.15, warp=0.035):
	"""sparse crack mask 0..1"""
	_, _, edge, _, _, _ = t.worley(g, jitter=1.0, warp=t.warp(5, warp, 5))
	m = smooth(width / t.size, 0, edge)
	return (m * smooth(keep, keep + 0.25, t.fbm(3, 3))).astype(S)


def pits(t, g, density, rad):
	f1, _, _, ids, _, _ = t.worley(g, jitter=1.0, warp=t.warp(g * 2, 0.35 / g))
	return (smooth(rad, rad * 0.3, f1) * (t.per_id(ids, 0, 1) < density)).astype(S)


def stone_surface(t, m, joint, facet_slope=0.055, facet_g=6, grain=0.0012, crack_amt=0.007, height_of_joint=-0.02):
	"""block relief from stamp dict: facets, lumps, pits, cracks, mortar"""
	stone = (m['id'] >= 0).astype(S)
	fac = t.facets(facet_g, facet_slope, warp=t.warp(6, 0.02)) + t.facets(facet_g * 2 + 3, facet_slope * 0.35, warp=t.warp(8, 0.012))
	cr = cracks(t, keep=0.3)
	pt = pits(t, 46, 0.06, 0.3)
	h = m['H'] + fac + t.fbm(5, 4) * S(0.006) + t.fbm(40, 3) * S(grain) - cr * S(crack_amt) - pt * S(0.004)
	mortar = joint + t.fbm(48, 3) * S(0.003) + t.fbm(10, 3) * S(0.004)
	h = np.where(stone > 0, h, mortar)
	return h.astype(S), stone, cr * stone, pt * stone, mortar


def paint_stone(t, m, h, stone, cr, base='6a6560', alt=('5b5a58', '45474a', '746c60'), joint='39342e',
		moss=0.0, value_var=0.14, rough=0.78, grad=0.12, edge=0.34, tile_h=0.06, **kw):
	nrm, ao, curv = derive(t, h)
	a = fill(t, base)
	sel = t.per_id(m['id'], 0, 1)
	for i, c in enumerate(alt):
		a = mix(a, c, ((sel > i / (len(alt) + 1)) & (sel < (i + 1) / (len(alt) + 1))).astype(S) * 0.85)
	a = shade(a, t.per_id(m['id'] + 7) * value_var)
	a = shade(a, -m['v'] * grad * stone)
	a = shade(a, t.fbm(11, 4) * 0.09)
	a = hue(a, t.fbm(7, 3) * 0.8)
	speck = pits(t, 90, 0.12, 0.28)
	a = shade(a, speck * 0.1)
	a = shade(a, pits(t, 70, 0.1, 0.32) * -0.13)
	a = np.where(stone[..., None] > 0, a, mix(fill(t, joint), '4d473e', t.fbm(30, 3) + 0.3))
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=edge * np.float32(1), **kw)
	a = mix(a, '29262a', cr * 0.55)
	rg = rough + t.fbm(6, 3) * 0.08 - wear * 0.2 + cav * 0.15
	if moss > 0:
		low = smooth(0.02, 0.35, 1 - ao) * 0.6 + (1 - stone) * 0.3 + smooth(0.3, 1.0, m['v']) * 0.25
		mm = smooth(1 - moss, 1.25 - moss, low + t.fbm(4, 4) * 0.8 + t.fbm(40, 3) * 0.3)
		mc = mix(fill(t, '4b5433'), '69683a', t.fbm(28, 3) * 1.4)
		mc = shade(mc, pits(t, 130, 0.7, 0.45) * 0.3 - (1 - ao) * 0.5)
		a = mix(a, mc, mm * 0.92)
		rg = rg * (1 - mm) + 0.93 * mm
		h = h + mm * 0.004
		nrm, ao, curv = derive(t, h)
	return a, nrm, ao, rg, h


def sillar(t):
	m = blocks(t, rows_layout(t, 5, 2, 0.16, 0.35), gap=0.009, bevel=0.028, height=0.03, tilt=0.012)
	h, stone, cr, pt, _ = stone_surface(t, m, -0.004)
	a, n, ao, r, h = paint_stone(t, m, h, stone, cr, moss=0.16)
	finish(t, a, n, ao, r)


def ladrillo_oscuro(t):
	m = blocks(t, rows_layout(t, 12, 4, 0.05, 0.14), gap=0.007, bevel=0.016, height=0.018, tilt=0.008,
		rad=0.008, chip=0.004, ang=0.012, jit=0.006)
	h, stone, cr, pt, _ = stone_surface(t, m, -0.002, facet_slope=0.06, facet_g=14, crack_amt=0.004)
	a, n, ao, r, h = paint_stone(t, m, h, stone, cr, base='4c3d38', alt=('40393a', '57423a', '363236', '4a4542'),
		joint='2d2926', value_var=0.2, moss=0.05, edge_tint='b09a86')
	finish(t, a, n, ao, r)


def tallada(t):
	"""single hewn block surface, no joints"""
	z = t.z
	m = dict(id=np.zeros((t.n, t.n), np.int32), v=z)
	fac = t.facets(4, 0.045, warp=t.warp(5, 0.05), soft=1 / 90) + t.facets(9, 0.022, warp=t.warp(7, 0.025), soft=1 / 160)
	# chisel grooves: short parallel gouges in loose patches
	g = t.strokes(1500, 0.028, 0.0048, -0.75, 0.3, 1.0, warp=t.warp(12, 0.003)) * smooth(-0.25, 0.2, t.fbm(5, 3)).astype(S)
	cr = cracks(t, 3, 0.0028, 0.38, 0.05)
	h = (fac + t.fbm(3, 5) * S(0.012) + t.fbm(36, 4) * S(0.0016) + np.minimum(g, 0) * S(0.0042)
		- cr * S(0.005) - pits(t, 40, 0.14, 0.34) * S(0.004) - pits(t, 90, 0.2, 0.34) * S(0.0018)).astype(S)
	a, n, ao, r, h = paint_stone(t, m, h, np.ones_like(z), cr, base='67635e', alt=(), value_var=0.0, edge=0.3)
	a = mix(a, '595a5c', smooth(0.0, 0.5, t.fbm(3, 4)) * 0.6)
	a = mix(a, '746b5e', smooth(0.05, 0.5, t.fbm(4, 4)) * 0.55)
	finish(t, a, n, ao, r)


def voronoi_stones(t, gx, gy, gap, bevel, height, tilt, warp, jitter=0.85, rounding=0.008, jit=0.012):
	wx, wy = warp
	f1, f2, edge, ids, ox, oy = t.worley(gx, gy, jitter, warp=(wx, wy))
	edge = blur(edge, rounding / t.size * t.n)
	inner = edge * t.size - gap * (1 + 0.6 * t.fbm(5, 3)) + t.fbm(18, 4) * S(0.006) - np.clip(t.fbm(7, 3) - 0.25, 0, 1) * S(0.04)
	stone = inner > 0
	p = np.clip(inner / bevel, 0, 1)
	H = (height * (1 - (1 - p) ** 2) + t.per_id(ids, -jit, jit) + (t.per_id(ids + 3) * ox + t.per_id(ids + 5) * oy) * tilt * t.size)
	v = np.clip(oy * gy * 2, -1, 1)
	return dict(H=np.where(stone, H, -1).astype(S), id=np.where(stone, ids, -1), v=v.astype(S), u=(ox * gx * 2).astype(S), t=inner)


def adoquin_maps(t, moss=0.14):
	m = voronoi_stones(t, 9, 9, 0.01, 0.07, 0.055, 0.045, t.warp(7, 0.014), jitter=0.75, rounding=0.022)
	h, stone, cr, pt, _ = stone_surface(t, m, 0.0, facet_slope=0.04, facet_g=14, crack_amt=0.002)
	return paint_stone(t, m, h, stone, cr, base='615d58', alt=('55565a', '6d665b', '4a4a4c'), joint='38312a',
		moss=moss, value_var=0.16, edge=0.38, grad=0.08)


def adoquin(t):
	a, n, ao, r, _ = adoquin_maps(t)
	finish(t, a, n, ao, r)


def rustica(t):
	m = voronoi_stones(t, 5, 7, 0.016, 0.075, 0.07, 0.07, t.warp(5, 0.028), jitter=0.9, rounding=0.008, jit=0.022)
	h, stone, cr, pt, _ = stone_surface(t, m, -0.004, facet_slope=0.14, facet_g=8)
	a, n, ao, r, h = paint_stone(t, m, h, stone, cr, base='66615b', alt=('585856', '48494b', '72695c', '5f5a50'),
		joint='3d362e', moss=0.15, value_var=0.13)
	finish(t, a, n, ao, r)


def losa(t):
	m = voronoi_stones(t, 3, 4, 0.008, 0.022, 0.022, 0.012, t.warp(6, 0.045, 4), jitter=1.0, rounding=0.01, jit=0.006)
	h, stone, cr, pt, _ = stone_surface(t, m, -0.006, facet_slope=0.022, facet_g=5)
	cr2 = cracks(t, 4, 0.003, 0.22, 0.05) * stone
	h = h - cr2 * S(0.006)
	a, n, ao, r, h = paint_stone(t, m, h, stone, np.maximum(cr, cr2), base='64615d', alt=('5f5f5f', '68635b'),
		joint='302b27', moss=0.1, value_var=0.1, grad=0.03, rough=0.72)
	finish(t, a, n, ao, r)


def roca_maps(t, moss=0.0):
	w = t.warp(4, 0.07, 4)
	s = t.size
	# layered strata: big plates, medium facets, ledges
	big = t.facets(3, 0.17, warp=w, soft=1 / 250) + t.facets(7, 0.08, warp=t.warp(6, 0.035)) + t.facets(19, 0.018, warp=t.warp(10, 0.015))
	_, _, e, ids, _, _ = t.worley(3, 9, 1.0, warp=w)
	ledge = t.per_id(ids) * np.clip(blur(e, t.n / 300) * s / 0.09, 0, 1) * S(0.11)
	cr = cracks(t, 3, 0.016, 0.05, 0.07) + cracks(t, 7, 0.007, 0.3, 0.04)
	h = (big * S(0.8) + ledge + t.fbm(3, 4, 0.5, ridged=True, warp=w) * S(0.05) + t.fbm(40, 3) * S(0.0025)
		- cr * S(0.025) - pits(t, 36, 0.12, 0.35) * S(0.008)).astype(S)
	m = dict(id=np.zeros((t.n, t.n), np.int32), v=t.z)
	a, n, ao, r, h = paint_stone(t, m, h, np.ones_like(t.z), np.clip(cr, 0, 1), base='5e5c59', alt=(), value_var=0,
		moss=moss, edge=0.3)
	strata = t.fbm(2, 4, fy=14, warp=w)
	a = mix(a, '48494c', smooth(0.05, 0.45, strata) * 0.65)
	a = mix(a, '6f675a', smooth(0.05, 0.45, -strata) * 0.55)
	a = mix(a, '7a776a', pits(t, 26, 0.3, 0.45) * smooth(0, 0.4, t.fbm(4, 3)) * 0.35)
	return a, n, ao, r, h


def roca(t):
	a, n, ao, r, _ = roca_maps(t, 0.04)
	finish(t, a, n, ao, r)


def revoque(t):
	s1 = t.strokes(520, 0.085, 0.032, 0.2, 3.1, 0.85, warp=t.warp(8, 0.012))
	peel = smooth(0.34, 0.38, t.fbm(3, 6, 0.55))
	br = blocks(t, rows_layout(t, 14, 5, 0.06, 0.2), gap=0.006, bevel=0.012, height=0.012, tilt=0.006, chip=0.004)
	bstone = (br['id'] >= 0).astype(S)
	cr = cracks(t, 5, 0.0025, 0.0, 0.05) * (1 - peel)
	h = np.where(peel > 0.5, np.where(bstone > 0, br['H'], -0.004) - 0.016, blur(s1, 2) * S(0.0035) + t.fbm(60, 3) * S(0.0008)
		+ t.fbm(4, 4) * S(0.008) - cr * S(0.004)).astype(S)
	nrm, ao, curv = derive(t, h)
	a = fill(t, '878073')
	a = mix(a, '6e675a', smooth(-0.1, 0.5, t.fbm(3, 5)))
	a = mix(a, '958d7c', smooth(0.0, 0.5, t.fbm(5, 4)) * 0.6)
	drip = smooth(0.0, 0.55, t.fbm(22, 4, fy=2)) * smooth(-0.2, 0.3, t.fbm(3, 3))
	a = mix(a, '575044', drip * 0.4)
	bc = mix(fill(t, '5a4a40'), '4a4240', t.per_id(br['id'], 0, 1))
	bc = np.where(bstone[..., None] > 0, bc, col('6b6254'))
	a = np.where(peel[..., None] > 0.5, bc, a)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.22, cavity=0.55)
	a = mix(a, '3c352d', cr * 0.55)
	finish(t, a, nrm, ao, 0.86 + t.fbm(8, 3) * 0.08 - wear * 0.1)


def marmol_aguja(t):
	w = t.warp(3, 0.14, 6)
	v1 = 1 - np.abs(t.fbm(3, 6, 0.55, warp=w))
	v2 = 1 - np.abs(t.fbm(7, 5, 0.55, warp=t.warp(5, 0.08, 5)))
	veins = smooth(0.9, 1.0, v1) * smooth(-0.3, 0.3, t.fbm(4, 3))
	veins2 = smooth(0.93, 1.0, v2) * smooth(-0.1, 0.4, t.fbm(3, 3))
	cr = cracks(t, 3, 0.002, 0.25, 0.05)
	h = (t.fbm(4, 4) * S(0.002) - veins * S(0.0007) - cr * S(0.002) - pits(t, 30, 0.06, 0.3) * S(0.002)).astype(S)
	nrm, ao, curv = derive(t, h)
	a = fill(t, '8b8a90')
	a = mix(a, '6c6d7a', smooth(-0.15, 0.45, t.fbm(2, 6, 0.6, warp=w)))
	a = mix(a, 'a19d99', smooth(0.0, 0.5, t.fbm(3, 5, warp=w)) * 0.8)
	a = mix(a, '4b4c59', veins * 0.75)
	a = mix(a, 'aba79f', veins2 * 0.6)
	a = mix(a, '8d7c62', smooth(0.95, 1.0, v1) * smooth(0.0, 0.4, t.fbm(5, 3)) * 0.7)
	a = shade(a, pits(t, 120, 0.3, 0.35) * 0.08 - pits(t, 100, 0.3, 0.35) * 0.08)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.05, cavity=0.3, brush=0.03, patches=0.07)
	a = mix(a, '35353f', cr * 0.6)
	finish(t, a, nrm, ao, 0.3 + t.fbm(5, 4) * 0.12 + cav * 0.3 + cr * 0.3)


SETS = {
	'piedra_tallada': (tallada, 2048, 2), 'piedra_sillar': (sillar, 2048, 2), 'piedra_rustica': (rustica, 2048, 2),
	'losa': (losa, 2048, 2), 'adoquin': (adoquin, 2048, 2), 'roca': (roca, 2048, 4),
	'ladrillo_oscuro': (ladrillo_oscuro, 2048, 2), 'marmol_aguja': (marmol_aguja, 2048, 2), 'revoque': (revoque, 1024, 2),
}
