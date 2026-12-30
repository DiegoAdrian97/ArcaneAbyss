"""Banco de poses para el Motion Matching del jugador, de capturas reales de caminar, trotar, correr, arrancar, frenar, girar, ir
de costado y para atrás (CMU, ver mocap.py). Cada cuadro guarda la pose del esqueleto propio y sus rasgos ya pesados.

  python3 tools/arte/personajes/pasos.py && godot --headless --path . -s res://tools/arte/personajes/pasos.gd

Lee reposo.json (huesos del jugador, lo escribe pasos.gd -- reposo) y deja pasos.bin, que pasos.gd guarda como assets/anim/pasos.res.
"""
import json
import os
import subprocess

import numpy as np
from scipy.cluster.vq import kmeans2
from scipy.signal import hilbert
from scipy.spatial.transform import Rotation as Rot

import mocap

AQUI = os.path.dirname(os.path.abspath(__file__))
FPS = 30
TOMAS = [f"16_{n:02d}" for n in [8, *range(11, 59)]] + ["69_01", "69_03", "69_16", "69_17", "69_28", "69_33", "69_50", "69_56", "69_58", "69_60", "69_36:20"]
AL_REVES = ["16_21", "16_22", "16_35", "16_36", "16_37"]  # trotar para atrás: nadie lo grabó
ADELANTE = [6, 12, 18]  # cuadros a futuro que mira la búsqueda: 0,2, 0,4 y 0,6 s
HUESOS = dict(mocap.HUESOS, **{"toes.l": "LeftToeBase", "toes.r": "RightToeBase"})
HUESOS = {h: b for h, b in HUESOS.items() if not h.startswith("hand")}
# Cuánto pesa cada rasgo (metros, m/s, radianes, 1).
PESO = dict(pie=2.2, fase=0.55, vpie=0.32, vcad=0.9, ruta=2.6, giro=1.1)


def suave(a, w):
    n = np.ones(w) / w
    return np.apply_along_axis(lambda x: np.convolve(np.pad(x, (w // 2, w // 2), "edge"), n, "valid"), 0, a)


def reposo():
    b = json.load(open(f"{AQUI}/reposo.json"))
    g = {}
    for i, x in enumerate(b):
        r, o = Rot.from_quat(x["q"]), np.array(x["o"])
        if x["p"] >= 0:
            pr, po = g[x["p"]]
            r, o = pr * r, po + pr.apply(o)
        g[i] = (r, o)
    return b, g


def toma(nombre, huesos, glob, reves=False):
    nombre, _, tope = nombre.partition(":")
    ruta = f"{mocap.SRC}/{nombre}.bvh"
    if not os.path.exists(ruta):
        os.makedirs(mocap.SRC, exist_ok=True)
        subprocess.run(["curl", "-sfo", ruta, mocap.URL % (int(nombre.split("_")[0]), nombre)], check=True)
    b = mocap.leer(ruta)
    R, P = mocap.globales(b)
    ix = {h: b[0].index(m) for h, m in HUESOS.items()}
    paso = round(1 / FPS / b[4])
    corte = slice(1, 1 + int(tope) * FPS * paso if tope else None)
    medio = Rot.from_euler("y", np.pi)
    q = {h: medio * R[j][corte][::paso] * R[j][0].inv() * medio.inv() for h, j in ix.items()}  # el frente propio es -Z
    nom = {x["n"]: i for i, x in enumerate(huesos)}
    largo = lambda a, b_: np.linalg.norm(P[ix[a]][0] - P[ix[b_]][0])
    propio = lambda a, b_: np.linalg.norm(glob[nom[a]][1] - glob[nom[b_]][1])
    k = (propio("upperleg.l", "lowerleg.l") + propio("lowerleg.l", "foot.l")) / (largo("upperleg.l", "lowerleg.l") + largo("lowerleg.l", "foot.l"))
    pos = {h: medio.apply(P[ix[h]][corte][::paso]) * k for h in ("hips", "foot.l", "foot.r", "toes.l", "toes.r")}
    if reves:
        q = {h: r[::-1] for h, r in q.items()}
        pos = {h: p[::-1] for h, p in pos.items()}
    n = len(pos["hips"])
    fr = q["hips"].apply([0, 0, -1.0])
    rumbo = suave(np.unwrap(np.arctan2(-fr[:, 0], -fr[:, 2]))[:, None], 11)[:, 0]
    camino = suave(pos["hips"][:, [0, 2]], 9)
    quita = Rot.from_rotvec(np.outer(-rumbo, [0, 1, 0]))
    G = {h: quita * r for h, r in q.items()}
    # hueso a hueso con las medidas propias
    glo, loc, lugar = {}, np.zeros((n, len(huesos), 4)), {}
    vaiven = quita.apply(np.stack([pos["hips"][:, 0] - camino[:, 0], np.zeros(n), pos["hips"][:, 2] - camino[:, 1]], 1))
    for i, x in enumerate(huesos):
        rr = glob[i][0]
        if x["n"] in G:
            glo[i] = G[x["n"]] * rr
        elif x["p"] < 0:
            glo[i] = Rot.concatenate([rr] * n)
        else:
            glo[i] = glo[x["p"]] * Rot.from_quat(x["q"])
        loc[:, i] = (glo[i] if x["p"] < 0 else glo[x["p"]].inv() * glo[i]).as_quat()
        if x["p"] < 0:
            lugar[i] = np.zeros((n, 3))
        elif x["n"] == "hips":
            lugar[i] = glob[i][1] + vaiven
        else:
            lugar[i] = lugar[x["p"]] + glo[x["p"]].apply(x["o"])
    # el pie más bajo toca el piso, salvo en el vuelo de la carrera
    piso = np.min([lugar[nom[h]][:, 1] - glob[nom[h]][1][1] for h in ("foot.l", "foot.r", "toes.l", "toes.r")], 0)
    cap = np.min([pos[h][:, 1] - np.percentile(pos[h][:, 1], 3) for h in ("foot.l", "foot.r", "toes.l", "toes.r")], 0)
    vuelo = np.clip(suave(cap[:, None], 3)[:, 0] - 0.02, 0, 0.12)
    baja = vuelo - piso
    for i in range(1, len(huesos)):
        lugar[i] = lugar[i] + np.stack([np.zeros(n), baja, np.zeros(n)], 1)
    # rasgos
    v = np.gradient(camino, axis=0) * FPS
    v3 = quita.apply(np.stack([v[:, 0], np.zeros(n), v[:, 1]], 1))
    vyaw = np.gradient(rumbo) * FPS
    pies = [lugar[nom[f"foot.{l}"]] for l in "lr"]
    vp = [np.gradient(p, axis=0) * FPS for p in pies]
    s = pies[1][:, 2] - pies[0][:, 2]  # izquierdo adelante: positivo
    a = np.unwrap(np.angle(hilbert(suave((s - suave(s[:, None], min(41, n // 2 * 2 - 1))[:, 0])[:, None], 3)[:, 0])))
    anda = np.abs(v3[:, 2]) > 0.45
    fase = np.where(v3[:, 2] > 0, -a, a)
    rut, gir = [], []
    for d in ADELANTE:
        j = np.minimum(np.arange(n) + d, n - 1)
        sobra = (np.arange(n) + d - j)[:, None] / FPS
        p = camino[j] + v[j] * sobra - camino
        rut.append(quita.apply(np.stack([p[:, 0], np.zeros(n), p[:, 1]], 1))[:, [0, 2]])
        gir.append(rumbo[j] + vyaw[j] * sobra[:, 0] - rumbo)
    F = np.concatenate([pies[0] * PESO["pie"], (np.cos(fase) * anda * PESO["fase"])[:, None], pies[1] * PESO["pie"], (np.sin(fase) * anda * PESO["fase"])[:, None],
                        vp[0] * PESO["vpie"], v3[:, :1] * PESO["vcad"], vp[1] * PESO["vpie"], v3[:, 2:] * PESO["vcad"],
                        rut[0] * PESO["ruta"], rut[1] * PESO["ruta"], rut[2] * PESO["ruta"], np.stack([gir[1], gir[2]], 1) * PESO["giro"]], 1)
    cad = lugar[nom["hips"]] - glob[nom["hips"]][1]
    mov = np.stack([v3[:, 0], v3[:, 2], vyaw, np.where(anda, np.mod(fase / (2 * np.pi), 1.0), -1.0)], 1)
    apoya = np.zeros(n, np.uint8)
    for i in (0, 1):
        alto = np.minimum(pies[i][:, 1] - glob[nom["foot.l"]][1][1], lugar[nom[["toes.l", "toes.r"][i]]][:, 1] - glob[nom["toes.l"]][1][1])
        giro = np.stack([-pies[i][:, 2] * -vyaw, np.zeros(n), -pies[i][:, 0] * vyaw], 1)  # el giro del cuerpo también lo mueve
        apoya |= ((np.linalg.norm((vp[i] + v3 + giro)[:, [0, 2]], axis=1) < 0.7) & (alto < 0.03)).astype(np.uint8) << i
    # patinaje del pie apoyado, para saber si la pose va con la velocidad
    resb = [np.linalg.norm((vp[i] + v3)[:, [0, 2]], axis=1)[pies[i][:, 1] < glob[nom["foot.l"]][1][1] + 0.025] for i in (0, 1)]
    return dict(apoya=apoya, pose=loc, cadera=cad, F=F, mov=mov, resbala=np.concatenate(resb), nombre=nombre, ciclos=(a[-1] - a[0]) / 2 / np.pi, metros=np.abs(v3[:, 2]).sum() / FPS)


def espejo(t, huesos):
    """La misma toma con el otro pie: se refleja el eje X."""
    nom = {x["n"]: i for i, x in enumerate(huesos)}
    otro = [nom[x["n"].replace(".l", ".R").replace(".r", ".l").replace(".R", ".r")] for x in huesos]
    m = dict(t)
    m["pose"] = t["pose"][:, otro] * [1, -1, -1, 1]
    m["cadera"] = t["cadera"] * [-1, 1, 1]
    F = t["F"]
    x = np.array([-1, 1, 1])
    m["F"] = np.concatenate([F[:, 4:7] * x, -F[:, 3:4], F[:, 0:3] * x, -F[:, 7:8], F[:, 12:15] * x, -F[:, 11:12], F[:, 8:11] * x, F[:, 15:16],
                             F[:, 16:22] * [-1, 1, -1, 1, -1, 1], -F[:, 22:24]], 1)
    mv = t["mov"].copy()
    mv[:, [0, 2]] *= -1
    mv[:, 3] = np.where(mv[:, 3] < 0, -1, np.mod(mv[:, 3] + 0.5, 1.0))
    m["mov"] = mv
    m["apoya"] = (t["apoya"] >> 1) | ((t["apoya"] & 1) << 1)
    return m


if __name__ == "__main__":
    huesos, glob = reposo()
    todas = [toma(t, huesos, glob) for t in TOMAS] + [toma(t, huesos, glob, True) for t in AL_REVES]
    todas += [espejo(t, huesos) for t in todas]
    ini, hasta = 0, []
    for t in todas:
        ini += len(t["F"])
        hasta += [ini] * len(t["F"])
    une = lambda c: np.concatenate([t[c] for t in todas])
    F, hasta = une("F"), np.array(hasta)
    # candidatos: uno de cada dos cuadros, sin los últimos de cada toma, que no tienen por dónde seguir
    cand = np.array([i for i in range(0, len(F), 2) if hasta[i] - i > 12])
    np.random.seed(7)
    cen, g = kmeans2(F[cand], 110, minit="++", iter=40)
    orden = np.argsort(g, kind="stable")
    cand, g = cand[orden], g[orden]
    grupos = [(np.searchsorted(g, c), np.searchsorted(g, c, "right")) for c in range(len(cen))]
    vivos = [c for c, (a, b) in enumerate(grupos) if b > a]
    radio = [float(np.linalg.norm(F[cand[a:b]] - cen[c], axis=1).max()) for c, (a, b) in enumerate(grupos) if b > a]
    cen, grupos = cen[vivos], [grupos[c] for c in vivos]
    pose = une("pose")
    pose *= np.where(pose[..., 3:] < 0, -1, 1)
    res = np.concatenate([t["resbala"] for t in todas])
    print(len(F), "cuadros", len(cand), "candidatos", len(cen), "grupos, patina (mediana, p90) m/s:", np.round(np.percentile(res, [50, 90]), 2))
    rec = [(t["metros"] / (len(t["F"]) / FPS), t["metros"] / max(t["ciclos"], 0.1)) for t in todas if t["ciclos"] > 0.8 and t["nombre"][:3] == "16_" and t["metros"] / (len(t["F"]) / FPS) > 0.8]
    rec = np.array(rec)
    c = np.polyfit(np.log(rec[:, 0]), np.log(rec[:, 1]), 1)
    print("metros por ciclo: %.3f * v ^ %.3f" % (np.exp(c[1]), c[0]), {v: round(float(np.exp(c[1]) * v ** c[0]), 2) for v in (1.1, 1.7, 2.8, 3.2, 4.2, 5.0)})
    cab = dict(cuadros=len(F), huesos=[x["n"] for x in huesos], candidatos=len(cand), grupos=[[int(a), int(b)] for a, b in grupos], radio=radio)
    with open(f"{AQUI}/pasos.bin", "wb") as f:
        j = json.dumps(cab).encode()
        f.write(len(j).to_bytes(4, "little") + j)
        for x in (pose, une("cadera"), F, une("mov"), cen):
            f.write(x.astype("<f4").tobytes())
        for x in (hasta, cand):
            f.write(x.astype("<i4").tobytes())
        f.write(une("apoya").tobytes())
