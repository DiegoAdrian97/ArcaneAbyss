"""The rest of the continent, seen from afar: python3 tools/mundo/continente.py
One low mesh around the playable regions (mountains, marsh, snowy range, coast, sea) plus its map.
World metres, x east, z south. Out: tools/mundo/out/continente/{malla,arboles}.bin, assets/regions/continente/mapa.png."""
import os

import numpy as np
from PIL import Image
from scipy import ndimage

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "../.."))
OUT = os.path.join(AQUI, "out/continente")
MAPA = os.path.join(RAIZ, "assets/regions/continente")
for d in (OUT, MAPA):
    os.makedirs(d, exist_ok=True)

SEA = 0.0
REGIONS = {"valle": (0, 0, 384), "ciudad": (0, 928, 544), "marjal": (-800, 928, 256), "cordillera": (800, 928, 256)}  # `origin` and `half` in data/region/*.tres
SWAMP, SNOW = (-800, 928), (800, 928)  # the climate that goes on around the Marjal and the Cordillera
STEP = 16
X0, X1, Z0, Z1 = -2240, 2240, -1728, 2752

xs, zs = np.arange(X0, X1 + 1, STEP), np.arange(Z0, Z1 + 1, STEP)
X, Z = np.meshgrid(xs.astype(np.float32), zs.astype(np.float32))
_rng = np.random.default_rng(91)
_tiles = [ndimage.gaussian_filter(np.random.default_rng(100 + i).random((256, 256)).astype(np.float32), 0.8, mode="wrap") for i in range(8)]
_tiles = [(t - t.mean()) / t.std() * 0.33 for t in _tiles]


def noise(scale, seed):
    return ndimage.map_coordinates(_tiles[seed % 8], [Z / scale * 2.4 + seed * 17.3, X / scale * 2.4 + seed * 31.7], order=1, mode="wrap")


def fbm(scale, seed, octaves=5):
    return sum(noise(scale / 2 ** o, seed + o) * 0.55 ** o for o in range(octaves))


def ridged(scale, seed):
    return sum((1 - np.abs(noise(scale / 2 ** o, seed + o)) * 1.6) * 0.5 ** o for o in range(5)) / 1.9


def smooth(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def box(cx, cz, r=256):
    """Signed distance to a region's square."""
    dx, dz = np.abs(X - cx) - r, np.abs(Z - cz) - r
    return np.hypot(np.maximum(dx, 0), np.maximum(dz, 0)) + np.minimum(np.maximum(dx, dz), 0)


# ---------------------------------------------------------------- land
coast = np.hypot((X - 0) / 1.28, (Z - 544) / 1.16) + fbm(620, 3) * 230
land = 1 - smooth(1130, 1390, coast)
h = -14 + land * 40 + fbm(300, 11) * 10 * land
north = smooth(-470, -960, Z + fbm(400, 21) * 120) * land
h += north * (70 + np.clip(ridged(420, 23), 0, 2) * 190)
snow = (1 - smooth(120, 620, box(*SNOW) + fbm(260, 31) * 70)) * land
h += snow * (60 + np.clip(ridged(360, 33), 0, 2) * 230)
swamp = (1 - smooth(40, 330, box(*SWAMP) + fbm(240, 41) * 60))
h = h * (1 - swamp) + swamp * (1.0 + fbm(70, 43) * 4.5)  # pools where it dips under the sea level
south = smooth(1570, 1800, Z) * land * (1 - snow)
h += south * np.clip(ridged(330, 53), 0, 2) * 46

# ---------------------------------------------------------------- meet the regions' edges
play = np.full(X.shape, 1e9, np.float32)
rim = np.zeros(X.shape, np.float32)
for rid, (cx, cz, HALF) in REGIONS.items():
    a = np.fromfile(os.path.join(AQUI, "out", rid, "altura.bin"), "<f4").reshape(HALF * 2 + 1, HALF * 2 + 1)
    low = ndimage.minimum_filter(a, 17)  # under every bump within half a cell: the region's own rim covers the joint
    d = box(cx, cz, HALF)
    px, pz = np.clip(X - cx, -HALF, HALF) + HALF, np.clip(Z - cz, -HALF, HALF) + HALF
    e = low[np.rint(pz).astype(int), np.rint(px).astype(int)]
    rim = np.where(d < play, e, rim)
    play = np.minimum(play, d)
k = 1 - smooth(0, 190, play + fbm(120, 61, 3) * 26 * smooth(0, 60, play))
h = h + (rim - 1.0 + fbm(60, 63, 3) * 7 * smooth(8, 50, play) - h) * k
h = np.where(play < -1, rim - 60, h).astype(np.float32)  # tucked under the region
sea = h < SEA
h = np.maximum(h, SEA - 0.4 * sea)

# ---------------------------------------------------------------- colour (linear is done by the shader)
gz, gx = np.gradient(h, STEP)
slope = np.degrees(np.arctan(np.hypot(gx, gz)))
hexc = lambda c: np.array([int(c[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255
forest = smooth(-0.25, 0.25, fbm(130, 71, 4)) * smooth(70, 30, slope * 1.9) * (1 - north * 0.8) * (1 - snow * 0.9) * (1 - swamp) * smooth(3, 9, h) * smooth(190, 110, h)
col = np.zeros(h.shape + (3,), np.float32) + hexc("474a2c")
mix = lambda c, w: col + (hexc(c) - col) * np.clip(w, 0, 1)[..., None]
col = mix("59563a", smooth(-0.1, 0.4, fbm(90, 73, 3)))
col = mix("26301e", forest)
col = mix("3a3d25", swamp)
col = mix("54504b", smooth(22, 36, slope + fbm(50, 75, 3) * 6))
col = mix("b9c2cc", np.maximum(snow, north * smooth(130, 190, h)) * smooth(52, 34, slope) * smooth(45, 95, h + fbm(60, 77, 3) * 14))
col = mix("7d7258", smooth(5, 1.5, h) * (1 - swamp) * (~sea))
col = mix("1c2b33", sea * 1.0)
col = mix("262d20", (sea * swamp))
flat_water = sea.astype(np.float32)

# ---------------------------------------------------------------- mesh, in chunks: position, normal, colour + water flag
n = np.stack([-gx, np.ones_like(h), -gz], -1)
n /= np.linalg.norm(n, axis=-1, keepdims=True)
verts = np.concatenate([np.stack([X, h, Z], -1), n, col, flat_water[..., None]], -1).astype("<f4")
hidden = play < -STEP * 1.5  # fully under a region
CH = 28
rows, cols = verts.shape[:2]
with open(os.path.join(OUT, "malla.bin"), "wb") as f:
    pieces = []
    for r in range(0, rows - 1, CH):
        for c in range(0, cols - 1, CH):
            v = verts[r:r + CH + 1, c:c + CH + 1]
            hid = hidden[r:r + CH + 1, c:c + CH + 1]
            w = v.shape[1]
            a = (np.arange(v.shape[0] - 1)[:, None] * w + np.arange(w - 1)).ravel()
            keep = ~(hid[:-1, :-1] & hid[1:, 1:] & hid[:-1, 1:] & hid[1:, :-1]).ravel()
            wet = (v[..., 9].min() > 0.5) and not (v[..., 9].max() < 0.5)
            a = a[keep]
            if len(a) == 0:
                continue
            tri = np.stack([a, a + 1, a + w, a + 1, a + w + 1, a + w], 1).ravel().astype("<i4")
            pieces.append((v.reshape(-1, 10), tri))
    np.array([len(pieces)], "<i4").tofile(f)
    for v, tri in pieces:
        np.array([len(v), len(tri)], "<i4").tofile(f)
        v.tofile(f)
        tri.tofile(f)

# ---------------------------------------------------------------- the forest goes on for a while past the rim
g = np.arange(-840, 841, 9.0)
tx, tz = np.meshgrid(g, np.arange(-690, 1777, 9.0))
tx, tz = (a.ravel() + _rng.uniform(-4, 4, a.size) for a in (tx, tz))
at = lambda a: ndimage.map_coordinates(a, [(tz - Z0) / STEP, (tx - X0) / STEP], order=1)
keep = (at(play) > 10) & (at(play) < 270) & (_rng.random(tx.size) < at(forest.astype(np.float32)) * 0.8 * smooth(270, 150, at(play)) + 0.03) & (at(slope.astype(np.float32)) < 40) & (at(h) > 3)
tx, tz = tx[keep], tz[keep]
np.stack([tx, at(h) - 0.4, tz, _rng.uniform(0, 6.283, tx.size), _rng.uniform(0.85, 1.5, tx.size)], 1).astype("<f4").tofile(os.path.join(OUT, "arboles.bin"))

# ---------------------------------------------------------------- parchment map, same ink as the regions'
big = lambda a, o=1: ndimage.zoom(a, 1024 / a.shape[0], order=o)
H = big(h)
gz, gx = np.gradient(H, (Z1 - Z0) / 1024)
shade = np.clip(0.78 - (gx + gz) * 0.42, 0.34, 1.35)[..., None]
img = np.stack([big(col[..., i]) for i in range(3)], -1) * shade * 1.35
img *= (0.9 + np.random.default_rng(3).random(H.shape)[..., None] * 0.12)
line = (np.abs((H / 24) % 1 - 0.5) > 0.47) & (H > 6)
img = np.where(line[..., None], img * 0.72, img)
shore = ndimage.binary_dilation(big(flat_water) > 0.5, iterations=2) & ~(big(flat_water) > 0.5)
img = np.where(shore[..., None], hexc("8c7a55") * 0.8, img)
Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8)).save(os.path.join(MAPA, "mapa.png"))
print("piezas", len(pieces), "triángulos", sum(len(t) for _, t in pieces) // 3, "árboles", tx.size, "altura", float(h.min()), float(h.max()))
