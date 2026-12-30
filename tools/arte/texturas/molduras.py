#!/usr/bin/env python3
"""Trim sheet «molduras»: ocho tiras de 2 m × 0,25 m que se repiten a lo largo (U). Una sola textura para todos los bordes.

  python3 tools/arte/texturas/molduras.py

De arriba abajo: 0 cornisa con dentículos · 1 greca tallada · 2 viga labrada · 3 tablón con clavos · 4 fleje de hierro ·
5 fleje con runas de oro viejo · 6 paño a rayas con flecos · 7 ladrillo a sardinel."""
import numpy as np
from lib import Tex, blur, col, derive, finish, mix, smooth

N, B = 2048, 256


def tira(t, fn):
	"""fn(x en metros, y 0..1 dentro de la tira) -> altura (m)"""
	x = (np.arange(N) + .5) / N * 2.0
	y = (np.arange(B) + .5) / B
	return fn(*np.meshgrid(x, y)).astype(np.float32)


def perfil(y, a, b, s=.03):
	return smooth(a - s, a + s, y) * (1 - smooth(b - s, b + s, y))


def cada(x, paso, ancho, s=.004):
	d = np.abs((x / paso) % 1 - .5) * paso
	return 1 - smooth(ancho / 2 - s, ancho / 2 + s, d)


def cornisa(x, y):
	return .05 * perfil(y, .04, .3) + .03 * perfil(y, .3, .44) + .035 * perfil(y, .5, .8) * cada(x, .125, .075) + .02 * perfil(y, .84, .97)


def greca(x, y):
	u = (x / .25) % 1
	v = (y - .2) / .6
	en = lambda a, b, c, d: perfil(u, a, b, .015) * perfil(v, c, d, .02)
	llave = np.maximum.reduce([en(-.1, 1.1, -.02, .14), en(.0, .14, 0, 1.0), en(.0, .8, .86, 1.0), en(.66, .8, .3, 1.0), en(.3, .8, .3, .44), en(.3, .44, .3, .7)])
	return .03 * (perfil(y, .02, .12) + perfil(y, .88, .98)) + .022 * llave


def viga(x, y):
	u = (x / .4) % 1 - .5
	v = (y - .5) * .625
	rombo = 1 - smooth(.16, .2, np.abs(u) * .4 / .4 + np.abs(v))
	hueco = 1 - smooth(.07, .1, np.abs(u) + np.abs(v))
	return .035 * perfil(y, .06, .94, .05) - .014 * perfil(y, .16, .84) + .014 * rombo * perfil(y, .16, .84) - .01 * hueco


def tablon(x, y):
	h = .03 * perfil(y, .03, .48) + .026 * perfil(y, .52, .97)
	h = h * (1 - .9 * cada(x + .1, 1.0, .008) * (y < .5)) * (1 - .9 * cada(x + .55, 1.0, .008) * (y >= .5))
	return h


def clavos(x, y, paso, filas, r):
	h = 0
	for f in filas:
		dx = (((x / paso) % 1) - .5) * paso
		d = np.hypot(dx, (y - f) * .25)
		h = np.maximum(h, np.sqrt(np.clip(r * r - d * d, 0, None)))
	return h


def fleje(x, y):
	return .012 * perfil(y, .06, .94) + .008 * (perfil(y, .06, .16) + perfil(y, .84, .94)) + clavos(x, y, .2, (.5,), .02)


def runas(x, y):
	rng = np.random.default_rng(7)
	h = .014 * perfil(y, .06, .94) + .008 * (perfil(y, .06, .14) + perfil(y, .86, .94))
	trazo = np.zeros_like(x)
	for i in range(10):
		cx = .1 + i * .2
		P = rng.uniform((-.045, .28), (.045, .72), (5, 2))
		for a, b in ((P[0], P[1]), (P[1], P[2]), (P[3], P[4]), (np.array((0, .24)), np.array((0, .76)))):
			ax, ay, bx, by = cx + a[0], a[1] * .25, cx + b[0], b[1] * .25
			L = (bx - ax) ** 2 + (by - ay) ** 2 + 1e-9
			k = np.clip(((x - ax) * (bx - ax) + (y * .25 - ay) * (by - ay)) / L, 0, 1)
			d = np.hypot(x - ax - k * (bx - ax), y * .25 - ay - k * (by - ay))
			trazo = np.maximum(trazo, 1 - smooth(.004, .007, d))
	runas.trazo = trazo
	return h - .007 * trazo


def pano(x, y):
	onda = .006 * np.sin(x * np.pi * 10) * (1 - y * .3)
	fleco = np.where(y > .8, cada(x, .02, .013, .002), 1)
	pano.fleco = fleco
	return .014 * perfil(y, .0, 1.0, .02) * fleco + onda + .006 * perfil(y, .02, .1) + .005 * perfil(y, .74, .8)


def sardinel(x, y):
	return .03 * perfil(y, .05, .95, .02) * cada(x, .0833, .072, .003)


def main():
	t = Tex('molduras', N, 2.0)
	H = np.vstack([tira(t, f) for f in (cornisa, greca, viga, tablon, fleje, runas, pano, sardinel)])
	id_ = np.repeat(np.arange(8), B)[:, None] * np.ones((1, N), int)
	piedra, madera, metal, tela, ladrillo = (np.isin(id_, k).astype(np.float32) for k in ((0, 1), (2, 3), (4, 5), (6,), (7,)))
	grano = t.fbm(40, 4)
	veta = t.fbm(4, 4, fy=160)
	H += piedra * (grano * .0022 + t.fbm(12, 3) * .0025) + madera * veta * .0035 + metal * t.fbm(60, 3) * .0008 + ladrillo * grano * .003 + tela * t.fbm(160, 2) * .001
	nrm, ao = derive(t, H)[:2]
	x = (np.arange(N) + .5) / N * 2.0
	raya = ((x / .2) % 1 < .5)[None, :] * np.ones((N, 1))
	pieza = np.random.default_rng(3).uniform(-1, 1, 24)[(x / .0833).astype(int) % 24][None, :] * np.ones((N, 1))
	A = np.zeros((N, N, 3), np.float32)
	for m, c, v in ((piedra, '7b756c', grano * .10), (madera, '4c3826', veta * .28), (metal, '3b3d42', t.fbm(8, 4) * .22),
		(tela, '6a2230', t.fbm(6, 3) * .12), (ladrillo, '5d3a30', pieza * .2 + grano * .12)):
		A += m[..., None] * col(c) * (1 + v)[..., None]
	A = np.where((tela * (1 - raya))[..., None] > 0, col('b9a47c') * (1 + t.fbm(6, 3) * .1)[..., None], A)
	oro = np.zeros((N, N), np.float32)
	oro[5 * B:6 * B] = runas.trazo
	A = A * (1 - oro[..., None]) + col('b98a3c') * oro[..., None]
	junta = ladrillo * (1 - smooth(.004, .02, H))
	A = A * (1 - junta[..., None]) + col('6d675f') * junta[..., None]
	alto = blur(H, 6)
	A *= (1 + np.clip((H - alto) * 22, -.35, .3))[..., None] * (.55 + .45 * ao)[..., None]
	rough = piedra * .84 + madera * .72 + metal * .46 + tela * .95 + ladrillo * .9 + grano * .05 - oro * .12
	finish(t, np.clip(A, 0, 1).astype(np.float32), nrm, ao, np.clip(rough, .2, 1).astype(np.float32), metal.astype(np.float32))


if __name__ == '__main__':
	main()
