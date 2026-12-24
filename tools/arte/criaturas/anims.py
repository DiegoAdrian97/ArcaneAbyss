"""Clips lógicos para humanoides (KayKit retargeteado + ajustes por criatura) y utilidades de keyframes."""
import math

import numpy as np

import anim
import kk

LOGICAL = ("idle walk run attack_a attack_b attack_c cast cast_big summon hit stagger block death spawn taunt dodge").split()
LOOPS = ("idle", "walk", "run")
# lógico: (clip KayKit, duración s o None, "golpe" = llevar el impacto a t=1.0)
HUMAN = dict(idle=("Idle", None), walk=("Walking_A", None), run=("Running_A", None),
             attack_a=("1H_Melee_Attack_Slice_Diagonal", "hit"), attack_b=("1H_Melee_Attack_Chop", "hit"),
             attack_c=("1H_Melee_Attack_Stab", "hit"), cast=("Spellcast_Shoot", "hit"),
             cast_big=("Spellcast_Raise", 1.3), summon=("Spellcast_Summon", 1.4), hit=("Hit_A", 0.3),
             stagger=("Hit_B", 0.9), block=("Blocking", None), death=("Death_A", 1.5),
             spawn=("Spawn_Ground_Skeletons", 1.6), taunt=("Taunt", 1.6), dodge=("Dodge_Backward", 0.4))


def sample(data, u):
    """data (n,nb,7) en tiempos u∈[0,1]."""
    n = len(data)
    x = np.clip(u, 0, 1) * (n - 1)
    i = np.minimum(x.astype(int), n - 2)
    f = (x - i)[:, None, None]
    a, b = data[i].copy(), data[i + 1].copy()
    flip = (a[..., 3:] * b[..., 3:]).sum(-1) < 0
    b[flip, 3:] *= -1
    out = a + (b - a) * f
    out[..., 3:] /= np.linalg.norm(out[..., 3:], axis=-1, keepdims=True)
    return out


def humanoid(c, table=None, overlay=None, extra=None):
    """overlay(rot, clip, t) con rot(hueso, eje, ángulo); extra(clip, t) -> {hueso: (eje_mundo, ángulo)}."""
    def make(rig):
        lib = anim.library()
        ref, _, rhips, _ = anim.reference()
        J = c.J
        hips = float(J["hips"][2])
        skel = anim.Skel(kk.load()["rest"][:, :3, :3], np.array([J[n] for n in kk.NAMES]))
        feet = [anim.IX[f"{b}.{s}"] for s in "lr" for b in ("foot", "toes")]
        hand = anim.IX["hand.r"]
        low = lambda S, fr, h: min(S.fk(fr, h)[1][i][2] - S.pos[i][2] for i in feet)
        spec = dict(HUMAN, **(table or {}))
        out = {}
        for name in LOGICAL:
            src, dur = spec[name]
            cl = lib[src]
            data, length = cl["basis"], cl["len"]
            if dur == "hit":
                P = np.array([skel.fk(f, hips)[1][hand] for f in data])
                sp = np.linalg.norm(np.diff(P, axis=0), axis=1)
                k = int(np.argmax(sp[: int(len(sp) * 0.85)]))
                imp = min(0.9, (k + 3) / (len(data) - 1))
                length = 1.45
                n = int(length * 30) + 1
                tt = np.linspace(0, length, n)
                ant = max(0.0, imp - 0.14)
                u = np.interp(tt, [0, 0.8, 1.0, length], [0, ant, imp, 1.0])
            else:
                length = dur or length
                n = int(round(length * 30)) + 1
                u = np.linspace(0, 1, n)
            fr = sample(data, u)
            refw = [low(ref, f, rhips) for f in fr] if name not in ("death", "spawn") else None
            for i, f in enumerate(fr):
                t = i / (len(fr) - 1)
                if overlay:
                    overlay(lambda b, ax, a: anim.world_rot(skel, f, b, ax, a, hips), name, t)
                if refw is not None:
                    anim.lift(skel, f, refw[i] * hips / rhips - low(skel, f, hips), hips)
            loop = name in LOOPS
            tracks = {}
            for i, b in enumerate(kk.NAMES):
                tracks[b] = dict(q=fr[:, i, 3:], p=fr[:, i, :3] * hips if b in ("root", "hips") else None)
            if extra:
                add_extra(rig, tracks, extra, name, len(fr))
            out[name] = dict(len=length, loop=loop, n=len(fr), tracks=tracks)
        return out
    c.clips = make


def q_axis(axis, ang):
    a = np.array(axis, float)
    a /= np.linalg.norm(a)
    return np.array([math.cos(ang / 2), *(a * math.sin(ang / 2))])


def add_extra(rig, tracks, extra, name, n):
    """Huesos extra: giro local expresado en ejes de mundo del reposo."""
    frames = [extra(name, i / (n - 1)) for i in range(n)]
    for bone in frames[0]:
        R = rig.R[rig.ix[bone]]
        q = []
        for f in frames:
            ax, a = f[bone]
            q.append(q_axis(R.T @ np.array(ax, float), a))
        tracks[bone] = dict(q=np.array(q), p=None)


def kf(t, *keys):
    """Interpolación suave de claves (t, valor)."""
    ts = [k[0] for k in keys]
    i = int(np.clip(np.searchsorted(ts, t, "right") - 1, 0, len(keys) - 2))
    u = float(np.clip((t - ts[i]) / (ts[i + 1] - ts[i] or 1), 0, 1))
    u = u * u * (3 - 2 * u)
    a, b = np.array(keys[i][1], float), np.array(keys[i + 1][1], float)
    return a + (b - a) * u
