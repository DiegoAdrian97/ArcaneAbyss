"""Rig humanoide: huesos KayKit (misma orientación de reposo) con largos del cuerpo, y cuerpo re-posado a T."""
import numpy as np

import kk
import mh
from mh import BI, BONES


def _rot_between(a, b, frac=1.0):
    a = a / np.linalg.norm(a)
    b = b / np.linalg.norm(b)
    v = np.cross(a, b)
    s = np.linalg.norm(v)
    if s < 1e-8:
        return np.eye(3)
    return axis_rot(v / s, np.arctan2(s, a @ b) * frac)


def axis_rot(k, ang):
    K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]])
    return np.eye(3) + np.sin(ang) * K + (1 - np.cos(ang)) * K @ K


def _curl_fingers(V, head, tail, W, curl, puno=""):
    """Dedos en reposo: colgando medio cerrados, o cerrados sobre un mango en los lados de `puno`."""
    for s, S in (("l", "L"), ("r", "R")):
        wr = head[f"wrist.{S}"]
        n = np.cross(head[f"finger2-1.{S}"] - wr, head[f"finger5-1.{S}"] - wr)
        n /= np.linalg.norm(n)
        if n @ np.array([-1 if s == "l" else 1, 0, -1]) < 0:
            n = -n
        for f in range(1, 6):
            if s in puno:
                angs = (0.30, 0.55, 0.60) if f == 1 else (1.02, 1.42, 0.85)
            else:
                angs = (0.10, 0.22, 0.25) if f == 1 else tuple(curl * (0.62 + 0.14 * f) * k for k in (0.9, 1.25, 0.95))
            for j in (3, 2, 1):
                w = sum(W.get(f"finger{f}-{i}.{S}", 0) for i in range(j, 4))
                if np.isscalar(w):
                    continue
                piv = head[f"finger{f}-{j}.{S}"]
                d = tail[f"finger{f}-{j}.{S}"] - piv
                axis = np.cross(d, n)
                axis /= np.linalg.norm(axis)
                idx = np.nonzero(w > 1e-4)[0]
                for i in idx:
                    V[i] = piv + axis_rot(axis, angs[j - 1] * w[i]) @ (V[i] - piv)


def build(V, height, head_scale=1.07, hand_scale=1.08, curl=0.62, puno=""):
    """V: todos los vértices MH (mh.morph). Devuelve (V en T, joints {hueso: pos}, pesos N×len(BONES), W MH)."""
    head, tail = mh.joints(V)
    W = mh.mh_weights()
    Wm = mh.merged_weights()
    V = V.copy()
    _curl_fingers(V, head, tail, W, curl, puno)

    J = {"hips": (head["upperleg01.L"] + head["upperleg01.R"]) / 2 + (0, 0, 0.05),
         "spine": head["spine04"], "chest": head["spine02"], "head": head["neck02"]}
    for s, S in (("l", "L"), ("r", "R")):
        J[f"upperarm.{s}"] = head[f"upperarm01.{S}"]
        J[f"lowerarm.{s}"] = head[f"lowerarm01.{S}"]
        J[f"hand.{s}"] = head[f"wrist.{S}"]
        J[f"wrist.{s}"] = head[f"wrist.{S}"] + (head[f"lowerarm01.{S}"] - head[f"wrist.{S}"]) * 0.12
        if s in puno:  # el eje del mango: en el hueco que dejan los dedos cerrados, no adentro de la palma
            k1, k4 = head[f"finger2-1.{S}"], head[f"finger5-1.{S}"]
            n = np.cross(k1 - head[f"wrist.{S}"], k4 - head[f"wrist.{S}"])
            n /= np.linalg.norm(n)
            n = -n if n @ np.array([-1 if s == "l" else 1, 0, -1]) < 0 else n
            media = (head[f"finger3-1.{S}"] + head[f"finger4-1.{S}"]) / 2
            atras = head[f"wrist.{S}"] - media
            J[f"handslot.{s}"] = media + n * 0.031 + atras / np.linalg.norm(atras) * 0.004
        else:
            J[f"handslot.{s}"] = (head[f"finger3-1.{S}"] + head[f"wrist.{S}"] * 0.4) / 1.4
        J[f"upperleg.{s}"] = head[f"upperleg01.{S}"]
        J[f"lowerleg.{s}"] = head[f"lowerleg01.{S}"]
        J[f"foot.{s}"] = head[f"foot.{S}"]
        J[f"toes.{s}"] = head[f"toe3-1.{S}"]
        J[f"_tip.{s}"] = head[f"finger3-1.{S}"]

    # escala estilizada de cabeza y manos
    for bones, piv, sc in [(["head"], J["head"], head_scale)] + [
            ([f"hand.{s}"], J[f"hand.{s}"], hand_scale) for s in "lr"]:
        w = sum(Wm[:, BI[b]] for b in bones)[:, None]
        V += w * (V - piv) * (sc - 1)
    for s in "lr":
        for k in (f"handslot.{s}", f"_tip.{s}"):
            J[k] = J[f"hand.{s}"] + (J[k] - J[f"hand.{s}"]) * hand_scale

    # re-pose a la T de KayKit (LBS en 3 pasos para no colapsar el hombro)
    steps = 3
    for step in range(steps):
        frac = 1 / (steps - step)
        G, P = {}, dict(J)
        for s in "lr":
            x = 1 if s == "l" else -1
            chains = [[(f"upperarm.{s}", f"lowerarm.{s}", (x, 0, 0)), (f"lowerarm.{s}", f"hand.{s}", (x, 0, 0)),
                       (f"hand.{s}", f"_tip.{s}", (x, 0, 0))],
                      [(f"upperleg.{s}", f"lowerleg.{s}", (0, 0, -1)), (f"lowerleg.{s}", f"foot.{s}", (0, 0, -1)),
                       (f"foot.{s}", f"toes.{s}", None)]]
            for chain in chains:
                pos = J[chain[0][0]]
                for bone, child, d in chain:
                    R = np.eye(3) if d is None else _rot_between(J[child] - J[bone], np.array(d, float), frac)
                    G[bone] = R
                    P[bone] = pos
                    pos = pos + R @ (J[child] - J[bone])
                    P[child] = pos
            P[f"wrist.{s}"] = P[f"hand.{s}"] + G[f"lowerarm.{s}"] @ (J[f"wrist.{s}"] - J[f"hand.{s}"])
            G[f"wrist.{s}"] = (G[f"lowerarm.{s}"] + G[f"hand.{s}"]) / 2
            G[f"handslot.{s}"] = G[f"hand.{s}"]
            P[f"handslot.{s}"] = P[f"hand.{s}"] + G[f"hand.{s}"] @ (J[f"handslot.{s}"] - J[f"hand.{s}"])
            G[f"toes.{s}"] = np.eye(3)
        out = np.zeros_like(V)
        for i, b in enumerate(BONES):
            w = Wm[:, i]
            m = w > 0
            if not m.any():
                continue
            if b in G:
                out[m] += w[m, None] * ((V[m] - J[b]) @ G[b].T + P[b])
            else:
                out[m] += w[m, None] * V[m]
        V, J = out, P

    body = np.unique([v for f in mh.base()[2]["body"] for v, _ in f])
    floor = V[body, 2].min()
    k = height / (V[body, 2].max() - floor)
    V = (V - (0, 0, floor)) * k
    J = {n: (p - (0, 0, floor)) * k for n, p in J.items()}
    J["root"] = np.zeros(3)
    return V, J, Wm, W


def armature(J, extra=None):
    """Objeto Armature con la orientación de reposo KayKit. extra={hueso: (padre, cabeza, cola)}."""
    import bpy
    from mathutils import Matrix, Vector
    rest = kk.load()["rest"]
    arm = bpy.data.armatures.new("Armature")
    ob = bpy.data.objects.new("Armature", arm)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    for i, n in enumerate(kk.NAMES):
        eb = arm.edit_bones.new(n)
        eb.head, eb.tail = (0, 0, 0), (0, 0.1, 0)
        m = Matrix(rest[i].tolist()).to_3x3().to_4x4()
        m.translation = Vector(J[n])
        eb.matrix = m
        eb.length = 0.08
        if kk.PARENT[n]:
            eb.parent = arm.edit_bones[kk.PARENT[n]]
    for n, (par, h, t) in (extra or {}).items():
        eb = arm.edit_bones.new(n)
        eb.head, eb.tail = Vector(h), Vector(t)
        eb.parent = arm.edit_bones[par]
    bpy.ops.object.mode_set(mode="OBJECT")
    return ob
