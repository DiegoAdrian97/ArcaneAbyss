"""Metals, leather, cloth, bone, wax, obsidian, ice, crystal."""
import numpy as np
import kern
from lib import *
from piedra import cracks, pits, S


def scatter_strokes(t, count, length, width, angle=0.0, spread=3.15):
	"""crisp non-blending scratches (0..1)"""
	r = t.rng
	el = np.column_stack([r.random(count), r.random(count), angle + r.uniform(-spread, spread, count),
		length * r.uniform(0.3, 1.6, count), width * r.uniform(0.6, 1.4, count), np.ones(count), r.uniform(0.3, 1.0, count)])
	w = t.warp(5, 0.006)
	return np.clip(kern.strokes(t.n, el, w[0], w[1]), 0, 1)


def hammered(t, g, depth):
	"""overlapping shallow hammer dents"""
	f1, f2, _, ids, _, _ = t.worley(g, jitter=0.9, warp=t.warp(g, 0.25 / g))
	return (blur(np.minimum(f1, 1.0) ** 2, t.n / 700) * depth * (1 + 0.4 * t.per_id(ids))).astype(S)


def metal(t, base, tarnish, rust_amt, rust_cols, rough, dent_g=9, dent=0.0028, scratch=0.5):
	h = hammered(t, dent_g, dent) + t.fbm(4, 4) * S(0.002) + t.fbm(64, 3) * S(0.00025)
	sc = scatter_strokes(t, 700, 0.028, 0.0011, 0.5, 1.2)
	sc = np.maximum(sc, scatter_strokes(t, 2500, 0.01, 0.0008))
	pt = pits(t, 70, 0.12, 0.34)
	h = (h - sc * S(0.0006 * scratch) - pt * S(0.0014)).astype(S)
	nrm0, ao0, _ = derive(t, h)
	low = np.clip((blur(h, t.n / 90) - h) / 0.0012, 0, 1)
	rust = smooth(0.62, 0.95, t.fbm(3, 6, 0.6) + low * 0.55 + t.fbm(30, 3) * 0.3 + rust_amt - 0.1).astype(S)
	h = h + rust * (0.0008 + t.fbm(90, 3) * S(0.0008))
	nrm, ao, curv = derive(t, h)
	a = fill(t, base)
	a = mix(a, tarnish, smooth(-0.25, 0.4, t.fbm(3, 5, warp=t.warp(4, 0.05))))
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.16, cavity=0.45, cav_tint='1f1e22', brush=0.06, edge_tint=base)
	a = shade(a, sc * 0.22 * scratch - pt * 0.25)
	rc = mix(fill(t, rust_cols[0]), rust_cols[1], t.fbm(24, 4) * 1.6)
	rc = shade(rc, t.fbm(100, 3) * 0.2)
	a = mix(a, rc, rust)
	rg = rough + t.fbm(6, 4) * 0.14 - sc * 0.12 - wear * 0.12 + cav * 0.14
	rg = rg * (1 - rust) + 0.82 * rust
	return a, nrm, ao, rg, (1 - rust).astype(S), h


def hierro(t):
	a, n, ao, r, m, _ = metal(t, '54575e', '3c3e45', 0.05, ('4d3425', '6e4a2e'), 0.48)
	finish(t, a, n, ao, r, b=m)


def bronce(t):
	a, n, ao, r, m, _ = metal(t, '94713f', '5f482c', 0.04, ('3f6355', '6a8a74'), 0.38, dent_g=10, dent=0.0018)
	finish(t, a, n, ao, r, b=m, lo=0.14)


def oro(t):
	a, n, ao, r, m, _ = metal(t, 'a6813a', '7a5a28', -0.2, ('4a3820', '5f4a28'), 0.27, dent_g=7, dent=0.0015, scratch=0.3)
	finish(t, a, n, ao, r, b=m, hi=0.66)


def cuero(t):
	w = t.warp(12, 0.008)
	_, _, e, ids, _, _ = t.worley(64, jitter=1.0, warp=w)
	peb = np.clip(e * t.n / (t.n / 64 * 0.22), 0, 1) ** 0.5
	fold = t.fbm(4, 5, 0.55, warp=t.warp(3, 0.08, 4), ridged=True)
	crease = smooth(0.82, 1.0, fold) * smooth(-0.2, 0.3, t.fbm(3, 3))
	cr = cracks(t, 9, 0.002, 0.15, 0.03)
	h = (peb * S(0.0007) + t.fbm(5, 4) * S(0.006) - crease * S(0.0028) - cr * S(0.001) - pits(t, 90, 0.1, 0.3) * S(0.0006)).astype(S)
	nrm, ao, curv = derive(t, h)
	a = fill(t, '57402e')
	a = mix(a, '3f2d22', smooth(-0.2, 0.45, t.fbm(3, 6)))
	a = shade(a, t.per_id(ids) * 0.05)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.12, cavity=0.55, cav_tint='22170f', brush=0.06)
	scuff = smooth(0.05, 0.5, t.fbm(4, 5) + blur(np.clip(curv, 0, 1), 4) * 0.8 - 0.15)
	a = mix(a, '80644a', scuff * 0.65 * (0.5 + 0.5 * peb))
	a = mix(a, '21160f', np.maximum(crease * 0.6, cr * 0.5))
	finish(t, a, nrm, ao, 0.55 + t.fbm(9, 3) * 0.1 + scuff * 0.14 + cav * 0.14, lo=0.12)


def tela(t):
	n = t.n
	k = 128  # threads per tile
	w = t.warp(6, 0.004)
	yy, xx = (np.mgrid[0:n, 0:n].astype(S) + 0.5) / n
	u = (xx + w[0]) * k; v = (yy + w[1]) * k
	warp_t = np.abs(np.sin(u * np.pi)) ** 0.6; weft_t = np.abs(np.sin(v * np.pi)) ** 0.6
	over = ((np.floor(u) + np.floor(v)) % 2).astype(S)
	th = np.where(over > 0, warp_t * (0.7 + 0.3 * np.sin(v * np.pi % np.pi)), weft_t * (0.7 + 0.3 * np.sin(u * np.pi % np.pi)))
	slub = np.where(over > 0, t.fbm(k, 2, fy=6), t.fbm(6, 2, fy=k))
	folds = t.fbm(3, 3, warp=t.warp(2, 0.1))
	h = (th * S(0.0013) * (1 + slub * 0.8) + folds * S(0.008) + t.fbm(9, 4) * S(0.0015)).astype(S)
	nrm, ao, curv = derive(t, h)
	a = fill(t, '6d665c')
	a = mix(a, '5a554f', smooth(-0.2, 0.4, t.fbm(3, 6)))
	a = shade(a, slub * 0.2 + (th - 0.6) * 0.22 + folds * 0.08)
	a = mix(a, '4c4236', smooth(0.2, 0.6, t.fbm(5, 5)) * 0.5)  # grime
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.05, cavity=0.35, brush=0.04, light=0.08, stroke_len=0.05)
	finish(t, a, nrm, ao, 0.9 + slub * 0.06)


def hueso(t):
	w = t.warp(3, 0.04)
	streak = t.fbm(40, 4, fy=3, warp=w)
	hair = cracks(t, 5, 0.0018, 0.05, 0.04)
	long_ = smooth(0.55, 0.72, t.fbm(26, 4, fy=2, warp=w)) * smooth(0.0, 0.3, t.fbm(4, 3))
	por = np.maximum(pits(t, 80, 0.2, 0.32), pits(t, 34, 0.12, 0.3))
	h = (streak * S(0.0009) + t.fbm(5, 4) * S(0.006) - hair * S(0.0016) - long_ * S(0.003) - por * S(0.0018)).astype(S)
	nrm, ao, curv = derive(t, h)
	a = fill(t, '9f9379')
	a = mix(a, '877456', smooth(-0.15, 0.45, t.fbm(3, 6)))
	a = mix(a, 'a39b8a', smooth(0.0, 0.5, t.fbm(5, 5)) * 0.7)
	a = shade(a, streak * 0.1)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.1, cavity=0.55, cav_tint='4a3a26', brush=0.05)
	a = mix(a, '4f3f2b', np.clip(hair * 0.55 + long_ * 0.7 + por * 0.55, 0, 1))
	finish(t, a, nrm, ao, 0.55 + t.fbm(8, 3) * 0.1 + cav * 0.2)


def cera(t):
	r = t.rng
	el = []
	for i in range(75):  # drips: thin run ending in a bead
		x, y = r.random(2)
		L = r.uniform(0.04, 0.17); wd = r.uniform(0.007, 0.017)
		hh = r.uniform(0.004, 0.009)
		el.append((x, y, np.pi / 2, L, wd * 0.75, wd * 0.75, wd * 1.1, 0.0, hh, 0, 0, 0, 2 * i))
		el.append((x, (y + L) % 1, 0, wd * 1.15, wd * 1.4, 0, wd * 1.2, 0.001, hh * 1.25, 0, 0, 1, 2 * i + 1))
	m = t.stamp(el, warp=t.warp(9, 0.006), H=t.z.copy())
	drip = blur(m['H'], t.n / 350)
	h = (drip + t.fbm(4, 4, fy=2) * S(0.007) + t.fbm(30, 3) * S(0.0004)).astype(S)
	nrm, ao, curv = derive(t, h)
	a = fill(t, 'a3977d')
	a = mix(a, '8f7a58', smooth(-0.1, 0.5, t.fbm(3, 6)))
	a = mix(a, 'a6a08e', smooth(0.001, 0.008, drip) * 0.6)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.06, cavity=0.45, cav_tint='5c4a30', brush=0.035, light=0.1)
	a = mix(a, '4e4538', smooth(0.3, 0.65, t.fbm(8, 5) + cav * 0.4) * 0.4)  # soot
	finish(t, a, nrm, ao, 0.36 + t.fbm(6, 3) * 0.1 + cav * 0.2)


def obsidiana(t):
	w = t.warp(4, 0.05, 4)
	f1, _, edge, ids, ox, oy = t.worley(4, jitter=1.0, warp=w)
	# conchoidal fracture: tilted shallow bowls with concentric ripples
	s = t.size
	planes = (t.per_id(ids) * ox + t.per_id(ids + 3) * oy) * S(0.12 * s)
	bowl = f1 ** 2 * S(0.025)
	rip = np.sin(f1 * 38 + t.fbm(4, 3) * 4) * smooth(0.25, 0.8, f1) * smooth(-0.1, 0.4, t.fbm(5, 3)) * S(0.0012)
	h = (blur(planes + bowl, t.n / 600) + rip + t.fbm(5, 4) * S(0.004) - cracks(t, 9, 0.0025, 0.2, 0.03) * S(0.002)).astype(S)
	nrm, ao, curv = derive(t, h)
	a = fill(t, '232128')
	a = mix(a, '2f2540', smooth(0.0, 0.5, t.fbm(3, 6, warp=w)))
	a = shade(a, t.per_id(ids + 9) * 0.12)
	a = mix(a, '453a55', smooth(0.7, 1.0, 1 - np.abs(t.fbm(5, 5, warp=t.warp(3, 0.1, 5)))) * 0.45)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.12, cavity=0.3, cav_tint='141218', brush=0.04, edge_tint='7a6f92', light=0.1)
	a = shade(a, pits(t, 130, 0.12, 0.25) * 0.5)
	finish(t, a, nrm, ao, 0.13 + smooth(0.1, 0.5, t.fbm(4, 4)) * 0.3 + cav * 0.3 + rip * 30)


def ice_maps(t):
	w = t.warp(5, 0.025, 4)
	deep = cracks(t, 4, 0.02, -0.3, 0.07)
	mid = cracks(t, 6, 0.004, -0.05, 0.04)
	thin = cracks(t, 11, 0.0022, 0.05, 0.025)
	big = t.facets(4, 0.035, warp=w, soft=1 / 200)
	h = (big + t.fbm(4, 5) * S(0.006) - mid * S(0.0015) - thin * S(0.0006)).astype(S)
	nrm, ao, curv = derive(t, h)
	a = fill(t, '6d8a9a')
	a = mix(a, '4a6478', smooth(-0.15, 0.4, t.fbm(3, 6, warp=w)))
	a = mix(a, '35495f', smooth(0.05, 0.55, t.fbm(5, 5, warp=w)) * 0.8)
	a = mix(a, '8fabb6', blur(deep, t.n / 200) * 0.6)
	a = mix(a, '9fb8c0', mid * 0.55 + thin * 0.35)
	bub = np.maximum(pits(t, 60, 0.12, 0.25), pits(t, 120, 0.14, 0.3) * 0.7) * smooth(0.0, 0.4, t.fbm(4, 3))
	a = mix(a, 'a3bcc6', bub * 0.7)
	frost = smooth(0.1, 0.6, t.fbm(6, 6, 0.65) - 0.05)
	a = mix(a, '98a6ac', frost * 0.7)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.1, cavity=0.2, cav_tint='2c3d52', brush=0.035, edge_tint='b8d4dc', light=0.08)
	return a, nrm, ao, 0.08 + frost * 0.5 + t.fbm(60, 3) * frost * 0.15 + mid * 0.2, h


def hielo(t):
	a, n, ao, r, _ = ice_maps(t)
	finish(t, a, n, ao, r)


def cristal(t):
	_, _, e, ids, ox, oy = t.worley(5, 4, 0.95)
	_, _, e2, ids2, ox2, oy2 = t.worley(11, 9, 1.0)
	s = t.size
	big = (t.per_id(ids) * ox + t.per_id(ids + 1) * oy) * S(0.22 * s)
	small = (t.per_id(ids2) * ox2 + t.per_id(ids2 + 1) * oy2) * S(0.07 * s)
	h = (blur(big + small, t.n / 900) + t.fbm(6, 4) * S(0.001)).astype(S)
	nrm, ao, curv = derive(t, h)
	ao = 0.6 + 0.4 * ao
	a = fill(t, '75738a')
	a = mix(a, '565471', smooth(-0.6, 0.6, t.per_id(ids + 4)))
	a = shade(a, t.per_id(ids2 + 5) * 0.12 + oy * 4 * 0.14 + t.fbm(4, 5, warp=t.warp(3, 0.1)) * 0.14)
	a = mix(a, '9b98ae', smooth(0.012, 0.0, e * s / 2) * 0.8 + smooth(0.006, 0.0, e2 * s / 2) * 0.35)
	a = mix(a, '8a7f9e', smooth(0.75, 1.0, 1 - np.abs(t.fbm(4, 5, warp=t.warp(3, 0.12, 5)))) * 0.45)  # inner veils
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.08, cavity=0.15, cav_tint='3a3852', brush=0.025, edge_tint='c4c0d8', light=0.14)
	finish(t, a, nrm, ao, 0.07 + smooth(0.1, 0.5, t.fbm(5, 4)) * 0.22)


SETS = {
	'hierro': (hierro, 1024, 1), 'bronce': (bronce, 1024, 1), 'oro': (oro, 1024, 1), 'cuero': (cuero, 1024, 1),
	'tela': (tela, 1024, 1), 'hueso': (hueso, 1024, 1), 'cera': (cera, 1024, 1), 'obsidiana': (obsidiana, 1024, 2),
	'hielo': (hielo, 1024, 2), 'cristal': (cristal, 1024, 2),
}
