"""Animación procedural de cuadrúpedo: FK con giros de mundo + IK de patas en el plano sagital. Frente -Y."""
import math

import numpy as np

from anims import LOGICAL, LOOPS, kf, q_axis
from sdf import rotm

TAU = math.tau
Rx = lambda a: rotm((math.degrees(a), 0, 0))
Ry = lambda a: rotm((0, math.degrees(a), 0))
Rz = lambda a: rotm((0, 0, math.degrees(a)))
LEGS = ("fl", "fr", "hl", "hr")


def m2q(m):
    from mathutils import Matrix
    return np.array(Matrix(m.tolist()).to_quaternion())


class Pose:
    def __init__(self):
        self.off = np.zeros(3)      # desplazamiento de la cadera
        self.pitch = self.roll = self.yaw = 0.0
        self.spine = 0.0            # >0 arquea (grupa y pecho hacia abajo), <0 estira
        self.neck = self.head = self.nyaw = self.hyaw = self.hroll = 0.0
        self.jaw = 0.0
        self.tail = (0.0, 0.0)      # pitch, yaw
        self.feet = {}              # pata -> (dy, dz, ángulo del último tramo)
        self.fk_legs = None         # plegado sin IK (muerte)
        self.scap = 0.0
        self.scap_k = -0.35         # cuánto sigue la escápula a la pata


def solve(rig, P):
    n = len(rig.names)
    D = [None] * n
    pos = [None] * n
    ix = rig.ix
    body = Rz(P.yaw) @ Ry(P.roll) @ Rx(P.pitch)
    local = {
        "hips": Rx(-P.spine * 0.6), "spine1": Rx(P.spine * 0.6), "chest": Rx(P.spine * 0.8),
        "neck": Rz(P.nyaw) @ Rx(P.neck - P.spine * 0.5), "head": Rz(P.hyaw) @ Ry(P.hroll) @ Rx(P.head),
        "jaw": Rx(P.jaw), "tail1": Rz(P.tail[1]) @ Rx(P.tail[0] + P.spine * 0.5),
        "tail2": Rz(P.tail[1] * 1.3) @ Rx(P.tail[0] * 0.7), "tail3": Rz(P.tail[1] * 1.6) @ Rx(P.tail[0] * 0.7),
        "tail4": Rz(P.tail[1] * 1.8) @ Rx(P.tail[0] * 0.7), "tail5": Rz(P.tail[1] * 2.0) @ Rx(P.tail[0] * 0.7),
    }
    local.update(getattr(P, "local", {}))
    ik = {}
    for i, name in enumerate(rig.names):
        p = rig.parent[i]
        Dp = D[p] if p >= 0 else np.eye(3)
        pos[i] = (pos[p] + Dp @ (rig.head[i] - rig.head[p])) if p >= 0 else rig.head[i].copy()
        if name == "hips":
            pos[i] = pos[i] + P.off
            D[i] = body @ local["hips"]
        elif name in ik:
            D[i] = ik[name]
        else:
            D[i] = Dp @ local.get(name, np.eye(3))
        leg = name.split("_")
        if len(leg) == 2 and leg[1] in LEGS and leg[0] in ("upper", "scap"):
            L = leg[1]
            foot = P.feet.get(L, (0, 0, 0))  # (dy, dz, último tramo[, ángulo del pie])
            dy, dz, last = foot[:3]
            cannon = f"hock_{L}" in ix       # tres tramos (atrás, o mano con caña)
            if leg[0] == "scap":
                D[i] = Dp @ Rx(P.scap + dy * P.scap_k) if P.fk_legs is None else Dp
                continue
            if P.fk_legs is not None:
                a, b, cc = P.fk_legs[L]
                D[i] = Dp @ Rx(a)
                ik[f"lower_{L}"] = D[i] @ Rx(b)
                ik[f"hock_{L}" if cannon else f"paw_{L}"] = ik[f"lower_{L}"] @ Rx(cc)
                continue
            low, end = ix[f"lower_{L}"], ix[f"hock_{L}" if cannon else f"paw_{L}"]
            paw = ix[f"paw_{L}"]
            tgt = rig.head[paw] + (0, dy, dz)
            if cannon:
                tgt = tgt + Rx(last) @ (rig.head[end] - rig.head[paw])
            a1 = (rig.head[low] - rig.head[i])[1:]
            a2 = (rig.head[end] - rig.head[low])[1:]
            l1, l2 = np.linalg.norm(a1), np.linalg.norm(a2)
            d = tgt[1:] - pos[i][1:]
            dist = float(np.clip(np.linalg.norm(d), abs(l1 - l2) + 1e-3, (l1 + l2) * 0.998))
            base = math.atan2(d[1], d[0])
            ang = math.acos(np.clip((l1 ** 2 + dist ** 2 - l2 ** 2) / (2 * l1 * dist), -1, 1))
            # la rodilla/codo dobla hacia el mismo lado que en reposo
            cross = lambda u, w: u[0] * w[1] - u[1] * w[0]
            side = math.copysign(1, cross((rig.head[end] - rig.head[i])[1:], a1))
            th1 = base + side * ang
            knee = pos[i][1:] + l1 * np.array((math.cos(th1), math.sin(th1)))
            reach = pos[i][1:] + dist * np.array((math.cos(base), math.sin(base)))
            v2 = reach - knee
            D[i] = Rx(th1 - math.atan2(a1[1], a1[0]))
            ik[f"lower_{L}"] = Rx(math.atan2(v2[1], v2[0]) - math.atan2(a2[1], a2[0]))
            if cannon:
                ik[f"hock_{L}"] = Rx(last)
                ik[f"paw_{L}"] = Rx(foot[3] if len(foot) > 3 else (last * 0.4 if dz > 0.01 else 0.0))
            else:
                ik[f"paw_{L}"] = Rx(foot[3] if len(foot) > 3 else last)
    return D


def to_basis(rig, D, off):
    q, loc = {}, {}
    for i, name in enumerate(rig.names):
        p = rig.parent[i]
        Dp = D[p] if p >= 0 else np.eye(3)
        q[name] = m2q(rig.R[i].T @ Dp.T @ D[i] @ rig.R[i])
        if name == "hips":
            loc[name] = rig.R[i].T @ Dp.T @ off
    return q, loc


def step(p, duty, amp, lift, curl):
    """p fase [0,1): apoyo (planta adelante -amp, empuja hacia +amp) y vuelo."""
    p %= 1.0
    if p < duty:
        return (-amp + 2 * amp * p / duty, 0.0, 0.25 * curl * max(0, p / duty - 0.6))
    s = (p - duty) / (1 - duty)
    e = s * s * (3 - 2 * s)
    return (amp - 2 * amp * e, lift * math.sin(math.pi * s), curl * math.sin(math.pi * min(1, s * 1.3)))


def gait(P, t, phases, duty, amp, lift, curl=0.9):
    for L, ph in zip(LEGS, phases):
        P.feet[L] = step(t + ph, duty, amp, lift, curl if L[0] == "f" else -curl * 0.6)


# ---------------------------------------------------------------- clips
def pose_at(name, t, T):
    P = Pose()
    s = math.sin
    if name == "idle":
        b = s(TAU * t)
        P.off = np.array((0, 0, -0.03 + 0.012 * b))
        P.spine = 0.03 * b
        P.neck, P.head = 0.08 + 0.04 * s(TAU * t + 1), -0.05
        P.nyaw, P.hyaw = 0.12 * s(TAU * t), 0.18 * s(TAU * t - 0.8)
        P.jaw = 0.10 + 0.07 * max(0, s(TAU * t * 2))
        P.tail = (0.05 * b, 0.18 * s(TAU * t))
    elif name == "walk":
        gait(P, t, (0.25, 0.75, 0.0, 0.5), 0.62, 0.38, 0.16)
        P.off = np.array((0.02 * s(TAU * t), 0, -0.11 + 0.025 * s(TAU * 2 * t)))
        P.spine = 0.05 * s(TAU * 2 * t)
        P.neck, P.head = 0.30, -0.22
        P.yaw, P.nyaw = 0.04 * s(TAU * t), -0.06 * s(TAU * t)
        P.jaw = 0.12
        P.tail = (-0.12, 0.2 * s(TAU * t))
    elif name == "run":
        # galope rotatorio: LH, RH, (vuelo), RF, LF, (vuelo)
        gait(P, t, (0.40, 0.52, 0.0, 0.90), 0.28, 0.46, 0.34, 1.3)
        u = TAU * t
        P.spine = 0.34 * math.cos(u - TAU * 0.78)
        P.off = np.array((0, 0, -0.07 + 0.11 * max(0, s(u - TAU * 0.12)) + 0.04 * s(2 * u)))
        P.pitch = 0.13 * s(u - TAU * 0.3)
        P.neck, P.head = 0.22 - 0.16 * s(u - TAU * 0.3), -0.2 + 0.08 * s(u)
        P.jaw = 0.25
        P.tail = (0.35 + 0.2 * s(u), 0.0)
    elif name == "attack_a":
        x = t * T
        P.off = np.array((0, float(kf(x, (0, 0), (0.75, 0.12), (1.0, -0.22), (1.45, 0))),
                          float(kf(x, (0, 0), (0.75, 0.02), (1.0, -0.14), (1.45, 0)))))
        P.pitch = float(kf(x, (0, 0), (0.75, -0.22), (1.0, 0.10), (1.45, 0)))
        P.roll = float(kf(x, (0, 0), (0.75, -0.16), (1.0, 0.14), (1.45, 0)))
        sw = kf(x, (0, (0, 0, 0)), (0.75, (0.05, 0.75, 1.5)), (1.0, (-0.55, 0.08, -0.4)), (1.15, (-0.35, 0.0, 0)), (1.45, (0, 0, 0)))
        P.feet["fr"] = tuple(sw)
        P.neck = float(kf(x, (0, 0.1), (0.75, -0.2), (1.0, 0.35), (1.45, 0.1)))
        P.nyaw = float(kf(x, (0, 0), (0.75, -0.35), (1.0, 0.3), (1.45, 0)))
        P.jaw = float(kf(x, (0, 0.1), (0.75, 0.6), (1.0, 0.15), (1.45, 0.1)))
        P.tail = (0.2, -0.3)
    elif name == "attack_b":
        x = t * T  # anticipación larga y salto
        P.off = np.array((0, float(kf(x, (0, 0), (0.6, 0.20), (0.95, 0.24), (1.15, -0.15), (1.75, 0), (2.0, 0))),
                          float(kf(x, (0, 0), (0.6, -0.27), (0.95, -0.32), (1.2, 0.28), (1.5, 0.34), (1.72, -0.20), (2.0, 0)))))
        P.pitch = float(kf(x, (0, 0), (0.95, 0.20), (1.15, -0.35), (1.5, 0.0), (1.72, 0.28), (2.0, 0)))
        P.spine = float(kf(x, (0, 0), (0.95, 0.22), (1.2, -0.30), (1.5, -0.20), (1.75, 0.2), (2.0, 0)))
        if x > 0.98:
            f = kf(x, (0.98, (0, 0, 0)), (1.2, (-0.45, 0.45, -0.5)), (1.5, (-0.55, 0.35, -0.3)), (1.72, (-0.2, 0, 0)), (2.0, (0, 0, 0)))
            h = kf(x, (0.98, (0, 0, 0)), (1.2, (0.42, 0.20, 0.7)), (1.5, (0.3, 0.45, -0.3)), (1.75, (-0.2, 0, 0)), (2.0, (0, 0, 0)))
            P.feet = dict(fl=tuple(f), fr=tuple(f), hl=tuple(h), hr=tuple(h))
        P.neck = float(kf(x, (0, 0.1), (0.95, 0.45), (1.2, -0.1), (1.72, 0.35), (2.0, 0.1)))
        P.head = float(kf(x, (0, 0), (0.95, -0.4), (1.2, 0.0), (2.0, 0)))
        P.jaw = float(kf(x, (0, 0.1), (0.95, 0.2), (1.2, 0.75), (1.65, 0.1), (2.0, 0.1)))
        P.tail = (float(kf(x, (0, 0), (0.95, -0.3), (1.2, 0.5), (2.0, 0))), 0)
    elif name in ("attack_c", "cast"):
        x = t * T  # dentellada / escupitajo
        P.off = np.array((0, float(kf(x, (0, 0), (0.75, 0.16), (1.0, -0.20), (1.45, 0))), float(kf(x, (0, 0), (0.75, -0.08), (1.0, -0.04), (1.45, 0)))))
        P.neck = float(kf(x, (0, 0.1), (0.75, -0.55), (1.0, 0.30), (1.45, 0.1)))
        P.head = float(kf(x, (0, 0), (0.75, 0.25), (1.0, -0.30), (1.45, 0)))
        P.jaw = float(kf(x, (0, 0.1), (0.75, 0.2), (0.95, 0.85), (1.06, 0.85 if name == "cast" else 0.05), (1.45, 0.1)))
        P.pitch = float(kf(x, (0, 0), (0.75, -0.06), (1.0, 0.10), (1.45, 0)))
    elif name == "cast_big":
        x = t * T  # se alza y golpea el suelo
        P.pitch = float(kf(x, (0, 0), (0.75, -0.55), (1.0, 0.16), (1.45, 0)))
        P.off = np.array((0, 0, float(kf(x, (0, 0), (0.75, 0.16), (1.0, -0.22), (1.45, 0)))))
        f = kf(x, (0, (0, 0, 0)), (0.75, (0.0, 0.72, 1.3)), (1.0, (-0.22, 0, 0)), (1.45, (0, 0, 0)))
        P.feet = dict(fl=tuple(f), fr=tuple(f))
        P.neck = float(kf(x, (0, 0.1), (0.75, -0.3), (1.0, 0.45), (1.45, 0.1)))
        P.jaw = float(kf(x, (0, 0.1), (0.75, 0.8), (1.45, 0.1)))
    elif name in ("summon", "taunt"):
        u = t
        up = float(kf(u, (0, 0), (0.3, 1), (0.8, 1), (1, 0)))
        P.neck, P.head, P.jaw = 0.1 - 0.8 * up, -0.45 * up, 0.1 + 0.7 * up + 0.08 * s(u * 60) * up
        P.pitch = -0.14 * up
        P.off = np.array((0, 0.05 * up, -0.05 * up))
        P.spine = 0.1 * up
        P.tail = (0.3 * up, 0.25 * s(TAU * 2 * u))
    elif name == "hit":
        k = float(kf(t, (0, 0), (0.3, 1), (1, 0)))
        P.off = np.array((0.04 * k, 0.14 * k, -0.07 * k))
        P.pitch, P.roll = -0.12 * k, 0.12 * k
        P.neck, P.hyaw, P.jaw = -0.3 * k, 0.5 * k, 0.1 + 0.4 * k
        P.spine = 0.18 * k
    elif name == "stagger":
        k = float(kf(t, (0, 0), (0.2, 1), (0.65, 0.75), (1, 0)))
        P.off = np.array((0.14 * k * s(t * 7), 0.18 * k, -0.30 * k))
        P.pitch, P.roll = 0.22 * k, 0.24 * k * s(t * 9)
        P.neck, P.head, P.jaw = 0.55 * k, 0.2 * k, 0.1 + 0.3 * k
        P.nyaw = 0.4 * k * s(t * 11)
    elif name == "block":
        k = min(1.0, t * 2.5)
        P.off = np.array((0, 0.08 * k, -0.24 * k))
        P.neck, P.head, P.jaw, P.spine = 0.5 * k, -0.35 * k, 0.45 * k, 0.18 * k
    elif name == "death":
        x = t * T
        fall = float(kf(x, (0, 0), (0.35, 0.05), (1.0, 1), (1.5, 1)))
        P.roll = 1.52 * fall
        P.off = np.array((float(kf(x, (0, 0), (1.0, 0.25))), 0.1 * fall,
                          float(kf(x, (0, 0), (0.35, -0.2), (0.75, -0.35), (1.0, -0.72), (1.12, -0.66), (1.25, -0.72), (1.5, -0.72)))))
        P.neck = float(kf(x, (0, 0), (0.3, -0.5), (1.0, 0.1), (1.5, 0.25)))
        P.head = float(kf(x, (0, 0), (1.0, -0.2), (1.5, 0.15)))
        P.jaw = float(kf(x, (0, 0.1), (0.3, 0.8), (1.5, 0.35)))
        curl = fall
        P.fk_legs = dict(fl=(-0.5 * curl, -0.3 * curl, 0.7 * curl), fr=(0.3 * curl, -0.5 * curl, 0.4 * curl),
                         hl=(0.6 * curl, -0.2 * curl, -0.3 * curl), hr=(-0.2 * curl, 0.5 * curl, -0.5 * curl))
        P.tail = (-0.3 * fall, 0.3 * fall)
    elif name == "spawn":
        x = t * T
        P.off = np.array((0, 0, float(kf(x, (0, -1.15), (0.9, -0.32), (1.25, 0.03), (1.5, 0)))))
        P.pitch = float(kf(x, (0, -0.45), (0.9, -0.15), (1.5, 0)))
        P.roll = 0.14 * s(x * 26) * max(0, 1 - x / 1.3)
        P.neck = float(kf(x, (0, -0.6), (1.0, 0.3), (1.5, 0.1)))
        P.jaw = float(kf(x, (0, 0.6), (1.0, 0.7), (1.5, 0.1)))
    elif name == "dodge":
        k = float(kf(t, (0, 0), (0.45, 1), (1, 0)))
        P.off = np.array((0.1 * k, 0.1 * k, 0.26 * k - 0.1 * s(math.pi * min(1, t * 4)) * (t < 0.25)))
        P.roll, P.yaw, P.spine = -0.25 * k, 0.18 * k, 0.2 * k
        f = (0.1 * k, 0.28 * k, 0.8 * k)
        P.feet = dict(fl=f, fr=f, hl=(-0.1 * k, 0.24 * k, -0.4 * k), hr=(-0.1 * k, 0.24 * k, -0.4 * k))
    return P


LEN = dict(idle=2.6, walk=0.62, run=0.44, attack_a=1.45, attack_b=2.0, attack_c=1.45, cast=1.45, cast_big=1.45,
           summon=1.5, hit=0.3, stagger=0.9, block=0.5, death=1.5, spawn=1.5, taunt=1.6, dodge=0.4)


def clips(rig, overlay=None):
    out = {}
    for name in LOGICAL:
        T = LEN[name]
        n = int(round(T * 30)) + 1
        qs, locs = [], []
        for i in range(n):
            t = i / (n - 1)
            P = pose_at(name, t, T)
            if overlay:
                overlay(P, name, t)
            D = solve(rig, P)
            q, loc = to_basis(rig, D, P.off)
            qs.append(q)
            locs.append(loc)
        tracks = {}
        for b in rig.names:
            q = np.array([f[b] for f in qs])
            for k in range(1, n):  # continuidad de signo
                if q[k] @ q[k - 1] < 0:
                    q[k] = -q[k]
            tracks[b] = dict(q=q, p=np.array([f[b] for f in locs]) if b == "hips" else None)
        out[name] = dict(len=T, loop=name in LOOPS, n=n, tracks=tracks)
    return out
