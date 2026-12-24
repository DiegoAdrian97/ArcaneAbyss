"""16 terrain layers (B channel = height) and the vertical strips."""
import os
import numpy as np
import cv2
import kern
from lib import *
import piedra
from piedra import cracks, pits, S
from varios import ice_maps

NAMES = ['suelo_bosque', 'pasto_tierra', 'sendero', 'barro', 'ceniza', 'suelo_roca', 'grava', 'suelo_adoquin', 'nieve',
	'hielo_suelo', 'roca_helada', 'musgo', 'roca_volcanica', 'suelo_fungico', 'arena_cristal', 'losa_rota']


def scatter(t, count, a, ratio, shape, base, height, centers=None, spread=0.03, tilt=0.004, bevel=0.6, angle=None,
		ground=None, warp=True, chip=None, rad=0.6):
	"""stamp `count` random elements (sizes in meters) over `ground` (meters)"""
	r, s = t.rng, t.size
	el = []
	for i in range(count):
		if centers is None:
			cx, cy = r.random(2)
		else:
			c = centers[r.integers(len(centers))]
			cx, cy = (c + r.normal(0, spread / s, 2)) % 1
		ha = r.uniform(*a) / s; hb = ha * r.uniform(*ratio)
		ang = r.uniform(0, 6.283) if angle is None else angle + r.normal(0, 0.45)
		el.append((cx, cy, ang, ha, hb, min(ha, hb) * rad, min(ha, hb) * bevel, r.uniform(*base), height * r.uniform(0.7, 1.3),
			r.uniform(-tilt, tilt) * s, r.uniform(-tilt, tilt) * s, shape, i))
	if ground is None:
		ground = np.full((t.n, t.n), -1.0, S)
	return t.stamp(el, warp=t.warp(14, 0.004) if warp else None, chip=chip, H=ground)


def palette(t, ids, colors):
	a = fill(t, colors[0])
	sel = t.per_id(ids, 0, 1)
	for i, c in enumerate(colors[1:], 1):
		a = mix(a, c, ((sel >= i / len(colors)) & (sel < (i + 1) / len(colors))).astype(S))
	return shade(a, t.per_id(ids + 13) * 0.14)


def soil(t, c1='3f352b', c2='53442f', lumps=0.02):
	clod = np.clip(1 - t.worley(34, jitter=1.0, warp=t.warp(20, 0.012))[0], 0, 1)
	h = (t.fbm(5, 5) * S(lumps) + clod ** 2 * S(0.007) + t.fbm(90, 3) * S(0.0015)).astype(S)
	a = mix(fill(t, c1), c2, smooth(-0.25, 0.4, t.fbm(4, 5)))
	a = mix(a, '2c2620', smooth(0.1, 0.55, t.fbm(7, 5)) * 0.7)
	a = shade(a, clod * 0.14 - 0.05)
	return h, a


def over(a, m, colors, t):
	return np.where((m['id'] >= 0)[..., None], colors, a)


def done(t, a, h, rough, edge=0.2, cavity=0.55, moss=None, **kw):
	nrm, ao, curv = derive(t, h)
	kw.setdefault('patches', 0.08)
	kw.setdefault('light', 0.13)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=edge, cavity=cavity, **kw)
	rg = rough + t.fbm(9, 3) * 0.06 - wear * 0.08 + cav * 0.08 if np.isscalar(rough) else rough
	emit(t, a, nrm, ao, rg, h)


def emit(t, a, nrm, ao, rg, h):
	lo, hi = np.percentile(h, [0.5, 99.5])
	finish(t, a, nrm, ao, rg, b=np.clip((h - lo) / max(hi - lo, 1e-5), 0, 1).astype(S))


def suelo_bosque(t):
	h, a = soil(t, '3a3126', '4c3f2d')
	p = scatter(t, 260, (0.008, 0.028), (0.6, 1.0), 1, (0.0, 0.008), 0.014, ground=h)
	a = over(a, p, palette(t, p['id'], ['5b5a58', '6f6a63', '4d4a45']), t)
	lv = scatter(t, 1300, (0.028, 0.058), (0.36, 0.55), 2, (0.004, 0.024), 0.006, ground=p['H'], tilt=0.09, bevel=0.5)
	lc = palette(t, lv['id'], ['5e4527', '6d5230', '4a3a24', '75603a', '4f4a2a', '3d3022', '6a3f25'])
	rib = smooth(0.12, 0.0, np.abs(lv['v'])) + smooth(0.75, 0.98, np.sin((np.abs(lv['v']) * 0.7 - lv['u']) * 17)) * 0.5
	lc = shade(lc, rib * 0.22 + lv['u'] * 0.12 + np.abs(lv['v']) * 0.1 - 0.08)
	a = over(a, lv, lc, t)
	tw = scatter(t, 110, (0.05, 0.16), (0.03, 0.06), 3, (0.02, 0.034), 0.008, ground=lv['H'])
	a = over(a, tw, palette(t, tw['id'], ['4a3a2c', '6a5440', '332a20']), t)
	ms = smooth(0.2, 0.5, t.fbm(4, 5) + t.fbm(50, 3) * 0.35) * (lv['id'] < 0)
	a = mix(a, mix(fill(t, '3e4a28'), '5d6636', t.fbm(80, 3) * 1.5), ms * 0.85)
	done(t, a, tw['H'], 0.88, edge=0.14, cavity=0.6, cav_tint='1d1812', brush=0.04, edge_tint='b59c6e')


def pasto_tierra(t):
	h, a = soil(t)
	r = t.rng
	grass = smooth(-0.18, 0.12, t.fbm(4, 5) + t.fbm(17, 3) * 0.3).astype(S)
	pts = r.random((5000, 2))
	pts = pts[grass[(pts[:, 1] * t.n).astype(int), (pts[:, 0] * t.n).astype(int)] > r.random(len(pts))][:1100]
	p = scatter(t, 220, (0.006, 0.02), (0.6, 1.0), 1, (0.0, 0.006), 0.01, ground=h)
	a = over(a, p, palette(t, p['id'], ['6f6a63', '5b5a58']), t)
	el, s = [], t.size
	for k, (cx, cy) in enumerate(pts):
		base = r.uniform(0, 0.012)
		lean = r.uniform(0, 6.283)
		for b in range(9):
			ang = lean + r.normal(0, 1.3); L = r.uniform(0.022, 0.055) / s
			el.append(((cx + np.cos(ang) * L) % 1, (cy + np.sin(ang) * L) % 1, ang, L, r.uniform(0.0028, 0.005) / s, 0,
				0.004 / s, base + r.uniform(0, 0.016), 0.006, 0.012 * s / s, 0, 3, k * 9 + b))
	g = t.stamp(el, warp=t.warp(16, 0.003), H=p['H'])
	gc = palette(t, g['id'] // 9, ['4b5433', '56603a', '414b30', '646339', '6e6640'])
	gc = shade(gc, g['u'] * 0.3 + t.per_id(g['id']) * 0.1 + smooth(0.5, 0.0, np.abs(g['v'])) * 0.1 - 0.03)
	a = mix(a, '333821', grass * 0.55)
	a = over(a, g, gc, t)
	done(t, a, g['H'], 0.87, edge=0.1, cavity=0.6, cav_tint='1a1f14', brush=0.05, edge_tint='a9ad6a')


def sendero(t):
	h, a = soil(t, '54452f', '66563d', 0.008)
	a = mix(a, '6e604a', smooth(-0.1, 0.45, t.fbm(3, 5)) * 0.7)
	cr = cracks(t, 7, 0.004, 0.05, 0.03)
	h = (h - cr * S(0.006)).astype(S)
	p = scatter(t, 130, (0.012, 0.055), (0.6, 0.95), 0, (-0.012, -0.001), 0.016, ground=h, chip=t.fbm(24, 3) * S(0.003))
	a = over(a, p, palette(t, p['id'], ['6f6a63', '5b5a58', '7a7062', '56524c']), t)
	q = scatter(t, 2200, (0.003, 0.008), (0.6, 1.0), 1, (-0.002, 0.006), 0.004, ground=p['H'], warp=False)
	a = over(a, q, palette(t, q['id'], ['6b604e', '57493a', '7a705c']), t)
	a = mix(a, '302820', cr * 0.6)
	done(t, a, q['H'], 0.86, edge=0.22, cavity=0.5, cav_tint='281f18')


def barro(t):
	w = t.warp(4, 0.05, 4)
	big = t.fbm(3, 5, warp=w)
	clod = np.clip(1 - t.worley(13, jitter=1.0, warp=t.warp(9, 0.03))[0], 0, 1)
	h = (big * S(0.035) + blur(clod, 3) ** 2 * S(0.022) + t.fbm(16, 5) * S(0.008) + t.fbm(100, 2) * S(0.0007)).astype(S)
	p = scatter(t, 90, (0.008, 0.025), (0.6, 1.0), 1, (-0.012, 0.0), 0.014, ground=h)
	h = p['H']
	level = np.float32(np.percentile(h, 30))
	water = smooth(0.003, -0.001, h - level).astype(S)
	wet = smooth(0.02, 0.0, h - level).astype(S)
	h2 = np.maximum(h, level).astype(S)
	a = mix(fill(t, '4a3b2b'), '5d4a34', smooth(-0.2, 0.4, t.fbm(5, 5)))
	a = over(a, p, palette(t, p['id'], ['5a5048', '4d463e']), t)
	a = mix(a, '34291e', wet * 0.85)
	a = mix(a, '2b261f', water * 0.8)
	nrm, ao, curv = derive(t, h2)
	a, wear, cav = paint(t, a, h2, ao, curv, nrm, edge=0.18, cavity=0.45, cav_tint='1f1811', brush=0.05, edge_tint='a58c68', light=0.1)
	rg = 0.68 - wet * 0.4 - water * 0.21 + t.fbm(12, 4) * 0.12 * (1 - water)
	emit(t, a, nrm, ao, rg, h2)


def ceniza(t):
	w = t.warp(3, 0.07, 4)
	n = t.n
	yy, xx = (np.mgrid[0:n, 0:n].astype(S) + 0.5) / n
	phase = (xx * 4 + yy * 9 + w[0] * 14 + w[1] * 6) * 2 * np.pi
	rip = (1 - np.abs(np.sin(phase / 2))) ** 1.5 * smooth(-0.3, 0.3, t.fbm(3, 4))
	h = (rip * S(0.012) + t.fbm(4, 5) * S(0.025) + t.fbm(70, 4) * S(0.0022)).astype(S)
	p = scatter(t, 420, (0.005, 0.024), (0.4, 0.9), 0, (-0.006, 0.006), 0.012, ground=h, chip=t.fbm(40, 3) * S(0.004), rad=0.15)
	a = mix(fill(t, '6a6561'), '57524f', smooth(-0.25, 0.4, t.fbm(3, 6, warp=w)))
	a = mix(a, '7c776f', smooth(0.0, 0.5, t.fbm(6, 5)) * 0.8)
	a = mix(a, '46423f', smooth(0.15, 0.55, t.fbm(9, 5)) * 0.6)
	a = over(a, p, palette(t, p['id'], ['2e2b2b', '3a3534', '8a847a', '45403d']), t)
	a = shade(a, pits(t, 160, 0.25, 0.3) * 0.18 - pits(t, 130, 0.25, 0.3) * 0.2)
	done(t, a, p['H'], 0.94, edge=0.14, cavity=0.4, cav_tint='2c2826', brush=0.05)


def suelo_roca(t):
	a, nrm, ao, rg, h = piedra.roca_maps(t, 0.1)
	emit(t, a, nrm, ao, rg, h)


def grava(t):
	h, a = soil(t, '39322a', '4a4034', 0.008)
	m = scatter(t, 2600, (0.008, 0.018), (0.6, 1.0), 0, (-0.006, 0.006), 0.012, ground=h, rad=0.7)
	m2 = scatter(t, 650, (0.018, 0.038), (0.55, 0.9), 0, (0.0, 0.012), 0.022, ground=m['H'], rad=0.55,
		chip=t.fbm(26, 3) * S(0.003), tilt=0.02)
	cols = ['6f6a63', '5b5a58', '45474a', '77716a', '625748']
	a = over(a, m, palette(t, m['id'], cols), t)
	a = over(a, m2, palette(t, m2['id'] + 999, cols), t)
	a = shade(a, t.fbm(40, 4) * 0.12)
	done(t, a, m2['H'], 0.82, edge=0.24, cavity=0.65, cav_tint='201c19')


def suelo_adoquin(t):
	a, nrm, ao, rg, h = piedra.adoquin_maps(t, 0.3)
	emit(t, a, nrm, ao, rg, h)


def snow_height(t):
	w = t.warp(2, 0.06, 4)
	drift = t.fbm(2, 4, fy=5, warp=w)
	lumps = np.clip(1 - t.worley(9, jitter=1.0, warp=t.warp(6, 0.05))[0], 0, 1)
	return (drift * S(0.05) + blur(lumps, t.n / 100) * S(0.012) + t.fbm(14, 5) * S(0.006) + t.fbm(130, 2) * S(0.0006)).astype(S)


def nieve(t):
	h = snow_height(t)
	nrm, ao, curv = derive(t, h)
	a = fill(t, '9aa0a6')
	a = mix(a, '7e8894', smooth(0.02, -0.03, h) * 0.8)
	a = mix(a, 'a6a6a3', smooth(0.0, 0.04, h) * 0.8)
	a = shade(a, pits(t, 190, 0.1, 0.3) * 0.1)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.04, cavity=0.3, cav_tint='566176', brush=0.035, patches=0.03, light=0.07)
	rg = 0.62 - pits(t, 190, 0.08, 0.3) * 0.35 + t.fbm(6, 4) * 0.1
	emit(t, a, nrm, ao, rg, h)


def hielo_suelo(t):
	a, nrm, ao, rg, h = ice_maps(t)
	snow = smooth(0.0, 0.25, t.fbm(3, 6, 0.6) + t.fbm(40, 3) * 0.25 - 0.08).astype(S)
	h = (h + snow * (0.006 + t.fbm(20, 4) * S(0.003))).astype(S)
	a = mix(a, mix(fill(t, '8e959c'), 'a4a6a6', t.fbm(12, 4)), snow * 0.92)
	nrm, ao, _ = derive(t, h)
	emit(t, a, nrm, ao, rg * (1 - snow) + 0.66 * snow, h)


def roca_helada(t):
	a, nrm, ao, rg, h = piedra.roca_maps(t)
	a = mix(a, '4f5a68', np.float32(0.35) + t.z)
	n0, ao0, _ = derive(t, h)
	up = blur(n0[..., 1], 2)
	low = np.clip((blur(h, t.n / 40) - h) / 0.02, -1, 1)
	snow = smooth(0.12, 0.4, up * 0.55 + low * 0.5 + t.fbm(4, 5) * 0.7 + t.fbm(36, 3) * 0.2 - 0.05).astype(S)
	sh = blur(h, t.n / 200) + 0.012 + t.fbm(60, 3) * S(0.0006)
	h = (h * (1 - snow) + np.maximum(sh, h) * snow).astype(S)
	a = mix(a, mix(fill(t, '8f969e'), 'a5a7a6', t.fbm(10, 4)), snow)
	a = mix(a, '8ea8b4', smooth(0.25, 0.6, t.fbm(9, 5)) * (1 - snow) * 0.35)  # rime
	nrm, ao, _ = derive(t, h)
	a = mix(a, '46526a', np.clip((1 - ao) * 1.2, 0, 1) * snow * 0.5)
	emit(t, a, nrm, ao, rg * (1 - snow) * 0.85 + 0.64 * snow, h)


def musgo(t):
	h, a = soil(t, '2f3020', '3b3a26', 0.01)
	mound = np.clip(1 - t.worley(9, jitter=1.0, warp=t.warp(7, 0.04))[0], 0, 1)
	h = (h + blur(mound, t.n / 120) * S(0.035)).astype(S)
	r = t.rng
	centers = r.random((900, 2)).astype(S)
	ix = (centers * t.n).astype(int)
	el, s = [], t.size
	for k, (cx, cy) in enumerate(centers):
		base = float(h[ix[k, 1], ix[k, 0]])
		for b in range(16):
			ang = r.uniform(0, 6.283); d = abs(r.normal(0, 0.012)) / s
			L = r.uniform(0.006, 0.014) / s
			el.append(((cx + np.cos(ang) * d) % 1, (cy + np.sin(ang) * d) % 1, ang, L, L * 0.42, 0, L * 0.4,
				base + max(0.012 - d * s * 0.4, 0) + r.uniform(0, 0.004), 0.004, 0, 0, 2, k * 16 + b))
	g = t.stamp(el, warp=t.warp(30, 0.002), H=h)
	gc = palette(t, g['id'] // 16, ['4b5433', '57602f', '3f4a2e', '656536', '4a5a38'])
	gc = shade(gc, g['u'] * 0.22 + t.per_id(g['id']) * 0.12)
	a = over(a, g, gc, t)
	a = mix(a, '6e6a3c', smooth(0.1, 0.5, t.fbm(4, 5)) * 0.5)
	a = mix(a, '33402a', smooth(0.1, 0.5, t.fbm(5, 5)) * 0.5)
	done(t, a, g['H'], 0.93, edge=0.18, cavity=0.6, cav_tint='151b0e', brush=0.04, edge_tint='9aa255')


def roca_volcanica(t):
	m = piedra.voronoi_stones(t, 5, 5, 0.008, 0.035, 0.035, 0.05, t.warp(6, 0.04, 4), jitter=1.0, rounding=0.004, jit=0.012)
	stone = (m['id'] >= 0).astype(S)
	ropes = np.abs(t.fbm(7, 4, fy=16, warp=t.warp(3, 0.09, 4)))
	ves = np.maximum(pits(t, 40, 0.35, 0.36), pits(t, 90, 0.3, 0.34) * 0.6)
	cr = cracks(t, 9, 0.004, 0.15, 0.03) * stone
	h = np.where(stone > 0, m['H'] + t.facets(9, 0.09, warp=t.warp(8, 0.02)) + ropes * S(0.012) - ves * S(0.006) - cr * S(0.008)
		+ t.fbm(60, 3) * S(0.0015), -0.025 + t.fbm(30, 4) * S(0.008)).astype(S)
	a = palette(t, m['id'], ['3a383a', '332f30', '423d3c'])
	a = shade(a, t.fbm(12, 5) * 0.14 + ropes * 0.2)
	a = mix(a, '56463f', smooth(0.1, 0.55, t.fbm(5, 5)) * 0.6)
	a = np.where(stone[..., None] > 0, a, col('2a2220'))
	glow = blur(1 - stone, t.n / 250) * smooth(0.05, 0.4, t.fbm(3, 4)) * (1 - stone)
	nrm, ao, curv = derive(t, h)
	a, wear, cav = paint(t, a, h, ao, curv, nrm, edge=0.2, cavity=0.45, cav_tint='1c181a', edge_tint='8d8583')
	a = mix(a, '6e2f1c', glow * 0.8)
	emit(t, a, nrm, ao, 0.66 + ves * 0.2 - wear * 0.2 + cav * 0.15, h)


def suelo_fungico(t):
	h, a = soil(t, '332a2e', '433538', 0.018)
	w = t.warp(9, 0.05, 4)
	_, _, e, _, _, _ = t.worley(7, jitter=1.0, warp=w)
	_, _, e2, _, _, _ = t.worley(17, jitter=1.0, warp=w)
	veins = np.maximum(smooth(0.012, 0.0, e * t.size) * smooth(-0.2, 0.2, t.fbm(4, 4)),
		smooth(0.005, 0.0, e2 * t.size) * smooth(0.0, 0.35, t.fbm(6, 4)) * 0.8).astype(S)
	h = (h + veins * S(0.006)).astype(S)
	a = mix(a, '4d3f55', smooth(-0.05, 0.5, t.fbm(3, 6)) * 0.8)
	a = mix(a, '8d8572', veins * 0.85)
	centers = t.rng.random((34, 2))
	p = scatter(t, 520, (0.006, 0.02), (0.85, 1.0), 1, (0.004, 0.016), 0.016, centers=centers, spread=0.05, ground=h, bevel=1.0, warp=False)
	pc = palette(t, p['id'], ['8a7a66', '75556a', '93866f', '5e4a66'])
	rr = np.sqrt(p['u'] ** 2 + p['v'] ** 2)
	pc = shade(pc, 0.18 - rr * 0.38 + smooth(0.8, 1.0, rr) * 0.3)
	a = over(a, p, pc, t)
	done(t, a, p['H'], 0.72, edge=0.16, cavity=0.6, cav_tint='1d1622', brush=0.045, edge_tint='b0a0b4')


def arena_cristal(t):
	n = t.n
	w = t.warp(3, 0.045, 4)
	yy, xx = (np.mgrid[0:n, 0:n].astype(S) + 0.5) / n
	ph = (xx * 3 + yy * 13 + w[0] * 13) % 1
	rip = np.where(ph < 0.7, smooth(0, 0.7, ph), smooth(1.0, 0.7, ph)) * (0.5 + 0.5 * smooth(-0.3, 0.3, t.fbm(4, 3)))
	h = (rip * S(0.018) + t.fbm(4, 4) * S(0.015) + t.fbm(130, 2) * S(0.0008)).astype(S)
	centers = t.rng.random((28, 2))
	p = scatter(t, 190, (0.014, 0.055), (0.18, 0.34), 0, (0.004, 0.02), 0.022, centers=centers, spread=0.06, ground=h,
		tilt=0.25, bevel=1.0, rad=0.05, warp=False)
	a = mix(fill(t, '857a69'), '6e6560', smooth(-0.25, 0.4, t.fbm(3, 6)))
	a = shade(a, rip * 0.12 - 0.05)
	a = shade(a, pits(t, 190, 0.3, 0.3) * 0.16 - pits(t, 160, 0.3, 0.3) * 0.16)
	pc = palette(t, p['id'], ['8a86a6', '6d7f96', '9b8ca6'])
	pc = shade(pc, np.sign(p['v']) * 0.2 + p['u'] * 0.1)
	a = over(a, p, pc, t)
	nrm, ao, curv = derive(t, p['H'])
	a, wear, cav = paint(t, a, p['H'], ao, curv, nrm, edge=0.15, cavity=0.45, cav_tint='453d40', brush=0.04)
	rg = np.where(p['id'] >= 0, 0.12, 0.88) + t.fbm(9, 3) * 0.05
	emit(t, a, nrm, ao, rg, p['H'])


def losa_rota(t):
	m = piedra.voronoi_stones(t, 3, 3, 0.014, 0.02, 0.028, 0.07, t.warp(6, 0.05, 4), jitter=1.0, rounding=0.003, jit=0.012)
	stone = (m['id'] >= 0) & (t.per_id(m['id'] + 21, 0, 1) > 0.08)
	br = cracks(t, 7, 0.012, -0.1, 0.04)
	stone = stone & (br < 0.5)
	sh, a = soil(t, '39312a', '4a3f31', 0.012)
	h = np.where(stone, m['H'] + t.facets(7, 0.03, warp=t.warp(7, 0.02)) + t.fbm(30, 4) * S(0.002) - br * S(0.01), sh - 0.012).astype(S)
	rub = scatter(t, 700, (0.006, 0.03), (0.5, 0.9), 0, (-0.016, -0.002), 0.014,
		ground=np.where(stone, h, sh - 0.012).astype(S), rad=0.15, chip=t.fbm(30, 3) * S(0.004), tilt=0.1)
	sc = palette(t, m['id'], ['65625e', '5a5b5d', '6d675c'])
	sc = shade(sc, t.fbm(10, 5) * 0.14)
	a = np.where(stone[..., None], sc, a)
	a = over(a, rub, palette(t, rub['id'], ['6a655f', '57544f', '48484b']), t)
	ms = smooth(0.1, 0.45, t.fbm(4, 5) + t.fbm(45, 3) * 0.35) * (~stone) * (rub['id'] < 0)
	a = mix(a, mix(fill(t, '46512e'), '626638', t.fbm(70, 3) * 1.5), ms * 0.85)
	done(t, a, rub['H'], 0.8, edge=0.3, cavity=0.6, cav_tint='201c1c')


def terreno(t):
	for suf in ('albedo', 'normal', 'orm'):
		strip = np.vstack([cv2.imread(os.path.join(PBR, '%s_%s.png' % (n, suf))) for n in NAMES])
		p = os.path.join(PBR, 'terreno_%s.png' % suf)
		cv2.imwrite(p, strip, [cv2.IMWRITE_PNG_COMPRESSION, 6])
		write_import(p, array=True, hq=suf == 'normal')


SETS = {n: (globals()[n], 1024, 2) for n in NAMES}
SETS['terreno'] = (terreno, 16, 2)
