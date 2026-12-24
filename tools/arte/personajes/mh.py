"""Malla base MakeHuman (CC0) + targets + articulaciones + pesos sobre nuestros huesos. Metros, Z arriba, frente -Y."""
import functools
import json
import os

import numpy as np

MH = os.environ.get("MH_DATA", "/home/claude/ext/mh/makehuman/data")
SIDES = ("l", "r")
BONES = ["root", "hips", "spine", "chest", "head"] + [
    f"{b}.{s}" for s in SIDES for b in
    ("upperarm", "lowerarm", "wrist", "hand", "handslot", "upperleg", "lowerleg", "foot", "toes")
] + ["capa_1", "capa_2", "capa_3"]
BI = {b: i for i, b in enumerate(BONES)}


@functools.lru_cache(None)
def base():
    V, VT, groups, joints, g = [], [], {}, {}, None
    for line in open(f"{MH}/3dobjs/base.obj"):
        p = line.split()
        if not p:
            continue
        if p[0] == "v":
            V.append([float(x) for x in p[1:4]])
        elif p[0] == "vt":
            VT.append([float(x) for x in p[1:3]])
        elif p[0] == "g":
            g = p[1]
        elif p[0] == "f":
            f = [tuple(int(i) - 1 for i in t.split("/")[:2]) for t in p[1:]]
            groups.setdefault(g, []).append(f)
    return np.array(V), np.array(VT), groups


@functools.lru_cache(None)
def _target(name):
    rows = [l.split() for l in open(f"{MH}/targets/{name}.target") if l.strip() and l[0] != "#"]
    d = np.array(rows, float).reshape(-1, 4)  # algunos targets "promedio" vienen vacíos
    return d[:, 0].astype(int), d[:, 1:4]


@functools.lru_cache(None)
def skeleton():
    return json.load(open(f"{MH}/rigs/default.mhskel")), json.load(open(f"{MH}/rigs/default_weights.mhw"))["weights"]


def _blend(t, names):
    """t en [-1,1] -> pesos de (min, medio, max)."""
    t = float(np.clip(t, -1, 1))
    return [(n, w) for n, w in zip(names, (max(-t, 0), 1 - abs(t), max(t, 0))) if w > 1e-3]


def morph(female, old=0.0, muscle=0.0, weight=0.0, height=0.0, ideal=0.7, race=None, detail=None):
    """old 0=25 años, 1=70. muscle/weight/height en [-1,1]. detail={'nose/nose-hump-incr':w}; 'X' sin l-/r- aplica ambos."""
    V = base()[0].copy()

    def add(name, w):
        if w > 1e-3 and os.path.exists(f"{MH}/targets/{name}.target"):
            i, d = _target(name)
            V[i] += d * w

    sex = "female" if female else "male"
    ages = [(a, w) for a, w in (("young", 1 - old), ("old", old)) if w > 1e-3]
    race = race or {"caucasian": 1.0}
    for age, wa in ages:
        for r, wr in race.items():
            add(f"macrodetails/{r}-{sex}-{age}", wa * wr)
        for m, wm in _blend(muscle, ("minmuscle", "averagemuscle", "maxmuscle")):
            for k, wk in _blend(weight, ("minweight", "averageweight", "maxweight")):
                w = wa * wm * wk
                add(f"macrodetails/universal-{sex}-{age}-{m}-{k}", w)
                stem = f"{sex}-{age}-{m}-{k}"
                add(f"macrodetails/height/{stem}-{'max' if height > 0 else 'min'}height", w * abs(height))
                add(f"macrodetails/proportions/{stem}-idealproportions", w * ideal)
    for name, w in (detail or {}).items():
        folder, leaf = name.rsplit("/", 1)
        if os.path.exists(f"{MH}/targets/{name}.target"):
            add(name, w)
        else:
            got = False
            for s in SIDES:
                p = f"{folder}/{s}-{leaf}"
                got |= os.path.exists(f"{MH}/targets/{p}.target")
                add(p, w)
            assert got, f"target inexistente: {name}"
    # MH: decímetros, Y arriba, frente +Z  ->  metros, Z arriba, frente -Y
    return np.stack([V[:, 0], -V[:, 2], V[:, 1]], 1) * 0.1


def joints(V):
    sk = skeleton()[0]
    jv = {k: V[v].mean(0) for k, v in sk["joints"].items()}
    head = {n: jv[b["head"]] for n, b in sk["bones"].items()}
    tail = {n: jv[b["tail"]] for n, b in sk["bones"].items()}
    return head, tail


def mh_weights():
    n = len(base()[0])
    out = {}
    for bone, lst in skeleton()[1].items():
        w = np.zeros(n)
        a = np.array(lst)
        w[a[:, 0].astype(int)] = a[:, 1]
        out[bone] = w
    return out


def _target_bones(mhb):
    name, _, side = mhb.partition(".")
    s = "." + side.lower() if side else ""
    if name in ("root", "pelvis", "spine05"):
        return {"hips": 1}
    if name in ("spine04", "spine03"):
        return {"spine": 1}
    if name in ("spine02", "spine01", "breast", "clavicle"):
        return {"chest": 1}
    if name == "shoulder01":
        return {"chest": 0.7, "upperarm" + s: 0.3}
    if name == "neck01":
        return {"chest": 0.65, "head": 0.35}
    if name == "neck02":
        return {"chest": 0.25, "head": 0.75}
    for pre, ours in (("upperarm", "upperarm"), ("lowerarm", "lowerarm"), ("upperleg", "upperleg"),
                      ("lowerleg", "lowerleg"), ("foot", "foot"), ("toe", "toes")):
        if name.startswith(pre):
            return {ours + s: 1}
    if name == "wrist":
        return {"wrist" + s: 0.4, "hand" + s: 0.6}
    if name.startswith(("finger", "metacarpal")):
        return {"hand" + s: 1}
    return {"head": 1}


def merged_weights():
    n = len(base()[0])
    W = np.zeros((n, len(BONES)))
    for mhb, w in mh_weights().items():
        for ours, f in _target_bones(mhb).items():
            W[:, BI[ours]] += w * f
    s = W.sum(1, keepdims=True)
    W[s[:, 0] < 1e-6, BI["root"]] = 1
    return W / np.maximum(W.sum(1, keepdims=True), 1e-9)
