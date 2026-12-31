"""Polilla mortaja: polilla gigante que vuela con cuatro alas de sudario rasgado, ojos encendidos y antenas de pluma.
attack_a = embestida con las patas; attack_b = gira sobre sí y suelta polvo (especial "espiral")."""
import math

import numpy as np

import pantano_util as U
import sdf
from anims import kf
from pantano_util import E, TAU, v

BONES = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.05, 1.50), (0, 0.02, 1.60)),
    "chest": ("hips", (0, 0.02, 1.60), (0, -0.18, 1.72)),
    "head": ("chest", (0, -0.20, 1.73), (0, -0.38, 1.76)),
    "abd1": ("hips", (0, 0.10, 1.52), (0, 0.38, 1.30)),
    "abd2": ("abd1", (0, 0.38, 1.30), (0, 0.54, 0.98)),
}
for S, x in (("l", 1), ("r", -1)):
    BONES[f"ala1_{S}"] = ("chest", (x * 0.13, -0.08, 1.74), (x * 0.80, -0.14, 1.98))
    BONES[f"ala2_{S}"] = (f"ala1_{S}", (x * 0.80, -0.14, 1.98), (x * 1.66, 0.02, 2.14))
    BONES[f"alb1_{S}"] = ("chest", (x * 0.13, 0.04, 1.66), (x * 0.62, 0.26, 1.56))
    BONES[f"alb2_{S}"] = (f"alb1_{S}", (x * 0.62, 0.26, 1.56), (x * 1.10, 0.52, 1.36))
    BONES[f"antena_{S}"] = ("head", (x * 0.06, -0.32, 1.86), (x * 0.36, -0.62, 2.20))
    for i in range(3):
        y = -0.14 + 0.11 * i
        BONES[f"pata{i}{S}"] = ("chest", (x * 0.11, y, 1.55), (x * 0.33, y - 0.10 + 0.08 * i, 1.30))
        BONES[f"garra{i}{S}"] = (f"pata{i}{S}", (x * 0.33, y - 0.10 + 0.08 * i, 1.30), (x * 0.28, y - 0.24 + 0.17 * i, 0.94))


def curva(pts, u):
    a, b, c = pts
    return a * (1 - u) ** 2 + (b * 2 - (a + c) / 2) * 2 * u * (1 - u) + c * u ** 2


def build(cid="polilla_mortaja"):
    c = U.nueva(cid, emis=4.8)
    c.veil = 0.90
    c.bones = BONES
    c.hands = ("garra0r", "garra0l")
    c.mouth, c.centre = (0, -0.40, 1.70), (0, 0, 1.60)
    ojos_ala = [((x * 1.05, 0.08, 1.95), (0.20, 0.17, 0.28), "241c22") for x in (-1, 1)]
    ojos_ala += [((x * 1.05, 0.08, 1.95), (0.08, 0.07, 0.20), "c8862a") for x in (-1, 1)]
    ojos_ala += [((x * 0.74, 0.42, 1.48), (0.14, 0.13, 0.22), "2c2028") for x in (-1, 1)]
    c.mats.update(
        pelusa=dict(c="b7ac98", c2="6c6252", c2s=14.0, kind="fur", rough=0.95, bump=3.0, hi=0.9),
        quitina=dict(c="2a2028", c2="4c3830", c2s=9.0, kind="hide", rough=0.25, hi=1.0),
        mortaja=dict(c="c9c0a8", c2="766a58", c2s=4.0, kind="cloth", rough=0.9, patch=ojos_ala, cav=0.4),
        orla=dict(c="5c4a48", c2="2a2026", c2s=10.0, kind="cloth", rough=0.9),
        lumbre=dict(c="ffe4b0", glow=("ff8a1c", 1.3)))
    rng = np.random.default_rng(61)

    th = U.soft(c, "torax", 1500, "pelusa", voxel=0.0075, k=0.04, noise=((0.011, 34, 2),))
    th.ell((0, -0.04, 1.64), (0.17, 0.20, 0.17), bone="chest")
    th.ell((0, -0.16, 1.70), (0.15, 0.09, 0.14), bone="chest")
    th.ell((0, 0.08, 1.56), (0.12, 0.12, 0.11), bone="hips")
    ab = U.soft(c, "abdomen", 1600, "quitina", bone="abd1", voxel=0.0075, k=0.02, blend=0.05)
    path = [v(0, 0.10, 1.53), v(0, 0.24, 1.43), v(0, 0.38, 1.30), v(0, 0.47, 1.14), v(0, 0.54, 0.98)]
    for i, r in enumerate((0.135, 0.150, 0.130, 0.095)):
        bone = "abd1" if i < 2 else "abd2"
        a, b = path[i], path[i + 1]
        ab.ell((a + b) / 2, (r, r, r * 0.95), bone=bone)
        ab.ell(a + (b - a) * 0.1, (r * 1.04, r * 1.04, r * 0.30), (-48, 0, 0), bone=bone, mat="pelusa", k=0.01)
    ab.cap(path[-1], path[-1] + (0, 0.03, -0.12), 0.05, 0.006, bone="abd2")
    for i in range(3):
        U.part(c, f"farol{i}", "abd1" if i < 2 else "abd2", 70, "lumbre", 0.0055, 0.004, ()).ell(path[i] + (path[i + 1] - path[i]) * 0.6 + (0, -0.11, -0.07), (0.045, 0.035, 0.028))

    hd = U.part(c, "cabeza", "head", 700, "pelusa", 0.0065, 0.022, ((0.007, 40, 3),))
    hd.ell((0, -0.27, 1.75), (0.115, 0.100, 0.105))
    for x in (-1, 1):
        U.part(c, f"ojo{x}", "head", 260, "lumbre", 0.0055, 0.004, ((0.004, 55, 1),)).ell((x * 0.090, -0.335, 1.765), (0.062, 0.050, 0.068))
    pr = U.part(c, "trompa", "head", 300, "quitina", 0.0050, 0.008)
    pr.limb([(0, -0.35, 1.70), (0, -0.42, 1.60), (0, -0.40, 1.50), (0, -0.34, 1.49), (0, -0.34, 1.54)], [0.028, 0.018, 0.013, 0.010, 0.007])
    for S, x in (("l", 1), ("r", -1)):
        a, b = v(*BONES[f"antena_{S}"][1]), v(*BONES[f"antena_{S}"][2])
        mid = (a + b) / 2 + (0, 0, 0.08)
        plumas = [sdf.tube(f"antena{S}", [a, mid, b], [0.018, 0.012, 0.004], f"antena_{S}", "quitina", seg=4)]
        for i in range(1, 9):
            u = i / 9
            q = a + (mid - a) * (u * 2) if u < 0.5 else mid + (b - mid) * (u * 2 - 1)
            largo = 0.13 * math.sin(math.pi * u) + 0.04
            for k in (-1, 1):
                plumas.append(sdf.shard(f"barba{S}{i}{k}", q, q + (k * x * largo * 0.8, k * largo * 0.35, -k * largo * 0.2 + 0.03), 0.009, f"antena_{S}", "orla", seg=3, seed=i))
        c.sheet(plumas)
        for i in range(3):
            p0, p1, p2 = v(*BONES[f"pata{i}{S}"][1]), v(*BONES[f"pata{i}{S}"][2]), v(*BONES[f"garra{i}{S}"][2])
            u = U.part(c, f"muslo{i}{S}", f"pata{i}{S}", 150, "pelusa", 0.0065, 0.012)
            u.limb([p0, p1], [0.040, 0.024])
            d = U.part(c, f"canilla{i}{S}", f"garra{i}{S}", 150, "quitina", 0.0055, 0.008)
            d.limb([p1, (p1 + p2) / 2 + (x * 0.03, 0, 0), p2], [0.022, 0.016, 0.011])
            c.sheet([sdf.shard(f"una{i}{S}{k}", p2 + (0, 0, 0.02), p2 + (k * 0.05, -0.04, -0.07), 0.012, f"garra{i}{S}", "quitina", seg=3, seed=k + 2) for k in (-1, 1)])

        # ---- alas
        def ala(tag, lead, trail, b1, b2, nu, seed, ragged):
            L, T = [v(x * p[0], p[1], p[2]) for p in lead], [v(x * p[0], p[1], p[2]) for p in trail]

            def fn(u, k):
                p = curva(L, u) * (1 - k) + curva(T, u) * k
                return tuple(p + (0, 0, 0.05 * math.sin(math.pi * k) + 0.012 * math.sin(u * 23) * k))

            def W(p, u, k):
                h = float(np.clip((u - 0.36) / 0.24, 0, 1))
                return {b2: h, b1: 1 - h} if 0 < h < 1 else {(b2 if h else b1): 1.0}
            c.sheet(sdf.cloth(f"{tag}{S}", fn, nu, 7, W, "mortaja", ragged=ragged, seed=seed, veil=True, holes=0.07))
            bone = lambda u: b1 if u < 0.5 else b2
            c.sheet(sdf.tube(f"costa{tag}{S}", [fn(i / 10, 0.0) for i in range(11)], list(np.linspace(0.028, 0.006, 11)), [bone(i / 10) for i in range(11)], "orla", seg=5))
            for j, end in enumerate((0.25, 0.48, 0.70, 0.90)):
                c.sheet(sdf.tube(f"nervio{tag}{S}{j}", [fn(end * i / 6, min(0.82, 0.82 * (i / 6) ** 0.8)) for i in range(7)],
                                 list(np.linspace(0.013, 0.003, 7)), [bone(end * i / 6) for i in range(7)], "orla", seg=3))
            for i in range(4):
                u = 0.22 + 0.21 * i
                c.sheet(U.cuelga(f"jiron{tag}{S}{i}", fn(u, 0.72), float(rng.uniform(0.16, 0.40)), bone(u), "mortaja", 0.030, 0.04, i + seed, n=4))
        ala("sup", [(0.13, -0.11, 1.75), (0.82, -0.20, 2.08), (1.74, 0.02, 2.18)], [(0.12, 0.05, 1.68), (0.72, 0.44, 1.72), (1.50, 0.34, 1.80)],
            f"ala1_{S}", f"ala2_{S}", 18, 7 + x, 0.34)
        ala("inf", [(0.12, 0.03, 1.66), (0.64, 0.20, 1.66), (1.20, 0.50, 1.45)], [(0.10, 0.12, 1.56), (0.34, 0.60, 1.15), (0.90, 0.76, 0.98)],
            f"alb1_{S}", f"alb2_{S}", 13, 11 + x, 0.44)

    el = []
    for i in range(5):
        a = (i - 2) * 0.45
        base = v(0.11 * math.sin(a), -0.02, 1.66 + 0.14 * math.cos(a))
        el.append(U.diente(f"elite:aguja{i}", base, base + (0.34 * math.sin(a), 0.14, 0.34 * math.cos(a)), 0.030, "chest", i))
    for x in (-1, 1):
        el.append(U.diente(f"elite:garfioala{x}", (x * 0.80, -0.16, 2.02), (x * 0.92, -0.38, 2.30), 0.045, "ala1_l" if x > 0 else "ala1_r", x + 2, "quitina"))
    c.sheet(el)
    U.ajustar(c, 11000)
    c.clips = lambda rig: U.clips(rig, pose, c.ground)
    return c


def pose(name, t, x):
    P = U.Pose()
    s = math.sin
    ph = TAU * t
    sube, avanza, cuerpo, rol, yaw = 0.0, 0.0, 0.0, 0.0, 0.0
    bat, media, punta = 0.0, 0.0, 0.0      # alas: + = arriba (hombro), retraso de atrás, punta
    barre = 0.0                            # + = alas hacia atrás
    patas, abd, cab, ant = 0.0, 0.0, 0.0, 0.0   # patas: + = hacia adelante

    def aleteo(ciclos, amp):
        w = TAU * t * ciclos
        return amp * s(w), amp * s(w - 0.9), amp * 0.6 * s(w - 1.4)

    if name == "idle":
        bat, media, punta = aleteo(3, 0.45)
        sube = 0.07 * s(ph * 3 - 1.8) + 0.03 * s(ph)
        abd = 0.10 * s(ph * 3 - 2.4)
        ant = 0.12 * s(ph)
        patas = 0.08 * s(ph - 1)
    elif name in ("walk", "run"):
        fast = name == "run"
        bat, media, punta = aleteo(3 if fast else 2, 0.70 if fast else 0.55)
        cuerpo = 0.42 if fast else 0.20
        barre = 0.30 if fast else 0.12
        sube = 0.08 * s(ph * (3 if fast else 2) - 1.8)
        patas = -0.55 if fast else -0.30
        abd = -0.25 if fast else -0.10
        ant = -0.25 if fast else -0.08
    elif name in ("attack_a", "attack_c"):              # se echa atrás y cae con las garras
        a, g = U.golpe(x)
        bat, media, punta = 0.95 * a - 0.55 * g, 0.7 * a - 0.45 * g, 0.4 * a - 0.5 * g
        cuerpo = -0.45 * a + 0.55 * g
        avanza = 0.20 * a - 0.55 * g
        sube = 0.20 * a - 0.42 * g
        patas = -0.4 * a + 1.25 * g
        abd = 0.2 * a + 0.5 * g
    elif name in ("attack_b", "cast"):                  # "espiral": dos vueltas subiendo en tirabuzón
        a, g = U.golpe(x)
        yaw = float(kf(x, (0, 0), (0.55, -0.6), (0.82, -0.8), (1.25, 2 * TAU), (1.45, 2 * TAU)))
        k = float(kf(x, (0, 0), (0.8, 0), (1.0, 1), (1.22, 1), (1.45, 0)))
        bat = 0.8 * a + 0.25 * k + 0.25 * s(x * 40) * k
        media = 0.6 * a - 0.15 * k
        punta = 0.3 * a + 0.35 * k
        barre = -0.2 * a + 0.35 * k
        sube = -0.22 * a + 0.34 * k
        abd = 0.3 * a - 0.4 * k
        patas = 0.5 * a - 0.6 * k
        rol = 0.16 * s(x * 20) * k
    elif name in ("cast_big", "summon", "taunt"):       # abre las alas para mostrar los ojos
        k = U.campana(t, 0.25, 0.78)
        bat, media, punta = 0.55 * k + 0.12 * s(t * 70) * k, 0.25 * k, 0.45 * k
        barre = -0.25 * k
        cuerpo = -0.55 * k
        sube = 0.22 * k
        patas = 0.7 * k
        abd = 0.35 * k
        ant = 0.45 * k
    elif name == "hit":
        k = U.pulso(t)
        bat, media, punta = 0.8 * k, 0.5 * k, 0.3 * k
        cuerpo, avanza, rol = -0.40 * k, 0.20 * k, 0.25 * k
        ant = -0.5 * k
    elif name == "stagger":
        k = float(kf(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        sube = -0.45 * k
        rol = 0.45 * k * s(t * 8)
        bat = 0.5 * k * s(t * 19)
        media, punta = 0.5 * k * s(t * 17 + 2), 0.3 * k * s(t * 15)
        cab = 0.4 * k
    elif name == "block":                               # se envuelve en las alas
        k = min(1.0, t * 2.3)
        barre = -1.45 * k
        bat, media = 0.15 * k, 0.1 * k
        cab, patas, abd = 0.4 * k, 0.6 * k, 0.5 * k
    elif name == "dodge":
        k = U.pulso(t, 0.45)
        P.m("root", 0.55 * k, 0.12 * k, 0.20 * k)
        rol = -0.55 * k
        bat, media, punta = 0.7 * k, 0.5 * k, 0.3 * k
    elif name == "death":                               # cae girando y las alas se desploman
        k = float(kf(x, (0, 0), (0.35, 0.2), (1.1, 1), (1.7, 1)))
        j = float(kf(x, (0, 0), (0.25, 1), (0.7, 0), (1.7, 0)))
        P.apoya = k
        bat, media, punta = 0.9 * j - 0.22 * k, 0.7 * j - 0.10 * k, 0.5 * j - 0.15 * k
        yaw = 2.2 * k
        cuerpo = -0.3 * j + 0.12 * k
        rol = 0.20 * k
        sube = 0.15 * j - 0.9 * k
        patas = 0.8 * k
        abd = 0.55 * k
        cab = 0.3 * k
    elif name == "spawn":                               # sube del barro envuelta y despliega
        k = float(kf(x, (0, 0), (1.05, 1.0), (1.7, 1)))
        g = float(kf(x, (0, 0), (0.85, 0), (1.3, 1), (1.7, 0)))
        base = pose("idle", 0.0, 0.0)
        P.rot, P.off = base.rot, base.off
        sube = -2.4 * (1 - k)
        barre = -1.4 * (1 - min(1.0, k))
        bat, media, punta = 0.8 * g, 0.6 * g, 0.4 * g
        yaw = 1.5 * (1 - min(1.0, k))

    P.m("hips", 0, avanza, sube)
    P.r("hips", cuerpo * 0.6, yaw, rol)
    P.r("chest", cuerpo * 0.4)
    P.r("head", cab - cuerpo * 0.5)
    P.r("abd1", -abd * 0.6)
    P.r("abd2", -abd * 0.8)
    for S, sx in (("l", 1), ("r", -1)):
        P.r(f"ala1_{S}", 0, sx * barre * 0.8, -sx * bat)
        P.r(f"ala2_{S}", 0, sx * barre * 0.4, -sx * punta)
        P.r(f"alb1_{S}", 0, sx * barre * 0.7, -sx * media * 0.85)
        P.r(f"alb2_{S}", 0, sx * barre * 0.3, -sx * punta * 0.7)
        P.r(f"antena_{S}", -ant, 0, -sx * ant * 0.3)
        for i in range(3):
            P.r(f"pata{i}{S}", -patas * (1.0 - 0.2 * i))
            P.r(f"garra{i}{S}", -patas * 0.5 + 0.08 * s(ph * 2 + i + sx))
    return P
