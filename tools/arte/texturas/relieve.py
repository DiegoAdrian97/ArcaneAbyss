#!/usr/bin/env python3
"""Relieve y materiales que faltaban (idempotente: todo sale del albedo y de la semilla, nunca del normal viejo).

  python3 tools/arte/texturas/relieve.py            # relieve de 8 juegos, 6 juegos nuevos y follaje
  · 8 juegos planos: rehace normal y la variación de rugosidad; el albedo, la AO y el metal no se tocan.
  · membrana, colmillo, pelaje, plumas, piel_bicho, piedra_partida: albedo + normal + orm a 512 px.
  · follaje: <atlas>_relieve.png con RG normal, B rugosidad, A grosor, sacado del propio atlas.
"""
import os
import sys
import cv2
import numpy as np
from lib import Tex, PBR, ROOT, blur, col, mix, norm, save_png, write_import

NAT = os.path.join(ROOT, 'assets/textures/nat')
HOJAS = ['hojas', 'hojas_oscuras', 'hojas_pantano', 'agujas', 'agujas_nevadas', 'helecho', 'arbusto', 'flor', 'junco',
	'hojas_otono', 'hojas_doradas', 'hojas_sauce', 'hojas_flor', 'campo', 'hojas_abedul', 'hojas_haya', 'hojas_arce', 'agujas_doradas', 'nenufar', 'enredadera']


def normal_de(h, desvio):
	"""altura sin unidades -> normal GL con desvío medio `desvio` (sobre 255) en RG."""
	dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2
	dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2
	k = desvio / 127.5 / max(float(np.sqrt((dx.var() + dy.var()) / 2)), 1e-9)
	v = np.dstack([-dx * k, dy * k, np.ones_like(h)])
	return (v / np.linalg.norm(v, axis=2, keepdims=True)).astype(np.float32)


def pasa_alto(a, s):
	return a - blur(a, s)


def z(a):
	return a / max(float(a.std()), 1e-6)


def rugosidad(t, base, h, huellas, brillo_alto):
	"""Variación real alrededor de `base`: manchas de mano y polvo, y lo saliente pulido por el roce."""
	r = base + z(t.fbm(5, 4)) * huellas - np.clip(z(pasa_alto(h, t.n / 64)), -2, 2) * brillo_alto
	return np.clip(r + base - r.mean(), 0.04, 1.0)


def golpes(t, g, hondo):
	"""Martillado: un cuenco por celda."""
	f1 = t.worley(g, warp=t.warp(6, 0.01))[0]
	return -hondo * (1 - np.clip(norm(f1) * 1.3, 0, 1) ** 2)


# ---------------------------------------------------------------- altura coherente con el color de cada juego

def h_tela(t, l):
	y, x = np.mgrid[0:t.n, 0:t.n] / t.n
	wx, wy = t.warp(12, 0.0015)
	u, v = np.sin((x + wx) * np.pi * 2 * 96), np.sin((y + wy) * np.pi * 2 * 96)
	trama = np.where(u * v > 0, np.abs(u), np.abs(v) * 0.8)
	return trama + z(pasa_alto(l, 6)) * 0.35 + t.fbm(3, 3) * 0.6, (0.0, 0.03)


def h_metal(t, l, golpe=1.0):
	picado = np.clip(-z(pasa_alto(l, 5)) - 1.0, 0, 3)
	h = golpes(t, 11, 2.2 * golpe) - picado * 0.45 + z(t.fbm(8, 3, fy=220)) * 0.06 + z(t.fbm(48, 3)) * 0.07
	return h, (0.07, 0.05)


def h_cuero(t, l):
	_, _, borde, _, _, _ = t.worley(90, warp=t.warp(20, 0.006))
	poro = np.clip(norm(borde) * 3, 0, 1)
	pliegue = 1 - np.abs(t.fbm(5, 3, warp=t.warp(3, 0.05))) * 6
	return poro + z(pasa_alto(l, 3)) * 0.2 - np.clip(pliegue, 0, 1) * 1.4, (0.05, 0.06)


def h_viga(t, l):
	y, x = np.mgrid[0:t.n, 0:t.n] / t.n
	h = z(pasa_alto(l, 7)) * 0.55 + z(t.fbm(60, 3, fy=4)) * 0.35
	for _ in range(5):  # nudos: anillos que levantan la fibra
		cx, cy, r = t.rng.random(), t.rng.random(), t.rng.uniform(0.02, 0.045)
		d = np.hypot((x - cx + 0.5) % 1 - 0.5, ((y - cy + 0.5) % 1 - 0.5) * 0.55) / r
		h += np.exp(-d * d) * (1.6 + np.cos(d * 14) * 0.9)
	return h, (0.06, 0.04)


def h_revoque(t, l):
	llana = z(t.fbm(5, 3, fy=16, warp=t.warp(3, 0.06)))
	return llana * 1.1 + z(pasa_alto(l, 4)) * 0.45 + z(t.fbm(90, 3)) * 0.25, (0.05, 0.0)


def h_marmol(t, l):
	y, x = np.mgrid[0:t.n, 0:t.n]
	paso = t.n // 2
	junta = np.minimum(np.minimum(x % paso, paso - x % paso), np.minimum(y % paso, paso - y % paso))
	veta = z(pasa_alto(l, 9))
	h = veta * 0.35 - np.clip(1 - junta / 4.0, 0, 1) * 5.0 + z(t.fbm(3, 3)) * 0.4
	return h, (0.09, 0.0)


PLANOS = {  # juego: (altura, desvío de la normal sobre 255)
	'tela': (h_tela, 24), 'marmol_aguja': (h_marmol, 9), 'bronce': (h_metal, 17),
	'oro': (lambda t, l: h_metal(t, l, 0.7), 14), 'hierro': (lambda t, l: h_metal(t, l, 1.3), 21),
	'cuero': (h_cuero, 20), 'madera_viga': (h_viga, 26), 'revoque': (h_revoque, 19),
}


def rehacer(name):
	a = cv2.imread(os.path.join(PBR, name + '_albedo.png'))
	orm = cv2.imread(os.path.join(PBR, name + '_orm.png'))[..., ::-1].astype(np.float32) / 255
	t = Tex(name, a.shape[0], 2)
	l = (a.astype(np.float32) @ np.array([0.07, 0.72, 0.21], np.float32)) / 255
	fn, desvio = PLANOS[name]
	h, (huellas, alto) = fn(t, l)
	h = blur(h.astype(np.float32), 0.8)
	out = orm.copy()
	out[..., 1] = rugosidad(t, float(orm[..., 1].mean()), h, max(huellas, 0.02), alto)
	save_png(os.path.join(PBR, name + '_normal.png'), normal_de(h, desvio) * 0.5 + 0.5)
	save_png(os.path.join(PBR, name + '_orm.png'), out)


# ---------------------------------------------------------------- juegos nuevos

def guardar(t, albedo, h, desvio, rough):
	ao = np.clip(1 + np.minimum(z(pasa_alto(h, 10)), 0) * 0.08, 0.6, 1)
	for suf, img in (('albedo', np.clip(albedo, 0.12, 0.85)), ('normal', normal_de(h, desvio) * 0.5 + 0.5),
			('orm', np.dstack([ao, np.clip(rough, 0.04, 1), t.z]))):
		p = os.path.join(PBR, '%s_%s.png' % (t.name, suf))
		save_png(p, img)
		write_import(p, normal=suf == 'normal')


def base(t, c, manchas=0.14):
	a = np.tile(col(c), (t.n, t.n, 1))
	return a * (1 + t.fbm(4, 4) * manchas * 2)[..., None].astype(np.float32)


def nuevos():
	n = 512
	t = Tex('membrana', n, 1)
	venas = np.clip(1 - np.abs(t.fbm(4, 4, warp=t.warp(3, 0.12))) * 9, 0, 1)
	h = venas * 2.0 + z(t.fbm(48, 3)) * 0.25 + z(t.fbm(3, 3, fy=10)) * 0.5
	guardar(t, mix(base(t, '6a3448'), '3a1830', venas * 0.7), h, 18, rugosidad(t, 0.5, h, 0.06, 0.05))

	t = Tex('colmillo', n, 1)
	grieta = np.clip(1 - np.abs(t.fbm(24, 4, fy=3, warp=t.warp(5, 0.03))) * 14, 0, 1)
	h = z(t.fbm(40, 3, fy=2)) * 0.5 - grieta * 2.2 + z(t.fbm(80, 2)) * 0.12
	guardar(t, mix(base(t, 'cdbf9c', 0.08), '6e5a3c', grieta * 0.8), h, 15, rugosidad(t, 0.38, h, 0.07, 0.05))

	t = Tex('pelaje', n, 1)
	mechon = t.strokes(5200, 0.07, 0.006, 1.57, 0.35, 0.8)
	h = blur(mechon, 0.6) * 2 + t.fbm(8, 3)
	guardar(t, base(t, '6b5340') * (1 + mechon * 0.35)[..., None], h.astype(np.float32), 30, rugosidad(t, 0.82, h, 0.05, 0.03))

	t = Tex('plumas', n, 1)
	f1, f2, borde, ids, ox, oy = t.worley(14, 24, jitter=0.35)
	barba = np.sin((np.mgrid[0:n, 0:n][1] / n * 90 + np.abs(ox) * 260) * np.pi)
	h = (-oy * 40 + np.clip(norm(borde) * 2, 0, 1) * 1.5 + barba * 0.15).astype(np.float32)
	guardar(t, base(t, '6a655c') * (1 + t.per_id(ids) * 0.16 + barba * 0.04)[..., None], h, 26, rugosidad(t, 0.7, h, 0.06, 0.04))

	t = Tex('piel_bicho', n, 1)
	f1, f2, borde, ids, ox, oy = t.worley(26, jitter=0.9, warp=t.warp(8, 0.01))
	escama = np.clip(norm(borde) * 2.4, 0, 1)
	h = escama * 2 + z(t.fbm(64, 2)) * 0.15
	guardar(t, mix(base(t, '5a5642'), '2a2a20', 1 - escama) * (1 + t.per_id(ids) * 0.1)[..., None], h.astype(np.float32), 24,
		rugosidad(t, 0.6, h, 0.06, 0.08))

	t = Tex('piedra_partida', n, 1)
	f1, f2, borde, ids, ox, oy = t.worley(5, jitter=1.0, warp=t.warp(7, 0.04))
	cara = (t.per_id(ids) * ox + t.per_id(ids) * oy) * 14
	h = (blur(cara.astype(np.float32), 2) + z(t.fbm(20, 5)) * 0.5).astype(np.float32)
	guardar(t, base(t, '77726a') * (1 + t.per_id(ids) * 0.08 + t.fbm(90, 2) * 0.25)[..., None], h, 36, rugosidad(t, 0.86, h, 0.04, 0.02))


# ---------------------------------------------------------------- follaje

def follaje(name):
	img = cv2.imread(os.path.join(NAT, name + '_albedo.png'), cv2.IMREAD_UNCHANGED)
	img = cv2.resize(img, (512, 512), interpolation=cv2.INTER_AREA).astype(np.float32) / 255
	alfa = (img[..., 3] > 0.45).astype(np.float32)
	l = img[..., :3] @ np.array([0.07, 0.72, 0.21], np.float32)
	# La media se toma solo dentro de la hoja: el fondo no marca el borde como si fuera nervadura.
	media = cv2.GaussianBlur(l * alfa, (0, 0), 3) / np.maximum(cv2.GaussianBlur(alfa, (0, 0), 3), 1e-3)
	nervio = np.clip((l - media) * alfa / 0.09, -1, 1).astype(np.float32)
	dentro = cv2.distanceTransform(alfa.astype(np.uint8), cv2.DIST_L2, 5)
	lomo = np.sqrt(np.clip(dentro / 9.0, 0, 1)).astype(np.float32)
	h = cv2.GaussianBlur(nervio * 0.7 + lomo * 1.6, (0, 0), 0.8)
	dx = cv2.Sobel(h, cv2.CV_32F, 1, 0) / 8
	dy = cv2.Sobel(h, cv2.CV_32F, 0, 1) / 8
	v = np.dstack([-dx * 3.5, dy * 3.5, np.ones_like(h)])
	v = v / np.linalg.norm(v, axis=2, keepdims=True) * 0.5 + 0.5
	rough = np.clip(0.52 + (1 - lomo) * 0.14 + np.clip(nervio, 0, 1) * 0.16 + np.clip(-nervio, 0, 1) * 0.08, 0.3, 0.9)
	grosor = np.clip(0.25 + lomo * 0.35 + np.clip(nervio, 0, 1) * 0.4, 0, 1)
	path = os.path.join(NAT, name + '_relieve.png')
	save_png(path, np.dstack([v[..., 0], v[..., 1], rough, grosor]).astype(np.float32))
	write_import(path, hq=True)
	imp = open(path + '.import').read()
	if 'fix_alpha_border' not in imp:  # A es grosor: que no pise los otros canales
		open(path + '.import', 'w').write(imp.replace('compress/normal_map=2', 'compress/normal_map=2\nprocess/fix_alpha_border=false'))


if __name__ == '__main__':
	for name in PLANOS:
		rehacer(name)
	nuevos()
	for name in HOJAS:
		if os.path.exists(os.path.join(NAT, name + '_albedo.png')):
			follaje(name)
	print('listo')
