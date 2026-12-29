"""Mide lo que volcó piezas_fase.gd: cuánto de cada pieza de jefe asoma del cuerpo y a qué distancia queda de él.
Uso: python tools/arte/criaturas/piezas_fase.py <id>...   Sale con 1 si algo queda enterrado o flotando."""
import json
import sys

import build  # noqa: F401  (rutas)
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

from jefes_glb import _inside

bad = False
for cid in sys.argv[1:]:
    d = json.load(open(f"/tmp/criaturas/piezas_{cid}.json"))
    V = np.array(d["cuerpo"]).reshape(-1, 3)
    tree = BVHTree.FromPolygons(V.tolist(), [(i, i + 1, i + 2) for i in range(0, len(V), 3)])
    print(f"== {cid}: alto {V[:, 1].max():.2f}, ancho {np.ptp(V[:, 0]):.2f}, frente {V[:, 2].min():.2f}, espalda {V[:, 2].max():.2f}")
    for name, pts in d["piezas"].items():
        P = np.array(pts).reshape(-1, 3)
        P = P[:: max(1, len(P) // 60)]
        out = np.mean([not _inside(tree, p) for p in P])
        gap = min(tree.find_nearest(Vector(p))[3] for p in P)
        ok = out >= 0.3 and (gap < 0.3 or out < 1.0)
        bad |= not ok
        print(f"  {'ok ' if ok else 'MAL'} {name:38s} asoma {out * 100:3.0f}%  separación {gap:.2f}")
    for name, p in d["debiles"].items():
        out = not _inside(tree, p)
        bad |= not out
        print(f"  {'ok ' if out else 'MAL'} débil {name:32s} {'afuera' if out else 'ADENTRO'}, a {tree.find_nearest(Vector(p))[3]:.2f}")
sys.exit(1 if bad else 0)
