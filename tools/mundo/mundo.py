#!/usr/bin/env python3
"""El mapa entero, de borde a borde: python3 tools/mundo/mundo.py  (después de terreno.py para las cuatro zonas a mano)
Relieve, zonas, ríos, caminos y lugares de 8 × 8 km. Las zonas hechas a mano van en su sitio y la tierra sigue desde su borde.
Metros del mundo: x este, z sur. Deja tools/mundo/out/mundo/ (crudo para mundo.gd) y data/mundo.json (lugares y caminos)."""
import ctypes
import heapq
import json
import os
import subprocess

import numpy as np
from PIL import Image
from scipy import ndimage
from cartografia import dibujar_construcciones
AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "../.."))
OUT = os.path.join(AQUI, "out/mundo")
os.makedirs(OUT, exist_ok=True)
X0, Z0, LADO, PASO = -4096, -3328, 8192, 4
N = LADO // PASO
BASE_Y, ESCALA = -40.0, 0.01  # alto = BASE_Y + u16 * ESCALA
MANO = {"valle": (0, 0, 384), "ciudad": (0, 928, 544), "marjal": (-800, 928, 256), "cordillera": (800, 928, 256)}
ZONAS = ["valle", "ciudad", "marjal", "cordillera", "desierto_cristal", "cumbres_eternas", "pantano_almas", "archipielago",
         "calcinadas", "sumergido", "dimension_vacio"]
# Centros que tiran de cada zona: (x, z, cuánto pesa)
CENTROS = {
    "valle": [(0, -100, 1.0), (-1100, -500, 1.0), (-2500, -1300, 1.15), (900, -350, 0.8)],
    "ciudad": [(0, 1100, 1.0), (-700, 1900, 0.9), (700, 1900, 0.9)],
    "marjal": [(-1000, 930, 0.8)],
    "cordillera": [(1150, 800, 0.95)],
    "cumbres_eternas": [(0, -2250, 1.2), (-1500, -2700, 1.0), (1300, -2500, 1.0)],
    "calcinadas": [(2700, -1500, 1.15), (3400, -500, 0.9), (3300, -2700, 1.0)],
    "desierto_cristal": [(2900, 900, 1.15), (2300, 1750, 0.9), (3500, 1800, 1.0)],
    "dimension_vacio": [(2700, 3600, 1.2), (3500, 2900, 1.0), (1900, 4200, 0.8)],
    "archipielago": [(0, 3560, 1.0)],
    "sumergido": [(-2700, 3500, 1.2), (-2000, 4300, 0.9), (-3600, 2800, 0.9)],
    "pantano_almas": [(-2600, 900, 1.15), (-2100, 1900, 0.95), (-3500, 300, 1.0)],
}
JEFES = {"desierto_cristal": (3150, 1150), "cumbres_eternas": (-150, -2620), "pantano_almas": (-3050, 1250), "archipielago": (0, 3620),
         "calcinadas": (3050, -1650), "sumergido": (-2900, 3750), "dimension_vacio": (3050, 3800)}
GEMELOS = (2350, 3950)
FOSO = (0, 3560, 1010, 800)  # el río que rodea al Archipiélago: centro y radios de la orilla de adentro
FOSO_ANCHO, FOSO_NIVEL = 120, 2.0
AGUA_ZONA = {"marjal": 8.0, "pantano_almas": 10.6, "sumergido": 2.6}

xs = X0 + PASO * np.arange(N, dtype=np.float32) + 0.5  # el medio metro: ver MundoData.fino
zs = Z0 + PASO * np.arange(N, dtype=np.float32) + 0.5
X, Z = np.meshgrid(xs, zs)
rng = np.random.default_rng(2027)
_t = [ndimage.gaussian_filter(np.random.default_rng(500 + i).random((512, 512)).astype(np.float32), 0.9, mode="wrap") for i in range(8)]
_t = [(t - t.mean()) / t.std() * 0.33 for t in _t]


def noise(scale, seed, x=None, z=None):
    x, z = (X, Z) if x is None else (x, z)
    return ndimage.map_coordinates(_t[seed % 8], [z / scale * 2.4 + seed * 17.3, x / scale * 2.4 + seed * 31.7], order=1, mode="grid-wrap")


def fbm(scale, seed, octaves=5, **k):
    return sum(noise(scale / 2 ** o, seed + o, **k) * 0.52 ** o for o in range(octaves))


def crestas(scale, seed, octaves=5):
    return sum((1 - np.abs(noise(scale / 2 ** o, seed + o)) * 1.7) * 0.48 ** o for o in range(octaves)) / 1.85


def smooth(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def caja(cx, cz, r):
    dx, dz = np.abs(X - cx) - r, np.abs(Z - cz) - r
    return np.hypot(np.maximum(dx, 0), np.maximum(dz, 0)) + np.minimum(np.maximum(dx, dz), 0)


def en(a, x, z, order=1):
    return ndimage.map_coordinates(a, [(np.asarray(z) - Z0 - 0.5) / PASO, (np.asarray(x) - X0 - 0.5) / PASO], order=order, mode="nearest")


# ---------------------------------------------------------------- zonas
print("zonas", flush=True)
wx, wz = X + fbm(620, 3, 4) * 230, Z + fbm(620, 13, 4) * 230
D = np.stack([np.min([np.hypot(wx - x, wz - z) / k for x, z, k in CENTROS[r]], 0) for r in ZONAS])
foso_r = np.hypot((X - FOSO[0]) / FOSO[2], (Z - FOSO[1]) / FOSO[3])
foso_d = (foso_r - 1) * 0.5 * (FOSO[2] + FOSO[3]) + fbm(300, 23, 4) * 46  # metros afuera de la orilla del Archipiélago
arch = ZONAS.index("archipielago")
D[arch] = np.where(foso_d < FOSO_ANCHO * 0.5, -5000, 1e6)
mano = np.full((N, N), 1e9, np.float32)  # metros hasta la zona a mano más cercana (negativo adentro)
for r, (cx, cz, half) in MANO.items():
    d = caja(cx, cz, half)
    mano = np.minimum(mano, d)
    D[ZONAS.index(r)] -= 1500 * (1 - smooth(20, 330, d))
W = np.exp(-(D - D.min(0)) / 60.0)
W /= W.sum(0)
bioma = D.argmin(0).astype(np.uint8)
w = {r: W[i].astype(np.float32) for i, r in enumerate(ZONAS)}

# ---------------------------------------------------------------- relieve de cada zona
print("relieve", flush=True)
suave_ = fbm(700, 31, 5)
alto = {
    "valle": 19 + suave_ * 16 + np.clip(crestas(520, 37), 0, 2) * 13 + fbm(90, 35, 4) * 3.5,
    "ciudad": 17 + suave_ * 10 + fbm(130, 45, 4) * 4.0,
    "marjal": 7.9 + fbm(170, 51, 5) * 1.0 + np.clip(fbm(420, 53, 3), 0, 1) * 4,
    "cordillera": 38 + np.clip(crestas(560, 61), 0, 2) ** 1.5 * 74 + fbm(110, 63, 4) * 5,
}
c = crestas(860, 71, 6)
alto["cumbres_eternas"] = 74 + np.clip(c, 0, 2) ** 2.0 * 205 + fbm(140, 73, 4) * 7
# Calcinadas: coladas en terrazas, cañones y tres volcanes.
esc = 24 + (fbm(640, 81, 5) * 0.5 + 0.5) * 66
h = np.floor(esc / 12) * 12 + smooth(0.60, 1.0, (esc / 12) % 1) * 12 + fbm(60, 83, 4) * 2.4
for vx, vz, vr, va in [(2700, -2250, 620, 230), (3500, -950, 430, 165), (2150, -900, 340, 120)]:
    d = np.hypot(wx - vx, wz - vz) / vr
    cono = va * np.clip(1 - d, 0, 1) ** 1.45
    crater = smooth(0.17, 0.10, d) * va * 0.42
    h = h * (1 - smooth(1.0, 0.55, d) * 0.6) + cono - crater
alto["calcinadas"] = h
# Desierto: dunas largas cruzadas por el viento y mesetas de cuarzo.
u = (X * 0.83 + Z * 0.56 + fbm(420, 91, 3) * 90) / 92.0
duna = (1 - np.abs(np.sin(u * np.pi))) ** 1.25 * (0.55 + 0.6 * np.clip(fbm(360, 93, 3) + 0.5, 0, 1.4))
mesa = smooth(0.30, 0.42, fbm(540, 95, 5))
alto["desierto_cristal"] = 24 + suave_ * 7 + duna * 12 * (1 - mesa) + mesa * (34 + smooth(0.62, 0.70, fbm(540, 95, 5)) * 26) + fbm(40, 97, 3) * 0.7
alto["pantano_almas"] = 10.5 + fbm(150, 101, 5) * 1.25 + np.clip(fbm(560, 103, 3) - 0.12, 0, 1) * 13
alto["sumergido"] = 2.35 + fbm(190, 111, 5) * 1.35 + np.clip(fbm(480, 113, 4) - 0.22, 0, 1) * 17
# Vacío: mesetas partidas por grietas que se cruzan a pie por el fondo.
v = fbm(680, 121, 4)
grieta = smooth(0.13, 0.0, np.abs(fbm(330, 123, 4)))
alto["dimension_vacio"] = 46 + np.round(v * 3.4) * 9 + smooth(0.3, 0.5, np.abs((v * 3.4) % 1 - 0.5)) * 2 - grieta * 20 + fbm(46, 125, 4) * 1.6
isla = smooth(0.0, 0.17, fbm(300, 131, 4) - 0.02 + smooth(260, 60, np.hypot(X, Z - 3620)) * 0.5)
alto["archipielago"] = 1.4 + fbm(80, 133, 4) * 0.55 + isla * (13 + np.clip(crestas(300, 135), 0, 2) * 21)
h = sum(alto[r] * w[r] for r in ZONAS).astype(np.float32)

print("erosión", flush=True)
so = os.path.join(OUT, "erosion.so")
subprocess.check_call(["gcc", "-O3", "-shared", "-fPIC", os.path.join(AQUI, "erosion.c"), "-o", so, "-lm"])
lib = ctypes.CDLL(so)
q = np.ascontiguousarray(h / PASO, dtype=np.float32)
ptr = q.ctypes.data_as(ctypes.POINTER(ctypes.c_float))
antes = q.copy()
lib.hydraulic(ptr, N, 1500000)
q[:] = antes + ndimage.gaussian_filter(q - antes, 0.8)
lib.thermal(ptr, N, 10, ctypes.c_float(1.1))
seco = np.maximum.reduce([w["marjal"], w["pantano_almas"], w["sumergido"], w["archipielago"]])
h = h * seco + q * PASO * (1 - seco)

# ---------------------------------------------------------------- el borde del mundo: la única muralla
filo = np.minimum.reduce([X - X0, X0 + LADO - X, Z - Z0, Z0 + LADO - Z])
b = smooth(330, 70, filo + fbm(260, 141, 4) * 60)
h = h + b * (150 + np.clip(crestas(340, 143), 0, 2) * 175) + smooth(120, 30, filo) * 90

# ---------------------------------------------------------------- la tierra sigue desde el borde de cada zona a mano
print("uniones", flush=True)
orilla = {}
peso, suma = np.zeros((N, N), np.float32), np.zeros((N, N), np.float32)
for r, (cx, cz, half) in MANO.items():
    a = np.fromfile(os.path.join(AQUI, "out", r, "altura.bin"), "<f4").reshape(half * 2 + 1, half * 2 + 1)
    orilla[r] = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]])  # norte, sur, oeste, este: una muestra por metro
    d = caja(cx, cz, half)
    lejos, remoto = ndimage.gaussian_filter(a, 9, mode="nearest"), ndimage.gaussian_filter(a, 60, mode="nearest")
    px, pz = np.clip(X - cx, -half, half) + half, np.clip(Z - cz, -half, half) + half
    cerca = ndimage.map_coordinates(a, [pz, px], order=1)
    e = cerca + (ndimage.map_coordinates(lejos, [pz, px], order=1) - cerca) * smooth(4, 46, d)
    e = e + (ndimage.map_coordinates(remoto, [pz, px], order=1) - e) * smooth(25, 130, d)  # sin esto el borde se estira en surcos
    k = (np.maximum(d, 0) + 3.0) ** -3.0
    peso += k
    suma += k * e
union = suma / peso
alcance = np.where(caja(-800, 928, 256) <= mano + 1, 150, 400)  # el agua del marjal sigue enseguida
alcance = ndimage.gaussian_filter(alcance.astype(np.float32), 20)
k = 1 - smooth(6, alcance, np.maximum(mano, 0) + fbm(200, 151, 3) * 40 * smooth(20, 110, mano))
h = np.where(mano <= 0, union, h + (union + (fbm(90, 153, 4) * 6 + suave_ * 5) * smooth(12, 130, mano) * ((alcance - 150) / 250) - h) * k).astype(np.float32)

# ---------------------------------------------------------------- agua
agua = np.full((N, N), -1e3, np.float32)
hondo = np.zeros((N, N), bool)
RIOS = [  # (medio ancho, hondo, [(x, z, nivel)...]): siguen los que salen o entran de las zonas a mano
    (5.0, 0.8, [(-376, -159, 25.0), (-470, -200, 25.6), (-590, -262, 26.4), (-720, -300, 27.0), (-820, -330, 27.0)]),
    (3.2, 0.7, [(-376, 117, 16.5), (-470, 128, 17.4), (-600, 90, 18.6), (-760, 60, 19.6), (-900, -60, 21.0)]),
    (3.6, 0.7, [(298, -376, 34.6), (320, -470, 35.4), (400, -590, 36.4), (430, -700, 37.2)]),
    (5.0, 0.8, [(376, 351, 2.9), (450, 330, 2.7), (600, 300, 2.6), (760, 330, 2.6)]),
    (5.6, 0.9, [(388, 1464, 6.1), (430, 1580, 5.6), (400, 1800, 4.8), (300, 2050, 4.0), (330, 2320, 3.0), (300, 2600, 2.2), (290, 2720, 2.0)]),
    (3.6, 0.7, [(1048, 1163, 18.2), (1160, 1190, 17.6), (1320, 1290, 16.6), (1420, 1430, 15.8)]),
    (4.0, 0.8, [(-150, -2050, 78.0), (-260, -1750, 66.0), (-560, -1420, 48.0), (-700, -1000, 34.0), (-820, -620, 28.0), (-850, -400, 27.0)]),
    (4.0, 0.8, [(-1600, -1500, 40.0), (-1750, -1050, 30.0), (-1900, -500, 22.0), (-2150, 0, 15.0), (-2350, 400, 10.8)]),
]
LAGOS = [(-880, -400, 95, 27.0, 2.6), (430, -780, 70, 37.2, 2.4), (840, 350, 105, 2.6, 2.4), (1480, 1510, 85, 15.8, 2.4), (-1450, -1720, 120, 41.0, 2.8),
         (2150, 1450, 60, 27.0, 1.2), (1550, -1750, 90, 92.0, 2.4)]


def curva(pts, paso=3.0):
    p = [np.array(v, float) for v in pts]
    p = [2 * p[0] - p[1]] + p + [2 * p[-1] - p[-2]]
    out = []
    for i in range(1, len(p) - 2):
        a, b_, c_, d_ = p[i - 1:i + 3]
        n = max(int(np.linalg.norm((c_ - b_)[:2]) / paso), 2)
        for t in np.linspace(0, 1, n, endpoint=False):
            out.append(0.5 * (2 * b_ + (c_ - a) * t + (2 * a - 5 * b_ + 4 * c_ - d_) * t * t + (3 * b_ - a - 3 * c_ + d_) * t ** 3))
    out.append(p[-2])
    return np.array(out)


def junto(linea):
    """Distancia a una curva y el punto más cercano, para cada celda."""
    m = np.ones((N, N), bool)
    ix = np.zeros((N, N), np.int32)
    cx, cz = np.rint((linea[:, 0] - X0 - 0.5) / PASO).astype(int), np.rint((linea[:, 1] - Z0 - 0.5) / PASO).astype(int)
    ok = (cx >= 0) & (cx < N) & (cz >= 0) & (cz < N)
    m[cz[ok], cx[ok]] = False
    ix[cz[ok], cx[ok]] = np.flatnonzero(ok)
    d, (ni, nj) = ndimage.distance_transform_edt(m, return_indices=True)
    i = ix[ni, nj]
    return np.minimum(np.hypot(X - linea[i, 0], Z - linea[i, 1]), d * PASO + 3).astype(np.float32), i


afuera = mano > 0
for x, z, r, nivel, prof in LAGOS:
    d = np.hypot(X - x, Z - z) + fbm(120, 161, 4) * r * 0.45 - r
    h = np.where(afuera, np.minimum(h, nivel + 0.6 + np.maximum(d, 0) * 0.22 + smooth(90, 260, d) * 400), h)
    h = np.where(d < 0, nivel - prof * smooth(0, -26, d) - 0.1, h)
    orl = (1 - smooth(4, 26, d))
    h = np.where(d >= 0, np.maximum(h, (nivel + 0.35) * orl + h * (1 - orl)), h)
    agua = np.where(d < 12, nivel, agua)
for medio, prof, pts in RIOS:
    s = curva(pts)
    d, i = junto(s)
    nv = s[i, 2].astype(np.float32)
    d = d + fbm(60, 163, 3) * 1.6 * smooth(4, 30, mano)
    h = np.where(afuera, np.minimum(h, nv + 0.4 + np.maximum(d - medio - 2, 0) * 0.25 + smooth(70, 220, d) * 400), h)
    h = np.where((d < medio + 3) & afuera, h + (nv - prof - h) * (1 - smooth(medio - 1.5, medio + 3, d)), h)
    orl = (1 - smooth(medio + 3, medio + 18, d))
    h = np.where((d > medio + 3) & afuera, np.maximum(h, (nv + 0.3) * orl + h * (1 - orl)), h)
    agua = np.where((d < medio + 7) & afuera, np.maximum(agua, nv), agua)
# El río del Archipiélago: ancho, hondo y con corriente. A pie no se cruza.
dentro = foso_d + FOSO_ANCHO  # la orilla de adentro queda en 0; el agua va de 0 a FOSO_ANCHO hacia afuera
f = smooth(-10, 16, dentro) * smooth(FOSO_ANCHO + 10, FOSO_ANCHO - 16, dentro)
h = np.where(dentro > FOSO_ANCHO * 0.5, np.minimum(h, FOSO_NIVEL + 0.8 + np.maximum(dentro - FOSO_ANCHO, 0) * 0.16 + smooth(120, 420, dentro - FOSO_ANCHO) * 400), h)
h = h + (FOSO_NIVEL - 9.0 - h) * f
h = np.where((dentro >= FOSO_ANCHO + 10), np.maximum(h, FOSO_NIVEL + 0.4), h).astype(np.float32)
agua = np.where(dentro < FOSO_ANCHO + 14, FOSO_NIVEL, agua)
for r, nivel in AGUA_ZONA.items():  # bañados: todo lo que quede por debajo tiene agua
    bajo = (w[r] > 0.35) & (agua < -900) & afuera
    agua = np.where(bajo & (h < nivel + 0.5), nivel, agua)
    h = np.where(bajo, np.maximum(h, nivel - 0.95), h)

# ---------------------------------------------------------------- caminos
print("caminos", flush=True)
RED = [
    ("norte", [(-200, -376), (-60, -900), (0, -1500), JEFES["cumbres_eternas"]]),
    ("cumbre_oeste", [(0, -1500), (-1300, -1900), (-2400, -1300)]),
    ("cumbre_este", [(0, -1500), (1300, -1700), (2300, -1500), JEFES["calcinadas"]]),
    ("bosque", [(-376, 60), (-1300, -200), (-2400, -1300)]),
    ("bosque_pantano", [(-1300, -200), (-2200, 500), JEFES["pantano_almas"]]),
    ("oriente", [(376, 60), (1300, -150), (2150, -500), JEFES["calcinadas"]]),
    ("oriente_desierto", [(1300, -150), (2300, 550), JEFES["desierto_cristal"]]),
    ("sur_cordillera", [(536, 1330), (1250, 1500), (2250, 1650), JEFES["desierto_cristal"]]),
    ("vacio", [(1250, 1500), (1900, 2600), (2500, 3300), JEFES["dimension_vacio"]]),
    ("sur", [(0, 1464), (-20, 2000), (-60, 2500)]),
    ("sur_oeste", [(-20, 2000), (-1250, 2350), (-2100, 3100), JEFES["sumergido"]]),
    ("poniente", [(-536, 1300), (-1350, 1550), (-2300, 1500), JEFES["pantano_almas"]]),
    ("poniente_mar", [(-1350, 1550), (-1250, 2350)]),
    ("gemelos", [(2500, 3300), GEMELOS]),
    ("islas", [(0, 3150), (0, 3620), (420, 3800)]),
]
G = 32
gh = ndimage.zoom(ndimage.gaussian_filter(h, 3), N * PASO // G / N, order=1)
gw = ndimage.zoom((np.where(agua > h + 0.9, 1.0, 0.0) + np.where(filo < 420, 4.0, 0)).astype(np.float32), N * PASO // G / N, order=1)
gm = ndimage.zoom((mano < -8).astype(np.float32), N * PASO // G / N, order=0)
M = gh.shape[0]


def ruta(a, b_):
    cel = lambda p: (int(np.clip((p[1] - Z0) // G, 0, M - 1)), int(np.clip((p[0] - X0) // G, 0, M - 1)))
    ini, fin = cel(a), cel(b_)
    costo, de, cola = {ini: 0.0}, {}, [(0.0, ini)]
    while cola:
        _, n = heapq.heappop(cola)
        if n == fin:
            break
        for dz in (-1, 0, 1):
            for dx in (-1, 0, 1):
                m = (n[0] + dz, n[1] + dx)
                if m == n or not (0 <= m[0] < M and 0 <= m[1] < M):
                    continue
                paso = np.hypot(dx, dz) * G
                pend = abs(gh[m] - gh[n]) / paso
                c_ = costo[n] + paso * (1 + (pend * 7) ** 2 + gw[m] * 9 + gm[m] * 14)
                if c_ < costo.get(m, 1e18):
                    costo[m], de[m] = c_, n
                    heapq.heappush(cola, (c_ + np.hypot(m[0] - fin[0], m[1] - fin[1]) * G, m))
    out = [fin]
    while out[-1] != ini:
        out.append(de[out[-1]])
    pts = [(X0 + (j + 0.5) * G, Z0 + (i + 0.5) * G) for i, j in out[::-1]]
    pts = np.array([a] + pts[2:-2:3] + [b_], float)
    return pts


cam_d = np.full((N, N), 1e9, np.float32)
caminos = []
for nombre, nodos in RED:
    pts = np.vstack([ruta(a, b_)[(0 if i == 0 else 1):] for i, (a, b_) in enumerate(zip(nodos, nodos[1:]))])
    s = curva([(p[0], p[1]) for p in pts], 3.0)
    prof = en(ndimage.gaussian_filter(h, 2), s[:, 0], s[:, 1])
    ag = en(np.where(agua > -900, agua, -50), s[:, 0], s[:, 1], 0)
    prof = np.maximum(ndimage.gaussian_filter1d(prof, 9, mode="nearest"), ag + 0.45)  # calzada por encima del agua
    for _ in range(3):  # nunca más de un 20 %
        for i in range(1, len(prof)):
            prof[i] = np.clip(prof[i], prof[i - 1] - 0.6, prof[i - 1] + 0.6)
        for i in range(len(prof) - 2, -1, -1):
            prof[i] = np.clip(prof[i], prof[i + 1] - 0.6, prof[i + 1] + 0.6)
    d, i = junto(s)
    k = (1 - smooth(3.4, 15, d)) * smooth(-0.5, 5, cam_d) * smooth(0, 14, mano)
    corr = (agua > h + 0.3) & (dentro > FOSO_ANCHO + 14)
    h = np.where(corr & (agua > h + 0.45) & (w["marjal"] + w["pantano_almas"] + w["sumergido"] < 0.4), h, h + (prof[i] - h) * k)  # los ríos se vadean
    cam_d = np.minimum(cam_d, d - 2.2)
    caminos.append([nombre, [[round(float(a)), round(float(b_))] for a, b_ in s[::14, :2]] + [[round(float(s[-1, 0])), round(float(s[-1, 1]))]]])
h = h.astype(np.float32)

# ---------------------------------------------------------------- lugares
print("lugares", flush=True)
TIPOS = {  # propios de cada zona y los que hay en todas
    "valle": ["granja", "arboleda", "lenadores"], "ciudad": ["posta", "granja", "fortin"], "marjal": ["hongal", "barcas", "arboleda"],
    "cordillera": ["cristales", "refugio", "gruta"], "desierto_cristal": ["aguja", "osamenta", "oasis", "mercado_muerto"],
    "cumbres_eternas": ["campana", "gruta", "altar_nieve", "refugio"], "pantano_almas": ["animas", "hongal", "barcas", "ahorcados"],
    "archipielago": ["isla_flotante", "jardin", "arco_cielo", "espejos"], "calcinadas": ["fumarola", "forja", "lava", "osamenta"],
    "sumergido": ["cupula", "columnata", "naufragio", "ofrenda"], "dimension_vacio": ["fractura", "obelisco", "jaula", "mirada"]}
COMUNES = ["campamento", "campamento", "ruina", "menhires", "torre", "tumbas", "cofre", "veta"]
RADIO = {"campamento": 11, "ruina": 13, "menhires": 9, "torre": 9, "tumbas": 10, "cofre": 5, "veta": 7, "santuario": 9, "granja": 17, "fortin": 17,
         "posta": 13, "cupula": 16, "columnata": 15, "mercado_muerto": 15, "forja": 13, "isla_flotante": 14, "naufragio": 12}
SECO = {"marjal": 8.5, "pantano_almas": 11.1, "sumergido": 2.95, "archipielago": 2.6}
gz, gx = np.gradient(h, PASO)
pend = np.hypot(gx, gz)
lugares = [dict(t="jefe", j=r, x=p[0], z=p[1], b=r, r=36) for r, p in JEFES.items()]
lugares.append(dict(t="jefe", j="gemelos", x=GEMELOS[0], z=GEMELOS[1], b="dimension_vacio", r=32))
pos = [(p["x"], p["z"]) for p in lugares]


def libre(x, z, minimo, pendiente):
    if en(filo.astype(np.float32), [x], [z])[0] < 430 or en(mano, [x], [z])[0] < 46:
        return False
    if any((x - a) ** 2 + (z - b_) ** 2 < minimo ** 2 for a, b_ in pos):
        return False
    if en(pend, [x], [z])[0] > pendiente or en(cam_d, [x], [z])[0] < 9:
        return False
    ag = en(agua, [x], [z], 0)[0]
    r = ZONAS[bioma[int((z - Z0) // PASO), int((x - X0) // PASO)]]
    if ag > -900 and r not in SECO and en(h, [x], [z])[0] < ag + 0.4:
        return False
    return not (r != "archipielago" and dentro[int((z - Z0) // PASO), int((x - X0) // PASO)] < FOSO_ANCHO + 30) and not (r == "archipielago" and dentro[int((z - Z0) // PASO), int((x - X0) // PASO)] > -45)


# Santuarios: uno cada ~750 m, a la vera de los caminos.
for nombre, pts in caminos:
    for i, (x, z) in enumerate(pts):
        a = rng.uniform(0, 2 * np.pi)
        x2, z2 = x + np.cos(a) * 17, z + np.sin(a) * 17
        if all((x2 - p["x"]) ** 2 + (z2 - p["z"]) ** 2 > (720 if p["t"] == "santuario" else 60) ** 2 for p in lugares) and libre(x2, z2, 60, 0.5):
            lugares.append(dict(t="santuario", x=round(x2), z=round(z2), b=ZONAS[bioma[int((z2 - Z0) // PASO), int((x2 - X0) // PASO)]], r=9))
            pos.append((x2, z2))
intentos = rng.uniform(0, 1, (26000, 2))
for ux, uz in intentos:
    x, z = X0 + ux * LADO, Z0 + uz * LADO
    if not libre(x, z, 148, 0.42):
        continue
    r = ZONAS[bioma[int((z - Z0) // PASO), int((x - X0) // PASO)]]
    if r == "archipielago" and en(h, [x], [z])[0] < 3.0 and rng.random() < 0.7:
        continue
    t = str(rng.choice(TIPOS[r])) if rng.random() < 0.5 else str(rng.choice(COMUNES))
    lugares.append(dict(t=t, x=round(x), z=round(z), b=r, r=RADIO.get(t, 11)))
    pos.append((x, z))
for p in lugares:  # suelo parejo
    r = p["r"]
    j0, j1 = int((p["x"] - r - 40 - X0) // PASO), int((p["x"] + r + 40 - X0) // PASO) + 1
    i0, i1 = int((p["z"] - r - 40 - Z0) // PASO), int((p["z"] + r + 40 - Z0) // PASO) + 1
    v = (slice(max(i0, 0), i1), slice(max(j0, 0), j1))
    d = np.hypot(X[v] - p["x"], Z[v] - p["z"])
    y = float(h[v][d < r].mean())
    y = max(y, SECO.get(p["b"], -99))
    ag = agua[v][d < r].max()
    if ag > -900:
        y = max(y, float(ag) + 0.35)
    h[v] += (y - h[v]) * (1 - smooth(r, r + 14 + r * 0.5, d))
    p["y"] = round(y, 2)
    p["g"] = round(float(rng.uniform(0, 6.283)), 2)
print(len(lugares), "lugares", {t: sum(p["t"] == t for p in lugares) for t in sorted({p["t"] for p in lugares})})
print({r: sum(p["b"] == r for p in lugares) for r in ZONAS})

# ---------------------------------------------------------------- suelos
print("suelos", flush=True)
# capas: 0 suelo_bosque 1 pasto_tierra 2 sendero 3 barro 4 ceniza 5 roca 6 grava 7 adoquin 8 nieve 9 hielo 10 roca_helada 11 musgo
#        12 roca_volcanica 13 suelo_fungico 14 arena_cristal 15 losa_rota
gz, gx = np.gradient(h, PASO)
pend = np.degrees(np.arctan(np.hypot(gx, gz)))
n1, n2, n3 = fbm(90, 171, 4), fbm(31, 173, 3), fbm(260, 175, 4)
bajo_agua = agua > h + 0.05
da = ndimage.distance_transform_edt(~bajo_agua).astype(np.float32) * PASO
# Nada cambia de golpe: para el suelo, la flora y el color, cada zona se va metiendo en la vecina a lo largo de cientos de
# metros, primero en manchones. El Archipiélago no: a él lo separa el río.
isla_ = w["archipielago"]
fuera_ = ndimage.gaussian_filter(1 - isla_, 76) + 1e-4
corre = (Z / PASO - Z0 / PASO + fbm(230, 191, 4) * 26, X / PASO - X0 / PASO + fbm(230, 193, 4) * 26)
mez = {}
for i, r in enumerate(ZONAS):
    if r == "archipielago":
        continue
    q = ndimage.gaussian_filter(w[r] * (1 - isla_), 76) / fuera_
    q = ndimage.map_coordinates(q, corre, order=1, mode="nearest")
    mez[r] = np.clip(q, 0, 1) * np.exp(1.0 * fbm(120, 201 + i, 4))
tot = sum(mez.values()) + 1e-6
w = {r: ((isla_ if r == "archipielago" else mez[r] / tot * (1 - isla_))).astype(np.float32) for r in ZONAS}
tupido = np.clip(smooth(-0.22, 0.30, fbm(210, 181, 5) + n2 * 0.2), 0, 1)
C = np.zeros((16, N, N), np.float32)
verde = w["valle"] + w["ciudad"]
C[0] += verde * tupido * 1.1
C[1] += verde * (1.05 - tupido * 0.7) + w["archipielago"] * 1.0
C[4] += verde * smooth(0.35, 0.8, n3 + n1 * 0.4) * 0.9
C[11] += verde * smooth(0.2, 0.6, n1 - n3 * 0.5) * 0.6 + w["marjal"] * 0.9 + w["archipielago"] * smooth(0.0, 0.5, n1) * 0.9
C[3] += w["marjal"] * (0.7 + n1 * 0.5) + w["pantano_almas"] * (0.8 + n1 * 0.4)
C[13] += w["pantano_almas"] * (0.75 + n3) + w["marjal"] * smooth(0.1, 0.5, n3) * 0.7
frio = w["cordillera"] + w["cumbres_eternas"]
C[8] += frio * 1.1
C[10] += frio * (smooth(26, 40, pend + n2 * 6) * 2.0 + smooth(0.35, 0.7, n1) * 0.7)
C[9] += w["cumbres_eternas"] * smooth(0.45, 0.75, n3 + n2 * 0.2) * 1.3
C[14] += w["desierto_cristal"] * 1.2
C[6] += w["desierto_cristal"] * smooth(0.2, 0.6, n1) * 0.7 + w["sumergido"] * smooth(0.1, 0.5, n1) * 0.7
C[12] += w["calcinadas"] * (0.9 + n1 * 0.6)
C[4] += w["calcinadas"] * (0.75 - n1 * 0.6) + w["dimension_vacio"] * (0.55 + n3 * 0.8)
C[14] += w["sumergido"] * 0.6 + w["dimension_vacio"] * smooth(0.0, 0.5, n1) * 0.9
C[15] += w["sumergido"] * smooth(0.12, 0.45, n3) * 1.4
C[12] += w["dimension_vacio"] * (0.7 - n3 * 0.6)
roca = smooth(33, 44, pend + n2 * 5) * 3.2
C[5] += roca * (1 - frio) * (1 - w["calcinadas"] - w["dimension_vacio"])
C[12] += roca * (w["calcinadas"] + w["dimension_vacio"])
C[10] += roca * frio
C[3] += (1 - smooth(1, 9, da)) * 1.6 * (verde + w["marjal"] + w["pantano_almas"])
C[6] += (1 - smooth(1, 9, da)) * 1.6 * (w["archipielago"] + frio + w["desierto_cristal"])
# Alrededor de cada zona hecha a mano, el suelo arranca igual al de su borde y se va soltando de a poco.
C /= C.sum(0) + 1e-6
CAPAS = {"valle": [0, 1, 2, 3, 4, 5, 7, 11], "ciudad": [0, 1, 2, 3, 4, 5, 7, 11], "marjal": [0, 1, 2, 3, 4, 5, 7, 11], "cordillera": [8, 8, 2, 9, 8, 10, 9, 14]}
ORILLA = 130
cam_mano, bosque_mano, agua_mano = np.zeros((N, N), np.float32), np.zeros((N, N), np.float32), np.zeros((N, N), bool)
pasto_mano, k_mano = np.zeros((N, N), np.float32), np.zeros((N, N), np.float32)
for r, (cx, cz, half) in sorted(MANO.items(), key=lambda e: e[0] == "ciudad"):
    lado = half * 2 + 1
    leer = lambda n, c: np.fromfile(os.path.join(AQUI, "out", r, n), np.uint8).reshape(lado, lado, c)
    ctl = np.concatenate([leer("control_a.bin", 4), leer("control_b.bin", 4)], -1).astype(np.float32) / 255
    ctl[..., [2, 6]] = 0  # los caminos y calles no se estiran
    ctl, ancho = (ndimage.gaussian_filter(ctl, (g_, g_, 0), mode="nearest") for g_ in (4, 45))
    ctl /= ctl.sum(-1, keepdims=True) + 1e-4
    ancho /= ancho.sum(-1, keepdims=True) + 1e-4
    v = (slice(int((cz - half - 150 - Z0) // PASO), int((cz + half + 150 - Z0) // PASO)), slice(int((cx - half - 150 - X0) // PASO), int((cx + half + 150 - X0) // PASO)))
    d = np.hypot(np.maximum(np.abs(X[v] - cx) - half, 0), np.maximum(np.abs(Z[v] - cz) - half, 0))
    k = 1 - smooth(0, ORILLA, d * (1 + n1[v] * 0.8 + n2[v] * 0.4))
    iz, ix = (np.clip(a[v] - c0 + half, 0, lado - 1).astype(int) for a, c0 in ((Z, cz), (X, cx)))
    C[(slice(None), *v)] *= 1 - k
    for j, capa in enumerate(CAPAS[r]):
        C[(capa, *v)] += (ctl[iz, ix, j] + (ancho[iz, ix, j] - ctl[iz, ix, j]) * smooth(4, 45, d)) * k
    # Adentro, lo que de verdad hay (solo para el mapa): suelos, caminos, agua y árboles.
    dentro_ = d <= 0
    crudo = np.concatenate([leer("control_a.bin", 4), leer("control_b.bin", 4)], -1).astype(np.float32)[iz, ix] / 255
    for capa in range(16):
        C[(capa, *v)] = np.where(dentro_, sum((crudo[..., j] for j, c_ in enumerate(CAPAS[r]) if c_ == capa and j != 2), np.zeros(d.shape, np.float32)), C[(capa, *v)])
    cam_mano[v] = np.where(dentro_, ndimage.maximum_filter(leer("control_a.bin", 4)[..., 2], 3)[iz, ix] / 255.0, cam_mano[v])
    agua_mano[v] |= dentro_ & (leer("superficie.bin", 1)[iz, ix, 0] == 4)
    plantas = json.load(open(os.path.join(AQUI, "out", r, "dispersion.json")))
    q = np.array([(i[0], i[2]) for e_, l_ in plantas.items() if e_.startswith(("arbol", "pino", "sauce", "cerezo")) for i in l_])
    cuantos = np.histogram2d(q[:, 1], q[:, 0], bins=half // 2, range=[[-half, half]] * 2)[0].astype(np.float32) / 16 * 31 / 0.72
    fino, grueso = ndimage.gaussian_filter(cuantos, 1.6), ndimage.gaussian_filter(cuantos, 9, mode="nearest")
    jz, jx = np.clip(iz // 4, 0, half // 2 - 1), np.clip(ix // 4, 0, half // 2 - 1)
    bosque_mano[v] = np.where(dentro_, fino[jz, jx], bosque_mano[v] * (1 - k) + grueso[jz, jx] * k)
    pasto_mano[v] = pasto_mano[v] * (1 - k) + leer("pasto.bin", 1)[iz, ix, 0] / 255.0 * k
    k_mano[v] = np.maximum(k_mano[v], k)
# La nieve no arranca en la línea de la ciudad: entra de a poco (en el juego lo hace suelos.gd).
k = (1 - smooth(0, 110, (X - 544) * (1 + n1 * 1.1))) * (X >= 536) * (np.abs(Z - 928) < 300)
C *= 1 - k
for capa, cuanto in ((1, 0.5), (0, 0.32), (5, 0.18)):
    C[capa] += k * cuanto
C *= 1.6
cam = 1 - smooth(-0.8, 1.8, cam_d + n2 * 1.2)
C *= 1 - cam * 0.95
C[2] += cam * 2.4
for p in lugares:
    r = p["r"]
    v = (slice(int((p["z"] - r - 8 - Z0) // PASO), int((p["z"] + r + 8 - Z0) // PASO) + 1), slice(int((p["x"] - r - 8 - X0) // PASO), int((p["x"] + r + 8 - X0) // PASO) + 1))
    k = (1 - smooth(r * 0.55, r + 2, np.hypot(X[v] - p["x"], Z[v] - p["z"]) + n2[v] * 3)) * 0.8
    C[(15 if p["t"] in ("jefe", "santuario", "ruina", "columnata", "cupula", "forja") else 6)][v] += k * 1.5
C = np.clip(C, 0, None)
orden = np.argsort(-C, 0)[:3]
c1, c2, c3 = (np.take_along_axis(C, orden[i:i + 1], 0)[0] for i in range(3))
c1, c2 = c1 - c3 * 0.999, c2 - c3  # restando la tercera, cuando dos capas se cruzan de lugar no hay salto
suelo = (orden[0] * 16 + orden[1]).astype(np.uint8)
mezcla = np.clip(c2 / np.maximum(c1 + c2, 1e-4) * 510, 0, 255).astype(np.uint8)  # 255 = mitad y mitad
llano = (1 - smooth(27, 36, pend)) * smooth(0.5, 3.5, cam_d) * (~bajo_agua)
hueco = np.ones((N, N), np.float32)
for p in lugares:
    r = p["r"]
    v = (slice(int((p["z"] - r - 12 - Z0) // PASO), int((p["z"] + r + 12 - Z0) // PASO) + 1), slice(int((p["x"] - r - 12 - X0) // PASO), int((p["x"] + r + 12 - X0) // PASO) + 1))
    hueco[v] = np.minimum(hueco[v], smooth(r - 1, r + 7, np.hypot(X[v] - p["x"], Z[v] - p["z"])))
pasto = llano * (verde * (0.95 - tupido * 0.45) + w["archipielago"] * 0.95 + w["marjal"] * 0.6 + w["pantano_almas"] * 0.35 + w["sumergido"] * 0.12) * (0.55 + 0.45 * smooth(-0.3, 0.2, n1)) * (0.3 + hueco * 0.7)
pasto = pasto * (1 - k_mano) + llano * pasto_mano * (0.3 + hueco * 0.7)
DENSO = {"valle": 1.0, "ciudad": 0.62, "marjal": 0.55, "cordillera": 0.5, "desierto_cristal": 0.34, "cumbres_eternas": 0.42, "pantano_almas": 0.8,
         "archipielago": 0.62, "calcinadas": 0.36, "sumergido": 0.4, "dimension_vacio": 0.42}
bosque = sum(w[r] * k for r, k in DENSO.items()) * tupido * hueco * smooth(3, 12, cam_d) * (1 - smooth(34, 44, pend)) * (1 - smooth(250, 160, filo) * 0.6)

bosque = np.where(mano <= 0, bosque_mano, bosque * (1 - k_mano) + bosque_mano * (0.5 + tupido) * hueco * smooth(3, 12, cam_d) * (1 - smooth(34, 44, pend))).clip(0, 1)

# ---------------------------------------------------------------- salida
print("salida", flush=True)
u8 = lambda a: np.clip(a * 255 + 0.5, 0, 255).astype(np.uint8)
cod = lambda a: np.clip(np.rint((a - BASE_Y) / ESCALA), 1, 65535).astype("<u2")
cod(h).tofile(f"{OUT}/alto.bin")
suelo.tofile(f"{OUT}/suelo.bin")
mezcla.tofile(f"{OUT}/mezcla.bin")
u8(pasto).tofile(f"{OUT}/pasto.bin")
u8(bosque).tofile(f"{OUT}/bosque.bin")
bioma[::2, ::2].tofile(f"{OUT}/bioma.bin")
# agua por vértice cada 8 m, con margen para que la lámina se meta bajo la orilla
ax, az = np.meshgrid(X0 + 8.0 * np.arange(N // 2 + 1), Z0 + 8.0 * np.arange(N // 2 + 1))
nivel = en(np.where(agua > -900, agua, -50), ax, az, 0)
hay = nivel > -49
falta = ~hay
idx = ndimage.distance_transform_edt(falta, return_distances=False, return_indices=True)
nivel = np.where(ndimage.binary_dilation(hay, iterations=1), nivel[idx[0], idx[1]], -50)
np.where(nivel > -49, cod(nivel), 0).astype("<u2").tofile(f"{OUT}/agua.bin")
for r, v in orilla.items():
    v.astype("<f4").tofile(f"{OUT}/orilla_{r}.bin")
json.dump({"zonas": ZONAS, "lugares": lugares, "caminos": caminos, "rios": [[m, [list(q) for q in pts]] for m, _, pts in RIOS], "lagos": [list(q[:4]) for q in LAGOS],
           "foso": [*FOSO, FOSO_ANCHO, FOSO_NIVEL]}, open(os.path.join(RAIZ, "data/mundo.json"), "w"), separators=(",", ":"))

agua = np.where(agua_mano, h + 0.7, agua)
bajo_agua = np.where(mano <= 0, agua_mano, bajo_agua)
cam = np.maximum(cam, cam_mano * 0.9)

# ---------------------------------------------------------------- mapa de pergamino
COLOR = ["35331f", "4b4a2a", "8a6a42", "33291f", "5d5955", "4d4c4b", "605a52", "55514c", "c4cedb", "8fb4c8", "6d7a88", "3d4826", "3a2723", "32424a", "a08a62", "5f6468"]
hexc = lambda c: np.array([int(c[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255
pal = np.stack([hexc(c) for c in COLOR])
m2 = (mezcla / 510.0)[..., None]
img = pal[orden[0]] * (1 - m2) + pal[orden[1]] * m2
tz = np.zeros((N, N, 3), np.float32)
for r, c_ in {"desierto_cristal": "d9b071", "pantano_almas": "3f6b4d", "archipielago": "7fb08a", "calcinadas": "8a3a26", "sumergido": "3b8f93", "dimension_vacio": "6a4a9a", "cumbres_eternas": "dfe8f2"}.items():
    tz += w[r][..., None] * (hexc(c_) - img) * 0.42
img = img + tz
np.save(f"{OUT}/color.npy", img.astype(np.float32))
img = img * (1 - (bosque * 0.5)[..., None]) + np.array([0.10, 0.16, 0.10]) * (bosque * 0.5)[..., None] * (1 - (w["dimension_vacio"] + w["calcinadas"])[..., None])
luz = np.clip(0.80 - (gx + gz) * 0.55, 0.32, 1.4)[..., None]
img = img * luz * 1.45
TONO_AGUA = {"marjal": "2c4a3e", "pantano_almas": "2a4a40", "sumergido": "2f6f78", "archipielago": "3a7f92", "cordillera": "4a7890", "cumbres_eternas": "4a7890"}
mar = sum(w[r][..., None] * hexc(TONO_AGUA.get(r, "2d4c5a")) for r in ZONAS) * (1.18 - 0.42 * smooth(0.2, 3.0, agua - h))[..., None]
img = img + (mar - img) * smooth(-0.05, 0.22, agua - h)[..., None]
img = np.where((cam > 0.4)[..., None], np.array([0.66, 0.53, 0.34]), img)
curvas = (np.abs((h / 20) % 1 - 0.5) > 0.475) & ~bajo_agua & (pend > 5)
img = np.where(curvas[..., None], img * 0.78, img)
img *= (0.93 + np.random.default_rng(3).random((N, N))[..., None] * 0.1)
mapa = Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8))
base_ = np.clip(np.asarray(mapa).astype(np.float32), 0, 255)
# El detalle de cada zona a mano entra con una silueta irregular: el cuadrado en el que está hecha no se tiene que ver.
for r, (cx, cz, half) in MANO.items():
    F = 1024
    p = Image.open(os.path.join(RAIZ, "assets/regions", r, "mapa.png")).convert("RGB").resize((F, F), Image.LANCZOS)
    p = np.asarray(p).astype(np.float32) * (1.9 if r != "cordillera" else 2.7)
    if r == "marjal":
        p = np.where((p[..., 2] > p[..., 0] * 1.15)[..., None], p * [0.80, 0.84, 0.66], p)
    m = (np.arange(F) + 0.5) / F * 2 - 1
    mx, mz = np.meshgrid(m, m)
    gx_, gz_ = (mx * half + cx - X0) / PASO, (mz * half + cz - Z0) / PASO
    de = lambda a_: ndimage.map_coordinates(a_, [gz_, gx_], order=1, mode="nearest")
    abajo = np.stack([de(base_[..., i]) for i in range(3)], -1)
    bajas = lambda a_: ndimage.gaussian_filter(a_, (26, 26, 0), mode="nearest")
    redondo = (np.abs(mx) ** 2.6 + np.abs(mz) ** 2.6) ** (1 / 2.6)
    lejos_ = redondo + de(fbm(150, 221, 4)) * 0.34 + de(fbm(45, 223, 3)) * 0.10
    velo = (1 - smooth(0.52, 0.90, lejos_)) * (1 - smooth(0.90, 0.985, np.maximum(np.abs(mx), np.abs(mz))))
    p = p + (bajas(abajo) - bajas(p)) * smooth(0.30, 0.80, lejos_)[..., None]
    Image.fromarray(np.dstack([np.clip(p, 0, 255), velo * 255]).astype(np.uint8)).save(os.path.join(RAIZ, "assets/regions", r, "mapa_borde.png"))
    t = half * 2 // PASO
    chico = lambda a_: np.asarray(Image.fromarray(np.clip(a_, 0, 255).astype(np.uint8)).resize((t, t), Image.LANCZOS)).astype(np.float32)
    v = (slice((cz - half - Z0) // PASO, (cz - half - Z0) // PASO + t), slice((cx - half - X0) // PASO, (cx - half - X0) // PASO + t))
    vv = chico(velo * 255)[..., None] / 255
    base_[v] = base_[v] * (1 - vv) + chico(p) * vv
mapa = Image.fromarray(np.clip(base_, 0, 255).astype(np.uint8))
mapa = dibujar_construcciones(mapa)

mapa.save(
    os.path.join(
        RAIZ,
        "assets/regions/continente/mapa.png"
    )
)
mapa.save(os.path.join(RAIZ, "assets/regions/continente/mapa.png"))
print("alturas %.1f..%.1f" % (h.min(), h.max()), "agua %.1f%%" % (bajo_agua.mean() * 100), ">45°: %.1f%%" % ((pend > 45).mean() * 100))

# ---------------------------------------------------------------- lo que se ve a lo lejos: una malla de 32 m para todo el mapa
L = 32
nl = LADO // L + 1
lx, lz = np.meshgrid(X0 + L * np.arange(nl, dtype=np.float32), Z0 + L * np.arange(nl, dtype=np.float32))
# El más bajo de los alrededores: lo cercano, que se arma encima, siempre lo tapa.
bajo_ = ndimage.minimum_filter(np.where(bajo_agua, agua, h), 5)
ly = en(ndimage.gaussian_filter(bajo_, 1), lx, lz) - 0.6
lg = np.gradient(en(ndimage.gaussian_filter(h, 3), lx, lz), L)
ln = np.stack([-lg[1], np.ones_like(ly), -lg[0]], -1)
ln /= np.linalg.norm(ln, axis=-1, keepdims=True)
col = np.load(f"{OUT}/color.npy")
arb = (bosque * 0.75)[..., None] * (1 - (w["dimension_vacio"] + w["calcinadas"] + w["desierto_cristal"])[..., None])
col = col * (1 - arb) + np.array([0.13, 0.18, 0.11]) * arb
frio_ = (w["cumbres_eternas"] + w["cordillera"])[..., None]
col = np.where(bajo_agua[..., None], mar * 0.8, col)
lc = np.stack([en(ndimage.gaussian_filter(col[..., i], 3), lx, lz) for i in range(3)] + [en(bajo_agua.astype(np.float32), lx, lz) > 0.55], -1)
vt = np.concatenate([np.stack([lx, ly, lz], -1), ln, lc], -1).astype("<f4")
CH = 32
with open(f"{OUT}/lejos.bin", "wb") as f_:
    np.array([(nl // CH) ** 2], "<i4").tofile(f_)
    for r_ in range(0, nl - 1, CH):
        for c__ in range(0, nl - 1, CH):
            v_ = vt[r_:r_ + CH + 1, c__:c__ + CH + 1]
            a_ = (np.arange(CH)[:, None] * (CH + 1) + np.arange(CH)).ravel()
            tri = np.stack([a_, a_ + 1, a_ + CH + 1, a_ + 1, a_ + CH + 2, a_ + CH + 1], 1).ravel().astype("<i4")
            np.array([v_.size // 10, len(tri)], "<i4").tofile(f_)
            v_.tofile(f_)
            tri.tofile(f_)
print("listo")
