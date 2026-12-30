"""Aguja del nevero: tres patas-carámbano, torso en racimo de agujas y un solo ojo cian hundido entre ellas.
attack_a: el brazo derecho se echa atrás y dispara su astilla; cast_big: se encoge sobre las patas y estalla en púas."""
import math

import numpy as np

import bipedo as bp
import hielo_util as hu
import sdf
from hielo_util import E, arc, v

CORE = v(0, 0, 1.14)
LEGS = dict(f=(v(0, -0.07, 0.90), v(0.02, -0.46, 0.80), v(0.02, -0.40, 0.22), v(0.02, -0.46, 0.0)),
            l=(v(0.09, 0.05, 0.90), v(0.45, 0.20, 0.82), v(0.43, 0.24, 0.22), v(0.50, 0.28, 0.0)),
            r=(v(-0.09, 0.05, 0.90), v(-0.45, 0.20, 0.82), v(-0.43, 0.24, 0.22), v(-0.50, 0.28, 0.0)))
ARMS = dict(l=(v(0.16, 0.0, 1.24), v(0.42, 0.06, 1.06), v(0.46, -0.10, 0.70)),
            r=(v(-0.17, 0.0, 1.26), v(-0.45, 0.05, 1.10), v(-0.50, -0.12, 0.76)))
# racimos que se abren al estallar: nombre -> dirección
RAMOS = dict(pua_a=v(0, 0.25, 1), pua_l=v(1, 0.35, 0.45), pua_r=v(-1, 0.35, 0.45), pua_t=v(0, 1, -0.05))

B = {"root": (None, (0, 0, 0), (0, 0, 0.12)), "hips": ("root", (0, 0, 0.90), (0, 0, 1.02)),
     "chest": ("hips", (0, 0, 1.02), tuple(CORE + (0, 0, 0.16))), "head": ("chest", (0, -0.02, 1.17), (0, -0.14, 1.17))}
for s, (a, k, f, t) in LEGS.items():
    B[f"leg_{s}1"] = ("hips", tuple(a), tuple(k))
    B[f"leg_{s}2"] = (f"leg_{s}1", tuple(k), tuple(f))
    B[f"leg_{s}3"] = (f"leg_{s}2", tuple(f), tuple(t))
for s, (a, e, h) in ARMS.items():
    B[f"arm_{s}1"] = ("chest", tuple(a), tuple(e))
    B[f"arm_{s}2"] = (f"arm_{s}1", tuple(e), tuple(h))
B["astilla"] = ("arm_r2", tuple(ARMS["r"][1] * 0.4 + ARMS["r"][2] * 0.6), tuple(ARMS["r"][2]))
for n, d in RAMOS.items():
    d = d / np.linalg.norm(d)
    B[n] = ("chest", tuple(CORE + d * 0.08), tuple(CORE + d * 0.24))


def build(cid="aguja_nevero"):
    c = hu.creature(cid, emis=5.5)
    c.bones = B
    c.hands = ("arm_r2", "arm_l2")
    c.mouth, c.centre = (-0.30, -0.45, 1.20), (0, 0, 1.0)
    c.mats = hu.mats(
        deep=dict(c="2c4a6e", c2="1a2c48", c2s=8.0, rough=0.18, hi=1.0, cav=0.7, bump=0.6, crack_glow=("39c8ff", 8.0, 0.03, -0.18)),
        rime=dict(c="e8f4f8", c2="b4d2e0", c2s=16.0, kind="stone", rough=0.75, bump=1.6, cav=0.55),
        rock=dict(c="56606e", c2="383f4a", kind="stone", rough=0.9, bump=1.5, frost=0.35))
    rng = np.random.default_rng(31)

    # ---- patas-carámbano: tres columnas facetadas que se afinan hasta una punta clavada
    for s, (a, k, f, t) in LEGS.items():
        u = hu.part(c, f"muslo_{s}", f"leg_{s}1", 520, "deep", voxel=0.0058, k=0.004, noise=((0.0015, 50, 2),), sharp=35)
        d = (k - a) / np.linalg.norm(k - a)
        hu.prism(u, a - d * 0.02, k - d * 0.01, 0.038, tip=0.07, base_tip=0.07, twist=0.3)
        hu.prism(u, a + (k - a) * 0.25 + (0, 0, 0.012), a + (k - a) * 0.75 + (0, 0, 0.05), 0.022, tip=0.08, base_tip=0.05, mat="ice")
        kn = hu.part(c, f"nudo_{s}", f"leg_{s}2", 170, "rock", voxel=0.0058, noise=((0.008, 24, 3),))
        kn.ell(k, (0.052, 0.052, 0.060))
        low = hu.part(c, f"canilla_{s}", f"leg_{s}2", 620, "ice", voxel=0.0055, k=0.004, noise=((0.0015, 50, 4),), sharp=35)
        d = (t - k) / np.linalg.norm(t - k)
        hu.prism(low, k + d * 0.01, f + (f - t) * 0.05, 0.044, tip=0.06, base_tip=0.06, twist=0.6)
        hu.prism(low, k + (t - k) * 0.30, t + d * 0.028, 0.040, tip=0.46, base_tip=0.06, twist=0.1)
    # ---- columna: astillas apiladas entre la cadera y el racimo
    pv = hu.part(c, "pelvis", "hips", 420, "rock", voxel=0.0062, noise=((0.008, 20, 5),))
    pv.ell((0, 0.0, 0.90), (0.11, 0.09, 0.07))
    pv.ell((0, 0.0, 0.99), (0.055, 0.055, 0.08))
    spine = []
    for i in range(6):
        a = i * math.tau / 6
        d = v(math.cos(a), math.sin(a), 0)
        spine.append(sdf.shard(f"talle{i}", d * 0.045 + (0, 0, 0.90), d * 0.03 + (0, 0, 1.13), 0.030, "chest", "deep", seg=5, seed=i))
        spine.append(sdf.shard(f"falda{i}", d * 0.07 + (0, 0, 0.93), d * 0.17 + (0, 0, 0.68 + 0.05 * (i % 2)), 0.028, "hips", "ice", seg=4, seed=i + 7))
    c.sheet(spine)
    # ---- racimo: una jaula de cristales que deja un hueco al frente
    t = hu.part(c, "racimo", "chest", 1500, "deep", voxel=0.0065, k=0.008, noise=((0.002, 40, 6),), sharp=35)
    t.ell(CORE + (0, 0.03, 0), (0.15, 0.12, 0.17))
    for d, r, L in (((0.9, 0.0, 0.5), 0.050, 0.25), ((-0.9, 0.05, 0.6), 0.055, 0.28), ((0.45, -0.15, 1), 0.040, 0.24),
                    ((-0.40, -0.10, 1), 0.043, 0.22), ((0.8, -0.1, -0.35), 0.035, 0.22), ((-0.8, -0.1, -0.4), 0.038, 0.20),
                    ((0.0, 0.5, -0.8), 0.045, 0.24), ((0.2, 1, 0.55), 0.05, 0.28), ((0.55, -0.55, 0.25), 0.028, 0.23),
                    ((-0.55, -0.55, 0.15), 0.028, 0.22), ((0.12, -0.45, 0.8), 0.026, 0.24), ((-0.15, -0.55, -0.75), 0.026, 0.22)):
        d = v(*d) / np.linalg.norm(d)
        hu.prism(t, CORE + d * 0.07, CORE + d * L, r, tip=r * 2.6, twist=float(rng.uniform(0, 1)))
    t.ell(CORE + (0, -0.14, 0.02), (0.090, 0.13, 0.095), sub=True, k=0.01, mat="dark")
    ey = hu.part(c, "ojo", "head", 150, "glow", voxel=0.004, k=0.001, noise=())
    ey.ell(CORE + (0, -0.065, 0.02), (0.046, 0.030, 0.052))
    pupil = []
    pupil.append(sdf.shard("iris", CORE + (0, -0.093, 0.075), CORE + (0, -0.096, -0.038), 0.011, "head", "dark", seg=4, seed=2))
    # pestañas: agujas que entran desde el borde del hueco sin tapar el ojo
    for i in range(10):
        a = i * math.tau / 10 + 0.3
        rim = CORE + (math.cos(a) * 0.105, -0.10, math.sin(a) * 0.115 + 0.02)
        pupil.append(sdf.shard(f"pestana{i}", rim + (math.cos(a) * 0.02, 0.02, math.sin(a) * 0.02),
                               CORE + (math.cos(a) * 0.066, -0.16 - 0.02 * (i % 2), math.sin(a) * 0.074 + 0.02), 0.016, "chest", "rime", seg=4, seed=i))
    c.sheet(pupil)
    # ---- racimos que estallan
    for n, d in RAMOS.items():
        d = d / np.linalg.norm(d)
        g = []
        for i in range(9):
            q = d + rng.uniform(-0.55, 0.55, 3)
            q /= np.linalg.norm(q)
            base = CORE + d * 0.10 + rng.uniform(-0.05, 0.05, 3)
            L = rng.uniform(0.17, 0.34) * (1.15 if i == 0 else 1)
            g.append(sdf.shard(f"{n}_{i}", base, base + q * L, rng.uniform(0.024, 0.040), n, ("ice", "rime", "deep")[i % 3], seg=5, seed=len(g) + 3))
        c.sheet(g)
    # ---- brazos de aguja: el izquierdo en horquilla, el derecho carga la astilla
    for s, (a, e, h) in ARMS.items():
        u = hu.part(c, f"humero_{s}", f"arm_{s}1", 340, "deep", voxel=0.0052, k=0.004, sharp=35)
        hu.prism(u, a, e, 0.028, tip=0.06, base_tip=0.06)
        el = hu.part(c, f"codo_{s}", f"arm_{s}2", 120, "rock", voxel=0.0055, noise=((0.006, 30, 8),))
        el.ell(e, (0.038, 0.038, 0.042))
    f = hu.part(c, "garra_l", "arm_l2", 420, "ice", voxel=0.005, k=0.004, sharp=35)
    e, h = ARMS["l"][1], ARMS["l"][2]
    hu.prism(f, e, h, 0.027, tip=0.05, base_tip=0.05)
    for dx, dy in ((0.07, -0.06), (-0.03, -0.11), (0.01, 0.04)):
        hu.prism(f, h - (h - e) * 0.15, h + (dx, dy, -0.17), 0.016, tip=0.11, base_tip=0.03)
    sm = hu.part(c, "munon_r", "arm_r2", 220, "ice", voxel=0.0052, k=0.004, sharp=35)
    e, h = ARMS["r"][1], ARMS["r"][2]
    hu.prism(sm, e, e + (h - e) * 0.62, 0.032, tip=0.03, base_tip=0.06)
    big = hu.part(c, "astilla", "astilla", 560, "rime", voxel=0.0052, k=0.004, sharp=35)
    d = (h - e) / np.linalg.norm(h - e)
    hu.prism(big, e + (h - e) * 0.52, h + d * 0.30, 0.050, tip=0.30, base_tip=0.10)
    hu.prism(big, e + (h - e) * 0.60, h + d * 0.04 + (-0.08, 0, 0.03), 0.022, tip=0.10, base_tip=0.05, mat="ice")
    fr = []
    for s, (a, e, h) in ARMS.items():
        hu.spikes(fr, rng, f"codera{s}", f"arm_{s}2", e, (e - a) / np.linalg.norm(e - a) + v(0, 0.4, 0.5), 3, 0.15, 0.022, 0.02)
    for s, (a, k, f_, t_) in LEGS.items():
        hu.spikes(fr, rng, f"espolon{s}", f"leg_{s}2", k + (0, 0, 0.02), (k - a) * (1, 1, 0) * 2 + v(0, 0, 1), 3, 0.17, 0.024, 0.025)
    c.sheet(fr)
    # ---- élite: aureola de agujas largas y cuernos de hielo
    el = []
    for i, a in enumerate(np.linspace(-1.9, 1.9, 9)):
        d = v(math.sin(a), 0.10, math.cos(a))
        el.append(sdf.shard(f"elite:aureola{i}", CORE + d * 0.30 + (0, 0.10, 0), CORE + d * (0.66 if i % 2 == 0 else 0.54) + (0, 0.10, 0),
                            0.036, "chest", "ice", seg=5, seed=i))
    c.sheet(el)

    c.clips = lambda rig: hu.clips(rig, pose, c.ground, sueltos=("astilla",) + tuple(RAMOS))
    return c


def pose(name, t, x):
    """Camina pinchando el hielo de a una pata; quieta vibra como una campanilla."""
    P = hu.Pose()
    s, TAU = math.sin, math.tau
    feet = {k: LEGS[k][2].copy() for k in LEGS}
    off = v(0, 0, -0.02)
    hips, chest, head = [0, 0, 0], [0, 0, 0], [0, 0, 0]        # pitch, yaw, roll
    arms = dict(l=[[0, 0, 0], [0, 0, 0]], r=[[0, 0, 0], [0, 0, 0]])   # hombro, codo: pitch(<0 adelante-arriba), yaw, roll
    burst = 0.0                                                 # <0 racimos cerrados, >0 abiertos
    launch = v(0, 0, 0)
    f = lambda *k: float(arc(x, *k))

    def lift(leg, dy, dz, dx=0.0):
        feet[leg] = feet[leg] + (dx, dy, dz)
    if name == "idle":
        b = s(TAU * t)
        off = v(0.02 * b, 0.012 * s(TAU * t + 1.6), -0.02 + 0.014 * s(2 * TAU * t))
        chest = [0.03 * s(TAU * t + 1), 0.10 * s(TAU * t), 0.02 * b]
        head = [0.0, 0.22 * s(TAU * t - 0.9), 0.0]
        arms["l"] = [[0.05 * b, 0, 0], [-0.10 * s(TAU * t + 1), 0, 0]]
        arms["r"] = [[0.05 * s(TAU * t + 2), 0, 0], [-0.08 * s(TAU * t + 3), 0, 0]]
        burst = 0.04 * s(2 * TAU * t)
        tap = max(0.0, s(TAU * 3 * t)) * (t < 0.33)
        lift("f", -0.03 * tap, 0.08 * tap)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp, duty, hi = (0.27, 0.45, 0.22) if fast else (0.18, 0.67, 0.14)
        for leg, ph in (("f", 0.0), ("l", 0.33), ("r", 0.67)):
            dy, dz = bp.step(t + ph, duty, amp, hi)
            lift(leg, dy, dz)
        off = v(0.035 * s(TAU * t), 0, -0.06 + 0.035 * abs(s(TAU * 1.5 * t)))
        hips = [0.20 if fast else 0.07, 0.10 * s(TAU * t), 0.05 * s(TAU * t + 2)]
        chest = [0.12 if fast else 0.04, -0.20 * s(TAU * t), 0]
        head = [-0.22 if fast else -0.05, 0.10 * s(TAU * t), 0]
        arms["l"] = [[(0.7 if fast else 0.1) + 0.20 * s(TAU * t), 0, -0.1], [-0.2 * s(TAU * t + 1), 0, 0]]
        arms["r"] = [[(0.7 if fast else 0.1) - 0.20 * s(TAU * t), 0, 0.1], [-0.2 * s(TAU * t + 4), 0, 0]]
    elif name in ("attack_a", "attack_b", "attack_c", "cast"):
        back = f((0, 0), (0.55, 0.85), (0.8, 1), (0.9, 1), (1.0, 0), (1.45, 0))
        go = f((0, 0), (0.88, 0), (1.0, 1), (1.18, 1), (1.45, 0))
        side = "l" if name == "attack_c" else "r"
        sg = 1 if side == "l" else -1
        # el brazo sube y se arma atrás; en el impacto apunta recto al frente
        arms[side] = [[0.85 * back - 1.30 * go, sg * 0.20 * back - sg * 0.12 * go, sg * 0.50 * back],
                      [-1.60 * back - 0.05 * go, 0, 0]]
        other = "r" if side == "l" else "l"
        arms[other] = [[-0.9 * back + 0.5 * go, 0, 0], [-0.4 * back, 0, 0]]
        chest = [-0.14 * back + 0.20 * go, sg * 0.55 * back - sg * 0.40 * go, 0]
        head = [0.05 * go, -sg * 0.40 * back + sg * 0.30 * go, 0]
        off = v(0, 0.08 * back - 0.14 * go, -0.02 - 0.07 * back - 0.03 * go)
        lift("f", -0.14 * go, 0.14 * s(math.pi * min(1, max(0, (x - 0.82) / 0.2))))
        if side == "r":     # la astilla sale disparada y vuelve a crecer
            out = f((0, 0), (0.95, 0), (1.04, 1), (1.12, 0), (1.45, 0))
            launch = v(0, 0, 0) + out * (ARMS["r"][2] - ARMS["r"][1]) / np.linalg.norm(ARMS["r"][2] - ARMS["r"][1]) * 0.75
        burst = -0.10 * back + 0.12 * go
    elif name == "cast_big":                                    # se encoge y estalla en púas
        k = f((0, 0), (0.7, 1), (0.9, 1.08), (1.0, 0), (1.45, 0))
        b = f((0, 0), (0.9, 0), (1.0, 1), (1.18, 0.9), (1.45, 0))
        shake = s(x * 70) * k * f((0, 0), (0.4, 0), (0.85, 1), (1.45, 1))
        off = v(0.012 * shake, 0, -0.02 - 0.34 * k + 0.12 * b)
        chest = [0.30 * k - 0.15 * b, 0, 0.05 * shake]
        head = [0.25 * k - 0.2 * b, 0, 0]
        for sd, sg in (("l", 1), ("r", -1)):
            arms[sd] = [[-0.5 * k - 0.3 * b, 0, sg * 0.35 * k - sg * 1.15 * b], [-1.5 * k + 0.1 * b, 0, -sg * 0.5 * k]]
        burst = -0.55 * k + 1.0 * b
        for leg in LEGS:
            d = LEGS[leg][2] * (1, 1, 0)
            lift(leg, 0.22 * d[1] * b, 0, 0.22 * d[0] * b)
    elif name in ("summon", "taunt"):
        up = float(arc(t, (0, 0), (0.25, 1), (0.8, 1), (1, 0)))
        ring = s(TAU * 5 * t) * up
        off = v(0, 0, -0.02 + 0.07 * up)
        chest = [-0.18 * up, 0.25 * s(TAU * 2 * t) * up, 0.04 * ring]
        head = [-0.20 * up, 0, 0.35 * s(TAU * 2 * t) * up]
        for sd, sg in (("l", 1), ("r", -1)):
            arms[sd] = [[-1.7 * up, 0, -sg * 0.45 * up], [-0.7 * up + 0.3 * ring * sg, 0, 0]]
        burst = 0.35 * up + 0.12 * ring
        tap = max(0.0, s(TAU * 4 * t)) * up
        lift("f", -0.06 * tap, 0.20 * tap)
    elif name == "hit":
        k = float(arc(t, (0, 0), (0.3, 1), (1, 0)))
        off = v(0, 0.11 * k, -0.02 - 0.06 * k)
        chest, head = [-0.30 * k, 0.25 * k, 0.12 * k], [-0.25 * k, -0.4 * k, 0]
        arms["l"] = [[0.5 * k, 0, -0.5 * k], [-0.4 * k, 0, 0]]
        arms["r"] = [[0.4 * k, 0, 0.5 * k], [-0.3 * k, 0, 0]]
        burst = 0.3 * k
    elif name == "stagger":
        k = float(arc(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        off = v(0.11 * k * s(t * 8), 0.10 * k, -0.02 - 0.18 * k)
        chest, head = [0.3 * k, 0.3 * k * s(t * 7), 0.25 * k * s(t * 10)], [0.3 * k, 0.5 * k * s(t * 12), 0]
        arms["l"] = [[0.3 * k, 0, -0.6 * k * s(t * 9)], [-0.6 * k, 0, 0]]
        arms["r"] = [[0.3 * k, 0, 0.6 * k * s(t * 9)], [-0.6 * k, 0, 0]]
        lift("l", 0.06 * k, 0.08 * k * max(0, s(t * 9)), 0.08 * k)
    elif name == "block":
        k = min(1.0, t * 2.2)
        off = v(0, 0.04 * k, -0.02 - 0.20 * k)
        chest = [0.18 * k, 0, 0]
        arms["l"] = [[-1.0 * k, -1.0 * k, 0], [-1.1 * k, 0, 0]]
        arms["r"] = [[-0.8 * k, 1.0 * k, 0], [-1.2 * k, 0, 0]]
        burst = -0.35 * k
    elif name == "dodge":
        k = float(arc(t, (0, 0), (0.45, 1), (1, 0)))
        off = v(0.08 * k, 0.16 * k, -0.02 + 0.10 * k)
        chest = [-0.25 * k, 0.3 * k, 0]
        for leg in LEGS:
            lift(leg, 0.14 * k, 0.20 * k)
    elif name == "death":                                       # se le quiebran las patas y el racimo se desarma
        k = f((0, 0), (0.45, 0.5), (1.1, 1), (1.7, 1))
        w = f((0, 0), (0.6, 0), (1.25, 1), (1.33, 0.95), (1.45, 1), (1.7, 1))
        off = v(0.05 * w, -0.08 * w, -0.02 - 0.62 * k)
        hips = [0.35 * w, 0, 0.45 * w]
        chest = [0.55 * w, 0.2 * w, 0.35 * w]
        head = [0.4 * w, 0, 0]
        for sd, sg in (("l", 1), ("r", -1)):
            arms[sd] = [[-0.7 * w, 0, -sg * 0.9 * w], [0.4 * w, 0, 0]]
        for leg in LEGS:
            d = LEGS[leg][2] * (1, 1, 0)
            lift(leg, 0.75 * d[1] * k, 0, 0.75 * d[0] * k)
        burst = 0.9 * w
    elif name == "spawn":                                       # brota plegada del nevero y abre las agujas
        k = f((0, 0), (1.0, 1), (1.7, 1))
        g = f((0, 0), (0.85, 0), (1.3, 1.15), (1.55, 1), (1.7, 1))
        base = pose("idle", 0.0, 0.0)
        P = base
        P.root_off = v(0, 0, -1.75 * (1 - k))
        for n in RAMOS:
            P.move[n] = -(1 - g) * RAMOS[n] / np.linalg.norm(RAMOS[n]) * 0.12
        for sd, sg in (("l", 1), ("r", -1)):
            P.turn(f"arm_{sd}1", E(-0.6 * (1 - g), 0, sg * 0.55 * (1 - g)))
            P.turn(f"arm_{sd}2", E(-1.6 * (1 - g)))
        P.turn("hips", E(0, 2.2 * (1 - k)))
        for leg in LEGS:      # las puntas juntas mientras está plegada
            up, low, end = f"leg_{leg}1", f"leg_{leg}2", f"leg_{leg}3"
            tgt = P.ik[up][2] - LEGS[leg][2] * (0.7 * (1 - g), 0.7 * (1 - g), 0)
            P.ik[up] = (low, end, tgt + P.root_off)
        return P
    P.off = off
    P.local["hips"] = E(*hips)
    P.local["chest"] = E(*chest)
    P.local["head"] = E(*head)
    for sd in "lr":
        P.local[f"arm_{sd}1"] = E(*arms[sd][0])
        P.local[f"arm_{sd}2"] = E(*arms[sd][1])
    for leg in LEGS:
        P.ik[f"leg_{leg}1"] = (f"leg_{leg}2", f"leg_{leg}3", feet[leg])
    P.move["astilla"] = launch
    for n, d in RAMOS.items():
        d = d / np.linalg.norm(d)
        axis = np.cross(d, (0, -1, 0))
        P.move[n] = d * 0.20 * max(burst, 0) - d * 0.09 * max(-burst, 0)
        P.local[n] = hu.Ry(0.18 * burst * np.sign(d[0])) @ hu.Rx(-0.15 * burst * (d[2] > 0.5))
    return P
