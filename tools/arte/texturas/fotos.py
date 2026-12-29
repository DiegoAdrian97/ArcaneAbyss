#!/usr/bin/env python3
"""Photographic surface over the painted forms:  python3 tools/arte/texturas/fotos.py [name ...] [--hoja out.png]

Big shapes (joints, blocks, tiles, planks) come from the procedural set as it was in BASE; the surface comes
from CC0 scans (docs/CREDITOS.md). Always reads BASE from git, so running it twice gives the same result."""
import base64
import io
import json
import os
import re
import struct
import subprocess
import sys

import cv2
import numpy as np
from PIL import Image

import lib
import piedra
import madera
import terreno
from lib import PBR, ROOT, smooth

BASE = '252e720' # last commit with the purely procedural sets
SCANS = os.environ.get('SCANS', '/tmp/npmt/x/package')
S = np.float32
SUFS = ('albedo', 'normal', 'orm')
# PNG steps per map: drops scan noise that block compression would lose anyway (keeps the repo small).
STEP = {'albedo': 4, 'normal': 4, 'orm': 8}


# --- io -------------------------------------------------------------------

def base(name, suf):
	raw = subprocess.check_output(['git', '-C', ROOT, 'show', '%s:assets/textures/pbr/%s_%s.png' % (BASE, name, suf)])
	return np.asarray(Image.open(io.BytesIO(raw)).convert('RGB'), S) / 255


def resize(a, n):
	"""wrap-aware resize to n x n"""
	p = 16
	b = np.pad(a, [(p, p), (p, p)] + [(0, 0)] * (a.ndim - 2), mode='wrap')
	k = n / a.shape[1], n / a.shape[0]
	q = (int(round(b.shape[1] * k[0])), int(round(b.shape[0] * k[1])))
	b = cv2.resize(b, q, interpolation=cv2.INTER_AREA if k[0] < 1 else cv2.INTER_CUBIC)
	x, y = int(round(p * k[0])), int(round(p * k[1]))
	return b[y:y + n, x:x + n]


def vec(rgb):
	v = rgb * 2 - 1
	return v / np.maximum(np.linalg.norm(v, axis=2, keepdims=True), 1e-5)


def curl(v):
	"""integrability of a normal field: negative = OpenGL (green up), positive = DirectX"""
	v = cv2.GaussianBlur(v, (0, 0), 2)
	a = np.gradient(v[..., 0] / np.maximum(v[..., 2], 0.2), axis=0).ravel()
	b = np.gradient(v[..., 1] / np.maximum(v[..., 2], 0.2), axis=1).ravel()
	return float(np.corrcoef(a, b)[0, 1])


def glb_maps(name):
	s = open(os.path.join(SCANS, 'models', name + '.js')).read()
	b = base64.b64decode(re.search(r'export default "([^"]+)"', s).group(1))
	jl = struct.unpack('<I', b[12:16])[0]
	j = json.loads(b[20:20 + jl])
	data = b[28 + jl:]
	out = {}
	for im in j['images']:
		bv = j['bufferViews'][im['bufferView']]
		off = bv.get('byteOffset', 0)
		out[im['name'].split('.')[0]] = Image.open(io.BytesIO(data[off:off + bv['byteLength']]))
	return {'albedo': out['diff'], 'normal': out['nor_gl'], 'rough': out['arm'].convert('RGB').getchannel(1),
		'ao': out['arm'].convert('RGB').getchannel(0)}


FILES = {'albedo': ('_diff_', '_Color'), 'normal': ('_nor_', '_Normal'), 'rough': ('_rough_', '_Roughness'),
	'ao': ('_ao_', '_AO_', '_AmbientOcclusion'), 'disp': ('_disp_', '_Displacement')}


def scan(name, n, rot=False, tile=1):
	"""dict of maps at n px: albedo RGB, normal (GL vectors), rough, ao, height 0..1"""
	if '.' in name:
		src = glb_maps(name)
	else:
		d = os.path.join(SCANS, 'asset', name)
		src = {}
		for kind, keys in FILES.items():
			for f in sorted(os.listdir(d)):
				if any(k in f for k in keys):
					src[kind] = Image.open(os.path.join(d, f))
	m = {}
	for kind, im in src.items():
		a = np.asarray(im.convert('RGB' if kind in ('albedo', 'normal') else 'L'), S) / 255
		a = resize(a, n // tile)
		if tile > 1:
			a = np.tile(a, (tile, tile) + (1,) * (a.ndim - 2))
		m[kind] = a
	m['normal'] = vec(m['normal'])
	if curl(m['normal']) > 0:
		m['normal'][..., 1] *= -1
	if rot: # quarter turn, vectors turn with the picture
		m = {k: np.ascontiguousarray(np.rot90(a)) for k, a in m.items()}
		v = m['normal']
		m['normal'] = np.dstack([-v[..., 1], v[..., 0], v[..., 2]])
	m.setdefault('ao', np.ones((n, n), S))
	m.setdefault('rough', np.full((n, n), 0.8, S))
	h = m.pop('disp', None)
	if h is None:
		h = lib.blur(lum(m['albedo']), n / 400)
	m['height'] = lib.norm(h)
	return m


# --- ops ------------------------------------------------------------------

def lum(a):
	return a @ np.array([0.2126, 0.7152, 0.0722], S)


def detail(a, chroma=0.3, contrast=1.0, flat=10.0):
	"""photo as a multiplier around 1: low frequencies removed so the tile does not show"""
	n = a.shape[0]
	low = lib.blur(a, n / flat)
	r = a / np.maximum(low, 0.02)
	g = (lum(a) / np.maximum(lum(low), 0.02))[..., None]
	r = g + (r - g) * S(chroma)
	return np.clip(1 + (r - 1) * S(contrast), 0.35, 1.9).astype(S)


def mean_to(a, target):
	for _ in range(3): # clipping moves the mean, so converge
		a = np.clip(a * (target / np.maximum(a.mean((0, 1)), 1e-4)).astype(S), 0.035, 0.75)
	return a


def whiteout(a, b, strength=1.0):
	v = np.dstack([a[..., 0] + b[..., 0] * S(strength), a[..., 1] + b[..., 1] * S(strength), a[..., 2] * b[..., 2]])
	return v / np.linalg.norm(v, axis=2, keepdims=True)


def soften(v, sigma, gain=1.0):
	v = lib.blur(v, sigma)
	v = np.dstack([v[..., 0] * S(gain), v[..., 1] * S(gain), v[..., 2]])
	return v / np.linalg.norm(v, axis=2, keepdims=True)


def match(src, ref):
	"""give `src` the histogram of `ref` (keeps the shader's height blend and crevices as tuned)"""
	q = np.linspace(0, 100, 65)
	return np.interp(src, np.percentile(src[::4, ::4], q), np.percentile(ref[::4, ::4], q)).astype(S)


def save(name, albedo, nrm, ao, rough, b):
	maps = {'albedo': albedo, 'normal': nrm * 0.5 + 0.5, 'orm': np.dstack([ao, np.clip(rough, 0.04, 1), b])}
	for suf, img in maps.items():
		k = STEP[suf]
		q = np.clip(np.round(img * 255 / k) * k, 0, 255).astype(np.uint8)
		cv2.imwrite(os.path.join(PBR, '%s_%s.png' % (name, suf)), q[..., ::-1], [cv2.IMWRITE_PNG_COMPRESSION, 9])


# --- form ids from the procedural generators ---------------------------------

class _Got(Exception):
	pass


def ids_of(fn, name, n, size):
	"""run the generator only up to its element layout and take the per-pixel ids"""
	t = lib.Tex(name, n, size)
	stamp, vor = t.stamp, piedra.voronoi_stones

	def grab(f):
		def run(*a, **k):
			raise _Got(f(*a, **k))
		return run
	t.stamp, piedra.voronoi_stones = grab(stamp), grab(vor)
	try:
		fn(t)
	except _Got as got:
		return got.args[0]['id']
	finally:
		piedra.voronoi_stones = vor
	raise RuntimeError('no layout in ' + name)


# --- methods ----------------------------------------------------------------

def blocks(name, ids, photo, tile=1, contrast=1.0, chroma=0.3, nstr=1.0, value=0.09, moss=False, planks=False,
		joint=0.62, local=0.25, local_blur=90, bevel=0.35):
	"""each element gets its own piece of the scan, its own tone and value"""
	a0, n0, o0 = base(name, 'albedo'), vec(base(name, 'normal')), base(name, 'orm')
	n = a0.shape[0]
	p = scan(photo, n, rot=planks, tile=tile)
	rng = np.random.default_rng(7)
	idx = np.where(ids >= 0, ids & 0xffff, 0x10000)
	count = 0x10001
	stone = (ids >= 0)
	det = detail(p['albedo'], chroma, contrast)
	yy, xx = np.mgrid[0:n, 0:n]
	oy = np.where(stone, rng.integers(0, n, count)[idx], 0)
	ox = np.where(stone, rng.integers(0, n, count)[idx], 0)
	sx = (xx + ox) % n
	if planks:
		# stay inside one scanned plank: dark columns are the scan's own joints
		col = lib.blur(lum(p['albedo']), 1.0).mean(0)
		seams = [i for i in range(n) if col[i] < np.percentile(col, 6) and col[i] == col[max(i - 40, 0):i + 40].min()]
		spans = [(a + 8, b - 8) for a, b in zip(seams, seams[1:]) if b - a > 200]
		pick = rng.integers(0, len(spans), count)[idx]
		lo = np.array([s[0] for s in spans])[pick]
		wide = np.array([s[1] - s[0] for s in spans])[pick]
		left = np.full(count, n)
		np.minimum.at(left, idx.ravel(), xx.ravel())
		sx = np.where(stone, lo + (xx - left[idx]) % wide, xx)
	sy = (yy + oy) % n
	det, pn, pr, pao = det[sy, sx], p['normal'][sy, sx], p['rough'][sy, sx], p['ao'][sy, sx]

	# colour: the mean of each painted element (palette kept), surface from the scan
	cnt = np.maximum(np.bincount(idx.ravel(), minlength=count), 1)
	tone = np.dstack([(np.bincount(idx.ravel(), a0[..., c].ravel(), count) / cnt)[idx] for c in range(3)]).astype(S)
	tone *= (1 + rng.uniform(-value, value, count).astype(S)[idx] * stone)[..., None]
	tone = tone * (1 - local) + lib.blur(a0, n / local_blur) * local
	if moss:
		soft = lib.blur(a0, 3)
		green = smooth(0.0, 0.035, soft[..., 1] - soft[..., 0]).astype(S)[..., None]
		tone = tone + (lib.blur(a0, 5) - tone) * green
	gap = lib.blur((~stone).astype(S), n / 1000)[..., None]
	cav = np.clip(lib.blur(o0[..., 0], 2) / o0[..., 0].mean(), 0.35, 1.1)[..., None] # bevels and joints of the form
	albedo = mean_to(tone * det * (1 - gap * (1 - joint)) * (1 + (cav - 1) * S(bevel)), a0.mean((0, 1)))

	edge = np.maximum(lib.blur((~stone).astype(S), n / 160), smooth(0.9, 0.6, cav[..., 0])) # 1 near joints: keep the bevel there, calm the block faces
	form = soften(n0, n / 700)
	flat = soften(n0, n / 250, 0.55)
	form = form + (flat - form) * (1 - np.clip(edge * 4, 0, 1))[..., None]
	form /= np.linalg.norm(form, axis=2, keepdims=True)
	nrm = whiteout(form, pn, nstr)
	ao = lib.blur(o0[..., 0], n / 700) * (0.75 + 0.25 * pao)
	rough = lib.blur(o0[..., 1], n / 200) + (pr - pr.mean()) * 0.6
	save(name, albedo, nrm, ao, rough, o0[..., 2])


def surface(name, photo, tile=1, rot=False, contrast=1.0, chroma=0.3, nstr=1.0, keep=16.0, form=0.0,
		form_blur=300.0, height=False, green=0.0):
	"""no element ids: colour and big shapes from the set blurred by n/keep, the rest from the scan"""
	a0, n0, o0 = base(name, 'albedo'), vec(base(name, 'normal')), base(name, 'orm')
	n = a0.shape[0]
	p = scan(photo, n, rot=rot, tile=tile)
	tone = lib.blur(a0, n / keep)
	albedo = mean_to(tone * detail(p['albedo'], chroma, contrast), a0.mean((0, 1)))
	nrm = whiteout(soften(n0, n / form_blur, form), p['normal'], nstr) if form > 0 else soften(p['normal'], 0.6, nstr)
	ao = 0.35 + 0.65 * p['ao']
	ao = np.clip(ao * (o0[..., 0].mean() / ao.mean()), 0, 1)
	if form > 0:
		ao = ao * (0.4 + 0.6 * lib.blur(o0[..., 0], n / 400))
		ao = np.clip(ao * (o0[..., 0].mean() / ao.mean()), 0, 1)
	rough = lib.blur(o0[..., 1], n / keep) + (p['rough'] - p['rough'].mean()) * 0.7
	b = o0[..., 2]
	if height: # terrain: B is height and must agree with the new picture
		h = p['height'] * (1 - min(form, 1.0) * 0.7) + lib.norm(o0[..., 2]) * min(form, 1.0) * 0.7
		b = match(h, o0[..., 2])
	save(name, albedo, nrm, ao, rough, b)


def helada():
	"""frozen rock: scanned rock everywhere, scanned snow where the set had snow"""
	a0, n0, o0 = base('roca_helada', 'albedo'), vec(base('roca_helada', 'normal')), base('roca_helada', 'orm')
	n = a0.shape[0]
	rock, sn = scan('rock_05_2k_jpg', n), scan('Snow004_2K-JPG', n)
	w = smooth(0.40, 0.50, lib.blur(lum(a0), 2)).astype(S)[..., None]
	det = detail(rock['albedo'], 0.15, 1.0) * (1 - w) + detail(sn['albedo'], 0.3, 1.2) * w
	albedo = mean_to(lib.blur(a0, n / 200) * det, a0.mean((0, 1)))
	pn = rock['normal'] + (sn['normal'] - rock['normal']) * w
	nrm = whiteout(soften(n0, n / 300, 0.7), pn, 0.8)
	ao = lib.blur(o0[..., 0], n / 400) * (0.75 + 0.25 * rock['ao'])
	rough = lib.blur(o0[..., 1], n / 200) + (rock['rough'] - rock['rough'].mean()) * 0.6 * (1 - w[..., 0])
	save('roca_helada', albedo, nrm, ao, rough, o0[..., 2])


def cells_of(fn, name, n, size):
	"""distance to the cell border (metres) and cell id of the cobble layout, before the generator chips holes in it"""
	t = lib.Tex(name, n, size)
	worley = t.worley

	def run(*a, **k):
		raise _Got(worley(*a, **k))
	t.worley = run
	try:
		fn(t)
	except _Got as got:
		return got.args[0][2] * size, got.args[0][3], t
	raise RuntimeError('no layout in ' + name)


def cobbles(name, gen):
	"""cobblestones: one dome per cell, unbroken dark joint, sharp rock inside, own value per stone"""
	a0, o0 = base(name, 'albedo'), base(name, 'orm')
	n = a0.shape[0]
	edge, ids, t = cells_of(gen, name, n, 2)
	edge = lib.blur(edge.astype(S), n / 500)
	rng = np.random.default_rng(7)
	idx = ids & 0xffff
	p = scan(ROCK, n)
	sy = (np.arange(n)[:, None] + rng.integers(0, n, 0x10000)[idx]) % n
	sx = (np.arange(n)[None, :] + rng.integers(0, n, 0x10000)[idx]) % n
	stone = smooth(0.009, 0.015, edge).astype(S) # 1 on the stone, 0 in the joint
	dome = 1 - (1 - np.clip((edge - 0.009) / 0.055, 0, 1)) ** 2
	h = (dome * 0.028 + (rng.uniform(-0.004, 0.004, 0x10000)[idx]) * stone).astype(S)
	nrm, ao, _ = lib.derive(t, h)
	mean = a0.mean((0, 1))
	grey = lum(mean[None, None])[0, 0]
	tones = grey + (mean - grey) * rng.uniform(0.3, 2.2, (0x10000, 1))
	tones *= rng.uniform(0.78, 1.28, (0x10000, 1))
	rock = tones.astype(S)[idx] * np.maximum(detail(p['albedo'], 0.25, 1.35), 0.62)[sy, sx] # no black pits
	rock *= (0.66 + 0.34 * smooth(0.012, 0.045, edge))[..., None].astype(S) # worn dark rim
	mortar = np.array([0.17, 0.145, 0.12], S) * detail(p['albedo'], 0.2, 1.0)
	soft = lib.blur(a0, 3)
	moss = smooth(0.0, 0.035, soft[..., 1] - soft[..., 0])[..., None] * (1 - stone[..., None])
	mortar = mortar + (lib.blur(a0, 3) - mortar) * moss.astype(S)
	albedo = mortar + (rock - mortar) * stone[..., None]
	albedo = mean_to(albedo, mean)
	nrm = whiteout(nrm, p['normal'][sy, sx], 0.9)
	rough = lib.blur(o0[..., 1], n / 200) + (p['rough'][sy, sx] - p['rough'].mean()) * 0.6
	b = o0[..., 2]
	if b.max() > 0: # terrain height
		b = match(h + lib.blur(p['height'], 2) * 0.003, b)
	save(name, albedo, nrm, ao * (0.6 + 0.4 * stone), rough, b)


def litter(name, desat, target_sat):
	"""leaves and blades stay as sharp as painted (less saturated, softer outline); scanned soil fills the gaps"""
	a0, n0, o0 = base(name, 'albedo'), vec(base(name, 'normal')), base(name, 'orm')
	n = a0.shape[0]
	p = scan(GROUND, n)
	lifted = a0 * (1 + (1 - o0[..., :1]) * 0.55) # undo part of the painted cavity outline
	g = lum(lifted)[..., None]
	things = g + (lifted - g) * S(desat)
	mean = a0.mean((0, 1))
	soil = mean * 0.85 * detail(p['albedo'], 0.25, 1.6)
	h = o0[..., 2]
	lo, hi = np.percentile(h, [22, 45])
	w = smooth(lo, hi, lib.blur(h, 0.8)).astype(S)
	albedo = soil + (things - soil) * w[..., None]
	albedo *= 1 + (detail(p['albedo'], 0.0, 0.5) - 1)
	grey = lum(mean[None, None])[0, 0]
	albedo = mean_to(albedo, grey + (mean - grey) * S(target_sat))
	nrm = whiteout(soften(n0, 0.7, 0.85), p['normal'], 0.35)
	nrm = nrm + (p['normal'] - nrm) * (1 - w)[..., None]
	nrm /= np.linalg.norm(nrm, axis=2, keepdims=True)
	rough = o0[..., 1] + (p['rough'] - p['rough'].mean()) * 0.4 * (1 - w)
	save(name, albedo, nrm, o0[..., 0] * 0.6 + 0.4 * o0[..., 0].mean(), rough, h)


def grain(name, photo, amount):
	"""fine grain of the scan on top of a finished set (mean kept)"""
	a = np.asarray(Image.open(os.path.join(PBR, name + '_albedo.png')), S) / 255
	n = a.shape[0]
	m = scan(photo, n)
	g = lum(m['albedo']) + m['height'] * 0.3
	g = g - lib.blur(g, 3.0)
	g = np.clip(g / max(float(g.std()), 1e-4), -2.5, 2.5)
	out = mean_to(a * (1 + g * amount)[..., None].astype(S), a.mean((0, 1)))
	nv = vec(np.asarray(Image.open(os.path.join(PBR, name + '_normal.png')), S) / 255)
	nv = whiteout(nv, m['normal'], 0.5)
	for suf, img in (('albedo', out), ('normal', nv * 0.5 + 0.5)):
		q = np.clip(np.round(img * 255 / STEP[suf]) * STEP[suf], 0, 255).astype(np.uint8)
		cv2.imwrite(os.path.join(PBR, '%s_%s.png' % (name, suf)), q[..., ::-1], [cv2.IMWRITE_PNG_COMPRESSION, 9])


def pebbles(name, count=110):
	"""a few irregular pebbles with their own relief over a finished terrain set"""
	def load(suf):
		return np.asarray(Image.open(os.path.join(PBR, '%s_%s.png' % (name, suf))), S) / 255
	a, nv, orm = load('albedo'), vec(load('normal')), load('orm')
	n = a.shape[0]
	rng = np.random.default_rng(3)
	mask = np.zeros((n, n), np.uint8)
	value = np.zeros((n, n), S)
	for i in range(count):
		c = rng.uniform(0, n, 2)
		r = n * rng.uniform(0.005, 0.016) * rng.uniform(0.6, 1.3)
		ang = np.sort(rng.uniform(0, 6.283, 11))
		pts = c + np.c_[np.cos(ang), np.sin(ang) * rng.uniform(0.55, 0.95)] * (r * rng.uniform(0.6, 1.25, 11))[:, None]
		v = rng.uniform(0.85, 1.45)
		for dx in (-n, 0, n):
			for dy in (-n, 0, n):
				q = np.round(pts + (dx, dy)).astype(np.int32)
				cv2.fillPoly(mask, [q], 255)
				cv2.fillPoly(value, [q], float(v))
	m = lib.blur(mask.astype(S) / 255, 0.8)
	wrapped = np.tile(mask, (3, 3))
	dist = cv2.distanceTransform(wrapped, cv2.DIST_L2, 5)[n:2 * n, n:2 * n].astype(S)
	dome = lib.blur(np.sqrt(np.clip(dist / (n * 0.006), 0, 1)).astype(S), 1.0)
	bump, _, _ = lib.derive(lib.Tex(name, n, 2), dome * S(0.008))
	rock = scan(ROCK, n)
	mean = a.mean((0, 1))
	stone = (lum(mean[None, None])[0, 0] * 0.5 + mean * 0.5) * detail(rock['albedo'], 0.2, 1.2) * value[..., None]
	shadow = np.clip(lib.blur(np.roll(m, (3, 2), (0, 1)), 3.0) - m, 0, 1)
	a = a * (1 - shadow * 0.45)[..., None]
	a = a + (stone - a) * m[..., None]
	nv = nv + (whiteout(bump, rock['normal'], 0.6) - nv) * m[..., None]
	nv /= np.linalg.norm(nv, axis=2, keepdims=True)
	orm[..., 0] *= 1 - shadow * 0.3
	orm[..., 2] = np.clip(orm[..., 2] + dome * 0.2 * m, 0, 1)
	save(name, a, nv, orm[..., 0], orm[..., 1], orm[..., 2])


def hierro():
	"""hand-forged iron: irregular hammer dents, barely any scanned brushing"""
	a0, n0, o0 = base('hierro', 'albedo'), vec(base('hierro', 'normal')), base('hierro', 'orm')
	n = a0.shape[0]
	t = lib.Tex('hierro_golpes', n, 1)
	f1, _, _, ids, _, _ = t.worley(11, jitter=1.0, warp=t.warp(9, 0.03))
	f2 = t.worley(23, jitter=1.0, warp=t.warp(14, 0.015))[0]
	h = lib.blur((np.minimum(f1, 0.8) ** 2 * 0.006 * (1 + 0.6 * t.per_id(ids)) + f2 ** 2 * 0.0015).astype(S), 2.0)
	dents, _, _ = lib.derive(t, h)
	p = scan('Metal009_2K-JPG', n, tile=2)
	hn = lib.norm(h)
	flat = cv2.medianBlur((a0 * 255).astype(np.uint8), 21).astype(S) / 255 # drops the painted pit dots
	albedo = flat * detail(p['albedo'], 0.0, 0.5) * (0.88 + 0.24 * hn)[..., None]
	albedo = mean_to(albedo, a0.mean((0, 1)))
	nrm = whiteout(whiteout(soften(n0, 1.0, 0.6), dents), p['normal'], 0.12)
	rough = o0[..., 1] + (0.5 - hn) * 0.16
	save('hierro', albedo, nrm, o0[..., 0], rough, o0[..., 2])


ROCK = 'rock_05_2k_jpg'
BARK = 'bark_brown_02_2k_jpg'
GROUND = 'forrest_ground_03_2k_jpg'
PLASTER = 'sandstone_cracks_2k_jpg'


def _blk(fn, name, n, photo, **kw):
	return lambda: blocks(name, ids_of(fn, name, n, 2), photo, **kw)


def _srf(name, photo, **kw):
	return lambda: surface(name, photo, **kw)


SETS = {
	'piedra_sillar': _blk(piedra.sillar, 'piedra_sillar', 2048, ROCK, moss=True),
	'piedra_rustica': _blk(piedra.rustica, 'piedra_rustica', 2048, ROCK, moss=True, value=0.11),
	'ladrillo_oscuro': _blk(piedra.ladrillo_oscuro, 'ladrillo_oscuro', 2048, ROCK, value=0.12, nstr=0.8),
	'adoquin': lambda: cobbles('adoquin', piedra.adoquin),
	'losa': _blk(piedra.losa, 'losa', 2048, ROCK, moss=True, value=0.07),
	'piedra_tallada': _srf('piedra_tallada', ROCK, contrast=0.6, chroma=0.15, nstr=0.6, form=0.7),
	'teja': _blk(madera.teja, 'teja', 1024, PLASTER, value=0.12, contrast=1.3, chroma=0.15, moss=True,
		local=0.85, local_blur=250, joint=0.8),
	'madera_tabla': _blk(madera.madera_tabla, 'madera_tabla', 2048, 'brown_planks_04_2k_jpg', planks=True,
		value=0.1, chroma=0.2, contrast=1.7, joint=0.55),
	'madera_viga': _srf('madera_viga', 'Wood027_2K-JPG', rot=True, contrast=1.7, form=0.6, keep=24),
	'revoque': _srf('revoque', PLASTER, contrast=0.45, chroma=0.0, nstr=0.35),
	'roca': _srf('roca', ROCK, tile=2, chroma=0.15, form=0.8, keep=40),
	'corteza': _srf('corteza', BARK, chroma=0.35, keep=8),
	'corteza_muerta': _srf('corteza_muerta', BARK, chroma=0.05, contrast=0.85, keep=8),
	'cuero': _srf('cuero', 'fabric.leather', tile=2, chroma=0.1, contrast=1.3),
	'tela': _srf('tela', 'Fabric026_2K-JPG', tile=2, chroma=0.0, contrast=0.9, keep=24, nstr=0.8),
	'hierro': hierro,
	'suelo_bosque': lambda: litter('suelo_bosque', 0.55, 0.75),
	'pasto_tierra': lambda: litter('pasto_tierra', 0.7, 0.85),
	'sendero': lambda: (surface('sendero', GROUND, keep=40, height=True, form=0.2, chroma=0.25, contrast=1.8),
		grain('sendero', GROUND, 0.09), pebbles('sendero')),
	'barro': lambda: (surface('barro', GROUND, keep=80, height=True, form=1.0, chroma=0.1, contrast=1.4, nstr=0.8),
		grain('barro', GROUND, 0.1)),
	'suelo_roca': _srf('suelo_roca', ROCK, keep=40, height=True, form=0.8, chroma=0.15),
	'grava': _srf('grava', ROCK, tile=2, keep=600, height=True, form=1.0, form_blur=600, nstr=0.6, chroma=0.1, contrast=0.8),
	'suelo_adoquin': lambda: cobbles('suelo_adoquin', terreno.suelo_adoquin),
	'nieve': lambda: (surface('nieve', 'Snow003_2K-JPG', keep=40, height=True, contrast=2.5, form=0.4, form_blur=200),
		grain('nieve', 'Snow003_2K-JPG', 0.035)),
	'musgo': _srf('musgo', 'mossy_rock_2k_jpg', keep=24, height=True, chroma=0.1, form=0.5),
	'losa_rota': _srf('losa_rota', ROCK, keep=200, height=True, form=1.0, form_blur=600, nstr=0.7, chroma=0.1),
	'roca_helada': helada,
}


def strip():
	"""terrain array: the 16 layers stacked in terreno.NAMES order"""
	for suf in SUFS:
		rows = [cv2.imread(os.path.join(PBR, '%s_%s.png' % (n, suf))) for n in terreno.NAMES]
		cv2.imwrite(os.path.join(PBR, 'terreno_%s.png' % suf), np.vstack(rows), [cv2.IMWRITE_PNG_COMPRESSION, 9])


def report(names):
	"""seam = jump across the wrap edge / typical jump between neighbour rows and columns (1 = seamless)"""
	worst = 0.0
	for name in names:
		a0 = base(name, 'albedo')
		for suf in SUFS:
			a = np.asarray(Image.open(os.path.join(PBR, '%s_%s.png' % (name, suf))), S)
			for ax in (0, 1):
				inner = np.abs(np.diff(a, axis=ax)).mean((1 - ax, 2)) # one value per row/column pair
				wrap = np.abs(np.take(a, 0, ax) - np.take(a, -1, ax)).mean()
				worst = max(worst, float(wrap / max(np.percentile(inner, 99), 1.0)))
		a1 = np.asarray(Image.open(os.path.join(PBR, name + '_albedo.png')), S) / 255
		n1 = vec(np.asarray(Image.open(os.path.join(PBR, name + '_normal.png')), S) / 255)
		print('%-16s media %s -> %s  curl %.2f' % (name, (a0.mean((0, 1)) * 255).astype(int),
			(a1.mean((0, 1)) * 255).astype(int), curl(n1)))
	print('peor costura (salto en el borde / p99 interior): %.2f' % worst)


def sheet(names, path):
	cols, side = 8, 240
	rows = (len(names) + cols - 1) // cols
	img = Image.new('RGB', (cols * side, rows * (side * 2 + 26)), (255, 255, 255))
	from PIL import ImageDraw
	d = ImageDraw.Draw(img)
	for i, name in enumerate(names):
		x, y = i % cols * side, i // cols * (side * 2 + 26)
		before = Image.fromarray((base(name, 'albedo') * 255).astype(np.uint8))
		after = Image.open(os.path.join(PBR, name + '_albedo.png'))
		img.paste(before.resize((side - 4, side - 4), Image.LANCZOS), (x, y + 14))
		img.paste(after.resize((side - 4, side - 4), Image.LANCZOS), (x, y + side + 14))
		d.text((x + 4, y + 2), name, fill=(0, 0, 0))
	img.save(path)


if __name__ == '__main__':
	args = sys.argv[1:]
	out = None
	if '--hoja' in args:
		i = args.index('--hoja')
		out = args.pop(i + 1)
		args.pop(i)
	for name in args or SETS:
		SETS[name]()
		print(name, flush=True)
	strip()
	report(args or list(SETS))
	if out:
		sheet(args or list(SETS), out)
