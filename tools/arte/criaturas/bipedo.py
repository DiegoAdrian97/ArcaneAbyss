"""Bípedo propio (sin KayKit): huesos libres con los nombres de siempre, FK en ejes de mundo, IK de brazos y piernas.
Frente -Y, izquierda +X, Z arriba. pitch>0 inclina hacia adelante, yaw>0 mira a la izquierda."""
import math

import numpy as np

from anims import LOGICAL, LOOPS, kf
from quad import Rx, Ry, Rz, to_basis

TAU = math.tau
I3 = np.eye(3)
# duración de cada clip (s). Ataques: anticipación hasta 0.8 s, impacto en 1.0 s (lo que espera el juego).
LEN = dict(idle=3.0, walk=1.5, run=0.85, attack_a=1.45, attack_b=1.45, attack_c=1.45, cast=1.45, cast_big=1.45,
           summon=1.5, hit=0.35, stagger=1.0, block=0.5, death=1.7, spawn=1.7, taunt=1.8, dodge=0.45)


def E(p=0.0, y=0.0, r=0.0):
    return Rz(y) @ Ry(r) @ Rx(p)


def bones(J, extra=None):
    """J {nombre: cabeza} del humanoide -> dict de huesos libres. extra {n: (padre, cabeza, cola)}."""
    J = {k: np.array(v, float) for k, v in J.items()}
    B = {}

    def add(n, parent, tail):
        B[n] = (parent, tuple(J[n]), tuple(tail))
    add("root", None, J["root"] + (0, 0, 0.12))
    add("hips", "root", J["spine"])
    add("spine", "hips", J["chest"])
    add("chest", "spine", J["chest"] + (0, 0, 0.25))
    add("head", "chest", J["head"] + (0, 0, 0.18))
    for s in "lr":
        J[f"wrist.{s}"] = J[f"hand.{s}"] * 0.9 + J[f"lowerarm.{s}"] * 0.1
        add(f"upperarm.{s}", "chest", J[f"lowerarm.{s}"])
        add(f"lowerarm.{s}", f"upperarm.{s}", J[f"wrist.{s}"])
        add(f"wrist.{s}", f"lowerarm.{s}", J[f"hand.{s}"])
        add(f"hand.{s}", f"wrist.{s}", J[f"handslot.{s}"])
        add(f"handslot.{s}", f"hand.{s}", J[f"handslot.{s}"] + (0, -0.08, 0))
        add(f"upperleg.{s}", "hips", J[f"lowerleg.{s}"])
        add(f"lowerleg.{s}", f"upperleg.{s}", J[f"foot.{s}"])
        add(f"foot.{s}", f"lowerleg.{s}", J[f"toes.{s}"])
        add(f"toes.{s}", f"foot.{s}", J[f"toes.{s}"] + (0, -0.08, 0))
    B.update(extra or {})
    return B


class Pose:
    def __init__(self):
        self.root_off, self.root = np.zeros(3), I3
        self.off = np.zeros(3)                       # cadera
        self.hips = self.spine = self.chest = self.head = I3
        self.hand = dict(l=np.zeros(3), r=np.zeros(3))     # corrimiento de la muñeca, en el marco del pecho
        self.wrist = dict(l=I3, r=I3)
        self.aim = {}
        self.foot = dict(l=np.zeros(3), r=np.zeros(3))     # corrimiento del tobillo, en el mundo
        self.sole = dict(l=0.0, r=0.0)                     # pitch del pie
        self.local = {}                                    # huesos extra: matriz en ejes de mundo del reposo


def _frame(d, pole):
    x = d / np.linalg.norm(d)
    y = pole - x * (pole @ x)
    y /= np.linalg.norm(y)
    return np.column_stack([x, y, np.cross(x, y)])


def _ik(a, b_rest, c_rest, a_rest, target, D, default_pole):
    """Dos huesos a->b->c. Devuelve (D1, D2, codo). D: giro del cuerpo que arrastra el polo."""
    l1, l2 = np.linalg.norm(b_rest - a_rest), np.linalg.norm(c_rest - b_rest)
    line = (c_rest - a_rest) / np.linalg.norm(c_rest - a_rest)
    pole = (b_rest - a_rest) - line * ((b_rest - a_rest) @ line)
    if np.linalg.norm(pole) < 0.015:
        pole = np.array(default_pole, float)
    d = target - a
    dist = float(np.clip(np.linalg.norm(d), abs(l1 - l2) + 0.01, (l1 + l2) * 0.999))
    u = d / np.linalg.norm(d)
    p = D @ pole
    p -= u * (p @ u)
    p /= np.linalg.norm(p)
    cos = np.clip((l1 ** 2 + dist ** 2 - l2 ** 2) / (2 * l1 * dist), -1, 1)
    mid = a + u * l1 * cos + p * l1 * math.sqrt(1 - cos * cos)
    end = a + u * dist
    D1 = _frame(mid - a, p) @ _frame(b_rest - a_rest, pole).T
    D2 = _frame(end - mid, p) @ _frame(c_rest - b_rest, pole).T
    return D1, D2, mid


def solve(rig, P):
    """-> (D por hueso, posiciones, corrimientos locales de root y cadera)."""
    ix, head = rig.ix, rig.head
    n = len(rig.names)
    D, pos = [None] * n, [None] * n
    H = lambda b: head[ix[b]]

    def put(b, d, p=None):
        i = ix[b]
        par = rig.parent[i]
        pos[i] = p if p is not None else pos[par] + D[par] @ (head[i] - head[par])
        D[i] = d
    put("root", P.root, H("root") + P.root_off)
    put("hips", P.root @ P.hips)
    off = P.off.copy()
    # si algún pie queda fuera de alcance, baja la cadera: los pies no flotan
    feet = {s: P.root @ (H(f"foot.{s}") + P.foot[s]) + P.root_off for s in "lr"}
    for _ in range(3):
        pos[ix["hips"]] = pos[ix["root"]] + P.root @ (H("hips") - H("root") + off)
        for s in "lr":
            hip = pos[ix["hips"]] + D[ix["hips"]] @ (H(f"upperleg.{s}") - H("hips"))
            L = np.linalg.norm(H(f"lowerleg.{s}") - H(f"upperleg.{s}")) + np.linalg.norm(H(f"foot.{s}") - H(f"lowerleg.{s}"))
            d = hip - feet[s]
            extra = np.linalg.norm(d) - L * 0.995
            if extra > 0:
                off[2] -= extra * 1.2
    put("spine", D[ix["hips"]] @ P.spine)
    put("chest", D[ix["spine"]] @ P.chest)
    put("head", D[ix["chest"]] @ P.head)
    Dc = D[ix["chest"]]
    for s in "lr":
        a = f"upperarm.{s}"
        sh = pos[ix["chest"]] + Dc @ (H(a) - H("chest"))
        target = sh + Dc @ (H(f"hand.{s}") - H(a) + P.hand[s])
        D1, D2, mid = _ik(sh, H(f"lowerarm.{s}"), H(f"hand.{s}"), H(a), target, Dc, (0, 1, 0))
        put(a, D1, sh)
        put(f"lowerarm.{s}", D2, mid)
        put(f"wrist.{s}", D2)
        put(f"hand.{s}", Dc @ P.aim[s] if s in P.aim else D2 @ P.wrist[s])     # aim: mano (y arma) orientada desde el pecho
        put(f"handslot.{s}", D[ix[f"hand.{s}"]])
        a = f"upperleg.{s}"
        hip = pos[ix["hips"]] + D[ix["hips"]] @ (H(a) - H("hips"))
        D1, D2, mid = _ik(hip, H(f"lowerleg.{s}"), H(f"foot.{s}"), H(a), feet[s], D[ix["hips"]], (0, -1, 0))
        put(a, D1, hip)
        put(f"lowerleg.{s}", D2, mid)
        put(f"foot.{s}", P.root @ Rx(P.sole[s]))
        put(f"toes.{s}", D[ix[f"foot.{s}"]])
    for i, name in enumerate(rig.names):
        if D[i] is None:
            par = rig.parent[i]
            put(name, D[par] @ P.local.get(name, I3))
    loc = dict(root=rig.R[ix["root"]].T @ P.root_off,
               hips=rig.R[ix["hips"]].T @ (D[ix["root"]].T @ (pos[ix["hips"]] - pos[ix["root"]]) - (H("hips") - H("root"))))
    return D, pos, loc


def step(p, duty, amp, lift):
    """Paso: apoyo (de -amp a +amp pegado al piso) y vuelo. -> (dy, dz)."""
    p %= 1.0
    if p < duty:
        return -amp + 2 * amp * p / duty, 0.0
    s = (p - duty) / (1 - duty)
    e = s * s * (3 - 2 * s)
    return amp - 2 * amp * e, lift * math.sin(math.pi * s)


def v(*a):
    return np.array(a, float)


def clips(rig, pose, ground=None, dur=None, apoyar=("death",)):
    """pose(nombre, t, x=segundos) -> Pose. ground(D, pos) -> z mínima de la malla (apoya la caída en el piso)."""
    out = {}
    for name in LOGICAL:
        T = (dur or {}).get(name, LEN[name])
        n = int(round(T * 30)) + 1
        qs, locs = [], []
        for i in range(n):
            t = i / (n - 1)
            P = pose(name, t, t * T)
            D, pos, loc = solve(rig, P)
            if ground and name in apoyar:
                z = ground(D, pos)
                P.root_off = P.root_off - (0, 0, z)
                D, pos, loc = solve(rig, P)
            q, _ = to_basis(rig, D, np.zeros(3))
            qs.append(q)
            locs.append(loc)
        tracks = {}
        for b in rig.names:
            q = np.array([f[b] for f in qs])
            for k in range(1, n):
                if q[k] @ q[k - 1] < 0:
                    q[k] = -q[k]
            tracks[b] = dict(q=q, p=np.array([f[b] for f in locs]) if b in ("root", "hips") else None)
        out[name] = dict(len=T, loop=name in LOOPS, n=n, tracks=tracks)
    return out


def arc(x, *keys):
    """Claves (segundos, valor) con suavizado."""
    return kf(x, *keys)
