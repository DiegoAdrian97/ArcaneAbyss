"""Lit preview: 3x3 flat tile (key + cool fill, GGX) and a sphere; contact sheets to /home/claude/prev/texturas."""
import os
import sys
import numpy as np
import cv2
from lib import PBR

OUT = '/home/claude/prev/texturas'


def load(name, suf, n):
	im = cv2.imread(os.path.join(PBR, '%s_%s.png' % (name, suf)), cv2.IMREAD_COLOR)
	return cv2.resize(im, (n, n), interpolation=cv2.INTER_AREA)[..., ::-1].astype(np.float32) / 255


def light(alb, nm, orm, N, T, B, metal):
	n = nm * 2 - 1
	wn = T * n[..., :1] + B * n[..., 1:2] + N * n[..., 2:]
	wn /= np.linalg.norm(wn, axis=2, keepdims=True)
	base = alb ** 2.2
	ao, ro = orm[..., :1], np.clip(orm[..., 1:2], 0.06, 1)
	F0 = 0.04 * (1 - metal) + base * metal
	V = np.array([0, 0, 1.0])
	out = base * (1 - metal) * ao * np.array([0.20, 0.23, 0.30]) * (0.7 + 0.3 * wn[..., 1:2]) \
		+ F0 * ao * np.array([0.35, 0.38, 0.45]) * (metal + 0.1)
	for L, c in (((-0.55, 0.65, 0.52), (2.6, 2.3, 1.95)), ((0.75, -0.2, 0.35), (0.35, 0.5, 0.85))):
		L = np.array(L) / np.linalg.norm(L)
		H = (L + V) / np.linalg.norm(L + V)
		nl = np.clip(wn @ L, 0, 1)[..., None]
		nh = np.clip(wn @ H, 0, 1)[..., None]
		nv = np.clip(wn @ V, 0.05, 1)[..., None]
		a2 = ro ** 4
		D = a2 / (np.pi * (nh * nh * (a2 - 1) + 1) ** 2)
		k = (ro + 1) ** 2 / 8
		G = nl / (nl * (1 - k) + k) * nv / (nv * (1 - k) + k)
		Fr = F0 + (1 - F0) * (1 - max(V @ H, 0)) ** 5
		spec = D * G * Fr / (4 * nl * nv + 1e-4)
		out += (base * (1 - metal) / np.pi + spec) * nl * np.array(c) * (0.5 + 0.5 * ao)
	out = out * 1.25
	out = out / (1 + out * 0.25)
	return (np.clip(out, 0, 1) ** (1 / 2.2) * 255).astype(np.uint8)


def render(name, terrain=False, flat=520, sph=260):
	n = flat // 3
	a, nm, o = (np.tile(load(name, s, n), (3, 3, 1)) for s in ('albedo', 'normal', 'orm'))
	met = np.zeros_like(o[..., :1]) if terrain else o[..., 2:]
	f = light(a, nm, o, np.array([0, 0, 1.0]), np.array([1.0, 0, 0]), np.array([0, 1.0, 0]), met)
	y, x = np.mgrid[0:sph, 0:sph].astype(np.float32)
	x = (x - sph / 2) / (sph * 0.47); y = (sph / 2 - y) / (sph * 0.47)
	r2 = x * x + y * y
	z = np.sqrt(np.clip(1 - r2, 0, 1))
	N = np.dstack([x, y, z])
	u = (np.arctan2(x, z) / (2 * np.pi) * 2) % 1; v = (0.5 - np.arcsin(np.clip(y, -1, 1)) / np.pi) % 1
	m = 512
	uu, vv = (u * m).astype(int) % m, (v * m).astype(int) % m
	sa, sn, so = (load(name, s, m)[vv, uu] for s in ('albedo', 'normal', 'orm'))
	T = np.dstack([z, np.zeros_like(x), -x]); T /= np.linalg.norm(T, axis=2, keepdims=True) + 1e-6
	B = np.cross(N, T)
	s = light(sa, sn, so, N, T, B, np.zeros_like(so[..., :1]) if terrain else so[..., 2:])
	s[r2 > 1] = 28
	raw = (load(name, 'albedo', sph) * 255).astype(np.uint8)
	side = np.vstack([s, raw[:flat - sph]])
	f = cv2.resize(f, (flat, flat))
	cell = np.hstack([f, side])
	cv2.putText(cell, name, (8, 24), 0, 0.7, (255, 255, 255), 2)
	return cell[..., ::-1]


def sheet(names, out, cols=2, terrain=False):
	cells = [render(n, terrain) for n in names]
	while len(cells) % cols:
		cells.append(np.zeros_like(cells[0]))
	rows = [np.hstack(cells[i:i + cols]) for i in range(0, len(cells), cols)]
	img = np.vstack(rows)
	s = min(1.0, 1400 / max(img.shape[:2]))
	img = cv2.resize(img, None, fx=s, fy=s, interpolation=cv2.INTER_AREA)
	os.makedirs(OUT, exist_ok=True)
	cv2.imwrite(os.path.join(OUT, out), img, [cv2.IMWRITE_JPEG_QUALITY, 92])


if __name__ == '__main__':
	sheet(sys.argv[2:], sys.argv[1])
