"""Cangrejero del limo: caparazón redondo cargado de limo, algas y percebes, seis patas acodadas, una pinza enorme a la
derecha y otra chica, ojos en tallos. Anda de costado (el cuerpo cruzado al avance) en trípodes alternados; pinzazo con la
grande (attack_a) y se mete en el caparazón (block)."""
import math

import numpy as np

import pantano_util as U
import sdf
from anims import kf
from pantano_util import E, TAU, v

BONES = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.05, 0.50), (0, 0.05, 0.60)),
    "chest": ("hips", (0, 0.05, 0.60), (0, 0.05, 0.86)),
    "head": ("chest", (0, -0.27, 0.58), (0, -0.42, 0.58)),
}
for S, x in (("l", 1), ("r", -1)):
    BONES[f"ojo_{S}"] = ("head", (x * 0.11, -0.31, 0.72), (x * 0.17, -0.40, 1.04))
PATAS = {}          # nombre -> (cadera, rodilla, tobillo, punta)
for S, x in (("l", 1), ("r", -1)):
    for i, (hy, ky, ay, ty) in enumerate(((-0.06, -0.08, -0.09, -0.10), (0.10, 0.16, 0.20, 0.22), (0.26, 0.45, 0.55, 0.60))):
        L = f"{i + 1}{S}"
        pts = [v(x * 0.32, hy, 0.50), v(x * 0.66, ky, 0.74), v(x * 0.83, ay, 0.24), v(x * 0.79, ty, 0.012)]
        PATAS[L] = pts
        BONES[f"coxa_{L}"] = ("hips", tuple(pts[0]), tuple(pts[1]))
        BONES[f"tibia_{L}"] = (f"coxa_{L}", tuple(pts[1]), tuple(pts[2]))
        BONES[f"tarso_{L}"] = (f"tibia_{L}", tuple(pts[2]), tuple(pts[3]))
# pinzas: (hombro, codo, muñeca, punta del dedo fijo), bisagra del dedo móvil y su punta
PINZAS = dict(r=(v(-0.27, -0.22, 0.50), v(-0.54, -0.42, 0.56), v(-0.49, -0.62, 0.52), v(-0.34, -1.04, 0.45),
                 v(-0.47, -0.70, 0.64), v(-0.33, -1.02, 0.56)),
              l=(v(0.27, -0.21, 0.47), v(0.47, -0.34, 0.48), v(0.38, -0.50, 0.44), v(0.27, -0.73, 0.40),
                 v(0.36, -0.56, 0.50), v(0.27, -0.72, 0.46)))
for S, (a, b, c_, d, h, e) in PINZAS.items():
    BONES[f"brazo_{S}"] = ("chest", tuple(a), tuple(b))
    BONES[f"ante_{S}"] = (f"brazo_{S}", tuple(b), tuple(c_))
    BONES[f"pinza_{S}"] = (f"ante_{S}", tuple(c_), tuple(d))
    BONES[f"dedo_{S}"] = (f"pinza_{S}", tuple(h), tuple(e))


def build(cid="cangrejero_limo"):
    c = U.nueva(cid, emis=4.5)
    c.bones = BONES
    c.hands = ("pinza_r", "pinza_l")
    c.mouth, c.centre = (0, -0.45, 0.55), (0, 0, 0.6)
    c.mats.update(
        coraza=dict(c="8a4a26", c2="4c4a20", c2s=6.0, kind="hide", rough=0.3, bump=1.8, hi=1.0, moss=0.45, moss_c="4c6a22"),
        pata=dict(c="7a3c22", c2="3a2414", c2s=12.0, kind="hide", rough=0.35, hi=1.0))
    rng = np.random.default_rng(12)

    sh = U.soft(c, "caparazon", 2600, "coraza", bone="chest", voxel=0.008, k=0.035, noise=((0.006, 20, 2), (0.010, 8, 3)))
    sh.ell((0, 0.07, 0.64), (0.45, 0.38, 0.25))
    sh.ell((0, 0.14, 0.74), (0.31, 0.27, 0.19))
    sh.ell((0, 0.05, 0.40), (0.50, 0.45, 0.13), sub=True, k=0.03, mat="vientre")          # el borde sobresale
    rim = [(0.43 * math.sin(a), 0.07 - 0.36 * math.cos(a), 0.585) for a in np.linspace(0, TAU, 19)]
    for i in range(18):
        sh.cap(rim[i], rim[i + 1], 0.035, 0.035, mat="ocre", k=0.02)
    for a in (-1.25, -0.75, -0.32, 0.32, 0.75, 1.25, 1.85, -1.85):                        # dientes del borde
        p = v(0.43 * math.sin(a), 0.07 - 0.36 * math.cos(a), 0.60)
        d = v(math.sin(a), -math.cos(a), 0.15)
        sh.cap(p, p + d * 0.11, 0.040, 0.004, mat="hueso", k=0.012)
    belly = U.part(c, "vientre", "hips", 600, "vientre", 0.0075, 0.03)
    belly.ell((0, 0.05, 0.50), (0.34, 0.30, 0.12))
    for y in (-0.08, 0.05, 0.18):
        belly.box((0, y, 0.39), (0.20, 0.008, 0.04), round_=0.004, sub=True, k=0.006, mat="oscuro")

    # ---- frente: cara con palpos, boca que brilla, ojos en tallos
    hd = U.part(c, "cara", "head", 700, "vientre", 0.0065, 0.02)
    hd.ell((0, -0.27, 0.55), (0.17, 0.08, 0.10))
    hd.ell((0, -0.355, 0.545), (0.085, 0.05, 0.045), sub=True, k=0.01, mat="oscuro")
    for x in (-1, 1):
        hd.limb([(x * 0.11, -0.30, 0.56), (x * 0.09, -0.39, 0.50), (x * 0.035, -0.40, 0.42)], [0.033, 0.026, 0.010], mat="carne")
        hd.cap((x * 0.085, -0.28, 0.63), (x * 0.115, -0.31, 0.72), 0.045, 0.035, mat="pata")
    U.part(c, "boca", "head", 100, "acido", 0.0055, 0.01, ((0.008, 28, 4),)).ell((0, -0.325, 0.545), (0.055, 0.030, 0.026))
    for S, x in (("l", 1), ("r", -1)):
        a, b = v(*BONES[f"ojo_{S}"][1]), v(*BONES[f"ojo_{S}"][2])
        st = U.part(c, f"tallo_{S}", f"ojo_{S}", 240, "pata", 0.0055, 0.012)
        st.cap(a, a + (b - a) * 0.85, 0.034, 0.026)
        st.ell(b, (0.062, 0.058, 0.062), mat="coraza")
        st.ell(b + (x * 0.008, -0.048, 0.004), (0.042, 0.030, 0.042), sub=True, k=0.005, mat="oscuro")
        U.part(c, f"ojo_luz_{S}", f"ojo_{S}", 90, "acido", 0.0045, 0.002, ()).ell(b + (x * 0.008, -0.040, 0.004), (0.036, 0.026, 0.036))

    # ---- seis patas de tres tramos
    hairs = []
    for L, (hp, kn, an, tip) in PATAS.items():
        x = 1 if L[1] == "l" else -1
        co = U.part(c, f"muslo_{L}", f"coxa_{L}", 250, "pata", 0.0065, 0.02)
        co.ell(hp, (0.07, 0.06, 0.06))
        co.cap(hp, kn, 0.052, 0.062, squash=(1, 0.8, 1))
        ti = U.part(c, f"canilla_{L}", f"tibia_{L}", 260, "pata", 0.0065, 0.018)
        ti.ell(kn, (0.070, 0.062, 0.070), mat="ocre")
        ti.cap(kn, an, 0.058, 0.034, squash=(1, 0.75, 1))
        ti.cap(kn, kn + (x * 0.05, 0.01, 0.09), 0.026, 0.003, mat="hueso")
        ta = U.part(c, f"punta_{L}", f"tarso_{L}", 150, "pata", 0.0055, 0.012)
        ta.ell(an, (0.040, 0.038, 0.040), mat="ocre")
        ta.cap(an, tip + (0, 0, 0.055), 0.032, 0.016)
        ta.cap(tip + (0, 0, 0.065), tip, 0.017, 0.004, mat="hueso", k=0.004)
        for i in range(3):
            p = kn + (an - kn) * (0.3 + 0.22 * i)
            hairs.append(U.cuelga(f"pelo{L}{i}", p - (0, 0, 0.03), 0.07 + 0.04 * rng.random(), f"tibia_{L}", "alga", 0.012, seed=i + len(hairs), n=3))
    c.sheet(hairs)

    # ---- pinzas: la grande (derecha) con dientes; la chica, fina
    for S, big in (("r", 1.0), ("l", 0.52)):
        a, b, w, tip, hinge, tip2 = PINZAS[S]
        arm = U.part(c, f"brazo_{S}", f"brazo_{S}", int(360 * (0.6 + 0.4 * big)), "pata", 0.0065, 0.025)
        arm.ell(a, (0.08 * (0.5 + big / 2),) * 3)
        arm.cap(a, b, 0.055 + 0.015 * big, 0.050 + 0.03 * big)
        fore = U.part(c, f"antebrazo_{S}", f"ante_{S}", int(380 * (0.6 + 0.4 * big)), "pata", 0.0065, 0.025)
        fore.ell(b, (0.05 + 0.035 * big,) * 3, mat="ocre")
        fore.cap(b, w, 0.040 + 0.028 * big, 0.050 + 0.045 * big)
        palm = U.part(c, f"palma_{S}", f"pinza_{S}", int(1100 * (0.45 + 0.55 * big)), "coraza", 0.0065, 0.035, ((0.004, 30, 8),))
        d = (tip - w) / np.linalg.norm(tip - w)
        ctr = w + d * 0.15 * (0.4 + 0.6 * big) + (0, 0, 0.015 * big)
        r = v(0.10, 0.17, 0.135) * (0.38 + 0.62 * big) + (0.005, 0.015, 0)
        palm.ell(ctr, r, (0, 0, 17 if S == "r" else -17))
        low = tip + (0, 0, -0.01)
        palm.limb([ctr - (0, 0, 0.055 * big), (ctr + tip) / 2 - (0, 0, 0.075 * big), low],
                  [0.085 * big + 0.01, 0.055 * big + 0.008, 0.006], mat="ocre")
        for i in range(4):
            p = w + (ctr - w) * 0.5 + d * (0.05 * i * big) + (0, 0, r[2] * 0.88)
            palm.cap(p, p + (0, 0.01, 0.055 * big), 0.022 * big + 0.004, 0.003, mat="hueso", k=0.008)
        fg = U.part(c, f"dedo_{S}", f"dedo_{S}", int(480 * (0.5 + 0.5 * big)), "ocre", 0.0055, 0.022)
        fg.limb([hinge, (hinge + tip2) / 2 + (0, 0, 0.065 * big + 0.01), tip2], [0.070 * big + 0.008, 0.048 * big + 0.006, 0.005])
        teeth = []
        for i in range(6):
            u = 0.18 + 0.13 * i
            q = ctr - (0, 0, 0.055 * big) + (tip - ctr) * u + (0, 0, 0.035 * big * (1 - u * 0.6))
            teeth.append(U.diente(f"sierra{S}{i}", q, q + (0, 0, 0.055 * big * (1 - 0.4 * u)), 0.017 * big + 0.004, f"pinza_{S}", i))
            q2 = hinge + (tip2 - hinge) * u + (0, 0, 0.05 * big * math.sin(u * math.pi))
            teeth.append(U.diente(f"sierrad{S}{i}", q2, q2 - (0, 0, 0.065 * big * (1 - 0.4 * u)), 0.015 * big + 0.004, f"dedo_{S}", i + 7))
        c.sheet(teeth)

    # ---- lo que carga encima: limo que chorrea, algas, percebes, hongos y savia
    goo = []
    for i in range(30):
        a = TAU * (i + rng.random() * 0.6) / 30
        front = math.cos(a) > 0.75
        p = (0.42 * math.sin(a), 0.07 - 0.35 * math.cos(a), 0.60 + rng.uniform(-0.03, 0.02))
        mat = "baba" if i % 3 == 0 else "alga"
        length = rng.uniform(0.05, 0.10) if front else rng.uniform(0.12, 0.30)
        goo.append(U.cuelga(f"limo{i}", p, length, "chest", mat, 0.014 if mat == "baba" else 0.032, seed=i))
    for i in range(14):
        x, y = rng.uniform(-0.25, 0.25), rng.uniform(-0.02, 0.32)
        z = 0.74 + 0.19 * math.sqrt(max(0, 1 - (x / 0.31) ** 2 - ((y - 0.14) / 0.27) ** 2))
        goo.append(U.cuelga(f"mata{i}", (x, y, z), rng.uniform(0.10, 0.20), "chest", "musgo", 0.022, 0.05, i))
    c.sheet(goo)
    bar = U.part(c, "percebes", "chest", 700, "hueso", 0.0065, 0.006)
    for cx, cy, cz in ((0.19, -0.02, 0.885), (-0.24, 0.20, 0.86), (-0.30, -0.09, 0.80), (0.31, 0.24, 0.775), (-0.05, 0.38, 0.79)):
        for dx, dy, r in ((0, 0, 0.042), (0.055, 0.025, 0.028), (-0.02, 0.055, 0.022)):
            p = v(cx + dx, cy + dy, cz - abs(dx) * 0.3)
            bar.cap(p - (0, 0, 0.05), p + (0, 0, 0.022), r, r * 0.6)
            bar.ell(p + (0, 0, 0.040), (r * 0.36, r * 0.36, 0.022), sub=True, k=0.003, mat="oscuro")
    for i, (x, y, z, r) in enumerate(((-0.12, 0.10, 0.96, 0.075), (-0.04, 0.22, 0.93, 0.048), (0.16, 0.20, 0.91, 0.055))):
        U.hongo(c, f"hongo{i}", "chest", (x * 0.8, y, z - 0.09), (x, y, z + 0.02), r, "carne", 160)
    for i, (x, y, z, r) in enumerate(((0.33, -0.13, 0.735, 0.028), (-0.37, 0.08, 0.75, 0.034), (0.10, 0.40, 0.73, 0.026),
                                      (-0.16, -0.24, 0.75, 0.022))):
        U.part(c, f"savia{i}", "chest", 60, "acido", 0.0055, 0.004, ()).ell((x, y, z), (r, r, r * 0.75))
    # ---- élite: espinas de hueso en el caparazón y la pinza
    el = []
    for i, (x, y, z) in enumerate(((0.30, -0.10, 0.76), (-0.30, -0.10, 0.76), (0.38, 0.14, 0.70), (-0.38, 0.14, 0.70),
                                   (0.22, 0.30, 0.80), (-0.22, 0.30, 0.80), (0.0, 0.16, 0.90))):
        el.append(U.diente(f"elite:espina{i}", (x, y, z), (x * 1.55, y + (y - 0.05) * 0.3, z + 0.30), 0.050, "chest", i))
    for i, y in enumerate((-0.66, -0.76, -0.86)):
        el.append(U.diente(f"elite:garfio{i}", (-0.52 + 0.04 * i, y, 0.62), (-0.70 + 0.04 * i, y - 0.06, 0.80), 0.040, "pinza_r", i))
    c.sheet(el)
    U.ajustar(c, 10400)
    c.clips = lambda rig: U.clips(rig, pose, c.ground)
    return c


def pose(name, t, x):
    P = U.Pose()
    s = math.sin
    tgt = {L: v(0, 0, 0) for L in PATAS}       # corrimiento de cada tobillo
    yaw = 0.0                                  # cuerpo cruzado respecto del avance
    encoge = 0.0                               # patas recogidas hacia el cuerpo

    def brazo(S, abre=0.0, sube=0.0, adelante=0.0, dedo=0.0, codo=0.0):
        """sube>0 levanta, adelante>0 estira, abre>0 separa del cuerpo, dedo>0 abre la pinza."""
        sx = 1 if S == "l" else -1
        P.r(f"brazo_{S}", -0.55 * sube, sx * abre)
        P.r(f"ante_{S}", -0.45 * sube, -sx * (0.55 * adelante) + sx * codo)
        P.r(f"pinza_{S}", -0.15 * sube + 0.35 * sube * adelante, -sx * 0.20 * adelante)
        P.r(f"dedo_{S}", -dedo)
        P.m(f"brazo_{S}", 0, -0.10 * adelante, 0)

    def ojos(sway=0.0, baja=0.0, adel=0.0):
        for S, sx, off in (("l", 1, 0.0), ("r", -1, 2.0)):
            P.r(f"ojo_{S}", adel, 0, sx * 0.10 * s(TAU * t * 2 + off) * sway + sx * 0.5 * baja)
            P.m(f"ojo_{S}", -sx * 0.02 * baja, 0.09 * baja, -0.22 * baja)

    if name == "idle":
        b = s(TAU * t)
        P.m("hips", 0.015 * s(TAU * t + 1), 0, 0.018 * b)
        P.r("chest", 0.03 * b, 0, 0.02 * s(TAU * t + 2))
        P.r("head", 0.05 * s(TAU * 3 * t))
        brazo("r", sube=0.05 * b, dedo=0.10 + 0.18 * max(0, s(TAU * 2 * t)))
        brazo("l", sube=0.08 * s(TAU * t + 2), dedo=0.25 * max(0, s(TAU * 3 * t + 1)), adelante=0.1 * s(TAU * 2 * t))
        ojos(1.0)
    elif name in ("walk", "run"):
        fast = name == "run"
        yaw = 0.62 if fast else 0.50
        amp, lift, duty = (0.21, 0.19, 0.50) if fast else (0.15, 0.13, 0.60)
        for L in PATAS:
            i, side = int(L[0]), L[1]
            ph = 0.0 if (i % 2 == 1) == (side == "l") else 0.5
            dy, dz = U.bp.step(t + ph + 0.03 * i, duty, amp, lift)
            tgt[L] = v(0, dy, dz)
        P.m("hips", 0, 0, -0.02 + 0.025 * abs(s(TAU * t)))
        P.r("hips", 0.02, 0, 0.05 * s(TAU * t))
        P.r("head", 0, -yaw * 0.45)
        brazo("r", sube=0.20 + 0.06 * s(TAU * 2 * t), abre=-0.10, dedo=0.2)
        brazo("l", sube=0.22 + 0.10 * s(TAU * 2 * t + 2), abre=-0.08, dedo=0.2)
        ojos(1.6, adel=0.18 if fast else 0.05)
    elif name == "attack_a":  # pinzazo: recoge la grande con la tenaza abierta, la dispara y la cierra
        a, g = U.golpe(x)
        brazo("r", sube=0.55 * a + 0.05 * g, abre=0.50 * a - 0.42 * g, adelante=-0.55 * a + 1.15 * g,
              dedo=float(kf(x, (0, 0.1), (0.5, 0.8), (0.95, 0.95), (1.03, -0.12), (1.2, -0.12), (1.45, 0.1))))
        brazo("l", sube=0.25 * a, abre=0.25 * g, dedo=0.3 * a)
        P.r("hips", -0.10 * a + 0.12 * g, -0.30 * a + 0.28 * g)
        P.m("hips", 0, 0.08 * a - 0.20 * g, 0.03 * a - 0.07 * g)
        ojos(0.3, adel=-0.15 * a + 0.3 * g)
    elif name in ("attack_b", "attack_c"):  # tijeretazo con las dos, de afuera hacia adentro
        a, g = U.golpe(x)
        for S in "rl":
            brazo(S, sube=0.35 * a, abre=0.60 * a - 0.35 * g, adelante=-0.2 * a + 0.8 * g,
                  dedo=float(kf(x, (0, 0.1), (0.8, 0.9), (1.02, -0.1), (1.45, 0.1))))
        P.m("hips", 0, 0.06 * a - 0.18 * g, -0.04 * g)
        P.r("hips", 0.08 * g)
        ojos(0.3, adel=0.2 * g)
    elif name in ("cast", "cast_big"):  # alza las pinzas y las estrella contra el barro
        a, g = U.golpe(x)
        big = 1.0 if name == "cast_big" else 0.75
        for S in "rl":
            brazo(S, sube=1.25 * a * big - 0.45 * g, abre=0.25 * a, adelante=0.45 * g, dedo=0.8 * a)
        P.r("hips", -0.28 * a * big + 0.20 * g)
        P.m("hips", 0, 0.04 * a - 0.05 * g, 0.06 * a - 0.14 * g)
        ojos(0.5, adel=-0.2 * a)
    elif name in ("summon", "taunt"):  # castañetea con las pinzas en alto
        k = U.campana(t, 0.22, 0.8)
        for S, off in (("r", 0.0), ("l", math.pi)):
            brazo(S, sube=(1.0 + 0.15 * s(TAU * 3 * t + off)) * k, abre=0.35 * k, dedo=(0.55 + 0.45 * s(t * 44 + off)) * k)
        P.r("hips", -0.20 * k, 0, 0.08 * s(TAU * 3 * t) * k)
        P.m("hips", 0, 0, 0.07 * k)
        ojos(2.5)
    elif name == "hit":
        k = U.pulso(t)
        P.m("hips", 0, 0.12 * k, -0.07 * k)
        P.r("hips", -0.18 * k, 0.15 * k, 0.10 * k)
        brazo("r", abre=0.3 * k, sube=0.3 * k, dedo=0.5 * k)
        brazo("l", abre=0.3 * k, sube=0.4 * k, dedo=0.5 * k)
        ojos(1.0, baja=0.6 * k)
    elif name == "stagger":
        k = float(kf(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        P.m("hips", 0.12 * k * s(t * 8), 0.08 * k, -0.16 * k)
        P.r("hips", 0.08 * k, 0.25 * k * s(t * 6), 0.22 * k * s(t * 9))
        brazo("r", sube=-0.35 * k, abre=0.3 * k, dedo=0.4 * k)
        brazo("l", sube=-0.3 * k, abre=0.35 * k, dedo=0.4 * k)
        ojos(3.0 * k, baja=0.4 * k)
    elif name == "block":  # se mete en el caparazón: cae sobre la panza, encoge patas y ojos, las pinzas hacen de puerta
        k = float(min(1.0, t * 2.4))
        k = k * k * (3 - 2 * k)
        P.m("hips", 0, 0.03 * k, -0.33 * k)
        P.r("chest", 0.20 * k)
        encoge = 0.55 * k
        brazo("r", abre=-0.50 * k, sube=0.05 * k, adelante=-0.45 * k, codo=-0.20 * k)
        brazo("l", abre=-0.42 * k, sube=0.05 * k, adelante=-0.30 * k, codo=-0.30 * k)
        ojos(0.0, baja=k)
    elif name == "dodge":
        k = U.pulso(t, 0.45)
        P.m("hips", 0.28 * k, 0.10 * k, 0.14 * k)
        P.r("hips", 0, 0.3 * k, -0.18 * k)
        for L in PATAS:
            tgt[L] = v(0.20 * k, 0.06 * k, 0.14 * k)
        brazo("r", sube=0.3 * k)
        brazo("l", sube=0.3 * k)
        ojos(1.0, baja=0.3 * k)
    elif name == "death":  # las patas ceden, se vuelca panza arriba y se encogen
        k = float(kf(x, (0, 0), (0.35, 0.1), (1.1, 1), (1.7, 1)))
        j = float(kf(x, (0, 0), (0.3, 1), (0.7, 0), (1.7, 0)))
        P.m("hips", 0, 0, 0.14 * j + 0.05 * k)
        P.r("hips", -0.25 * j, 0.3 * k, 2.75 * k)
        for L in PATAS:
            sx, i = (1 if L[1] == "l" else -1), int(L[0])
            P.r(f"coxa_{L}", 0, 0, sx * (-0.75 - 0.1 * i) * k + sx * 0.15 * s(x * 22 + i) * (1 - k) * j)
            P.r(f"tibia_{L}", 0.1 * (i - 2) * k, 0, sx * (-0.5) * k)
            P.r(f"tarso_{L}", 0, 0, sx * (-0.3) * k)
        brazo("r", abre=0.3 * k, sube=-0.2 * k + 0.6 * j, dedo=0.7 * k)
        brazo("l", abre=0.35 * k, sube=-0.2 * k + 0.6 * j, dedo=0.6 * k)
        ojos(0.0, baja=0.3 * k, adel=0.5 * k)
        return P
    elif name == "spawn":  # sale del barro: asoman los ojos, después las pinzas y el envión
        k = float(kf(x, (0, 0), (0.45, 0.30), (0.8, 0.34), (1.3, 1.05), (1.7, 1)))
        g = float(kf(x, (0, 0), (0.9, 0), (1.3, 1), (1.7, 0)))
        base = pose("idle", 0.0, 0.0)
        P.rot, P.off = base.rot, base.off
        P.m("hips", 0.03 * s(x * 30) * (1 - min(1, k)), 0, -1.05 * (1 - k))
        brazo("r", sube=0.8 * g, dedo=0.6 * g)
        brazo("l", sube=0.8 * g, dedo=0.6 * g)
        for L in PATAS:
            tgt[L] = v(0, 0, -1.05 * max(0, 1 - k))
    if yaw:
        P.r("hips", 0, yaw)
    R = U.Rz(yaw)
    for L, pts in PATAS.items():
        rest = pts[2].copy()
        rest[:2] -= (rest[:2] - pts[0][:2]) * encoge
        world = R @ rest + tgt[L]
        P.ik[f"coxa_{L}"] = (f"tibia_{L}", f"tarso_{L}", world, U.Rz(yaw))
    return P
