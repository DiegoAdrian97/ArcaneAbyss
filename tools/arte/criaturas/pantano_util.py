"""Común a los seis del Marjal: paleta, piezas, raíces/colgajos y animación de esqueletos libres (FK + IK de dos tramos).
Frente -Y, izquierda +X, Z arriba. Rx(+) baja lo que apunta al frente, Rz(+) lo gira a la izquierda."""
import math

import numpy as np

import bipedo as bp
import core
import sdf
from anims import LOGICAL, LOOPS, kf
from quad import Rx, Ry, Rz, m2q

TAU = math.tau
I3 = np.eye(3)
ACIDO = "a8ff30"


def v(*a):
    return np.array(a, float)


def E(p=0.0, y=0.0, r=0.0):
    return Rz(y) @ Ry(r) @ Rx(p)


def nueva(cid, emis=5.0):
    c = core.Creature(cid, tex=1024, emis=emis)
    c.propio, c.outward, c.ligero, c.regional = True, True, True, True
    c.apagados = ["elite"]
    c.mats = dict(
        barro=dict(c="261d13", c2="43341d", kind="hide", rough=0.32, bump=1.6, hi=0.8),
        piel=dict(c="34402a", c2="575126", c2s=9.0, kind="hide", rough=0.5, bump=2.0, hi=0.9, moss=0.35, moss_c="4a5a1e"),
        vientre=dict(c="a08c4e", c2="6e5a32", c2s=10.0, kind="hide", rough=0.55, bump=1.3),
        musgo=dict(c="52661f", c2="2c3a10", c2s=16.0, kind="fur", rough=0.95, bump=2.4, hi=0.8),
        madera=dict(c="51382a", c2="2b1f14", c2s=12.0, kind="bone", rough=0.9, bump=2.6, moss=0.5, moss_c="49571f"),
        hueso=dict(c="d4c283", c2="9a814a", kind="bone", rough=0.55, hi=0.9, bump=1.4),
        carne=dict(c="a9502c", c2="bd8a36", c2s=12.0, kind="hide", rough=0.45, bump=1.4, hi=0.8),
        ocre=dict(c="c0933c", c2="8f4a26", c2s=14.0, kind="hide", rough=0.6, bump=1.2),
        oscuro=dict(c="120c08", rough=0.9),
        alga=dict(c="45682a", c2="1f3416", c2s=20.0, kind="cloth", rough=0.4),
        baba=dict(c="708226", c2="3c4a18", rough=0.12, hi=0.9),
        acido=dict(c="c4ff4a", glow=(ACIDO, 1.0)))
    return c


def part(c, name, bone, tris, mat, voxel=0.0065, k=0.012, noise=((0.0025, 40, 1),), **kw):
    """Pieza rígida de un solo hueso."""
    return c.body(name, voxel, tris, mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)


def soft(c, name, tris, mat, bone="chest", voxel=0.0075, k=0.04, blend=0.04, noise=((0.004, 24, 1),)):
    """Cuerpo que se dobla: cada primitiva lleva su hueso."""
    return c.body(name, voxel, tris, mat, bone=bone, k=k, blend=blend, noise=noise)


def raiz(name, pts, r0, r1, bone, mat="madera", seg=5, wob=0.02, n=4, seed=0):
    """Raíz retorcida por una lista de puntos."""
    rng = np.random.default_rng(seed)
    P = [np.array(p, float) for p in pts]
    path = []
    for i in range(len(P) - 1):
        for j in range(n):
            u = j / n
            path.append(P[i] + (P[i + 1] - P[i]) * u + (rng.uniform(-wob, wob, 3) if j else 0))
    path.append(P[-1])
    b = bone
    if isinstance(bone, (list, tuple)):
        b = [bone[min(i // n, len(bone) - 1)] for i in range(len(path))]
    return sdf.tube(name, path, list(np.linspace(r0, r1, len(path))), b, mat, seg=seg)


def cuelga(name, top, length, bone, mat="alga", width=0.02, sway=0.015, seed=0, n=5):
    """Tira plana colgante (alga, baba, fibra de micelio)."""
    rng = np.random.default_rng(seed)
    a = np.array(top, float)
    ang = rng.uniform(0, math.pi)
    side = np.array((math.cos(ang), math.sin(ang), 0))
    V, F, edge = [], [], []
    for i in range(n + 1):
        u = i / n
        p = a + np.array((math.sin(u * 5 + seed) * sway * u, math.cos(u * 4 + seed) * sway * u, -length * u))
        w = width * (1 - 0.85 * u) * (1 + 0.35 * math.sin(u * 13 + seed))
        V += [p - side * w, p + side * w]
        edge += [length * (1 - u)] * 2
        if i < n:
            k = 2 * i
            F.append((k, k + 1, k + 3, k + 2))
    return sdf.Sheet(name, V, F, [{bone: 1.0}] * len(V), mat, edge=edge)


def diente(name, base, tip, r, bone, seed=0, mat="hueso"):
    return sdf.shard(name, base, tip, r, bone, mat, seg=4, seed=seed)


def hongo(c, name, bone, base, top, r, mat="ocre", tris=150, tilt=(0, 0, 0)):
    """Hongo chico con pie y láminas que brillan."""
    base, top = np.array(base, float), np.array(top, float)
    p = part(c, name, bone, tris, mat, 0.0055, 0.008)
    p.cap(base, top, r * 0.34, r * 0.24, mat="hueso")
    p.ell(top + (0, 0, r * 0.16), (r, r, r * 0.52), tilt)
    p.ell(top - (0, 0, r * 0.10), (r * 0.82, r * 0.82, r * 0.34), tilt, sub=True, k=0.004, mat="acido")


# ------------------------------------------------------------------ tiempos de los golpes
def golpe(x, T=1.45):
    """-> (anticipación, impacto): la carga llega a 0.8 s y el golpe cae en 1.0 s."""
    ant = float(kf(x, (0, 0), (0.55, 0.8), (0.8, 1), (0.88, 1), (1.0, 0), (T, 0)))
    hit = float(kf(x, (0, 0), (0.86, 0), (1.0, 1), (1.17, 1), (T, 0)))
    return ant, hit


def campana(t, sube=0.25, baja=0.8):
    return float(kf(t, (0, 0), (sube, 1), (baja, 1), (1, 0)))


def pulso(t, pico=0.3):
    return float(kf(t, (0, 0), (pico, 1), (1, 0)))


# ------------------------------------------------------------------ esqueleto libre
class Pose:
    def __init__(self):
        self.rot = {}       # hueso -> giro respecto del padre, en ejes de mundo del reposo
        self.off = {}       # hueso -> corrimiento, en el marco del padre
        self.ik = {}        # hueso de arriba -> (hueso bajo, hueso punta, destino en el mundo, giro de la punta)
        self.apoya = 1.0    # en la caída: cuánto se pega al piso (los que flotan bajan de a poco)

    def r(self, bone, p=0.0, y=0.0, r=0.0):
        self.rot[bone] = E(p, y, r) @ self.rot.get(bone, I3)

    def m(self, bone, *d):
        self.off[bone] = self.off.get(bone, 0) + np.array(d, float)


def solve(rig, P):
    n = len(rig.names)
    D, pos, fijo = [None] * n, [None] * n, {}
    for i, name in enumerate(rig.names):
        p = rig.parent[i]
        Dp = D[p] if p >= 0 else I3
        off = P.off.get(name, np.zeros(3))
        pos[i] = pos[p] + Dp @ (rig.head[i] - rig.head[p] + off) if p >= 0 else rig.head[i] + off
        if name in P.ik:
            low, end, tgt, orient = P.ik[name]
            il, ie = rig.ix[low], rig.ix[end]
            D1, D2, _ = bp._ik(pos[i], rig.head[il], rig.head[ie], rig.head[i], np.array(tgt, float), Dp, (0, 0, 1))
            D[i] = D1
            fijo[low], fijo[end] = D2, orient
        else:
            D[i] = fijo[name] if name in fijo else Dp @ P.rot.get(name, I3)
    return D, pos


def clips(rig, pose, ground):
    """pose(nombre, t, segundos) -> Pose. La caída apoya en el piso; el resto nunca lo atraviesa."""
    frames, moved = {}, {"root", "hips"}
    for name in LOGICAL:
        T = bp.LEN[name]
        n = int(round(T * 30)) + 1
        out = []
        for i in range(n):
            t = i / (n - 1)
            P = pose(name, t, t * T)
            for _ in range(2):
                D, pos = solve(rig, P)
                z = ground(D, pos)
                if name == "death":
                    dz = (-z + 0.012) * P.apoya
                elif z < -0.008 and not (name == "spawn" and t < 0.8):
                    dz = -z - 0.004
                else:
                    break
                P.off["root"] = P.off.get("root", np.zeros(3)) + (0, 0, dz)
            D, pos = solve(rig, P)
            moved |= set(P.off)
            out.append((D, dict(P.off)))
        frames[name] = (T, n, out)
    res = {}
    for name, (T, n, out) in frames.items():
        tracks = {}
        for i, b in enumerate(rig.names):
            par = rig.parent[i]
            q = np.array([m2q(rig.R[i].T @ (D[par] if par >= 0 else I3).T @ D[i] @ rig.R[i]) for D, _ in out])
            for k in range(1, n):
                if q[k] @ q[k - 1] < 0:
                    q[k] = -q[k]
            loc = None
            if b in moved:
                loc = np.array([rig.R[i].T @ off.get(b, np.zeros(3)) for _, off in out])
            tracks[b] = dict(q=q, p=loc)
        res[name] = dict(len=T, loop=name in LOOPS, n=n, tracks=tracks)
    # la aparición termina exactamente en el primer cuadro de idle
    sp, base = res["spawn"], res["idle"]["tracks"]
    n = sp["n"]
    w = np.clip((np.linspace(0, 1, n) - 0.82) / 0.18, 0, 1)
    w = (w * w * (3 - 2 * w))[:, None]
    for b, tr in sp["tracks"].items():
        goal = base[b]["q"][0]
        goal = np.where((tr["q"] @ goal < 0)[:, None], -goal, goal)
        q = tr["q"] * (1 - w) + goal * w
        tr["q"] = q / np.linalg.norm(q, axis=1, keepdims=True)
        if tr["p"] is not None:
            tr["p"] = tr["p"] * (1 - w) + base[b]["p"][0] * w
    return res


def mover(rig, out, fn):
    """Corrimientos extra sobre clips ya armados (bípedos): fn(nombre, t, x) -> {hueso: vector en el marco del padre}."""
    for name, cl in out.items():
        n = cl["n"]
        frames = [fn(name, k / (n - 1), k / (n - 1) * cl["len"]) for k in range(n)]
        for b in frames[0]:
            i = rig.ix[b]
            cl["tracks"][b]["p"] = np.array([rig.R[i].T @ np.array(f[b], float) for f in frames])
    return out


def ajustar(c, total=10000):
    """Reparte el presupuesto de triángulos entre los sólidos para que el cuerpo sin élite quede cerca de `total`."""
    base = lambda x: not x.name.startswith("elite:")
    telas = sum(len(f) - 2 for s in c.sheets if base(s) for f in s.F)
    k = (total - telas) / sum(b.tris for b in c.bodies if base(b))
    for b in c.bodies:
        if base(b):
            b.tris = int(b.tris * k)
