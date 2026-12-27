"""Prendas, armaduras, pelo y barbas reutilizables sobre un geo.Ctx."""
import math

import numpy as np

import geo
from geo import smooth, vnoise
from mh import BI


def st(kind, color, **kw):
    return dict(kind=kind, color=color, **kw)


def head_w(ctx, V=None):
    return ctx.body.W[:, BI["head"]]


def arm_mask(ctx, V):
    """+ en los brazos (pose T): a la altura del hombro y afuera."""
    return np.where((V[:, 2] > ctx.sh_z - 0.22), np.abs(V[:, 0]) - (ctx.shoulder + 0.02), -1.0)


# ---------- base ----------
def body_skin(ctx, style, field, budget=900, hands=1100, head=3800):
    """Piel visible: cabeza+cuello y lo que `field` (<=0) deje de brazos; ojos."""
    b = ctx.body
    hz = ctx.neck_z - 0.07

    def part(name, f, bud, imp, sharp=80):
        m = geo.Mesh(name, b.V.copy(), b.F.copy(), b.UV.copy(), b.W.copy(), {k: v.copy() for k, v in b.A.items()},
                     style, imp=imp, budget=bud, sharp=sharp)
        m.clip(f(m.V))
        return ctx.add(m)

    part("head", lambda V: np.maximum(hz - V[:, 2], np.abs(V[:, 0]) - 0.2), head, 2.4)
    part("hands", lambda V: np.maximum(ctx.wrist - 0.02 - np.abs(V[:, 0]), ctx.sh_z - 0.4 - V[:, 2]), hands, 1.1)
    if field is not None:
        part("skin", field, budget, 0.9)


def eyes(ctx, iris, scale=1.0):
    for s in "lr":
        c, r = ctx.eye[s]
        r *= scale
        a = np.linspace(-1, 1, 11)
        x, z = np.meshgrid(a, a)
        d = np.sqrt(np.maximum(1 - 0.5 * z * z, 0)) * x, np.sqrt(np.maximum(1 - 0.5 * x * x, 0)) * z  # disco
        px, pz = d[0] * r * 0.97, d[1] * r * 0.97
        P = np.stack([c[0] + px, c[1] - np.sqrt(np.maximum(r * r - px ** 2 - pz ** 2, 0)), c[2] + pz], -1)
        V, F, UV = geo.grid(P, flip=False)
        ctx.add(geo.Mesh(f"eye_{s}", V, F, UV, ctx.rigid(len(V), "head"), {},
                         st("eye", iris, center=c.tolist(), radius=float(r)), imp=3.0, sharp=180))


def pants(ctx, style, bottom=None, off=0.007, baggy=0.006, budget=1100, waist=None):
    bottom = bottom if bottom is not None else ctx.ankle_z + 0.02
    top = waist if waist is not None else ctx.waist_z

    def field(V):
        return np.maximum.reduce([V[:, 2] - top, bottom - V[:, 2], np.abs(V[:, 0]) - 0.33])

    def folds(V):
        z = V[:, 2]
        knee = np.exp(-((z - ctx.knee_z) / 0.09) ** 2)
        low = smooth(ctx.knee_z - 0.05, bottom, z)
        return baggy * (0.4 + low + knee * 0.3) + np.sin(z * 190 + vnoise(V, 14) * 3) * 0.004 * (knee + low * 0.7) \
            + vnoise(V, 16, 3) * 0.003
    return ctx.shell("pants", style, field, off=off, folds=folds, budget=budget)


def shirt(ctx, style, sleeve=1.0, neck=0.0, vneck=0.0, bottom=None, off=0.009, budget=1500, cuff=True, baggy=0.0):
    """sleeve: 1 = hasta la muñeca, 0.55 = arremangada bajo el codo."""
    xend = ctx.shoulder + (ctx.wrist - ctx.shoulder) * sleeve
    bottom = bottom if bottom is not None else ctx.waist_z - 0.09
    nz = ctx.neck_z - 0.035 + neck

    def field(V):
        x, y, z = np.abs(V[:, 0]), V[:, 1], V[:, 2]
        front = smooth(0.02, -0.03, y)
        nl = nz - vneck * np.clip(1 - x / 0.075, 0, 1) * front + 0.02 * smooth(0, 0.06, y)
        neckf = np.where(x < 0.13, z - nl, -1)
        return np.maximum.reduce([neckf, bottom - z, x - xend])

    def folds(V):
        x, z = np.abs(V[:, 0]), V[:, 2]
        el = np.exp(-((x - ctx.elbow) / 0.08) ** 2)
        arm = smooth(ctx.shoulder, ctx.shoulder + 0.08, x)
        waist = np.exp(-((z - ctx.waist_z - 0.04) / 0.07) ** 2)
        return (np.sin(x * 210 + vnoise(V, 13) * 3.5) * 0.0042 * el * arm
                + np.sin(z * 160 + vnoise(V, 9) * 4) * 0.004 * waist * (1 - arm)
                + vnoise(V, 14, 5) * 0.0035 + baggy * arm * smooth(ctx.shoulder, xend, x))
    m = ctx.shell("shirt", style, field, off=off, folds=folds, budget=budget)
    if cuff and sleeve < 0.99:
        for s, sx in (("l", 1), ("r", -1)):
            _ring_x(ctx, f"cuff_{s}", style, sx * (xend - 0.012), 0.032, off + 0.008, 0.013, budget=110)
    return m


def arm_profile(ctx, x, n=24):
    """Contorno del brazo en el plano x (centro yz, radio por ángulo)."""
    V = ctx.body.V
    sel = V[(np.abs(V[:, 0] - x) < 0.025) & (V[:, 2] > ctx.sh_z - 0.25)]
    c = np.array([(sel[:, 1].max() + sel[:, 1].min()) / 2, (sel[:, 2].max() + sel[:, 2].min()) / 2])
    a = np.arange(n) * 2 * math.pi / n
    d = np.stack([np.cos(a), np.sin(a)], 1)
    h = (d @ (sel[:, 1:] - c).T).max(1)
    cm = d @ d.T
    r = np.where(cm > 0.3, h[None, :] / np.where(cm > 0.3, cm, 1), np.inf).min(1)
    return c, r, a


def arm_tube(ctx, name, style, x0, x1, off, nx=10, flare=0.0, budget=220, w=None, thick=0.006, shape=None, imp=1.0):
    """Tubo sobre el brazo entre x0 y x1 (con signo): brazales, puños, mangas anchas."""
    P = []
    for k in range(nx):
        t = k / (nx - 1)
        x = x0 + (x1 - x0) * t
        c, r, a = arm_profile(ctx, x)
        rad = r + off + flare * t * t + (shape(t, a) if shape else 0)
        P.append(np.stack([np.full(len(a), x), c[0] + np.cos(a) * rad, c[1] + np.sin(a) * rad], 1))
    V, F, UV = geo.grid(np.array(P), closed_u=True, flip=x1 < x0)
    m = geo.Mesh(name, V, F, UV, ctx.weigh(V, w), {}, style, budget=budget, imp=imp)
    m.edge_distance()
    if thick:
        m.hem(thick * 1.5, 0.002)
    return ctx.add(m)


def _ring_x(ctx, name, style, x, width, off, thick, budget=120):
    s = math.copysign(1, x)
    return arm_tube(ctx, name, style, x - s * width / 2, x + s * width / 2, off, nx=4,
                    shape=lambda t, a: thick * math.sin(math.pi * min(max(t, 0.12), 0.88)) - thick * 0.5,
                    budget=budget, thick=0.012)


def bracers(ctx, style, trim=None, a=0.28, b=0.95, off=0.01):
    for s, sx in (("l", 1), ("r", -1)):
        x0 = ctx.elbow + (ctx.wrist - ctx.elbow) * a
        x1 = ctx.elbow + (ctx.wrist - ctx.elbow) * b
        arm_tube(ctx, f"bracer_{s}", style, sx * x0, sx * x1, off, nx=8, budget=200)
        if trim:
            for k, t in enumerate((0.18, 0.78)):
                _ring_x(ctx, f"brstrap_{s}{k}", trim, sx * (x0 + (x1 - x0) * t), 0.022, off + 0.006, 0.006, budget=80)


def boots(ctx, style, top=None, sole=None, trim=None, budget=420, cuff=True, pointed=0.0, bulk=1.0):
    top = top if top is not None else ctx.knee_z - 0.11
    zs = ctx.ankle_z - 0.015

    def field(V):
        return np.maximum.reduce([V[:, 2] - top, zs - V[:, 2], np.abs(V[:, 0]) - 0.4])

    def folds(V):
        return np.sin(V[:, 2] * 170 + vnoise(V, 18) * 2) * 0.004 * np.exp(-((V[:, 2] - ctx.ankle_z - 0.06) / 0.05) ** 2)
    ctx.shell("boots", style, field, off=0.016 * bulk, folds=folds, budget=budget * 2, hem=0.01)
    sole = sole or st("leather", "251c16", rough=0.85)
    V = ctx.body.V
    for s, sx in (("l", 1), ("r", -1)):
        foot = V[(V[:, 2] < ctx.ankle_z) & (V[:, 0] * sx > 0) & (np.abs(V[:, 0]) < 0.35)]
        cx = float(ctx.J[f"foot.{s}"][0])
        toe_cx = float((foot[:, 0].max() + foot[:, 0].min()) / 2)
        yb, yf = float(foot[:, 1].max()) + 0.012, float(foot[:, 1].min()) - 0.012 - pointed
        half = float((foot[:, 0].max() - foot[:, 0].min()) / 2) * bulk + 0.007
        ya = float(ctx.J[f"foot.{s}"][1])
        u = np.array([0, .03, .1, .25, .45, .62, .78, .9, .97, 1.0])
        ys = yb + (yf - yb) * u
        wid = half * np.array([.04, .62, .86, .93, .92, 1.02, 1.04, .9, .62, .03])
        hgt = np.array([.03, .08, .105, .135, .115, .082, .068, .058, .042, .012])
        xs = cx + (toe_cx - cx) * smooth(0.2, 0.8, u)
        nu = 24
        th = np.arange(nu) * 2 * math.pi / nu
        sp = lambda v, p: np.sign(v) * np.abs(v) ** p
        P = np.array([np.stack([x + sp(np.cos(th), .8) * w, np.full(nu, y),
                                0.016 + np.maximum(sp(np.sin(th), .8), -0.02) * np.where(np.sin(th) > 0, h, 0.1)], 1)
                      for x, y, w, h in zip(xs, ys, wid, hgt)])
        for name, stl, Q, bud in (("shoe", style, P, 260),
                                  ("sole", sole, np.stack([xs[:, None] + (P[..., 0] - xs[:, None]) * 1.08, P[..., 1],
                                                           np.clip((P[..., 2] - 0.016) * 3, -0.012, 0.012) + 0.014], -1), 120)):
            W, F, UV = geo.grid(Q, closed_u=True, flip=False)
            ctx.add(geo.Mesh(f"{name}_{s}", W, F, UV, _footw(ctx, W, s), {}, stl, budget=bud))
    if cuff:
        for s, sx in (("l", 1), ("r", -1)):
            leg_ring(ctx, f"bootcuff_{s}", trim or style, sx, top - 0.025, 0.055, 0.02, 0.014)


def _footw(ctx, V, s):
    W = np.zeros((len(V), ctx.body.W.shape[1]))
    t = smooth(float(ctx.J[f"toes.{s}"][1]) + 0.02, float(ctx.J[f"toes.{s}"][1]) - 0.03, V[:, 1])
    W[:, BI[f"toes.{s}"]] = t
    W[:, BI[f"foot.{s}"]] = 1 - t
    return W


def leg_ring(ctx, name, style, sx, z, height, off, thick, budget=130):
    V = ctx.body.V
    sel = V[(np.abs(V[:, 2] - z) < 0.04) & (V[:, 0] * sx > 0) & (np.abs(V[:, 0]) < 0.3)]
    c = (sel[:, :2].max(0) + sel[:, :2].min(0)) / 2
    r = (sel[:, :2].max(0) - sel[:, :2].min(0)) / 2 + off
    th = np.arange(32) * 2 * math.pi / 32
    prof = [(-off, height / 2), (0, height / 2), (thick * 0.4, height * 0.3), (thick * 0.4, -height * 0.3),
            (0, -height / 2), (-off, -height / 2)]
    P = np.array([np.stack([c[0] + np.sin(th) * (r[0] + d), c[1] - np.cos(th) * (r[1] + d), np.full(32, z + h)], 1)
                  for d, h in prof])
    W, F, UV = geo.grid(P, closed_u=True, flip=True)
    return ctx.add(geo.Mesh(name, W, F, UV, ctx.weights(W), {}, style, budget=budget))


def belt(ctx, style, z=None, height=0.065, off=0.024, buckle=None, tilt=0.0, name="belt"):
    z = z if z is not None else ctx.waist_z - 0.03
    ctx.band(name, style, z, height, off, 0.012, tilt=tilt, budget=350)
    if buckle:
        c, r = ctx.profile(z)
        y = c[1] - r[0] - off - 0.012
        for dx, dz, hx, hz in ((0, 0.033, 0.042, 0.007), (0, -0.033, 0.042, 0.007), (0.035, 0, 0.007, 0.033),
                               (-0.035, 0, 0.007, 0.033), (0.008, 0, 0.026, 0.005)):
            ctx.box("buckle", buckle, (dx, y, z - tilt + dz), (hx, 0.007, hz), "hips", budget=60)
    return z


def hip_point(ctx, ang, z, off):
    c, r = ctx.profile(z)
    k = int(round((ang % (2 * math.pi)) / (2 * math.pi) * len(r))) % len(r)
    return np.array((c[0] + math.sin(ang) * (r[k] + off), c[1] - math.cos(ang) * (r[k] + off), z))


def rotz(a):
    return np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])


def pouch(ctx, style, ang, z=None, size=(0.065, 0.035, 0.075), flap=None, off=0.05, name="pouch"):
    z = z if z is not None else ctx.waist_z - 0.11
    p = hip_point(ctx, ang, z, off)
    R = rotz(ang)
    w = {"hips": 1.0}
    ctx.box(name, style, p, size, w, rot=R, pow_=0.55, budget=140)
    ctx.box(name + "_flap", flap or style, p + R @ (0, -0.004, size[2] * 0.55), (size[0] * 1.08, size[1] * 1.15, size[2] * 0.5),
            w, rot=R, pow_=0.4, budget=90)
    ctx.ellipsoid(name + "_btn", st("metal", "8a6a3a"), p + R @ (0, -size[1] * 1.2, size[2] * 0.15), (0.009, 0.006, 0.009), w,
                  nu=8, nv=6, budget=None)


def strap(ctx, style, pts, width=0.024, off=0.02, thick=0.3, n_seg=10, name="strap", w=None):
    """Correa: polilínea de puntos aproximados proyectada sobre el cuerpo."""
    path, ups = [], []
    for a, b in zip(pts, pts[1:]):
        for t in np.linspace(0, 1, n_seg, endpoint=False):
            p = np.asarray(a) * (1 - t) + np.asarray(b) * t
            path.append(p)
    path.append(np.asarray(pts[-1], float))
    for i, p in enumerate(path):
        q = ctx.surface(p, off)
        n = q - ctx.surface(p, 0)
        ups.append(n / (np.linalg.norm(n) + 1e-9))
        path[i] = q
    return ctx.tube(name, style, path, width, n=8, squash=thick, up=ups, w=w, budget=220)


def apron(ctx, style, top=None, bottom=None, width=1.05, off=0.035, strap_style=None, bib=0.55):
    top = top if top is not None else ctx.chest_z + 0.02
    bottom = bottom if bottom is not None else ctx.knee_z - 0.04
    nz, nu = 44, 25
    P = np.zeros((nz, nu, 3))
    prev = 9.0
    for k, z in enumerate(np.linspace(top, bottom, nz)):
        c, r = ctx.profile(max(z, ctx.knee_z))
        th = np.arange(65) * 2 * math.pi / 64
        half = width * (bib + (1 - bib) * float(smooth(ctx.waist_z + 0.14, ctx.waist_z - 0.02, z)))
        a = np.linspace(-half, half, nu)
        rr = np.interp(a % (2 * math.pi), th, np.append(r, r[0]))
        xs = np.sin(a) * (rr + off)
        ys = c[1] - np.cos(a) * (rr + off)
        ymin = c[1] - r[0] - off
        ys = np.minimum(ys, prev + 0.004) if z < ctx.waist_z else ys  # la tela cae recta, no se mete entre las piernas
        prev = ys[nu // 2] if z < ctx.waist_z else 9.0
        ys = np.where(z < ctx.waist_z, np.minimum(ys, ymin + (np.abs(a) / half) ** 2 * 0.09 + 0.0), ys)
        ys += np.sin(a * 9) * 0.008 * smooth(ctx.waist_z, bottom, z)
        P[k] = np.stack([xs, ys, np.full(nu, z)], 1)
    V, F, UV = geo.grid(P, flip=True)
    W = ctx.skirt_weights(V, split=0.035, legk=1.0)
    m = geo.Mesh("apron", V, F, UV, W, {}, style, budget=500, imp=1.1)
    m.edge_distance()
    m.hem(0.012, 0.0)
    ctx.add(m)
    if strap_style:
        zt = top - 0.012
        for sx in (1, -1):
            x = sx * 0.085
            strap(ctx, strap_style, [(x, -0.3, zt), (x * 1.05, -0.2, ctx.sh_z), (x * 0.9, 0.0, ctx.sh_z + 0.12),
                                     (x * 0.3, 0.25, ctx.sh_z), (x * 0.3, 0.3, ctx.waist_z)],
                  width=0.02, off=0.028, name="apstrap")
    return m


def cloak(ctx, style, bottom=None, off=0.055, open_a=0.75, flare=0.14, folds=0.028, jag=0.0, clasp=None, budget=1100):
    """Capa desde los hombros, abierta al frente, con huesos capa_1..3 para SpringBone."""
    bottom = bottom if bottom is not None else ctx.knee_z - 0.18
    top = ctx.sh_z + 0.075
    z1, z2 = ctx.chest_z - 0.05, ctx.hip_z - 0.02
    ctx.extra_bones = {"capa_1": ("chest", (0, 0.17, z1), (0, 0.19, z2)), "capa_2": ("capa_1", (0, 0.19, z2), (0, 0.22, ctx.knee_z)),
                       "capa_3": ("capa_2", (0, 0.22, ctx.knee_z), (0, 0.25, bottom))}

    def w(V):
        W = np.zeros((len(V), ctx.body.W.shape[1]))
        z, x = V[:, 2], V[:, 0]
        k1 = smooth(z1 + 0.08, z1 - 0.12, z)
        k2 = smooth(z2 + 0.1, z2 - 0.1, z)
        k3 = smooth(ctx.knee_z + 0.1, ctx.knee_z - 0.1, z)
        sh = smooth(0.1, 0.24, np.abs(x)) * smooth(ctx.chest_z, ctx.sh_z, z) * 0.35
        W[:, BI["capa_3"]] = k3
        W[:, BI["capa_2"]] = k2 * (1 - k3)
        W[:, BI["capa_1"]] = k1 * (1 - k2)
        W[:, BI["chest"]] = (1 - k1) * (1 - sh)
        for s, m in (("l", x > 0), ("r", x <= 0)):
            W[m, BI[f"upperarm.{s}"]] = ((1 - k1) * sh)[m]
        return W

    nz, nu = 48, 80
    th = np.linspace(open_a, 2 * math.pi - open_a, nu)
    P = np.zeros((nz, nu, 3))
    prev = None
    for k, z in enumerate(np.linspace(top, bottom, nz)):
        t = (top - z) / (top - bottom)
        c, r = ctx.profile(min(max(z, ctx.knee_z), ctx.sh_z - 0.02), xmax=ctx.shoulder + 0.1)
        rr = np.interp(th, np.arange(65) * 2 * math.pi / 64, np.append(r, r[0]))
        neck = np.full(nu, 0.085)
        blend = smooth(0.0, 0.17, t)
        rr = neck + (rr + off - neck) * blend ** 0.6
        if prev is not None:
            rr = np.maximum(rr, prev - 0.001)
        prev = rr.copy()
        rad = rr + flare * t ** 1.6 + folds * (np.sin(th * 9 + 1.3 * np.sin(th * 3)) + 0.3 * np.sin(th * 19)) * smooth(0.1, 0.8, t)
        zz = z + jag * t ** 8 * vnoise(np.stack([th * 5, th * 0, th * 0], 1), 1.5)
        cy = c[1] * blend
        P[k] = np.stack([np.sin(th) * rad, cy - np.cos(th) * rad, zz], 1)
    V, F, UV = geo.grid(P, flip=True)
    outer = geo.Mesh("cloak", V, F, UV, w(V), {}, style, budget=budget)
    outer.edge_distance()
    N = outer.normals()
    inner = geo.Mesh("cloak_in", outer.V - N * 0.009, outer.F[:, ::-1].copy(), outer.UV[:, ::-1] + (UV[..., 0].max() + 0.05, 0),
                     outer.W.copy(), {"edge": outer.A["edge"].copy()}, dict(style, color=style.get("lining", style["color"])),
                     imp=0.55, budget=budget // 2)
    bnd = outer.boundary()
    nv = len(outer.V)
    F2 = [f for i, j in bnd for f in ((j, i, i + nv), (j, i + nv, j + nv))]
    rim = geo.Mesh("cloak_rim", np.vstack([outer.V, inner.V]), F2,
                   [[(0, 0), (0.02, 0), (0.02, 0.009)]] * len(F2), np.vstack([outer.W, inner.W]),
                   {"edge": np.zeros(2 * nv)}, style, imp=0.3)
    used = np.unique(rim.F)
    remap = np.zeros(2 * nv, int)
    remap[used] = np.arange(len(used))
    rim.V, rim.W, rim.F, rim.A = rim.V[used], rim.W[used], remap[rim.F], {"edge": rim.A["edge"][used]}
    for m in (outer, inner, rim):
        ctx.add(m)
    if clasp:
        for sx in (1, -1):
            p = ctx.surface((sx * 0.1, -0.3, ctx.sh_z - 0.02), off + 0.008)
            ctx.ellipsoid("clasp", clasp, p, (0.024, 0.012, 0.024), "chest", nu=14, nv=8)


def hood(ctx, style, up=True, deep=0.035, off=0.028, budget=600):
    """Capucha puesta (up) o caída sobre la espalda."""
    c, r = ctx.skull
    if not up:
        base = np.array((0, ctx.J["chest"][1] + 0.12, ctx.sh_z + 0.02))
        ctx.ellipsoid("hood_down", style, base + (0, 0.035, -0.03), (0.15, 0.075, 0.13), {"chest": 1.0}, nu=32, nv=18,
                      pow_=0.85, budget=300)
        ctx.band("cowl", style, ctx.neck_z - 0.03, 0.075, 0.025, 0.03, tilt=-0.03, w={"chest": 1.0}, budget=300, xmax=0.09)
        return
    nz, nu = 26, 56
    P = np.zeros((nz, nu, 3))
    ez = ctx.eyes[2]
    for k in range(nz):
        t = k / (nz - 1)                     # 0 borde de la cara -> 1 nuca
        a = t * math.pi / 2
        for i, th in enumerate(np.linspace(-math.pi * 0.93, math.pi * 0.93, nu)):  # 0 = arriba
            sx, sz = math.sin(th), math.cos(th)
            low = smooth(1.9, 2.9, abs(th))
            rx = r[0] + off + 0.012 * t
            rz = r[2] + off + 0.02 * math.sin(a)
            x = sx * rx * math.cos(a * 0.93) * (1 - 0.25 * low)
            z = c[2] + (sz * rz * math.cos(a * 0.93)) - 0.02 * t
            z = max(z, ctx.neck_z - 0.04 - 0.02 * low)
            y = c[1] - r[1] - deep + (r[1] * 2 + deep + off * 1.6) * math.sin(a) + 0.05 * (1 - sz) * (1 - t)
            x += 0.008 * math.sin(th * 7) * t
            P[k, i] = (x, y, z)
    V, F, UV = geo.grid(P, flip=False)

    def w(V):
        W = np.zeros((len(V), ctx.body.W.shape[1]))
        h = smooth(ctx.neck_z - 0.06, ctx.neck_z + 0.05, V[:, 2])
        W[:, BI["head"]] = h
        W[:, BI["chest"]] = 1 - h
        return W
    m = geo.Mesh("hood", V, F, UV, w(V), {}, style, budget=budget, imp=1.2)
    m.edge_distance()
    inner = geo.Mesh("hood_in", m.V - m.normals() * 0.008, m.F[:, ::-1].copy(), m.UV[:, ::-1] + (UV[..., 0].max() + 0.05, 0),
                     m.W.copy(), {"edge": m.A["edge"].copy()}, dict(style, color=style.get("lining", style["color"])),
                     imp=0.6, budget=budget // 2)
    ctx.add(m)
    ctx.add(inner)
    rim = [P[0, i] for i in range(nu)]
    ctx.tube("hood_rim", dict(style, color=style.get("trim", style["color"])), rim, 0.011, n=8, w=w, budget=200)
    ctx.band("cowl", style, ctx.neck_z - 0.045, 0.07, 0.022, 0.026, tilt=-0.025, w={"chest": 1.0}, budget=260, xmax=0.09)


def pauldron(ctx, style, side, size=1.0, layers=3, trim=None):
    sx = 1 if side == "l" else -1
    j = ctx.J[f"upperarm.{side}"]

    def w(V):
        W = np.zeros((len(V), ctx.body.W.shape[1]))
        W[:, BI[f"upperarm.{side}"]] = 0.72
        W[:, BI["chest"]] = 0.28
        return W
    for k in range(layers):
        c = j + (sx * (0.005 + 0.038 * k) * size, 0.005, (0.045 - 0.028 * k) * size)
        a = -sx * (0.32 + 0.2 * k)
        R = np.array([[math.cos(a), 0, -math.sin(a)], [0, 1, 0], [math.sin(a), 0, math.cos(a)]])
        r = np.array((0.085, 0.11 - 0.006 * k, 0.085 - 0.006 * k)) * size
        ctx.ellipsoid(f"pauld_{side}{k}", style, c, r, w, rot=R, vmin=0.02, vmax=1.0, thick=0.014, nu=24, nv=8, budget=220)
        if trim:
            a2 = np.arange(21) * 2 * math.pi / 20
            rim = c + (np.stack([np.sin(a2) * r[0], -np.cos(a2) * r[1], np.full(21, r[2] * 0.035)], 1)) @ R.T
            ctx.tube(f"prim_{side}{k}", trim, rim, 0.008 * size, n=6, w=w, caps=False, budget=140)


def brows(ctx, style, thick=0.0045, lift=0.0, angle=0.0):
    for sx, s in ((1, "l"), (-1, "r")):
        e = ctx.eye[s][0]
        pts = []
        for k, t in enumerate(np.linspace(0, 1, 7)):
            x = e[0] + sx * (-0.02 + 0.046 * t)
            z = e[2] + 0.021 + lift + 0.006 * math.sin(t * 2.6) + angle * (t - 0.5)
            pts.append(ctx.front(x, z, 0.001))
        ctx.tube(f"brow_{s}", style, pts, thick * np.array([0.3, 0.8, 1.0, 0.95, 0.75, 0.5, 0.15]), n=5, w="head",
                 squash=0.45, up=(0, -1, 0), budget=None, imp=0.6)


def shawl(ctx, style, bottom=None, off=0.035, folds=0.012, jag=0.04, budget=700):
    """Chal cerrado que nace pegado al cuello y descansa en los hombros."""
    bottom = bottom if bottom is not None else ctx.chest_z - 0.05
    top = ctx.sh_z + 0.075
    nz, nu = 18, 72
    th = np.arange(nu) * 2 * math.pi / nu
    P = np.zeros((nz, nu, 3))
    prev = None
    for k, z in enumerate(np.linspace(top, bottom, nz)):
        t = (top - z) / (top - bottom)
        c, r = ctx.profile(min(z, ctx.sh_z - 0.02), xmax=ctx.shoulder + 0.06)
        rr = np.interp(th, np.arange(65) * 2 * math.pi / 64, np.append(r, r[0]), period=2 * math.pi)
        neck = 0.074 + 0.012 * np.cos(th) ** 2
        blend = smooth(0.0, 0.42, t)
        rr = neck + (rr + off - neck) * blend ** 0.65
        if prev is not None:
            rr = np.maximum(rr, prev - 0.0005)
        prev = rr.copy()
        rad = rr + folds * (np.sin(th * 9 + 1.3 * np.sin(th * 3)) + 0.35 * np.sin(th * 17)) * smooth(0.25, 0.95, t)
        zz = z + jag * t ** 6 * vnoise(np.stack([th * 4, th * 0, th * 0], 1), 1.6)
        cy = c[1] * blend + ctx.skull[0][1] * 0.35 * (1 - blend)
        P[k] = np.stack([np.sin(th) * rad, cy - np.cos(th) * rad, zz], 1)
    V, F, UV = geo.grid(P, closed_u=True, flip=True)
    W = np.zeros((len(V), ctx.body.W.shape[1]))
    arm = smooth(0.13, 0.23, np.abs(V[:, 0])) * 0.45
    W[:, BI["chest"]] = 1 - arm
    for s, m in (("l", V[:, 0] > 0), ("r", V[:, 0] <= 0)):
        W[m, BI[f"upperarm.{s}"]] = arm[m]
    m = geo.Mesh("shawl", V, F, UV, W, {}, style, budget=budget)
    m.edge_distance()
    m.hem(0.02, 0.0)
    return ctx.add(m)
