"""Retarget KayKit -> rig heroico. Rotaciones 1:1, traslación solo root/hips (en múltiplos de la altura de cadera),
brazos menos abiertos, pies apoyados; clips compuestos talk/afraid/work. Genera /tmp/personajes/anim.json."""
import functools
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np

import kk
import mh
import rig

CFG = dict(aduccion=math.radians(24), brazo_min=math.radians(8), codo=0.3,
           # clips de gente tranquila: el brazo cuelga al costado y el antebrazo no se va para afuera
           reposo=math.radians(70), reposo_min=math.radians(11), codo_reposo=0.55, antebrazo_min=math.radians(4))
RELAXED = ("Idle", "Idle_B", "Sit_Chair_Idle", "Sit_Chair_Pose", "Walking")
# clips en los que siempre hay un pie apoyado
PLANTED = ("Idle", "Walking", "Running", "Interact", "Use_Item", "Cheer", "Spellcast", "Blocking", "Aiming", "Taunt",
           "Melee_Attack_Chop", "Melee_Attack_Slice", "Melee_Attack_Stab", "Hit_", "Block", "T-Pose", "Unarmed")
IX = {n: i for i, n in enumerate(kk.NAMES)}
LOOPS = ("Idle", "Walking", "Running", "Spinning", "Spellcasting", "Blocking", "Aiming", "talk", "afraid", "work")
LOGICAL = dict(idle="Idle", idle_b="Idle_B", walk="Walking_A", talk="talk", work="work", sit="Sit_Chair_Idle",
               cheer="Cheer", afraid="afraid")


# enemigos humanoides (nombres lógicos de docs/arq/02_arte.md)
ENEMY = dict(idle="Idle_Combat", walk="Walking_A", run="Running_A", attack_a="1H_Melee_Attack_Stab",
             attack_b="2H_Melee_Attack_Chop", attack_c="Running_B", cast="Spellcast_Shoot", cast_big="Spellcast_Raise",
             summon="Spellcast_Summon", hit="Hit_A", stagger="Hit_B", block="Blocking", death="Death_A",
             spawn="Spawn_Ground", taunt="Taunt", dodge="Dodge_Backward")
ENEMY_LOOPS = ("idle", "walk", "run", "attack_c", "block")


def is_planted(name):
    return name.startswith("Sit_Chair") or (any(p in name for p in PLANTED + ("talk", "work", "afraid"))
                                            and "Jump" not in name)


def arm_opening(J, clips, V, W, names):
    """Ángulo extra para que la mano en reposo quede fuera de la falda o el abrigo (V: ropa y cuerpo, W: pesos)."""
    skel = Skel(kk.load()["rest"][:, :3, :3], np.array([J[n] for n in kk.NAMES]))
    hips = float(J["hips"][2])
    f = np.array(clips["Idle"]["basis"][0], float)
    lift(skel, f, -sole_z(skel, f, sole_points(skel), hips), hips)
    _, P = skel.fk(f, hips)
    arm = [i for i, n in enumerate(names) if n.startswith(("upperarm", "lowerarm", "wrist", "hand"))]
    body = V[W[:, arm].sum(1) < 0.2]
    extra = 0.0
    for s, sx in (("l", 1), ("r", -1)):
        sh = P[IX[f"upperarm.{s}"]]
        for bone, grow, room in (("lowerarm", 1.0, 0.055), ("hand", 1.0, 0.045), ("hand", 1.22, 0.035)):
            h = sh + (P[IX[f"{bone}.{s}"]] - sh) * grow
            near = body[(np.abs(body[:, 2] - h[2]) < 0.05) & (np.abs(body[:, 1] - h[1]) < 0.07)]
            if len(near):
                miss = (near[:, 0] * sx).max() + room - h[0] * sx
                extra = max(extra, math.asin(np.clip(miss / np.linalg.norm(h - sh), 0, 0.5)))
    return min(extra, math.radians(14))


def char_clips(J, clips, overrides=None, enemy=False, opening=0.0):
    """{lógico: {len, loop, tracks}} para un cuerpo concreto (formato de godot_build), con los pies en el piso."""
    ours, _, _, _ = reference()
    skel = Skel(kk.load()["rest"][:, :3, :3], np.array([J[n] for n in kk.NAMES]))
    hips = float(J["hips"][2])
    pts = sole_points(skel)
    out = {}
    for logical, src in dict(ENEMY if enemy else LOGICAL, **(overrides or {})).items():
        c = clips[src]
        fr = np.array(c["basis"], float)
        if opening and not enemy and logical in ("idle", "idle_b", "walk", "talk", "sit"):
            for f in fr:
                for s, sx in (("l", 1), ("r", -1)):
                    if logical != "talk" or s == "l":
                        world_rot(skel, f, f"upperarm.{s}", Y, -sx * opening, hips)
        if is_planted(src):
            for f in fr:
                lift(skel, f, -sole_z(skel, f, pts, hips), hips)
        tracks = {n: dict(q=np.round(fr[:, i, 3:], 5).tolist(),
                          p=np.round(fr[:, i, :3] * hips, 5).tolist() if n in ("root", "hips") else None)
                  for i, n in enumerate(kk.NAMES)}
        loop = logical in ENEMY_LOOPS if enemy else True
        out[logical] = dict(len=c["len"], loop=loop, tracks=tracks)
    return out


def idle_to_rest(J, clips, bone, src="Idle"):
    """(posición del hueso en idle, función punto-en-idle -> espacio de reposo): para objetos en la mano."""
    skel = Skel(kk.load()["rest"][:, :3, :3], np.array([J[n] for n in kk.NAMES]))
    hips = float(J["hips"][2])
    f = np.array(clips[src]["basis"][0], float)
    lift(skel, f, -sole_z(skel, f, sole_points(skel), hips), hips)
    R, P = skel.fk(f, hips)
    Rr, Pr = skel.fk(np.tile((0, 0, 0, 1.0, 0, 0, 0), (len(kk.NAMES), 1)), 1.0)
    i = IX[bone]
    return P[i].copy(), lambda p: Pr[i] + (np.asarray(p, float) - P[i]) @ R[i] @ Rr[i].T


def is_loop(name):
    return any(k in name for k in LOOPS) and "Attack" not in name or name.endswith("Spinning")


def mapping(overrides=None):
    return dict(LOGICAL, **(overrides or {}))


def q2m(q):
    w, x, y, z = q / np.linalg.norm(q)
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def m2q(m):
    t = np.trace(m)
    if t > 0:
        s = math.sqrt(t + 1) * 2
        q = [s / 4, (m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s]
    else:
        i = int(np.argmax(np.diag(m)))
        j, k = (i + 1) % 3, (i + 2) % 3
        s = math.sqrt(max(1 + m[i, i] - m[j, j] - m[k, k], 1e-12)) * 2
        q = [0.0] * 4
        q[0] = (m[k, j] - m[j, k]) / s
        q[1 + i] = s / 4
        q[1 + j] = (m[j, i] + m[i, j]) / s
        q[1 + k] = (m[k, i] + m[i, k]) / s
    return np.array(q)


class Skel:
    def __init__(self, rest_rot, pos):
        self.pos = pos
        self.local_r, self.local_t = [], []
        for i, n in enumerate(kk.NAMES):
            p = kk.PARENT[n]
            if p is None:
                self.local_r.append(rest_rot[i]); self.local_t.append(pos[i])
            else:
                j = IX[p]
                self.local_r.append(rest_rot[j].T @ rest_rot[i])
                self.local_t.append(rest_rot[j].T @ (pos[i] - pos[j]))

    def fk(self, frame, scale):
        """frame (N,7) loc+quat de matrix_basis -> rotaciones y posiciones globales."""
        R, P = [None] * len(kk.NAMES), np.zeros((len(kk.NAMES), 3))
        for i, n in enumerate(kk.NAMES):
            p = kk.PARENT[n]
            lr, lt = self.local_r[i], self.local_t[i] + self.local_r[i] @ (frame[i, :3] * scale)
            if p is None:
                R[i], P[i] = lr @ q2m(frame[i, 3:]), lt
            else:
                j = IX[p]
                R[i], P[i] = R[j] @ lr @ q2m(frame[i, 3:]), P[j] + R[j] @ lt
        return R, P

    def parent_frame(self, R, name):
        i = IX[name]
        p = kk.PARENT[name]
        return (R[IX[p]] if p else np.eye(3)) @ self.local_r[i]


@functools.lru_cache(None)
def reference():
    V = mh.morph(female=False, muscle=0.3)
    _, J, _, _ = rig.build(V, 1.85)
    rest = kk.load()["rest"]
    rot = rest[:, :3, :3]
    ours = Skel(rot, np.array([J[n] for n in kk.NAMES]))
    theirs = Skel(rot, rest[:, :3, 3])
    leg = lambda s: s.pos[IX["upperleg.l"]][2] - s.pos[IX["foot.l"]][2]
    return ours, theirs, float(J["hips"][2]), leg(ours) / leg(theirs)


def world_rot(skel, frame, name, axis, angle, hips):
    """Gira el hueso `name` (y sus hijos) alrededor de un eje de mundo."""
    R, _ = skel.fk(frame, hips)
    i = IX[name]
    a = np.array(axis, float)
    new = rig.axis_rot(a / np.linalg.norm(a), angle) @ R[i]
    frame[i, 3:] = m2q(skel.parent_frame(R, name).T @ new)


X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)


def hang(skel, frame, hips):
    """Brazo y después antebrazo: a lo sumo unos grados hacia afuera de la vertical."""
    for upper, lower, least in (("upperarm", "lowerarm", CFG["reposo_min"]), ("lowerarm", "hand", CFG["antebrazo_min"])):
        for s, sx in (("l", 1), ("r", -1)):
            _, P = skel.fk(frame, hips)
            d = P[IX[f"{lower}.{s}"]] - P[IX[f"{upper}.{s}"]]
            out = math.atan2(sx * d[0], max(-d[2], 1e-3))
            if out > least:
                world_rot(skel, frame, f"{upper}.{s}", Y, sx * min(out - least, CFG["reposo"]), hips)


def adduct(skel, frame, hips):
    for s, sx in (("l", 1), ("r", -1)):
        R, P = skel.fk(frame, hips)
        d = P[IX[f"lowerarm.{s}"]] - P[IX[f"upperarm.{s}"]]
        d /= np.linalg.norm(d)
        hang = np.clip((-d[2] - 0.2) / 0.6, 0, 1)
        lateral = math.atan2(sx * d[0], -d[2])
        ang = min(CFG["aduccion"] * hang, max(lateral - CFG["brazo_min"], 0))
        if ang > 0:
            world_rot(skel, frame, f"upperarm.{s}", Y, sx * ang, hips)


def lift(skel, frame, delta, hips):
    R, _ = skel.fk(frame, hips)
    frame[IX["hips"], :3] += skel.parent_frame(R, "hips").T @ (0, 0, delta) / hips


def sole_points(skel=None):
    """Talón, metatarso y punta de cada pie, en el espacio local de su hueso."""
    Rr, Pr = (skel or reference()[0]).fk(np.tile((0, 0, 0, 1.0, 0, 0, 0), (len(kk.NAMES), 1)), 1.0)
    out = []
    for s in "lr":
        a, t = Pr[IX[f"foot.{s}"]], Pr[IX[f"toes.{s}"]]
        for bone, p in ((f"foot.{s}", (a[0], a[1] + 0.07, 0)), (f"toes.{s}", (t[0], t[1], 0)),
                        (f"toes.{s}", (t[0], t[1] - 0.09, 0))):
            i = IX[bone]
            out.append((i, Rr[i].T @ (np.array(p) - Pr[i])))
    return out


def sole_z(skel, frame, pts, hips):
    R, P = skel.fk(frame, hips)
    return min((P[i] + R[i] @ p)[2] for i, p in pts)


def ground(frames, ref_frames, planted):
    ours, theirs, hips, k = reference()
    pts = sole_points()
    feet = [IX[f"{b}.{s}"] for s in "lr" for b in ("foot", "toes")]
    low = lambda P, S: min(P[i][2] - S.pos[i][2] for i in feet)
    for f, rf in zip(frames, ref_frames):
        if planted:
            lift(ours, f, -sole_z(ours, f, pts, hips), hips)
        else:
            _, Pt = theirs.fk(rf, 1.0)
            _, Po = ours.fk(f, hips)
            lift(ours, f, low(Pt, theirs) * k - low(Po, ours), hips)


def sit_chair(frame, hips):
    """Muslos horizontales y canillas verticales: asiento a ~0,5 m (el clip original es para piernas chibi)."""
    ours, _, _, _ = reference()
    Rr, _ = ours.fk(np.tile((0, 0, 0, 1.0, 0, 0, 0), (len(kk.NAMES), 1)), 1.0)
    for s, sx in (("l", 1), ("r", -1)):
        for bone, ang in ((f"upperleg.{s}", -1.52), (f"lowerleg.{s}", 0.04), (f"foot.{s}", 0.0)):
            R, _ = ours.fk(frame, hips)
            i = IX[bone]
            new = rig.axis_rot(np.array((0, 0, 1.0)), sx * 0.09) @ rig.axis_rot(np.array((1.0, 0, 0)), ang) @ Rr[i]
            frame[i, 3:] = m2q(ours.parent_frame(R, bone).T @ new)
        frame[IX[f"toes.{s}"], 3:] = (1, 0, 0, 0)


def retarget(data, name=""):
    ours, theirs, hips, k = reference()
    out = data.copy()
    out[:, :, :3] = 0
    for n in ("root", "hips"):
        out[:, IX[n], :3] = data[:, IX[n], :3] * k / hips
    chair = name in ("Sit_Chair_Idle", "Sit_Chair_Pose")
    relaxed = name.startswith(("Idle", "Walking"))
    calm = name in RELAXED or name.startswith("Walking")
    for f in out:
        if relaxed:  # codos menos flexionados que en el chibi
            for s in "lr":
                i = IX[f"lowerarm.{s}"]
                k_codo = CFG["codo_reposo" if calm else "codo"]
                q = f[i, 3:] * (1 - k_codo) + np.array((1, 0, 0, 0)) * k_codo * np.sign(f[i, 3] or 1)
                f[i, 3:] = q / np.linalg.norm(q)
        if calm:
            hang(ours, f, hips)
        else:
            adduct(ours, f, hips)
        if chair:
            sit_chair(f, hips)
    planted = chair or (any(p in name for p in PLANTED) and "Jump" not in name)
    ground(out, data, planted)
    return out


def resample(data, seconds, loops_of):
    """data cíclico de `loops_of` segundos -> `seconds` segundos a 30 fps."""
    n = int(round(seconds * 30)) + 1
    idx = [int(round((i / 30 / loops_of % 1.0) * (len(data) - 1))) for i in range(n - 1)] + [0]
    return data[idx].copy()


def compose(kkd, clips):
    ours, _, hips, _ = reference()
    idle, dur = clips["Idle"]["basis"], clips["Idle"]["len"]
    rot = lambda f, b, ax, a: world_rot(ours, f, b, ax, a, hips)
    tau = 2 * math.pi

    def make(name, seconds, fn):
        fr = resample(idle, seconds, dur)
        for i, f in enumerate(fr):
            fn(f, i / (len(fr) - 1))
        clips[name] = dict(basis=fr, len=seconds, loop=True)

    def talk(f, t):
        a, b = math.sin(tau * t), math.sin(tau * t * 3)
        rot(f, "upperarm.r", X, -0.45 - 0.12 * a)
        rot(f, "lowerarm.r", X, -0.95 - 0.22 * b)
        rot(f, "hand.r", Z, 0.35 * math.sin(tau * t * 2))
        rot(f, "upperarm.l", X, -0.12 * max(0, math.sin(tau * (t + 0.5))))
        rot(f, "lowerarm.l", X, -0.55 * max(0, math.sin(tau * (t + 0.5))) - 0.1)
        rot(f, "head", X, 0.05 * math.sin(tau * t * 4))
        rot(f, "head", Z, 0.10 * a)

    def afraid(f, t):
        s = math.sin(tau * t * 11) * 0.02
        for side, sx in (("l", 1), ("r", -1)):
            rot(f, f"upperleg.{side}", X, -0.38)
            rot(f, f"lowerleg.{side}", X, 0.62)
            rot(f, f"foot.{side}", X, -0.24)
        rot(f, "spine", X, -0.10 + s)
        rot(f, "chest", X, 0.22 + s)
        for side, sx in (("l", 1), ("r", -1)):
            rot(f, f"upperarm.{side}", X, -0.85 - 0.12 * (side == "l") + s)
            rot(f, f"upperarm.{side}", Z, -sx * 0.22)
            rot(f, f"lowerarm.{side}", X, -1.55 + s * 2)
        rot(f, "head", Z, 0.32 + s * 2)
        rot(f, "head", X, -0.16)
        lift(ours, f, -sole_z(ours, f, sole_points(), hips), hips)

    def work(f, t):
        a, b = math.sin(tau * t * 2), math.sin(tau * t * 2 + 1.7)
        rot(f, "spine", X, 0.14)
        rot(f, "chest", X, 0.10)
        rot(f, "head", X, 0.20)
        for side, sx, m in (("l", 1, a), ("r", -1, b)):
            rot(f, f"upperarm.{side}", X, -0.48 - 0.08 * m)
            rot(f, f"upperarm.{side}", Z, -sx * 0.10)
            rot(f, f"lowerarm.{side}", X, -0.85 - 0.18 * m)
            rot(f, f"hand.{side}", Z, 0.2 * m * sx)

    def hammer(f, t):
        # sube lento, golpea rápido
        u = (t * 2) % 1.0
        k = u / 0.7 if u < 0.7 else 1 - ((u - 0.7) / 0.3) ** 2
        k = 0.5 - 0.5 * math.cos(math.pi * k)
        rot(f, "spine", X, 0.16 - 0.05 * k)
        rot(f, "chest", X, 0.10 - 0.06 * k)
        rot(f, "chest", Z, -0.12 * k)
        rot(f, "head", X, 0.18)
        rot(f, "upperarm.r", X, -0.30 - 0.75 * k)
        rot(f, "upperarm.r", Y, 0.20 * k)
        rot(f, "lowerarm.r", X, -0.75 - 0.95 * k)
        rot(f, "upperarm.l", X, -0.55)
        rot(f, "upperarm.l", Z, -0.18)
        rot(f, "lowerarm.l", X, -0.70)

    def planted(fn):
        def run(f, t):
            fn(f, t)
            lift(ours, f, -sole_z(ours, f, sole_points(), hips), hips)
        return run

    make("talk", 3.2, planted(talk))
    make("afraid", 2.0, afraid)
    make("work", 2.4, work)
    make("work_martillo", 2.4, hammer)


@functools.lru_cache(None)
def library():
    kkd = kk.load()
    clips = {}
    for key, data in kkd.items():
        if key.startswith("a:"):
            name = key[2:]
            clips[name] = dict(basis=retarget(data, name), len=float(kkd["d:" + name]), loop=is_loop(name))
    compose(kkd, clips)
    return clips


if __name__ == "__main__":
    clips = library()
    os.makedirs(kk.TMP, exist_ok=True)
    json.dump({n: dict(len=c["len"], loop=c["loop"], basis=np.round(c["basis"], 5).tolist()) for n, c in clips.items()},
              open(f"{kk.TMP}/anim.json", "w"))
    json.dump(dict(bones=kk.NAMES, logical=LOGICAL), open(f"{kk.TMP}/anim_meta.json", "w"))
    print(len(clips), "clips")
