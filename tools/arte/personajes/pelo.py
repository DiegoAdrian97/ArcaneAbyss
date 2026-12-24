"""Pelo y barbas esculpidos: casquete + mechones macizos (sin tarjetas)."""
import math

import numpy as np

import geo
from geo import smooth, vnoise
from mh import BI


def _hairline(ctx, V, front=0.072, temple=0.035, nape=-0.075):
    c, r = ctx.skull
    ez = ctx.eyes[2]
    th = np.arctan2(V[:, 0], -(V[:, 1] - c[1]))
    a = np.abs(th)
    z = ez + front + (temple - front) * smooth(0.5, 1.2, a)
    z = z + (-0.012 - temple) * smooth(1.25, 1.55, a) + 0.03 * np.exp(-((a - 1.6) / 0.22) ** 2)
    return z + (nape + 0.012) * smooth(1.8, 2.5, a)


def cap(ctx, style, off=0.012, rough=0.0025, budget=1100, **line):
    def field(V):
        return np.maximum(_hairline(ctx, V, **line) - V[:, 2], np.abs(V[:, 0]) - 0.16)

    def folds(V):
        c = ctx.skull[0]
        th = np.arctan2(V[:, 0], -(V[:, 1] - c[1]))
        return rough * np.sin(th * 22 + vnoise(V, 18) * 3) + vnoise(V, 30, 2) * rough * 0.4
    return ctx.shell("haircap", style, field, off=off, folds=folds, sub=1, relax=4, hem=0, budget=budget, imp=1.1)


def lock(ctx, style, start, direction, length, radius, lift=0.012, gravity=0.6, wave=0.0, seg=7, w=None, squash=0.5,
         name="lock", sharp=True, n=5):
    """Mechón: avanza desde start siguiendo la superficie de la cabeza/cuerpo y cayendo por gravedad."""
    p = np.asarray(start, float)
    d = np.asarray(direction, float)
    d /= np.linalg.norm(d)
    path, ups = [], []
    step = length / (seg - 1)
    ph = ctx.rng.uniform(0, 6)
    for i in range(seg):
        t = i / (seg - 1)
        surf = ctx.surface(p, 0)
        nrm = np.array(ctx.bvh.find_nearest(p.tolist())[1])
        h = float((p - surf) @ nrm)
        minh = radius * 0.3 + lift * math.sin(math.pi * min(t * 1.3, 1))
        if h < minh:
            p = p + nrm * (minh - h)
        q = p + nrm * 0 if not wave else p + np.cross(d, nrm) * math.sin(t * 9 + ph) * wave * t
        path.append(q.copy())
        ups.append(nrm)
        d = d * (1 - gravity * step * 9) + np.array((0, 0, -1)) * gravity * step * 9
        d /= np.linalg.norm(d)
        p = p + d * step
    t = np.linspace(0, 1, seg)
    rad = radius * (0.55 + 0.45 * np.sin(math.pi * np.minimum(t * 1.5 + 0.1, 1))) * (1 - 0.85 * t ** 2 if sharp else 1 - 0.3 * t ** 3)
    return ctx.tube(name, style, path, rad, n=n, squash=squash, up=ups, w=w, budget=None, imp=0.7)


def head_weight(ctx):
    """Cabeza arriba, pecho al bajar (melenas y barbas largas)."""
    def w(V):
        W = np.zeros((len(V), ctx.body.W.shape[1]))
        h = smooth(ctx.neck_z - 0.14, ctx.neck_z + 0.02, V[:, 2])
        W[:, BI["head"]] = h
        W[:, BI["chest"]] = 1 - h
        return W
    return w


def scalp_point(ctx, th, up):
    """Punto del cuero cabelludo: th (0 frente), up 0=ecuador de ojos+4cm, 1=coronilla."""
    c, r = ctx.skull
    a = up * math.pi / 2
    d = np.array((math.sin(th) * math.cos(a), -math.cos(th) * math.cos(a), math.sin(a)))
    return ctx.ray(c + d * 0.4, -d, 0.008) if ctx.ray(c + d * 0.4, -d) is not None else c + d * r


def flow(ctx, style, n=40, length=0.25, radius=0.017, part=0.0, back=True, gravity=0.6, wave=0.006, up=(0.55, 0.95),
         th=(0.6, 2 * math.pi - 0.6), w=None, lift=0.012, jitter=0.2):
    """Melena: mechones desde la coronilla/raya hacia abajo y atrás."""
    w = w or head_weight(ctx)
    for i in range(n):
        a = th[0] + (th[1] - th[0]) * (i + ctx.rng.uniform(-0.3, 0.3)) / max(n - 1, 1)
        u = up[0] + (up[1] - up[0]) * ((i % 3) / 2)
        p = scalp_point(ctx, a, u)
        side = math.copysign(1, p[0] - part)
        d = np.array((side * 0.5 * abs(math.sin(a)) + side * 0.15, 0.6 if back else -0.2, -0.45))
        d[1] += -math.cos(a) * 0.5
        lock(ctx, style, p, d, length * ctx.rng.uniform(1 - jitter, 1 + jitter), radius * ctx.rng.uniform(0.8, 1.2),
             gravity=gravity, wave=wave, w=w, lift=lift)


def short(ctx, style, n=22, length=0.085, radius=0.026, sweep=(0.3, 0.7, -0.2), up=(0.35, 1.0)):
    for i in range(n):
        a = i * 2.39996
        u = up[0] + (up[1] - up[0]) * ((i + 0.5) / n)
        p = scalp_point(ctx, a, u)
        if p[2] < _hairline(ctx, p[None])[0] - 0.005:
            continue
        d = np.array(sweep) + (ctx.rng.uniform(-0.25, 0.25), ctx.rng.uniform(-0.2, 0.2), 0)
        lock(ctx, style, p, d, length * ctx.rng.uniform(0.85, 1.15), radius * 1.15, lift=0.001, gravity=0.55, seg=6,
             w="head", squash=0.35, n=6)


def bun(ctx, style, th=math.pi, up=0.45, size=0.055):
    p = scalp_point(ctx, th, up)
    d = p - ctx.skull[0]
    d /= np.linalg.norm(d)
    c = p + d * size * 0.5
    ctx.ellipsoid("bun", style, c, (size, size * 0.85, size * 0.82), "head", nu=28, nv=16, budget=260)
    u = np.cross(d, (1, 0, 0))
    v = np.cross(d, u)
    t = np.linspace(0, 4.6 * math.pi, 44)
    path = [c + (u * math.cos(a) + v * math.sin(a)) * size * (1.02 - a / 20) + d * size * (0.1 + a / 22) for a in t]
    ctx.tube("bun_coil", style, path, size * 0.2 * (1 - (t / t[-1]) ** 3 * 0.7), n=7, w="head", budget=420)


def braid(ctx, style, points, radius=0.026, tie=None, w=None, turns=9):
    """Trenza: tres cabos entrelazados a lo largo de una polilínea."""
    w = w or head_weight(ctx)
    P = np.asarray(points, float)
    s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
    u = np.linspace(0, s[-1], 48)
    path = np.stack([np.interp(u, s, P[:, k]) for k in range(3)], 1)
    t = u / s[-1]
    T = np.gradient(path, axis=0)
    T /= np.linalg.norm(T, axis=1, keepdims=True)
    A = np.cross(T, (0, 1, 0))
    A /= np.linalg.norm(A, axis=1, keepdims=True)
    B = np.cross(T, A)
    taper = 1 - 0.45 * t
    for k in range(3):
        ph = t * turns * 2 * math.pi + k * 2 * math.pi / 3
        strand = path + (A * np.sin(ph)[:, None] + B * (np.sin(2 * ph) * 0.45)[:, None]) * (radius * 0.75 * taper)[:, None]
        ctx.tube("braid", style, strand, radius * 0.62 * taper, n=7, w=w, budget=150, imp=0.6)
    end = path[-1]
    if tie:
        ctx.ellipsoid("tie", tie, end, (radius * 0.75,) * 3, w, nu=12, nv=8)
    lock(ctx, style, end, T[-1], 0.07, radius * 0.7, lift=0, gravity=0.5, w=w, seg=6)


def beard(ctx, style, length=0.12, radius=0.015, n=46, mustache=True, cheek=0.0, off=0.009, spread=1.0, braid_tip=None,
          budget=650):
    mz, my = ctx.mouth[2], ctx.mouth[1]
    c = ctx.skull[0]

    def field(V):
        x, y, z = np.abs(V[:, 0]), V[:, 1], V[:, 2]
        top = mz - 0.006 + smooth(0.02, 0.07, x) * (0.052 + cheek) - np.exp(-(x / 0.022) ** 2) * 0.012
        return np.maximum.reduce([z - top, ctx.chin - 0.035 - z, y - (c[1] + 0.01), x - 0.13,
                                  (ctx.body.A["lip"] - 0.25) * 0.05 if len(V) == len(ctx.body.V) else -y - 9])

    def folds(V):
        return 0.0035 * np.sin(np.arctan2(V[:, 0], -(V[:, 1] - c[1])) * 30 + vnoise(V, 20) * 3) + vnoise(V, 35, 4) * 0.002
    ctx.shell("beardbase", style, field, off=off, folds=folds, sub=1, relax=4, hem=0, budget=budget, imp=1.1)
    w = head_weight(ctx)
    for i in range(n):
        u = (i + 0.5) / n * 2 - 1
        u = math.copysign(abs(u) ** 1.0, u)
        row = i % 3
        a = u * 1.15 * spread
        start = ctx.ray((math.sin(a) * 0.3, c[1] - math.cos(a) * 0.3, ctx.chin + 0.008 + row * 0.014 + abs(u) ** 2 * 0.055),
                        (-math.sin(a), math.cos(a), 0), 0.012)
        if start is None:
            continue
        ln = length * (1 - 0.65 * abs(u) ** 1.5) * (1 - row * 0.12) * ctx.rng.uniform(0.85, 1.15)
        lock(ctx, style, start, (u * 0.25, -0.35, -1), ln, radius * ctx.rng.uniform(0.85, 1.25), lift=0.004,
             gravity=0.35, wave=0.004, w=w, seg=6, name="beardlock")
    if mustache:
        for sx in (1, -1):
            p0 = ctx.front(sx * 0.006, mz + 0.016, 0.01)
            pts = [p0, ctx.front(sx * 0.028, mz + 0.009, 0.014), ctx.front(sx * 0.046, mz - 0.012, 0.014)]
            pts.append(pts[-1] + (sx * 0.008, 0.0, -0.035 - length * 0.12))
            ctx.tube("mustache", style, pts, [0.009, 0.011, 0.008, 0.002], n=8, w="head", budget=None, imp=0.6,
                     up=(0, -1, 0), squash=0.7)
    if braid_tip:
        p = ctx.front(0, ctx.chin - 0.01, 0.02)
        braid(ctx, style, [p, p + (0, -0.025, -0.07), p + (0, -0.02, -0.15)], radius=0.022, tie=braid_tip, w=w, turns=4)
