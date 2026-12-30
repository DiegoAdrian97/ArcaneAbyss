"""Manto del umbral: un manto vacío que flota abierto como un portal vertical con borde de oro; adentro no hay nadie,
solo noche y polillas de sombra. Dos manos de marfil sueltas. cast_big lo abre de par en par; attack_a lo sacude y
lanza el enjambre."""
import math

import numpy as np

import core
import sdf
import vacio_util as vu
from bipedo import E, v
from vacio_util import TAU, x_

# (z, radio x, radio y, abertura en radianes a cada lado del frente)
PROF = ((0.42, 0.44, 0.34, 0.20), (0.70, 0.35, 0.29, 0.42), (1.00, 0.33, 0.27, 0.78), (1.30, 0.36, 0.27, 0.86),
        (1.55, 0.41, 0.24, 0.52), (1.68, 0.22, 0.19, 0.64), (1.86, 0.235, 0.21, 0.60), (2.02, 0.16, 0.15, 0.30), (2.12, 0.012, 0.012, 0.0))
CY = 0.03
MOTHS = 10
# refugio de cada polilla respecto del pecho: la mayoría adentro del portal, algunas ya afuera
HOME = ((0.00, -0.10, 0.34), (-0.07, -0.19, -0.02), (0.09, -0.15, -0.20), (-0.05, -0.08, -0.38), (0.11, -0.26, 0.10),
        (-0.34, -0.34, 0.30), (0.45, -0.26, -0.10), (-0.50, -0.14, -0.30), (0.30, -0.30, 0.52), (-0.18, -0.38, -0.58))
HANDS = dict(l=(0.66, -0.18, 1.16), r=(-0.66, -0.18, 1.16))
B = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.03, 1.00), (0, 0.03, 1.15)),
    "chest": ("hips", (0, 0.03, 1.35), (0, 0.03, 1.55)),
    "head": ("chest", (0, 0.05, 1.68), (0, 0.05, 1.95)),
}
for S, x in (("l", 1), ("r", -1)):
    B[f"ala_{S}"] = ("chest", (x * 0.03, 0.26, 1.35), (x * 0.20, 0.05, 1.35))
    B[f"cola_{S}"] = (f"ala_{S}", (x * 0.16, 0.08, 0.92), (x * 0.22, 0.08, 0.50))
    h = np.array(HANDS[S])
    B[f"mano_{S}"] = ("root", tuple(h), tuple(h + (0, -0.05, -0.16)))
for i in range(MOTHS):
    p = np.array(HOME[i]) + (0, 0.03, 1.35)
    B[f"m{i}"] = ("root", tuple(p), tuple(p + (0, -0.06, 0)))
    B[f"m{i}l"] = (f"m{i}", tuple(p), tuple(p + (0.06, 0, 0)))
    B[f"m{i}r"] = (f"m{i}", tuple(p), tuple(p + (-0.06, 0, 0)))


def shape(z):
    a = np.array(PROF)
    return [float(np.interp(z, a[:, 0], a[:, i])) for i in (1, 2, 3)]


def point(S, z, u, scale=1.0, fold=0.0):
    """u=0 borde delantero del portal, u=1 costura de la espalda."""
    sx = 1 if S == "l" else -1
    rx, ry, gap = shape(z)
    th = gap + (math.pi - gap) * u
    w = fold * min(1, u * 3) * min(1, max(0, (1.75 - z))) * (math.sin(th * 9 + 1.3 * sx) + 0.5 * math.sin(th * 17))
    return np.array((sx * math.sin(th) * (rx + w) * scale, CY - math.cos(th) * (ry + w) * scale + (1 - scale) * 0.03, z))


def weight(S, p, u):
    z = float(p[2])
    ala = float(np.clip((1 - u) * 1.8, 0, 1))
    w = {f"ala_{S}": ala, "chest": 1 - ala}
    if z > 1.60:
        h = float(np.clip((z - 1.60) / 0.2, 0, 1))
        w = {n: x * (1 - h) for n, x in w.items()}
        w["head"] = h
    elif z < 1.05:
        low = float(np.clip((1.05 - z) / 0.4, 0, 1))
        keep = {n: x * (1 - low) for n, x in w.items()}
        keep[f"cola_{S}"] = low
        w = keep
    return {n: x for n, x in w.items() if x > 0.002}


def build(cid="manto_umbral"):
    c = core.Creature(cid, tex=1024, emis=4.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.regional, c.apagados = True, ["elite"]
    c.bones = B
    c.hands = ("mano_r", "mano_l")
    c.mouth, c.centre = (0, -0.30, 1.35), (0, 0, 1.3)
    c.mats = vu.mats()
    c.mats["violet"].update(burn_hem=0.022, hem_glow=vu.GLOW)
    c.mats["noche"] = dict(c="0e0618", c2="24104a", c2s=6.0, rough=0.9, cav=0.3, hi=0.0,
                           crack_glow=(vu.GLOW, 6.0, 0.03, -0.08))
    c.mats["polilla"] = dict(c="5b348c", c2="2a1348", c2s=22.0, rough=0.5, hi=1.0, cav=0.3)
    rng = np.random.default_rng(12)

    # ---- las dos hojas del manto (afuera violeta, adentro noche) con su borde de oro
    zmin, zmax = PROF[0][0], PROF[-1][0]
    for S in ("l", "r"):
        nu, nv = 18, 34
        cut = rng.random(nu + 1) ** 2 * 0.22
        cut[1::2] *= 0.25

        def grid(scale, fold, mat, tag, ragged):
            V, W, edge = [], [], []
            for j in range(nv + 1):
                for i in range(nu + 1):
                    u, k = i / nu, j / nv
                    lo = zmin + (cut[i] if ragged else 0.0) + (0.0 if ragged else 0.14)
                    z = zmax - (zmax - lo) * k
                    p = point(S, z, u, scale, fold)
                    V.append(p)
                    W.append(weight(S, p, u))
                    edge.append(z - lo)
            n = nu + 1
            F = [(j * n + i, (j + 1) * n + i, (j + 1) * n + i + 1, j * n + i + 1) for j in range(nv) for i in range(nu)]
            if S == "r":
                F = [f[::-1] for f in F]
            c.sheet(sdf.Sheet(f"{tag}_{S}", V, F, W, mat, edge=edge))
        grid(1.0, 0.014, "violet", "manto", True)
        grid(0.93, 0.008, "noche", "forro", False)
        zs = np.linspace(0.55, 2.10, 30)
        for tag, u, r, mat in (("borde", 0.0, 0.024, "gold"), ("filete", 0.085, 0.008, "gold"), ("luz", -0.004, 0.008, "hot")):
            pts = [point(S, z, max(u, 0), 1.0, 0.0) for z in zs]
            if tag == "luz":
                pts = [p * (0.90, 1, 1) + (0, -0.012, 0) for p in pts]
            bones = [max(weight(S, p, max(u, 0)).items(), key=lambda kv: kv[1])[0] for p in pts]
            t = sdf.tube(f"{tag}_{S}", pts, r, bones[0], mat, seg=6 if tag == "borde" else 4)
            seg = len(t.V) // len(pts)
            t.W = [weight(S, pts[k // seg], max(u, 0)) for k in range(len(t.V))]
            c.sheet(t)
        for z in (0.80, 1.12, 1.44):                                   # remaches del marco
            p = point(S, z, 0.0)
            sx = 1 if S == "l" else -1
            c.sheet(sdf.shard(f"clavo_{S}{int(z * 100)}", p, p + (sx * 0.12, -0.02, 0.035), 0.030, f"ala_{S}", "gold", seg=4, seed=int(z * 10)))
    # ---- broches de los hombros y remate de la capucha
    for S, x in (("l", 1), ("r", -1)):
        br = vu.rigid(c, f"broche_{S}", f"ala_{S}", 420, "gold", 0.0065, 0.008, ((0.0015, 40, 2),))
        br.ell((x * 0.35, -0.05, 1.55), (0.085, 0.10, 0.045), (0, x * 24, 0))
        br.ell((x * 0.36, -0.07, 1.585), (0.028, 0.028, 0.026), mat="glow", k=0.004)
        br.cap((x * 0.39, -0.02, 1.57), (x * 0.56, 0.05, 1.70), 0.030, 0.003)
        br.cap((x * 0.37, 0.04, 1.56), (x * 0.47, 0.14, 1.74), 0.024, 0.003)
    top = vu.rigid(c, "remate", "head", 420, "gold", 0.006, 0.008, ((0.0012, 40, 2),))
    top.torus((0, 0.03, 2.13), 0.055, 0.012, (90, 0, 0))
    top.cap((0, 0.03, 2.17), (0, 0.03, 2.30), 0.018, 0.002)
    top.cap((0, 0.03, 2.08), (0, 0.03, 1.99), 0.020, 0.008)
    # ---- adentro no hay nadie: una grieta de luz en el fondo y astillas que giran
    g = vu.rigid(c, "umbral", "chest", 300, "glow", 0.0055, 0.006, ((0.006, 24, 3),))
    g.limb([(0.0, 0.16, 1.66), (0.025, 0.17, 1.46), (-0.02, 0.18, 1.30), (0.015, 0.17, 1.10), (-0.005, 0.16, 0.92)],
           [0.004, 0.024, 0.040, 0.022, 0.003])
    for i in range(7):
        a = i * TAU / 7
        p = np.array((0.11 * math.cos(a), 0.14, 1.32 + 0.22 * math.sin(a)))
        c.sheet(sdf.shard(f"astilla{i}", p, p + (0.05 * math.cos(a), -0.02, 0.08 * math.sin(a)), 0.014, "chest", "hot", seed=i))
    # ---- manos sueltas de marfil, con puño de oro
    for S, x in (("l", 1), ("r", -1)):
        h = np.array(HANDS[S])
        m = vu.rigid(c, f"mano_{S}", f"mano_{S}", 750, "ivory", 0.0048, 0.008, ((0.0015, 45, 4),))
        m.ell(h + (0, -0.005, -0.045), (0.050, 0.032, 0.058))
        m.cap(h + (0, 0, 0.02), h + (0, 0, -0.04), 0.030, 0.038)
        for j, k in enumerate((-1.5, -0.5, 0.5, 1.5)):
            a = h + (k * 0.026, -0.008, -0.085)
            b_ = a + (k * 0.020, -0.025, -0.075)
            d = b_ + (k * 0.008, -0.050, -0.045)
            m.limb([a, b_, d], [0.015, 0.012, 0.008], k=0.004)
            m.cap(d, d + (k * 0.004, -0.04, -0.035), 0.008, 0.001, mat="obs", k=0.002)
        a = h + (-x * 0.035, -0.01, -0.03)
        m.limb([a, a + (-x * 0.05, -0.035, -0.02), a + (-x * 0.055, -0.085, -0.055)], [0.019, 0.013, 0.006], k=0.004)
        cuff = vu.rigid(c, f"puno_{S}", f"mano_{S}", 260, "gold", 0.0055, 0.004, ())
        cuff.torus(h + (0, 0, 0.012), 0.040, 0.013)
        for j in range(3):                                             # jirón de sombra que sale de la muñeca
            q = h + ((j - 1) * 0.022, 0.008, 0.02)
            c.sheet(sdf.shard(f"estela_{S}{j}", q, q + (x * 0.01 + (j - 1) * 0.03, 0.05, 0.17 - 0.03 * j), 0.024, f"mano_{S}", "shade", seed=j))
    # ---- polillas de sombra
    for i in range(MOTHS):
        p = np.array(B[f"m{i}"][1])
        size = 1.0 if i < 5 else 1.25
        for S, x in (("l", 1), ("r", -1)):
            pts = [(0.006, -0.018, 0), (0.060, -0.062, 0.010), (0.105, -0.038, 0.016), (0.070, -0.004, 0.008),
                   (0.082, 0.040, 0.004), (0.044, 0.066, 0), (0.006, 0.024, 0)]
            V = [p + np.array((x * a, b, d)) * size for a, b, d in pts]
            F = [(0, k, k + 1) if x > 0 else (0, k + 1, k) for k in range(1, len(V) - 1)]
            c.sheet(sdf.Sheet(f"ala{i}{S}", V, F, [{f"m{i}{S}": 1.0}] * len(V), "polilla"))
            c.sheet(sdf.shard(f"ojo{i}{S}", p + np.array((x * 0.045, -0.026, 0.012)) * size, p + np.array((x * 0.075, -0.02, 0.016)) * size,
                              0.012 * size, f"m{i}{S}", "glow", seed=i))
        c.sheet(sdf.shard(f"cuerpo{i}", p + np.array((0, -0.055, 0)) * size, p + np.array((0, 0.07, 0)) * size, 0.016 * size, f"m{i}", "obs", seg=5, seed=i))
    # ---- élite: una segunda aureola de púas de oro y dos filos a la espalda
    for i, a in enumerate(np.linspace(-1.9, 1.9, 9)):
        base = np.array((0.34 * math.sin(a), 0.14, 1.80 + 0.34 * math.cos(a)))
        c.sheet(sdf.shard(f"elite:rayo{i}", base, base + np.array((math.sin(a), 0, math.cos(a))) * (0.30 if i % 2 == 0 else 0.18), 0.030, "head", "gold", seg=4, seed=i))
    for S, x in (("l", 1), ("r", -1)):
        c.sheet(sdf.shard(f"elite:filo_{S}", (x * 0.30, 0.14, 1.45), (x * 0.86, 0.26, 2.02), 0.065, f"ala_{S}", "crack", seg=4, seed=3))

    c.clips = lambda rig: vu.clips(rig, pose_fn(rig), ground=c.ground, apoyar=("death",), hundir=("spawn",))
    return c


def pose_fn(rig):
    head_of = lambda n: rig.head[rig.ix[n]]

    def pose(name, t, x):
        P = vu.Pose()
        s = math.sin
        lift, fwd, side = 0.02, 0.0, 0.0
        pitch, yaw, roll = 0.0, 0.0, 0.0
        opening, trail, head_p, head_y = 0.0, 0.0, 0.0, 0.0
        hands = dict(l=v(0, 0, 0), r=v(0, 0, 0))
        hrot = dict(l=E(0), r=E(0))
        swarm, spread, gather, fall, flap = 0.0, 0.0, 0.0, 0.0, 3.0   # enjambre hacia adelante, dispersión, recogido, caída
        ph = TAU * t
        cycles = 1 if name in vu.LOOPS else 0

        def both(dx, dy, dz):
            hands["l"] = hands["l"] + v(dx, dy, dz)
            hands["r"] = hands["r"] + v(-dx, dy, dz)
        if name == "idle":
            lift = 0.02 + 0.05 * s(ph)
            opening = 0.05 + 0.07 * s(ph - 1.0)
            hands["l"] = v(0.03 * s(ph), 0.0, 0.06 * s(ph - 0.8))
            hands["r"] = v(-0.03 * s(ph + 1.5), 0.0, 0.06 * s(ph - 2.2))
            head_y = 0.16 * s(ph)
            yaw = 0.06 * s(ph + 2)
            flap = 4.0
        elif name in ("walk", "run"):
            fast = name == "run"
            lift = (0.08 if fast else 0.04) + 0.035 * s(ph)
            pitch = 0.34 if fast else 0.14
            trail = 0.55 if fast else 0.24
            opening = -0.04
            side = 0.03 * s(ph)
            for k, sx, off in (("l", 1, 0.0), ("r", -1, math.pi)):
                hands[k] = v(sx * (0.02 if fast else 0.0), (0.34 if fast else 0.05) + 0.10 * s(ph + off), (-0.10 if fast else 0) + 0.05 * s(ph + off + 1))
                hrot[k] = E(-0.8 if fast else -0.25)
            head_p = -pitch * 0.6
            yaw = 0.07 * s(ph)
            flap = 3.0 if not fast else 2.0
        elif name == "attack_a":  # sacude el manto dos veces y escupe el enjambre
            back = x_(x, (0, 0), (0.55, 1), (0.82, 1), (1.0, 0), (1.45, 0))
            go = x_(x, (0, 0), (0.86, 0), (1.0, 1), (1.18, 1), (1.45, 0))
            shake = s(x * 26) * back * min(1, x / 0.4)
            yaw = 0.30 * shake
            roll = 0.10 * shake
            opening = -0.18 * back + 0.62 * go
            pitch = -0.20 * back + 0.34 * go
            fwd = -0.14 * back + 0.20 * go
            both(0.14 * back - 0.22 * go, 0.16 * back - 0.50 * go, 0.30 * back + 0.14 * go)
            hrot["l"] = hrot["r"] = E(0.5 * back - 1.3 * go)
            swarm = x_(x, (0, 0), (0.9, 0), (1.0, 0.35), (1.2, 1), (1.45, 0))
            gather = 0.7 * back * (1 - go)
            flap = 9.0
        elif name == "attack_b":  # cierra el manto y lo abre de golpe: las manos aplauden adelante
            back = x_(x, (0, 0), (0.6, 1), (0.85, 1), (1.0, 0), (1.45, 0))
            go = x_(x, (0, 0), (0.88, 0), (1.0, 1), (1.2, 1), (1.45, 0))
            opening = -0.22 * back + 0.40 * go
            both(0.24 * back - 0.55 * go, 0.05 * back - 0.45 * go, 0.34 * back + 0.10 * go)
            pitch, fwd = -0.14 * back + 0.30 * go, 0.20 * go
            swarm = 0.4 * go
        elif name == "attack_c":  # zarpazo de la mano derecha suelta, muy lejos
            back = x_(x, (0, 0), (0.7, 1), (0.88, 1), (1.0, 0), (1.45, 0))
            go = x_(x, (0, 0), (0.88, 0), (1.0, 1), (1.18, 1), (1.45, 0))
            hands["r"] = v(-0.18 * back + 0.66 * go, 0.34 * back - 0.86 * go, 0.42 * back + 0.02 * go)
            hrot["r"] = E(0.6 * back - 1.5 * go, 0.6 * go)
            yaw = -0.40 * back + 0.40 * go
            pitch = 0.18 * go
            opening = 0.10 * go
        elif name == "cast":  # junta las manos ante el portal y empuja
            k = x_(x, (0, 0), (0.75, 1), (0.9, 1), (1.45, 0))
            go = x_(x, (0, 0), (0.9, 0), (1.0, 1), (1.2, 0.9), (1.45, 0))
            both(-0.52 * k + 0.08 * go, -0.22 * k - 0.30 * go, 0.20 * k)
            hrot["l"], hrot["r"] = E(-0.9 * k, -0.7 * k), E(-0.9 * k, 0.7 * k)
            opening = 0.28 * k
            pitch, fwd = -0.10 * k + 0.24 * go, 0.12 * go
            gather = 0.8 * k * (1 - go)
            swarm = 0.3 * go
        elif name == "cast_big":  # se abre de par en par
            k = x_(x, (0, 0), (0.75, 0.55), (0.92, 0.5), (1.0, 1), (1.22, 1), (1.45, 0))
            charge = x_(x, (0, 0), (0.7, 1), (0.92, 1), (1.0, 0), (1.45, 0))
            opening = -0.20 * charge + 1.25 * x_(x, (0, 0), (0.9, 0), (1.02, 1), (1.22, 1), (1.45, 0))
            both(0.10 * charge + 0.28 * k, -0.05 * k, 0.55 * k)
            hrot["l"], hrot["r"] = E(0, 0, -1.6 * k), E(0, 0, 1.6 * k)
            lift = 0.02 + 0.20 * max(charge, k)
            pitch = -0.16 * charge - 0.08 * k
            head_p = -0.3 * k
            yaw = 0.04 * s(x * 60) * charge
            spread = x_(x, (0, 0), (0.92, 0), (1.1, 1), (1.45, 0))
            gather = charge * 0.8
            flap = 8.0
        elif name in ("summon", "taunt"):
            end = 1.5 if name == "summon" else 1.8
            k = x_(x, (0, 0), (0.45, 1), (end - 0.4, 1), (end, 0))
            both(0.0, -0.10 * k, 0.70 * k)
            hrot["l"], hrot["r"] = E(-2.4 * k), E(-2.4 * k)
            opening = 0.45 * k + (0.2 * s(x * 11) * k if name == "taunt" else 0.0)
            lift = 0.02 + 0.14 * k
            head_y = 0.5 * s(x * 6) * k
            spread = 0.7 * k
            flap = 7.0
        elif name == "hit":
            k = x_(t, (0, 0), (0.3, 1), (1, 0))
            fwd, pitch, yaw = -0.14 * k, -0.32 * k, 0.24 * k
            opening = -0.16 * k
            both(0.08 * k, 0.16 * k, 0.18 * k)
            spread, trail, flap = 0.5 * k, -0.3 * k, 6.0
        elif name == "stagger":  # el portal parpadea: se cierra a los tirones
            k = x_(t, (0, 0), (0.2, 1), (0.7, 0.85), (1, 0))
            opening = k * (-0.18 + 0.22 * s(t * 21))
            pitch, roll, side = 0.22 * k * s(t * 8), 0.20 * k * s(t * 11), 0.09 * k * s(t * 7)
            lift = 0.02 - 0.16 * k
            both(-0.08 * k, 0, -0.40 * k)
            head_p, fall = 0.3 * k, 0.35 * k
        elif name == "block":  # se cierra sobre sí mismo
            k = min(1.0, t * 2.2)
            opening = -0.24 * k
            hands["l"] = v(-0.52 * k, -0.20 * k, 0.30 * k)
            hands["r"] = v(0.52 * k, -0.30 * k, 0.14 * k)
            pitch, head_p, gather = 0.12 * k, 0.2 * k, k
        elif name == "dodge":  # reflujo: se pliega en una raya y vuelve
            k = x_(t, (0, 0), (0.45, 1), (0.6, 1), (1, 0))
            opening = -0.24 * k
            yaw = 2.6 * k
            both(-0.55 * k, 0.10 * k, 0)
            lift = 0.02 + 0.18 * k
            gather = k
        elif name == "death":  # estalla abierto y cae como un trapo
            up = x_(x, (0, 0), (0.35, 1), (0.6, 0), (1.7, 0))
            f = x_(x, (0, 0), (0.45, 0), (1.2, 1), (1.7, 1))
            lift = 0.02 + 0.22 * up - 0.45 * f
            opening = 1.0 * up + 0.5 * f
            pitch = -0.25 * up + 1.52 * f
            both(0.20 * up, -0.1 * up, 0.35 * up)
            head_p = 0.3 * f
            spread, fall = up, f
            flap = 3.0 * (1 - f)
        elif name == "spawn":  # sube del suelo cerrado y se abre
            k = x_(x, (0, 0), (0.95, 1), (1.7, 1))
            g = x_(x, (0, 0), (0.95, 0), (1.3, 1), (1.7, 1))
            lift = 0.02 - 2.45 * (1 - k)
            opening = -0.24 * (1 - g) + 0.55 * x_(x, (0, 0), (1.05, 0), (1.3, 1), (1.7, 0))
            yaw = 3.0 * (1 - k) ** 2
            both(-0.5 * (1 - g), 0.1 * (1 - g), 0)
            gather = 1 - g

        P.off["hips"] = v(side, -fwd, lift)
        P.rot["hips"] = E(pitch * 0.6, yaw * 0.6, roll)
        P.rot["chest"] = E(pitch * 0.4, yaw * 0.4)
        P.rot["head"] = E(head_p, head_y)
        for S, sx in (("l", 1), ("r", -1)):
            P.rot[f"ala_{S}"] = E(0, sx * opening * 0.75)
            P.off[f"ala_{S}"] = v(sx * 0.14 * max(0, opening), 0, 0)
            wave = (0.07 if name != "run" else 0.14) * s(ph * (2 if name in ("walk", "run") else 1) + (0 if S == "l" else 2.2))
            P.rot[f"cola_{S}"] = E(trail + wave - 0.3 * fall * (name == "death"), 0, -sx * (0.06 * s(ph + 1) + 0.25 * max(0, opening)))
        D, pos, _ = vu.solve(rig, P)
        ci = rig.ix["chest"]
        centre, R = pos[ci], D[ci]
        under = name == "spawn"
        for S, sx in (("l", 1), ("r", -1)):
            n = f"mano_{S}"
            here = centre + R @ (head_of(n) - head_of("chest") + hands[S])
            if fall:
                here = here + (np.array((sx * 0.55, -0.35, 0.09)) - here) * fall
            if not under:
                here[2] = max(here[2], 0.09)
            P.wpos[n] = here
            P.abs[n] = vu.aim((0, 0, -1), (0, -1, 0.05 * sx)) @ E(0) if fall > 0.95 else R @ hrot[S]
            P.follow[n] = 1 - fall
        for i in range(MOTHS):
            n = f"m{i}"
            home = head_of(n) - head_of("chest")
            turns = cycles or 1
            a = TAU * (turns * t * (1 if i % 2 else -1) + i * 0.137)
            orbit = v(0.035 * math.cos(a), 0.03 * math.sin(a), 0.045 * s(2 * a)) * (1.0 if i < 5 else 2.0)
            here = home + orbit
            here = here * (1 - gather) + v(0.03 * math.cos(a + i), 0.02, 0.05 * s(a) + 0.02 * (i - 5)) * gather
            here = here * (1 + 0.9 * spread) + v(0, -0.15, 0.10) * spread
            stream = v(0.30 * math.cos(i * 2.4), -1.0 - 0.09 * i, 0.22 * math.sin(i * 2.4))
            here = here * (1 - swarm) + stream * swarm
            world = centre + R @ here
            if fall:
                tgt = np.array((0.55 * math.cos(i * 2.4), -0.3 + 0.5 * math.sin(i * 2.4), 0.04))
                world = world + (tgt - world) * fall
            if not under:
                world[2] = max(world[2], 0.04)
            P.wpos[n] = world
            P.follow[n] = 1 - fall
            beat = math.sin(TAU * (round(flap) if cycles else flap) * x / (vu.LEN[name] if cycles else 1.0) + i * 1.9) if flap else 0.0
            bank = 0.5 * (i % 3 - 1)
            P.abs[n] = E(0.5 - 0.5 * fall, bank * (1 - swarm) * (1 - fall))
            P.rot[f"{n}l"] = E(0, 0, -0.85 * beat)
            P.rot[f"{n}r"] = E(0, 0, 0.85 * beat)
        return P
    return pose
