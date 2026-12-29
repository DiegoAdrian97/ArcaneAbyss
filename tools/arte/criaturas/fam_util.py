"""Piezas compartidas por hechicero, invocador, viuda y adepto: mano con dedos, manga a lo largo de un brazo y aros."""
import math

import numpy as np

import sdf


def hand(c, name, bone, wrist, down=(0, -0.3, -1), side=(1, 0, 0), mat="skin", tris=360, size=1.0, claw=0.0):
    """Palma y cinco dedos a partir de la muñeca; `down` = hacia dónde apuntan, `side` = de meñique a índice."""
    w = np.array(wrist, float)
    d = np.array(down, float) / np.linalg.norm(down)
    s = np.array(side, float)
    s = s - d * (s @ d)
    s /= np.linalg.norm(s)
    p = c.body(name, 0.0042, tris, mat, bone=bone, rigid=bone, k=0.006, noise=((0.0012, 60, 3),))
    p.cap(w, w + d * 0.05 * size, 0.022 * size, 0.026 * size)
    for i, k in enumerate((-1.5, -0.5, 0.5, 1.5)):
        a = w + d * 0.052 * size + s * k * 0.014 * size
        m = a + d * 0.042 * size + s * k * 0.006 * size
        e = m + d * (0.034 - abs(k) * 0.004) * size + np.cross(d, s) * 0.016 * size
        p.limb([a, m, e], [0.0105 * size, 0.0085 * size, 0.0055 * size])
        if claw:
            p.cap(e, e + d * claw + np.cross(d, s) * claw * 0.4, 0.0055 * size, 0.0012)
    a = w + d * 0.022 * size + s * 0.028 * size
    p.limb([a, a + (s * 0.028 + d * 0.022) * size, a + (s * 0.038 + d * 0.052) * size], [0.012 * size, 0.009 * size, 0.0045 * size])
    return p


def sleeve(c, name, pts, radii, bones, mat, seg=14, n=7, ragged=0.0, seed=0, veil=False):
    """Manga: tubo de tela por el brazo (hombro, codo, muñeca), abierto en las puntas, con el borde comido."""
    rng = np.random.default_rng(seed)
    P = [np.array(p, float) for p in pts]
    V, W, edge = [], [], []
    path, rad, bon = [], [], []
    for k in range(len(P) - 1):
        for i in range(n):
            u = i / n
            path.append(P[k] + (P[k + 1] - P[k]) * u)
            rad.append(radii[k] + (radii[k + 1] - radii[k]) * u)
            w = {bones[k]: 1.0}
            if k + 1 < len(bones) and u > 0.7:
                w = {bones[k]: 1 - (u - 0.7) / 0.6, bones[k + 1]: (u - 0.7) / 0.6}
            elif k > 0 and u < 0.3:
                w = {bones[k]: 0.5 + u / 0.6, bones[k - 1]: 0.5 - u / 0.6}
            bon.append(w)
    path.append(P[-1])
    rad.append(radii[-1])
    bon.append({bones[-1]: 1.0})
    cut = rng.random(seg) * ragged
    total = len(path) - 1
    ref = None
    for i, p in enumerate(path):
        d = path[min(i + 1, total)] - path[max(i - 1, 0)]
        d /= np.linalg.norm(d)
        if ref is None:
            ref = np.cross(d, (0.3, 0.9, 0.2))
        ref = ref - d * (ref @ d)
        ref /= np.linalg.norm(ref)
        o = np.cross(d, ref)
        for j in range(seg):
            a = math.tau * j / seg
            r = rad[i] * (1 + 0.09 * math.sin(a * 3 + i * 1.7 + seed))
            back = cut[j] if i == total else 0.0
            V.append(p + (ref * math.cos(a) + o * math.sin(a)) * r - d * back)
            W.append(dict(bon[i]))
            edge.append((total - i) / total * np.linalg.norm(P[-1] - P[0]))
    F = [(i * seg + j, i * seg + (j + 1) % seg, (i + 1) * seg + (j + 1) % seg, (i + 1) * seg + j)
         for i in range(total) for j in range(seg)]
    c.sheet(sdf.Sheet(name, V, F, W, mat, veil=veil, edge=edge))


def ring(centre, rx, ry, n=36, z_wave=0.0, waves=2):
    """Puntos de un aro horizontal."""
    x, y, z = centre
    return [(x + rx * math.sin(a), y - ry * math.cos(a), z + z_wave * math.sin(a * waves)) for a in np.linspace(0, math.tau, n)[:-1]]


def hang(c, name, top, length, bone, mat, r=0.007, drop=None, drop_mat=None, sway=0.01, seed=0):
    """Cuerda (o raíz, o baba) que cuelga de un punto; con `drop` termina en una gota o un hueso."""
    rng = np.random.default_rng(seed)
    a = np.array(top, float)
    pts = [a + np.array((rng.uniform(-sway, sway), rng.uniform(-sway, sway), 0)) * (i > 0) - (0, 0, length * i / 4) for i in range(5)]
    c.sheet(sdf.tube(name, pts, list(np.linspace(r, r * 0.55, 5)), bone, mat, seg=4))
    if drop:
        e = pts[-1]
        c.sheet(sdf.shard(name + "g", e + (0, 0, drop * 0.5), e - (0, 0, drop), drop * 0.45, bone, drop_mat or mat, seg=5, seed=seed))
    return pts[-1]
