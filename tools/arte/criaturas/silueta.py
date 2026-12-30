"""Silueta en texto (sin renderizar): python tools/arte/criaturas/silueta.py <id> [clip:segundos]...
Una letra por pieza; mayúscula = ancho de lo que se ve de frente, de costado y de arriba."""
import importlib
import sys

import build

import bpy
import numpy as np

import core

LET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"


def dibujo(P, letra, u, v, prof, titulo, cols=62):
    lo, hi = P.min(0), P.max(0)
    paso = max(hi[u] - lo[u], (hi[v] - lo[v]) * 0.9, 0.1) / cols
    w, h = int((hi[u] - lo[u]) / paso) + 1, int((hi[v] - lo[v]) / (paso * 2)) + 1
    G = [[" "] * w for _ in range(h)]
    for k in np.argsort(prof):  # lo más cercano se escribe último
        G[h - 1 - int((P[k, v] - lo[v]) / (paso * 2))][int((P[k, u] - lo[u]) / paso)] = letra[k]
    print(f"-- {titulo}  {hi[u] - lo[u]:.2f} x {hi[v] - lo[v]:.2f} m")
    print("\n".join("".join(r).rstrip() for r in G))


if __name__ == "__main__":
    cid = sys.argv[1]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    c = importlib.import_module(build.MODULES[cid]).build(cid)
    ob, grids, part, F, W, V = core.geometry(c)
    names = [b.name for b in c.bodies] + [s.name for s in c.sheets]
    P, L, idx = [], [], []
    for f, p in zip(F, part):
        if names[p].split(":")[0] in c.apagados:
            continue
        P.append(np.mean([V[i] for i in f], 0))
        idx.append(list(f)[:3])
        L.append(LET[p % len(LET)])
    P = np.array(P)
    print("piezas:", " ".join(f"{LET[i % len(LET)]}={n}" for i, n in enumerate(names)))
    dibujo(P, L, 0, 2, -P[:, 1], "frente")
    dibujo(P, L, 1, 2, P[:, 0], "costado (frente a la izquierda)")
    if len(sys.argv) > 2:
        rig = core.Rig(core.armature(c))
        c.rig_of["rig"] = rig
        clips = c.clips(rig)
        by = {}
        for k, w in enumerate(W):
            for n, x in w.items():
                by.setdefault(n, np.zeros(len(V)))[k] = x
        for a in sys.argv[2:]:
            n, s = a.split(":")
            cl = clips[n]
            S = core.skinned(rig, V, by, *core.pose_of(rig, cl, min(cl["n"] - 1, int(float(s) * 30))))
            Q = np.array([S[i].mean(0) for i in idx])
            dibujo(Q, L, 1, 2, Q[:, 0], f"{a} costado")
            dibujo(Q, L, 0, 2, -Q[:, 1], f"{a} frente")
