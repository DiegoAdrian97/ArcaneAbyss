"""Región Vacío: paleta, piezas comunes y un animador FK con IK para los esqueletos que no son bípedos.
Paleta: obsidiana, violeta muy oscuro, marfil gastado, oro viejo opaco y grietas magenta-violeta que brillan."""
import math

import numpy as np

import bipedo as bp
import sdf
from anims import LOGICAL, LOOPS, kf
from bipedo import E, LEN, v
from quad import to_basis

TAU = math.tau
I3 = np.eye(3)
GLOW = "d637ff"


def mats():
    return dict(
        obs=dict(c="1d1726", c2="2e2340", c2s=7.0, rough=0.2, metal=0.25, hi=1.0, cav=0.55, bump=0.7),
        crack=dict(c="231b2e", c2="141019", kind="stone", rough=0.3, metal=0.2, hi=0.9, bump=1.1,
                   crack_glow=(GLOW, 4.2, 0.04, -0.06)),
        violet=dict(c="341d55", c2="1c0f30", kind="cloth", rough=0.92, cav=0.55, hi=0.7, burn_hem=0.03),
        shade=dict(c="3f2468", c2="190d2c", c2s=9.0, rough=0.55, hi=0.9, cav=0.5),
        ivory=dict(c="cdbf9f", c2="94815f", c2s=9.0, kind="bone", rough=0.55, cav=0.85, hi=0.8, bump=1.5),
        gold=dict(c="a88438", c2="6f5626", c2s=12.0, kind="metal", rough=0.48, metal=0.85, rust="2f2330", rusty=0.55, hi=0.9),
        dark=dict(c="0b0710", rough=0.9),
        glow=dict(c=GLOW, glow=(GLOW, 1.0)),
        hot=dict(c="ffb8ff", glow=("f49cff", 1.15)))


# ------------------------------------------------------------------ geometría
def rigid(c, name, bone, tris, mat="obs", voxel=0.006, k=0.012, noise=((0.0022, 40, 1),), **kw):
    return c.body(name, voxel, tris, mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)


def shards(c, tag, bone, items, mat="obs", r=0.025, seg=4):
    """items: [(base, punta)] -> esquirlas sobre un hueso."""
    c.sheet([sdf.shard(f"{tag}{i}", a, b, r, bone, mat, seg=seg, seed=i + len(tag)) for i, (a, b) in enumerate(items)])


def aim(a, b):
    """Rotación mínima que lleva la dirección a sobre la b."""
    a, b = np.array(a, float), np.array(b, float)
    a /= np.linalg.norm(a)
    b /= np.linalg.norm(b)
    w, co = np.cross(a, b), float(a @ b)
    if co < -0.9999:
        u = np.cross(a, (1, 0, 0) if abs(a[0]) < 0.9 else (0, 1, 0))
        u /= np.linalg.norm(u)
        return 2 * np.outer(u, u) - I3
    K = np.array(((0, -w[2], w[1]), (w[2], 0, -w[0]), (-w[1], w[0], 0)))
    return I3 + K + K @ K / (1 + co)


def x_(x, *keys):
    return float(kf(x, *keys))


# ------------------------------------------------------------------ animación libre
class Pose:
    def __init__(self):
        self.rot = {}      # hueso: giro relativo al padre, en ejes de mundo del reposo
        self.off = {}      # hueso: corrimiento, en el marco del padre
        self.abs = {}      # hueso: orientación de mundo forzada
        self.wpos = {}     # hueso: posición de mundo de la cabeza
        self.follow = {}   # hueso con wpos: cuánto acompaña la corrección de piso (1 = va con el cuerpo, 0 = fijo al mundo)
        self.ik = {}       # hueso de arriba: (hueso medio, hueso final, blanco de mundo del final, D final, polo)


def solve(rig, P):
    n = len(rig.names)
    D, pos, loc = [None] * n, [None] * n, {}
    forced = dict(P.abs)
    for i, name in enumerate(rig.names):
        p = rig.parent[i]
        Dp = D[p] if p >= 0 else I3
        base = pos[p] + Dp @ (rig.head[i] - rig.head[p]) if p >= 0 else rig.head[i].copy()
        pos[i] = base + Dp @ np.asarray(P.off.get(name, (0, 0, 0)), float)
        if name in P.wpos:
            pos[i] = np.asarray(P.wpos[name], float)
        D[i] = forced[name] if name in forced else Dp @ P.rot.get(name, I3)
        if name in P.ik:
            mid, end, tgt, dend, pole = P.ik[name]
            im, ie = rig.ix[mid], rig.ix[end]
            D1, D2, _ = bp._ik(pos[i], rig.head[im], rig.head[ie], rig.head[i], np.asarray(tgt, float), Dp, pole)
            D[i] = D1
            forced[mid] = D2
            if dend is not None:
                forced[end] = dend
        loc[name] = rig.R[i].T @ Dp.T @ (pos[i] - base)
    return D, pos, loc


def clips(rig, pose, ground=None, apoyar=("death",), hundir=(), dur=None):
    """pose(nombre, t, x) -> Pose. apoyar: clips pegados al piso; en el resto solo se evita atravesarlo.
    hundir: clips que salen de abajo (no se corrigen)."""
    out = {}
    movers = set()
    frames = {}
    for name in LOGICAL:
        T = (dur or {}).get(name, LEN[name])
        n = int(round(T * 30)) + 1
        fr = []
        for i in range(n):
            t = i / (n - 1)
            P = pose(name, t, t * T)
            D, pos, loc = solve(rig, P)
            if ground and name not in hundir:
                z = ground(D, pos)
                if name in apoyar or z < -0.004:
                    off = np.asarray(P.off.get("root", (0, 0, 0)), float)
                    P.off["root"] = off - (0, 0, z - 0.002)
                    for b in P.wpos:
                        P.wpos[b] = P.wpos[b] - (0, 0, (z - 0.002) * P.follow.get(b, 1.0))
                    for b, (mid, end, tgt, dend, pole) in list(P.ik.items()):
                        P.ik[b] = (mid, end, tgt - np.array((0, 0, z - 0.002)), dend, pole)
                    D, pos, loc = solve(rig, P)
            q, _ = to_basis(rig, D, np.zeros(3))
            fr.append((q, loc))
            movers |= {b for b in rig.names if np.abs(loc[b]).max() > 1e-4}
        frames[name] = (T, fr)
    movers.add("root")
    for name, (T, fr) in frames.items():
        n = len(fr)
        tracks = {}
        for b in rig.names:
            q = np.array([f[0][b] for f in fr])
            for k in range(1, n):
                if q[k] @ q[k - 1] < 0:
                    q[k] = -q[k]
            tracks[b] = dict(q=q, p=np.array([f[1][b] for f in fr]) if b in movers else None)
        out[name] = dict(len=T, loop=name in LOOPS, n=n, tracks=tracks)
    return out


def step(p, duty, amp, lift):
    return bp.step(p, duty, amp, lift)
