"""Lo compartido por la región Hielo (Cordillera): paleta fría, prisma hexagonal en SDF, esquirlas y un armado de
esqueleto libre (FK en ejes de mundo + IK de dos huesos) para los cuerpos que no son ni bípedos ni cuadrúpedos."""
import math

import numpy as np

import bipedo as bp
import core
import sdf
from anims import LOGICAL, LOOPS, kf
from quad import Rx, Ry, Rz, to_basis

TAU = math.tau
I3 = np.eye(3)
CYAN = "5fe6ff"


def v(*a):
    return np.array(a, float)


def E(p=0.0, y=0.0, r=0.0):
    return Rz(y) @ Ry(r) @ Rx(p)


def mats(**extra):
    m = dict(
        ice=dict(c="c4eaf6", c2="5aa0ca", c2s=9.0, rough=0.14, hi=1.0, cav=0.45, bump=0.5, crack_glow=("7fe8ff", 8.0, 0.035, -0.12)),
        glow=dict(c=CYAN, glow=(CYAN, 1.0)),
        dark=dict(c="111822", c2="1c2836", rough=0.95))
    m.update(extra)
    return m


def creature(cid, emis=5.0):
    c = core.Creature(cid, tex=1024, emis=emis)
    c.propio, c.outward, c.ligero = True, True, True
    c.regional = True
    c.apagados = ["elite"]
    return c


def part(c, name, bone, tris, mat, voxel=0.0065, k=0.012, noise=((0.002, 40, 5),), rigid=True, **kw):
    return c.body(name, voxel, tris, mat, bone=bone, rigid=bone if rigid else None, k=k, noise=noise, **kw)


def prism(body, a, b, r, tip=0.0, base_tip=0.0, bone=None, mat=None, k=0.004, twist=0.0, sub=False):
    """Cristal de cuarzo: columna hexagonal de a a b, con punta piramidal de largo `tip` en b (y `base_tip` en a)."""
    a, b = np.array(a, float), np.array(b, float)
    L = np.linalg.norm(b - a)
    z = (b - a) / L
    x = np.cross(z, (0.31, 0.87, 0.23))
    x /= np.linalg.norm(x)
    y = np.cross(z, x)
    x, y = x * math.cos(twist) + y * math.sin(twist), y * math.cos(twist) - x * math.sin(twist)

    def fn(p):
        q = p - a
        h, u, w = q @ z, q @ x, q @ y
        side = np.abs(u) - r
        for ang in (TAU / 6, TAU / 3):
            side = np.maximum(side, np.abs(u * math.cos(ang) + w * math.sin(ang)) - r)
        d = np.maximum(side, np.maximum(-h, h - L))
        if tip:
            d = np.maximum(d, (side * tip + (h - L + tip) * r) / math.hypot(tip, r))
        if base_tip:
            d = np.maximum(d, (side * base_tip + (base_tip - h) * r) / math.hypot(base_tip, r))
        return d
    pad = r * 1.2
    body._add(fn, np.minimum(a, b) - pad, np.maximum(a, b) + pad, bone, mat, k, sub)


def spikes(out, rng, tag, bone, base, direction, n, length, r, spread, mat="ice", jit=0.3):
    for _ in range(n):
        d = np.array(direction, float) + rng.uniform(-jit, jit, 3)
        d /= np.linalg.norm(d)
        a = np.array(base, float) + rng.uniform(-spread, spread, 3)
        out.append(sdf.shard(f"{tag}{len(out)}", a - d * 0.02, a + d * length * rng.uniform(0.6, 1.15),
                             r * rng.uniform(0.75, 1.2), bone, mat, seg=5, seed=len(out)))


def arc(x, *keys):
    return kf(x, *keys)


# ---------------------------------------------------------------- esqueleto libre
class Pose:
    def __init__(self):
        self.root_off = np.zeros(3)
        self.off = np.zeros(3)        # cadera
        self.local = {}               # hueso -> giro en ejes de mundo del reposo
        self.ik = {}                  # hueso de arriba -> (hueso de abajo, hueso de la punta, objetivo en el mundo)
        self.move = {}                # hueso suelto -> corrimiento en ejes del padre en reposo

    def turn(self, bone, m):
        self.local[bone] = self.local.get(bone, I3) @ m


def solve(rig, P):
    n = len(rig.names)
    D, pos, forced = [None] * n, [None] * n, {}
    head, ix = rig.head, rig.ix
    for i, name in enumerate(rig.names):
        p = rig.parent[i]
        if p < 0:
            pos[i], D[i] = head[i] + P.root_off, P.local.get(name, I3)
            continue
        pos[i] = pos[p] + D[p] @ (head[i] - head[p])
        if name == "hips":
            pos[i] = pos[i] + P.off
        if name in P.move:
            pos[i] = pos[i] + D[p] @ P.move[name]
        D[i] = forced[name] if name in forced else D[p] @ P.local.get(name, I3)
        if name in P.ik:
            low, end, tgt = P.ik[name]
            D1, D2, _ = bp._ik(pos[i], head[ix[low]], head[ix[end]], head[i], tgt, D[p], (0, 1, 0))
            D[i], forced[low], forced[end] = D1, D2, P.local.get(end, I3)
    loc = {"root": rig.R[ix["root"]].T @ P.root_off,
           "hips": rig.R[ix["hips"]].T @ (D[ix["root"]].T @ (pos[ix["hips"]] - pos[ix["root"]]) - (head[ix["hips"]] - head[ix["root"]]))}
    for name, m in P.move.items():
        loc[name] = rig.R[ix[name]].T @ m
    return D, pos, loc


def clips(rig, pose, ground, sueltos=()):
    """pose(nombre, t, x=segundos) -> Pose. La caída queda apoyada; en el resto nada se hunde."""
    out = {}
    for name in LOGICAL:
        T = bp.LEN[name]
        n = int(round(T * 30)) + 1
        qs, locs = [], []
        for i in range(n):
            t = i / (n - 1)
            P = pose(name, t, t * T)
            D, pos, loc = solve(rig, P)
            if name != "spawn" or t > 0.85:
                z = ground(D, pos)
                fall = float(np.clip((t - 0.15) / 0.45, 0, 1)) ** 2 if name == "death" else 0.0   # al morir cae hasta tocar
                if z < 0 or fall:
                    P.root_off = P.root_off - (0, 0, z * (fall if z > 0 else 1.0))
                    D, pos, loc = solve(rig, P)
            q, _ = to_basis(rig, D, np.zeros(3))
            qs.append(q)
            for b in sueltos:
                loc.setdefault(b, np.zeros(3))
            locs.append(loc)
        tracks = {}
        for b in rig.names:
            q = np.array([f[b] for f in qs])
            for k in range(1, n):
                if q[k] @ q[k - 1] < 0:
                    q[k] = -q[k]
            tracks[b] = dict(q=q, p=np.array([f[b] for f in locs]) if b in ("root", "hips") or b in sueltos else None)
        out[name] = dict(len=T, loop=name in LOOPS, n=n, tracks=tracks)
    return out
