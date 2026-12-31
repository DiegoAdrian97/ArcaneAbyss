"""Garza de hueso: esqueleto enorme sobre zancos, costillar abierto, cuello en S y pico lanza.
attack_a = lanzazo; attack_b = tres picotazos seguidos (especial "picotazos")."""
import math

import numpy as np

import pantano_util as U
import sdf
from anims import kf
from pantano_util import E, TAU, v

CUELLO = [v(0, -0.14, 1.86), v(0, -0.38, 2.16), v(0, -0.18, 2.46), v(0, -0.28, 2.76)]
PICO = v(0, -1.62, 2.52)
BONES = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.32, 1.66), (0, 0.20, 1.72)),
    "chest": ("hips", (0, 0.20, 1.72), tuple(CUELLO[0])),
    "n1": ("chest", tuple(CUELLO[0]), tuple(CUELLO[1])),
    "n2": ("n1", tuple(CUELLO[1]), tuple(CUELLO[2])),
    "n3": ("n2", tuple(CUELLO[2]), tuple(CUELLO[3])),
    "head": ("n3", tuple(CUELLO[3]), (0, -0.56, 2.74)),
    "jaw": ("head", (0, -0.46, 2.70), (0, -0.90, 2.61)),
    "cola": ("hips", (0, 0.34, 1.66), (0, 0.80, 1.50)),
}
for S, x in (("l", 1), ("r", -1)):
    BONES[f"femur_{S}"] = ("hips", (x * 0.17, 0.26, 1.62), (x * 0.25, 0.52, 0.94))
    BONES[f"tarso_{S}"] = (f"femur_{S}", (x * 0.25, 0.52, 0.94), (x * 0.27, 0.16, 0.08))
    BONES[f"pie_{S}"] = (f"tarso_{S}", (x * 0.27, 0.16, 0.08), (x * 0.29, -0.22, 0.03))
    BONES[f"ala1_{S}"] = ("chest", (x * 0.19, 0.02, 1.90), (x * 0.56, 0.34, 2.14))
    BONES[f"ala2_{S}"] = (f"ala1_{S}", (x * 0.56, 0.34, 2.14), (x * 0.62, 0.92, 1.74))


def build(cid="garza_hueso"):
    c = U.nueva(cid, emis=4.5)
    c.bones = BONES
    c.hands = ("ala2_r", "ala2_l")
    c.mouth, c.centre = tuple(PICO), (0, 0, 1.6)
    c.mats.update(
        osamenta=dict(c="d9d2bc", c2="8c8266", kind="bone", rough=0.55, hi=1.0, bump=1.8),
        pico=dict(c="6a5a34", c2="2c2416", c2s=6.0, kind="bone", rough=0.3, hi=1.0),
        pluma=dict(c="5a6670", c2="2a3038", c2s=14.0, kind="cloth", rough=0.8),
        brasa=dict(c="ffd9a0", glow=("ff6a20", 1.2)))
    rng = np.random.default_rng(41)

    sp = U.soft(c, "espinazo", 1500, "osamenta", voxel=0.0065, k=0.014, blend=0.025, noise=((0.003, 40, 1),))
    cadena = [("hips", v(0, 0.36, 1.66), CUELLO[0], 6, 0.050), ("n1", CUELLO[0], CUELLO[1], 5, 0.043),
              ("n2", CUELLO[1], CUELLO[2], 5, 0.040), ("n3", CUELLO[2], CUELLO[3], 5, 0.037)]
    for bone, a, b, n, r in cadena:
        bn = "chest" if bone == "hips" else bone
        sp.cap(a, b, r * 0.45, bone=bn)
        for j in range(n):
            q = a + (b - a) * ((j + 0.5) / n)
            sp.ell(q, (r, r * 0.95, r * 0.75), bone=bn)
            d = (b - a) / np.linalg.norm(b - a)
            out = np.cross((1, 0, 0), d)
            out = out if out[1] > 0 else -out
            sp.cap(q, q + out * r * 1.9 + d * 0.02, r * 0.35, 0.007, bone=bn)
    pel = U.part(c, "pelvis", "hips", 500, "osamenta", 0.007, 0.03)
    pel.ell((0, 0.30, 1.66), (0.13, 0.19, 0.09), (-20, 0, 0))
    pel.ell((0, 0.30, 1.60), (0.09, 0.14, 0.07), sub=True, k=0.02)
    for x in (-1, 1):
        pel.ell((x * 0.16, 0.26, 1.62), (0.055, 0.055, 0.055))
    st = U.part(c, "quilla", "chest", 400, "osamenta", 0.0065, 0.02)
    st.limb([(0, -0.17, 1.76), (0, -0.14, 1.52), (0, 0.05, 1.43), (0, 0.22, 1.50)], [0.045, 0.030, 0.024, 0.012])
    ribs = []
    for i in range(5):
        y = -0.10 + 0.085 * i
        z = 1.84 - 0.035 * i
        for x in (-1, 1):
            ribs.append(sdf.tube(f"costilla{i}{x}", [(0, y, z), (x * 0.17, y - 0.01, z - 0.02), (x * 0.23, y - 0.03, z - 0.17),
                                                     (x * 0.15, y - 0.05, z - 0.31), (x * 0.015, y - 0.07, 1.47 + 0.01 * i)],
                                 [0.022, 0.019, 0.017, 0.014, 0.010], "chest", "osamenta", seg=5))
    c.sheet(ribs)
    U.part(c, "corazon", "chest", 260, "brasa", 0.0065, 0.02, ((0.012, 25, 5),)).ell((0, 0.0, 1.66), (0.075, 0.085, 0.085))

    for S, x in (("l", 1), ("r", -1)):
        for tag, bone, a, b, r0, rm, r1 in (("femur", f"femur_{S}", v(*BONES[f"femur_{S}"][1]), v(*BONES[f"femur_{S}"][2]), 0.055, 0.028, 0.050),
                                            ("tarso", f"tarso_{S}", v(*BONES[f"tarso_{S}"][1]), v(*BONES[f"tarso_{S}"][2]), 0.050, 0.022, 0.042)):
            p = U.part(c, f"{tag}{S}", bone, 420, "osamenta", 0.0065, 0.022)
            p.limb([a, a + (b - a) * 0.15, (a + b) / 2, a + (b - a) * 0.85, b], [r0, rm * 1.15, rm, rm * 1.1, r1])
            p.ell(a, (r0, r0, r0 * 1.2))
            p.ell(b, (r1, r1, r1 * 1.1))
        ft = U.part(c, f"pie{S}", f"pie_{S}", 450, "osamenta", 0.0055, 0.012)
        o = v(x * 0.27, 0.16, 0.07)
        ft.ell(o, (0.045, 0.045, 0.045))
        for dx, dy in ((-0.17, -0.30), (0.0, -0.40), (0.17, -0.30), (0.02, 0.22)):
            m = o + (dx * 0.55, dy * 0.55, -0.025)
            tip = v(o[0] + dx, o[1] + dy, 0.020)
            ft.limb([o, m, tip], [0.028, 0.022, 0.016])
            c.sheet(U.diente(f"garra{S}{int(dx * 100)}{int(dy * 100)}", tip + (0, 0, 0.008), tip + (dx * 0.3, dy * 0.3, -0.012), 0.016, f"pie_{S}", 3, "pico"))
        # alas: huesos con plumas podridas
        a, b, d = v(*BONES[f"ala1_{S}"][1]), v(*BONES[f"ala1_{S}"][2]), v(*BONES[f"ala2_{S}"][2])
        for tag, bone, p0, p1 in (("hum", f"ala1_{S}", a, b), ("rad", f"ala2_{S}", b, d)):
            p = U.part(c, f"{tag}{S}", bone, 320, "osamenta", 0.0065, 0.02)
            p.limb([p0, (p0 + p1) / 2, p1], [0.038, 0.019, 0.032])
            fe = []
            for i in range(8):
                u = (i + 0.3) / 8
                top = p0 + (p1 - p0) * u
                largo = (0.30 + 0.35 * u if tag == "hum" else 0.66 - 0.18 * u) * rng.uniform(0.7, 1.15)
                fe.append(U.cuelga(f"pluma{tag}{S}{i}", top, largo, bone, "pluma", 0.046, 0.03, i + 5 * (x > 0), n=4))
            c.sheet(fe)
        c.sheet([U.diente(f"dedoala{S}{i}", d, d + (x * 0.05 * i, 0.26, -0.10 - 0.09 * i), 0.018, f"ala2_{S}", i, "osamenta") for i in range(3)])

    tail = []
    for i in range(9):
        a = (i - 4) * 0.06
        tail.append(U.raiz(f"timonera{i}", [(a * 0.4, 0.40, 1.66), (a, 0.68, 1.52 - 0.01 * abs(i - 4)), (a * 1.7, 0.98, 1.22)], 0.016, 0.004, "cola", "pluma", 4, 0.01, 3, i))
        tail.append(U.cuelga(f"barba{i}", (a, 0.68, 1.52), 0.38, "cola", "pluma", 0.035, 0.03, i, n=4))
    c.sheet(tail)

    hd = U.part(c, "craneo", "head", 800, "osamenta", 0.0055, 0.016)
    hd.ell((0, -0.34, 2.79), (0.085, 0.115, 0.085))
    hd.cap((0, -0.40, 2.79), (0, -0.55, 2.755), 0.058, 0.032)
    for x in (-1, 1):
        hd.ell((x * 0.074, -0.38, 2.80), (0.034, 0.040, 0.038), sub=True, k=0.006, mat="oscuro")
        U.part(c, f"ojo{x}", "head", 40, "brasa", 0.0045, 0.001, ()).ell((x * 0.052, -0.38, 2.80), (0.018, 0.022, 0.022))
    up = U.part(c, "pico_sup", "head", 500, "pico", 0.0055, 0.008)
    up.limb([(0, -0.50, 2.765), (0, -0.88, 2.70), (0, -1.28, 2.62), PICO], [0.038, 0.027, 0.018, 0.006])
    lo = U.part(c, "pico_inf", "jaw", 320, "pico", 0.0050, 0.006)
    lo.limb([(0, -0.46, 2.715), (0, -0.86, 2.655), (0, -1.40, 2.555)], [0.024, 0.016, 0.006])
    c.sheet([U.diente(f"sierra{i}", (0, -0.72 - 0.085 * i, 2.70 - 0.014 * i), (0, -0.70 - 0.085 * i, 2.655 - 0.014 * i), 0.011, "head", i, "pico") for i in range(7)])
    c.sheet([U.diente(f"cresta{i}", (0, -0.27 + 0.03 * i, 2.84 - 0.02 * i), (0, 0.02 + 0.08 * i, 2.98 - 0.09 * i), 0.022, "head", i, "pico") for i in range(3)])
    algas = [U.cuelga(f"alga{i}", CUELLO[1] + (CUELLO[2] - CUELLO[1]) * (i / 5), float(rng.uniform(0.22, 0.46)), "n2", "alga", 0.016, 0.03, i) for i in range(5)]
    c.sheet(algas)

    el = []
    for j, (bone, a, b) in enumerate((("n1", CUELLO[0], CUELLO[1]), ("n2", CUELLO[1], CUELLO[2]), ("chest", v(0, 0.24, 1.78), CUELLO[0]))):
        for i in range(2):
            p = a + (b - a) * (0.25 + 0.5 * i)
            el.append(U.diente(f"elite:espina{j}{i}", p, p + (0, 0.30, 0.16), 0.040, bone, i + j * 2, "osamenta"))
    for x in (-1, 1):
        el.append(U.diente(f"elite:cuerno{x}", (x * 0.05, -0.32, 2.85), (x * 0.22, -0.05, 3.16), 0.040, "head", x + 2, "pico"))
    c.sheet(el)
    U.ajustar(c, 10400)
    c.clips = lambda rig: U.clips(rig, pose, c.ground)
    return c


def pose(name, t, x):
    P = U.Pose()
    s = math.sin
    ph = TAU * t
    pies = {"l": v(0, 0, 0), "r": v(0, 0, 0)}
    cuerpo, sube, avanza, lado = 0.0, 0.0, 0.0, 0.0
    cuello = [0.0, 0.0, 0.0, 0.0]      # n1, n2, n3, head (+ = baja al frente)
    giro_c, pico, alas, aleteo, cola = 0.0, 0.0, 0.0, 0.0, 0.0
    reposa = 0.0                       # las puntas de los pies siguen al suelo

    def lanza(rec, est):
        """rec: cuello recogido; est: estirado como una lanza."""
        for i, (a, b) in enumerate(((-0.35, 0.62), (-0.50, 0.95), (0.55, 0.25), (0.20, -1.35))):
            cuello[i] += a * rec + b * est

    if name == "idle":
        for i in range(4):
            cuello[i] = (0.05, 0.06, -0.04, -0.05)[i] * s(ph - 0.7 * i)
        giro_c = 0.18 * s(ph)
        sube = 0.015 * s(ph * 2)
        pico = 0.06 * max(0, s(ph * 3))
        alas = 0.04 * s(ph - 1)
        cola = 0.06 * s(ph)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp, lift, duty = (0.55, 0.46, 0.45) if fast else (0.34, 0.34, 0.62)
        for S, off in (("l", 0.0), ("r", 0.5)):
            dy, dz = U.bp.step(t + off, duty, amp, lift)
            pies[S] = v(0, dy, dz)
        sube = -0.07 + 0.05 * abs(s(ph))
        lado = 0.05 * s(ph)
        if fast:
            lanza(0.0, 0.45)
            alas, aleteo = 0.35, 0.30 * s(ph * 2)
            cuerpo = 0.18
        else:                                  # cabeceo de garza
            k = 0.16 * s(ph * 2)
            cuello = [k, -k * 0.4, -k * 0.8, 0.2 * k]
    elif name in ("attack_a", "attack_c"):
        a, g = U.golpe(x)
        lanza(a, g)
        cuerpo = -0.18 * a + 0.34 * g
        avanza = 0.14 * a - 0.34 * g
        sube = -0.04 * a - 0.20 * g
        alas = 0.45 * a + 0.25 * g
        pico = 0.25 * a
    elif name in ("attack_b", "cast"):          # "picotazos": carga y tres golpes (0.90, 1.03, 1.17)
        rec = float(kf(x, (0, 0), (0.55, 1), (0.82, 1), (0.90, 0), (0.965, 0.75), (1.03, 0), (1.10, 0.75), (1.17, 0), (1.45, 0)))
        est = float(kf(x, (0, 0), (0.82, 0), (0.90, 1), (0.965, 0.15), (1.03, 1), (1.10, 0.15), (1.17, 1.1), (1.28, 0.9), (1.45, 0)))
        lanza(rec, est)
        k = U.campana(x / 1.45, 0.4, 0.85)
        giro_c = float(kf(x, (0, 0), (0.90, -0.28), (1.03, 0.28), (1.17, 0), (1.45, 0)))
        cuerpo = -0.14 * rec + 0.26 * est
        avanza = -0.26 * min(1.0, est)
        sube = -0.14 * k
        alas, aleteo = 0.75 * k, 0.18 * s(x * 34) * k
        pico = 0.2 * rec
    elif name in ("cast_big", "summon", "taunt"):
        k = U.campana(t, 0.25, 0.78)
        cuello = [-0.20 * k, -0.35 * k, -0.20 * k, -0.45 * k]
        alas, aleteo = 1.0 * k, 0.35 * s(ph * 4) * k
        pico = (0.35 + 0.15 * s(t * 60)) * k
        cuerpo = -0.20 * k
        cola = -0.3 * k
    elif name == "hit":
        k = U.pulso(t)
        lanza(0.6 * k, 0)
        cuerpo, avanza, giro_c = -0.20 * k, 0.14 * k, 0.4 * k
        alas, pico = 0.4 * k, 0.3 * k
    elif name == "stagger":
        k = float(kf(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        sube, lado = -0.22 * k, 0.20 * k * s(t * 8)
        cuello = [0.3 * k, 0.45 * k, 0.1 * k, 0.3 * k * s(t * 11)]
        alas, aleteo = 0.6 * k, 0.3 * k * s(t * 12)
        pico = 0.3 * k
    elif name == "block":
        k = min(1.0, t * 2.3)
        lanza(1.0 * k, 0)
        alas = 0.55 * k
        aleteo = -0.2 * k
        sube = -0.24 * k
        for S, sx in (("l", 1), ("r", -1)):
            P.r(f"ala1_{S}", 0, -sx * 1.2 * k)
    elif name == "dodge":
        k = U.pulso(t, 0.45)
        P.m("root", 0.25 * k, 0.34 * k, 0.16 * k)
        for S in "lr":
            pies[S] = v(0.25 * k, 0.34 * k, 0.34 * k)
        alas, aleteo = 0.9 * k, -0.3 * k
    elif name == "death":                        # se le doblan los zancos y el cuello cae
        k = float(kf(x, (0, 0), (0.4, 0.15), (1.2, 1), (1.7, 1)))
        j = float(kf(x, (0, 0), (0.3, 1), (0.7, 0), (1.7, 0)))
        P.apoya = k
        reposa = k
        cuello = [-0.3 * j + 1.0 * k, -0.4 * j + 1.0 * k, 0.35 * k, -0.5 * j - 0.55 * k]
        pico = 0.4 * (j + k)
        alas = 0.8 * j + 0.35 * k
        sube = -1.20 * k
        lado = 0.55 * k
        cuerpo = 0.20 * k
        cola = 0.4 * k
        for S, sx in (("l", 1), ("r", -1)):
            pies[S] = v(sx * 0.22 * k, -0.30 * k, 0)
    elif name == "spawn":
        k = float(kf(x, (0, 0), (1.05, 1.0), (1.7, 1)))
        g = float(kf(x, (0, 0), (0.9, 0), (1.3, 1), (1.7, 0)))
        base = pose("idle", 0.0, 0.0)
        P.rot, P.off = base.rot, base.off
        P.m("root", 0, 0, -3.3 * (1 - k))
        for S in "lr":
            pies[S] = v(0, 0, -3.3 * (1 - k))
        cuello = [-0.2 * g, -0.3 * g, -0.1 * g, -0.6 * (1 - k) - 0.3 * g]
        alas, pico = 0.9 * g, 0.4 * g

    P.m("hips", 0, avanza, sube)
    P.r("hips", cuerpo * 0.4, 0, lado)
    P.r("chest", cuerpo * 0.6)
    for i, n in enumerate(("n1", "n2", "n3")):
        P.r(n, cuello[i], giro_c * 0.34)
    P.r("head", cuello[3], giro_c * 0.3, -lado)
    P.r("jaw", pico)
    P.r("cola", cola)
    for S, sx in (("l", 1), ("r", -1)):
        P.r(f"ala1_{S}", 0, sx * 0.25 * alas, -sx * (0.55 * alas + aleteo))
        P.r(f"ala2_{S}", 0, sx * 0.75 * alas, -sx * (0.25 * alas + aleteo))
        rest = v(*BONES[f"pie_{S}"][1])
        P.ik[f"femur_{S}"] = (f"tarso_{S}", f"pie_{S}", rest + pies[S], E(0.0 * reposa))
    return P
