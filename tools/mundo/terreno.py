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
rid = sys.argv[1] if len(sys.argv) > 1 else "valle"
L = importlib.import_module(rid)
HALF = getattr(L, "HALF", 256)  # same as `half` in data/region/<id>.tres; multiple of 32
N = HALF * 2 + 1
rng = np.random.default_rng(L.SEED)
CRYPT = getattr(L, "CRYPT", None)  # (x, z) of the cliff mouth
POOLS = getattr(L, "POOLS", [])  # (x, z, radius, level, depth, bank)
ASH = getattr(L, "ASH", [])  # (x, z, radius, blend)
YARD = getattr(L, "YARD", None)
# Every watercourse: (half width, points). A point is (x, z, level) or, at a waterfall, (x, z, level above, level below).
RIVERS = [(L.RIVER_HALF, L.RIVER)] + getattr(L, "STREAMS", [])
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


def course(pts, step=0.7):
    """Watercourse: the bed follows a spline, the level goes straight from point to point and drops at the falls."""
    flat = [(q[0], q[1]) for q in pts]
    out, falls = [], []
    for i in range(len(pts) - 1):
        seg = catmull(flat[max(i - 1, 0):i + 3], step)
        # catmull() pads its ends: keep only the stretch between points i and i + 1
        a, b = np.array(flat[i]), np.array(flat[i + 1])
        ia, ib = int(np.argmin(np.hypot(*(seg - a).T))), int(np.argmin(np.hypot(*(seg - b).T)))
        seg = seg[ia:ib + 1]
        t = np.linspace(0, 1, len(seg))
        lv = pts[i][-1] + (pts[i + 1][2] - pts[i][-1]) * t
        out.append(np.column_stack([seg, lv])[: None if i == len(pts) - 2 else -1])
        if i and len(pts[i]) == 4:
            d = seg[min(6, len(seg) - 1)] - seg[0]
            d /= np.linalg.norm(d)
            falls.append([float(a[0]), float(a[1]), pts[i][2], pts[i][3], float(d[0]), float(d[1])])
    return np.vstack(out), falls


def graded(prof, step, limit=0.24):
    """A road never climbs steeper than `limit`: between the profile cut down and the profile filled up."""
    lo, hi = prof.astype(np.float64).copy(), prof.astype(np.float64).copy()
    g = limit * step
    for a, b in ((range(1, len(prof)), -1), (range(len(prof) - 2, -1, -1), 1)):
        for i in a:
            lo[i] = min(lo[i], lo[i + b] + g)
            hi[i] = max(hi[i], hi[i + b] - g)
    return ndimage.gaussian_filter1d((lo + hi) / 2, 5, mode="nearest").astype(np.float32)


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

h = getattr(L, "BASE", 10.5) + fbm(95, 31) * 4.0 + fbm(28, 32, 3) * 1.1 + smooth(40, -200, Z) * getattr(L, "NORTH_RISE", 6.0)
if hasattr(L, "relieve"):  # a region with a shape of its own (terraces…): replaces the base, walls still go on top
    h = L.relieve(h, X, Z, wx, wz, fbm)
for x, z, r, amp in L.HILLS:
    h += amp * np.clip(1 - (np.hypot(wx - x, wz - z) / r) ** 2, 0, 1) ** 1.6
# Walls: two cliff bands separated by a ledge, then ragged crests.
crest = fbm(42, 41) * 9 + fbm(13, 42, 3) * 3
for poly, top, edge in getattr(L, "PLATEAUS", []):  # tableland: a height of its own behind a broken cliff
    im = Image.new("1", (N, N), 0)
    ImageDraw.Draw(im).polygon([(x + HALF, z + HALF) for x, z in poly], fill=1)
    im = np.array(im)
    pd = ndimage.distance_transform_edt(im) - ndimage.distance_transform_edt(~im)
    pd = ndimage.map_coordinates(pd.astype(np.float32), [wz + HALF, wx + HALF], order=1, mode="nearest")
    k = smooth(-edge * 0.5, edge * 0.5, pd + fbm(11, 47, 3) * 2.5)
    h += (top + (h - 12) * 0.45 - h) * k
# One open world (tools/mundo/mundo.py): no walls between regions, the land just goes on. BASIN is where a region's own
# content ends; a region that still wants its bowl sets CERRADA.
OPEN = not getattr(L, "CERRADA", False)
if OPEN:
    sd = np.full((N, N), -60.0, np.float32)
h += smooth(-14, 2, sd) * 3.0 + smooth(1, 7, sd) * 13.0 + smooth(14, 22, sd) * (15.0 + crest * 0.6) + smooth(24, 60, sd) * (10 + crest)
h += fbm(9, 43, 3) * 1.6 * smooth(0, 10, sd)
# The crypt cliff: one tall flat face the entrance is carved into.
face = np.zeros((N, N), np.float32)
if CRYPT:
    face = smooth(-203.5, -208.5, Z + fbm(23, 44, 3) * 1.6) * (1 - smooth(34, 70, np.abs(X - CRYPT[0])))
    face *= smooth(-282, -236, Z + fbm(31, 46, 3) * 14)  # a mountain of its own: behind it the land goes on
    h = np.where(face > 0.02, np.maximum(h, 17.0 + face * (30 + fbm(16, 45) * 7)), h)
h = h.astype(np.float32)

# ---------------------------------------------------------------- erosion
so = os.path.join(OUT, "erosion.so")
subprocess.check_call(["gcc", "-O3", "-shared", "-fPIC", os.path.join(AQUI, "erosion.c"), "-o", so, "-lm"])
lib = ctypes.CDLL(so)
h = np.ascontiguousarray(h)
ptr = h.ctypes.data_as(ctypes.POINTER(ctypes.c_float))
before = h.copy()
lib.hydraulic(ptr, N, int(160000 * (N / 513) ** 2))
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

# From here on `rd` is measured to the nearest watercourse as if it were the main river's width.
rd = np.full((N, N), 1e9, np.float32)
level = np.zeros((N, N), np.float32)
cursos, falls = [], []
wob = fbm(12, 53, 3)
if "--cauces" in sys.argv:  # natural ground at each point of the watercourses, to choose their levels
    soft = ndimage.gaussian_filter(h, 6)
    for rhalf, pts in RIVERS:
        print(rhalf, [(q[0], q[1], *q[2:], "suelo %.1f" % soft[int(np.clip(q[1] + HALF, 0, N - 1)), int(np.clip(q[0] + HALF, 0, N - 1))]) for q in pts])
    sys.exit()
for rhalf, pts in sorted(RIVERS, key=lambda q: q[0]):  # the wide ones last: they win at the meetings
    c, f = course(pts)
    falls += [q + [rhalf] for q in f]
    cursos.append([rhalf, c])
    di, ii = along(c)
    lv = c[ii, 2].astype(np.float32)
    di = di + wob * 1.8 * min(1.0, rhalf / L.RIVER_HALF)
    # Banks: never higher than a gentle slope from the water line; bed ~0.75 m deep (wadeable).
    bank = lv + 0.35 + np.maximum(di - rhalf - 1.0, 0) * 0.34 + smooth(8, 30, di) * 30
    h = np.minimum(h, bank)
    bed = lv - min(0.8, 0.28 + rhalf * 0.13) + fbm(5, 54, 2) * 0.12
    h = np.where(di < rhalf + 1.5, h + (bed - h) * (1 - smooth(rhalf - 1.2, rhalf + 1.5, di)), h)
    valley = (1 - smooth(5, 16, di))
    h = np.where(di > rhalf + 1.5, np.maximum(h, (lv + 0.25) * valley + h * (1 - valley)), h)
    eq = di - rhalf + L.RIVER_HALF
    near = (eq < rd) | (di < rhalf)
    rd = np.where(near, eq, rd)
    level = np.where(near, lv, level)
river = next(c for rhalf, c in cursos if rhalf == L.RIVER_HALF)
# At the foot of each fall the water has dug a pot.
for fx, fz, up, down, ux, uz, fh in falls:
    along_f, across_f = (X - fx) * ux + (Z - fz) * uz, np.abs((X - fx) * uz - (Z - fz) * ux)
    pot = smooth(-0.5, 1.0, along_f) * (1 - smooth(fh * 1.4, fh * 2.6, np.hypot(along_f - fh * 1.2, across_f)))
    h = np.where(pot > 0.02, np.minimum(h, h + (down - 1.3 - h) * pot), h)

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
bridges = []  # [x0, z0, x1, z1, width, water level]


def crossings(s, half, prof):
    """Where a road meets a stream it goes over it: the profile is carried across from bank to bank."""
    q = ndimage.map_coordinates(rd, [s[:, 1] + HALF, s[:, 0] + HALF], order=1, mode="nearest")
    lv = ndimage.map_coordinates(level, [s[:, 1] + HALF, s[:, 0] + HALF], order=1, mode="nearest")
    wet = np.flatnonzero(q < L.RIVER_HALF)
    for run in np.split(wet, np.flatnonzero(np.diff(wet) > 6) + 1) if wet.size else []:
        a, b = run[0], run[-1]
        while a > 0 and q[a] < L.RIVER_HALF + 3.6:
            a -= 1
        while b < len(s) - 1 and q[b] < L.RIVER_HALF + 3.6:
            b += 1
        if a == 0 or b == len(s) - 1:
            continue
        low = lv[run].mean() + 1.0
        prof[a:b + 1] = np.linspace(max(prof[a], low), max(prof[b], low), b - a + 1)
        mid = s[(a + b) // 2]
        if np.hypot(mid[0] - L.BRIDGE[0], mid[1] - L.BRIDGE[1]) > 14:
            bridges.append([float(v) for v in (*s[a, :2], *s[b, :2], half * 2 + 1.0, lv[run].mean())])
    return prof


for name, (half, pts) in L.ROADS.items():
    s = catmull(pts)
    prof = ndimage.map_coordinates(base, [s[:, 1] + HALF, s[:, 0] + HALF], order=1, mode="nearest")
    # Where it meets a road already laid, it starts from that road's height and leaves it as it is.
    laid = ndimage.map_coordinates(road_d, [s[:, 1] + HALF, s[:, 0] + HALF], order=1, mode="nearest")
    now = ndimage.map_coordinates(h, [s[:, 1] + HALF, s[:, 0] + HALF], order=1, mode="nearest")
    prof = np.where(laid < 0.5, now, prof)
    prof = graded(crossings(s, half, ndimage.gaussian_filter1d(prof, 7, mode="nearest")), 0.7)
    prof = np.maximum(prof, getattr(L, "ROAD_FLOOR", -1e3))  # causeways over a marsh
    d, i = along(s)
    w = 1 - smooth(half + 0.4, half + 5.0, d)
    w *= smooth(L.RIVER_HALF + 1.0, L.RIVER_HALF + 5.0, rd)  # never fill the river (the bridge spans it)
    w *= smooth(-0.2, 2.6, road_d)
    h += (prof[i] - 0.14 * (1 - smooth(half * 0.6, half + 0.8, d)) - h) * w
    near = d - half
    better = near < road_d
    road_d = np.where(better, near, road_d)
    road_w = np.where(better, half, road_w)
    py = ndimage.map_coordinates(h, [s[:, 1] + HALF, s[:, 0] + HALF], order=1, mode="nearest")
    senderos[name] = {"half": half, "points": [[round(float(a), 2), round(float(b), 2), round(float(c), 2)] for (a, c), b in zip(s[::3, :2], py[::3])]}
for x0, z0, x1, z1, half, floor in getattr(L, "CUTS", []):
    t = np.clip(((X - x0) * (x1 - x0) + (Z - z0) * (z1 - z0)) / ((x1 - x0) ** 2 + (z1 - z0) ** 2), 0, 1)
    d = np.hypot(X - x0 - (x1 - x0) * t, Z - z0 - (z1 - z0) * t) - half
    h += (floor - h) * (1 - smooth(0.0, 0.9, d))
    road_d = np.minimum(road_d, d)
if hasattr(L, "rematar"):  # steep country: the layout puts its own gradient back on the paths
    h = L.rematar(h, X, Z)
h = h.astype(np.float32)

# ---------------------------------------------------------------- derived fields
gz, gx = np.gradient(h)
ny = 1 / np.sqrt(gx * gx + gz * gz + 1)
slope = np.degrees(np.arccos(ny))
water = np.full((N, N), -1e3, np.float32)
water = np.where(rd < L.RIVER_HALF + 6, level, water)
for px, pz, pr, lv, _depth, _bank in POOLS:
    water = np.where(np.hypot(X - px, Z - pz) < pr + 4, lv, water)
if hasattr(L, "WATER_LEVEL"):  # a marsh: whatever lies below it is under water
    water = np.where(water < -999, L.WATER_LEVEL, water).astype(np.float32)
under = h < water - 0.04
wd = ndimage.distance_transform_edt(~under).astype(np.float32)
curv = ndimage.gaussian_filter(h, 6) - h  # >0 hollows
humid = np.clip((1 - smooth(2, 30, wd)) * 0.8 + smooth(0.1, 1.2, curv) * 0.6 + fbm(40, 61) * 0.45, 0, 1)

town = None  # metres inside the wall of a walled town, negative outside
if hasattr(L, "OUTLINE"):
    from PIL import Image as _I, ImageDraw as _D
    inside = _I.new("L", (N, N), 0)
    _D.Draw(inside).polygon([(x + HALF, z + HALF) for x, z in L.OUTLINE], fill=1)
    inside = np.asarray(inside).astype(bool)
    town = (ndimage.distance_transform_edt(inside) - ndimage.distance_transform_edt(~inside)).astype(np.float32)
clear = np.zeros((N, N), np.float32)
if town is not None:
    clear = smooth(-24, -14, town)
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
meadow = np.zeros((N, N), np.float32)
for x, z, r in getattr(L, "MEADOWS", []):
    meadow = np.maximum(meadow, disc(x, z, r, 12, fbm(15, 66, 3) * 9))
for _s, x, z, fw, fd, yaw, _k in getattr(L, "FIELDS", []):  # farmland: nothing but the crop
    c0, s0 = math.cos(yaw), math.sin(yaw)
    a0, b0 = np.abs((X - x) * c0 - (Z - z) * s0) - fw / 2, np.abs((X - x) * s0 + (Z - z) * c0) - fd / 2
    clear = np.maximum(clear, 1 - smooth(1.5, 4.0, np.maximum(a0, b0)))
forest *= 1 - meadow * 0.93
forest *= (1 - clear) * (1 - vista) * (1 - smooth(34, 44, slope)) * smooth(0.6, 3.5, road_d) * smooth(1.0, 3.0, wd)

# ---------------------------------------------------------------- control maps
# layers: 0 suelo_bosque 1 pasto_tierra 2 sendero 3 barro 4 ceniza 5 roca 6 grava 7 musgo
w = np.zeros((8, N, N), np.float32)
n1, n2 = fbm(23, 71), fbm(8, 72, 3)
w[0] = smooth(0.1, 0.7, ndimage.gaussian_filter(forest, 3) + n2 * 0.3)
w[1] = 0.55 + n2 * 0.25 - w[0] * 0.5
ash = smooth(0.05, 0.5, fbm(31, 73) + smooth(30, -190, Z) * smooth(-300, -220, Z) * 0.45 - 0.2) * (1 - forest)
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
if town is not None:  # cobbled up to the wall
    cobble = np.maximum(cobble, smooth(1.5, 4.5, town + n2 * 1.5))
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
for k, col in enumerate(getattr(L, "TINTE", ("35331f", "4b4a2a", "5a4732", "33291f", "5d5955", "4d4c4b", "605a52", "3d4826"))):
    c = np.array([int(col[i:i + 2], 16) for i in (0, 2, 4)]) / 255
    tint += w[k][..., None] * c
tint = np.clip(tint / np.array([0.29, 0.29, 0.165]) * (0.9 + n1[..., None] * 0.35), 0, 2) * 0.5

# ---------------------------------------------------------------- scatter
def sample(a, x, z):
    return a[np.clip(np.rint(z).astype(int) + HALF, 0, N - 1), np.clip(np.rint(x).astype(int) + HALF, 0, N - 1)]


def height(x, z):
    return ndimage.map_coordinates(h, [np.asarray(z) + HALF, np.asarray(x) + HALF], order=1, mode="nearest")


def candidates(spacing):
    g = np.arange(6 - HALF, HALF - 6, spacing)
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
deadness = sample(ash, x, z) + (disc(CRYPT[0], CRYPT[1], 70, 60)[np.rint(z).astype(int) + HALF, np.rint(x).astype(int) + HALF] * 0.5 if CRYPT else 0) + sum(disc(ax, az, 30, 20)[np.rint(z).astype(int) + HALF, np.rint(x).astype(int) + HALF] for ax, az, _r, _b in ASH) * 0.6
dead = rng.random(x.size) < np.clip(deadness * 0.6, 0.02, 0.75)
TREES = ["arbol_bosque_a", "arbol_bosque_b", "arbol_bosque_c", "pino_a", "pino_b", "arbol_otono", "arbol_dorado", "sauce", "cerezo"]
kind = mixed(TREES[:3], x, z, 40, 81)
# Each corner has its own woods: autumn, gold, blossom, high pines. Willows wherever there is water.
for bx0, bz0, br0, woods in getattr(L, "WOODS", []):
    here = rng.random(x.size) < disc(bx0, bz0, br0 * 0.7, br0 * 0.5, fbm(21, 67, 3) * 16)[np.rint(z).astype(int) + HALF, np.rint(x).astype(int) + HALF] * 0.88
    pick = np.array([TREES.index(t) for t in woods])[mixed(woods, x, z, 26, 86)]
    kind = np.where(here, pick, kind)
kind = np.where((sample(wd, x, z) < 13) & (rng.random(x.size) < 0.55), TREES.index("sauce"), kind)
kind = np.where((sample(h, x, z) > 27) & (rng.random(x.size) < 0.75), 3 + (rng.random(x.size) < 0.4), kind)
for k, name in enumerate(TREES):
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
bloom = np.maximum(smooth(0.25, 0.55, sample(fbm(14, 95, 3), x, z)), sample(meadow, x, z) * smooth(-0.25, 0.3, sample(fbm(10, 96, 3), x, z)) * 1.3)
m = (rng.random(x.size) < bloom * 0.5) & (sample(forest, x, z) < 0.25) & (sample(road_d, x, z) > 0.6) & (sample(slope, x, z) < 28) & (sample(wd, x, z) > 1)
m &= sample(sd, x, z) < 0
kind = mixed(["flor_a", "flor_b", "lavanda"], x[m], z[m], 18, 97)
for k, name in enumerate(["flor_a", "flor_b", "lavanda"]):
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
shape = rng.integers(0, 4, x.size)
for k, name in enumerate(["roca_a", "roca_c", "roca_d", "roca_a"]):
    q = m & (size < 0.55) & (shape == k)
    put(name, x[q], z[q], 0.3, 0.7, 0.2)
for k, name in enumerate(["roca_b", "roca_f"]):
    q = m & (size >= 0.55) & (shape % 2 == k)
    put(name, x[q], z[q], 0.7, 1.7, 0.35, 1)

# the water's edge: reeds, lilies where it is still, pebbles
x, z = candidates(1.9)
e = sample(ndimage.distance_transform_edt(under), x, z) - sample(wd, x, z)
calm = sample(rd, x, z) > L.RIVER_HALF + 2
reed = smooth(-0.1, 0.35, sample(fbm(13, 121, 3), x, z))
m = (e > -1.6) & (e < 1.4) & (rng.random(x.size) < reed * 0.75) & (sample(road_d, x, z) > 2.0) & (sample(slope, x, z) < 40)
put("juncos", x[m], z[m], 0.6, 1.1, 0.12)
m = (e > -2.5) & (e < 0.5) & (rng.random(x.size) < 0.12) & (sample(road_d, x, z) > 1.0)
put("roca_e", x[m], z[m], 0.6, 1.4, 0.06)
m = calm & (e > 2.0) & (rng.random(x.size) < smooth(-0.1, 0.3, sample(fbm(11, 122, 3), x, z)) * 0.5)
for px, pz, ps in zip(x[m], z[m], rng.uniform(0.8, 1.3, int(m.sum()))):
    dispersion.setdefault("nenufar", []).append([round(float(px), 2), round(float(sample(water, np.array([px]), np.array([pz]))[0]) + 0.01, 2), round(float(pz), 2), round(float(rng.uniform(0, math.tau)), 3), round(float(ps), 3)])

# farmland in rows, and anything else the layout wants thick in one place
for species, fx0, fz0, fw, fd, yaw, gap in getattr(L, "FIELDS", []):
    a, b = np.meshgrid(np.arange(-fw / 2, fw / 2, gap), np.arange(-fd / 2, fd / 2, gap * 0.8))
    a, b = a.ravel() + rng.uniform(-0.12, 0.12, a.size), b.ravel() + rng.uniform(-0.2, 0.2, a.size)
    x, z = fx0 + a * math.cos(yaw) + b * math.sin(yaw), fz0 - a * math.sin(yaw) + b * math.cos(yaw)
    ok = (sample(road_d, x, z) > 1.0) & (sample(wd, x, z) > 1.5) & (sample(slope, x, z) < 26) & (rng.random(x.size) < 0.94)
    put(species, x[ok], z[ok], 0.85, 1.15, 0.03)
for species, fx0, fz0, fr, count, lo, hi in getattr(L, "PATCHES", []):
    a, q = rng.uniform(0, math.tau, count), fr * np.sqrt(rng.random(count))
    x, z = fx0 + np.cos(a) * q, fz0 + np.sin(a) * q
    ok = (sample(road_d, x, z) > 1.4) & (sample(wd, x, z) > 1.0) & (sample(slope, x, z) < 32)
    put(species, x[ok], z[ok], lo, hi, 0.06, 1 if hi > 1.4 else 0)

# boulders breaking up cliff faces
x, z = candidates(7.5)
m = (sample(slope, x, z) > 47) & (sample(sd, x, z) < 30) & (rng.random(x.size) < 0.6) & ~((np.abs(x - (CRYPT[0] if CRYPT else 1e6)) < 22) & (z < -195))
for f in falls:  # nothing in front of the falling water
    m &= np.hypot(x - f[0], z - f[1]) > 13
m &= sample(road_d, x, z) > 5
put("acantilado", x[m], z[m], 0.8, 1.5, 2.2)

# ---------------------------------------------------------------- rim
# A cliff all the way round, over the river mouths too: nothing walks off the map except through PASOS.
# Raised after the scatter so the rest of the valley keeps every tree and rock where it was.
rim_d = HALF - np.maximum(np.abs(X), np.abs(Z)) + fbm(16, 57, 3) * 2.0
rim = smooth(17, 9, rim_d) * (0 if OPEN else 1)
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
    n0 = getattr(importlib.import_module(other), "HALF", 256) * 2 + 1
    theirs = np.fromfile(os.path.join(AQUI, "out", other, "altura.bin"), "<f4").reshape(n0, n0)
    line = {"N": theirs[-1], "S": theirs[0], "O": theirs[:, -1], "E": theirs[:, 0]}[side]
    # The neighbour may be narrower: only the stretch both share, fading out past its corners.
    pad = (N - n0) // 2
    full = np.pad(line, max(pad, 0), mode="edge") if pad >= 0 else line[-pad:N - pad]
    across = X if side in "NS" else Z
    ancho = getattr(L, "COSTURA_ANCHO", 90) if OPEN else 30
    if getattr(L, "COSTURA_IRREGULAR", False):  # laderas que entran y salen, no una pared a lo largo del borde
        libre = smooth(70, 120, np.abs(across - getattr(L, "COSTURA_PASO", 1e4)))  # el paso con su camino queda como estaba
        ancho = ancho * (1 + (0.35 + np.clip(fbm(75, 231, 3) * 1.5, -0.65, 0.75)) * libre)
    k = smooth(ancho, 0, {"N": Z + HALF, "S": HALF - Z, "O": X + HALF, "E": HALF - X}[side])
    k = k * (1 - smooth((n0 - 1) / 2, (n0 - 1) / 2 + 24, np.abs(across)))
    h += ((full[None, :] if side in "NS" else full[:, None]) - h) * k
moved = h - before
seco_ = (surface == 4) & (moved > 0.25)  # donde el terreno subió ya no hay agua
surface[seco_] = 0
under &= ~seco_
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
HARD = {"roca_a": 0.6, "roca_b": 1.5, "roca_c": 0.8, "roca_d": 0.8, "roca_e": 0.7, "roca_f": 1.7, "tronco_caido": 1.8, "raiz_a": 1.4, "tocon": 0.6, "hongo_gigante": 0.8, "cristal_gigante": 2.0}
for species in dispersion:  # and nothing solid stands on a road
    r = HARD.get(species, 0.7 if species.startswith(("arbol", "pino", "sauce", "cerezo")) else 0)
    if r:
        dispersion[species] = [i for i in dispersion[species] if sample(road_d, np.array([i[0]]), np.array([i[2]]))[0] > 0.3 + r * i[4]]
for species in dispersion:  # nothing grows through the cobbles
    dispersion[species] = [i for i in dispersion[species] if sample(cobble, np.array([i[0]]), np.array([i[2]]))[0] < 0.45]
for old, (new, every) in getattr(L, "REMAP", {}).items():  # another climate, another flora: swap or drop species
    items = dispersion.pop(old, [])
    if new:
        dispersion.setdefault(new, []).extend(items[::every])
json.dump(dispersion, open(os.path.join(OUT, "dispersion.json"), "w"))
json.dump(senderos, open(os.path.join(OUT, "senderos.json"), "w"))
json.dump({"river": [[round(float(a), 2), round(float(b), 2), round(float(c), 2)] for a, b, c in river[::4]],
           "river_half": L.RIVER_HALF,
           "streams": [[rhalf, [[round(float(v), 2) for v in q] for q in c[::3]]] for rhalf, c in cursos if c is not river],
           "falls": [[round(v, 2) for v in q] for q in falls], "pools": [q[:4] for q in POOLS], "bridge": L.BRIDGE,
           "bridges": [[round(v, 2) for v in q] for q in bridges],
           "meadows": getattr(L, "MEADOWS", []),
           "flats": {k: [v[0], v[1]] for k, v in L.FLATS.items()},
           "buildings": getattr(L, "BUILDINGS", []), "wall": getattr(L, "WALL", []), "streets": {k: v[1] for k, v in getattr(L, "STREETS", {}).items()}, "patios": getattr(L, "PATIOS", []), "outline": getattr(L, "OUTLINE", []), "pasos": getattr(L, "PASOS", [])}, open(os.path.join(OUT, "poi.json"), "w"))

# ---------------------------------------------------------------- previews: UI map (dark) + debug top-down
def render(dark):
    shade = np.clip(0.55 + (-gx * -0.6 + -gz * -0.6) * 0.45 * (0.7 if dark else 1.0), 0.15, 1.25)
    base = tint * 2 * np.array([0.29, 0.29, 0.165]) * (1.7 if dark else 2.0)
    if getattr(L, "MAPA_NEVADO", False):  # el suelo es nieve, no pasto
        base = np.array([0.40, 0.44, 0.50]) * (0.85 + 0.5 * base.mean(-1, keepdims=True) / (base.mean() + 1e-6) * 0.4)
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
PX = 1536 if HALF <= 384 else 2048  # keeps two pixels per metre on wider regions
m = m.resize((PX, PX), Image.LANCZOS)
if hasattr(L, "BUILDINGS"):  # the town, as ink on parchment
    K = 4
    big = m.resize((N * K, N * K), Image.LANCZOS)
    dr = ImageDraw.Draw(big)
    for hx, hz, hr, _floor in getattr(L, "HOLES", []):
        dr.ellipse([(hx - hr + HALF) * K, (hz - hr + HALF) * K, (hx + hr + HALF) * K, (hz + hr + HALF) * K], fill=(18, 10, 26), outline=(150, 130, 170), width=5)
    for kind, x, z, yaw in L.WALL + L.BUILDINGS:
        bw, bd = L.SIZES[kind]
        c, sn = math.cos(yaw), math.sin(yaw)
        pts = [((x + a * bw / 2 * c + b * bd / 2 * sn + HALF) * K, (z - a * bw / 2 * sn + b * bd / 2 * c + HALF) * K) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        fill = (34, 32, 38) if kind.startswith(("mur", "mach", "puer")) else ((92, 74, 104) if kind.startswith(("sede", "aguja")) else (64, 58, 66))
        dr.polygon(pts, fill=fill, outline=(20, 17, 20))
        dr.line(pts + pts[:1], fill=(150, 134, 116), width=2)
    m = big.resize((PX, PX), Image.LANCZOS)
m.save(os.path.join(RAIZ, "assets/regions", rid, "mapa.png"))
dbg = render(False).resize((N * 2, N * 2))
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
