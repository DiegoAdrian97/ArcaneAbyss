"""Naturaleza: atlas pintados, malla con colores/normales propias, troncos, rocas, cartas de hojas,
export GLB con LODs, impostores y materiales de preview. Ejes Blender (Z arriba, frente +Y).

COLOR_0: R = oclusión (copa), G = musgo/nieve, B = canto, A = peso de viento.
"""
import math
import os
import random

import kit
from kit import bpy, bmesh, np, Vector, Matrix, noise, BVHTree
import cv2
from scipy.ndimage import distance_transform_edt

TEX = os.path.join(kit.RAIZ, "assets/textures/nat")
SALIDA = os.path.join(kit.RAIZ, "assets/models/nat")
UP = Vector((0, 0, 1))
TAU = math.tau

# ====================================================================== atlas pintados


def hexa(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)


class Lienzo:
    """Color + alfa + altura, pintado a 2x con cv2."""

    def __init__(self, w, h):
        self.w, self.h = w, h
        self.c = np.zeros((h * 2, w * 2, 3), np.uint8)
        self.a = np.zeros((h * 2, w * 2), np.uint8)
        self.z = np.zeros((h * 2, w * 2), np.uint8)

    def poli(self, pts, color, z):
        p = (np.array(pts) * 32).astype(np.int32)  # *2 de supersample, *16 subpíxel
        col = tuple(int(max(0, min(255, v))) for v in color)
        cv2.fillPoly(self.c, [p], col, cv2.LINE_8, 4)
        cv2.fillPoly(self.a, [p], 255, cv2.LINE_8, 4)
        cv2.fillPoly(self.z, [p], int(max(0, min(255, z))), cv2.LINE_8, 4)

    def linea(self, pts, color, grosor, z, afina=0.6):
        n = len(pts) - 1
        for i, (a, b) in enumerate(zip(pts, pts[1:])):
            a, b = np.array(a, float), np.array(b, float)
            d = b - a
            l = np.hypot(*d) or 1
            o = np.array((-d[1], d[0])) / l
            g0 = grosor * (1 - afina * i / n) / 2
            g1 = grosor * (1 - afina * (i + 1) / n) / 2
            self.poli([a + o * g0, b + o * g1 + d / l * .7, b - o * g1 + d / l * .7, a - o * g0], color, z)

    def hoja(self, base, ang, largo, ancho, color, z, lobulos=0.0, curva=0.0):
        """Hoja pintada: mitad iluminada / mitad en sombra, base oscura, nervio claro."""
        d = np.array((math.cos(ang), math.sin(ang)))
        o = np.array((-d[1], d[0]))
        n = 12
        centro, izq, der = [], [], []
        for i in range(n + 1):
            t = i / n
            c = np.array(base) + d * largo * t + o * curva * largo * math.sin(t * math.pi)
            w = ancho / 2 * math.sin(math.pi * min(.97, t * .93 + .03)) ** .75 * (1.15 - .45 * t)
            if lobulos:
                w *= 1 + lobulos * math.sin(t * 17) * (t < .9)
            centro.append(c)
            izq.append(c + o * w)
            der.append(c - o * w)
        claro = 1.1 if o[1] < 0 else .82  # la mitad que mira arriba recibe luz
        for i in range(n):
            t = (i + .5) / n
            v = .74 + .42 * t
            self.poli([centro[i], izq[i], izq[i + 1], centro[i + 1]], color * v * claro, z + 26 * t)
            self.poli([centro[i], der[i], der[i + 1], centro[i + 1]], color * v * (1.92 - claro), z + 26 * t - 8)
        self.linea(centro[:-1], color * 1.38, max(1.0, ancho * .07), z + 30, .8)

    def guardar(self, nombre, normal=True, fuerza=2.2):
        def baja(m):
            return cv2.resize(m, (self.w, self.h), interpolation=cv2.INTER_AREA)
        a = baja(self.a).astype(np.float32) / 255
        cp = baja((self.c * (self.a[..., None] > 0)).astype(np.uint8)).astype(np.float32)
        col = cp / np.maximum(a[..., None], 1e-3)
        # sangrado de color bajo el alfa: evita halos en los mipmaps
        vacio = a < .25
        idx = distance_transform_edt(vacio, return_distances=False, return_indices=True)
        col = col[idx[0], idx[1]]
        # grano de pincel
        rng = np.random.default_rng(len(nombre))
        g = cv2.resize(rng.random((self.h // 6, self.w // 6)).astype(np.float32), (self.w, self.h),
                       interpolation=cv2.INTER_CUBIC)
        col = np.clip(col * (.86 + .28 * g[..., None]), 0, 255)
        os.makedirs(TEX, exist_ok=True)
        rgba = np.dstack((col[..., ::-1], a * 255)).astype(np.uint8)
        cv2.imwrite(os.path.join(TEX, nombre + "_albedo.png"), rgba)
        if normal:
            z = baja(self.z).astype(np.float32) / 255
            z = cv2.GaussianBlur(z[idx[0], idx[1]], (0, 0), 1.6)
            dx = cv2.Sobel(z, cv2.CV_32F, 1, 0) * fuerza
            dy = cv2.Sobel(z, cv2.CV_32F, 0, 1) * fuerza
            n = np.dstack((-dx, dy, np.ones_like(z)))
            n /= np.linalg.norm(n, axis=2, keepdims=True)
            cv2.imwrite(os.path.join(TEX, nombre + "_normal.png"), ((n[..., ::-1] * .5 + .5) * 255).astype(np.uint8))


def _jit(rng, color, k=0.14):
    return color * (1 + rng.uniform(-k, k)) * np.array((1 + rng.uniform(-.06, .06), 1, 1 + rng.uniform(-.06, .06)))


def _ramillete(L, rng, ox, oy, s, base, largo_h, ancho_h, n_ramas, lobulos=0.0, bayas=None):
    """Racimo de hojas en el cuadrante (ox,oy) de lado s; el tallo entra por abajo al centro."""
    raiz = np.array((ox + s / 2, oy + s * .97))
    centro = np.array((ox + s / 2, oy + s * .48))
    madera = hexa("3a2e22")
    puntas = []
    for i in range(n_ramas):
        ang = -math.pi / 2 + (i / (n_ramas - 1) - .5) * 3.3 + rng.uniform(-.2, .2)
        fin = centro + np.array((math.cos(ang), math.sin(ang))) * s * rng.uniform(.2, .34)
        med = (raiz + fin) / 2 + np.array((rng.uniform(-s, s) * .08, rng.uniform(-s, s) * .05))
        L.linea([raiz, med, fin], madera, s * .022, 40)
        puntas.append((med, fin))
    for capa, (valor, n) in enumerate(((.58, 9), (.85, 8), (1.12, 6))):
        for med, fin in puntas:
            for _ in range(n):
                t = rng.random()
                p = med + (fin - med) * t * 1.05
                p = p + np.array((rng.uniform(-s, s) * .06, rng.uniform(-s, s) * .06))
                fuera = math.atan2(p[1] - centro[1], p[0] - centro[0])
                ang = fuera + rng.uniform(-.9, .9)
                ang += .35 * math.cos(ang)  # caen un poco por humedad
                lh = s * largo_h * rng.uniform(.75, 1.2)
                luz = 1.12 - .3 * (p[1] - oy) / s
                L.hoja(p, ang, lh, lh * ancho_h, _jit(rng, base) * valor * luz, 50 + capa * 60, lobulos,
                       rng.uniform(-.1, .1))
        if bayas is not None and capa == 1:
            for med, fin in puntas[::2]:
                for _ in range(5):
                    p = fin + np.array((rng.uniform(-s, s) * .05, rng.uniform(-s, s) * .05))
                    r = s * .016
                    L.poli([p + (math.cos(a) * r, math.sin(a) * r) for a in np.linspace(0, TAU, 9)], bayas, 210)
                    L.poli([p + (math.cos(a) * r * .35 - r * .3, math.sin(a) * r * .35 - r * .3)
                            for a in np.linspace(0, TAU, 7)], bayas * 1.7, 230)


def _atlas_hojas(nombre, color, largo_h, ancho_h, lobulos=0.0, bayas=None, seed=1):
    rng = random.Random(seed)
    L = Lienzo(1024, 1024)
    for i in range(4):
        _ramillete(L, rng, (i % 2) * 512, (i // 2) * 512, 512, hexa(color), largo_h, ancho_h, 7, lobulos,
                   hexa(bayas) if bayas else None)
    L.guardar(nombre)


def _atlas_agujas(nombre, color, nieve=False, seed=2):
    """4 ramas de conífera vistas desde arriba; base abajo, punta arriba."""
    rng = random.Random(seed)
    L = Lienzo(1024, 1024)
    base = hexa(color)
    for q in range(4):
        ox, oy = (q % 2) * 512, (q // 2) * 512
        eje = [np.array((ox + 256 + math.sin(t * 3 + q) * 14 * t, oy + 508 - 490 * t)) for t in np.linspace(0, 1, 9)]
        ramitas = []
        for k in range(1, 20):
            t = k / 20
            p = np.array((np.interp(t, np.linspace(0, 1, 9), [e[0] for e in eje]), oy + 508 - 490 * t))
            for lado in (-1, 1):
                l = 225 * (1 - t * .82) * rng.uniform(.75, 1.1)
                ang = -math.pi / 2 + lado * rng.uniform(.8, 1.15)
                fin = p + np.array((math.cos(ang) * l, math.sin(ang) * l * .85 + 14 * rng.random()))
                ramitas.append((p, fin))
        L.linea(eje, hexa("34281d"), 15, 60, .85)
        for capa, valor in enumerate((.6, .88, 1.18)):
            for a, b in ramitas + [(eje[-3], eje[-1] + (0, -6))]:
                d = b - a
                ang = math.atan2(d[1], d[0])
                l = np.hypot(*d)
                if capa == 1:
                    L.linea([a, b], hexa("3b2f22"), 4.5, 90, .7)
                for _ in range(int(l * .3)):
                    t = rng.random()
                    p = a + d * t + (0, (capa - 1) * 3)
                    an = ang + rng.choice((-1, 1)) * rng.uniform(.35, 1.0)
                    ll = rng.uniform(16, 30) * (1 - .35 * t)
                    fin = p + np.array((math.cos(an), math.sin(an))) * ll
                    L.linea([p, fin], _jit(rng, base) * valor * (.85 + .35 * t), 3.6, 60 + capa * 55, .7)
        if nieve:
            for a, b in ramitas + [(eje[0], eje[-1])]:
                for _ in range(4):
                    t = rng.uniform(.1, .85)
                    p = a + (b - a) * t
                    r = rng.uniform(9, 21) * (1.05 - .5 * t)
                    pts = [p + (math.cos(an) * r * 1.25 * rng.uniform(.8, 1.2), math.sin(an) * r * .75 * rng.uniform(.8, 1.2))
                           for an in np.linspace(0, TAU, 10)[:-1]]
                    L.poli([q_ + (2, 5) for q_ in pts], hexa("7d8c9e"), 200)
                    L.poli(pts, hexa("c3ccd6") * rng.uniform(.93, 1.05), 235)
    L.guardar(nombre)


def _atlas_helecho():
    rng = random.Random(3)
    L = Lienzo(1024, 1024)
    base = hexa("496330")
    for q in range(2):
        cx = 256 + q * 512
        eje = lambda t: np.array((cx + math.sin(t * 2.6 + q * 2) * 22 * t, 1016 - 1000 * t))
        L.linea([eje(t) for t in np.linspace(0, .97, 14)], hexa("4a3d22"), 17, 120, .85)
        n = 24
        for k in range(n):
            t = .08 + .9 * k / n
            largo = 236 * math.sin(math.pi * min(1, t * .82 + .14)) ** 1.3 * (1.02 - .25 * t)
            for lado in (-1, 1):
                p = eje(t + (lado > 0) * .016)
                ang = -math.pi / 2 + lado * (1.32 - .55 * t) + rng.uniform(-.08, .08)
                col = _jit(rng, base, .1) * (.78 + .5 * t)
                L.hoja(p, ang, largo, 46 * (1 - .55 * t) + 8, col, 70 + rng.random() * 60, .34, lado * .07)
        L.hoja(eje(.96), -math.pi / 2, 52, 20, base * 1.3, 150)
    L.guardar("helecho")


def _atlas_junco():
    rng = random.Random(4)
    L = Lienzo(1024, 1024)
    for q in range(4):
        x0 = q * 256
        for i in range(13 if q < 3 else 7):
            x = x0 + 128 + rng.uniform(-40, 40)
            alto = rng.uniform(560, 1000)
            desv = rng.uniform(-105, 105)
            pts = [np.array((x + desv * t * t, 1022 - alto * t)) for t in np.linspace(0, 1, 9)]
            col = _jit(rng, hexa("606034"), .2) * (.65 + .55 * i / 13)
            L.linea(pts, col, rng.uniform(13, 22), 50 + i * 12, .93)
            L.linea(pts[1:-2], col * 1.32, 3, 60 + i * 12)
        if q == 3:  # totoras
            for dx, alto in ((-45, 930), (30, 760), (5, 640)):
                x = x0 + 128 + dx
                L.linea([(x, 1022), (x + dx * .2, 1022 - alto)], hexa("6b6638"), 9, 180, .3)
                tx, ty = x + dx * .2, 1022 - alto
                for k, v in ((0, .8), (-6, 1.0), (-11, 1.25)):
                    w = 21 if k == 0 else 15 if k == -6 else 5
                    L.poli([(tx - w + k, ty), (tx - w * .7 + k, ty - 14), (tx + w * .7 + k, ty - 14),
                            (tx + w + k, ty), (tx + w + k, ty + 108), (tx + w * .6 + k, ty + 122),
                            (tx - w * .6 + k, ty + 122), (tx - w + k, ty + 108)], hexa("503423") * v, 210 - k)
    L.guardar("junco")


def _atlas_flor():
    rng = random.Random(5)
    L = Lienzo(1024, 1024)
    for q, (petalo, n, centro) in enumerate((("8b6a98", 6, "c9a64a"), ("bdb49c", 9, "8a6a2c"))):
        cx, cy = 256 + q * 512, 256
        for capa, (l, v) in enumerate(((235, .72), (190, 1.0))):
            for k in range(n):
                a = TAU * (k + capa * .5) / n + rng.uniform(-.1, .1)
                L.hoja((cx, cy), a, l * rng.uniform(.88, 1.05), l * (.52 if q == 0 else .34),
                       _jit(rng, hexa(petalo), .1) * v, 80 + capa * 60)
        for _ in range(60):
            a, r = rng.random() * TAU, math.sqrt(rng.random()) * 46
            p = np.array((cx + math.cos(a) * r, cy + math.sin(a) * r))
            L.poli([p + (math.cos(t) * 9, math.sin(t) * 9) for t in np.linspace(0, TAU, 8)],
                   hexa(centro) * rng.uniform(.6, 1.3), 220)
    for i in range(5):  # hoja basal (abajo izquierda)
        L.hoja((256, 1015), -math.pi / 2 + (i - 2) * .42, 430 - abs(i - 2) * 60, 130,
               _jit(rng, hexa("46572e")), 80 + i * 20)
    L.poli([(512, 512), (1024, 512), (1024, 1024), (512, 1024)], hexa("46512c"), 60)  # tallo (opaco)
    L.guardar("flor")


def _atlas_campo():
    """Plantas de campo. Arriba: cabeza de girasol, espiga; abajo: hoja ancha, vara de lavanda."""
    rng = random.Random(9)
    L = Lienzo(1024, 1024)
    for capa, (l, v) in enumerate(((250, .8), (215, 1.05))):
        for k in range(19):
            a = TAU * (k + capa * .5) / 19 + rng.uniform(-.06, .06)
            L.hoja((256, 256), a, l * rng.uniform(.9, 1.02), 62, _jit(rng, hexa("d99a1c"), .08) * v, 80 + capa * 50)
    for k in range(420):
        r = 118 * math.sqrt(k / 420)
        a = k * 2.39996
        p = np.array((256 + math.cos(a) * r, 256 + math.sin(a) * r))
        L.poli([p + (math.cos(t) * 7, math.sin(t) * 7) for t in np.linspace(0, TAU, 7)],
               hexa("4a2f1a") * (.6 + .9 * (r / 118) ** 2) * rng.uniform(.8, 1.2), 200 - r * .4)
    for i in range(3):  # tres espigas con su caña
        x0, x1 = 660 + i * 110, 640 + i * 128
        L.linea([(x0, 511), ((x0 + x1) / 2 + 4, 330), (x1, 190)], hexa("a88b46"), 11, 60, .4)
        for k in range(15):
            t = k / 14
            y = 215 - t * 175
            for lado in (-1, 1):
                L.hoja((x1 + lado * 3, y), -math.pi / 2 + lado * .5, 46, 19, _jit(rng, hexa("c9a552")) * (.8 + .3 * t), 110 + k * 4)
                L.linea([(x1 + lado * 12, y - 30), (x1 + lado * 30, y - 92)], hexa("cdb46c"), 3.2, 90, .7)
    for i in range(5):
        L.hoja((256, 1015), -math.pi / 2 + (i - 2) * .5, 440 - abs(i - 2) * 60, 170, _jit(rng, hexa("5b6e2e")), 80 + i * 20)
    for i in range(4):
        x0, x1 = 700 + i * 48, 610 + i * 105
        L.linea([(x0, 1023), ((x0 + x1) / 2, 860), (x1, 700)], hexa("6d7850"), 8, 60, .3)
        for k in range(16):
            for lado in (-1, 0, 1):
                L.hoja((x1 + lado * 10 + (x0 - x1) * k * .012, 760 - k * 14), -math.pi / 2 + lado * .8 + rng.uniform(-.2, .2), 34, 21,
                       _jit(rng, hexa("7a62b0"), .16) * (.75 + .03 * k), 120 + k * 5)
    L.guardar("campo")


def _atlas_nenufar():
    rng = random.Random(6)
    L = Lienzo(1024, 1024)
    c = np.array((256.0, 256.0))
    angs = np.linspace(.22, TAU - .22, 60)
    borde = [c + np.array((math.cos(a), math.sin(a))) * 244 * (1 + rng.uniform(-.02, .02)) for a in angs]
    for k, v in ((1.0, .62), (.95, .9), (.7, 1.02), (.4, 1.12)):
        L.poli([c] + [c + (p - c) * k for p in borde], hexa("3d5230") * v, 60 + (1 - k) * 90)
    for a in np.linspace(.4, TAU - .4, 13):
        fin = c + np.array((math.cos(a), math.sin(a))) * 225
        L.linea([c, (c + fin) / 2 + (rng.uniform(-9, 9), rng.uniform(-9, 9)), fin], hexa("6d8248"), 9, 150, .9)
    for _ in range(40):
        a, r = rng.uniform(.4, TAU - .4), rng.uniform(40, 230)
        p = c + np.array((math.cos(a), math.sin(a))) * r
        L.poli([p + (math.cos(t) * 8, math.sin(t) * 6) for t in np.linspace(0, TAU, 8)], hexa("4d4a28"), 100)
    for k in range(3):  # pétalos (cuadrante 1)
        L.hoja((768, 500), -math.pi / 2, 470 - k * 90, 250 - k * 60, hexa("c4a8b8") * (.8 + k * .16), 80 + k * 60)
    L.guardar("nenufar")


def _atlas_enredadera():
    """Cuadrantes: columnas 0,1 = guías de hiedra; 2,3 = musgo colgante (tiras verticales)."""
    rng = random.Random(8)
    L = Lienzo(1024, 1024)
    for q in range(2):
        x0 = q * 256
        for _ in range(2):
            f = rng.random() * 6
            pts = [np.array((x0 + 128 + math.sin(t * 9 + f) * 45, 6 + t * 1012)) for t in np.linspace(0, 1, 24)]
            L.linea(pts, hexa("3b3022"), 9, 50, .7)
            for p in pts[1:]:
                for _ in range(2):
                    l = rng.uniform(40, 75)
                    ang = math.pi / 2 + rng.choice((-1, 1)) * rng.uniform(.3, 1.3)
                    L.hoja(p, ang, l, l * .85, _jit(rng, hexa("3d5430"), .22), rng.uniform(80, 200), .12)
    for q in (2, 3):
        x0 = q * 256
        for i in range(60):
            x = x0 + 128 + rng.gauss(0, 42)
            x = max(x0 + 12, min(x0 + 244, x))
            largo = rng.uniform(300, 1000) * (1 - abs(x - x0 - 128) / 200)
            f, v = rng.random() * 6, .6 + .6 * i / 60
            pts = [np.array((x + math.sin(t * 7 + f) * 9 * t, 2 + largo * t)) for t in np.linspace(0, 1, 10)]
            col = _jit(rng, hexa("68704a"), .12) * v
            L.linea(pts, col, 6, 60 + i * 2.5, .75)
            for p in pts[1:-1]:
                for _ in range(3):
                    lado = rng.choice((-1, 1))
                    L.linea([p, p + (lado * rng.uniform(6, 17), rng.uniform(8, 30))], col * 1.12, 3.4, 70 + i * 2.5)
    L.guardar("enredadera")


def _atlas_pasto():
    rng = random.Random(9)
    L = Lienzo(128, 512)
    L.poli([(0, 0), (128, 0), (128, 512), (0, 512)], (215, 215, 205), 80)
    for _ in range(40):
        x = rng.uniform(0, 128)
        L.linea([(x, 512), (x + rng.uniform(-8, 8), rng.uniform(0, 250))], np.array((235., 235, 220)) * rng.uniform(.8, 1.1),
                rng.uniform(2, 6), 100)
    L.guardar("pasto", normal=False)


def _atlas_corteza():
    """Solo reserva para preview/impostor mientras no exista pbr/corteza."""
    for nombre, base, seed in (("corteza", "4a3b2e", 11), ("corteza_muerta", "625b52", 12)):
        rng = random.Random(seed)
        L = Lienzo(512, 512)
        L.poli([(0, 0), (512, 0), (512, 512), (0, 512)], hexa(base) * .55, 20)
        for _ in range(420):
            x, y = rng.uniform(0, 512), rng.uniform(0, 512)
            largo, w = rng.uniform(40, 160), rng.uniform(7, 20)
            col = _jit(rng, hexa(base), .2)
            for dx in (-512, 0, 512):
                for dy in (-512, 0, 512):
                    p = [(x + dx + math.sin(t * 5 + x) * 5, y + dy + largo * t) for t in np.linspace(0, 1, 6)]
                    L.linea(p, col * .72, w, 90, .4)
                    L.linea([(a - w * .18, b) for a, b in p], col * 1.18, w * .45, 180, .5)
        L.guardar(nombre, fuerza=4.0)


def atlas(solo=None):
    hechos = {
        "hojas": lambda: _atlas_hojas("hojas", "526032", .15, .62, .2),
        "hojas_oscuras": lambda: _atlas_hojas("hojas_oscuras", "3a4a2e", .14, .56, .15, seed=21),
        "hojas_pantano": lambda: _atlas_hojas("hojas_pantano", "585c38", .2, .3, seed=22),
        "arbusto": lambda: _atlas_hojas("arbusto", "48552f", .11, .66, bayas="6e2f35", seed=23),
        "agujas": lambda: _atlas_agujas("agujas", "3b5238"),
        "agujas_nevadas": lambda: _atlas_agujas("agujas_nevadas", "44594e", nieve=True),
        "hojas_otono": lambda: _atlas_hojas("hojas_otono", "9a4a22", .15, .66, .25, seed=31),
        "hojas_doradas": lambda: _atlas_hojas("hojas_doradas", "b98a2c", .105, .8, seed=32),
        "hojas_sauce": lambda: _atlas_hojas("hojas_sauce", "7d8c44", .24, .2, seed=33),
        "hojas_flor": lambda: _atlas_hojas("hojas_flor", "c98a9c", .085, .95, seed=34),
        "campo": _atlas_campo,
        "helecho": _atlas_helecho, "junco": _atlas_junco, "flor": _atlas_flor, "nenufar": _atlas_nenufar,
        "enredadera": _atlas_enredadera, "pasto": _atlas_pasto, "corteza": _atlas_corteza,
    }
    for n, f in hechos.items():
        if not solo or n in solo:
            f()
            print("atlas", n)


# ====================================================================== malla


class Malla:
    def __init__(self, nombre):
        self.nombre = nombre
        self.v, self.col, self.n = [], [], []  # por vértice (n=None → normal de la malla)
        self.f, self.uv, self.fm, self.liso = [], [], [], []
        self.mats = []

    def mat(self, nombre):
        if nombre not in self.mats:
            self.mats.append(nombre)
        return self.mats.index(nombre)

    def vert(self, p, col=(1, 0, 0, 0), n=None):
        self.v.append(Vector(p))
        self.col.append(tuple(col))
        self.n.append(None if n is None else Vector(n))
        return len(self.v) - 1

    def cara(self, idx, uvs, mat, liso=True):
        self.f.append(list(idx))
        self.uv.append(list(uvs))
        self.fm.append(self.mat(mat))
        self.liso.append(liso)

    def tris(self):
        return sum(len(f) - 2 for f in self.f)

    # ---- tubo con radio variable (ramas finas, tallos, raíces colgantes)
    def tubo(self, pts, radios, seg, mat, viento=(0, 0), ao=(1, 1), musgo=0.0, punta=True, liso=True, fila_uv=None):
        pts = [Vector(p) for p in pts]
        n = len(pts)
        ref, aros, largo = None, [], 0.0
        vueltas = max(1, round(TAU * radios[0] / kit.UV_M))
        for i, p in enumerate(pts):
            d = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized()
            ref = (d.orthogonal() if ref is None else ref - d * ref.dot(d)).normalized()
            otro = d.cross(ref)
            t = i / (n - 1)
            if i:
                largo += (p - pts[i - 1]).length
            col = (ao[0] + (ao[1] - ao[0]) * t, musgo, 0, viento[0] + (viento[1] - viento[0]) * t)
            if punta and i == n - 1:
                aros.append(([self.vert(p, col)], largo / kit.UV_M))
                continue
            aros.append(([self.vert(p + (ref * math.cos(TAU * k / seg) + otro * math.sin(TAU * k / seg)) * radios[i],
                                    col) for k in range(seg)], largo / kit.UV_M))
        for (A, va), (B, vb) in zip(aros, aros[1:]):
            for k in range(seg):
                u0, u1 = vueltas * k / seg, vueltas * (k + 1) / seg
                if len(B) == 1:
                    self.cara((A[k], A[(k + 1) % seg], B[0]), ((u0, va), (u1, va), ((u0 + u1) / 2, vb)), mat, liso)
                else:
                    self.cara((A[k], A[(k + 1) % seg], B[(k + 1) % seg], B[k]),
                              ((u0, va), (u1, va), (u1, vb), (u0, vb)), mat, liso)

    # ---- carta de hojas: base → punta, con pliegue y curvatura
    def carta(self, base, eje, normal, ancho, largo, uvq, mat, centro=None, curva=0.15, pliegue=0.12,
              segs=1, viento=(0.3, 1.0), ao=1.0, ao_base=0.8, musgo=0.0, angosta=0.0):
        eje = Vector(eje).normalized()
        nor = Vector(normal)
        nor = (nor - eje * nor.dot(eje))
        nor = nor.normalized() if nor.length > 1e-4 else eje.orthogonal().normalized()
        lado = eje.cross(nor)
        u0, v0, u1, v1 = uvq
        filas = []
        for k in range(segs + 1):
            t = k / segs
            c = Vector(base) + eje * largo * t + nor * largo * curva * math.sin(t * math.pi * .8)
            w = ancho / 2 * (1 - angosta * t)
            fila = []
            for s in (-1, 0, 1):
                p = c + lado * s * w - nor * abs(s) * ancho * pliegue
                if centro is not None:
                    d = (p - Vector(centro)).normalized()
                    vn = (d * .75 + nor * .25 + UP * .3).normalized()
                else:
                    vn = (nor + lado * s * .3 + UP * .5).normalized()
                col = (ao * (ao_base + (1 - ao_base) * t), musgo, 0, viento[0] + (viento[1] - viento[0]) * t)
                fila.append((self.vert(p, col, vn), (u0 + (u1 - u0) * (s + 1) / 2, v0 + (v1 - v0) * t)))
            filas.append(fila)
        for k in range(segs):
            for s in (0, 1):
                q = (filas[k][s], filas[k][s + 1], filas[k + 1][s + 1], filas[k + 1][s])
                self.cara([a[0] for a in q], [a[1] for a in q], mat)

    # ---- vuelca arrays (verts, tris) con UV dada por cara
    def volcar(self, verts, caras, uvs, mat, col, liso=True):
        base = len(self.v)
        for p, c in zip(verts, col):
            self.vert(p, c)
        for f, uv in zip(caras, uvs):
            self.cara([base + i for i in f], uv, mat, liso)

    def caja_uv(self, verts, caras, escala=2.0):
        """UV por proyección de caja; escala = metros por unidad UV."""
        out = []
        for f in caras:
            p = [Vector(verts[i]) for i in f]
            n = (p[1] - p[0]).cross(p[2] - p[0])
            ax = max(range(3), key=lambda i: abs(n[i]))
            a, b = ((1, 2), (0, 2), (0, 1))[ax]
            s = 1 if n[ax] > 0 else -1
            out.append([((q[a] * s * (-1 if ax == 1 else 1)) / escala, q[b] / escala) for q in p])
        return out

    def objeto(self, liso_ang=None):
        me = bpy.data.meshes.new(self.nombre)
        me.from_pydata([tuple(v) for v in self.v], [], self.f)
        for m in self.mats:
            me.materials.append(kit.material(m))
        me.polygons.foreach_set("material_index", self.fm)
        me.polygons.foreach_set("use_smooth", self.liso)
        uvl = me.uv_layers.new(name="UVMap")
        uvl.data.foreach_set("uv", [c for f in self.uv for p in f for c in p])
        atr = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        atr.data.foreach_set("color", [x for f in self.f for i in f for x in self.col[i]])
        me.color_attributes.active_color = atr
        me.color_attributes.render_color_index = 0
        me.update()
        if liso_ang is not None:
            me.set_sharp_from_angle(angle=math.radians(liso_ang))
        if any(n is not None for n in self.n):
            vn = [tuple(v.vector) for v in me.vertex_normals]
            me.normals_split_custom_set([tuple(self.n[i]) if self.n[i] is not None else vn[i]
                                         for f in self.f for i in f])
        ob = bpy.data.objects.new(self.nombre, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob

    def hornear(self, indices, dist=1.0, n=14, suelo=True, fuerza=1.0):
        """Multiplica R por la oclusión por rayos en los vértices dados."""
        polys = self.f
        verts = list(self.v)
        if suelo:
            k = len(verts)
            verts += [Vector((x, y, -.05)) for x, y in ((-30, -30), (30, -30), (30, 30), (-30, 30))]
            polys = polys + [[k, k + 1, k + 2, k + 3]]
        arbol = BVHTree.FromPolygons(verts, polys)
        nor = [Vector() for _ in self.v]
        for f in self.f:
            a, b, c = self.v[f[0]], self.v[f[1]], self.v[f[2]]
            fn = (b - a).cross(c - a)
            for i in f:
                nor[i] += fn
        dirs = []
        for i in range(n):
            r, t = math.sqrt((i + .5) / n), i * 2.399963
            dirs.append((r * math.cos(t), r * math.sin(t), math.sqrt(1 - r * r)))
        for i in indices:
            z = nor[i].normalized() if nor[i].length > 0 else UP
            t = z.orthogonal().normalized()
            b = z.cross(t)
            o = self.v[i] + z * .02
            occ = 0.0
            for x, y, w in dirs:
                hit = arbol.ray_cast(o, t * x + b * y + z * w, dist)
                if hit[0] is not None:
                    occ += 1 - .5 * hit[3] / dist
            c = self.col[i]
            self.col[i] = (c[0] * max(.18, 1 - occ / n * fuerza), c[1], c[2], c[3])

    def musgo_arriba(self, indices, verts_normales, k=1.0, bajo=0.0):
        for i, nz in zip(indices, verts_normales):
            p = self.v[i]
            ruido = noise.noise(p * 1.7) * .5 + noise.noise(p * 4.3) * .25
            g = max(0.0, (nz - .1) / .7) * (.6 + ruido * 1.8)
            if bajo:
                g += max(0.0, 1 - p.z / bajo) * (.5 + ruido * 1.6)
            c = self.col[i]
            self.col[i] = (c[0], min(1.0, max(0.0, g * k)), c[2], c[3])


# ====================================================================== piel fundida (troncos, rocas)


def _evaluar(me, mods):
    ob = bpy.data.objects.new("tmp", me)
    bpy.context.scene.collection.objects.link(ob)
    for tipo, props in mods:
        m = ob.modifiers.new(tipo, tipo)
        for k, v in props.items():
            setattr(m, k, v)
    bm = bmesh.new()
    bm.from_object(ob, bpy.context.evaluated_depsgraph_get())
    bpy.data.objects.remove(ob)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    out = bpy.data.meshes.new("ev")
    bm.to_mesh(out)
    bm.free()
    return out


def remallar(solidos, voxel):
    """solidos: [(verts, faces)] cerrados → malla fundida por voxeles."""
    vs, fs = [], []
    for v, f in solidos:
        k = len(vs)
        vs += [tuple(p) for p in v]
        fs += [[k + i for i in c] for c in f]
    me = bpy.data.meshes.new("s")
    me.from_pydata(vs, [], fs)
    return _evaluar(me, [("REMESH", {"mode": "VOXEL", "voxel_size": voxel, "adaptivity": 0.0})])


def decimar(me, tris):
    n = len(me.polygons)
    if n > tris:
        me = _evaluar(me, [("DECIMATE", {"ratio": tris / n})])
    return me


def arrays(me):
    return [v.co.copy() for v in me.vertices], [list(p.vertices) for p in me.polygons]


def normales(me):
    return [Vector(v.vector) for v in me.vertex_normals]


def tubo_cerrado(pts, radios, seg=10, ruido_r=None):
    pts = [Vector(p) for p in pts]
    n = len(pts)
    ref, vs, fs = None, [], []
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized()
        ref = (d.orthogonal() if ref is None else ref - d * ref.dot(d)).normalized()
        otro = d.cross(ref)
        for k in range(seg):
            a = TAU * k / seg
            r = radios[i] * (ruido_r(a, i / (n - 1)) if ruido_r else 1.0)
            vs.append(p + (ref * math.cos(a) + otro * math.sin(a)) * r)
    for i in range(n - 1):
        for k in range(seg):
            a, b = i * seg + k, i * seg + (k + 1) % seg
            fs.append([a, b, b + seg, a + seg])
    fs.append(list(range(seg))[::-1])
    fs.append([(n - 1) * seg + k for k in range(seg)])
    return vs, fs


def uv_por_ramas(verts, caras, ramas):
    """UV cilíndrica siguiendo el segmento de rama más cercano (la veta acompaña la rama)."""
    A, B, info = [], [], []
    for pts, radios in ramas:
        largo = 0.0
        for i in range(len(pts) - 1):
            A.append(pts[i])
            B.append(pts[i + 1])
            info.append((largo, max(1, round(TAU * radios[0] * 1.4 / kit.UV_M)), radios[i]))
            largo += (Vector(pts[i + 1]) - Vector(pts[i])).length
    A, B = np.array(A), np.array(B)
    AB = B - A
    L2 = (AB * AB).sum(1)
    V = np.array(verts)
    out = []
    marcos = []
    for d in AB:
        d = Vector(d).normalized()
        e = Vector((1, 0, 0)) if abs(d.x) < .9 else Vector((0, 1, 0))
        x = (e - d * e.dot(d)).normalized()
        marcos.append((x, d.cross(x), d))
    R = np.array([i[2] for i in info])
    for f in caras:
        P = V[f]
        c = P.mean(0)
        t = np.clip(((c - A) * AB).sum(1) / L2, 0, 1)
        s = int(np.argmin(np.linalg.norm(c - A - t[:, None] * AB, axis=1) - R))
        x, y, d = marcos[s]
        largo, vueltas, _ = info[s]
        us, vs = [], []
        for p in P:
            q = Vector(p) - Vector(A[s])
            us.append(math.atan2(q.dot(y), q.dot(x)) / TAU)
            vs.append((largo + q.dot(d)) / kit.UV_M)
        if max(us) - min(us) > .5:
            us = [u + 1 if u < 0 else u for u in us]
        out.append([(u * vueltas, v) for u, v in zip(us, vs)])
    return out


# ====================================================================== rocas


def bloque_tallado(rng, pos, dim, cortes=7, rot=None, prof=(.72, .98)):
    """Caja/elipsoide cortado por planos: cara de cincel. Devuelve (verts, faces) cerrado."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0)
    for _ in range(cortes):
        n = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-.7, 1))).normalized()
        ext = abs(n.x) + abs(n.y) + abs(n.z)
        d = n * ext * rng.uniform(*prof) * .82
        res = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=d, plane_no=n,
                                     clear_outer=True)
        borde = [e for e in res["geom_cut"] if isinstance(e, bmesh.types.BMEdge) and e.is_valid]
        if borde:
            bmesh.ops.holes_fill(bm, edges=borde)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    M = Matrix.Translation(pos) @ (rot or Matrix()) @ Matrix.Diagonal((dim[0] / 2, dim[1] / 2, dim[2] / 2, 1))
    bm.transform(M)
    bm.verts.index_update()
    out = ([v.co.copy() for v in bm.verts], [[v.index for v in f.verts] for f in bm.faces])
    bm.free()
    return out


def esculpir_roca(me, semilla, estrato=0.55, sal=0.07, rugoso=0.06):
    """Estratos (escalones horizontales) + ruido facetado sobre una malla remallada."""
    nor = normales(me)
    off = Vector((semilla * 3.1, semilla * 1.7, semilla * 5.3))
    for v, n in zip(me.vertices, nor):
        p = v.co
        z = p.z + noise.noise(p * .5 + off) * estrato * 1.3 + p.x * .22 + p.y * .1
        k = math.floor(z / estrato)
        f = z / estrato - k
        saliente = (noise.noise(Vector((k * 7.3, semilla, 0.5))) * 1.4) * sal
        surco = -sal * .9 if f < .12 else 0.0
        h = Vector((n.x, n.y, 0))
        vor = noise.voronoi(p * 1.15 + off)[0]
        v.co = p + h * (saliente + surco) + n * ((min(vor[1] - vor[0], .45) - .22) * rugoso * 2.2
                                                 + noise.noise(p * 3.7 + off) * rugoso * .35)
    me.update()
    return me


# ====================================================================== salida


def convexa(nombre, puntos):
    bm = bmesh.new()
    for p in puntos:
        bm.verts.new(p)
    r = bmesh.ops.convex_hull(bm, input=bm.verts[:])
    bmesh.ops.delete(bm, geom=list(set(r["geom_interior"]) & set(bm.verts)), context="VERTS")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(nombre)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(nombre + "-convcolonly", me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def col_prisma(nombre, x, y, z0, z1, r0, r1=None, seg=8):
    r1 = r0 if r1 is None else r1
    return convexa(nombre, [(x + r * math.cos(TAU * k / seg), y + r * math.sin(TAU * k / seg), z)
                            for r, z in ((r0, z0), (r1, z1)) for k in range(seg)])


def exportar(nombre, objs, carpeta=SALIDA):
    os.makedirs(carpeta, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(
        filepath=os.path.join(carpeta, nombre + ".glb"), export_format="GLB", use_selection=True, export_yup=True,
        export_apply=True, export_materials="EXPORT", export_vertex_color="ACTIVE",
        export_active_vertex_color_when_no_material=True, export_extras=False, export_animations=False)


# ====================================================================== impostores


def _nodos(m):
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    return nt, nt.nodes.new, nt.links.new


def _mezcla(N, L, a, b, fac, modo="MIX"):
    n = N("ShaderNodeMix")
    n.data_type = "RGBA"
    n.blend_type = modo
    for i, v in ((0, fac), (6, a), (7, b)):
        if isinstance(v, bpy.types.NodeSocket):
            L(v, n.inputs[i])
        else:
            n.inputs[i].default_value = v
    return n.outputs[2]


def _ruta_tex(nom, sufijo):
    for d in (TEX, kit.PBR):
        if d == TEX and nom.startswith("corteza") and os.path.exists(os.path.join(kit.PBR, f"{nom}_{sufijo}.png")):
            continue
        r = os.path.join(d, f"{nom}_{sufijo}.png")
        if os.path.exists(r):
            return r
    return None


HOJAS = {"hojas", "hojas_oscuras", "hojas_pantano", "agujas", "agujas_nevadas", "helecho", "arbusto", "flor",
         "junco", "nenufar", "enredadera", "hojas_otono", "hojas_doradas", "hojas_sauce", "hojas_flor", "campo"}
# color, rugosidad, emisión (color, fuerza)
LISOS = {
    "pasto": ("5c6432", .9, None), "cuero": ("5a3830", .55, None), "hueso": ("b8ab8e", .7, None),
    "cera": ("8f877a", .6, None), "hongo": ("2e6e66", .6, ("35d6b0", 2.2)),
    "cristal_arcano": ("3a1540", .1, ("ff2fb3", .9)), "roca": ("55534f", .92, None),
}
_original = kit._mat_preview


def mat_preview(m):
    """Aproxima los shaders del juego en Cycles (hojas con alfa y traslucidez, musgo, emisivos)."""
    nom = m.name.split(".")[0]
    if nom.startswith("imp_") or nom.startswith("_"):
        return
    if nom not in HOJAS and nom not in LISOS and not nom.startswith("corteza"):
        _original(m)
        return
    nt, N, L = _nodos(m)
    out = N("ShaderNodeOutputMaterial")
    bsdf = N("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Specular IOR Level"].default_value = .15
    vc = N("ShaderNodeAttribute")
    vc.attribute_name = "Col"
    sep = N("ShaderNodeSeparateColor")
    L(vc.outputs["Color"], sep.inputs[0])

    def img(suf, color):
        r = _ruta_tex(nom, suf) if nom != "roca" or os.path.exists(os.path.join(kit.PBR, "roca_albedo.png")) else None
        if not r:
            return None
        t = N("ShaderNodeTexImage")
        t.image = bpy.data.images.load(r, check_existing=True)
        if not color:
            t.image.colorspace_settings.name = "Non-Color"
        return t

    color, rug, emis = LISOS.get(nom, ("6f6a63", .85, None))
    bsdf.inputs["Roughness"].default_value = rug
    alb = img("albedo", True)
    if alb:
        base = alb.outputs[0]
    else:
        tc = N("ShaderNodeTexCoord")
        nz = N("ShaderNodeTexNoise")
        nz.inputs["Scale"].default_value = 2.2
        nz.inputs["Detail"].default_value = 7
        L(tc.outputs["Object"], nz.inputs["Vector"])
        r = N("ShaderNodeMapRange")
        r.inputs[1].default_value, r.inputs[2].default_value = .35, .65
        L(nz.outputs[0], r.inputs[0])
        base = _mezcla(N, L, [c * .6 for c in kit.lin(color)] + [1], [c * 1.35 for c in kit.lin(color)] + [1], r.outputs[0])
    hoja = nom in HOJAS
    cav = N("ShaderNodeMapRange")
    cav.inputs[3].default_value = .35 if hoja else .2
    L(sep.outputs[0], cav.inputs[0])
    if not hoja and nom != "pasto":
        mg = N("ShaderNodeMath")
        mg.operation = "MULTIPLY"
        mg.inputs[1].default_value = .85
        L(sep.outputs[1], mg.inputs[0])
        base = _mezcla(N, L, base, [*kit.lin("49562c"), 1], mg.outputs[0])
    if nom == "pasto":
        h = vc.outputs["Alpha"]
        base = _mezcla(N, L, [*kit.lin("414a22"), 1], [*kit.lin("a3a650"), 1], h)
    osc = N("ShaderNodeCombineColor")
    for i in range(3):
        L(cav.outputs[0], osc.inputs[i])
    base = _mezcla(N, L, base, osc.outputs[0], 1.0, "MULTIPLY")
    L(base, bsdf.inputs["Base Color"])
    nor = img("normal", False)
    if nor:
        nm = N("ShaderNodeNormalMap")
        nm.inputs["Strength"].default_value = .5 if hoja else 1.0
        L(nor.outputs[0], nm.inputs["Color"])
        L(nm.outputs[0], bsdf.inputs["Normal"])
    if emis:
        bsdf.inputs["Emission Color"].default_value = (*kit.lin(emis[0]), 1)
        bsdf.inputs["Emission Strength"].default_value = emis[1]
    if not hoja:
        L(bsdf.outputs[0], out.inputs[0])
        return
    tl = N("ShaderNodeBsdfTranslucent")
    L(_mezcla(N, L, base, [1.6, 1.8, .8, 1], 1.0, "MULTIPLY"), tl.inputs["Color"])
    add = N("ShaderNodeMixShader")
    add.inputs[0].default_value = .35
    L(bsdf.outputs[0], add.inputs[1])
    L(tl.outputs[0], add.inputs[2])
    tr = N("ShaderNodeBsdfTransparent")
    mix = N("ShaderNodeMixShader")
    corte = N("ShaderNodeMath")
    corte.operation = "GREATER_THAN"
    corte.inputs[1].default_value = .5
    L(alb.outputs["Alpha"], corte.inputs[0])
    L(corte.outputs[0], mix.inputs[0])
    L(tr.outputs[0], mix.inputs[1])
    L(add.outputs[0], mix.inputs[2])
    L(mix.outputs[0], out.inputs[0])


kit._mat_preview = mat_preview


def impostor(nombre, ob, res=(384, 512), n_planos=2):
    """Renderiza ob (albedo × oclusión) de frente y de costado → cartas cruzadas `<nombre>_lod2`."""
    sc = bpy.context.scene
    mats = list(ob.data.materials)
    temporales = []
    for i, m in enumerate(mats):
        t = bpy.data.materials.new("_imp_src")
        nom = m.name.split(".")[0]
        nt, N, L = _nodos(t)
        out = N("ShaderNodeOutputMaterial")
        em = N("ShaderNodeEmission")
        vc = N("ShaderNodeAttribute")
        vc.attribute_name = "Col"
        sep = N("ShaderNodeSeparateColor")
        L(vc.outputs["Color"], sep.inputs[0])
        r = _ruta_tex(nom, "albedo")
        if r:
            tx = N("ShaderNodeTexImage")
            tx.image = bpy.data.images.load(r, check_existing=True)
            base = tx.outputs[0]
        else:
            base = [*kit.lin(LISOS.get(nom, ("55534f",))[0]), 1]
        geo = N("ShaderNodeNewGeometry")
        sz = N("ShaderNodeSeparateXYZ")
        L(geo.outputs["Normal"], sz.inputs[0])
        mr = N("ShaderNodeMapRange")
        mr.inputs[1].default_value, mr.inputs[2].default_value = -1, 1
        mr.inputs[3].default_value, mr.inputs[4].default_value = .65, 1.2
        L(sz.outputs[2], mr.inputs[0])
        k = N("ShaderNodeMath")
        k.operation = "MULTIPLY"
        L(mr.outputs[0], k.inputs[0])
        cav = N("ShaderNodeMapRange")
        cav.inputs[3].default_value = .4
        L(sep.outputs[0], cav.inputs[0])
        L(cav.outputs[0], k.inputs[1])
        esc = N("ShaderNodeVectorMath")
        esc.operation = "SCALE"
        if isinstance(base, list):
            esc.inputs[0].default_value = base[:3]
        else:
            L(base, esc.inputs[0])
        L(k.outputs[0], esc.inputs["Scale"])
        L(esc.outputs[0], em.inputs[0])
        if r and nom in HOJAS:
            tr = N("ShaderNodeBsdfTransparent")
            mix = N("ShaderNodeMixShader")
            corte = N("ShaderNodeMath")
            corte.operation = "GREATER_THAN"
            corte.inputs[1].default_value = .5
            L(tx.outputs["Alpha"], corte.inputs[0])
            L(corte.outputs[0], mix.inputs[0])
            L(tr.outputs[0], mix.inputs[1])
            L(em.outputs[0], mix.inputs[2])
            L(mix.outputs[0], out.inputs[0])
        else:
            L(em.outputs[0], out.inputs[0])
        ob.data.materials[i] = t
        temporales.append(t)
    pts = [Vector(c) for c in ob.bound_box]
    z0, z1 = min(p.z for p in pts), max(p.z for p in pts)
    medio = max(max(abs(p.x), abs(p.y)) for p in pts)
    alto = z1 - z0
    ancho = max(medio * 2, alto * res[0] / res[1])
    alto = max(alto, ancho * res[1] / res[0])
    cam = bpy.data.cameras.new("imp")
    cam.type = "ORTHO"
    cam.ortho_scale = max(alto, ancho)
    co = bpy.data.objects.new("imp", cam)
    sc.collection.objects.link(co)
    sc.camera = co
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 8
    sc.cycles.use_denoising = False
    sc.cycles.transparent_max_bounces = 48
    sc.render.film_transparent = True
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.view_settings.view_transform = "Standard"
    sc.render.image_settings.color_mode = "RGBA"
    otros = [o for o in sc.collection.objects if o is not ob and o.type == "MESH" and not o.hide_render]
    for o in otros:
        o.hide_render = True
    vistas = []
    for k in range(n_planos):
        a = math.pi * k / n_planos
        d = Vector((math.sin(a), math.cos(a), 0))  # la carta k mira a d
        co.location = d * 60 + UP * (z0 + alto / 2)
        co.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
        ruta = f"/tmp/imp_{nombre}_{k}.png"
        sc.render.filepath = ruta
        bpy.ops.render.render(write_still=True)
        vistas.append(cv2.imread(ruta, cv2.IMREAD_UNCHANGED))
    for o in otros:
        o.hide_render = False
    for i, m in enumerate(mats):
        ob.data.materials[i] = m
    for t in temporales:
        bpy.data.materials.remove(t)
    bpy.data.objects.remove(co)
    sc.render.film_transparent = False
    img = np.concatenate(vistas, axis=1)
    a = img[..., 3]
    idx = distance_transform_edt(a < 60, return_distances=False, return_indices=True)
    img[..., :3] = img[idx[0], idx[1], :3]
    os.makedirs(TEX, exist_ok=True)
    ruta = os.path.join(TEX, f"imp_{nombre}.png")
    cv2.imwrite(ruta, img)

    mat = bpy.data.materials.new("imp_" + nombre)
    nt, N, L = _nodos(mat)
    out = N("ShaderNodeOutputMaterial")
    bsdf = N("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = .95
    bsdf.inputs["Specular IOR Level"].default_value = .1
    tx = N("ShaderNodeTexImage")
    tx.image = bpy.data.images.load(ruta)
    corte = N("ShaderNodeMath")
    corte.operation = "GREATER_THAN"  # el exportador glTF lo traduce a alphaMode MASK
    corte.inputs[1].default_value = .45
    L(tx.outputs["Color"], bsdf.inputs["Base Color"])
    L(tx.outputs["Alpha"], corte.inputs[0])
    L(corte.outputs[0], bsdf.inputs["Alpha"])
    L(bsdf.outputs[0], out.inputs[0])
    mat.use_backface_culling = False
    M = Malla(nombre + "_lod2")
    M.mats = [mat.name]
    for k in range(n_planos):
        a = math.pi * k / n_planos
        d = Vector((math.sin(a), math.cos(a), 0))
        der = UP.cross(d)
        u0, u1 = k / n_planos, (k + 1) / n_planos
        idxs, uvs = [], []
        for s, t in ((0, 0), (1, 0), (1, 1), (0, 1)):
            p = der * (s - .5) * ancho + UP * (z0 + alto * t)
            idxs.append(M.vert(p, (1, 0, 0, 0), (d * .5 + UP * .7 + der * (s - .5)).normalized()))
            uvs.append((u0 + (u1 - u0) * s, t))
        M.f.append(idxs)
        M.uv.append(uvs)
        M.fm.append(0)
        M.liso.append(True)
    return M.objeto()
