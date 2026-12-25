"""Pintor propio en espacio UV: color con diseño de valor, normal (alta resolución + relieve procedural), ORM, emisivo."""
import math

import cv2
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

import geo
from geo import smooth, vnoise


def col(h):
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def mix(a, b, m):
    m = np.asarray(m)[..., None]
    return a * (1 - m) + b * m


def seg_dist(p, a, b):
    a, b = np.asarray(a), np.asarray(b)
    d = b - a
    t = np.clip(((p - a) @ d) / (d @ d), 0, 1)
    return np.linalg.norm(p - a - t[:, None] * d, axis=1), t


# ---------- oclusión y curvatura por vértice (sobre la malla densa) ----------
def vertex_ao(meshes, rays=28, dist=0.22):
    V = np.vstack([m.V for m in meshes])
    off, F = 0, []
    for m in meshes:
        F.append(m.F + off)
        off += len(m.V)
    bvh = BVHTree.FromPolygons(V.tolist(), np.vstack(F).tolist())
    rng = np.random.default_rng(3)
    u1, u2 = (np.arange(rays) + rng.random(rays)) / rays, (np.arange(rays) * 0.618034) % 1
    loc = np.stack([np.sqrt(u1) * np.cos(2 * math.pi * u2), np.sqrt(u1) * np.sin(2 * math.pi * u2), np.sqrt(1 - u1)], 1)
    for m in meshes:
        N = m.normals()
        ao = np.zeros(len(m.V))
        for i, (p, n) in enumerate(zip(m.V, N)):
            t = np.cross(n, (0.31, 0.89, 0.33))
            t /= np.linalg.norm(t) + 1e-12
            D = loc @ np.array([t, np.cross(n, t), n])
            o = Vector(p + n * 0.004)
            occ = 0.0
            for d in D.tolist():
                hit = bvh.ray_cast(o, Vector(d), dist)
                if hit[0] is not None:
                    occ += 1 - (hit[3] / dist) ** 2
            ao[i] = 1 - occ / rays
        nb = m.neighbors()
        lap = np.array([(m.V[list(x)].mean(0) - m.V[i]) @ N[i] / (np.linalg.norm(m.V[list(x)] - m.V[i], axis=1).mean() + 1e-9)
                        if x else 0 for i, x in enumerate(nb)])
        curv = np.clip(-lap * 2.2, -1, 1)
        for arr in (ao, curv):
            arr[:] = (arr + np.array([arr[list(x)].mean() if x else 0 for x in nb])) / 2 if len(arr) else arr
        m.A["ao"], m.A["curv"] = ao, curv


# ---------- rasterizado UV ----------
def rasterize(uv, size):
    """uv (M,3,2) en [0,1] -> (tri_id, bary) por texel."""
    tid = np.full((size, size), -1, np.int32)
    bar = np.zeros((size, size, 3), np.float32)
    P = uv * size - 0.5
    for i, (a, b, c) in enumerate(P):
        x0, y0 = np.floor(np.minimum(np.minimum(a, b), c) - 1).astype(int)
        x1, y1 = np.ceil(np.maximum(np.maximum(a, b), c) + 1).astype(int)
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, size - 1), min(y1, size - 1)
        det = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
        if abs(det) < 1e-9 or x1 < x0 or y1 < y0:
            continue
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1) - a[0], np.arange(y0, y1 + 1) - a[1])
        w1 = (xs * (c[1] - a[1]) - ys * (c[0] - a[0])) / det
        w2 = (ys * (b[0] - a[0]) - xs * (b[1] - a[1])) / det
        w0 = 1 - w1 - w2
        # tolerancia de ~0.7 texel para no dejar rendijas
        eps = 0.7 * max(np.linalg.norm(b - a), np.linalg.norm(c - a), np.linalg.norm(c - b)) / abs(det)
        inside = (w0 >= -eps) & (w1 >= -eps) & (w2 >= -eps)
        core = (w0 >= 0) & (w1 >= 0) & (w2 >= 0)
        sel = inside & (core | (tid[y0:y1 + 1, x0:x1 + 1] < 0))
        tid[y0:y1 + 1, x0:x1 + 1][sel] = i
        bw = np.clip(np.stack([w0, w1, w2], -1), 0, 1)
        bar[y0:y1 + 1, x0:x1 + 1][sel] = (bw / bw.sum(-1, keepdims=True))[sel]
    return tid, bar


def dilate(img, mask, it=10):
    img, mask = img.copy(), mask.copy()
    for _ in range(it):
        for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)):
            m2 = np.roll(mask, s, ax) & ~mask
            img[m2] = np.roll(img, s, ax)[m2]
            mask |= m2
    return img, mask


# ---------- materiales ----------
class Px:
    """Texels de una pieza."""

    def __init__(self, **kw):
        self.__dict__.update(kw)


def _trim(s, x, c, h):
    """Ribete cerca de los bordes + pespunte."""
    e = x.edge
    tw = s.get("trim_w", 0.02)
    if "trim" in s:
        m = smooth(tw + 0.0015, tw - 0.0015, e)
        tc = col(s["trim"]) * (1 + vnoise(x.p, 220)[:, None] * 0.07)
        if s.get("motif"):
            d = np.abs((x.luv[:, 0] / tw) % 1 - 0.5) + np.abs((e / tw) - 0.5)
            tc = mix(tc, col(s["motif"]), smooth(0.34, 0.28, d) * smooth(0.19, 0.23, d))
        tc = mix(tc, tc * 0.5, smooth(0.002, 0.0, np.abs(e - tw + 0.0022)))
        c = mix(c, tc, m)
        h = h + m * 0.0009
    at = (tw + 0.006) if "trim" in s else 0.011
    dash = smooth(0.35, 0.55, np.sin((x.luv[:, 0] + x.luv[:, 1]) * 900) * 0.5 + 0.5)
    st = smooth(0.0016, 0.0005, np.abs(e - at)) * dash * s.get("stitch", 1.0)
    return mix(c, np.minimum(c * 1.55 + 0.04, 1), st * 0.6), h + st * 0.0006


def cloth(s, x):
    c = col(s["color"]) * (1 + (vnoise(x.p, 9, 1) * 0.10 + vnoise(x.p, 34, 2) * 0.07)[:, None])
    u, v = x.luv[:, 0], x.luv[:, 1]
    w = s.get("weave", 1.0)
    weave = np.sin(u * 2 * math.pi / (0.006 * w)) * np.sin(v * 2 * math.pi / (0.006 * w))
    thread = vnoise(np.stack([u * 600, v * 60, u * 0], 1)) + vnoise(np.stack([u * 60, v * 600, u * 0], 1), 1, 5)
    c *= 1 + (weave * 0.045 + thread * 0.045)[:, None]
    h = (weave * 0.00022 + thread * 0.00016) * w
    if "stripe" in s:
        col2, z0, z1 = s["stripe"]
        c = mix(c, col(col2) * (1 + (thread * 0.06)[:, None]), smooth(z0 - .002, z0 + .002, x.p[:, 2]) * smooth(z1 + .002, z1 - .002, x.p[:, 2]))
    if "check" in s:  # cuadrillé tejido
        col2, step = s["check"]
        k = (np.sin(u * math.pi / step) > 0.55).astype(float) + (np.sin(v * math.pi / step) > 0.55)
        c = mix(c, col(col2), k * 0.28)
    c, h = _trim(s, x, c, h)
    wear = smooth(0.25, 0.8, x.curv) * 0.16
    c = mix(c, c * 1.35 + 0.02, wear)
    return c, np.full(len(c), s.get("rough", 0.92)), np.zeros(len(c)), h


def leather(s, x):
    mott = vnoise(x.p, 14, 3) * 0.14 + vnoise(x.p, 55, 4) * 0.09
    c = col(s["color"]) * (1 + mott[:, None])
    grain = vnoise(x.p, 330, 6)
    crease = smooth(0.12, 0.0, np.abs(vnoise(x.p, 38, 7))) * smooth(-0.1, 0.5, vnoise(x.p, 11, 8))
    c *= (1 + grain * 0.05 - crease * 0.16)[:, None]
    h = grain * 0.00022 - crease * 0.0006
    wear = np.clip(smooth(0.15, 0.7, x.curv) * 0.6 + smooth(0.012, 0.0, x.edge) * 0.45
                   + smooth(0.35, 0.8, vnoise(x.p, 24, 9)) * 0.22, 0, 1)
    c = mix(c, np.minimum(c * 1.6 + 0.045, 1), wear * 0.75)
    c, h = _trim(s, x, c, h)
    return c, s.get("rough", 0.62) - wear * 0.12 + grain * 0.04, np.zeros(len(c)), h


def metal(s, x):
    base = col(s["color"])
    c = base * (1 + (vnoise(x.p, 12, 10) * 0.16 + vnoise(x.p, 48, 11) * 0.07)[:, None])
    dent = vnoise(x.p, 46, 12)
    scratch = smooth(0.05, 0.0, np.abs(vnoise(x.p * (1, 1, 9), 28, 13))) * smooth(0.1, 0.6, vnoise(x.p, 17, 14))
    bright = np.clip(smooth(0.1, 0.65, x.curv) + smooth(0.007, 0.001, x.edge) + scratch * 0.6, 0, 1)
    dirt = np.clip(smooth(0.75, 0.3, x.ao) + smooth(0.1, -0.5, x.curv) * 0.5 + smooth(0.3, 0.8, vnoise(x.p, 21, 15)) * 0.35, 0, 1)
    c = mix(c, np.minimum(base * 1.75 + 0.06, 1), bright * 0.85)
    c = mix(c, col(s.get("dirt", "2a211c")), dirt * 0.5)
    rivet = np.zeros(len(c))
    if s.get("rivets"):
        step = s["rivets"]
        du = ((x.luv[:, 0] / step) % 1 - 0.5) * step
        d = np.sqrt(du ** 2 + (x.edge - 0.012) ** 2)
        rivet = smooth(0.0055, 0.003, d)
        c = mix(c, np.minimum(base * 1.9 + 0.08, 1), rivet)
    h = dent * 0.0007 - scratch * 0.0002 + np.sqrt(np.maximum(1 - (1 - rivet) ** 2, 0)) * 0.0022
    rough = s.get("rough", 0.42) + dirt * 0.3 - bright * 0.12 + dent * 0.05
    return c, rough, np.clip(1 - dirt * 0.5, 0, 1), h


def wood(s, x):
    u, v = x.luv[:, 0], x.luv[:, 1]
    g = np.sin((u + vnoise(np.stack([u * 30, v * 6, u * 0], 1)) * 0.012) * 900)
    c = col(s["color"]) * (1 + (g * 0.09 + vnoise(x.p, 18) * 0.1)[:, None])
    c = mix(c, c * 1.4 + 0.03, smooth(0.2, 0.7, x.curv))
    return c, np.full(len(c), 0.7), np.zeros(len(c)), g * 0.0002


def hair(s, x):
    u, v = x.luv[:, 0], x.luv[:, 1]
    q = np.stack([u * 520 + vnoise(np.stack([u * 60, v * 25, u * 0], 1)) * 3, v * 14, u * 0], 1)
    strand = vnoise(q, 1.0, 1) * 0.65 + vnoise(q * (2.3, 1.4, 1), 1.0, 2) * 0.35
    c = col(s["color"]) * (1 + (strand * 0.38 + vnoise(x.p, 24, 3) * 0.12)[:, None])
    if "grey" in s:
        c = mix(c, col(s["grey"]), smooth(0.05, 0.55, strand + vnoise(x.p, 30, 4) * 0.5) * s.get("grey_amt", 0.8))
    sheen = smooth(0.35, 0.95, x.n[:, 2]) * smooth(-0.1, 0.4, strand)
    c = mix(c, np.minimum(c * 1.7 + 0.05, 1), sheen * 0.45)
    c = mix(c, c * 0.55, smooth(0.0, -0.6, x.curv))
    return c, np.full(len(c), 0.82) - strand * 0.05, np.zeros(len(c)), strand * 0.0006


def eye(s, x):
    c0 = np.array(s["center"])
    r = s["radius"]
    dx, dz = (x.p[:, 0] - c0[0]) / r, (x.p[:, 2] - c0[2]) / r
    dz = dz + 0.02
    d = np.sqrt(dx * dx + dz * dz)
    c = np.tile(col("b8ada0"), (len(d), 1))
    c = mix(c, col("9a6a60"), smooth(0.6, 1.0, d) * 0.5)
    iris = smooth(0.62, 0.56, d)
    ic = col(s["color"]) * (0.8 + 0.55 * smooth(0.3, -0.35, dz) + 0.18 * vnoise(np.stack([np.arctan2(dz, dx) * 14, d * 4, d * 0], 1)))[:, None]
    ic = mix(ic, col(s["color"]) * 0.3, smooth(0.44, 0.57, d))
    c = mix(c, ic, iris)
    c = mix(c, col("0c0908"), smooth(0.27, 0.21, d))
    c *= (1 - 0.45 * smooth(0.05, 0.55, dz))[:, None]  # sombra del párpado
    glint = smooth(0.105, 0.06, np.sqrt((dx - 0.15) ** 2 + (dz - 0.17) ** 2))
    glint += smooth(0.06, 0.03, np.sqrt((dx + 0.14) ** 2 + (dz + 0.16) ** 2)) * 0.45
    c = mix(c, col("f4f6f8"), np.clip(glint, 0, 1))
    return c, np.full(len(d), 0.12), np.zeros(len(d)), d * 0


def gem(s, x):
    c = col(s["color"]) * (1 + vnoise(x.p, 120)[:, None] * 0.35)
    return c, np.full(len(c), 0.2), np.zeros(len(c)), c[:, 0] * 0


def skin(s, x):
    """Piel pintada: planos de la cara, rubor, labios, cejas, sombra de barba, arrugas."""
    f = s["face"]  # mouth, eyes {l,r}, chin, age (0..1)
    p = x.p
    base = col(s["color"])
    c = base * (1 + (vnoise(p, 28, 1) * 0.045 + vnoise(p, 110, 2) * 0.025)[:, None])
    c = mix(c, base * (1.08, 0.86, 0.82), smooth(0.1, 0.7, vnoise(p, 45, 3)) * 0.4)
    h = vnoise(p, 420, 4) * 0.00006
    age = f["age"]
    mouth = np.array(f["mouth"])
    el, er = np.array(f["eyes"]["l"]), np.array(f["eyes"]["r"])
    front = smooth(el[1] + 0.055, el[1] + 0.02, p[:, 1])
    red = base * (1.12, 0.72, 0.68)
    shade = base * (0.68, 0.55, 0.55)
    light = np.minimum(base * (1.16, 1.14, 1.1) + 0.015, 1)

    def blob(center, radii):
        return np.exp(-(((p - center) / radii) ** 2).sum(1))

    nose = np.array((0, mouth[1] - 0.012, (el[2] + mouth[2]) / 2 - 0.006))
    c = mix(c, red, blob(nose, (0.015, 0.03, 0.014)) * 0.55)
    for e in (el, er):
        sx = math.copysign(1, e[0])
        cheek = np.array((e[0] + sx * 0.012, e[1] + 0.012, e[2] - 0.038))
        c = mix(c, red, blob(cheek, (0.022, 0.04, 0.018)) * 0.45)
        c = mix(c, light, blob(cheek + (0, 0, 0.014), (0.02, 0.04, 0.007)) * 0.55)          # pómulo
        c = mix(c, shade, blob(cheek + (sx * 0.006, 0, -0.03), (0.02, 0.05, 0.014)) * (0.28 + 0.3 * f.get("gaunt", 0)))
        c = mix(c, shade, blob(e + (-sx * 0.006, 0, 0.006), (0.022, 0.04, 0.014)) * 0.34)    # cuenca
        c = mix(c, light, blob(e + (sx * 0.004, -0.008, 0.033), (0.026, 0.03, 0.008)) * 0.45)  # arco de la ceja
        # párpados y línea de pestañas
        d = np.sqrt((p[:, 0] - e[0]) ** 2 + (p[:, 2] - e[2]) ** 2)
        upper = smooth(-0.002, 0.003, p[:, 2] - e[2])
        lash = x.lid * smooth(0.0135, 0.0098, d) * front
        c = mix(c, col("2a1a16"), np.clip(lash * upper * 1.5 + lash * (1 - upper) * 0.55, 0, 0.9))
        crease = smooth(0.0022, 0.0006, np.abs(d - 0.0165)) * upper * front * smooth(0.02, 0.012, np.abs(p[:, 0] - e[0]))
        c = mix(c, shade, crease * 0.65)
        h -= crease * 0.0004
        # cejas
        if "brow" in s:
            t = (p[:, 0] - e[0]) * sx
            zb = e[2] + 0.0215 + 0.005 * np.sin((t + 0.02) * 55) + f.get("brow_angle", 0) * t
            bw = s.get("brow_w", 0.0042) * (1 - 0.55 * smooth(0.008, 0.03, t))
            hairs = 0.75 + 0.5 * vnoise(np.stack([p[:, 0] * 1400 - p[:, 2] * 700, p[:, 2] * 250, p[:, 0] * 0], 1))
            br = smooth(bw * 1.25, bw * 0.45, np.abs(p[:, 2] - zb)) * smooth(-0.024, -0.016, t) * smooth(0.034, 0.024, t)
            c = mix(c, col(s["brow"]), np.clip(br * hairs, 0, 1) * front * 0.95)
        # ojeras, patas de gallo
        bag = smooth(0.0028, 0.0004, np.abs(d - 0.0185)) * (p[:, 2] < e[2] - 0.006) * front
        c = mix(c, shade, bag * (0.25 + 0.6 * age))
        h -= bag * 0.0005 * (0.3 + age)
        if age > 0.3:
            out = e + (sx * 0.022, 0.006, 0)
            for ang in (0.45, 0.0, -0.45):
                dd, tt = seg_dist(p, out, out + (sx * 0.018, 0.006, 0.018 * ang))
                w = smooth(0.0017, 0.0003, dd) * (1 - tt) * age
                c = mix(c, shade, w * 0.8)
                h -= w * 0.0006
    if age > 0.3:
        xx = p[:, 0]
        for k in range(3):
            z = el[2] + 0.043 + k * 0.0125 + 0.0028 * np.sin(xx * 95 + k * 2) + vnoise(p, 60, 20 + k) * 0.0018
            w = smooth(0.0018, 0.0003, np.abs(p[:, 2] - z)) * smooth(0.05, 0.025, np.abs(xx)) * front * age
            c = mix(c, shade, w * 0.6)
            h -= w * 0.0007
        for sx in (1, -1):
            a = np.array((sx * 0.02, mouth[1] - 0.006, nose[2] - 0.001))
            b = np.array((sx * 0.033, mouth[1] + 0.006, mouth[2] - 0.006))
            d1, t = seg_dist(p, a, b)
            w = smooth(0.0032, 0.0006, d1) * (0.4 + 0.6 * np.sin(t * math.pi)) * age * front
            c = mix(c, shade, w * 0.75)
            h -= w * 0.0009
        g = smooth(0.0018, 0.0004, np.abs(np.abs(p[:, 0]) - 0.007 - (p[:, 2] - el[2]) * 0.1)) * \
            smooth(0.008, 0.016, p[:, 2] - el[2]) * smooth(0.035, 0.022, p[:, 2] - el[2]) * front * age
        c = mix(c, shade, g * 0.6)
        h -= g * 0.0006
    # labios, sombra bajo nariz y labio inferior
    lips = smooth(0.25, 0.55, x.lip) * front
    lc = col(s.get("lips", "8a4a44")) * (1 + vnoise(p, 500)[:, None] * 0.05)
    lc = mix(lc * 0.78, lc * 1.12, smooth(0.001, -0.004, p[:, 2] - mouth[2]))
    c = mix(c, lc, lips * 0.6)
    line = smooth(0.0022, 0.0005, np.abs(p[:, 2] - mouth[2] - 3.5 * p[:, 0] ** 2 * f.get("smile", 0.0))) * \
        smooth(0.028, 0.019, np.abs(p[:, 0])) * front * (p[:, 1] < mouth[1] + 0.025)
    c = mix(c, col("3a1c1a"), line * 0.85)
    c = mix(c, shade, blob(mouth + (0, 0, -0.017), (0.016, 0.03, 0.006)) * 0.45)
    c = mix(c, shade, blob(nose + (0, 0, -0.011), (0.012, 0.025, 0.004)) * 0.55)
    c = mix(c, light, blob(nose + (0, -0.012, 0.016), (0.005, 0.03, 0.018)) * 0.5)
    if "stubble" in s:
        m = smooth(mouth[2] + 0.02, mouth[2] + 0.004, p[:, 2]) * smooth(f["chin"] - 0.04, f["chin"] - 0.01, p[:, 2]) * \
            smooth(el[1] + 0.11, el[1] + 0.07, p[:, 1]) * (1 - lips)
        dots = smooth(0.0, 0.5, vnoise(p, 900, 6))
        c = mix(c, col(s["stubble"]), m * (0.3 + 0.35 * dots) * s.get("stubble_amt", 1.0))
    if s.get("freckles"):
        m = smooth(0.45, 0.65, vnoise(p, 420, 9)) * blob(nose + (0, 0, 0.006), (0.045, 0.05, 0.018))
        c = mix(c, base * (0.7, 0.5, 0.4), m * 0.7)
    if s.get("dirt"):
        c = mix(c, col("3f352b"), smooth(0.15, 0.7, vnoise(p, 22, 11) + vnoise(p, 70, 12) * 0.4) * s["dirt"])
    rough = 0.68 - lips * 0.08 - blob(nose, (0.02, 0.04, 0.02)) * 0.1
    return c, rough, np.zeros(len(c)), h


KINDS = dict(cloth=cloth, leather=leather, metal=metal, wood=wood, hair=hair, eye=eye, gem=gem, skin=skin)


def paint(parts_px, height):
    """Aplica material + diseño de valor. Devuelve listas albedo, rough, metal, h(p+dT), ..."""
    s, x = parts_px
    c, rough, met, h = KINDS[s["kind"]](s, x)
    if s["kind"] != "eye":
        grad = 0.8 + 0.27 * smooth(0.0, height, x.p[:, 2])
        ao = np.clip(x.ao, 0, 1)
        k = {"skin": 0.42, "hair": 0.3}.get(s["kind"], 0.6)
        c = mix(c, c * col("6a5f70") * 0.9, np.clip((1 - ao) * 1.5, 0, 1) * k)
        c = c * grad[:, None]
        top = np.clip(x.n[:, 2], 0, 1)
        under = np.clip(-x.n[:, 2], 0, 1)
        c = c * (1 + top[:, None] * np.array((0.10, 0.08, 0.04))) * (1 - under[:, None] * np.array((0.16, 0.14, 0.08)))
        c = mix(c, np.minimum(c * 1.45 + 0.035, 1), smooth(0.25, 0.85, x.curv) * (0.14 if s["kind"] == "skin" else 0.34))
        if s.get("mud"):
            m = smooth(0.42, 0.06, x.p[:, 2] + vnoise(x.p, 26, 30) * 0.07 + vnoise(x.p, 90, 31) * 0.02)
            c = mix(c, col("3f352b"), m * s["mud"])
            rough = rough + m * 0.15
    return np.clip(c, 0, 1), np.clip(rough, 0.05, 1), np.clip(met, 0, 1), h


def bake(low, high_meshes, size, height, out_size):
    """low: dict con arrays por triángulo (pos, nrm, tan, sign, uv, luv, part) ya empaquetados."""
    tid, bar = rasterize(low["uv"], size)
    mask = tid >= 0
    alb = np.zeros((size, size, 3), np.float32)
    nor = np.zeros((size, size, 3), np.float32)
    orm = np.zeros((size, size, 3), np.float32)
    emi = np.zeros((size, size, 3), np.float32)
    tin = np.zeros((size, size, 3), np.float32)  # máscara de teñido: R tela, G ribete/gema, B metal/cuero
    ys, xs = np.nonzero(mask)
    t = tid[ys, xs]
    b = bar[ys, xs].astype(float)
    part = low["part"][t]
    interp = lambda a: np.einsum("ij,ij...->i...", b, a[t])
    P = interp(low["pos"])
    N = interp(low["nrm"])
    N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12
    T = interp(low["tan"])
    T -= N * (T * N).sum(1, keepdims=True)
    T /= np.linalg.norm(T, axis=1, keepdims=True) + 1e-12
    B = np.cross(N, T) * low["sign"][t][:, None]
    LUV = interp(low["luv"])
    for pi, hm in enumerate(high_meshes):
        sel = np.nonzero(part == pi)[0]
        if not len(sel):
            continue
        bvh = BVHTree.FromPolygons(hm.V.tolist(), hm.F.tolist())
        HN = hm.normals()
        n = len(sel)
        hit_f = np.zeros(n, int)
        hit_p = np.zeros((n, 3))
        p_l, n_l = P[sel], N[sel]
        for i, (p, d) in enumerate(zip((p_l + n_l * 0.012).tolist(), (-n_l).tolist())):
            loc, _, fi, dist = bvh.ray_cast(Vector(p), Vector(d), 0.028)
            if fi is None:
                loc, _, fi, dist = bvh.find_nearest(Vector(p_l[i]))
            hit_f[i], hit_p[i] = fi, loc
        tri = hm.F[hit_f]
        a, bb, cc = hm.V[tri[:, 0]], hm.V[tri[:, 1]], hm.V[tri[:, 2]]
        v0, v1, v2 = bb - a, cc - a, hit_p - a
        d00, d01, d11 = (v0 * v0).sum(1), (v0 * v1).sum(1), (v1 * v1).sum(1)
        d20, d21 = (v2 * v0).sum(1), (v2 * v1).sum(1)
        den = d00 * d11 - d01 * d01 + 1e-20
        w1, w2 = (d11 * d20 - d01 * d21) / den, (d00 * d21 - d01 * d20) / den
        w = np.clip(np.stack([1 - w1 - w2, w1, w2], 1), 0, 1)
        w /= w.sum(1, keepdims=True)
        at = lambda arr: np.einsum("ij,ij...->i...", w, arr[tri])
        nh = at(HN)
        nh /= np.linalg.norm(nh, axis=1, keepdims=True) + 1e-12
        nh = np.where(((nh * n_l).sum(1) > 0.35)[:, None], nh, n_l)
        A = {k: at(v) for k, v in hm.A.items()}
        t_, b_ = T[sel], B[sel]

        def px(p):
            return Px(p=p, n=nh, luv=LUV[sel].copy(), ao=A["ao"], curv=A["curv"], edge=A.get("edge", np.full(n, 9.0)),
                      lip=A.get("lip", np.zeros(n)), lid=A.get("lid", np.zeros(n)))
        s = hm.style
        c, rough, met, h = paint((s, px(p_l)), height)
        eps = 0.0007
        xT, xB = px(p_l + t_ * eps), px(p_l + b_ * eps)
        rot = low["rot"][t[sel]][:, None]
        xT.luv = xT.luv + np.where(rot, (0, -eps), (eps, 0))
        xB.luv = xB.luv + np.where(rot, (eps, 0), (0, eps))
        hT = KINDS[s["kind"]](s, xT)[3]
        hB = KINDS[s["kind"]](s, xB)[3]
        strength = 0.85
        ts = np.stack([(nh * t_).sum(1), (nh * b_).sum(1), np.maximum((nh * n_l).sum(1), 0.3)], 1)
        ts[:, 0] -= np.clip((hT - h) / eps, -1.2, 1.2) * strength * ts[:, 2]
        ts[:, 1] -= np.clip((hB - h) / eps, -1.2, 1.2) * strength * ts[:, 2]
        ts /= np.linalg.norm(ts, axis=1, keepdims=True)
        yy, xx = ys[sel], xs[sel]
        alb[yy, xx] = c
        nor[yy, xx] = ts * 0.5 + 0.5
        orm[yy, xx] = np.stack([0.25 + 0.75 * np.clip(A["ao"], 0, 1), rough, met], 1)
        if s.get("emis"):
            emi[yy, xx] = c * s["emis"]
        if s.get("tinte"):
            e = A.get("edge", np.full(n, 9.0))
            tw = s.get("trim_w", 0.02)
            m = smooth(tw + 0.0015, tw - 0.0015, e) if "trim" in s else np.zeros(n)
            mk = np.zeros((n, 3))
            mk[:, dict(tela=0, ribete=1, metal=2)[s["tinte"]]] = 1 - m
            mk[:, 1] += m
            tin[yy, xx] = mk
    out = {}
    for name, img in (("albedo", alb), ("normal", nor), ("orm", orm), ("emis", emi), ("tinte", tin)):
        if name in ("emis", "tinte") and not img.any():
            continue
        d, _ = dilate(img, mask, 12)
        out[name] = cv2.resize(d[::-1], (out_size[name], out_size[name]), interpolation=cv2.INTER_AREA)
    return out


def save(path, img):
    cv2.imwrite(path, (np.clip(img, 0, 1) * 255 + 0.5).astype(np.uint8)[..., ::-1], [cv2.IMWRITE_PNG_COMPRESSION, 7])
