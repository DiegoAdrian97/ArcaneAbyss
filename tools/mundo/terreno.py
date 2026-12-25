#!/usr/bin/env python3
"""Offline terrain: relief, erosion, control maps, scatter, map image.
usage: terreno.py <region>  ->  tools/mundo/out/<region>/ (raw data for region_builder.gd) + assets/regions/<region>/mapa.png
The layout module (valle.py, ciudad.py) holds every hand-placed number; what a region does not have is optional."""
import ctypes, importlib, json, math, os, subprocess, sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(os.path.dirname(AQUI))
N, HALF = 513, 256
rid = sys.argv[1] if len(sys.argv) > 1 else "valle"
L = importlib.import_module(rid)
rng = np.random.default_rng(L.SEED)
CRYPT = getattr(L, "CRYPT", None)  # (x, z) of the cliff mouth
POOLS = getattr(L, "POOLS", [])  # (x, z, radius, level, depth, bank)
ASH = getattr(L, "ASH", [])  # (x, z, radius, blend)
YARD = getattr(L, "YARD", None)
OUT = os.path.join(AQUI, "out", rid)
os.makedirs(OUT, exist_ok=True)
os.makedirs(os.path.join(RAIZ, "assets/regions", rid), exist_ok=True)
Z, X = np.mgrid[-HALF:HALF + 1, -HALF:HALF + 1].astype(np.float32)


def noise(scale, seed, x=X, z=Z):
    r = np.random.default_rng(seed).random((256, 256)).astype(np.float32)
    return ndimage.map_coordinates(r, [z / scale % 256, x / scale % 256], order=3, mode="grid-wrap")


def fbm(scale, seed, octaves=4, x=X, z=Z):
    s, a, t = 0, 1.0, 0
    for o in range(octaves):
        s = s + (noise(scale / 2 ** o, seed + o, x, z) - 0.5) * a
        t += a
        a *= 0.5
    return s / t * 2.0  # ~[-1, 1]


def smooth(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def catmull(pts, step=0.7):
    p = [np.array(v, float) for v in pts]
    p = [2 * p[0] - p[1]] + p + [2 * p[-1] - p[-2]]
    out = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]
        n = max(int(np.linalg.norm((c - b)[:2]) / step), 2)
        for t in np.linspace(0, 1, n, endpoint=False):
            out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    out.append(p[-2])
    return np.array(out)


def along(pts):
    """Distance field to a polyline and, per cell, the index of the nearest sample."""
    mask = np.ones((N, N), bool)
    idx = np.zeros((N, N), np.int32)
    for i, q in enumerate(pts):
        ix, iz = int(round(q[0])) + HALF, int(round(q[1])) + HALF
        if 0 <= ix < N and 0 <= iz < N:
            mask[iz, ix] = False
            idx[iz, ix] = i
    dist, (ni, nj) = ndimage.distance_transform_edt(mask, return_indices=True)
    return dist.astype(np.float32), idx[ni, nj]


def disc(x, z, r, blend, wob=0.0):
    d = np.hypot(X - x, Z - z) + wob
    return 1 - smooth(r, r + blend, d)


# ---------------------------------------------------------------- macro relief
wx = X + fbm(70, 11) * 22 + fbm(19, 21, 3) * 5
wz = Z + fbm(70, 12) * 22 + fbm(19, 22, 3) * 5
inside = Image.new("1", (N, N), 0)
ImageDraw.Draw(inside).polygon([(x + HALF, z + HALF) for x, z in L.BASIN], fill=1)
inside = np.array(inside)
sd = ndimage.distance_transform_edt(~inside) - ndimage.distance_transform_edt(inside)
sd = ndimage.map_coordinates(sd.astype(np.float32), [wz + HALF, wx + HALF], order=1, mode="nearest")

h = 10.5 + fbm(95, 31) * 4.0 + fbm(28, 32, 3) * 1.1 + smooth(40, -200, Z) * getattr(L, "NORTH_RISE", 6.0)
for x, z, r, amp in L.HILLS:
    h += amp * np.clip(1 - (np.hypot(wx - x, wz - z) / r) ** 2, 0, 1) ** 1.6
# Walls: two cliff bands separated by a ledge, then ragged crests.
crest = fbm(42, 41) * 9 + fbm(13, 42, 3) * 3
h += smooth(-14, 2, sd) * 3.0 + smooth(1, 7, sd) * 13.0 + smooth(14, 22, sd) * (15.0 + crest * 0.6) + smooth(24, 60, sd) * (10 + crest)
h += fbm(9, 43, 3) * 1.6 * smooth(0, 10, sd)
# The crypt cliff: one tall flat face the entrance is carved into.
face = np.zeros((N, N), np.float32)
if CRYPT:
    face = smooth(-203.5, -208.5, Z + fbm(23, 44, 3) * 1.6) * (1 - smooth(34, 70, np.abs(X - CRYPT[0])))
    h = np.maximum(h, 17.0 + face * (30 + fbm(16, 45) * 7))
h = h.astype(np.float32)

# ---------------------------------------------------------------- erosion
so = os.path.join(OUT, "erosion.so")
subprocess.check_call(["gcc", "-O3", "-shared", "-fPIC", os.path.join(AQUI, "erosion.c"), "-o", so, "-lm"])
lib = ctypes.CDLL(so)
h = np.ascontiguousarray(h)
ptr = h.ctypes.data_as(ctypes.POINTER(ctypes.c_float))
before = h.copy()
lib.hydraulic(ptr, N, 160000)
h[:] = before + ndimage.gaussian_filter(h - before, 0.8)
lib.thermal(ptr, N, 12, ctypes.c_float(2.6))
h[:] = h + (ndimage.gaussian_filter(h, 1.0) - h) * (1 - smooth(-8, 4, sd))

# ---------------------------------------------------------------- flats, river, roads
for name, (x, z, r, y, blend) in L.FLATS.items():
    w = disc(x, z, r, blend, fbm(11, 51, 3) * 3)
    target = y if y is not None else float(h[z + HALF, x + HALF])
    h += (target + fbm(14, 52, 2) * 0.12 - h) * w
# crypt face survives the forecourt flattening
h = np.where(face > 0.02, np.maximum(h, 17.0 + face * (30 + fbm(16, 45) * 7)), h).astype(np.float32)

river = catmull(L.RIVER)
rd, ri = along(river)
level = river[ri, 2].astype(np.float32)
rd = rd + fbm(12, 53, 3) * 1.8
# Banks: never higher than a gentle slope from the water line; bed ~0.75 m deep (wadeable).
bank = level + 0.35 + np.maximum(rd - L.RIVER_HALF - 1.0, 0) * 0.34 + smooth(8, 30, rd) * 30
h = np.minimum(h, bank)
bed = level - 0.8 + fbm(5, 54, 2) * 0.12
h = np.where(rd < L.RIVER_HALF + 1.5, h + (bed - h) * (1 - smooth(L.RIVER_HALF - 1.2, L.RIVER_HALF + 1.5, rd)), h)
valley = (1 - smooth(5, 16, rd))
h = np.where(rd > L.RIVER_HALF + 1.5, np.maximum(h, (level + 0.25) * valley + h * (1 - valley)), h)

for px, pz, pr, lv, depth, bk in POOLS:
    d = np.hypot(X - px, Z - pz) + fbm(10, 55, 3) * 3.0
    h = np.minimum(h, lv + 0.4 + np.maximum(d - pr, 0) * 0.3 + smooth(pr + bk, pr + bk + 25, d) * 40)
    under = lv - depth * smooth(pr, pr - 9, d) + fbm(6, 56, 2) * 0.35
    h = np.where(d < pr, under, h)
h = h.astype(np.float32)

road_d = np.full((N, N), 1e9, np.float32)
road_w = np.zeros((N, N), np.float32)
senderos = {}
base = ndimage.gaussian_filter(h, 2.0)
for name, (half, pts) in L.ROADS.items():
    s = catmull(pts)
    prof = ndimage.map_coordinates(base, [s[:, 1] + HALF, s[:, 0] + HALF], order=1, mode="nearest")
    prof = ndimage.gaussian_filter1d(prof, 7, mode="nearest").astype(np.float32)
    d, i = along(s)
    w = 1 - smooth(half + 0.4, half + 5.0, d)
    w *= smooth(L.RIVER_HALF + 1.0, L.RIVER_HALF + 5.0, rd)  # never fill the river (the bridge spans it)
    h += (prof[i] - 0.14 * (1 - smooth(half * 0.6, half + 0.8, d)) - h) * w
    near = d - half
    better = near < road_d
    road_d = np.where(better, near, road_d)
    road_w = np.where(better, half, road_w)
    py = ndimage.map_coordinates(h, [s[:, 1] + HALF, s[:, 0] + HALF], order=1, mode="nearest")
    senderos[name] = {"half": half, "points": [[round(float(a), 2), round(float(b), 2), round(float(c), 2)] for (a, c), b in zip(s[::3, :2], py[::3])]}
h = h.astype(np.float32)

# ---------------------------------------------------------------- derived fields
gz, gx = np.gradient(h)
ny = 1 / np.sqrt(gx * gx + gz * gz + 1)
slope = np.degrees(np.arccos(ny))
water = np.full((N, N), -1e3, np.float32)
water = np.where(rd < L.RIVER_HALF + 6, level, water)
for px, pz, pr, lv, _depth, _bank in POOLS:
    water = np.where(np.hypot(X - px, Z - pz) < pr + 4, lv, water)
under = h < water - 0.04
wd = ndimage.distance_transform_edt(~under).astype(np.float32)
curv = ndimage.gaussian_filter(h, 6) - h  # >0 hollows
humid = np.clip((1 - smooth(2, 30, wd)) * 0.8 + smooth(0.1, 1.2, curv) * 0.6 + fbm(40, 61) * 0.45, 0, 1)

clear = np.zeros((N, N), np.float32)
for x, z, r in L.CLEARINGS:
    clear = np.maximum(clear, disc(x, z, r, 7, fbm(9, 62, 3) * 4))
vista = np.zeros((N, N), np.float32)
for a, b, w0, w1 in L.VISTAS:
    a, b = np.array(a, float), np.array(b, float)
    ab = b - a
    t = np.clip(((X - a[0]) * ab[0] + (Z - a[1]) * ab[1]) / (ab @ ab), 0, 1)
    d = np.hypot(X - a[0] - ab[0] * t, Z - a[1] - ab[1] * t) + fbm(8, 63, 2) * 2
    w = w0 + (w1 - w0) * t
    vista = np.maximum(vista, 1 - smooth(w * 0.5, w * 0.5 + 3, d))
forest = smooth(-0.42 + getattr(L, "SPARSE", 0.0), 0.18 + getattr(L, "SPARSE", 0.0), fbm(55, 64) + fbm(17, 65, 3) * 0.35 + 0.08)
forest *= (1 - clear) * (1 - vista) * (1 - smooth(34, 44, slope)) * smooth(0.6, 3.5, road_d) * smooth(1.0, 3.0, wd)

# ---------------------------------------------------------------- control maps
# layers: 0 suelo_bosque 1 pasto_tierra 2 sendero 3 barro 4 ceniza 5 roca 6 grava 7 musgo
w = np.zeros((8, N, N), np.float32)
n1, n2 = fbm(23, 71), fbm(8, 72, 3)
w[0] = smooth(0.1, 0.7, ndimage.gaussian_filter(forest, 3) + n2 * 0.3)
w[1] = 0.55 + n2 * 0.25 - w[0] * 0.5
ash = smooth(0.05, 0.5, fbm(31, 73) + smooth(30, -190, Z) * 0.45 - 0.2) * (1 - forest)
for ax, az, ar, ab in ASH:
    ash = np.maximum(ash, disc(ax, az, ar, ab, n2 * 8))
w[4] = ash * 1.4
w[7] = smooth(0.55, 0.9, humid + n2 * 0.25) * (0.35 + forest) * 0.9
w[3] = (1 - smooth(0.8, 3.8, wd + n2 * 2.0)) * 2.2 + smooth(0.45, 0.8, n1 + humid * 0.5 - 0.3) * (1 - smooth(0.5, 4, road_d)) * 0.8
# slot 6 is cobble (village and crypt forecourt); slopes and river bed use rock and mud
w[3] += (under & (rd < 8)) * 2.0
w[5] = smooth(34, 44, slope + n2 * 5) * 3.0
road = 1 - smooth(-0.5, 0.7, road_d + n2 * 0.9)
w[2] = road * 2.6
w[1] += (1 - smooth(0.2, 1.8, np.abs(road_d - 0.6) + n1)) * 0.5  # grassy verges
# village: cobbled heart and street, worn paths, tufted edges
def lines(spec):
    out = np.full((N, N), 1e9, np.float32)
    for half, pts in spec:
        out = np.minimum(out, along(catmull(pts, 0.5))[0] - half)
    return out


n3 = fbm(4, 75, 3)
yard = disc(*YARD, n1 * 14) if YARD else np.zeros((N, N), np.float32)
cx, cz, cr = getattr(L, "COBBLE_DISC", (0, 0, 0))
street = 1 - smooth(-0.5, 0.6, lines(getattr(L, "COBBLE_STREETS", [])) + n3 * 0.9) if cr else np.zeros((N, N), np.float32)
cobble = np.maximum(street, disc(cx, cz, cr, 2.5, n2 * 4 + n3 * 1.5)) if cr else street
for gx0, gz0, gr0 in getattr(L, "GARDENS", []):
    cobble = cobble * (1 - disc(gx0, gz0, gr0, 1.5, n3 * 1.5))
path = 1 - smooth(-0.4, 0.9, lines(getattr(L, "PATHS", [])) + n2 * 0.7 + n3 * 0.5)
w[0] *= 1 - yard * 0.9
w[1] += yard * 0.45
w[2] *= 1 - yard * 0.55 * (1 - path)
w[2] = np.maximum(w[2], path * 2.4)
w[2] += yard * smooth(0.05, 0.5, fbm(9, 76, 3)) * 0.7  # trodden patches
w *= 1 - cobble * 0.93
w[6] = cobble * 3.0
for px, pz, pr, pb, k in getattr(L, "PAVED", []):
    w[6] = np.maximum(w[6], disc(px, pz, pr, pb, n2 * 4) * k)
w = np.clip(w, 0, None)
w /= np.maximum(w.sum(0), 1e-4)

# vegetation shade / AO baked into vertex colour
ao = np.clip(1.0 - ndimage.gaussian_filter(forest, 4) * 0.42 - smooth(0.0, 2.5, curv) * 0.3, 0.3, 1)
grass = np.clip(w[1] * 1.5 + w[0] * 0.28 + w[7] * 0.45, 0, 1) * smooth(0.15, 1.6, road_d) * (1 - smooth(30, 38, slope)) * smooth(0.4, 1.5, wd)
grass = np.maximum(grass, yard * 0.62)
grass *= smooth(-0.55, 0.15, fbm(13, 74, 3)) * 0.75 + 0.25
grass = np.clip(grass * 1.15, 0, 1) * (1 - cobble) * (1 - path * 0.95) 
for px, pz, pr, pb in getattr(L, "BARE", []):
    grass *= 1 - disc(px, pz, pr, pb)
grass[under] = 0

surface = np.zeros((N, N), np.uint8)  # 0 tierra 1 piedra 2 madera 3 nieve 4 agua
surface[(w[5] > 0.4) | (w[6] > 0.55)] = 1
surface[under & (water - h > 0.12)] = 4
bx, bz, byaw, bl, bwid = L.BRIDGE
deck = (bl, bwid) if getattr(L, "BRIDGE_ALONG_X", False) else (bwid, bl)
surface[(np.abs(X - bx) <= deck[0] / 2) & (np.abs(Z - bz) <= deck[1] / 2)] = 1 if getattr(L, "BRIDGE_ALONG_X", False) else 2

# grass tint per sample (terrain colour under the clump)
tint = np.zeros((N, N, 3), np.float32)
for k, col in enumerate(("35331f", "4b4a2a", "5a4732", "33291f", "5d5955", "4d4c4b", "605a52", "3d4826")):
    c = np.array([int(col[i:i + 2], 16) for i in (0, 2, 4)]) / 255
    tint += w[k][..., None] * c
tint = np.clip(tint / np.array([0.29, 0.29, 0.165]) * (0.9 + n1[..., None] * 0.35), 0, 2) * 0.5

# ---------------------------------------------------------------- scatter
def sample(a, x, z):
    return a[np.clip(np.rint(z).astype(int) + HALF, 0, N - 1), np.clip(np.rint(x).astype(int) + HALF, 0, N - 1)]


def height(x, z):
    return ndimage.map_coordinates(h, [np.asarray(z) + HALF, np.asarray(x) + HALF], order=1, mode="nearest")


def candidates(spacing):
    g = np.arange(-250, 250, spacing)
    x, z = np.meshgrid(g, g)
    x = x + rng.uniform(-0.42, 0.42, x.shape) * spacing
    z = z + rng.uniform(-0.42, 0.42, z.shape) * spacing
    return x.ravel(), z.ravel()


dispersion = {}
occupied = np.zeros((N, N), bool)


def put(species, x, z, lo, hi, sink=0.05, claim=0.0):
    y = height(x, z) - sink
    for i in range(len(x)):
        if claim > 0:
            ix, iz = int(round(x[i])) + HALF, int(round(z[i])) + HALF
            r = int(claim)
            if occupied[max(iz - r, 0):iz + r + 1, max(ix - r, 0):ix + r + 1].any():
                continue
            occupied[iz, ix] = True
        dispersion.setdefault(species, []).append([round(float(x[i]), 2), round(float(y[i]), 2), round(float(z[i]), 2),
                                                   round(float(rng.uniform(0, math.tau)), 3), round(float(rng.uniform(lo, hi)), 3)])


def mixed(names, x, z, scale, seed):
    """Species clustering: each gets its own low-frequency patch field."""
    f = np.stack([sample(fbm(scale, seed + i * 7, 2), x, z) for i in range(len(names))])
    return (f + rng.uniform(-0.25, 0.25, f.shape)).argmax(0)


fx, fz, fs = np.array(L.FRAMING).T
for i in range(len(fx)):
    put("arbol_bosque_a" if i % 3 else "arbol_bosque_b", fx[i:i + 1], fz[i:i + 1], fs[i] * 0.95, fs[i] * 1.05, 0.15)
    occupied[int(fz[i]) + HALF, int(fx[i]) + HALF] = True

# trees: dense forest patches + thin ridge lines on the walls
x, z = candidates(4.4)
p = sample(forest, x, z)
keep = rng.random(x.size) < p * 0.78 * (1 - smooth(26, 60, sample(sd, x, z)))
keep |= (sample(sd, x, z) > 18) & (sample(sd, x, z) < 62) & (sample(slope, x, z) < 38) & (rng.random(x.size) < 0.14)
x, z = x[keep], z[keep]
deadness = sample(ash, x, z) + smooth(-90, -190, z) * 0.5 + sum(disc(ax, az, 30, 20)[np.rint(z).astype(int) + HALF, np.rint(x).astype(int) + HALF] for ax, az, _r, _b in ASH) * 0.6
dead = rng.random(x.size) < np.clip(deadness * 0.6, 0.02, 0.75)
kind = mixed(["arbol_bosque_a", "arbol_bosque_b", "arbol_bosque_c"], x, z, 40, 81)
for k, name in enumerate(["arbol_bosque_a", "arbol_bosque_b", "arbol_bosque_c"]):
    m = (~dead) & (kind == k)
    put(name, x[m], z[m], 0.8, 1.35, 0.15, 2)
kind = mixed(["arbol_muerto_a", "arbol_muerto_b"], x, z, 30, 85)
for k, name in enumerate(["arbol_muerto_a", "arbol_muerto_b"]):
    m = dead & (kind == k)
    put(name, x[m], z[m], 0.8, 1.25, 0.15, 2)

# undergrowth
x, z = candidates(2.3)
f = ndimage.gaussian_filter(forest, 2)
p = sample(f, x, z) * (0.25 + sample(humid, x, z)) * smooth(-0.1, 0.45, sample(fbm(11, 91, 3), x, z))
m = (rng.random(x.size) < p * 0.9) & (sample(road_d, x, z) > 0.7) & (sample(wd, x, z) > 0.8)
put("helecho", x[m], z[m], 0.65, 1.35, 0.04)

x, z = candidates(5.0)
edge = np.clip(1 - np.abs(sample(ndimage.gaussian_filter(forest, 4), x, z) - 0.3) * 3.5, 0, 1)
ok = (sample(road_d, x, z) > 1.2) & (sample(clear, x, z) < 0.5) & (sample(vista, x, z) < 0.6) & (sample(wd, x, z) > 1.0) & (sample(slope, x, z) < 34)
m = ok & (rng.random(x.size) < 0.05 + edge * 0.45)
kind = mixed(["arbusto_a", "arbusto_b"], x[m], z[m], 25, 93)
for k, name in enumerate(["arbusto_a", "arbusto_b"]):
    put(name, x[m][kind == k], z[m][kind == k], 0.7, 1.3, 0.08)

x, z = candidates(2.6)
bloom = smooth(0.25, 0.55, sample(fbm(14, 95, 3), x, z))
m = (rng.random(x.size) < bloom * 0.5) & (sample(forest, x, z) < 0.25) & (sample(road_d, x, z) > 0.6) & (sample(slope, x, z) < 28) & (sample(wd, x, z) > 1)
m &= sample(sd, x, z) < 0
kind = mixed(["flor_a", "flor_b"], x[m], z[m], 18, 97)
for k, name in enumerate(["flor_a", "flor_b"]):
    put(name, x[m][kind == k], z[m][kind == k], 0.7, 1.2, 0.02)

x, z = candidates(5.5)
m = (rng.random(x.size) < sample(forest, x, z) * sample(humid, x, z) * 0.45) & (sample(road_d, x, z) > 0.5) & (sample(wd, x, z) > 0.8)
kind = mixed(["hongo_a", "hongo_b"], x[m], z[m], 22, 99)
for k, name in enumerate(["hongo_a", "hongo_b"]):
    put(name, x[m][kind == k], z[m][kind == k], 0.7, 1.4, 0.03)

# logs, stumps and roots
for name, spacing, prob in (("tronco_caido", 17, 0.45), ("tocon", 14, 0.4), ("raiz_a", 15, 0.35)):
    x, z = candidates(spacing)
    m = (rng.random(x.size) < sample(forest, x, z) * prob) & (sample(road_d, x, z) > 2.5) & (sample(slope, x, z) < 24) & (sample(wd, x, z) > 1.5)
    put(name, x[m], z[m], 0.8, 1.2, 0.12, 1)

# rocks: scree under cliffs, boulders on slopes, pebbles by the river, sparse in the woods
x, z = candidates(5.0)
sl = sample(slope, x, z)
near_cliff = smooth(0.0, 4.0, sample(ndimage.maximum_filter(slope, 9) - slope, x, z) - 12)
p = 0.02 + near_cliff * 0.28 + smooth(24, 34, sl) * (1 - smooth(46, 55, sl)) * 0.3 + (1 - smooth(1, 5, sample(wd, x, z))) * 0.14
m = (rng.random(x.size) < p) & (sample(road_d, x, z) > 1.6) & (sample(clear, x, z) < 0.6) & (sample(sd, x, z) < 40)
size = rng.random(x.size) ** 2.5
put("roca_a", x[m & (size < 0.55)], z[m & (size < 0.55)], 0.3, 0.7, 0.2)
put("roca_b", x[m & (size >= 0.55)], z[m & (size >= 0.55)], 0.7, 1.7, 0.35, 1)

# boulders breaking up cliff faces
x, z = candidates(7.5)
m = (sample(slope, x, z) > 47) & (sample(sd, x, z) < 30) & (rng.random(x.size) < 0.6) & ~((np.abs(x - (CRYPT[0] if CRYPT else 1e6)) < 22) & (z < -195))
put("acantilado", x[m], z[m], 0.8, 1.5, 2.2)

# ---------------------------------------------------------------- rim
# A cliff all the way round, over the river mouths too: nothing walks off the map except through PASOS.
# Raised after the scatter so the rest of the valley keeps every tree and rock where it was.
rim_d = HALF - np.maximum(np.abs(X), np.abs(Z)) + fbm(16, 57, 3) * 2.0
rim = smooth(17, 9, rim_d)
# Gorges to the next region: (x0, z0, y0, x1, z1, y1, half width). Both sides end at the same height on the shared edge.
gorge = np.zeros((N, N), np.float32)
for x0, z0, y0, x1, z1, y1, half in getattr(L, "PASOS", []):
    dx, dz = x1 - x0, z1 - z0
    t = np.clip(((X - x0) * dx + (Z - z0) * dz) / (dx * dx + dz * dz), 0, 1)
    d = np.hypot(X - x0 - t * dx, Z - z0 - t * dz) + fbm(9, 58, 3) * 1.6
    k = 1 - smooth(half, half + 6.5, d)
    h += (y0 + (y1 - y0) * t + fbm(12, 59, 2) * 0.12 - h) * k
    gorge = np.maximum(gorge, k)
rim *= 1 - gorge
h = (h + rim * (17 + fbm(20, 58, 3) * 5)).astype(np.float32)
bare = smooth(0.02, 0.3, rim)
w *= 1 - bare
w[5] += bare
grass *= 1 - bare
under &= rim < 0.02
surface[rim > 0.02] = 1
# Level ground under each shrine: its stone ring is 4.4 m wide.
flat = h.copy()
for x, z in L.SHRINES:
    k = 1 - smooth(2.5, 6.0, np.hypot(X - x, Z - z))
    flat += (float(h[int(round(z)) + HALF, int(round(x)) + HALF]) - flat) * k
moved = (flat - h).astype(np.float32)
h = flat.astype(np.float32)
for items in dispersion.values():
    for i in items:
        i[1] = round(i[1] + float(ndimage.map_coordinates(moved, [[i[2] + HALF], [i[0] + HALF]], order=1)[0]), 2)
gz, gx = np.gradient(h)
slope = np.degrees(np.arccos(1 / np.sqrt(gx * gx + gz * gz + 1)))
# The edge shared with a neighbour is the neighbour's: one land, no step.
before = h.copy()
for side, other in getattr(L, "COSTURAS", {}).items():
    theirs = np.fromfile(os.path.join(AQUI, "out", other, "altura.bin"), "<f4").reshape(N, N)
    edge = {"N": theirs[-1][None, :], "S": theirs[0][None, :], "O": theirs[:, -1][:, None], "E": theirs[:, 0][:, None]}[side]
    k = smooth(30, 0, {"N": Z + HALF, "S": HALF - Z, "O": X + HALF, "E": HALF - X}[side])
    h += (edge - h) * k
    h[{"N": (0, slice(None)), "S": (-1, slice(None)), "O": (slice(None), 0), "E": (slice(None), -1)}[side]] = edge.ravel()
moved = h - before
for items in dispersion.values():
    for i in items:
        i[1] = round(i[1] + float(ndimage.map_coordinates(moved, [[i[2] + HALF], [i[0] + HALF]], order=1)[0]), 2)
gz, gx = np.gradient(h)
slope = np.degrees(np.arccos(1 / np.sqrt(gx * gx + gz * gz + 1)))
for hx, hz, hr, floor in getattr(L, "HOLES", []):
    pit = np.hypot(X - hx, Z - hz) < hr
    h[pit] = floor
    grass[pit] = 0
for species in dispersion:
    dispersion[species] = [i for i in dispersion[species] if max(sample(rim, np.array([i[0]]), np.array([i[2]]))[0], sample(gorge, np.array([i[0]]), np.array([i[2]]))[0]) < 0.02]

# ---------------------------------------------------------------- output
h.astype("<f4").tofile(os.path.join(OUT, "altura.bin"))
u8 = lambda a: np.clip(a * 255 + 0.5, 0, 255).astype(np.uint8)
u8(np.moveaxis(w[:4], 0, -1)).tofile(os.path.join(OUT, "control_a.bin"))
u8(np.moveaxis(w[4:], 0, -1)).tofile(os.path.join(OUT, "control_b.bin"))
u8(ao).tofile(os.path.join(OUT, "ao.bin"))
u8(grass).tofile(os.path.join(OUT, "pasto.bin"))
surface.tofile(os.path.join(OUT, "superficie.bin"))
u8(tint).tofile(os.path.join(OUT, "tinte.bin"))
# painted borders: ferns and flowers hugging paths, verges and the cobbles
x, z = candidates(1.5)
edge = np.minimum(np.minimum(road_d, lines(getattr(L, "PATHS", []))), lines(getattr(L, "COBBLE_STREETS", [])))
e = sample(edge, x, z)
m = (e > 0.35) & (e < 1.8) & (sample(cobble, x, z) < 0.1) & (sample(wd, x, z) > 1.0) & (sample(slope, x, z) < 25)
m &= rng.random(x.size) < smooth(-0.05, 0.45, sample(fbm(7, 99, 2), x, z)) * 0.5
x, z = x[m], z[m]
kind = rng.integers(0, 4, x.size)
for k, (name, lo, hi) in enumerate((("flor_a", 0.6, 1.0), ("flor_b", 0.6, 1.0), ("helecho", 0.35, 0.65), ("helecho", 0.5, 0.8))):
    put(name, x[kind == k], z[kind == k], lo, hi, 0.03)
json.dump(dispersion, open(os.path.join(OUT, "dispersion.json"), "w"))
json.dump(senderos, open(os.path.join(OUT, "senderos.json"), "w"))
json.dump({"river": [[round(float(a), 2), round(float(b), 2), round(float(c), 2)] for a, b, c in river[::4]],
           "river_half": L.RIVER_HALF, "pools": [q[:4] for q in POOLS], "bridge": L.BRIDGE,
           "flats": {k: [v[0], v[1]] for k, v in L.FLATS.items()},
           "buildings": getattr(L, "BUILDINGS", []), "wall": getattr(L, "WALL", [])}, open(os.path.join(OUT, "poi.json"), "w"))

# ---------------------------------------------------------------- previews: UI map (dark) + debug top-down
def render(dark):
    shade = np.clip(0.55 + (-gx * -0.6 + -gz * -0.6) * 0.45 * (0.7 if dark else 1.0), 0.15, 1.25)
    base = tint * 2 * np.array([0.29, 0.29, 0.165]) * (1.7 if dark else 2.0)
    img = base * shade[..., None]
    f = ndimage.gaussian_filter(forest, 1.0)[..., None]
    speck = smooth(-0.1, 0.4, fbm(3.5, 111, 2))[..., None]
    img = img * (1 - f * 0.75) + np.array([0.09, 0.14, 0.09]) * (0.6 + speck * 0.9) * f * 0.75
    img = np.where((slope > 42)[..., None], np.array([0.27, 0.26, 0.26]) * shade[..., None], img)
    img = np.where(under[..., None], np.array([0.13, 0.22, 0.27]) + 0.08 * (1 - smooth(0, 4, ndimage.distance_transform_edt(under)))[..., None], img)
    img = np.where((road > 0.35)[..., None], np.array([0.55, 0.45, 0.3]) if dark else np.array([0.62, 0.5, 0.33]), img)
    if dark:
        cont = (np.abs((h / 4.0) % 1.0 - 0.5) > 0.47) & (slope > 6)
        img = np.where(cont[..., None], img * 0.72, img)
        img *= (1 - smooth(8, 45, sd)[..., None] * 0.65) * (0.92 + fbm(6, 112, 3)[..., None] * 0.1)
    return Image.fromarray(u8(np.clip(img, 0, 1)))


m = render(True)
dr = ImageDraw.Draw(m)
dr.rectangle([bx - deck[0] / 2 + HALF, bz - deck[1] / 2 + HALF, bx + deck[0] / 2 + HALF, bz + deck[1] / 2 + HALF], fill=(120, 90, 55))
m = m.resize((1024, 1024), Image.LANCZOS)
if hasattr(L, "BUILDINGS"):  # the town, as ink on parchment
    big = m.resize((2048, 2048), Image.LANCZOS)
    dr = ImageDraw.Draw(big)
    for hx, hz, hr, _floor in getattr(L, "HOLES", []):
        dr.ellipse([(hx - hr + HALF) * 4, (hz - hr + HALF) * 4, (hx + hr + HALF) * 4, (hz + hr + HALF) * 4], fill=(18, 10, 26), outline=(150, 130, 170), width=5)
    for kind, x, z, yaw in L.WALL + L.BUILDINGS:
        bw, bd = L.SIZES[kind]
        c, sn = math.cos(yaw), math.sin(yaw)
        pts = [((x + a * bw / 2 * c + b * bd / 2 * sn + HALF) * 4, (z - a * bw / 2 * sn + b * bd / 2 * c + HALF) * 4) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        fill = (34, 32, 38) if kind.startswith(("mur", "mach", "puer")) else ((92, 74, 104) if kind.startswith(("sede", "aguja")) else (64, 58, 66))
        dr.polygon(pts, fill=fill, outline=(20, 17, 20))
        dr.line(pts + pts[:1], fill=(150, 134, 116), width=2)
    m = big.resize((1024, 1024), Image.LANCZOS)
m.save(os.path.join(RAIZ, "assets/regions", rid, "mapa.png"))
dbg = render(False).resize((1024, 1024))
dr = ImageDraw.Draw(dbg)
for name, pts in dispersion.items():
    if name.startswith("arbol"):
        for px, _, pz, _, s in pts:
            u, v = (px + HALF) * 2, (pz + HALF) * 2
            dr.ellipse([u - 2.5 * s, v - 2.5 * s, u + 2.5 * s, v + 2.5 * s], fill=(120, 105, 90) if "muerto" in name else (30, 60, 32))
for name, (x, z, *_r) in L.FLATS.items():
    dr.text(((x + HALF) * 2 - 20, (z + HALF) * 2), name, fill=(255, 240, 200))
dbg.save(os.path.join(OUT, "preview.png"))
print({k: len(v) for k, v in dispersion.items()})
print("alturas", float(h.min()), float(h.max()))
