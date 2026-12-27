"""Grifo: cabeza, pecho y manos de águila; cuerpo, patas traseras y cola de león. Alas de plumas sueltas:
cada remera tiene su hueso, así el ala se pliega pegada al flanco sin cruzar el cuerpo ni la silla."""
import math

import numpy as np
from mathutils import Matrix, Quaternion

import monturas as M
import sdf
from anims import kf
from quad import Rx, Ry

POSES = [("walk", 0.2, 90), ("run", 0.35, 90), ("fly", 0.0, 30), ("fly", 0.5, 30)]
TAU, V = math.tau, M.V
SEAT = (-0.04, 1.665)
SH, EL, WR, HD = V(0.28, -0.50, 1.62), V(0.92, -0.34, 1.74), V(1.82, -0.62, 1.80), V(2.68, -0.44, 1.80)
ARM = (("wing1", SH, EL), ("wing2", EL, WR), ("wing3", WR, HD))
UP = V(0, 0, 1)
unit = lambda v: V(*v) / np.linalg.norm(v)


def frame(d, n):
    x = unit(d)
    z = V(*n) - x * (x @ V(*n))
    z /= np.linalg.norm(z)
    return np.stack([x, np.cross(z, x), z], 1)


def remiges():
    """(hueso, padre, base, dirección, largo, ancho, capa z, material, caída plegada)."""
    out = []
    for i in range(11):  # primarias: abren en abanico sobre la mano
        t = i / 10
        a = math.radians(78 - 76 * t ** 0.9)
        base = WR + (HD - WR) * (0.06 + 0.94 * t)
        length = 1.12 + 0.36 * math.sin(math.pi * min(1, t * 0.85)) - 0.12 * (i == 10)
        out.append((f"prim{i}", "wing3", base, V(math.cos(a), math.sin(a), 0), length, 0.215, -0.030 + 0.004 * t,
                    "primary", 0.10 + 0.05 * (1 - t)))
    for i in range(11):  # secundarias sobre el antebrazo
        t = i / 10
        base = EL + (WR - EL) * t
        a = math.radians(94 - 14 * t)
        out.append((f"sec{i}", "wing2", base, V(math.cos(a), math.sin(a), 0), 0.95 + 0.14 * t, 0.215, -0.012 - 0.004 * t,
                    "secondary", 0.17 - 0.05 * t))
    for i in range(6):   # terciarias sobre el húmero
        t = i / 6
        base = SH + (EL - SH) * (0.18 + 0.82 * t)
        a = math.radians(108 - 13 * t)
        out.append((f"tert{i}", "wing1", base, V(math.cos(a), math.sin(a), 0), 0.56 + 0.30 * t, 0.20, 0.002 + 0.002 * t,
                    "covert", 0.30 - 0.08 * t))
    return out


def feather(c, name, base, d, n, length, width, mat, bone, rows=(0, 0.14, 0.45, 0.76, 0.93, 1.0)):
    """Pluma: lámina de dos hileras con raquis levantado, punta redondeada."""
    d = unit(d)
    n = unit(V(*n) - d * (d @ V(*n)))
    side = np.cross(n, d)
    Vs, edge = [], []
    for t in rows:
        w = width / 2 * (0.45 + 0.55 * min(1, t * 4)) * math.sqrt(max(1 - max(0, (t - 0.55) / 0.45) ** 2, 0.02))
        p = V(*base) + d * length * t
        lift = n * (0.10 * w + 0.015 * length * math.sin(math.pi * t))
        Vs += [p - side * w * 0.85, p + lift, p + side * w * 1.15]
        edge += [1.0, 0.0, 1.0]
    F = []
    for k in range(len(rows) - 1):
        a = 3 * k
        F += [(a, a + 3, a + 4, a + 1), (a + 1, a + 4, a + 5, a + 2)]
    W = bone if isinstance(bone, dict) else {bone: 1.0}
    c.sheet(sdf.Sheet(name, Vs, F, [W] * len(Vs), mat, edge=edge))


def wings(c, B):
    rem = remiges()
    for s, x in (("l", 1), ("r", -1)):
        m = V(x, 1, 1)
        par = "chest"
        for n, a, b in ARM:
            B[f"{n}_{s}"] = (par, a * m, b * m)
            par = f"{n}_{s}"
        for nm, parent, base, d, length, *_ in rem:
            B[f"{nm}_{s}"] = (f"{parent}_{s}", base * m, (base + d * length) * m)
        arm = c.body(f"wingarm{s}", 0.011, 520, "covert", bone=f"wing1_{s}", k=0.035, blend=0.045)
        arm.cap(SH * m, EL * m, 0.105, 0.058, bone=f"wing1_{s}", squash=(1, 1, 0.65))
        arm.cap(EL * m, WR * m, 0.060, 0.040, bone=f"wing2_{s}", squash=(1, 1, 0.65))
        arm.cap(WR * m, HD * m, 0.040, 0.018, bone=f"wing3_{s}", squash=(1, 1, 0.65))
        for nm, parent, base, d, length, width, layer, mat, _ in rem:
            bone = f"{nm}_{s}"
            feather(c, bone, (base + UP * layer) * m, d * m, UP, length, width, mat, bone)
            # coberteras: dos hileras que acompañan a su remera, arriba y abajo del ala
            for j, (frac, z, mm) in enumerate(((0.55, 0.030, "covert"), (0.30, 0.052, "lesser"), (0.17, 0.070, "covert"))):
                off = V(-0.02 - 0.015 * j, -0.035 - 0.038 * j, 0)
                feather(c, f"cv{j}{bone}", (base + off + UP * (z + layer * 0.3)) * m, d * m, UP, length * frac,
                        width * 0.9, mm, bone, rows=(0, 0.45, 1.0) if j else (0, 0.35, 0.8, 1.0))
            feather(c, f"un{bone}", (base + V(0, -0.03, layer - 0.045)) * m, d * m, UP, length * 0.4, width, "covert", bone,
                    rows=(0, 0.4, 0.82, 1.0))


# ---------------------------------------------------------------- alas en los clips
FOLD = dict(wing1=((0.20, 0.78, -0.58), (1, 0, 0.35)), wing2=((0.05, -0.88, 0.47), (1, 0, 0.3)),
            wing3=((0.0, 0.97, -0.22), (1, 0, 0.25)))


def wing_state(name, t, T):
    """-> (plegado 0..1, ángulo hombro, codo, mano (+ arriba), cabeceo)."""
    u, x, s = TAU * t, t * T, math.sin
    if name == "fly":
        return 0.0, 8 + 40 * s(u), 15 * s(u - 0.7), 24 * s(u - 1.3), 10 * s(u + 1.6)
    if name == "glide":
        return 0.0, 9 + 3 * s(u), -2 + 2 * s(u - 1), 5 + 4 * s(u - 2), 0
    if name == "takeoff":
        fold = float(kf(x, (0, 1), (0.3, 0.05), (0.8, 0)))
        a = float(kf(x, (0, 0), (0.3, 62), (0.52, -16), (0.8, 46)))
        b = float(kf(x, (0, 0), (0.36, 22), (0.58, -8), (0.8, 6)))
        return fold, a, b, b * 1.3, float(kf(x, (0, 0), (0.45, 16), (0.8, 0)))
    if name == "land":
        fold = float(kf(x, (0, 0), (0.36, 0), (0.7, 1)))
        a = float(kf(x, (0, 9), (0.14, 52), (0.34, -12), (0.5, 30), (0.7, 0)))
        return fold, a, a * 0.3, a * 0.4, float(kf(x, (0, 0), (0.18, -22), (0.45, 0)))
    if name == "call":
        k = float(kf(x, (0, 0), (0.35, 1), (T - 0.4, 1), (T, 0)))
        return 1 - 0.62 * k, 30 * k + 6 * s(x * 17) * k, 10 * k, 14 * k, 0
    if name == "jump":
        k = float(kf(x, (0, 0), (0.3, 1), (0.7, 0)))
        return 1 - 0.3 * k, 22 * k, 0, 0, 0
    return 1.0, 0, 0, 0, 0


def slerp(a, b, t):
    q = lambda m: Matrix(m.tolist()).to_quaternion()
    qa, qb = q(a), q(b)
    return np.array(qa.slerp(qb, t).to_matrix())


def pose_wings(rig, D, P, name, t, T):
    fold, a, b, h, tw = wing_state(name, t, T)
    chest = D[rig.ix["chest"]]
    opened = dict(wing1=Ry(-math.radians(a)) @ Rx(math.radians(tw)),
                  wing2=Ry(-math.radians(a + b)) @ Rx(math.radians(tw)),
                  wing3=Ry(-math.radians(a + b + h)) @ Rx(math.radians(tw * 1.3)))
    breathe = 0.02 * math.sin(TAU * t) if name == "idle" else 0.0
    mir = np.diag((-1.0, 1.0, 1.0))

    def put(bone, local):
        D[rig.ix[f"{bone}_l"]] = chest @ local
        D[rig.ix[f"{bone}_r"]] = chest @ (mir @ local @ mir)
    for n, p0, p1 in ARM:
        d, nrm = FOLD[n]
        put(n, slerp(opened[n], frame(d, nrm) @ frame(p1 - p0, UP).T, fold))
    for nm, parent, base, d, length, width, layer, mat, droop in remiges():
        tip = opened[parent]
        if name == "fly" and parent == "wing3":  # las puntas se doblan contra el aire
            tip = Ry(math.radians(9 * math.cos(TAU * t - 1.3))) @ tip
        folded = frame((0.0, 1.0, -droop + breathe), (1, 0, 0.16)) @ frame(d, UP).T
        put(nm, slerp(tip, folded, fold))


# ---------------------------------------------------------------- cuerpo
def flight_pose(P, name, t, T):
    u, x, s = TAU * t, t * T, math.sin
    both = lambda f, h: dict(fl=f, fr=f, hl=h, hr=h)
    tuck_f, tuck_h = V(0.10, 0.52, 1.5, 1.2), V(0.42, 0.34, 0.9, 0.7)
    if name in ("fly", "glide"):
        fly = name == "fly"
        P.off = V(0, 0, -0.07 * s(u - 0.3) if fly else 0.02 * s(u))
        P.pitch = 0.04 * s(u - 0.5) if fly else 0.0
        P.roll = 0.0 if fly else 0.035 * s(u)
        P.neck, P.head = 0.34, -0.26
        P.nyaw = 0.0 if fly else 0.08 * s(u)
        P.jaw = 0.03
        P.feet = both(tuple(tuck_f), tuple(tuck_h + (0, 0.03 * s(u - 1) if fly else 0, 0, 0)))
        P.tail = (0.16 + 0.07 * s(u - 1.2), 0.0 if fly else 0.1 * s(u))
    elif name == "takeoff":
        P.off = V(0, 0, float(kf(x, (0, 0), (0.28, -0.27), (0.55, 0.12), (0.8, 0))))
        P.pitch = float(kf(x, (0, 0), (0.28, 0.06), (0.5, -0.24), (0.8, 0)))
        a = float(kf(x, (0, 0), (0.4, 0), (0.75, 1)))
        P.feet = both(tuple(tuck_f * a), tuple(tuck_h * a))
        P.neck, P.head = float(kf(x, (0, 0), (0.28, 0.3), (0.55, -0.05), (0.8, 0.34))), float(kf(x, (0, 0), (0.8, -0.26)))
        P.jaw = float(kf(x, (0, 0), (0.45, 0.35), (0.8, 0)))
        P.tail = (float(kf(x, (0, 0), (0.55, 0.3), (0.8, 0.16))), 0)
    elif name == "land":
        P.off = V(0, 0, float(kf(x, (0, 0), (0.3, 0), (0.46, -0.24), (0.7, 0))))
        P.pitch = float(kf(x, (0, 0), (0.18, -0.26), (0.46, 0.04), (0.7, 0)))
        f = kf(x, (0, tuck_f), (0.22, (-0.3, 0.2, -0.15, 0)), (0.38, (0, 0, 0, 0)), (0.7, (0, 0, 0, 0)))
        h = kf(x, (0, tuck_h), (0.22, (-0.15, 0.08, 0, 0)), (0.34, (0, 0, 0, 0)), (0.7, (0, 0, 0, 0)))
        P.feet = both(tuple(f), tuple(h))
        P.neck, P.head = float(kf(x, (0, 0.34), (0.2, -0.05), (0.46, 0.22), (0.7, 0))), float(kf(x, (0, -0.26), (0.7, 0)))
        P.tail = (float(kf(x, (0, 0.16), (0.2, 0.4), (0.7, 0))), 0)


def screech(P, t, x, T):
    a = float(kf(x, (0, 0), (0.3, 1), (T - 0.35, 1), (T, 0)))
    P.off = V(0, 0.04 * a, -0.05 * a)
    P.pitch = -0.09 * a
    P.neck, P.head = -0.1 * a, -0.2 * a
    P.jaw = a * (0.55 + 0.1 * math.sin(x * 46))
    P.nyaw = 0.07 * math.sin(x * 5) * a
    P.tail = (0.2 * a, 0.3 * math.sin(x * 8) * a)


# ---------------------------------------------------------------- modelo
def build(cid="grifo"):
    j = dict(f=[(0.17, -0.50, 1.52), (0.25, -0.79, 1.22), (0.27, -0.52, 0.96), (0.25, -0.65, 0.50), (0.25, -0.67, 0.12), (0.25, -0.80, 0.045)],
             h=[(0.18, 0.62, 1.38), (0.26, 0.38, 0.98), (0.23, 0.90, 0.62), (0.23, 0.82, 0.15), (0.23, 0.68, 0.04)])
    back = dict(hips=V(0, 0.56, 1.38), mid=V(0, 0.05, 1.40), neck=V(0, -0.68, 1.55), head=V(0, -1.06, 2.00), nose=V(0, -1.50, 1.96),
                jaw=(V(0, -1.20, 1.98), V(0, -1.44, 1.92)),
                tail=[V(0, 0.90, 1.46), V(0, 1.16, 1.30), V(0, 1.38, 1.07), V(0, 1.60, 0.90), V(0, 1.86, 0.87), V(0, 2.10, 1.00)])
    B = M.bones(j, back)
    M.rein_bones(B, (0.03, -0.27, 1.74))
    k = dict(walk=dict(duty=0.63, amp=0.38, lift=0.14, cf=1.2, ch=0.3, kf=0.45, kh=0.3, toe=0.45, drop=-0.08),
             run=dict(duty=0.29, amp=0.48, lift=0.28, cf=1.5, ch=0.4, kf=0.45, kh=0.3, toe=0.5, drop=-0.11),
             stretch=0.16, flex=0.22, rock=0.08, flag=0.35, call=screech, scap_k=0.3, tail_k=0.45,
             pose=flight_pose, after=pose_wings)
    lens = dict(idle=3.2, walk=1.1, run=0.54, jump=0.7, call=1.5, takeoff=0.8, fly=0.9, glide=3.0, land=0.7)
    c = M.creature(cid, 2048, B, SEAT, k, lens, emis=0.7)
    H = lambda n: V(*B[n][1])
    c.mats = dict(
        lion=dict(c="9a6a2a", c2="7a4c1c", kind="fur", rough=0.72, hi=0.35, patch=[((0, 0.3, 0.9), (0.3, 0.9, 0.22), "c29a5c")]),
        tawny=dict(c="8c5e24", c2="6a4218", kind="fur", rough=0.75, hi=0.35),
        head=dict(c="e4d8bc", c2="cbb78e", kind="fur", rough=0.75, hi=0.25, cav=0.55),
        pale=dict(c="e8ddc2", c2="d0bb8e", rough=0.7, feather=0.22, cav=0.45),
        buff=dict(c="c49a56", c2="a2762f", rough=0.7, feather=0.28, cav=0.5),
        chestf=dict(c="a67430", c2="7e5220", rough=0.7, feather=0.32, cav=0.55),
        primary=dict(c="4a2f16", c2="2e1d0e", rough=0.55, feather=0.35, cav=0.4),
        secondary=dict(c="7a5022", c2="563514", rough=0.6, feather=0.35, cav=0.4),
        covert=dict(c="9c7030", c2="72481a", rough=0.65, feather=0.3, cav=0.4),
        lesser=dict(c="b98e48", c2="8c6228", rough=0.65, feather=0.3, cav=0.4),
        beak=dict(c="e0a024", c2="c47c14", kind="bone", rough=0.28, hi=0.5, cav=0.4, patch=[((0, -1.54, 1.93), (0.07, 0.08, 0.08), "2e2014")]),
        scale=dict(c="d09a26", c2="a87414", kind="hide", rough=0.45, bump=1.4, hi=0.5, cav=0.6),
        talon=dict(c="201810", c2="3a2c1c", kind="bone", rough=0.22, hi=0.6),
        eye=dict(c="ffb020", glow=("ff9a10", 0.55)),
        pupil=dict(c="0a0604", rough=0.1, cav=0.1),
        leather=M.leather,
        blanket=dict(c="52181c", c2="380e14", kind="cloth", rough=0.9, trim="b9893a"),
        bronze=dict(c="9c6e32", c2="6e4c20", kind="metal", metal=0.9, rough=0.35, rusty=0.35, rust="3a5446"),
    )
    b = c.body("torso", 0.011, 6300, "lion", bone="chest", k=0.08, blend=0.045, noise=((0.002, 16, 4),))
    b.ell((0, -0.50, 1.34), (0.31, 0.40, 0.40), (12, 0, 0), bone="chest", mat="tawny")   # quilla de águila
    b.ell((0, -0.73, 1.34), (0.21, 0.22, 0.27), bone="chest", mat="tawny")
    b.ell((0, -0.45, 1.60), (0.17, 0.28, 0.12), bone="chest", mat="tawny", k=0.09)        # cruz
    b.cap((0, -0.25, 1.36), (0, 0.44, 1.37), 0.265, 0.235, bone="spine1")
    b.ell((0, 0.62, 1.37), (0.27, 0.34, 0.28), (-8, 0, 0), bone="hips")
    for s, x in (("l", 1), ("r", -1)):
        b.ell((x * 0.155, 0.56, 1.22), (0.14, 0.22, 0.28), (-30, 0, 0), bone=f"upper_h{s}", k=0.045)   # muslo
        hp, kn, hk, hw = H(f"upper_h{s}"), H(f"lower_h{s}"), H(f"hock_h{s}"), H(f"paw_h{s}")
        b.cap(hp, kn, 0.17, 0.10, bone=f"upper_h{s}", squash=(0.75, 1, 1), k=0.05)
        b.cap(kn, hk, 0.10, 0.055, bone=f"lower_h{s}", k=0.025)
        b.cap(kn + (0, 0.17, 0.02), hk + (0, 0.02, 0.07), 0.062, 0.022, bone=f"lower_h{s}", k=0.035)
        b.cap(hk, hw, 0.058, 0.056, bone=f"hock_h{s}", k=0.015)
        toe = V(*B[f"paw_h{s}"][2])
        b.cap(hw, toe + (0, 0.03, 0.025), 0.058, 0.068, bone=f"paw_h{s}", k=0.02)
        b.ell((hw[0], toe[1] + 0.04, 0.058), (0.10, 0.105, 0.058), bone=f"paw_h{s}", k=0.02)
        for i in (-1.5, -0.5, 0.5, 1.5):
            p = V(hw[0] + i * 0.046, toe[1] - 0.045 + abs(i) * 0.025, 0.036)
            b.ell(p, (0.030, 0.042, 0.035), bone=f"paw_h{s}", k=0.01)
        # pata de águila: muslo emplumado, tarso escamado y cuatro dedos
        sc, up, lo, cp, fe = (H(f"{n}_f{s}") for n in ("scap", "upper", "lower", "hock", "paw"))
        b.cap(sc, up, 0.16, 0.14, bone=f"scap_f{s}", squash=(0.65, 1, 1), k=0.07, mat="tawny")
        b.cap(up, lo, 0.135, 0.11, bone=f"upper_f{s}", k=0.05, mat="tawny")
        b.cap(lo, lo * 0.3 + cp * 0.7, 0.11, 0.070, bone=f"lower_f{s}", k=0.035, mat="tawny")
        b.cap(lo * 0.35 + cp * 0.65, cp, 0.062, 0.050, bone=f"lower_f{s}", k=0.02, mat="scale")
        b.ell(cp, (0.052, 0.056, 0.062), bone=f"hock_f{s}", k=0.012, mat="scale")
        b.cap(cp, fe, 0.046, 0.044, bone=f"hock_f{s}", k=0.012, mat="scale")
        b.ell(fe, (0.056, 0.062, 0.055), bone=f"paw_f{s}", k=0.012, mat="scale")
        for i, (dx, dy) in enumerate(((-0.105, -0.13), (0.0, -0.185), (0.105, -0.13), (-0.03 * x, 0.12))):
            knuckle = fe + (dx * 0.6, dy * 0.55, -0.055)
            end = V(fe[0] + dx, fe[1] + dy, 0.034)
            b.cap(fe + (0, 0, -0.02), knuckle, 0.042, 0.038, bone=f"paw_f{s}", mat="scale", k=0.008)
            b.cap(knuckle, end, 0.036, 0.028, bone=f"paw_f{s}", mat="scale", k=0.008)
            fwd = unit((dx * 0.5, dy, 0))
            mid = end + fwd * 0.055 + (0, 0, 0.012)
            c.sheet(sdf.tube(f"talon{s}{i}", [end, mid, end + fwd * 0.095 + (0, 0, -0.030)], [0.022, 0.015, 0.001],
                             f"paw_f{s}", "talon", seg=5))
    # cuello erguido de águila
    b.cap((0, -0.64, 1.46), (0, -0.855, 1.725), 0.215, 0.168, bone="neck", mat="tawny", squash=(0.92, 1, 1), k=0.09)
    b.cap((0, -0.855, 1.725), (0, -1.07, 1.99), 0.168, 0.120, bone="neck", mat="head", squash=(0.92, 1, 1), k=0.03)
    b.ell((0, -1.13, 2.055), (0.132, 0.16, 0.128), bone="head", mat="head", k=0.045)
    b.cap((0, -1.16, 2.065), (0, -1.29, 2.055), 0.108, 0.072, bone="head", mat="head", k=0.03)
    for x in (-1, 1):
        b.cap((x * 0.055, -1.30, 2.118), (x * 0.142, -1.12, 2.128), 0.024, 0.036, bone="head", mat="head", k=0.015)   # ceja marcada
        b.ell((x * 0.118, -1.215, 2.075), (0.036, 0.042, 0.034), sub=True, k=0.008, mat="head")
    keys = [H(f"tail{i}") for i in range(1, 6)] + [V(*B["tail5"][2])]
    keys[0] = keys[0] - (0, 0.10, 0.0)
    n = 15
    for i in range(n):
        r = [float(np.interp(q / n, (0, 0.3, 1), (0.085, 0.045, 0.035))) for q in (i, i + 1)]
        b.cap(M.garb_point(keys, i / n), M.garb_point(keys, (i + 1) / n), r[0], r[1], bone=f"tail{min(5, int((i + 0.5) / n * 5) + 1)}", k=0.04)
    M.ground_cut(b)

    beak = c.body("beak", 0.0055, 650, "beak", bone="head", rigid="head", k=0.018)
    beak.cap((0, -1.25, 2.062), (0, -1.40, 2.060), 0.074, 0.052, squash=(0.8, 1, 1))
    beak.cap((0, -1.40, 2.060), (0, -1.50, 2.028), 0.052, 0.036, squash=(0.72, 1, 1))
    beak.cap((0, -1.50, 2.028), (0, -1.552, 1.975), 0.036, 0.020, squash=(0.7, 1, 1), k=0.008)
    beak.cap((0, -1.552, 1.975), (0, -1.545, 1.915), 0.020, 0.002, squash=(0.7, 1, 1), k=0.004)
    jaw = c.body("jaw", 0.0055, 220, "beak", bone="jaw", rigid="jaw", k=0.012)
    jaw.cap((0, -1.22, 1.985), (0, -1.43, 1.962), 0.048, 0.018, squash=(1, 1, 0.6))
    for x in (-1, 1):
        ey = c.body(f"eye{x}", 0.004, 90, "eye", bone="head", rigid="head", k=0.001)
        ey.ell((x * 0.108, -1.215, 2.075), (0.026, 0.031, 0.029))
        c.sheet(sdf.shard(f"pup{x}", (x * 0.133, -1.222, 2.062), (x * 0.133, -1.222, 2.090), 0.011, "head", "pupil", seg=5))

    wings(c, B)

    surf = M.Surf(b)
    surf.rmax = 0.40
    rng = np.random.default_rng(5)

    def ray(o, d, off):
        r = np.arange(0.45, 0.0, -0.005)
        P = o + d * r[:, None]
        inside = np.nonzero(surf.g(P) < 0)[0]
        return o + d * ((r[inside[0]] if len(inside) else 0.05) + off)
    # golilla, cuello y pecho: plumas en hileras superpuestas
    A, Z = V(0, -0.64, 1.46), V(0, -1.15, 2.07)
    axis = unit(Z - A)
    side = V(1, 0, 0)
    front = np.cross(axis, side)
    front *= -np.sign(front[1])
    for row in range(10):
        t = row / 9
        mat = "chestf" if t < 0.3 else ("buff" if t < 0.52 else "pale")
        count = 16 - row // 2
        for i in range(count):
            ang = TAU * (i + 0.5 * (row % 2)) / count + rng.uniform(-0.06, 0.06)
            d = side * math.sin(ang) + front * math.cos(ang)
            o = A + (Z - A) * t
            p = ray(o, d, 0.006 + 0.004 * (row % 2))
            bone = "head" if t > 0.93 else ("neck" if t > 0.2 else "chest")
            W = {"neck": 0.5, "chest": 0.5} if 0.2 < t < 0.4 else {bone: 1.0}
            length = (0.26 - 0.13 * t) * rng.uniform(0.88, 1.12)
            feather(c, f"nk{row}_{i}", p + axis * 0.04, -axis + d * 0.16 + V(0, 0, -0.08), d, length, 0.105 - 0.045 * t, mat, W,
                    rows=(0, 0.4, 0.8, 1.0))
    for s, x in (("l", 1), ("r", -1)):
        for i, (dz, L) in enumerate(((0.13, 0.22), (0.11, 0.27), (0.08, 0.19))):  # orejas de pluma
            a = V(x * (0.075 + 0.014 * i), -1.10 + 0.02 * i, 2.13 - 0.008 * i)
            feather(c, f"tuft{s}{i}", a, (x * (0.22 + 0.12 * i), 0.55 + 0.2 * i, 1.0 - 0.18 * i), (x, -0.4, 0), L, 0.052,
                    "buff" if i else "chestf", "head")
        for i in range(12):  # escapulares: tapan la raíz del ala
            a = V(x * (0.17 + 0.012 * i), -0.58 + 0.030 * (i % 4), 1.71 - 0.014 * i)
            feather(c, f"scp{s}{i}", a, (x * 0.30, 1.0, -0.12 - 0.02 * i), (x * 0.5, 0, 1), 0.30 + 0.015 * (i % 5), 0.11,
                    "covert" if i % 2 else "chestf", "chest")
        lo, cp = H(f"lower_f{s}"), H(f"hock_f{s}")
        for i in range(12):  # calzas emplumadas sobre el tarso
            ang = TAU * i / 12
            d = V(math.sin(ang), math.cos(ang), 0)
            p = ray(lo * 0.55 + cp * 0.45, d, 0.0)
            feather(c, f"leg{s}{i}", p + (0, 0, 0.07), V(0, 0.05, -1) + d * 0.18, d, 0.17 + 0.04 * (i % 3), 0.075, "chestf",
                    f"lower_f{s}", rows=(0, 0.4, 0.8, 1.0))
    for i in range(34):  # borla de la cola
        t5 = V(*B["tail5"][1]) * 0.25 + V(*B["tail5"][2]) * 0.75
        ang, rr = rng.uniform(0, TAU), rng.uniform(0.3, 1.0)
        off = V(math.cos(ang) * rr * 0.055, 0, math.sin(ang) * rr * 0.055)
        feather(c, f"tuftT{i}", t5 + off * 0.4, V(off[0] * 2.5, 0.28, 0.10 + off[2] * 2.5), off + (0, 0, 0.01),
                rng.uniform(0.22, 0.36), 0.055, "primary" if i % 3 else "secondary", "tail5", rows=(0, 0.4, 0.8, 1.0))
    # arnés de cuero y bronce con silla entre las alas
    surf.only = ("chest", "spine1", "neck")
    c.sheet(surf.pad("mantle", -0.24, 0.34, -1.25, 1.25, "blanket", off=0.016, z=1.35, nu=14, nv=10))
    sad = c.body("saddle", 0.0075, 750, "leather", bone="spine1", k=0.03)
    sad.ell((0, -0.02, 1.615), (0.14, 0.22, 0.046))
    for x in (-1, 1):
        sad.ell((x * 0.19, -0.03, 1.545), (0.065, 0.16, 0.075), (0, x * 40, 0), k=0.035)
    sad.cap((-0.08, -0.22, 1.64), (0.08, -0.22, 1.64), 0.030)
    sad.cap((0, -0.235, 1.65), (0, -0.265, 1.735), 0.025, 0.022)
    sad.ell((0, -0.268, 1.742), (0.036, 0.036, 0.022), mat="bronze", k=0.006)
    sad.cap((-0.11, 0.19, 1.64), (0, 0.215, 1.70), 0.032)
    sad.cap((0.11, 0.19, 1.64), (0, 0.215, 1.70), 0.032)
    c.sheet(surf.ring("cinch", -0.14, "leather", 0.075, off=0.022, z=1.36))
    c.sheet(surf.ring("cinch2", 0.24, "leather", 0.055, off=0.022, z=1.37))
    collar = M.V(0, -0.86, 1.73)
    pts = []
    for t in np.linspace(0, TAU, 25)[:-1]:  # collera alrededor de la base del cuello, sobre las plumas
        d = side * math.sin(t) + front * math.cos(t)
        pts.append(ray(collar, d, 0.045))
    c.sheet(sdf.tube("collar", pts, 0.022, "neck", "leather", seg=5, closed=True))
    c.sheet(sdf.tube("collar_b", [p + axis * 0.035 for p in pts], 0.008, "neck", "bronze", seg=4, closed=True))
    fr = ray(collar, front, 0.07)
    c.sheet(M.ring("medal", fr + (0, -0.01, -0.02), 0.052, 0.014, front, "neck", "bronze", n=12))
    for x in (-1, 1):
        hand = "rein_l" if x > 0 else "rein_r"
        stops = M.mix_w([(-0.84, "neck"), (-0.55, "chest"), (-0.27, hand), (0.2, hand)])
        a = ray(collar, unit((x, 0, 0.4)), 0.06)
        c.sheet(M.ring(f"ring{x}", a, 0.035, 0.009, (1, 0, 0.3), "neck", "bronze"))
        c.sheet(M.cord(f"rein{x}", [a, (x * 0.24, -0.66, 1.90), (x * 0.14, -0.45, 1.83), (x * 0.03, -0.27, 1.74), (x * 0.04, -0.22, 1.69)], 0.011, stops,
                       "leather", n=18))
        top, low = V(x * 0.27, -0.06, 1.56), V(x * 0.37, -0.20, 1.06)
        c.sheet(M.cord(f"stl{x}", [top, V(x * 0.36, -0.10, 1.34), low], 0.016, lambda p: {"spine1": 1.0}, "leather", n=8))
        c.sheet(M.ring(f"stp{x}", low + (0, 0, -0.06), 0.065, 0.011, (0, 1, 0.1), "spine1", "bronze"))
    return c
