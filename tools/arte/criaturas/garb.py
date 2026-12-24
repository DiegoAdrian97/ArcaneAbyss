"""Ropa procedural de criaturas: faldones, mangas y capas con pesos sobre el rig humanoide."""
import math

import numpy as np

import sdf


def lerp_ring(levels, z):
    """levels [(z, rx, ry, cy)] de arriba hacia abajo."""
    zs = [l[0] for l in levels][::-1]
    return [np.interp(z, zs, [l[i] for l in levels][::-1]) for i in (1, 2, 3)]


def skirt_w(p, J, upper="chest", follow=0.75):
    """Torso arriba; bajo la cadera sigue a las piernas según el lado."""
    z = p[2]
    hips, knee, spine = J["hips"][2], J["lowerleg.l"][2], J["spine"][2]
    if z >= spine:
        k = np.clip((z - spine) / max(J["chest"][2] - spine, 1e-3), 0, 1)
        return {upper: float(k), "spine": float(1 - k)} if k < 1 else {upper: 1.0}
    if z >= hips:
        k = (z - hips) / max(spine - hips, 1e-3)
        return {"spine": float(k), "hips": float(1 - k)}
    leg = follow * float(np.clip((hips - z) / (hips - knee), 0, 1))
    side = float(sdf.smooth(-0.14, 0.14, p[0]))
    low = float(np.clip((knee - z) / knee, 0, 0.7))
    w = {"hips": 1 - leg}
    for s, k in (("l", side), ("r", 1 - side)):
        w[f"upperleg.{s}"] = leg * k * (1 - low)
        w[f"lowerleg.{s}"] = leg * k * low
    top = sorted(w.items(), key=lambda kv: -kv[1])[:4]
    tot = sum(v for _, v in top)
    return {b: v / tot for b, v in top if v > 0.005}


def robe(name, J, levels, mat, folds=0.035, nfold=11, nu=64, nv=22, open_front=0.0, arc=None, ragged=0.22,
         seed=0, upper="chest", holes=0.0, veil=False, follow=0.75):
    """Tubo de tela alrededor del cuerpo. θ=0 frente (-Y). open_front: semiángulo abierto."""
    z0, z1 = levels[0][0], levels[-1][0]
    a0, a1 = arc if arc else (open_front, math.tau - open_front)

    def fn(u, v):
        z = z0 + (z1 - z0) * v
        rx, ry, cy = lerp_ring(levels, z)
        th = a0 + (a1 - a0) * u
        f = folds * min(1, v * 1.6) * (math.sin(th * nfold + seed) + 0.5 * math.sin(th * (nfold * 2 + 1) + 2.3))
        return (math.sin(th) * (rx + f), cy - math.cos(th) * (ry + f), z)

    closed = not arc and open_front == 0.0
    return sdf.cloth(name, fn, nu, nv, lambda p, u, v: skirt_w(p, J, upper, follow), mat, ragged=ragged,
                     seed=seed, closed=closed, holes=holes, veil=veil)


def sleeve(name, J, s, mat, r0=0.085, r1=0.17, drop=0.34, ragged=0.3, seed=0, nu=28, nv=16, veil=False):
    """Manga a lo largo del brazo en T (v: hombro->muñeca); cuelga hacia -Z en la boca."""
    x = 1 if s == "l" else -1
    a, e, h = J[f"upperarm.{s}"], J[f"lowerarm.{s}"], J[f"hand.{s}"]
    total = abs(h[0] - a[0])
    rng = np.random.default_rng(seed)
    cut = rng.random(nu + 1) ** 2 * ragged
    cut[-1] = cut[0]
    V, W, edge = [], [], []
    for j in range(nv + 1):
        for i in range(nu + 1):
            v = j / nv
            th = math.tau * i / nu
            low = max(0.0, -math.sin(th))  # parte inferior de la manga
            reach = 1.0 - cut[i] * 0.5 * v ** 2
            d = a[0] * x + total * v * reach - 0.02
            r = r0 + (r1 - r0) * v ** 2 + 0.008 * math.sin(th * 7 + v * 9)
            hang = drop * low ** 3 * sdf.smooth(0.3, 1.0, v) * (1 - cut[i])
            V.append((x * d, math.cos(th) * r * 0.9, a[2] + math.sin(th) * r - hang))
            k = float(sdf.smooth(e[0] * x - 0.08, e[0] * x + 0.08, d))
            W.append({f"upperarm.{s}": 1 - k, f"lowerarm.{s}": k} if 0 < k < 1 else
                     {f"lowerarm.{s}" if k >= 1 else f"upperarm.{s}": 1.0})
            edge.append((1 - v) * total)
    n = nu + 1
    F = [(j * n + i, (j + 1) * n + i, (j + 1) * n + i + 1, j * n + i + 1) for j in range(nv) for i in range(nu)]
    return sdf.Sheet(name, V, F, W, mat, veil=veil, edge=edge)


def skeletal_hand(b, J, s, r=0.014, spread=0.032, length=0.13, claw=0.05, mat=None, tip=None):
    """Dedos de la mano en T (palma hacia abajo, apuntan hacia ±X)."""
    x = 1 if s == "l" else -1
    h = J[f"hand.{s}"]
    bone = f"hand.{s}"
    tips = []
    for i, k in enumerate((-1.5, -0.5, 0.5, 1.5)):
        y = h[1] + k * spread
        L = length * (1 - 0.1 * abs(k))
        a = (h[0] + x * 0.05, y * 0.7, h[2])
        m = (h[0] + x * (0.05 + L * 0.55), y * 1.15, h[2] - 0.012)
        e = (h[0] + x * (0.05 + L), y * 1.25, h[2] - 0.055)
        b.limb([(h[0], h[1], h[2]), a, m, e], [r * 1.4, r * 1.2, r, r * 0.8], [bone], k=r * 0.6, mat=mat)
        end = (e[0] + x * claw * 0.5, e[1], e[2] - claw)
        b.cap(e, end, r * 0.8, 0.002, bone=bone, mat=tip or mat, k=0.003)
        tips.append(np.array(end))
    th = (h[0] + x * 0.03, h[1] - 0.035, h[2] - 0.01)
    b.limb([h, th, (h[0] + x * 0.09, h[1] - 0.07, h[2] - 0.04), (h[0] + x * 0.12, h[1] - 0.075, h[2] - 0.09)],
           [r * 1.4, r * 1.3, r, 0.003], [bone], k=r * 0.6, mat=mat)
    return tips


def strand(name, pts, r0, r1, weights, mat, seg=4, n=12):
    """Mechón / raíz / cinta: Catmull-Rom por pts, radio r0->r1, pesos = weights(p)."""
    P = [np.array(p, float) for p in pts]
    P = [2 * P[0] - P[1], *P, 2 * P[-1] - P[-2]]
    path = []
    for k in range(n + 1):
        x = k / n * (len(P) - 3)
        i = min(int(x), len(P) - 4)
        t = x - i
        a, b, c, d = P[i:i + 4]
        path.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    s = sdf.tube(name, path, list(np.linspace(r0, r1, n + 1)), "root", mat, seg=seg)
    s.W = [weights(p) for p in s.V]
    return s
