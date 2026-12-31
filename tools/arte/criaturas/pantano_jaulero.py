"""Jaulero: carcelero alto y encorvado, con una jaula a la espalda donde se retuerce un ánima y un garfio con cadena en
la derecha. attack_a = garfazo de arriba abajo; attack_b = lanza el garfio y tira (especial "tiron")."""
import math

import numpy as np

import pantano_util as U
import sdf
from anims import kf
from pantano_util import E, TAU, v

BONES = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.12, 1.10), (0, 0.11, 1.28)),
    "chest": ("hips", (0, 0.11, 1.28), (0, -0.12, 1.74)),
    "head": ("chest", (0, -0.28, 1.76), (0, -0.40, 1.96)),
    "jaula": ("chest", (0, 0.20, 1.72), (0, 0.42, 1.86)),
    "anima": ("jaula", (0, 0.44, 1.78), (0, 0.44, 2.02)),
}
for S, x in (("l", 1), ("r", -1)):
    BONES[f"muslo_{S}"] = ("hips", (x * 0.15, 0.11, 1.08), (x * 0.21, -0.08, 0.60))
    BONES[f"pierna_{S}"] = (f"muslo_{S}", (x * 0.21, -0.08, 0.60), (x * 0.21, 0.11, 0.13))
    BONES[f"pie_{S}"] = (f"pierna_{S}", (x * 0.21, 0.11, 0.13), (x * 0.23, -0.15, 0.04))
    BONES[f"brazo_{S}"] = ("chest", (x * 0.28, -0.08, 1.68), (x * 0.47, -0.04, 1.28))
    BONES[f"ante_{S}"] = (f"brazo_{S}", (x * 0.47, -0.04, 1.28), (x * 0.50, -0.26, 0.94))
    BONES[f"mano_{S}"] = (f"ante_{S}", (x * 0.50, -0.26, 0.94), (x * 0.50, -0.32, 0.80))
CAD = v(-0.50, -0.31, 0.84)
BONES["cadena1"] = ("mano_r", tuple(CAD), tuple(CAD + (0, -0.01, -0.27)))
BONES["cadena2"] = ("cadena1", tuple(CAD + (0, -0.01, -0.27)), tuple(CAD + (0, -0.02, -0.52)))
BONES["garfio"] = ("cadena2", tuple(CAD + (0, -0.02, -0.52)), tuple(CAD + (0, -0.02, -0.74)))
JAULA = v(0, 0.46, 1.86)


def build(cid="jaulero"):
    c = U.nueva(cid, emis=4.5)
    c.bones = BONES
    c.hands = ("mano_r", "mano_l")
    c.mouth, c.centre = tuple(JAULA), (0, 0, 1.35)
    c.mats.update(
        pellejo=dict(c="7d8468", c2="4a4f3a", c2s=9.0, kind="hide", rough=0.55, bump=1.6, hi=0.8),
        cuero=dict(c="4a2e1c", c2="24150c", c2s=11.0, kind="hide", rough=0.6, bump=2.0),
        sayo=dict(c="3b382c", c2="55482c", c2s=7.0, kind="cloth", rough=0.9, moss=0.3, moss_c="3f4c20"),
        hierro=dict(c="54504a", kind="metal", rough=0.45, metal=0.85, rust="7a3a18", rusty=0.75),
        alma=dict(c="d8fff0", glow=("6affc8", 1.1)))
    rng = np.random.default_rng(21)

    t = U.soft(c, "tronco", 1900, "pellejo", voxel=0.008, k=0.04, blend=0.05)
    t.ell((0, 0.11, 1.20), (0.17, 0.13, 0.15), bone="hips")
    t.cap((0, 0.10, 1.26), (0, 0.04, 1.52), 0.13, 0.18, bone="chest")
    t.ell((0, 0.04, 1.66), (0.29, 0.22, 0.22), (28, 0, 0), bone="chest")            # joroba
    t.cap((-0.27, -0.07, 1.68), (0.27, -0.07, 1.68), 0.095, bone="chest")
    t.cap((0, -0.10, 1.72), (0, -0.30, 1.80), 0.085, 0.070, bone="chest")
    for i, z in enumerate((1.34, 1.46, 1.58, 1.72, 1.82)):
        t.ell((0, 0.22 + 0.04 * min(i, 2) - 0.07 * max(0, i - 3), z), (0.035, 0.04, 0.04), bone="chest", k=0.02)
    for S, x in (("l", 1), ("r", -1)):
        a = U.soft(c, f"brazo{S}", 800, "pellejo", bone=f"brazo_{S}", voxel=0.007, k=0.028, blend=0.045)
        a.limb([(x * 0.26, -0.07, 1.68), (x * 0.40, -0.05, 1.45), (x * 0.47, -0.04, 1.28), (x * 0.49, -0.17, 1.08), (x * 0.50, -0.26, 0.94)],
               [0.095, 0.062, 0.050, 0.068, 0.038], [f"brazo_{S}"] * 2 + [f"ante_{S}"] * 2)
        h = U.part(c, f"mano{S}", f"mano_{S}", 320, "pellejo", 0.0055, 0.012)
        h.ell((x * 0.50, -0.285, 0.875), (0.052, 0.046, 0.072))
        for j in (-1, 0, 1):
            h.limb([(x * 0.50 + j * 0.032, -0.30, 0.85), (x * 0.50 + j * 0.043, -0.355, 0.79), (x * 0.50 + j * 0.040, -0.34, 0.73)], [0.020, 0.017, 0.008])
        lg = U.soft(c, f"pata{S}", 700, "cuero", bone=f"muslo_{S}", voxel=0.0075, k=0.03)
        lg.limb([(x * 0.14, 0.11, 1.10), (x * 0.21, -0.08, 0.60), (x * 0.21, 0.11, 0.14)], [0.115, 0.068, 0.050], [f"muslo_{S}", f"pierna_{S}"])
        ft = U.part(c, f"bota{S}", f"pie_{S}", 320, "hierro", 0.0065, 0.02)
        ft.cap((x * 0.21, 0.11, 0.17), (x * 0.215, 0.09, 0.07), 0.068, 0.075)
        ft.cap((x * 0.215, 0.10, 0.065), (x * 0.23, -0.14, 0.050), 0.075, 0.050)
        U.part(c, f"muñequera{S}", f"ante_{S}", 140, "hierro", 0.0055, 0.006).torus((x * 0.496, -0.232, 0.985), 0.047, 0.017, (32, 0, 0))

    hd = U.part(c, "cabeza", "head", 700, "pellejo", 0.0055, 0.02)
    hd.ell((0, -0.34, 1.85), (0.105, 0.115, 0.125), (25, 0, 0))
    hd.cap((0, -0.30, 1.78), (0, -0.42, 1.74), 0.065, 0.045)
    mk = U.part(c, "mascara", "head", 700, "hierro", 0.0055, 0.008)
    mk.box((0, -0.445, 1.83), (0.090, 0.028, 0.105), (20, 0, 0), round_=0.02, taper=0.35)
    mk.box((0, -0.480, 1.862), (0.066, 0.030, 0.012), (20, 0, 0), round_=0.005, sub=True, k=0.003, mat="oscuro")
    for j in (-1, 0, 1):
        mk.box((j * 0.030, -0.470, 1.775), (0.007, 0.030, 0.035), (20, 0, 0), round_=0.003, sub=True, k=0.002, mat="oscuro")
    mk.torus((0, -0.33, 1.87), 0.118, 0.014, (25, 0, 0))
    for x in (-1, 1):
        mk.ell((x * 0.075, -0.466, 1.915), (0.012, 0.012, 0.012))
        U.part(c, f"ojo{x}", "head", 40, "alma", 0.0045, 0.001, ()).ell((x * 0.028, -0.452, 1.860), (0.014, 0.008, 0.008))

    # ---- jaula a la espalda
    bars = []
    ring = lambda z, r: [JAULA + (r * math.cos(a), r * math.sin(a), z) for a in np.linspace(0, TAU, 13)[:-1]]
    for i, (z, r) in enumerate(((-0.36, 0.25), (-0.05, 0.27), (0.27, 0.25))):
        bars.append(sdf.tube(f"aro{i}", ring(z, r), 0.020, "jaula", "hierro", seg=5, closed=True))
    for i in range(9):
        a = TAU * i / 9
        d = v(math.cos(a), math.sin(a), 0)
        bars.append(sdf.tube(f"barrote{i}", [JAULA + d * r + (0, 0, z) for z, r in ((-0.38, 0.24), (-0.05, 0.27), (0.27, 0.25), (0.42, 0.14), (0.49, 0.015))],
                             0.012, "jaula", "hierro", seg=4))
    bars += sdf.chain("colgador", JAULA + (0, 0, 0.50), JAULA + (0, 0, 0.62), "jaula", "hierro", link=0.07, thick=0.012)
    for x in (-1, 1):
        bars.append(sdf.tube(f"correa{x}", [(x * 0.16, 0.24, 2.0), (x * 0.24, -0.02, 1.87), (x * 0.20, -0.20, 1.62), (x * 0.14, -0.08, 1.38), (x * 0.14, 0.26, 1.50)],
                             0.022, "chest", "cuero", seg=4))
    c.sheet(bars)
    U.part(c, "base", "jaula", 300, "hierro", 0.008, 0.01).ell(JAULA + (0, 0, -0.385), (0.26, 0.26, 0.035))
    al = U.soft(c, "anima", 500, "alma", bone="anima", voxel=0.0065, k=0.035, noise=((0.012, 16, 4),))
    al.ell(JAULA + (0, 0, 0.06), (0.095, 0.095, 0.11))
    al.limb([JAULA + (0, 0, 0.0), JAULA + (0.04, 0.02, -0.13), JAULA + (-0.03, -0.01, -0.29)], [0.075, 0.045, 0.008])
    for x in (-1, 1):
        al.ell(JAULA + (x * 0.035, -0.088, 0.08), (0.022, 0.025, 0.030), sub=True, k=0.005, mat="oscuro")
        al.limb([JAULA + (x * 0.06, 0, 0), JAULA + (x * 0.17, -0.10, 0.03), JAULA + (x * 0.20, -0.17, 0.14)], [0.028, 0.018, 0.010])
    al.ell(JAULA + (0, -0.092, 0.025), (0.020, 0.025, 0.032), sub=True, k=0.005, mat="oscuro")

    # ---- cinturón, llaves y faldón
    U.part(c, "cinto", "hips", 400, "cuero", 0.0075, 0.01).torus((0, 0.11, 1.17), 0.175, 0.030)

    def W(p, u, k):
        side = "l" if p[0] > 0 else "r"
        h = float(np.clip((1.05 - p[2]) / 0.45, 0, 0.75)) * float(np.clip(abs(p[0]) / 0.12, 0, 1))
        return {f"muslo_{side}": h, "hips": 1 - h} if h > 0 else {"hips": 1.0}

    def falda(u, k):
        a = 0.45 + u * (TAU - 0.9)
        r = 0.20 + 0.13 * k
        return (math.sin(a) * r, 0.10 - math.cos(a) * r * 0.85 + 0.02 * k, 1.17 - 0.68 * k)
    c.sheet(sdf.cloth("faldon", falda, 24, 6, W, "sayo", ragged=0.35, seed=4, holes=0.06))
    keys = sdf.chain("llavero", v(0.19, 0.02, 1.16), v(0.24, -0.02, 0.96), "hips", "hierro", link=0.055, thick=0.008)
    for i in range(3):
        a = v(0.24, -0.02, 0.96)
        b = a + (0.05 * (i - 1), -0.03, -0.15)
        keys.append(sdf.tube(f"llave{i}", [a, b, b + (0.035, 0, 0), b + (0.035, 0, 0.03)], 0.009, "hips", "hueso", seg=4))
    c.sheet(keys)

    # ---- cadena y garfio
    links = []
    for i, b in enumerate(("cadena1", "cadena2")):
        links += sdf.chain(f"cad{i}", v(*BONES[b][1]), v(*BONES[b][2]), b, "hierro", link=0.085, thick=0.014)
    c.sheet(links)
    g = v(*BONES["garfio"][1])
    gk = U.part(c, "garfio", "garfio", 650, "hierro", 0.0055, 0.008)
    pts = [g + p for p in (v(0, 0, 0.01), v(0, 0, -0.15), v(0, -0.02, -0.25), v(0, -0.09, -0.29), v(0, -0.17, -0.25), v(0, -0.20, -0.14), v(0, -0.17, -0.04))]
    gk.limb(pts, [0.024, 0.032, 0.036, 0.034, 0.028, 0.019, 0.007])
    gk.cap(g + (0, -0.19, -0.13), g + (0, -0.13, -0.15), 0.014, 0.004)
    gk.torus(g + (0, 0, 0.02), 0.032, 0.011, (0, 90, 0))

    # ---- élite: púas en la jaula y los hombros
    el = []
    for i in range(7):
        a = TAU * (i + 0.5) / 9 - 0.9
        d = v(math.cos(a), math.sin(a), 0)
        el.append(U.diente(f"elite:pua{i}", JAULA + d * 0.24 + (0, 0, 0.27), JAULA + d * 0.44 + (0, 0, 0.52), 0.035, "jaula", i, "hierro"))
    for x in (-1, 1):
        for i in range(2):
            a = v(x * (0.24 - 0.06 * i), -0.02 + 0.08 * i, 1.76)
            el.append(U.diente(f"elite:hombro{x}{i}", a, a + (x * 0.22, 0.05, 0.26), 0.038, "chest", i))
    c.sheet(el)
    U.ajustar(c, 10400)
    c.clips = lambda rig: U.clips(rig, lambda n, t, x: colgar(rig, *pose(n, t, x)), c.ground)
    return c


def colgar(rig, P, cadena):
    """La cadena cuelga en ejes de mundo, sin importar cómo quede el brazo; cadena = (cabeceo, rolido) por tramo."""
    for bone, (p, r) in zip(("cadena1", "cadena2", "garfio"), cadena):
        D, _ = U.solve(rig, P)
        P.rot[bone] = D[rig.parent[rig.ix[bone]]].T @ E(p, 0, r)
    return P


def pose(name, t, x):
    """-> (Pose, cadena)."""
    P = U.Pose()
    s = math.sin
    ph = TAU * t
    pies = {"l": v(0, 0, 0), "r": v(0, 0, 0)}
    lean, sube, lado, cab, giro = 0.0, 0.0, 0.0, 0.0, 0.0
    br = {"l": [0.0, 0.0, 0.0], "r": [0.0, 0.0, 0.0]}    # hombro (cabeceo), codo, abertura
    cad = [[0.0, 0.0], [0.0, 0.0], [0.0, 0.0]]
    jaula, alma = 0.0, (0.06 * s(ph * 2), 0.0, 0.05 * s(ph * 3))

    def cadena(p, r=0.0, flex=0.0):
        for i in range(3):
            cad[i] = [p + flex * i, r]

    if name == "idle":
        b = s(ph)
        lean, cab = 0.03 * b, 0.10 * s(ph - 1)
        giro = 0.05 * s(ph + 1)
        br["r"] = [0.04 * b, 0, 0]
        br["l"] = [-0.04 * b, -0.10 - 0.08 * b, 0]
        cadena(0.07 * s(ph - 0.8), 0.05 * s(ph * 2), 0.04 * s(ph - 1.6))
        jaula = 0.03 * s(ph - 0.5)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp, lift, duty = (0.40, 0.20, 0.45) if fast else (0.24, 0.12, 0.62)
        for S, off in (("l", 0.0), ("r", 0.5)):
            dy, dz = U.bp.step(t + off, duty, amp, lift)
            pies[S] = v(0, dy, dz)
        lean = 0.34 if fast else 0.12
        sube = -0.06 + 0.04 * abs(s(ph))
        lado = 0.07 * s(ph)
        cab = -lean * 0.7
        sw = 0.55 if fast else 0.30
        br["l"] = [sw * s(ph), -0.3 - (0.5 if fast else 0.15), 0]
        br["r"] = [-sw * 0.5 * s(ph), -0.2, 0.08]
        cadena(0.55 if fast else 0.30, 0.10 * s(ph), 0.12 * s(ph * 2))
        jaula = 0.08 * s(ph * 2 - 1)
    elif name in ("attack_a", "attack_c"):              # garfazo: por encima de la cabeza y abajo
        a, g = U.golpe(x)
        br["r"] = [-2.5 * a - 0.75 * g, -0.6 * a + 0.25 * g, 0.20 * a]
        br["l"] = [0.5 * a - 0.3 * g, -0.4 * a, 0.3 * a]
        lean = -0.22 * a + 0.38 * g
        giro = -0.35 * a + 0.30 * g
        sube = 0.03 * a - 0.12 * g
        pies["l"] = v(0, -0.22 * min(1, a + g), 0)
        cadena(1.9 * a - 1.0 * g, 0, 0.35 * a - 0.20 * g)
    elif name in ("attack_b", "cast"):                  # "tiron": revolea, lanza y recoge de un sacudón
        a, g = U.golpe(x)
        tira = float(kf(x, (0, 0), (1.05, 0), (1.22, 1), (1.45, 0)))
        br["r"] = [-1.0 * a - 1.55 * g + 1.9 * tira, -0.9 * a - 1.2 * tira, 0.75 * a]
        br["l"] = [-0.9 * g + 0.6 * tira, -0.5 * g, 0.2]
        giro = -0.55 * a + 0.40 * g - 0.35 * tira
        lean = -0.12 * a + 0.30 * g - 0.50 * tira
        sube = -0.08 * g - 0.06 * tira
        pies["l"] = v(0, -0.28 * min(1, a + g), 0)
        pies["r"] = v(0, 0.14 * min(1, a + g), 0)
        cadena(1.3 * a - 1.55 * g + 1.0 * tira, 0.9 * a * s(x * 17), 0.1 * a)
        cab = -0.2 * g
    elif name in ("cast_big", "summon", "taunt"):       # sacude la jaula: el ánima grita
        k = U.campana(t, 0.25, 0.78)
        lean = 0.26 * k
        giro = 0.20 * s(ph * 4) * k
        br["r"] = [-1.5 * k, -0.6 * k, 0.5 * k]
        br["l"] = [-1.1 * k, -0.9 * k, 0.6 * k]
        cab = -0.55 * k
        jaula = 0.20 * s(ph * 5) * k
        alma = (0.5 * s(ph * 6) * k, -0.4 * k, 0.6 * s(ph * 4) * k)
        cadena(0.3 * s(ph * 3) * k, 0.7 * s(ph * 4) * k, 0.2 * k)
    elif name == "hit":
        k = U.pulso(t)
        lean, cab, giro = -0.30 * k, -0.35 * k, 0.20 * k
        br["r"], br["l"] = [0.4 * k, 0, 0.2 * k], [0.5 * k, -0.4 * k, 0.35 * k]
        cadena(-0.5 * k)
        jaula = -0.15 * k
    elif name == "stagger":
        k = float(kf(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        lean, lado, sube = 0.34 * k, 0.28 * k * s(t * 8), -0.16 * k
        cab = 0.35 * k
        br["r"], br["l"] = [-0.3 * k, -0.2 * k, 0.3 * k], [-0.5 * k, -0.3 * k, 0.45 * k]
        cadena(0.3 * k * s(t * 9), 0.4 * k * s(t * 7))
        jaula = 0.18 * k * s(t * 11)
    elif name == "block":                                # cruza la cadena delante
        k = min(1.0, t * 2.3)
        br["r"], br["l"] = [-1.05 * k, -0.9 * k, -0.35 * k], [-0.95 * k, -1.0 * k, -0.35 * k]
        lean, sube, cab = 0.20 * k, -0.12 * k, 0.15 * k
        cadena(0.0, -1.2 * k)
    elif name == "dodge":
        k = U.pulso(t, 0.45)
        P.m("root", 0.30 * k, 0.28 * k, 0.04 * k)
        lado, lean = -0.3 * k, -0.15 * k
        for S in "lr":
            pies[S] = v(0.30 * k, 0.28 * k, 0.12 * k)
        cadena(0.0, 0.7 * k)
    elif name == "death":                                # cae de rodillas y la jaula lo aplasta
        k = float(kf(x, (0, 0), (0.4, 0.15), (1.2, 1), (1.7, 1)))
        j = float(kf(x, (0, 0), (0.3, 1), (0.7, 0), (1.7, 0)))
        P.apoya = k
        lean = -0.25 * j + 0.35 * k
        P.r("hips", 1.20 * k, 0, 0.25 * k)
        sube = -0.55 * k
        cab = -0.3 * j + 0.2 * k
        br["r"], br["l"] = [-1.7 * k, -0.2 * k, 0.5 * k], [-1.5 * k, -0.4 * k, 0.7 * k]
        for S in "lr":
            pies[S] = v(0, 0.34 * k, 0.05 * k)
        cadena(-1.5 * k, 0.3 * k)
        jaula = 0.3 * k
        alma = (0.0, 0.0, 0.0)
        P.m("anima", 0, 0.05 * k, 0.55 * float(kf(x, (0, 0), (0.9, 0), (1.7, 1))))
    elif name == "spawn":
        k = float(kf(x, (0, 0), (1.05, 1.0), (1.7, 1)))
        g = float(kf(x, (0, 0), (0.9, 0), (1.3, 1), (1.7, 0)))
        base, cb = pose("idle", 0.0, 0.0)
        P.rot, P.off = base.rot, base.off
        P.m("root", 0, 0, -2.7 * (1 - k))
        br["r"], br["l"] = [-2.2 * (1 - k) - 0.6 * g, 0, 0.3 * g], [-2.4 * (1 - k) - 0.6 * g, -0.3 * g, 0.4 * g]
        cab = 0.4 * (1 - k) - 0.3 * g
        for S in "lr":
            pies[S] = v(0, 0, -2.7 * (1 - k))
        cadena(2.6 * (1 - k))

    P.m("hips", 0.3 * lado * 0.3, 0, sube)
    P.r("hips", lean * 0.4, giro * 0.5, lado * 0.5)
    P.r("chest", lean * 0.6, giro * 0.5, lado * 0.5)
    P.r("head", cab, -giro * 0.6, -lado * 0.6)
    P.r("jaula", jaula)
    P.r("anima", *alma)
    for S, sx in (("l", 1), ("r", -1)):
        p, codo, abre = br[S]
        P.r(f"brazo_{S}", p, 0, -sx * abre)
        P.r(f"ante_{S}", codo)
        rest = v(*BONES[f"pie_{S}"][1])
        P.ik[f"muslo_{S}"] = (f"pierna_{S}", f"pie_{S}", rest + pies[S], np.eye(3))
    return P, cad
