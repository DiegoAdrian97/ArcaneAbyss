"""Mantarraya de la ventisca: manta voladora de alas anchas que ondulan sobre una cadena de huesos, cola larga con púa y
branquias que brillan. attack_b: sube y pasa en picada; attack_a: levanta las alas y da el aletazo."""
import math

import numpy as np

import hielo_util as hu
import sdf
from hielo_util import E, Rx, Ry, Rz, arc, v

H = 1.18                                         # altura de vuelo
JX = (0.16, 0.54, 0.92)                          # articulaciones del ala
TAIL = [v(0, y, z) for y, z in ((0.42, H), (0.66, H - 0.01), (0.91, H - 0.04), (1.15, H - 0.08), (1.38, H - 0.11), (1.60, H - 0.12))]
# planta del ala: envergadura u -> borde de ataque, borde de fuga, altura
U = (0.0, 0.2, 0.45, 0.7, 0.88, 1.0)
LE = (-0.46, -0.44, -0.29, -0.10, 0.08, 0.26)
TE = (0.50, 0.38, 0.27, 0.25, 0.27, 0.30)
X0, X1 = 0.10, 1.34


def wing_x(u):
    return X0 + (X1 - X0) * u


def wing(u, w, side):
    """Punto del ala: w 0 borde de ataque -> 1 borde de fuga; side +1 lomo, -1 panza."""
    le, te = np.interp(u, U, LE), np.interp(u, U, TE)
    y = le + (te - le) * w
    thick = (0.125 * (1 - u) ** 1.4 + 0.010) * math.sin(math.pi * min(1, w) ** 0.55) ** 0.8
    z = H + 0.055 * math.sin(math.pi * u * 0.9) - 0.02 * u + side * thick * (0.62 if side > 0 else 0.38)
    return v(wing_x(u), y, z)


def B_():
    B = {"root": (None, (0, 0, 0), (0, 0, 0.12)), "hips": ("root", (0, 0.20, H), (0, 0.42, H)),
         "chest": ("hips", (0, -0.02, H), (0, -0.30, H)), "head": ("chest", (0, -0.32, H), (0, -0.55, H))}
    for s, x in (("l", 1), ("r", -1)):
        par = "chest"
        for i in range(3):
            a, b = JX[i], (JX + (X1,))[i + 1]
            B[f"ala_{s}{i + 1}"] = (par, (x * a, -0.05, H), (x * b, -0.05, H))
            par = f"ala_{s}{i + 1}"
        B[f"borde_{s}1"] = (f"ala_{s}1", (x * 0.36, 0.14, H), (x * 0.36, 0.36, H))
        B[f"borde_{s}2"] = (f"ala_{s}2", (x * 0.72, 0.10, H), (x * 0.72, 0.28, H))
        B[f"lobulo_{s}"] = ("head", (x * 0.13, -0.48, H - 0.01), (x * 0.12, -0.70, H - 0.06))
    for i in range(5):
        B[f"tail{i + 1}"] = (f"tail{i}" if i else "hips", tuple(TAIL[i]), tuple(TAIL[i + 1]))
    return B


def weights(u, w, s):
    x = wing_x(u)
    W = {}
    joints = ("chest",) + tuple(f"ala_{s}{i}" for i in (1, 2, 3))
    k = [float(sdf.smooth(j - 0.11, j + 0.11, x)) for j in JX]
    W[joints[0]] = 1 - k[0]
    W[joints[1]] = k[0] * (1 - k[1])
    W[joints[2]] = k[0] * k[1] * (1 - k[2])
    W[joints[3]] = k[0] * k[1] * k[2]
    back = float(sdf.smooth(0.5, 1.0, w))
    for name, lo, hi in ((f"borde_{s}1", 0.12, 0.48), (f"borde_{s}2", 0.48, 0.80)):
        q = back * float(sdf.smooth(lo - 0.1, lo + 0.08, u) * sdf.smooth(hi + 0.1, hi - 0.08, u)) * 0.85
        W = {n: a * (1 - q) for n, a in W.items()}
        W[name] = W.get(name, 0) + q
    return {n: a for n, a in W.items() if a > 0.002}


def membrane(name, x, side, mat, nu=24, nv=12):
    s = "l" if x > 0 else "r"
    V, W, edge = [], [], []
    for j in range(nv + 1):
        for i in range(nu + 1):
            u = i / nu
            w = 0.5 - 0.5 * math.cos(math.pi * j / nv)
            if j == nv:                                   # ruedo en picos
                w = 1.0 + (0.09 if i % 3 == 0 else -0.02) * min(1, u * 4) * (i < nu)
            p = wing(u, w, side)
            V.append(p * (x, 1, 1))
            W.append(weights(u, w, s))
            edge.append((1 - min(1, w)) * 0.4)
    n = nu + 1
    F = []
    for j in range(nv):
        for i in range(nu):
            a = j * n + i
            f = (a, a + 1, a + n + 1, a + n)
            F.append(f if x * side > 0 else f[::-1])
    return sdf.Sheet(name, V, F, W, mat, edge=edge)


def build(cid="mantarraya_ventisca"):
    c = hu.creature(cid, emis=5.0)
    c.bones = B_()
    c.hands = ("ala_r3", "ala_l3")
    c.mouth, c.centre = (0, -0.66, H - 0.03), (0, 0, H)
    pale = "8fb8d0"
    c.mats = hu.mats(
        back=dict(c="24395c", c2="16233c", c2s=6.0, kind="hide", rough=0.45, bump=0.9, hi=0.8, cav=0.6,
                  patch=[((sx * 0.45, -0.12, H + 0.07), (0.24, 0.10, 0.3), pale) for sx in (-1, 1)] +
                  [((sx * 0.80, 0.08, H + 0.05), (0.19, 0.055, 0.3), pale) for sx in (-1, 1)] +
                  [((sx * 1.10, 0.20, H + 0.02), (0.11, 0.04, 0.3), pale) for sx in (-1, 1)]),
        belly=dict(c="d4e2e8", c2="98b4c6", c2s=9.0, kind="hide", rough=0.55, bump=0.7, cav=0.5),
        flesh=dict(c="3a5274", c2="223450", kind="hide", rough=0.4, hi=0.85),
        bone=dict(c="d8d4c4", c2="a29c8a", kind="bone", rough=0.55, hi=0.9, frost=0.3),
        barb=dict(c="eef8fc", c2="9ccbe0", rough=0.2, hi=1.0, cav=0.4))
    rng = np.random.default_rng(17)

    sheets = []
    for x in (1, -1):
        sheets += [membrane(f"ala_top{x}", x, 1, "back"), membrane(f"ala_bajo{x}", x, -1, "belly")]
    c.sheet(sheets)

    # ---- cuerpo: huso ancho y chato
    b = c.body("cuerpo", 0.0072, 1650, "flesh", bone="chest", k=0.06, blend=0.05, noise=((0.003, 30, 1),))
    b.ell((0, -0.14, H + 0.015), (0.23, 0.30, 0.125), bone="chest")
    b.ell((0, 0.16, H + 0.01), (0.17, 0.26, 0.095), bone="hips")
    b.cap((0, 0.28, H), tuple(TAIL[1]), 0.075, 0.040, bone="hips")
    hd = hu.part(c, "cabeza", "head", 750, "flesh", voxel=0.0058, k=0.03)
    hd.ell((0, -0.40, H + 0.01), (0.185, 0.14, 0.088))
    for x in (-1, 1):
        hd.ell((x * 0.155, -0.43, H + 0.03), (0.048, 0.052, 0.040))            # órbitas salidas
        hd.cap((x * 0.07, -0.44, H + 0.072), (x * 0.18, -0.40, H + 0.075), 0.022, 0.014, mat="bone")
    hd.ell((0, -0.53, H - 0.022), (0.105, 0.075, 0.032), sub=True, k=0.01, mat="dark")
    for x, s in ((1, "l"), (-1, "r")):
        ey = hu.part(c, f"ojo_{s}", "head", 90, "glow", voxel=0.0035, k=0.001, noise=())
        ey.ell((x * 0.175, -0.462, H + 0.036), (0.027, 0.022, 0.020), (0, 0, x * 40))
        lb = hu.part(c, f"lobulo_{s}", f"lobulo_{s}", 260, "back", voxel=0.0055, k=0.02)
        lb.limb([(x * 0.125, -0.46, H - 0.005), (x * 0.145, -0.60, H - 0.02), (x * 0.11, -0.71, H - 0.06), (x * 0.06, -0.70, H - 0.09)],
                [0.048, 0.038, 0.024, 0.008], squash=(0.6, 1, 1.15))

    # ---- cadena de huesos: cuentas sobre el borde de ataque de cada ala y vértebras por el lomo
    for x, s in ((1, "l"), (-1, "r")):
        for seg, (a, bb) in enumerate(((0.07, 0.34), (0.34, 0.65), (0.65, 0.99))):
            p = hu.part(c, f"cadena_{s}{seg + 1}", f"ala_{s}{seg + 1}", 420, "bone", voxel=0.0058, k=0.006, noise=((0.0015, 60, 3),))
            pts = []
            for i in range(5):
                u = a + (bb - a) * i / 4
                q = wing(u, 0.045, 1) * (x, 1, 1) + (0, 0, 0.012 * (1 - u))
                r = 0.040 * (1 - u) + 0.013
                if i < 4:
                    u2 = a + (bb - a) * (i + 0.5) / 4
                    q2 = wing(u2, 0.045, 1) * (x, 1, 1) + (0, 0, 0.012 * (1 - u2))
                    p.ell(q2, (r * 1.05, r * 0.95, r * 0.8))
                    p.cap(q2, q2 + (x * 0.012, 0.06 * (1 - u) + 0.02, 0.028 * (1 - u)), r * 0.45, 0.004)
                pts.append(q)
            p.limb(pts, [0.026 * (1 - a) + 0.008] * 4 + [0.022 * (1 - bb) + 0.007])
    for i, (y, bone) in enumerate(((-0.28, "chest"), (-0.14, "chest"), (0.01, "chest"), (0.16, "hips"), (0.30, "hips"))):
        z = H + (0.138, 0.148, 0.132, 0.10, 0.072)[i]
        p = hu.part(c, f"vertebra{i}", bone, 110, "bone", voxel=0.0058, k=0.008)
        p.ell((0, y, z - 0.004), (0.045 - i * 0.003, 0.040, 0.024))
        p.cap((0, y, z), (0, y + 0.07, z + 0.055 - i * 0.006), 0.016, 0.003)
    for i in range(5):                                    # cola: un hueso, una vértebra
        a, bb = TAIL[i], TAIL[i + 1]
        r = 0.040 - 0.0065 * i
        p = hu.part(c, f"cola{i + 1}", f"tail{i + 1}", 230, "flesh", voxel=0.0052, k=0.01)
        p.cap(a, bb, r, r - 0.0065)
        p.ell((a + bb) / 2 + (0, 0, r * 0.5), (r * 1.25, 0.05, r * 0.9), mat="bone")
        p.cap((a + bb) / 2 + (0, 0, r), (a + bb) / 2 + (0, 0.085, r * 2.6), r * 0.45, 0.003, mat="bone")
    tip = TAIL[5]
    fx = [sdf.shard("pua", tip + (0, -0.06, 0), tip + (0, 0.34, 0.02), 0.042, "tail5", "barb", seg=4, seed=3)]
    for x in (-1, 1):
        fx.append(sdf.shard(f"diente{x}", tip + (0, 0.02, 0), tip + (x * 0.11, -0.05, 0.01), 0.024, "tail5", "barb", seg=4, seed=x + 5))
    # ---- branquias: tajos que brillan, por el lomo y por la panza
    for x, s in ((1, "l"), (-1, "r")):
        for i in range(4):
            y = -0.20 + 0.085 * i
            for side, tag in ((1, "t"), (-1, "b")):
                pts = []
                for k in range(5):
                    u = (0.16 if side > 0 else 0.07) + 0.15 * k / 4 + 0.012 * i
                    yy = y + 0.05 * (k / 4) ** 2
                    le, te = np.interp(u, U, LE), np.interp(u, U, TE)
                    pts.append((wing(u, (yy - le) / (te - le), side) + (0, 0, side * 0.006)) * (x, 1, 1))
                fx.append(sdf.tube(f"branquia_{tag}{s}{i}", pts, [0.003, 0.011, 0.013, 0.010, 0.003],
                                   [max(weights((abs(q[0]) - X0) / (X1 - X0), 0.3, s).items(), key=lambda a: a[1])[0] for q in pts], "glow", seg=5))
    # ---- hielo: carámbanos en las puntas y bajo el borde de fuga
    for x, s in ((1, "l"), (-1, "r")):
        for u, L in ((0.22, 0.12), (0.36, 0.09), (0.52, 0.11), (0.66, 0.08), (0.80, 0.09)):
            p = wing(u, 0.97, -1) * (x, 1, 1)
            hu.spikes(fx, rng, f"fleco{s}", max(weights(u, 1.0, s).items(), key=lambda a: a[1])[0], p, (x * 0.2, 0.8, -0.6), 2, L, 0.016, 0.02)
        hu.spikes(fx, rng, f"puntera{s}", f"ala_{s}3", wing(0.98, 0.5, 1) * (x, 1, 1), (x, 0.55, 0), 2, 0.13, 0.022, 0.015)
    c.sheet(fx)

    # ---- élite: velas de hielo en el lomo y cuernos largos
    el = []
    for x, s in ((1, "l"), (-1, "r")):
        for u, L in ((0.12, 0.34), (0.27, 0.27), (0.42, 0.20)):
            p = wing(u, 0.22, 1) * (x, 1, 1)
            hu.spikes(el, rng, "elite:vela", f"ala_{s}1", p, (x * 0.35, 0.45, 1), 1, L, 0.045, 0.0, jit=0.1)
        el.append(sdf.tube(f"elite:asta{s}", [(x * 0.14, -0.42, H + 0.08), (x * 0.30, -0.56, H + 0.17), (x * 0.33, -0.76, H + 0.17)],
                           [0.032, 0.020, 0.002], "head", "barb", seg=6))
    c.sheet(el)

    c.clips = lambda rig: hu.clips(rig, pose, c.ground)
    return c


def pose(name, t, x):
    """Nunca se apoya: cada aleteo corre de la raíz a la punta como una ola, y la cola lo sigue tarde."""
    P = hu.Pose()
    s, TAU = math.sin, math.tau
    f = lambda *k: float(arc(x, *k))
    off = v(0, 0, 0)
    pitch = roll = yaw = 0.0
    flap = [0.0, 0.0, 0.0]                        # >0 ala arriba, por tramo (se acumula)
    sweep = [0.0, 0.0, 0.0]                       # >0 hacia atrás
    twist = 0.0                                   # >0 borde de ataque abajo
    rear, side_flap = 0.0, dict(l=0.0, r=0.0)
    tail_p, tail_y = [0.0] * 5, [0.0] * 5        # pitch>0 sube la punta
    curl, head = 0.0, [0.0, 0.0]

    def wave(ph, amp, lag=0.85):
        return [amp[i] * s(ph - lag * i) for i in range(3)]
    for i in range(5):
        tail_y[i] = 0.06 * s(TAU * t - 0.8 * i)
        tail_p[i] = 0.035 * s(TAU * t - 0.8 * i + 1.2)
    if name == "idle":
        flap = wave(TAU * t, (0.20, 0.22, 0.26))
        rear = 0.18 * s(TAU * t - 2.0)
        off = v(0, 0, -0.06 * s(TAU * t))
        head = [0.04 * s(TAU * t + 1), 0.08 * s(TAU * t)]
        curl = 0.15 * s(TAU * t)
    elif name in ("walk", "run"):
        fast = name == "run"
        k = 1.35 if fast else 1.0
        flap = wave(TAU * t, (0.34 * k, 0.30 * k, 0.34 * k))
        rear = 0.25 * s(TAU * t - 2.4)
        off = v(0, 0, -0.09 * k * s(TAU * t))
        pitch = (0.20 if fast else 0.08) + 0.05 * s(TAU * t + 1.2)
        sweep = [0.10, 0.12, 0.16] if fast else [0.02, 0.04, 0.06]
        for i in range(5):
            tail_p[i] = 0.06 * s(TAU * t - 0.9 * i + 1.0) - (0.02 if fast else 0)
            tail_y[i] = 0.02 * s(TAU * t - 0.8 * i)
        curl = 0.25 * s(TAU * t)
    elif name in ("attack_b", "attack_c"):                       # sube, se recorta contra el cielo y cae en picada
        up = f((0, 0), (0.6, 0.9), (0.8, 1), (0.88, 1), (1.02, 0), (1.45, 0))
        dive = f((0, 0), (0.82, 0), (1.0, 1), (1.14, 0.9), (1.45, 0))
        off = v(0, 0.22 * up - 0.45 * dive, 0.34 * up - 0.62 * dive)
        pitch = -0.45 * up + 0.50 * dive
        flap = [0.50 * up + 0.10 * dive, 0.30 * up + 0.14 * dive, 0.25 * up + 0.20 * dive]
        sweep = [0.05 * up + 0.35 * dive, 0.30 * dive, 0.35 * dive]
        twist = -0.15 * up + 0.2 * dive
        rear = 0.3 * up - 0.3 * dive
        roll = 0.45 * dive if name == "attack_c" else 0.0
        for i in range(5):
            tail_p[i] = -0.13 * up + 0.09 * dive
        curl = -0.3 * up + 0.5 * dive
    elif name == "attack_a":                                     # aletazo: las dos alas arriba y cierran adelante
        up = f((0, 0), (0.55, 0.9), (0.8, 1), (0.9, 0.95), (1.0, 0), (1.45, 0))
        hit = f((0, 0), (0.9, 0), (1.0, 1), (1.16, 1), (1.45, 0))
        flap = [0.62 * up - 0.28 * hit, 0.42 * up - 0.30 * hit, 0.35 * up - 0.34 * hit]
        sweep = [0.20 * up - 0.38 * hit, 0.10 * up - 0.34 * hit, -0.30 * hit]
        twist = -0.22 * up + 0.30 * hit
        off = v(0, 0.14 * up - 0.24 * hit, 0.12 * up - 0.14 * hit)
        pitch = -0.30 * up + 0.22 * hit
        rear = 0.4 * up - 0.4 * hit
        curl = -0.4 * up + 0.7 * hit
        for i in range(5):
            tail_p[i] = -0.07 * up + 0.12 * hit
    elif name in ("cast", "summon"):                             # ahueca las alas y junta la ventisca en la boca
        k = f((0, 0), (0.6, 1), (0.85, 1), (1.45, 0))
        go = f((0, 0), (0.86, 0), (1.0, 1), (1.18, 0.9), (1.45, 0))
        quiver = s(x * 40) * k * 0.05
        flap = [0.20 * k - 0.15 * go + quiver, 0.34 * k - 0.30 * go, 0.40 * k - 0.45 * go + quiver]
        sweep = [-0.22 * k, -0.34 * k + 0.20 * go, -0.40 * k + 0.30 * go]
        pitch = -0.28 * k + 0.42 * go
        off = v(0, 0.10 * k - 0.14 * go, 0.08 * k)
        curl = 0.8 * k - 0.4 * go
        for i in range(5):
            tail_p[i] = 0.16 * k - 0.1 * go
    elif name == "cast_big":                                     # se envuelve en sus alas y las abre de golpe
        k = f((0, 0), (0.7, 1), (0.88, 1.06), (1.0, 0), (1.45, 0))
        go = f((0, 0), (0.88, 0), (1.01, 1), (1.2, 0.9), (1.45, 0))
        flap = [-0.45 * k + 0.30 * go, -0.60 * k + 0.20 * go, -0.70 * k + 0.20 * go]
        sweep = [-0.20 * k + 0.05 * go, -0.30 * k, -0.35 * k]
        off = v(0, 0, 0.22 * k + 0.10 * go)
        pitch = 0.30 * k - 0.35 * go
        rear = -0.4 * k + 0.3 * go
        curl = k - go
        for i in range(5):
            tail_p[i] = -0.18 * k + 0.12 * go
    elif name == "taunt":                                        # tonel lento y coletazo
        k = float(arc(t, (0, 0), (0.2, 1), (0.75, 1), (1, 0)))
        roll = math.tau * float(arc(t, (0, 0), (0.2, 0), (0.72, 1), (1, 1)))
        off = v(0, 0, 0.18 * k)
        flap = wave(TAU * 2 * t, (0.22 * k, 0.25 * k, 0.30 * k))
        for i in range(5):
            tail_p[i] = 0.22 * k * s(TAU * 2 * t - 0.6 * i)
    elif name == "hit":
        k = float(arc(t, (0, 0), (0.3, 1), (1, 0)))
        off = v(0, 0.16 * k, -0.06 * k)
        pitch, roll = -0.35 * k, 0.25 * k
        flap = [0.20 * k, 0.28 * k, 0.40 * k]
        sweep = [0.12 * k] * 3
        curl = -0.5 * k
    elif name == "stagger":
        k = float(arc(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        off = v(0.14 * k * s(t * 7), 0.12 * k, -0.30 * k)
        roll, pitch, yaw = 0.55 * k * s(t * 9), 0.2 * k, 0.3 * k * s(t * 5)
        flap = [0.2 * k * s(t * 14), 0.3 * k * s(t * 14 - 1), 0.4 * k * s(t * 14 - 2)]
        side_flap = dict(l=0.25 * k, r=-0.35 * k)
    elif name == "block":                                        # las alas como escudo delante de la cara
        k = min(1.0, t * 2.2)
        flap = [0.45 * k, 0.55 * k, 0.45 * k]
        sweep = [-0.45 * k, -0.45 * k, -0.35 * k]
        twist, pitch = 0.3 * k, -0.45 * k
        curl = 0.6 * k
    elif name == "dodge":
        k = float(arc(t, (0, 0), (0.45, 1), (1, 0)))
        off = v(0.40 * k, 0.10 * k, 0.05 * k)
        roll = -0.9 * k
        flap = [0.25 * k] * 3
        sweep = [0.15 * k] * 3
    elif name == "death":                                        # pierde sustentación, cae de panza y queda aplastada
        k = f((0, 0), (0.35, 1), (0.7, 0), (1.7, 0))
        fall = f((0, 0), (0.4, 0), (1.05, 1), (1.7, 1))
        flop = max(0.0, s(x * 16)) * f((0, 0), (1.0, 0), (1.1, 1), (1.6, 0), (1.7, 0))
        off = v(0, 0, 0.14 * k)
        roll = 0.10 * fall
        pitch = -0.3 * k + 0.02 * fall
        flap = [0.45 * k - 0.04 * fall + 0.06 * flop, 0.35 * k + 0.02 * fall + 0.10 * flop, 0.30 * k + 0.02 * fall + 0.15 * flop]
        sweep = [0.10 * fall, 0.16 * fall, 0.22 * fall]
        curl = -0.6 * fall
        for i in range(5):
            tail_p[i] = 0.02 * fall * (i < 2)
            tail_y[i] = 0.14 * fall
    elif name == "spawn":                                        # brota del suelo enrollada y se despliega
        k = f((0, 0), (1.05, 1), (1.7, 1))
        g = f((0, 0), (0.8, 0), (1.35, 1), (1.7, 1))
        P = pose("idle", 0.0, 0.0)
        P.root_off = v(0, 0, -2.0 * (1 - k))
        P.turn("hips", E(-0.7 * (1 - g), 3.0 * (1 - g), 0))
        for sd, sx in (("l", 1), ("r", -1)):
            for i in range(3):
                P.turn(f"ala_{sd}{i + 1}", Ry(-sx * (0.75, 0.7, 0.8)[i] * (1 - g)))
        return P
    P.off = off
    P.local["hips"] = Rz(yaw) @ Ry(roll) @ Rx(pitch)
    P.local["head"] = Rx(head[0]) @ Rz(head[1])
    for sd, sx in (("l", 1), ("r", -1)):
        for i in range(3):
            P.local[f"ala_{sd}{i + 1}"] = Rz(sx * sweep[i]) @ Ry(-sx * (flap[i] + (side_flap[sd] if i == 0 else 0))) @ Rx(twist * (0.5 if i else 1))
        P.local[f"borde_{sd}1"] = Rx(rear)
        P.local[f"borde_{sd}2"] = Rx(rear * 0.8)
        P.local[f"lobulo_{sd}"] = Rz(-sx * 0.35 * curl) @ Rx(-0.3 * curl)
    for i in range(5):
        P.local[f"tail{i + 1}"] = Rz(tail_y[i]) @ Rx(tail_p[i])
    return P
