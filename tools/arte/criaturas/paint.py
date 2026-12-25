"""Pintor en espacio UV a partir de los SDF: color con diseño de valor, normal desde la SDF de alta, ORM y emisivo.

Material: dict(c=hex, c2=hex de manchas, rough, metal, kind, bump, crack=(escala, ancho), glow=(hex, fuerza), ...)."""
import math

import numpy as np

from sdf import smooth, vnoise, worley


def col(h):
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def mix(a, b, m):
    return a + (b - a) * np.clip(m, 0, 1)[:, None]


def rasterize(uv, size):
    """uv (M,3,2) -> (tri por texel, baricéntricas)."""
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
        eps = 0.7 * max(np.linalg.norm(b - a), np.linalg.norm(c - a), np.linalg.norm(c - b)) / abs(det)
        inside = (w0 >= -eps) & (w1 >= -eps) & (w2 >= -eps)
        core = (w0 >= 0) & (w1 >= 0) & (w2 >= 0)
        view = tid[y0:y1 + 1, x0:x1 + 1]
        sel = inside & (core | (view < 0))
        view[sel] = i
        bar[y0:y1 + 1, x0:x1 + 1][sel] = np.stack([w0, w1, w2], -1)[sel]
    return tid, bar


def dilate(img, mask, it=10):
    img, mask = img.copy(), mask.copy()
    for _ in range(it):
        for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)):
            m2 = np.roll(mask, s, ax) & ~mask
            img[m2] = np.roll(img, s, ax)[m2]
            mask |= m2
    return img, mask


def height_of(m, p):
    """Relieve procedural (metros) para el normal map."""
    kind = m.get("kind", "plain")
    b = m.get("bump", 1.0)
    h = vnoise(p, 38, 2) * 0.0022 + vnoise(p, 110, 3) * 0.0008
    if kind == "stone":
        h = vnoise(p, 16, 4) * 0.008 + vnoise(p, 52, 5) * 0.003 - smooth(0.09, 0.0, worley(p, 3.2, 9)) * 0.008
    elif kind == "bone":
        h = vnoise(p * (1, 1, 0.25), 90, 6) * 0.0012 - smooth(0.05, 0.0, worley(p, 14, 2)) * 0.0015
    elif kind == "cloth":
        h = (np.sin(p[:, 2] * 520) * np.sin((p[:, 0] + p[:, 1]) * 520)) * 0.0004 + vnoise(p, 30, 7) * 0.002
    elif kind == "hide":
        h = -smooth(0.12, 0.0, worley(p, 22, 3)) * 0.0035 + vnoise(p, 45, 8) * 0.0025
    elif kind == "fur":  # pelo corto: hebras a lo largo del cuerpo
        h = vnoise(p * (1, 0.22, 0.6), 150, 33) * 0.0011 + vnoise(p, 30, 34) * 0.0012
    elif kind == "metal":
        h = vnoise(p, 34, 9) * 0.0015 - smooth(0.04, 0.0, np.abs(vnoise(p * (1, 1, 7), 14, 10))) * 0.0007
    return h * b


def surface(m, p, n, ao, curv, edge, floor_h, height):
    """-> albedo, rough, metal, emis (RGB relativo)."""
    kind = m.get("kind", "plain")
    base = col(m["c"])
    N = len(p)
    c = np.tile(base, (N, 1))
    c = c * (1 + (vnoise(p, 6.5, 1) * 0.16 + vnoise(p, 19, 2) * 0.11 + vnoise(p, 63, 3) * 0.06)[:, None])
    if "c2" in m:
        c = mix(c, col(m["c2"]), smooth(-0.05, 0.45, vnoise(p, m.get("c2s", 4.0), 4) + vnoise(p, 15, 5) * 0.4))
    rough = np.full(N, m.get("rough", 0.85))
    metal = np.full(N, m.get("metal", 0.0))
    emis = np.zeros((N, 3))
    cr = np.zeros(N)
    if kind == "stone":
        cr = smooth(0.075, 0.01, worley(p, 3.2, 9)) * smooth(-0.25, 0.2, vnoise(p, 2.6, 11))
        c = mix(c, base * 0.35, cr)
        c = mix(c, base * 1.3, smooth(0.14, 0.08, worley(p, 3.2, 9)) * (1 - cr) * 0.5)
    if kind == "bone":
        c = mix(c, col("5a4632"), smooth(0.85, 0.35, ao) * 0.8 + smooth(0.25, 0.7, vnoise(p, 24, 12)) * 0.35)
        cr = smooth(0.04, 0.0, worley(p, 14, 2)) * 0.7
        c = mix(c, col("3a2c20"), cr)
    if kind == "hide":
        cr = smooth(0.11, 0.02, worley(p, 22, 3))
        c = mix(c, base * 0.45, cr * 0.8)
    if kind == "metal":
        rust = smooth(0.1, 0.55, vnoise(p, 9, 13) + vnoise(p, 31, 14) * 0.5 + (0.8 - ao))
        c = mix(c, col(m.get("rust", "3f2a1e")), rust * m.get("rusty", 0.6))
        rough = rough + rust * 0.3
        metal = metal * (1 - rust * 0.6)
    if kind == "fur":
        c *= (1 + vnoise(p * (1, 0.2, 0.55), 120, 35) * 0.2 + vnoise(p * (1, 0.3, 1), 45, 36) * 0.09)[:, None]
    if "low" in m:  # se funde a otro color hacia abajo (cabos negros)
        hexc, z0, z1 = m["low"]
        c = mix(c, col(hexc), smooth(z1, z0, p[:, 2] + vnoise(p, 22, 37) * 0.06))
    if "patch" in m:  # mancha(s) elipsoidal(es): [(centro, radios, hex)]
        for centre, radii, hexc in m["patch"]:
            d = np.linalg.norm((p - centre) / radii, axis=1) + vnoise(p, 38, 38) * 0.28
            c = mix(c, col(hexc), smooth(1.15, 0.8, d))
    if "rosette" in m:  # rosetas: anillos cortados alrededor de puntos
        hexc, scale = m["rosette"]
        q = p * scale + np.stack([vnoise(p, 9, 39), vnoise(p, 9, 45), vnoise(p, 9, 46)], 1) * 0.18
        cell = np.floor(q)
        d = np.linalg.norm(q - cell - 0.5, axis=1)
        ring = smooth(0.13, 0.04, np.abs(d - 0.33)) * smooth(-0.45, -0.05, vnoise(p, scale * 3.1, 47))
        c = mix(c, col(hexc), ring * 0.9)
    if "feather" in m:  # edge = 0 en el raquis, 1 en el borde de la pluma
        c = c * (1 - smooth(0.55, 1.0, edge) * m["feather"])[:, None]
        c = c * (1 + np.sin((p[:, 1] + p[:, 0] * 0.6 + p[:, 2] * 0.4) * 240 + edge * 9) * 0.07)[:, None]
        c = mix(c, c * 0.45, smooth(0.14, 0.04, edge))
    if kind == "cloth":
        c *= (1 + np.sin(p[:, 2] * 520) * np.sin((p[:, 0] + p[:, 1]) * 520) * 0.07)[:, None]
    if "script" in m:  # manuscrito: renglones de letra apretada, con blancos entre palabras
        ink, rows = m["script"]
        q = p + np.stack([vnoise(p, 5, 40), vnoise(p, 5, 41), vnoise(p, 5, 42)], 1) * 0.015
        line = smooth(0.34, 0.20, np.abs((q[:, 2] * rows) % 1 - 0.45))
        k = line * smooth(-0.05, 0.12, vnoise(q * (1.0, 1.0, 0.35), rows * 4.5, 43)) * smooth(-0.55, -0.35, vnoise(q, rows * 0.9, 44))
        c = mix(c, col(ink), k * 0.85)
    # diseño de valor: cavidad oscura y fría, filo claro, gradiente hacia abajo, luz cenital cálida
    occ = np.clip((1 - ao) * 1.35, 0, 1)
    c = mix(c, c * col("5c5470") * 0.75, occ * m.get("cav", 0.85))
    edge_hi = smooth(0.12, 0.7, curv) * m.get("hi", 0.55)
    c = mix(c, np.minimum(c * 1.75 + 0.07, 1), edge_hi * (0.7 + 0.5 * vnoise(p, 28, 15)))
    c = mix(c, c * 0.55, smooth(0.05, 0.6, -curv))
    c = c * (0.74 + 0.34 * smooth(0.0, height, p[:, 2]))[:, None]
    top = np.clip(n[:, 2], 0, 1)
    c = c * (1 + top[:, None] * np.array((0.16, 0.13, 0.07))) * (1 - np.clip(-n[:, 2], 0, 1)[:, None] * 0.2)
    if m.get("moss"):
        k = smooth(0.15, 0.6, n[:, 2] + vnoise(p, 7, 16) * 0.55 + vnoise(p, 30, 17) * 0.3 - 0.25 + (0.85 - ao) * 0.5)
        k *= m["moss"] * smooth(-0.15, 0.2, vnoise(p, 2.2, 18))
        mc = col(m.get("moss_c", "4b5433")) * (1 + (vnoise(p, 70, 19) * 0.35)[:, None])
        c = mix(c, mc, k)
        rough = rough + k * 0.15
    if m.get("frost"):
        k = smooth(-0.1, 0.5, n[:, 2] + vnoise(p, 11, 20) * 0.6 + edge_hi)
        c = mix(c, col("b9d6e0"), k * m["frost"])
        rough = rough - k * 0.35
    if m.get("burn_hem"):
        b = m["burn_hem"]
        e = edge + vnoise(p, 26, 21) * 0.035 + vnoise(p, 90, 22) * 0.012
        c = mix(c, col("0e0b0a"), smooth(b * 2.4, b * 0.9, e))
        c = mix(c, col("6a625c"), smooth(b * 0.8, b * 0.3, e) * smooth(-0.3, 0.3, vnoise(p, 55, 23)))
        if "hem_glow" in m:
            g = smooth(b * 0.55, 0.0, e) * smooth(0.0, 0.45, vnoise(p, 18, 24))
            emis += col(m["hem_glow"]) * g[:, None]
            c = mix(c, col(m["hem_glow"]), g)
    if "trim" in m:
        t = smooth(0.05, 0.043, edge) * smooth(0.018, 0.024, edge)
        c = mix(c, col(m["trim"]) * (0.8 + 0.4 * (np.sin((p[:, 0] - p[:, 1]) * 210) * np.sin(p[:, 2] * 210) > 0))[:, None], t)
    if "crack_glow" in m:
        hexc, scale, width, cover = m["crack_glow"]
        warp = p + np.stack([vnoise(p, 7, 30), vnoise(p, 7, 31), vnoise(p, 7, 32)], 1) * 0.06
        w = worley(warp, scale, 25)
        gate = smooth(0.35 - cover, 0.6 - cover, vnoise(p, 2.4, 26) * 0.5 + 0.5)
        line = smooth(width, width * 0.25, w) * gate
        halo = smooth(width * 4, width, w) * gate
        c = mix(c, col("0c0908"), halo * 0.8)
        c = mix(c, col(hexc), line)
        emis += col(hexc) * line[:, None] + col(hexc) * (halo * (1 - line) * 0.18)[:, None]
    if "glow" in m:
        hexc, k = m["glow"]
        g = np.clip(0.75 + vnoise(p, 14, 27) * 0.45 + vnoise(p, 45, 28) * 0.25, 0.15, 1.2) * k
        c = np.tile(col(hexc), (N, 1)) * np.clip(g, 0.4, 1)[:, None]
        emis = col(hexc) * g[:, None]
        rough[:] = 0.6
    return np.clip(c, 0, 1), np.clip(rough, 0.08, 1), np.clip(metal, 0, 1), np.clip(emis, 0, 1)
