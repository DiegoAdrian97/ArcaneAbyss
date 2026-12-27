"""Captura de movimiento real -> poses para nuestro esqueleto. Fuente: CMU Graphics Lab Motion Capture Database (uso libre;
NSF EIA-0196217), conversión BVH de B. Hahne: github.com/una-dinosauria/cmu-mocap.

  python3 tools/arte/personajes/mocap.py [--ver]      escribe tools/arte/personajes/mocap.json (lo lee andar.gd)

Cada pose son giros globales desde la T (los mismos que arma andar.gd) y el corrimiento de la cadera en largos de pierna.
De cada grabación se busca solo el tramo más quieto de pies que mejor empalma consigo mismo, y se cierra en bucle.
"""
import json
import os
import subprocess
import sys

import numpy as np
from scipy.spatial.transform import Rotation as Rot, Slerp

AQUI = os.path.dirname(os.path.abspath(__file__))
SRC = os.environ.get("CMU_BVH", "/home/claude/ext/cmu")
URL = "https://raw.githubusercontent.com/una-dinosauria/cmu-mocap/master/data/%03d/%s.bvh"
FPS = 15
HUESOS = dict(hips="Hips", spine="Spine", chest="Spine1", head="Head", **{
    f"{a}.{s}": S + b for s, S in (("l", "Left"), ("r", "Right")) for a, b in
    (("upperarm", "Arm"), ("lowerarm", "ForeArm"), ("hand", "Hand"), ("upperleg", "UpLeg"), ("lowerleg", "Leg"), ("foot", "Foot"))})
# clip: (grabación, segundos mínimo y máximo, peso de tener los pies quietos)
CLIPS = {
    "espera": ("113_21", 4.5, 9, 2.5), "espera_mujer": ("40_10", 4.5, 9, 2.5), "espera_vieja": ("137_32", 6, 9, 2.0),
    "espera_fuerte": ("137_41", 6, 10, 2.0), "espera_b": ("111_28", 5, 9, 2.5),
    "charla": ("18_08", 6, 10, 0.7), "charla_b": ("19_08", 4.5, 9, 0.7), "charla_c": ("86_15", 4.5, 9, 2.5),
    "martillo": ("62_07", 2.2, 6, 1.5), "lava": ("79_90", 2.2, 6, 1.5), "corta": ("79_10", 2.2, 6, 1.5),
    "sentado": ("114_05", 5, 9, 0.8), "susto": ("79_73", 2.2, 5, 1.0),
}


def leer(ruta):
    nombres, padres, canales, off, pila = [], [], [], [], []
    lineas = open(ruta).read().split("\n")
    i = 0
    fin = False
    while not lineas[i].startswith("MOTION"):
        p = lineas[i].split()
        i += 1
        if not p:
            continue
        if p[0] in ("ROOT", "JOINT"):
            padres.append(pila[-1] if pila else -1)
            nombres.append(p[1])
            pila.append(len(nombres) - 1)
        elif p[0] == "End":
            fin = True
        elif p[0] == "OFFSET" and not fin:
            off.append([float(x) for x in p[1:4]])
        elif p[0] == "CHANNELS":
            canales.append(int(p[1]))
        elif p[0] == "}":
            if fin:
                fin = False
            else:
                pila.pop()
    paso = float(lineas[i + 2].split()[-1])
    datos = np.array([[float(x) for x in l.split()] for l in lineas[i + 3:] if l.strip()])
    return nombres, padres, np.array(off), canales, paso, datos


def globales(b):
    nombres, padres, off, canales, paso, D = b
    c, R, P = 0, [], []
    for j, p in enumerate(padres):
        pos = D[:, c:c + 3] if canales[j] == 6 else None
        c += 3 if canales[j] == 6 else 0
        r = Rot.from_euler("ZYX", D[:, c:c + 3], degrees=True)
        c += 3
        if p < 0:
            R.append(r)
            P.append(pos)
        else:
            R.append(R[p] * r)
            P.append(P[p] + R[p].apply(off[j]))
    return R, P


def tramo(clip):
    toma, corto, largo, quieto = CLIPS[clip]
    ruta = f"{SRC}/{toma}.bvh"
    if not os.path.exists(ruta):
        os.makedirs(SRC, exist_ok=True)
        subprocess.run(["curl", "-sfo", ruta, URL % (int(toma.split("_")[0]), toma)], check=True)
    b = leer(ruta)
    R, P = globales(b)
    ix = {n: b[0].index(m) for n, m in HUESOS.items()}
    pierna = np.linalg.norm(P[ix["lowerleg.l"]][0] - P[ix["upperleg.l"]][0]) + np.linalg.norm(P[ix["foot.l"]][0] - P[ix["lowerleg.l"]][0])
    paso = max(1, round(1 / FPS / b[4]))
    Q = {n: R[j][1:][::paso] * R[j][0].inv() for n, j in ix.items()}
    pos = {n: (P[ix[n]][1:][::paso]) / pierna for n in ("hips", "foot.l", "foot.r", "hand.l", "hand.r")}
    n = len(pos["hips"])
    v = lambda k: np.concatenate([[0], np.linalg.norm(np.diff(pos[k], axis=0), axis=1)]) * FPS
    pies = v("foot.l") + v("foot.r")
    acum = np.concatenate([[0], np.cumsum(pies)])
    W = 6
    alta = np.concatenate([[0], np.cumsum(sum(np.maximum(0, pos[f"hand.{l}"][:, 1] - pos["hips"][:, 1] - 0.45) for l in "lr"))])[:n]
    mejor = None
    rasgo = np.concatenate([Q[h].as_matrix().reshape(n, 9) * w for h, w in
                            (("chest", 1), ("head", 0.6), ("upperarm.l", 1), ("upperarm.r", 1), ("lowerarm.l", 1), ("lowerarm.r", 1), ("hips", 1))]
                           + [pos["hips"] * 6, pos["foot.l"] * 6 * quieto, pos["foot.r"] * 6 * quieto], 1)
    for a in range(W + 2, n - int(corto * FPS) - 2):
        e = np.arange(a + int(corto * FPS), min(n - 1, a + int(largo * FPS)))
        if not len(e):
            continue
        une = np.linalg.norm(rasgo[e] - rasgo[a], axis=1) + 0.5 * np.linalg.norm(rasgo[e - 3] - rasgo[a - 3], axis=1)
        anda = (acum[e] - acum[a]) / (e - a) * quieto * 8
        mano = (alta[e] - alta[a]) / (e - a) * 30  # sin manos por encima de los hombros
        c = une + anda + mano
        k = int(np.argmin(c))
        if mejor is None or c[k] < mejor[0]:
            mejor = (float(c[k]), a, int(e[k]))
    costo, a, e = mejor
    m = e - a
    # al frente: la cadera mira a -Z en promedio (la captura mira a +Z)
    fr = Q["hips"][a:e].apply([0, 0, 1.0]).mean(0)
    giro = Rot.from_euler("y", np.pi - np.arctan2(fr[0], fr[2]))
    media = Rot.from_euler("y", np.pi)  # el espacio de reposo también se da vuelta
    out = {}
    for h, q in Q.items():
        q = giro * q * media.inv()
        s = [q[a + k] for k in range(m)]
        for k in range(W):  # el final se funde con lo que venía antes del principio
            w = (k + 1) / (W + 1)
            otro = q[a - W + k]
            s[m - W + k] = Slerp([0, 1], Rot.concatenate([s[m - W + k], otro]))(w)
        out[h] = Rot.concatenate(s).as_quat()
    centro = (pos["foot.l"][a:e].mean(0) + pos["foot.r"][a:e].mean(0)) / 2
    lug = {}
    for h in ("hips", "foot.l", "foot.r"):
        p = giro.apply(pos[h] - centro)
        s = p[a:e].copy()
        for k in range(W):
            w = (k + 1) / (W + 1)
            s[m - W + k] = s[m - W + k] * (1 - w) + p[a - W + k] * w
        lug[h] = s
    abre = float(np.abs(lug["foot.l"][:, 0] - lug["foot.r"][:, 0]).mean())
    print(f"{clip:13s} {toma:7s} {a / FPS:6.1f}s + {m / FPS:4.1f}s  empalme {costo:.2f}  pies {acum[e] - acum[a]:.2f}  abre {abre:.2f}")
    d = lambda A, k: np.round(A, k).reshape(-1).tolist()
    return dict(largo=round(m / FPS, 3), n=m, giros={h: d(q, 4) for h, q in out.items()}, lugares={h: d(p, 4) for h, p in lug.items()})


if __name__ == "__main__":
    todo = {c: tramo(c) for c in CLIPS}
    json.dump(todo, open(f"{AQUI}/mocap.json", "w"), separators=(",", ":"))
    print(os.path.getsize(f"{AQUI}/mocap.json") // 1024, "KB")
