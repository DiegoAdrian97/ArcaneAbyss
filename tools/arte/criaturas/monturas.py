"""Monturas: caballo, buey y pantera (+ utilidades y clips que también usa grifo.py).
Rig de quad.py; las manos de caballo/buey/grifo llevan caña (hock_f*) para que la rodilla se flexione."""
import json
import math

import numpy as np

import core
import garb
import quad
import sdf
from anims import kf
from quad import Rx

BARE = False  # salvajes.py: el mismo animal sin silla ni correas
POSES = [("walk", 0.2, 90), ("run", 0.35, 90), ("call", 0.45, 60), ("jump", 1.0, 70)]
DATA = f"{core.ROOT}/data/monturas_arte.json"
TAU = math.tau
V = lambda *p: np.array(p, float)


# ---------------------------------------------------------------- esqueleto
def bones(j, back):
    """j: articulaciones (lado +X). back: hips, mid, chest, neck, head, nose, jaw(2), tail(4)."""
    B = {"root": (None, (0, 0, 0), (0, 0, 0.15)),
         "hips": ("root", back["hips"], back["hips"] + V(0, 0.15, 0.02)),
         "spine1": ("hips", back["mid"] + V(0, 0.2, 0), back["mid"] - V(0, 0.05, 0)),
         "chest": ("spine1", back["mid"] - V(0, 0.12, 0), back["neck"]),
         "neck": ("chest", back["neck"], back["head"]),
         "head": ("neck", back["head"], back["nose"]),
         "jaw": ("head", back["jaw"][0], back["jaw"][1])}
    for i in range(len(back["tail"]) - 1):
        B[f"tail{i + 1}"] = ("hips" if i == 0 else f"tail{i}", back["tail"][i], back["tail"][i + 1])
    for s, x in (("l", 1), ("r", -1)):
        for leg, root in (("f", "chest"), ("h", "hips")):
            n = f"{leg}{s}"
            pts = [V(p[0] * x, p[1], p[2]) for p in j[leg]]
            names = (["scap", "upper", "lower"] if leg == "f" else ["upper", "lower"])
            names += ["hock", "paw"] if len(pts) == len(names) + 3 else ["paw"]
            par = root
            for i, nm in enumerate(names):
                B[f"{nm}_{n}"] = (par, pts[i], pts[i + 1])
                par = f"{nm}_{n}"
    return B


# ---------------------------------------------------------------- malla pegada al cuerpo
class Surf:
    """Superficie de un Body: para apoyar mantas, correas y plumas, con los mismos pesos."""

    def __init__(self, b):
        self.b, self.g = b, b.grid()

    rmax, only = 1.2, None  # radio máximo del rayo y huesos permitidos (que las correas no sigan las patas)

    def pt(self, y, ang, off=0.015, z=1.2, x=0.0):
        """Rayo desde (x,y,z) en el plano XZ; ang 0 = arriba, + hacia +X."""
        d = V(math.sin(ang), 0, math.cos(ang))
        r = np.arange(self.rmax, 0.0, -0.005)
        P = V(x, y, z) + d * r[:, None]
        inside = np.nonzero(self.g(P) < 0)[0]
        k = r[inside[0]] if len(inside) else 0.05
        return V(x, y, z) + d * (k + off)

    def w(self, P):
        out = core.body_weights(self.b, np.atleast_2d(np.asarray(P, float)))
        if self.only:
            for i, d in enumerate(out):
                k = {n: v for n, v in d.items() if n in self.only} or {"chest": 1.0}
                out[i] = {n: v / sum(k.values()) for n, v in k.items()}
        return out

    def pad(self, name, y0, y1, a0, a1, mat, off=0.02, z=1.2, nu=18, nv=12):
        """Manta: paño sobre el lomo entre y0..y1 y los ángulos a0..a1."""
        Vs = [self.pt(y0 + (y1 - y0) * j / nv, a0 + (a1 - a0) * i / nu, off, z) for j in range(nv + 1) for i in range(nu + 1)]
        n = nu + 1
        F = [(j * n + i, (j + 1) * n + i, (j + 1) * n + i + 1, j * n + i + 1) for j in range(nv) for i in range(nu)]
        edge = [min(j, nv - j) * abs(y1 - y0) / nv if 1 < i < nu - 1 else min(i, nu - i) * 0.05
                for j in range(nv + 1) for i in range(nu + 1)]
        return sdf.Sheet(name, Vs, F, self.w(Vs), mat, edge=edge)

    def ring(self, name, y, mat, width=0.05, off=0.022, z=1.2, a0=-math.pi, a1=math.pi, n=26, lean=0.0):
        """Correa plana alrededor del cuerpo (cincha, pretal)."""
        Vs = []
        for i in range(n + 1):
            a = a0 + (a1 - a0) * i / n
            yy = y + lean * (1 - math.cos(a)) / 2
            Vs += [self.pt(yy - width / 2, a, off, z), self.pt(yy + width / 2, a, off, z)]
        F = [(2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1) for i in range(n)]
        return sdf.Sheet(name, Vs, F, self.w(Vs), mat)


def mix_w(stops):
    """stops [(y, hueso)] ordenados por y: pesos interpolados a lo largo del cuerpo."""
    ys = [s[0] for s in stops]

    def fn(p):
        i = int(np.clip(np.searchsorted(ys, p[1]) - 1, 0, len(ys) - 2))
        u = float(np.clip((p[1] - ys[i]) / (ys[i + 1] - ys[i]), 0, 1))
        a, b = stops[i][1], stops[i + 1][1]
        if a == b:
            return {a: 1.0}
        return {k: v for k, v in ((a, 1 - u), (b, u)) if v > 0.01}
    return fn


def ribbon(name, pts, w0, side, weights, mat, n=6):
    """Mechón plano (crin, cola, flequillo): cinta que se afina, ancho a lo largo de `side`."""
    P = [V(*p) for p in pts]
    path = [garb_point(P, k / n) for k in range(n + 1)]
    s = V(*side) / np.linalg.norm(side)
    Vs, edge = [], []
    for k, p in enumerate(path):
        w = w0 * (1 - (k / n) ** 2 * 0.92) / 2
        Vs += [p - s * w, p + V(0, 0, w * 0.15), p + s * w]
        edge += [1.0, 0.25, 1.0]
    F = []
    for k in range(n):
        a = 3 * k
        F += [(a, a + 3, a + 4, a + 1), (a + 1, a + 4, a + 5, a + 2)]
    return sdf.Sheet(name, Vs, F, [weights(p) for p in Vs], mat, edge=edge)


def garb_point(P, t):
    """Catmull-Rom por P en t∈[0,1]."""
    Q = [2 * P[0] - P[1], *P, 2 * P[-1] - P[-2]]
    x = t * (len(Q) - 3)
    i = min(int(x), len(Q) - 4)
    u = x - i
    a, b, c, d = Q[i:i + 4]
    return 0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3)


def ear(c, name, base, tip, width, mat, inner, bone="head", n=7, round_=False):
    """Oreja de hoja cóncava (abierta hacia -Y), ancha abajo y en punta: dorso + interior."""
    a, b = V(*base), V(*tip)
    side = np.cross(b - a, (0, 1, 0))
    side /= np.linalg.norm(side)
    back = np.cross(side, b - a)
    back /= np.linalg.norm(back)
    back *= math.copysign(1, back[1])
    for part, m, fwd, k in (("out", mat, 0.0, 1.0), ("in", inner, -0.004, 0.74)):
        Vs = []
        for j in range(n + 1):
            t = j / n
            prof = math.sqrt(max(1 - (0.9 * t) ** 2.6, 0.0)) if round_ else math.sin(math.pi * (0.24 + 0.76 * t))
            w = width * prof / 2 if t < 1 else (width * 0.12 if round_ else 0.0008)
            for u in (-1.0, -0.55, 0.0, 0.55, 1.0):
                Vs.append(a + (b - a) * (t * (1 if part == "out" else 0.9)) + side * u * w * k
                          + back * (math.cos(u * math.pi / 2) * w * 0.85 + fwd))
        F = [(j * 5 + i, j * 5 + i + 1, j * 5 + i + 6, j * 5 + i + 5) for j in range(n) for i in range(4)]
        c.sheet(sdf.Sheet(f"{name}{part}", Vs, F, [{bone: 1.0}] * len(Vs), m))


def cord(name, pts, r, weights, mat, n=14, seg=4):
    return garb.strand(name, pts, r, r, weights, mat, seg=seg, n=n)


def rein_bones(B, at):
    """Un hueso por rienda, donde la agarra el jinete: el juego lo lleva al puño (MountLook.reins). Sueltas, descansan en la perilla."""
    for x, s in ((1, "l"), (-1, "r")):
        p = V(at[0] * x, at[1], at[2])
        B[f"rein_{s}"] = ("chest", p, p + V(0, 0, 0.05))


def ring(name, c, r, thick, axis, bone, mat, n=10):
    """Aro rígido (bocado, estribo, hebilla)."""
    a = V(*axis) / np.linalg.norm(axis)
    u = np.cross(a, (0.3, 0.5, 0.81))
    u /= np.linalg.norm(u)
    v = np.cross(a, u)
    return sdf.tube(name, [V(*c) + (u * math.cos(t) + v * math.sin(t)) * r for t in np.linspace(0, TAU, n + 1)[:-1]],
                    thick, bone, mat, seg=4, closed=True)


# ---------------------------------------------------------------- clips
def gait(P, t, g, phases):
    """g = dict(duty, amp, lift, cf, ch, kf, kh). Apoyo lineal: la planta no patina."""
    for L, ph in zip(quad.LEGS, phases):
        p, duty, amp = (t + ph) % 1.0, g["duty"], g["amp"]
        front = L[0] == "f"
        k = g.get("kf", 0.55) if front else g.get("kh", 0.3)
        curl = g["cf"] if front else g["ch"]
        if p < duty:
            dy = -amp + 2 * amp * p / duty
            P.feet[L] = (dy, 0.0, k * dy, 0.0)
        else:
            s = (p - duty) / (1 - duty)
            e = s * s * (3 - 2 * s)
            sn = math.sin(math.pi * s)
            last = k * amp * (1 - 2 * e) + curl * math.sin(math.pi * min(1, s * 1.15))
            # la envolvente evita saltos del pie al despegar y apoyar
            P.feet[L] = (amp - 2 * amp * e, g["lift"] * math.sin(math.pi * s ** 0.85), last,
                         (curl * g.get("toe", 0.9) if front else curl * 0.5) * sn)


def stride(g):
    return round(2 * g["amp"] / g["duty"], 3)


WALK_PH = (0.75, 0.25, 0.0, 0.5)    # fl fr hl hr: cuatro tiempos (PI, MI, PD, MD)
TROT_PH = (0.0, 0.5, 0.5, 0.0)      # diagonales
GALLOP_PH = (0.68, 0.56, 0.0, 0.88)
ROTARY_PH = (0.40, 0.52, 0.0, 0.90)


def pose_at(k, name, t, T):
    """k: carácter del animal (ver KIND). -> quad.Pose"""
    P = quad.Pose()
    P.scap_k = k.get("scap_k", 0.3)
    s, u, x = math.sin, TAU * t, t * T
    tk = k.get("tail_k", 1.0)
    n0, h0 = k.get("neck", 0.0), k.get("head", 0.0)
    feet = lambda f, h: dict(fl=f, fr=f, hl=h, hr=h)
    if name == "idle":
        b = s(u)
        P.off = V(0.012 * s(u + 2), 0, -0.012 + 0.008 * b)
        P.spine = 0.018 * s(2 * u)
        P.neck, P.head = n0 + 0.035 * s(u + 1), h0 + 0.03 * s(2 * u)
        P.nyaw, P.hyaw = 0.09 * s(u), 0.11 * s(u - 0.8)
        P.jaw = 0.02 + 0.05 * max(0, s(3 * u)) * k.get("pant", 0.3)
        P.tail = (0.04 * b, 0.22 * s(2 * u) * max(0, s(u)))
    elif name == "walk":
        g = k["walk"]
        gait(P, t, g, WALK_PH)
        P.off = V(0.015 * s(u), 0, g["drop"] + 0.015 * s(2 * u))
        P.spine = 0.02 * s(2 * u)
        P.neck = n0 + 0.04 + 0.05 * s(2 * u + 0.6)
        P.head = h0 - 0.02 - 0.03 * s(2 * u)
        P.yaw, P.nyaw = 0.02 * s(u), -0.03 * s(u)
        P.tail = (-0.04, 0.14 * s(u))
    elif name == "trot":
        g = k["trot"]
        gait(P, t, g, TROT_PH)
        P.off = V(0, 0, g["drop"] + 0.05 * abs(s(u)))
        P.neck, P.head = n0 + 0.05 + 0.025 * s(2 * u), h0 - 0.02
        P.pitch = 0.015 * s(2 * u)
        P.tail = (0.2 + 0.05 * s(2 * u), 0.06 * s(u))
    elif name in ("run", "charge"):
        g = k["run"]
        flex = k.get("flex", 0.12)
        gait(P, t, g, ROTARY_PH if flex > 0.2 else GALLOP_PH)
        P.spine = flex * math.cos(u - TAU * 0.78)
        P.off = V(0, 0, g["drop"] + 0.09 * max(0, s(u - TAU * 0.45)) + 0.02 * s(2 * u))
        P.pitch = k.get("rock", 0.07) * s(u - TAU * 0.3)
        P.neck = n0 + k.get("stretch", 0.2) - 0.6 * P.pitch
        P.head = h0 - 0.12 + 0.3 * P.pitch
        P.jaw = 0.12
        P.tail = (k.get("flag", 0.45) + 0.12 * s(u), 0.05 * s(u))
        if name == "charge":  # cabeza baja, cuernos al frente
            P.neck, P.head, P.jaw = n0 + 0.55 + 0.05 * s(u), h0 + 0.1, 0.18
    elif name == "jump":
        P.off = V(0, 0, float(kf(x, (0, 0), (0.18, -0.16), (0.34, 0.05), (0.7, 0.06))))
        P.pitch = float(kf(x, (0, 0), (0.18, 0.05), (0.34, -0.22), (0.55, -0.08), (0.7, 0.05)))
        f = kf(x, (0, (0, 0, 0)), (0.2, (0, 0, 0)), (0.4, (-0.12, 0.42, 1.1)), (0.7, (-0.05, 0.5, 1.6)))
        h = kf(x, (0, (0, 0, 0)), (0.3, (0.05, 0, 0.1)), (0.48, (0.3, 0.18, 0.5)), (0.7, (-0.12, 0.42, 0.45)))
        P.feet = feet(tuple(f), tuple(h))
        P.neck = n0 + float(kf(x, (0, 0), (0.18, 0.2), (0.4, -0.05), (0.7, 0.15)))
        P.head = h0
        P.tail = (float(kf(x, (0, 0), (0.4, 0.4), (0.7, 0.3))), 0)
    elif name == "call":
        k["call"](P, t, x, T)
    elif name == "attack":  # zarpazo derecho
        P.off = V(0, float(kf(x, (0, 0), (0.2, 0.08), (0.32, -0.16), (0.55, 0))), float(kf(x, (0, 0), (0.2, -0.06), (0.32, -0.1), (0.55, 0))))
        P.roll = float(kf(x, (0, 0), (0.2, -0.1), (0.32, 0.08), (0.55, 0)))
        P.feet["fr"] = tuple(kf(x, (0, (0, 0, 0)), (0.2, (0.0, 0.62, 1.1)), (0.32, (-0.62, 0.28, -0.5)), (0.4, (-0.45, 0.04, 0)), (0.55, (0, 0, 0))))
        P.neck = n0 + float(kf(x, (0, 0), (0.2, -0.12), (0.32, 0.25), (0.55, 0)))
        P.jaw = float(kf(x, (0, 0), (0.2, 0.6), (0.34, 0.35), (0.55, 0)))
        P.tail = (0.25, -0.3)
    elif name == "pounce":  # salto largo estirado
        P.off = V(0, float(kf(x, (0, 0), (0.12, 0.1), (0.3, -0.12), (0.6, 0))), float(kf(x, (0, 0), (0.12, -0.2), (0.3, 0.3), (0.46, 0.28), (0.6, -0.04))))
        P.pitch = float(kf(x, (0, 0), (0.12, 0.1), (0.26, -0.22), (0.46, 0.08), (0.6, 0.02)))
        P.spine = float(kf(x, (0, 0), (0.12, 0.22), (0.3, -0.25), (0.6, 0)))
        f = kf(x, (0, (0, 0, 0)), (0.12, (0, 0, 0)), (0.3, (-0.55, 0.62, -0.7)), (0.46, (-0.5, 0.34, -0.3)), (0.6, (-0.15, 0, 0)))
        h = kf(x, (0, (0, 0, 0)), (0.16, (0.05, 0, 0)), (0.32, (0.62, 0.34, 0.8)), (0.46, (0.3, 0.45, -0.2)), (0.6, (-0.05, 0.06, 0)))
        P.feet = feet(tuple(f), tuple(h))
        P.neck = n0 + float(kf(x, (0, 0), (0.12, 0.3), (0.3, -0.05), (0.6, 0.1)))
        P.jaw = float(kf(x, (0, 0), (0.3, 0.65), (0.6, 0.1)))
        P.tail = (float(kf(x, (0, 0), (0.3, 0.55), (0.6, 0.1))), 0)
    if "pose" in k:  # clips propios (vuelo del grifo)
        k["pose"](P, name, t, T)
    P.tail = (P.tail[0] * tk, P.tail[1] * tk)
    return P


def rear(P, x, T, up=0.42, jaw=0.45):
    """Relincho: se para apenas de manos."""
    a = float(kf(x, (0, 0), (0.45, 1), (T - 0.45, 1), (T, 0)))
    P.pitch = -up * a
    P.off = V(0, 0.05 * a, -0.1 * a)
    paw = math.sin(x * 13) * a
    P.feet["fl"] = (0.05 * a, 0.72 * a + 0.08 * paw, 1.5 * a + 0.25 * paw, 1.2 * a)
    P.feet["fr"] = (0.05 * a, 0.60 * a - 0.08 * paw, 1.3 * a - 0.25 * paw, 1.1 * a)
    P.neck, P.head = -0.05 * a, 0.2 * a
    P.jaw = jaw * a * (0.7 + 0.3 * math.sin(x * 34))
    P.nyaw = 0.08 * math.sin(x * 15) * a
    P.tail = (0.3 * a, 0.2 * math.sin(x * 9) * a)


def make_clips(c, k, lens, looping):
    def fn(rig):
        out = {}
        for name, T in lens.items():
            n = int(round(T * 30)) + 1
            qs, locs = [], []
            for i in range(n):
                t = i / (n - 1)
                P = pose_at(k, name, t, T)
                D = quad.solve(rig, P)
                if "after" in k:
                    k["after"](rig, D, P, name, t, T)
                q, loc = quad.to_basis(rig, D, P.off)
                qs.append(q)
                locs.append(loc)
            tracks = {}
            for b in rig.names:
                q = np.array([f[b] for f in qs])
                for j in range(1, n):
                    if q[j] @ q[j - 1] < 0:
                        q[j] = -q[j]
                tracks[b] = dict(q=q, p=np.array([f[b] for f in locs]) if b == "hips" else None)
            out[name] = dict(len=T, loop=name in looping, n=n, tracks=tracks)
        return out
    c.clips = fn


LOOPING = ("idle", "walk", "trot", "run", "charge", "fly", "glide")


def meta(cid, seat, k):
    """Asiento (Godot) y metros por ciclo -> data/monturas_arte.json."""
    try:
        d = json.load(open(DATA))
    except (OSError, ValueError):
        d = {}
    d[cid] = dict(asiento=[0.0, seat[1], seat[0]], metros={n: stride(k[n]) for n in ("walk", "trot", "run") if n in k})
    json.dump(d, open(DATA, "w"), indent=1)


def creature(cid, tex, B, seat, k, lens, emis=2.0):
    c = core.Creature(cid, tex=tex, emis=emis)
    c.bones = B
    c.hands = ("paw_fr", "paw_fl")
    c.mouth, c.centre, c.core = tuple(B["head"][2]), (0, 0, seat[1] * 0.72), None
    c.seat = seat  # (y, z) de construcción
    c.outward = True
    make_clips(c, k, lens, LOOPING)
    meta(cid, seat, k)
    return c


BASE = dict(idle=3.2, walk=1.1, run=0.52, jump=0.7, call=1.5)
leather = dict(c="4a2a17", c2="2a170d", rough=0.55, kind="plain", hi=0.7)


def legs_hoofed(b, B, H, s, r, coat, hoof, cloven=False):
    """Patas con caña, tendón, nudo y casco. r = grosores por especie."""
    x = 1 if s == "l" else -1
    for leg in ("f", "h"):
        L = leg + s
        fore = leg == "f"
        up, lo, hk, pw = H(f"upper_{L}"), H(f"lower_{L}"), H(f"hock_{L}"), H(f"paw_{L}")
        if fore:
            sc = H(f"scap_{L}")
            b.cap(sc, up, r["sh"], r["sh"] * 0.85, bone=f"scap_{L}", squash=(0.65, 1, 1), k=0.09)
            b.cap(up, lo, r["sh"] * 0.8, r["arm"], bone=f"upper_{L}", squash=(0.8, 1, 1), k=0.06)
            b.cap(lo, hk, r["arm"], r["knee"] * 0.8, bone=f"lower_{L}", k=0.04)
            b.cap(lo + (0, 0.03, -0.02), lo * 0.45 + hk * 0.55, r["arm"] * 0.7, 0.01, bone=f"lower_{L}", k=0.03)
        else:
            b.cap(up + (0, 0, -0.04), lo, r["thigh"], r["thigh"] * 0.55, bone=f"upper_{L}", squash=(0.62, 1, 1), k=0.09)
            b.cap(up + (0, 0.18, -0.08), hk + (0, -0.02, 0.1), r["thigh"] * 0.55, r["knee"], bone=f"lower_{L}", squash=(0.65, 1, 1), k=0.05)
            b.cap(lo, hk, r["arm"], r["knee"] * 0.85, bone=f"lower_{L}", squash=(0.75, 1, 1), k=0.04)
            b.cap(hk + (0, 0.035, 0.04), hk, r["knee"] * 0.55, r["knee"] * 0.7, bone=f"hock_{L}", k=0.02)
        b.ell(hk + (0, -0.008, 0), (r["knee"] * 0.95, r["knee"], r["knee"] * 1.35), bone=f"hock_{L}", k=0.02)
        b.cap(hk, pw, r["cannon"], r["cannon"] * 0.95, bone=f"hock_{L}", k=0.012)
        b.cap(hk + (0, r["cannon"] * 1.15, -0.06), pw + (0, r["cannon"] * 1.05, 0.03), r["cannon"] * 0.5, r["cannon"] * 0.55,
              bone=f"hock_{L}", k=0.012)  # tendón
        b.ell(pw + (0, 0.008, 0), (r["fet"], r["fet"] * 1.1, r["fet"]), bone=f"paw_{L}", k=0.015)
        low = V(pw[0], pw[1] - 0.075, 0)
        b.cap(pw, low + (0, 0.025, 0.09), r["cannon"] * 1.05, r["cannon"] * 1.1, bone=f"paw_{L}", k=0.012)
        for dx in ((-0.5, 0.5) if cloven else (0.0,)):
            h = r["hoof"]
            off = V(dx * h, 0, 0)
            b.cap(low + off + (0, 0.02, 0.085), low + off + (0, -0.012, 0.012), h * (0.5 if cloven else 0.68),
                  h * (0.62 if cloven else 1.0), bone=f"paw_{L}", mat=hoof, k=0.006, squash=(1, 1.08, 1))
    return x


def ground_cut(b):
    b.box((0, 0, -0.3), (1.5, 2.5, 0.3), sub=True, k=0.004, round_=0.002)


# ---------------------------------------------------------------- caballo
def horse():
    j = dict(f=[(0.14, -0.45, 1.45), (0.19, -0.77, 1.17), (0.20, -0.47, 0.93), (0.175, -0.59, 0.50), (0.175, -0.59, 0.165), (0.175, -0.70, 0.04)],
             h=[(0.18, 0.66, 1.34), (0.23, 0.42, 0.96), (0.19, 0.92, 0.60), (0.18, 0.86, 0.165), (0.18, 0.75, 0.04)])
    back = dict(hips=V(0, 0.60, 1.36), mid=V(0, 0.05, 1.36), neck=V(0, -0.66, 1.42), head=V(0, -1.20, 1.90), nose=V(0, -1.66, 1.56),
                jaw=(V(0, -1.30, 1.78), V(0, -1.63, 1.50)), tail=[V(0, 1.04, 1.48), V(0, 1.24, 1.38), V(0, 1.34, 1.08), V(0, 1.38, 0.55)])
    B = bones(j, back)
    rein_bones(B, (0.035, -0.24, 1.63))
    k = dict(walk=dict(duty=0.64, amp=0.40, lift=0.12, cf=1.25, ch=0.55, drop=-0.05),
             trot=dict(duty=0.44, amp=0.42, lift=0.20, cf=1.7, ch=0.7, drop=-0.09),
             run=dict(duty=0.28, amp=0.52, lift=0.28, cf=1.8, ch=0.8, drop=-0.13),
             neck=0.0, stretch=0.24, flex=0.11, rock=0.075, flag=0.55, call=lambda P, t, x, T: rear(P, x, T))
    c = creature("caballo", 2048, B, (0.02, 1.575), k, dict(BASE, trot=0.7))
    H = lambda n: V(*B[n][1])
    blaze = [((0, -1.45, 1.80), (0.035, 0.12, 0.12), "d8cdbb"), ((0, -1.36, 1.93), (0.05, 0.08, 0.07), "d8cdbb")]
    c.mats = dict(
        coat=dict(c="55260f", c2="3a190b", kind="fur", rough=0.62, hi=0.3, cav=0.7, low=("15100e", 0.45, 0.78), patch=blaze),
        muzzle=dict(c="241815", c2="1a1210", kind="fur", rough=0.6, hi=0.3),
        hoof=dict(c="2b241e", c2="40342a", kind="bone", rough=0.4, hi=0.4),
        hair=dict(c="120d0b", c2="2a1c12", rough=0.55, feather=0.35),
        eye=dict(c="0e0806", rough=0.08, hi=0.2, cav=0.1),
        leather=leather,
        blanket=dict(c="5c1c18", c2="431210", kind="cloth", rough=0.9, trim="b08a3e"),
        brass=dict(c="a8813c", c2="7a5a26", kind="metal", metal=0.9, rough=0.35, rusty=0.3),
    )
    b = c.body("torso", 0.012, 7950, "coat", bone="chest", k=0.11, blend=0.05, noise=((0.002, 14, 3),))
    b.ell((0, -0.47, 1.21), (0.285, 0.40, 0.39), bone="chest")
    b.ell((0, -0.73, 1.19), (0.185, 0.19, 0.23), bone="chest", k=0.08)
    b.ell((0, -0.46, 1.485), (0.085, 0.24, 0.125), bone="chest", k=0.09)            # cruz
    b.cap((0, -0.35, 1.19), (0, 0.45, 1.22), 0.305, 0.285, bone="spine1", squash=(1, 1, 0.99))
    b.ell((0, 0.04, 1.11), (0.315, 0.47, 0.275), bone="spine1", k=0.09)             # vientre
    b.ell((0, 0.68, 1.31), (0.30, 0.39, 0.30), (-6, 0, 0), bone="hips")               # grupa
    for x in (-1, 1):
        b.ell((x * 0.13, 0.82, 1.24), (0.17, 0.26, 0.28), bone="hips", k=0.07)      # nalgas
        b.ell((x * 0.17, -0.62, 1.20), (0.11, 0.17, 0.27), (28, 0, 0), bone=f"scap_f{'l' if x > 0 else 'r'}", k=0.07)
    # cuello: cresta arriba, garganta fina
    b.cap((0, -0.66, 1.33), (0, -1.19, 1.84), 0.215, 0.11, bone="neck", squash=(0.74, 1, 1), k=0.12)
    b.cap((0, -0.52, 1.50), (0, -1.17, 1.965), 0.085, 0.052, bone="neck", squash=(0.7, 1, 1), k=0.09)
    b.ell((0, -1.27, 1.885), (0.11, 0.145, 0.135), (38, 0, 0), bone="head", k=0.05)
    b.ell((0, -1.33, 1.785), (0.082, 0.13, 0.115), (35, 0, 0), bone="head", k=0.05)  # carrillo
    b.cap((0, -1.31, 1.875), (0, -1.63, 1.60), 0.097, 0.063, bone="head", squash=(0.85, 1, 1), k=0.04)
    b.ell((0, -1.655, 1.567), (0.068, 0.085, 0.070), (40, 0, 0), bone="head", mat="muzzle", k=0.035)
    for s, x in (("l", 1), ("r", -1)):
        ear(c, f"ear{s}", (x * 0.066, -1.245, 1.975), (x * 0.108, -1.215, 2.14), 0.088, "coat", "muzzle")
        b.cap((x * 0.085, -1.33, 1.945), (x * 0.075, -1.42, 1.885), 0.030, 0.020, bone="head", k=0.02)  # arcada
        b.ell((x * 0.112, -1.365, 1.895), (0.018, 0.033, 0.024), bone="head", mat="eye", k=0.004)
        b.ell((x * 0.055, -1.735, 1.575), (0.022, 0.030, 0.018), (35, 0, x * 20), sub=True, k=0.008, mat="muzzle")
        legs_hoofed(b, B, H, s, dict(sh=0.135, arm=0.085, knee=0.054, cannon=0.035, fet=0.048, hoof=0.078, thigh=0.19), "coat", "hoof")
    b.cap((0, -1.62, 1.50), (0, -1.73, 1.52), 0.006, 0.006, sub=True, k=0.006, mat="muzzle")  # boca
    pts = [H(f"tail{i}") for i in (1, 2, 3)]
    b.cap(pts[0] - (0, 0.08, 0.02), pts[1], 0.075, 0.045, bone="tail1", k=0.05)
    b.cap(pts[1], pts[2], 0.045, 0.02, bone="tail2", k=0.02)
    ground_cut(b)

    surf = Surf(b)
    rng = np.random.default_rng(7)
    hw = mix_w([(-1.35, "head"), (-1.12, "head"), (-0.95, "neck"), (-0.75, "neck"), (-0.45, "chest")])
    # crin: cae hacia la izquierda del cuello, algunos mechones del otro lado
    crest = [V(0, -1.20, 2.005), V(0, -1.04, 1.965), V(0, -0.85, 1.83), V(0, -0.66, 1.68), V(0, -0.48, 1.615)]
    for x in (-1, 1):  # masa de la cerviz: tapa los huecos entre mechones
        c.sheet(cord(f"mane_base{x}", [p + (x * 0.035, 0.01, -0.028 if x > 0 else -0.045) for p in crest], 0.036, hw, "hair", n=14, seg=5))
    for i in range(58):
        a = garb_point(crest, i / 57) + (0, rng.uniform(-0.02, 0.02), 0.0)
        x = -1 if i % 4 == 3 else 1
        L = (0.30 if x > 0 else 0.15) * rng.uniform(0.75, 1.2)
        side = (x * rng.uniform(0.10, 0.14))
        c.sheet(ribbon(f"mane{i}", [a + (0, -0.02, -0.004), a + (side * 0.7, 0.09, -0.02), a + (side * 1.0, 0.19, -L * 0.62),
                                    a + (side * 0.95, 0.27, -L)], 0.13, (0, 1, 0.25), hw, "hair", n=5))
    for i in range(7):  # tupé
        x = (i - 3) * 0.013
        a = V(x * 0.6, -1.26, 2.005)
        c.sheet(ribbon(f"fore{i}", [a, a + (x * 0.6, -0.08, -0.005), a + (x, -0.13, -0.07), a + (x * 1.3, -0.15, -0.16)], 0.028,
                       (1, 0, 0), lambda p: {"head": 1.0}, "hair", n=5))
    tw = mix_w([(1.10, "tail1"), (1.26, "tail2"), (1.40, "tail3")])

    def tail_w(p):
        z = p[2]
        if z > 1.30:
            return {"tail1": 1.0}
        u = float(np.clip((1.30 - z) / 0.55, 0, 1))
        return {"tail2": 1 - u, "tail3": u} if 0 < u < 1 else {"tail3" if u else "tail2": 1.0}
    for i in range(48):
        ang, rr = rng.uniform(0, TAU), rng.uniform(0.3, 1.0)
        dx, dy = math.cos(ang) * rr, math.sin(ang) * rr
        a = H("tail1") + V(dx * 0.05, rng.uniform(-0.03, 0.18), rng.uniform(-0.1, 0.02))
        c.sheet(ribbon(f"tl{i}", [a, a + (dx * 0.10, 0.20, -0.08), V(dx * 0.17, 1.40 + dy * 0.10, 0.90),
                                  V(dx * 0.13, 1.40 + dy * 0.13, rng.uniform(0.34, 0.62))], 0.085, (-dy, dx, 0), tail_w, "hair", n=7))
    if BARE:
        return c
    # mantilla, montura, cincha, pecho
    c.sheet(surf.pad("mantle", -0.33, 0.36, -1.65, 1.65, "blanket", off=0.014))
    sad = c.body("saddle", 0.008, 900, "leather", bone="spine1", k=0.035)
    sad.ell((0, 0.02, 1.515), (0.17, 0.25, 0.055))
    for x in (-1, 1):
        sad.ell((x * 0.21, -0.02, 1.43), (0.075, 0.19, 0.085), (0, x * 42, 0), k=0.04)  # faldones
    sad.cap((-0.09, -0.21, 1.545), (0.09, -0.21, 1.545), 0.032, k=0.04)   # arzón delantero
    sad.cap((0, -0.23, 1.55), (0, -0.25, 1.63), 0.028, 0.024)             # perilla
    sad.ell((0, -0.25, 1.64), (0.040, 0.040, 0.022), mat="brass", k=0.008)
    sad.cap((-0.13, 0.245, 1.55), (0, 0.27, 1.615), 0.035, k=0.04)        # borrén trasero
    sad.cap((0.13, 0.245, 1.55), (0, 0.27, 1.615), 0.035, k=0.04)
    c.sheet(surf.ring("cinch", -0.20, "leather", 0.085, off=0.024, z=1.2))
    c.sheet(surf.ring("breast", -0.80, "leather", 0.05, off=0.022, z=1.22, a0=-2.0, a1=2.0, lean=0.45))
    cw = lambda p: {"spine1": 1.0}
    for x in (-1, 1):
        top, low = V(x * 0.30, -0.05, 1.42), V(x * 0.40, -0.14, 0.96)
        c.sheet(cord(f"stl{x}", [top, V(x * 0.385, -0.08, 1.22), low], 0.018, cw, "leather", n=8))
        c.sheet(ring(f"stp{x}", low + (0, 0, -0.06), 0.065, 0.010, (0, 1, 0.1), "spine1", "brass"))
    bridle(c, surf, muzzle=(-1.58, 1.62), pommel=V(0, -0.24, 1.63), head_bone_y=-1.2)
    return c


def bridle(c, surf, muzzle, pommel, head_bone_y):
    """Brida: muserola, carrilleras, frontalera, bocado y riendas hasta la perilla."""
    my, mz = muzzle
    head = lambda p: {"head": 1.0}

    def loop(name, centre, axis, r_max=0.3, n=22, width=0.011):
        """Correa cerrada alrededor de la cabeza, en el plano normal a `axis`."""
        c0, a = V(*centre), V(*axis) / np.linalg.norm(axis)
        u = V(1, 0, 0)
        w = np.cross(a, u)
        pts = []
        for t in np.linspace(0, TAU, n + 1):
            d = u * math.cos(t) + w * math.sin(t)
            r = np.arange(r_max, 0.0, -0.003)
            inside = np.nonzero(surf.g(c0 + d * r[:, None]) < 0)[0]
            pts.append(c0 + d * ((r[inside[0]] if len(inside) else 0.05) + 0.008))
        return sdf.tube(name, pts[:-1], width, "head", "leather", seg=4, closed=True)

    face = V(0, -0.33, -0.28)
    face /= np.linalg.norm(face)
    c.sheet(loop("noseband", (0, my, mz), face))
    c.sheet(loop("throat", (0, head_bone_y - 0.10, mz + 0.23), (0, -0.75, -0.66)))
    for x in (-1, 1):
        bit = V(x * 0.092, -1.665, 1.53)
        cheek = [bit, surf.pt(-1.47, x * 1.57, 0.008, z=1.74), surf.pt(-1.32, x * 1.2, 0.008, z=1.86),
                 surf.pt(-1.245, x * 0.55, 0.012, z=1.91)]
        c.sheet(cord(f"cheek{x}", cheek, 0.010, head, "leather", n=10))
        c.sheet(ring(f"bit{x}", bit + (x * 0.008, 0, 0), 0.030, 0.007, (1, 0, 0), "head", "brass"))
        hand = "rein_l" if x > 0 else "rein_r"
        stops = mix_w([(-1.66, "head"), (-1.35, "head"), (-0.95, "neck"), (-0.62, "chest"), (pommel[1], hand), (0.2, hand)])
        rein = [bit, V(x * 0.20, -1.38, 1.70), V(x * 0.215, -0.95, 1.69), V(x * 0.16, -0.55, 1.69), pommel + (x * 0.035, 0, 0), pommel + (x * 0.045, 0.05, -0.05)]
        c.sheet(cord(f"rein{x}", rein, 0.0095, stops, "leather", n=26))


# ---------------------------------------------------------------- buey
def ox():
    j = dict(f=[(0.27, -0.45, 1.38), (0.34, -0.74, 1.04), (0.35, -0.42, 0.82), (0.32, -0.54, 0.43), (0.32, -0.54, 0.15), (0.32, -0.65, 0.04)],
             h=[(0.28, 0.62, 1.20), (0.34, 0.40, 0.83), (0.31, 0.86, 0.52), (0.30, 0.78, 0.15), (0.30, 0.67, 0.04)])
    back = dict(hips=V(0, 0.55, 1.25), mid=V(0, 0.05, 1.25), neck=V(0, -0.72, 1.30), head=V(0, -1.20, 1.38), nose=V(0, -1.55, 1.00),
                jaw=(V(0, -1.25, 1.18), V(0, -1.50, 0.92)), tail=[V(0, 0.98, 1.40), V(0, 1.12, 1.18), V(0, 1.14, 0.85), V(0, 1.15, 0.45)])
    B = bones(j, back)

    def moo(P, t, x, T):
        a = float(kf(x, (0, 0), (0.3, 1), (T - 0.35, 1), (T, 0)))
        P.neck, P.head, P.hyaw = -0.45 * a, -0.45 * a, 0.0
        P.jaw = a * (0.5 + 0.06 * math.sin(x * 22))
        P.off = V(0, -0.03 * a, -0.02 * a)
        P.spine = -0.03 * a
        P.tail = (0.2 * a, 0.25 * math.sin(x * 7) * a)
    k = dict(walk=dict(duty=0.68, amp=0.31, lift=0.09, cf=1.0, ch=0.45, drop=-0.04),
             trot=dict(duty=0.48, amp=0.34, lift=0.14, cf=1.3, ch=0.55, drop=-0.06),
             run=dict(duty=0.34, amp=0.40, lift=0.20, cf=1.4, ch=0.6, drop=-0.09),
             stretch=0.16, flex=0.09, rock=0.06, flag=0.5, call=moo, scap_k=0.25)
    c = creature("buey", 2048, B, (0.08, 1.575), k, dict(BASE, walk=1.3, trot=0.78, run=0.6, charge=0.56, call=1.6))
    H = lambda n: V(*B[n][1])
    c.mats = dict(
        coat=dict(c="867060", c2="6c594a", kind="fur", rough=0.85, hi=0.35, low=("3c3027", 0.3, 0.75)),
        pale=dict(c="b8a48c", c2="968069", kind="fur", rough=0.85, hi=0.3),
        muzzle=dict(c="2c2220", c2="4a3330", kind="hide", rough=0.18, hi=0.35),
        hoof=dict(c="241e19", c2="3a3027", kind="bone", rough=0.45, hi=0.4),
        horn=dict(c="e6d9ba", c2="bba685", kind="bone", rough=0.35, hi=0.6, low=("2b2219", 1.0, 1.02)),
        horntip=dict(c="2e241a", c2="4a3a28", kind="bone", rough=0.35, hi=0.6),
        hair=dict(c="3b2f25", c2="57473a", rough=0.8, feather=0.3),
        ruff=dict(c="5e4d40", c2="76624f", rough=0.85, feather=0.15),
        eye=dict(c="100a07", rough=0.08, cav=0.1),
        leather=leather,
        blanket=dict(c="4d5138", c2="353927", kind="cloth", rough=0.95, trim="9a7b42"),
        blanket2=dict(c="6a2a1f", c2="4a1a14", kind="cloth", rough=0.95),
        canvas=dict(c="7a6444", c2="55422c", kind="cloth", rough=0.92),
        rope=dict(c="a58c5c", c2="7b6440", kind="cloth", rough=0.95),
        brass=dict(c="8a6c34", c2="5a4420", kind="metal", metal=0.9, rough=0.4, rusty=0.5),
    )
    b = c.body("torso", 0.014, 7000, "coat", bone="chest", k=0.13, blend=0.06, noise=((0.004, 12, 5), (0.0015, 40, 6)))
    b.ell((0, -0.40, 1.13), (0.49, 0.48, 0.44), bone="chest")
    b.ell((0, -0.54, 1.47), (0.24, 0.29, 0.20), bone="chest", k=0.11)              # giba
    b.ell((0, -0.76, 1.08), (0.33, 0.27, 0.33), bone="chest")
    b.ell((0, 0.10, 1.08), (0.50, 0.58, 0.43), bone="spine1")
    b.cap((0, -0.3, 1.30), (0, 0.6, 1.32), 0.20, 0.18, bone="spine1", squash=(1.8, 1, 1))
    b.ell((0, 0.66, 1.21), (0.40, 0.37, 0.33), bone="hips")
    for x in (-1, 1):
        b.ell((x * 0.20, 0.80, 1.10), (0.20, 0.25, 0.30), bone="hips", k=0.08)
    # cuello corto y ancho + papada
    b.cap((0, -0.72, 1.26), (0, -1.18, 1.34), 0.29, 0.18, bone="neck", squash=(0.85, 1, 1))
    b.cap((0, -0.66, 1.46), (0, -1.14, 1.46), 0.13, 0.09, bone="neck", squash=(0.9, 1, 1), k=0.1)
    b.ell((0, -0.93, 0.93), (0.06, 0.29, 0.31), (-22, 0, 0), bone="neck", mat="pale", k=0.09)
    b.ell((0, -0.76, 0.76), (0.065, 0.22, 0.17), bone="chest", mat="pale", k=0.08)
    # testuz ancha y hocico húmedo
    b.ell((0, -1.28, 1.36), (0.20, 0.17, 0.17), (28, 0, 0), bone="head", k=0.07)
    b.cap((0, -1.30, 1.33), (0, -1.50, 1.08), 0.14, 0.105, bone="head", squash=(1.1, 1, 1), k=0.06)
    b.ell((0, -1.54, 1.05), (0.13, 0.09, 0.095), (40, 0, 0), bone="head", mat="muzzle", k=0.035)
    b.cap((0, -1.26, 1.18), (0, -1.48, 0.97), 0.085, 0.07, bone="jaw", mat="pale", squash=(1.2, 1, 0.8), k=0.02)
    b.cap((-0.12, -1.55, 0.995), (0.12, -1.55, 0.995), 0.008, sub=True, k=0.01, mat="muzzle")
    for s, x in (("l", 1), ("r", -1)):
        b.ell((x * 0.065, -1.615, 1.085), (0.028, 0.035, 0.022), (40, 0, x * 25), sub=True, k=0.01, mat="muzzle")
        b.cap((x * 0.17, -1.36, 1.46), (x * 0.13, -1.45, 1.36), 0.045, 0.03, bone="head", k=0.03)
        b.ell((x * 0.178, -1.415, 1.385), (0.022, 0.030, 0.022), bone="head", mat="eye", k=0.004)
        b.cap((x * 0.18, -1.22, 1.38), (x * 0.38, -1.18, 1.30), 0.052, 0.072, bone="head", squash=(1, 0.45, 1), k=0.03)  # orejas
        b.cap((x * 0.38, -1.18, 1.30), (x * 0.45, -1.17, 1.28), 0.072, 0.008, bone="head", squash=(1, 0.45, 1), k=0.02)
        legs_hoofed(b, B, H, s, dict(sh=0.19, arm=0.125, knee=0.085, cannon=0.062, fet=0.078, hoof=0.115, thigh=0.27), "coat", "hoof", cloven=True)
    pts = [H(f"tail{i}") for i in (1, 2, 3)] + [V(*B["tail3"][2])]
    b.limb(pts, [0.07, 0.045, 0.03, 0.022], ["tail1", "tail2", "tail3"], k=0.02)
    ground_cut(b)
    horns = c.body("horns", 0.008, 1000, "horn", bone="head", rigid="head", k=0.015)
    for x in (-1, 1):
        p = [(x * 0.13, -1.25, 1.49), (x * 0.33, -1.25, 1.53), (x * 0.50, -1.29, 1.58), (x * 0.58, -1.35, 1.70), (x * 0.56, -1.40, 1.84)]
        horns.limb(p[:4], [0.062, 0.05, 0.038, 0.024], ["head"])
        horns.cap(p[3], p[4], 0.024, 0.004, mat="horntip", k=0.004)
        horns.torus(p[0], 0.058, 0.016, (0, 90, 0))

    surf = Surf(b)
    rng = np.random.default_rng(11)
    for i in range(38):  # flequillo
        x = rng.uniform(-0.13, 0.13)
        a = V(x * 0.8, -1.26 + rng.uniform(-0.04, 0.05), 1.52 - x * x * 1.5)
        c.sheet(ribbon(f"fl{i}", [a, a + (x * 0.25, -0.10, 0.03), a + (x * 0.45, -0.17, -0.03),
                                  a + (x * 0.55, -0.19, -rng.uniform(0.08, 0.15))], 0.045, (1, 0, 0), lambda p: {"head": 1.0}, "hair", n=4))
    nw = mix_w([(-1.15, "neck"), (-0.75, "neck"), (-0.55, "chest")])
    for i in range(30):  # pelambre de la giba y la cerviz
        y = -1.12 + i / 29 * 0.62
        x = rng.uniform(-0.07, 0.07)
        a = surf.pt(y, x * 2.2, -0.004, z=1.25)
        c.sheet(ribbon(f"hm{i}", [a, a + (x * 0.5, 0.04, 0.05), a + (x * 1.1, 0.11, 0.035)], 0.05, (1, 0, 0), nw, "ruff", n=3))
    for i in range(18):  # borla de la cola
        a = V(rng.uniform(-0.025, 0.025), 1.15 + rng.uniform(-0.02, 0.02), 0.60)
        c.sheet(ribbon(f"tt{i}", [a, a + (a[0] * 2, 0.02, -0.15), a + (a[0] * 2.5, rng.uniform(-0.04, 0.05), -0.30)], 0.05,
                       (rng.uniform(-1, 1), 1, 0), lambda p: {"tail3": 1.0}, "hair", n=4))
    if BARE:
        return c
    # montura de carga
    c.sheet(surf.pad("mantle", -0.30, 0.66, -1.75, 1.75, "blanket", off=0.018, nu=22, nv=14))
    c.sheet(surf.ring("cinch", -0.20, "leather", 0.09, off=0.032))
    c.sheet(surf.ring("cinch2", 0.48, "leather", 0.08, off=0.032))
    c.sheet(surf.ring("breast", -0.82, "leather", 0.07, off=0.03, z=1.15, a0=-2.1, a1=2.1, lean=0.3))
    sad = c.body("saddle", 0.01, 700, "leather", bone="spine1", k=0.04)
    sad.ell((0, 0.09, 1.525), (0.22, 0.24, 0.05))
    sad.cap((-0.16, -0.14, 1.55), (0.16, -0.14, 1.55), 0.038)
    sad.cap((0, -0.15, 1.56), (0, -0.18, 1.66), 0.03, 0.026)
    sad.ell((0, -0.18, 1.665), (0.042, 0.042, 0.024), mat="brass", k=0.006)
    sad.cap((-0.18, 0.31, 1.54), (0.18, 0.31, 1.54), 0.045)
    bag = c.body("bags", 0.012, 1000, "canvas", bone="spine1", rigid="spine1", k=0.03, noise=((0.008, 9, 12),))
    for x in (-1, 1):
        bag.box((x * 0.62, 0.20, 1.04), (0.11, 0.27, 0.23), (0, -x * 8, 0), round_=0.09)
        bag.box((x * 0.64, 0.20, 1.22), (0.135, 0.285, 0.075), (0, -x * 8, 0), round_=0.045, mat="leather", k=0.008)
        for y in (0.08, 0.32):
            bag.box((x * 0.775, y, 1.14), (0.012, 0.024, 0.13), (0, -x * 8, 0), round_=0.008, mat="leather", k=0.004)
            bag.ell((x * 0.79, y, 1.07), (0.016, 0.032, 0.032), mat="brass", k=0.003)
    roll = c.body("rolls", 0.01, 700, "blanket2", bone="spine1", rigid="spine1", k=0.008, noise=((0.005, 14, 13),))
    roll.cap((-0.42, 0.46, 1.58), (0.42, 0.46, 1.58), 0.105)
    roll.cap((-0.36, 0.64, 1.56), (0.36, 0.64, 1.56), 0.085, mat="canvas")
    sw = lambda p: {"spine1": 1.0}
    for x in (-0.27, 0.27):
        for y, z, r in ((0.46, 1.58, 0.112), (0.64, 1.56, 0.092)):
            c.sheet(ring(f"tie{x}{y}", (x, y, z), r, 0.012, (1, 0, 0), "spine1", "rope", n=12))
    for x in (-1, 1):
        c.sheet(cord(f"rp{x}", [(x * 0.62, -0.05, 1.29), (x * 0.45, 0.14, 1.56), (x * 0.30, 0.36, 1.66), (x * 0.33, 0.55, 1.66),
                                (x * 0.62, 0.45, 1.29)], 0.013, sw, "rope", n=16))
        c.sheet(cord(f"coil{x}", [(x * 0.73, -0.02, 1.20), (x * 0.82, 0.18, 0.90), (x * 0.73, 0.40, 1.20)], 0.014, sw, "rope"))
    # cabezada con riendas de soga
    head = lambda p: {"head": 1.0}
    nose = [V(math.cos(t) * 0.152, -1.45 + math.sin(t) * 0.085, 1.15 + math.sin(t) * 0.10) for t in np.linspace(0, TAU, 17)[:-1]]
    c.sheet(sdf.tube("nose", nose, 0.016, "head", "leather", seg=4, closed=True))
    stops = mix_w([(-1.5, "head"), (-1.25, "head"), (-0.9, "neck"), (-0.55, "chest")])
    for x in (-1, 1):
        a = V(x * 0.155, -1.45, 1.15)
        c.sheet(cord(f"cheek{x}", [a, (x * 0.205, -1.30, 1.37), (x * 0.14, -1.20, 1.52), (0, -1.19, 1.545)], 0.013, head, "leather", n=10))
        c.sheet(ring(f"bit{x}", a, 0.035, 0.009, (1, 0, 0), "head", "brass"))
        c.sheet(cord(f"rein{x}", [a, (x * 0.36, -1.14, 1.20), (x * 0.36, -0.75, 1.55), (x * 0.20, -0.40, 1.66), (x * 0.03, -0.18, 1.66)],
                     0.013, stops, "rope", n=20))
    return c


# ---------------------------------------------------------------- pantera
def panther():
    j = dict(f=[(0.13, -0.36, 1.10), (0.20, -0.52, 0.83), (0.23, -0.27, 0.56), (0.215, -0.47, 0.11), (0.215, -0.61, 0.035)],
             h=[(0.15, 0.50, 0.99), (0.23, 0.26, 0.66), (0.20, 0.70, 0.38), (0.20, 0.57, 0.09), (0.20, 0.43, 0.035)])
    back = dict(hips=V(0, 0.46, 1.00), mid=V(0, 0.02, 1.00), neck=V(0, -0.54, 1.08), head=V(0, -0.82, 1.27), nose=V(0, -1.11, 1.20),
                jaw=(V(0, -0.92, 1.18), V(0, -1.11, 1.09)), tail=[V(0, 0.68, 1.04), V(0, 0.92, 0.87), V(0, 1.14, 0.68), V(0, 1.38, 0.56), V(0, 1.63, 0.58), V(0, 1.86, 0.75)])
    B = bones(j, back)

    def roar(P, t, x, T):
        a = float(kf(x, (0, 0), (0.3, 1), (T - 0.35, 1), (T, 0)))
        P.off = V(0, 0.08 * a, -0.09 * a)
        P.pitch = 0.04 * a
        P.neck, P.head = -0.12 * a, -0.12 * a
        P.jaw = a * (0.85 + 0.05 * math.sin(x * 40))
        P.nyaw = 0.10 * math.sin(x * 4) * a
        P.spine = 0.1 * a
        P.tail = (0.2 * a, 0.4 * math.sin(x * 8) * a)
    k = dict(walk=dict(duty=0.63, amp=0.34, lift=0.15, cf=0.8, ch=-0.3, kf=0.3, kh=0.3, toe=0.45, drop=-0.08),
             run=dict(duty=0.28, amp=0.46, lift=0.30, cf=1.3, ch=-0.4, kf=0.3, kh=0.3, toe=1.0, drop=-0.10),
             stretch=0.12, flex=0.3, rock=0.11, flag=0.35, call=roar, scap_k=0.3, pant=1.0, neck=0.04, tail_k=0.45)
    c = creature("pantera", 1024, B, (0.0, 1.165), k, dict(BASE, walk=1.0, run=0.48, call=1.4, attack=0.55, pounce=0.6), emis=1.3)
    c.tex = 2048
    H = lambda n: V(*B[n][1])
    fur = dict(c="1d1c22", c2="141319", kind="fur", rough=0.55, hi=0.55, cav=0.6, rosette=("050506", 9.0))
    c.mats = dict(
        coat=fur,
        face=dict(c="222128", c2="17161c", kind="fur", rough=0.6, hi=0.5, cav=0.7),
        muzzle=dict(c="2b252a", c2="1a1619", kind="hide", rough=0.4),
        nose=dict(c="17121a", rough=0.3, hi=0.4),
        mouth=dict(c="3a1418", rough=0.35, cav=0.6),
        tooth=dict(c="cfc4a6", kind="bone", rough=0.3, cav=0.4),
        claw=dict(c="8c8272", c2="4a4238", kind="bone", rough=0.3),
        eye=dict(c="b5d850", glow=("b8d048", 0.8)),
        pupil=dict(c="030403", rough=0.1, cav=0.1),
        whisk=dict(c="8a8890", rough=0.5),
        leather=dict(leather, c="50301c"),
        blanket=dict(c="1f3a36", c2="132622", kind="cloth", rough=0.9, trim="a8833c"),
        brass=dict(c="a8813c", c2="7a5a26", kind="metal", metal=0.9, rough=0.35, rusty=0.3),
    )
    b = c.body("torso", 0.010, 8600, "coat", bone="chest", k=0.065, blend=0.04, noise=((0.002, 18, 8),))
    b.ell((0, -0.32, 0.91), (0.26, 0.35, 0.29), (10, 0, 0), bone="chest")
    b.ell((0, -0.54, 0.95), (0.17, 0.16, 0.20), bone="chest")
    b.cap((0, -0.1, 0.99), (0, 0.4, 1.00), 0.19, 0.175, bone="spine1", squash=(1.05, 1, 1))
    b.ell((0, 0.08, 0.90), (0.18, 0.29, 0.155), bone="spine1", k=0.1)
    b.ell((0, 0.50, 0.98), (0.235, 0.29, 0.22), (-10, 0, 0), bone="hips")
    for s, x in (("l", 1), ("r", -1)):
        sc, up, lo, pw = H(f"scap_f{s}"), H(f"upper_f{s}"), H(f"lower_f{s}"), H(f"paw_f{s}")
        b.ell((x * 0.125, -0.38, 1.085), (0.095, 0.17, 0.115), (30, 0, 0), bone=f"scap_f{s}", k=0.035)  # omóplato
        b.cap(sc, up, 0.13, 0.11, bone=f"scap_f{s}", squash=(0.7, 1, 1), k=0.04)
        b.ell((x * 0.215, -0.42, 0.79), (0.085, 0.12, 0.15), (-30, 0, 0), bone=f"upper_f{s}", k=0.025)  # deltoides/tríceps
        b.cap(up, lo, 0.12, 0.09, bone=f"upper_f{s}", k=0.03)
        b.cap(lo, pw, 0.094, 0.062, bone=f"lower_f{s}", k=0.02)
        b.ell(lo * 0.72 + pw * 0.28 + (0, 0.01, 0), (0.082, 0.085, 0.14), (-22, 0, 0), bone=f"lower_f{s}", k=0.02)
        hp, kn, hk, hw = H(f"upper_h{s}"), H(f"lower_h{s}"), H(f"hock_h{s}"), H(f"paw_h{s}")
        b.ell((x * 0.175, 0.44, 0.86), (0.13, 0.20, 0.24), (-28, 0, 0), bone=f"upper_h{s}", k=0.035)  # muslo
        b.cap(hp, kn, 0.14, 0.085, bone=f"upper_h{s}", squash=(0.75, 1, 1), k=0.04)
        b.cap(kn, hk, 0.10, 0.052, bone=f"lower_h{s}", k=0.02)
        b.cap(kn + (0, 0.14, 0.02), hk + (0, 0.02, 0.06), 0.055, 0.02, bone=f"lower_h{s}", k=0.03)
        b.cap(hk, hw, 0.058, 0.054, bone=f"hock_h{s}", k=0.012)
        for leg, p in (("f", pw), ("h", hw)):
            bone = f"paw_{leg}{s}"
            toe = V(*B[bone][2])
            b.cap(p, toe + (0, 0.03, 0.02), 0.052, 0.06, bone=bone, k=0.02)
            b.ell((p[0], toe[1] + 0.035, 0.052), (0.10, 0.10, 0.056), bone=bone, k=0.02)
            for i in (-1.5, -0.5, 0.5, 1.5):
                t = V(p[0] + i * 0.040, toe[1] - 0.045 + abs(i) * 0.022, 0.033)
                b.ell(t, (0.026, 0.038, 0.031), bone=bone, k=0.01)
                c.sheet(sdf.shard(f"cl{leg}{s}{i}", t + (0, -0.022, 0.006), t + (i * 0.005, -0.068, -0.027), 0.012, bone, "claw", seg=4))
    # cuello grueso y cabeza ancha y corta, con mejillas
    b.cap((0, -0.46, 1.05), (0, -0.84, 1.24), 0.20, 0.135, bone="neck", squash=(0.95, 1, 1), k=0.09)
    b.ell((0, -0.91, 1.285), (0.172, 0.14, 0.132), bone="head", mat="face", k=0.045)
    for x in (-1, 1):
        b.ell((x * 0.118, -0.925, 1.215), (0.092, 0.092, 0.088), bone="head", mat="face", k=0.035)   # mejillas
        b.ell((x * 0.047, -1.055, 1.193), (0.062, 0.062, 0.050), bone="head", mat="muzzle", k=0.018)  # belfos
    b.cap((0, -0.97, 1.28), (0, -1.075, 1.235), 0.072, 0.052, bone="head", mat="face", k=0.03)
    b.ell((0, -1.108, 1.236), (0.042, 0.024, 0.027), bone="head", mat="nose", k=0.006)
    b.cap((0, -0.92, 1.155), (0, -1.05, 1.122), 0.066, 0.045, bone="jaw", mat="muzzle", squash=(1.25, 1, 0.7), k=0.008)
    b.box((0, -1.05, 1.155), (0.10, 0.10, 0.006), (-8, 0, 0), sub=True, k=0.006, mat="mouth", round_=0.003)
    for x in (-1, 1):
        b.cap((x * 0.03, -1.055, 1.272), (x * 0.135, -0.975, 1.345), 0.024, 0.028, bone="head", mat="face", k=0.02)  # ceja
        b.ell((x * 0.078, -1.022, 1.30), (0.032, 0.022, 0.021), (0, 0, x * 25), sub=True, k=0.008, mat="face")
        ear(c, f"ear{x}", (x * 0.112, -0.895, 1.375), (x * 0.162, -0.885, 1.482), 0.115, "face", "muzzle", round_=True)
    keys = [H(f"tail{i}") for i in range(1, 6)] + [V(*B["tail5"][2])]
    keys[0] = keys[0] - (0, 0.08, 0.0)
    n = 15
    for i in range(n):  # S suave: cápsulas cortas sobre la curva, punta algo más gruesa
        r = [float(np.interp(u / n, (0, 0.25, 0.6, 0.86, 1), (0.095, 0.064, 0.055, 0.068, 0.046))) for u in (i, i + 1)]
        b.cap(garb_point(keys, i / n), garb_point(keys, (i + 1) / n), r[0], r[1], bone=f"tail{min(5, int((i + 0.5) / n * 5) + 1)}", k=0.05)
    ground_cut(b)
    for x in (-1, 1):  # ojos, colmillos, bigotes
        ey = c.body(f"eye{x}", 0.004, 110, "eye", bone="head", rigid="head", k=0.001)
        ey.ell((x * 0.076, -1.018, 1.299), (0.027, 0.018, 0.019), (0, 0, x * 25))
        c.sheet(sdf.shard(f"pup{x}", (x * 0.079, -1.035, 1.285), (x * 0.081, -1.037, 1.314), 0.005, "head", "pupil", seg=4))
        for dz, bone, z in ((-0.045, "head", 1.168), (0.035, "jaw", 1.138)):
            c.sheet(sdf.shard(f"fang{x}{bone}", (x * 0.040, -1.07, z), (x * 0.044, -1.082, z + dz), 0.010, bone, "tooth"))
        for i in range(4):
            a = V(x * 0.075, -1.082 + i * 0.012, 1.215 - i * 0.012)
            c.sheet(cord(f"wh{x}{i}", [a, a + (x * 0.11, -0.015, 0.012 - i * 0.006), a + (x * 0.20, 0.03, -0.015 - i * 0.018)], 0.0016,
                         lambda p: {"head": 1.0}, "whisk", n=5, seg=3))
    surf = Surf(b)
    surf.rmax, surf.only = 0.36, ("chest", "neck", "spine1")
    if BARE:
        return c
    # arnés liviano y silla fina
    c.sheet(surf.pad("mantle", -0.20, 0.22, -1.25, 1.25, "blanket", off=0.012, z=0.95, nu=14, nv=8))
    sad = c.body("saddle", 0.0065, 650, "leather", bone="spine1", k=0.028)
    sad.ell((0, 0.01, 1.14), (0.11, 0.17, 0.034))
    sad.cap((-0.07, -0.15, 1.165), (0.07, -0.15, 1.165), 0.024)
    sad.cap((0, -0.155, 1.17), (0, -0.175, 1.225), 0.020, 0.018)
    sad.ell((0, -0.175, 1.228), (0.028, 0.028, 0.016), mat="brass", k=0.004)
    sad.cap((-0.08, 0.17, 1.165), (0.08, 0.17, 1.165), 0.026)
    c.sheet(surf.ring("cinch", -0.14, "leather", 0.055, off=0.018, z=0.93))
    c.sheet(surf.ring("breast", -0.52, "leather", 0.045, off=0.018, z=1.02, a0=-1.45, a1=1.45, lean=0.2))
    c.sheet(surf.ring("collar", -0.66, "leather", 0.06, off=0.018, z=1.13, lean=0.05))
    for x in (-1, 1):
        c.sheet(ring(f"buckle{x}", surf.pt(-0.62, x * 1.0, 0.024, z=1.1), 0.034, 0.008, (x, -0.3, 0.5), "neck", "brass"))
        stops = mix_w([(-0.68, "neck"), (-0.40, "chest"), (-0.15, "chest")])
        c.sheet(cord(f"rein{x}", [surf.pt(-0.66, x * 1.0, 0.02, z=1.12), (x * 0.17, -0.45, 1.27), (x * 0.03, -0.17, 1.23)], 0.008,
                     stops, "leather", n=12))
    return c


def build(cid):
    return dict(caballo=horse, buey=ox, pantera=panther)[cid]()
