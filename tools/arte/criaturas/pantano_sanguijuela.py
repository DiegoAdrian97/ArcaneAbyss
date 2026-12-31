"""Sanguijuela reina: sin patas, anillada, boca redonda con tres coronas de dientes y cuatro labios que se abren.
attack_a = se yergue y muerde hacia abajo; attack_b = se alza entera y sorbe (especial "sorbo")."""
import math

import numpy as np

import pantano_util as U
import sdf
from anims import kf
from pantano_util import E, TAU, v

ADELANTE = [v(0, 0.12, 0.36), v(0, -0.20, 0.45), v(0, -0.46, 0.66), v(0, -0.62, 0.94), v(0, -0.88, 1.08)]
ATRAS = [v(0, 0.12, 0.36), v(0, 0.48, 0.31), v(0, 0.84, 0.25), v(0, 1.16, 0.18), v(0, 1.46, 0.11)]
BONES = {"root": (None, (0, 0, 0), (0, 0, 0.15)), "hips": ("root", (0, 0.12, 0.20), (0, 0.12, 0.45))}
par = "hips"
for n, a, b in zip(("f1", "f2", "f3", "head"), ADELANTE, ADELANTE[1:]):
    BONES[n] = (par, tuple(a), tuple(b))
    par = n
par = "hips"
for i in range(4):
    BONES[f"b{i + 1}"] = (par, tuple(ATRAS[i]), tuple(ATRAS[i + 1]))
    par = f"b{i + 1}"
BOCA = ADELANTE[-1]
EJE = (ADELANTE[-1] - ADELANTE[-2]) / np.linalg.norm(ADELANTE[-1] - ADELANTE[-2])
LADO = v(1, 0, 0)
ARR = np.cross(EJE, LADO)
ARR = ARR if ARR[2] > 0 else -ARR
LABIOS = dict(u=math.pi / 2, l=0.0, d=-math.pi / 2, r=math.pi)


def aro(a, r, adel=0.0):
    return BOCA + EJE * adel + (LADO * math.cos(a) + ARR * math.sin(a)) * r


for n, a in LABIOS.items():
    BONES[f"labio_{n}"] = ("head", tuple(aro(a, 0.17, 0.02)), tuple(aro(a, 0.27, 0.16)))


def build(cid="sanguijuela_reina"):
    c = U.nueva(cid, emis=4.0)
    c.bones = BONES
    c.hands = ("labio_r", "labio_l")
    c.mouth, c.centre = tuple(BOCA + EJE * 0.1), (0, 0, 0.6)
    c.mats.update(
        lomo=dict(c="3a1f2a", c2="5c3a1c", c2s=8.0, kind="hide", rough=0.16, bump=1.5, hi=1.0),
        panza=dict(c="9c5a4a", c2="6a3440", c2s=12.0, kind="hide", rough=0.22, bump=1.2, hi=0.9),
        raya=dict(c="b8862c", c2="7a4a18", c2s=16.0, kind="hide", rough=0.2, hi=1.0),
        encia=dict(c="8a1c28", c2="4a0a14", c2s=14.0, kind="hide", rough=0.15, hi=1.0),
        huevo=dict(c="d8c46a", glow=("ffb040", 0.55)))
    rng = np.random.default_rng(31)

    body = U.soft(c, "cuerpo", 5200, "lomo", bone="hips", voxel=0.009, k=0.028, blend=0.07, noise=((0.004, 22, 1),))

    def tramo(a, b, r0, r1, bone, n=4):
        body.cap(a, b, r0, r1, bone=bone)
        body.cap(a - (0, 0, r0 * 0.28), b - (0, 0, r1 * 0.28), r0 * 0.82, r1 * 0.82, bone=bone, mat="panza")
        d = (b - a) / np.linalg.norm(b - a)
        side = np.cross(d, (0, 0, 1))
        side /= np.linalg.norm(side)
        up = np.cross(side, d)
        for j in range(n):                                   # anillos
            u = (j + 0.5) / n
            q, r = a + (b - a) * u, r0 + (r1 - r0) * u
            pts = [q + (side * math.cos(w) + up * math.sin(w)) * r for w in np.linspace(0, TAU, 13)]
            for i in range(12):
                body.cap(pts[i], pts[i + 1], r * 0.075, bone=bone, k=0.014,
                         mat="raya" if i in (1, 4) else ("panza" if i > 6 else None))
    for i, (r0, r1) in enumerate(((0.34, 0.29), (0.29, 0.245), (0.245, 0.215), (0.215, 0.235))):
        tramo(ADELANTE[i], ADELANTE[i + 1], r0, r1, ("f1", "f2", "f3", "head")[i])
    for i, (r0, r1) in enumerate(((0.34, 0.28), (0.28, 0.22), (0.22, 0.16), (0.16, 0.085))):
        tramo(ATRAS[i], ATRAS[i + 1], r0, r1, f"b{i + 1}")
    body.ell(BOCA + EJE * 0.20, (0.17, 0.17, 0.17), sub=True, k=0.03, mat="encia", bone="head")
    body.ell(BOCA + EJE * 0.05, (0.11, 0.11, 0.11), sub=True, k=0.02, mat="oscuro", bone="head")
    disco = U.part(c, "ventosa", "b4", 400, "panza", 0.008, 0.02)
    disco.ell(ATRAS[-1] + (0, 0.05, -0.04), (0.17, 0.19, 0.055))
    disco.ell(ATRAS[-1] + (0, 0.05, 0.02), (0.09, 0.10, 0.04), sub=True, k=0.01, mat="encia")

    teeth = []
    for k, (n, r, adel, largo) in enumerate(((20, 0.185, 0.035, 0.085), (14, 0.135, 0.0, 0.070), (9, 0.085, -0.03, 0.052))):
        for i in range(n):
            a = TAU * (i + 0.5 * k) / n
            base = aro(a, r, adel)
            teeth.append(U.diente(f"diente{k}_{i}", base, aro(a, r - largo * 0.75, adel + largo * 0.65), 0.020 - 0.003 * k, "head", i + k * 30))
    c.sheet(teeth)
    for n, a in LABIOS.items():
        lab = U.part(c, f"labio{n}", f"labio_{n}", 340, "encia", 0.0065, 0.025)
        pts = [aro(a + d, 0.215, 0.05) for d in (-0.66, -0.22, 0.22, 0.66)]
        lab.limb(pts, [0.035, 0.055, 0.055, 0.035])
        lab.cap(aro(a, 0.22, 0.05), aro(a, 0.25, 0.16), 0.050, 0.018, mat="lomo")
        c.sheet(U.diente(f"colmillo{n}", aro(a, 0.22, 0.13), aro(a, 0.12, 0.30), 0.030, f"labio_{n}", int(a * 7) + 40))

    # ---- corona de púas de la reina y ojuelos
    crown = []
    for i in range(7):
        a = math.pi * (0.08 + 0.84 * i / 6)
        base = aro(a, 0.20, -0.14)
        h = 0.20 + 0.14 * math.sin(a) ** 4
        crown.append(U.diente(f"corona{i}", base, base + (aro(a, h, 0) - BOCA) - EJE * 0.10, 0.038, "head", i))
    c.sheet(crown)
    for x in (-1, 1):
        for j in range(3):
            p = aro(math.pi / 2 - x * (0.35 + 0.33 * j), 0.228, -0.06 - 0.015 * j)
            U.part(c, f"ojuelo{x}{j}", "head", 30, "acido", 0.0045, 0.001, ()).ell(p, (0.020 - 0.003 * j,) * 3)

    # ---- sacos de huevos en el lomo
    for i, (bone, p, r) in enumerate((("f1", (0.14, -0.08, 0.73), 0.10), ("hips", (-0.13, 0.14, 0.69), 0.125), ("b1", (0.10, 0.42, 0.62), 0.11),
                                      ("b1", (-0.11, 0.62, 0.53), 0.085), ("b2", (0.06, 0.84, 0.46), 0.075), ("b3", (-0.03, 1.10, 0.34), 0.05))):
        U.part(c, f"huevo{i}", bone, 180, "huevo", 0.0065, 0.008, ((0.006, 30, 3),)).ell(p, (r, r, r * 1.1))
        c.sheet(sdf.tube(f"saco{i}", [v(*p) + (r * 0.95 * math.cos(w), r * 0.95 * math.sin(w), -r * 0.25) for w in np.linspace(0, TAU, 10)[:-1]],
                         r * 0.16, bone, "encia", seg=4, closed=True))
    slime = []
    for i in range(10):
        a = math.pi * (1.1 + 0.8 * i / 9)
        slime.append(U.cuelga(f"baba{i}", aro(a, 0.21, 0.05), float(rng.uniform(0.08, 0.20)), "head", "baba", 0.012, 0.012, i, n=4))
    c.sheet(slime)

    el = []
    for i, (bone, p) in enumerate((("f1", (0, -0.18, 0.72)), ("hips", (0, 0.12, 0.68)), ("b1", (0, 0.48, 0.57)), ("b2", (0, 0.84, 0.45)), ("b3", (0, 1.16, 0.32)))):
        for x in (-1, 1):
            a = v(*p) + (x * 0.12, 0, -0.04)
            el.append(U.diente(f"elite:aguijon{i}{x}", a, a + (x * 0.24, 0.12, 0.30 - 0.03 * i), 0.045, bone, i, "raya"))
    c.sheet(el)
    U.ajustar(c, 10400)
    c.clips = lambda rig: U.clips(rig, pose, c.ground)
    return c


def pose(name, t, x):
    P = U.Pose()
    s = math.sin
    ph = TAU * t
    alza = {n: 0.0 for n in ("f1", "f2", "f3", "head")}     # + levanta
    ser = {n: 0.0 for n in ("f1", "f2", "f3", "head", "b1", "b2", "b3", "b4")}   # serpenteo lateral
    boca = 0.12                                              # apertura de los labios
    avanza, baja = 0.0, 0.0

    def erguir(k):
        for n, a in (("f1", 0.55), ("f2", 0.45), ("f3", 0.10), ("head", -0.35)):
            alza[n] += a * k

    if name == "idle":
        alza.update(f1=0.04 * s(ph), f2=0.07 * s(ph - 0.7), f3=0.08 * s(ph - 1.4), head=-0.10 * s(ph - 2))
        ser.update(f2=0.08 * s(ph), f3=0.12 * s(ph - 0.8), head=0.10 * s(ph - 1.6), b3=0.10 * s(ph), b4=0.20 * s(ph - 1))
        boca = 0.15 + 0.12 * s(ph * 2)
    elif name in ("walk", "run"):                             # oruga: se junta y se estira
        fast = name == "run"
        amp = 0.30 if fast else 0.20
        for i, n in enumerate(("head", "f3", "f2", "f1", "b1", "b2", "b3", "b4")):
            w = s(ph - i * 0.9)
            ser[n] = (0.18 if fast else 0.12) * s(ph - i * 0.9 + 1.5)
            if n in alza:
                alza[n] = amp * w * 0.55
        for i, n in enumerate(("f1", "f2", "f3", "head")):
            P.m(n, 0, 0.055 * s(ph - i * 1.3), 0)
        for i in range(2, 5):
            P.r(f"b{i}", amp * 0.5 * max(0, s(ph - 3.5 - i)))
        alza["f1"] += 0.05
        boca = 0.2 + (0.2 if fast else 0.05)
    elif name == "attack_a":                                  # echa la cabeza atrás y muerde
        a, g = U.golpe(x)
        erguir(0.85 * a)
        for n, w in (("f1", -0.10), ("f2", -0.28), ("f3", -0.35), ("head", -0.25)):
            alza[n] += w * g
        avanza = 0.10 * a - 0.45 * g
        boca = 0.1 + 1.0 * a - 0.35 * g
    elif name in ("attack_b", "cast"):                        # "sorbo": erguida, boca abierta, peristalsis
        a, g = U.golpe(x)
        k = float(kf(x, (0, 0), (0.7, 1), (1.25, 1), (1.45, 0)))
        erguir(k)
        alza["head"] -= 0.35 * g
        boca = 0.1 + 1.25 * k + 0.20 * s(x * 30) * g
        avanza = 0.08 * a - 0.12 * g
        for i, n in enumerate(("head", "f3", "f2", "f1")):
            P.m(n, 0, 0.05 * g * s(x * 26 - i * 1.6), 0.04 * g * s(x * 26 - i * 1.6))
    elif name in ("cast_big", "summon", "taunt"):             # se yergue y bambolea
        k = U.campana(t, 0.28, 0.76)
        erguir(k)
        boca = 0.1 + (0.9 + 0.25 * s(t * 50)) * k
        for i, n in enumerate(("f1", "f2", "f3", "head")):
            ser[n] = 0.28 * s(ph * 2 - i * 0.9) * k
        ser.update(b3=0.3 * s(ph * 2) * k, b4=0.5 * s(ph * 2 - 1) * k)
        P.r("b4", 0.7 * k)
    elif name == "hit":
        k = U.pulso(t)
        erguir(0.35 * k)
        ser.update(f2=0.25 * k, f3=0.30 * k, head=0.30 * k, b2=-0.15 * k)
        avanza = 0.12 * k
        boca = 0.1 + 0.7 * k
    elif name == "stagger":
        k = float(kf(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        for i, n in enumerate(ser):
            ser[n] = 0.35 * k * s(t * 11 - i)
        alza.update(f2=-0.20 * k, f3=-0.25 * k, head=-0.2 * k)
        boca = 0.1 + 0.5 * k
    elif name == "block":                                     # se enrosca y esconde la boca
        k = min(1.0, t * 2.3)
        alza.update(f1=0.15 * k, f2=-0.15 * k, f3=-0.55 * k, head=-0.75 * k)
        ser.update(f1=0.25 * k, f2=0.35 * k, b1=-0.35 * k, b2=-0.55 * k, b3=-0.65 * k, b4=-0.7 * k)
        boca = -0.20 * k
    elif name == "dodge":
        k = U.pulso(t, 0.45)
        P.m("root", 0.42 * k, 0.12 * k, 0.08 * k)
        ser.update(f2=-0.3 * k, head=-0.3 * k, b2=0.35 * k, b4=0.4 * k)
    elif name == "death":                                     # se revuelca, gira panza arriba y queda floja
        k = float(kf(x, (0, 0), (0.35, 0.1), (1.1, 1), (1.7, 1)))
        j = float(kf(x, (0, 0), (0.3, 1), (0.75, 0), (1.7, 0)))
        erguir(0.9 * j)
        alza["f2"] -= 0.30 * k
        alza["f3"] -= 0.45 * k
        alza["head"] -= 0.35 * k
        for i, n in enumerate(ser):
            ser[n] = 0.30 * s(x * 15 - i) * j + (0.22 if n[0] == "f" or n == "head" else -0.3) * k
        P.r("hips", 0, 0, 2.0 * k)
        boca = 0.1 + 0.9 * j + 0.4 * k
    elif name == "spawn":                                     # brota del barro de cabeza
        k = float(kf(x, (0, 0), (1.05, 1.0), (1.7, 1)))
        g = float(kf(x, (0, 0), (0.8, 0), (1.25, 1), (1.7, 0)))
        base = pose("idle", 0.0, 0.0)
        P.rot, P.off = base.rot, base.off
        P.m("root", 0, 0, -1.6 * (1 - k))
        erguir(1.1 * (1 - k) + 0.5 * g)
        boca = 0.1 + 0.9 * g
        ser.update(f2=0.25 * s(x * 14) * (1 - k), head=0.3 * s(x * 14 - 2) * (1 - k))

    P.m("hips", 0, avanza, baja)
    for n, a in alza.items():
        P.r(n, -a, ser[n])
    for n in ("b1", "b2", "b3", "b4"):
        P.r(n, 0, ser[n])
    for n, a in LABIOS.items():
        fuera = LADO * math.cos(a) + ARR * math.sin(a)
        eje = np.cross(EJE, fuera)                            # gira la punta hacia afuera
        K = np.array(((0, -eje[2], eje[1]), (eje[2], 0, -eje[0]), (-eje[1], eje[0], 0)))
        P.rot[f"labio_{n}"] = np.eye(3) + math.sin(boca * 0.8) * K + (1 - math.cos(boca * 0.8)) * (K @ K)
    return P
