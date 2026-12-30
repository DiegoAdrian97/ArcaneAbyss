"""Nodriza del manglar: matrona enorme y encorvada, con un nido de raíces de mangle en la espalda lleno de huevos que
brillan, dos brazos enormes y dos chicos que acunan una larva, máscara de caparazón. summon = se agacha y desprende
huevos; cast = lanza la larva."""
import math

import numpy as np

import bipedo as bp
import core
import fam_util
import pantano_util as U
import sdf
from bipedo import E, arc, v

J = dict(root=(0, 0, 0), hips=(0, 0.08, 0.88), spine=(0, 0.10, 1.05), chest=(0, 0.06, 1.28), head=(0, -0.26, 1.50))
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperarm.{s}": (x * 0.36, -0.04, 1.45), f"lowerarm.{s}": (x * 0.60, 0.0, 1.10), f"hand.{s}": (x * 0.66, -0.19, 0.75),
              f"handslot.{s}": (x * 0.67, -0.23, 0.66),
              f"upperleg.{s}": (x * 0.19, 0.08, 0.80), f"lowerleg.{s}": (x * 0.28, -0.06, 0.46),
              f"foot.{s}": (x * 0.31, 0.10, 0.10), f"toes.{s}": (x * 0.33, -0.09, 0.03)})
LARVA = v(0, -0.53, 1.02)
HUEVOS = dict(huevo1=(v(0.27, 0.40, 1.83), v(0.72, 0.42, 0.12)), huevo2=(v(-0.25, 0.47, 1.74), v(-0.70, 0.55, 0.11)),
              huevo3=(v(0.04, 0.52, 1.92), v(0.20, 0.92, 0.12)))           # (en el nido, dónde cae)
EXTRA = {"larva": ("chest", tuple(LARVA), tuple(LARVA + (0, -0.12, 0.03)))}
for s, x in (("l", 1), ("r", -1)):
    EXTRA[f"cuna_{s}1"] = ("chest", (x * 0.23, -0.22, 1.25), (x * 0.38, -0.32, 0.99))
    EXTRA[f"cuna_{s}2"] = (f"cuna_{s}1", (x * 0.38, -0.32, 0.99), (x * 0.12, -0.53, 0.98))
for n, (a, _) in HUEVOS.items():
    EXTRA[n] = ("chest", tuple(a), tuple(a + (0, 0, 0.12)))


def build(cid="nodriza_manglar"):
    c = U.nueva(cid, emis=4.0)
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = tuple(LARVA + (0, -0.15, 0.05)), (0, 0, 1.15)
    c.mats.update(
        cuero=dict(c="5c6644", c2="7a5a36", c2s=7.0, kind="hide", rough=0.5, bump=1.8, hi=0.8, moss=0.3, moss_c="52661f"),
        panza=dict(c="b0975c", c2="8a6a40", c2s=10.0, kind="hide", rough=0.45, bump=1.2),
        mascara=dict(c="dccb94", c2="a8743e", c2s=9.0, kind="bone", rough=0.4, hi=1.0, bump=1.6),
        huevo=dict(c="b6e85a", c2="6a9a20", c2s=26.0, rough=0.15, hi=1.0, crack_glow=(U.ACIDO, 16.0, 0.10, 0.45)),
        embrion=dict(c="dcff80", glow=(U.ACIDO, 0.85)),
        larva=dict(c="d8b878", c2="a05a30", c2s=20.0, kind="hide", rough=0.3, hi=1.0),
        trapo=dict(c="7a3c22", c2="42240f", c2s=8.0, kind="cloth", rough=0.95, burn_hem=0.02))
    H = {k: np.array(x, float) for k, x in J.items()}
    rng = np.random.default_rng(23)

    # ---- mole encorvada: joroba alta, panza pesada, ubres de barro
    t = U.soft(c, "torso", 2800, "cuero", voxel=0.008, k=0.06, blend=0.05, noise=((0.006, 20, 1), (0.012, 8, 2)))
    t.ell((0, 0.09, 0.90), (0.27, 0.22, 0.18), bone="hips")
    t.ell((0, 0.02, 1.08), (0.26, 0.24, 0.22), bone="spine")
    t.ell((0, -0.11, 1.03), (0.20, 0.17, 0.19), bone="spine", mat="panza", k=0.05)
    t.ell((0, 0.09, 1.37), (0.34, 0.25, 0.23), (20, 0, 0), bone="chest")
    t.ell((0, 0.17, 1.50), (0.28, 0.21, 0.18), bone="chest")
    for x in (-1, 1):
        t.ell((x * 0.31, -0.02, 1.45), (0.14, 0.13, 0.12), bone="chest", k=0.06)
        t.ell((x * 0.10, -0.17, 1.27), (0.095, 0.085, 0.12), (14, x * 12, 0), bone="chest", mat="panza", k=0.035)
    t.cap((0, -0.05, 1.47), (0, -0.22, 1.51), 0.11, 0.085, bone="chest")

    # ---- cabeza adelantada con máscara de caparazón
    hd = U.part(c, "cabeza", "head", 500, "cuero", 0.0065, 0.025)
    hd.ell((0, -0.26, 1.55), (0.115, 0.115, 0.125))
    mk = U.part(c, "mascara", "head", 1100, "mascara", 0.0055, 0.016, ((0.003, 34, 4),))
    mk.ell((0, -0.355, 1.56), (0.150, 0.062, 0.180), (-8, 0, 0))
    mk.ell((0, -0.29, 1.55), (0.135, 0.080, 0.165), sub=True, k=0.008, mat="oscuro")
    mk.cap((0, -0.415, 1.68), (0, -0.430, 1.50), 0.020, 0.010, k=0.012)
    for x in (-1, 1):
        for i, (z, w) in enumerate(((1.71, 0.085), (1.655, 0.135))):
            mk.cap((x * 0.015, -0.415 + i * 0.012, z - 0.025), (x * w, -0.365 + i * 0.01, z + 0.012), 0.017, 0.008, k=0.01)
        mk.ell((x * 0.058, -0.41, 1.585), (0.040, 0.045, 0.014), (0, x * 16, 0), sub=True, k=0.006, mat="oscuro")
        mk.cap((x * 0.09, -0.37, 1.47), (x * 0.075, -0.40, 1.36), 0.026, 0.004)
        mk.cap((x * 0.13, -0.34, 1.62), (x * 0.23, -0.31, 1.72), 0.028, 0.003)
    mk.box((0, -0.41, 1.48), (0.004, 0.04, 0.07), round_=0.002, sub=True, k=0.003, mat="oscuro")
    for x in (-1, 1):
        U.part(c, f"ojo{x}", "head", 50, "acido", 0.004, 0.001, ()).ell((x * 0.058, -0.372, 1.583), (0.028, 0.010, 0.009), (0, x * 16, 0))
    hair = []
    for i in range(22):
        a = 0.8 + (math.tau - 1.6) * i / 21
        hair.append(U.cuelga(f"crin{i}", (0.112 * math.sin(a), -0.27 - 0.11 * math.cos(a), 1.63), rng.uniform(0.18, 0.42), "head", "musgo", 0.018, 0.025, i))
    c.sheet(hair)

    # ---- brazos grandes: hombros caídos, antebrazos gruesos, manazas
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        up = U.part(c, f"brazo_{s}", f"upperarm.{s}", 420, "cuero", 0.007, 0.03, ((0.004, 25, 3),))
        up.cap(a, e, 0.105, 0.064)
        fo = U.part(c, f"antebrazo_{s}", f"lowerarm.{s}", 480, "cuero", 0.0065, 0.03, ((0.004, 28, 5),))
        fo.ell(e, (0.075, 0.075, 0.075))
        fo.cap(e, e + (h - e) * 0.6, 0.064, 0.092)
        fo.cap(e + (h - e) * 0.6, h, 0.092, 0.052)
        fam_util.hand(c, f"mano_{s}", f"hand.{s}", h, (x * 0.1, -0.3, -1), (0, -1, 0), "cuero", 420, 1.75, claw=0.035)
        roots = [U.raiz(f"pulsera{s}{k}", [e + (h - e) * (0.55 + 0.1 * k) + v(math.cos(q), math.sin(q), 0) * 0.095 for q in np.linspace(0, math.tau, 9)],
                        0.016, 0.010, f"lowerarm.{s}", wob=0.008, n=2, seed=k + 3) for k in range(2)]
        c.sheet(roots)
        # ---- brazos chicos que acunan
        p0, p1 = v(*EXTRA[f"cuna_{s}1"][1]), v(*EXTRA[f"cuna_{s}1"][2])
        p2 = v(*EXTRA[f"cuna_{s}2"][2])
        u1 = U.part(c, f"cuna_alta_{s}", f"cuna_{s}1", 220, "panza", 0.006, 0.02)
        u1.cap(p0, p1, 0.058, 0.034)
        u2 = U.part(c, f"cuna_baja_{s}", f"cuna_{s}2", 420, "panza", 0.0055, 0.014)
        u2.ell(p1, (0.040, 0.040, 0.040))
        u2.cap(p1, p2, 0.034, 0.024)
        for k in (-1, 0, 1):
            u2.limb([p2, p2 + (-x * 0.055, -0.04, -0.012 + k * 0.035), p2 + (-x * 0.075, -0.085, 0.01 + k * 0.045)], [0.019, 0.013, 0.004])
        # ---- patas cortas y anchas, pies de raíz
        th = U.part(c, f"muslo_{s}", f"upperleg.{s}", 300, "cuero", 0.0075, 0.03)
        th.cap(H[f"upperleg.{s}"], H[f"lowerleg.{s}"], 0.135, 0.085)
        sh = U.part(c, f"canilla_{s}", f"lowerleg.{s}", 300, "cuero", 0.007, 0.03)
        sh.ell(H[f"lowerleg.{s}"], (0.095, 0.095, 0.095))
        sh.cap(H[f"lowerleg.{s}"], H[f"foot.{s}"], 0.088, 0.064)
        ft = U.part(c, f"pie_{s}", f"foot.{s}", 380, "madera", 0.0065, 0.022, ((0.005, 26, 6),))
        f_ = H[f"foot.{s}"]
        ft.ell(f_ + (0, 0, -0.02), (0.08, 0.085, 0.06))
        for k in (-1.2, 0, 1.2):
            ft.limb([f_, (f_[0] + k * 0.06, -0.04, 0.05), (f_[0] + k * 0.11, -0.17 + 0.03 * abs(k), 0.022)], [0.060, 0.040, 0.012])
        ft.cap(f_, (f_[0] + x * 0.05, 0.27, 0.025), 0.052, 0.012)

    # ---- la larva acunada: segmentada, de ojos encendidos
    lv = U.part(c, "larva_cuerpo", "larva", 520, "larva", 0.0052, 0.008, ((0.0015, 45, 2),))
    for i, (dx, r) in enumerate(((-0.085, 0.040), (-0.042, 0.058), (0.005, 0.064), (0.052, 0.054), (0.092, 0.038))):
        lv.ell(LARVA + (dx, -0.01 * math.sin(i), 0.012 * math.sin(i * 1.4)), (r * 0.78, r, r))
    lv.ell(LARVA + (-0.125, -0.012, 0.004), (0.032, 0.034, 0.034), mat="mascara")
    for k in (-1, 1):
        lv.cap(LARVA + (-0.14, -0.03, k * 0.014), LARVA + (-0.165, -0.065, k * 0.008), 0.010, 0.002, mat="mascara", k=0.003)
    U.part(c, "larva_ojos", "larva", 60, "acido", 0.004, 0.001, ()).ell(LARVA + (-0.128, -0.042, 0.016), (0.012, 0.010, 0.010))

    # ---- nido de raíces de mangle en la espalda
    nest = []
    ctr = v(0, 0.40, 1.68)
    for i in range(11):
        a = math.tau * i / 11
        base = v(0.17 * math.sin(a), 0.28 - 0.08 * math.cos(a), 1.48 + 0.12 * math.cos(a) * -1)
        mid = ctr + (0.44 * math.sin(a), 0.12 - 0.10 * math.cos(a), 0.34 * math.cos(a) * -1 + 0.02)
        tip = ctr + (0.34 * math.sin(a + 0.35), 0.20, 0.46 * math.cos(a + 0.35) * -1 + 0.10)
        nest.append(U.raiz(f"nido{i}", [base, mid, tip], 0.045, 0.008, "chest", wob=0.025, n=5, seed=i))
    for j, (ry, rx, rz) in enumerate(((0.42, 0.40, 0.32), (0.55, 0.36, 0.28))):
        ring = [ctr + (rx * math.sin(a), ry - 0.40 + 0.04 * math.sin(a * 3 + j), rz * math.cos(a)) for a in np.linspace(0, math.tau, 14)]
        nest.append(U.raiz(f"trenza{j}", ring, 0.024, 0.020, "chest", wob=0.022, n=3, seed=j + 30))
    c.sheet(nest)
    bed = U.part(c, "lecho", "chest", 500, "barro", 0.009, 0.05, ((0.014, 14, 8),))
    bed.ell((0, 0.31, 1.60), (0.27, 0.13, 0.25))
    for x, z in ((0.15, 1.44), (-0.17, 1.80), (0.02, 1.62)):
        bed.ell((x, 0.33, z), (0.11, 0.09, 0.08), mat="musgo", k=0.03)

    def egg(name, bone, p, r, tris):
        e = U.part(c, name, bone, tris, "huevo", 0.0065, 0.006, ())
        e.ell(p, (r, r, r * 1.25), (rng.uniform(-30, 30), rng.uniform(-30, 30), 0))
        U.part(c, name + "_yema", bone, 40, "embrion", 0.0055, 0.004, ()).ell(p + (0, r * 0.80, 0), (r * 0.42, r * 0.30, r * 0.55))
    for i, (x, y, z, r) in enumerate(((0.12, 0.47, 1.66, 0.105), (-0.10, 0.49, 1.56, 0.095), (-0.04, 0.45, 1.77, 0.090), (0.23, 0.43, 1.52, 0.075),
                                      (-0.22, 0.42, 1.90, 0.070), (0.14, 0.42, 1.93, 0.065), (0.02, 0.45, 1.43, 0.070), (-0.27, 0.40, 1.54, 0.062))):
        egg(f"puesta{i}", "chest", v(x, y, z), r, 130)
    for n, (p, _) in HUEVOS.items():
        egg(n, n, p, 0.088, 170)

    # ---- raíces zancudas y trapos que le cuelgan de la cadera
    skirt = []
    for i in range(15):
        a = math.tau * (i + 0.5) / 15
        if math.cos(a) > 0.80:
            continue
        p0 = v(0.24 * math.sin(a), 0.09 - 0.20 * math.cos(a), 0.99)
        p1 = v(0.40 * math.sin(a), 0.09 - 0.34 * math.cos(a), 0.78)
        p2 = v(0.43 * math.sin(a), 0.09 - 0.37 * math.cos(a), rng.uniform(0.30, 0.50))
        skirt.append(U.raiz(f"zanco{i}", [p0, p1, p2], 0.034, 0.006, "hips", wob=0.022, n=4, seed=i))
        skirt.append(U.cuelga(f"fleco{i}", p1, rng.uniform(0.22, 0.40), "hips", "alga", 0.030, 0.02, i))
    c.sheet(skirt)

    def apron(name, y, w, top, bottom, seed):
        c.sheet(sdf.cloth(name, lambda u, k: ((u - 0.5) * 2 * w * (1 + 0.35 * k), y + (y - 0.08) * 0.35 * k + 0.012 * math.sin(u * 19 + seed),
                                              top - (top - bottom) * k), 14, 10, lambda p, u, k: {"hips": 1.0}, "trapo", ragged=0.4, seed=seed, holes=0.1))
    apron("delantal", -0.17, 0.16, 0.95, 0.36, 3)
    apron("faldon", 0.33, 0.20, 0.96, 0.42, 6)
    belt = [(0.275 * math.sin(a), 0.07 - 0.23 * math.cos(a), 0.945 + 0.02 * math.sin(a * 3)) for a in np.linspace(0, math.tau, 21)[:-1]]
    c.sheet(sdf.tube("faja", belt, 0.030, "hips", "madera", seg=5, closed=True))
    charms = []
    for i, x in enumerate((-0.19, -0.07, 0.09, 0.20)):
        y = 0.07 - 0.23 * math.sqrt(max(0, 1 - (x / 0.275) ** 2)) - 0.02
        charms.append(U.cuelga(f"cordel{i}", (x, y, 0.94), 0.09, "hips", "trapo", 0.008, 0.004, i))
        charms.append(sdf.shard(f"amuleto{i}", (x, y - 0.01, 0.87), (x * 1.05, y - 0.03, 0.75), 0.030, "hips", "mascara", seg=5, seed=i))
    c.sheet(charms)
    for i, (x, y, z, r, bone) in enumerate(((0.36, 0.06, 1.56, 0.075, "upperarm.l"), (-0.33, 0.09, 1.55, 0.06, "upperarm.r"), (-0.27, 0.18, 1.62, 0.05, "chest"))):
        U.hongo(c, f"hongo{i}", bone, (x * 0.85, y, z - 0.07), (x, y, z + 0.02), r, "ocre", 140, (0, x * 60, 0))

    # ---- élite: cresta de caparazón sobre la máscara y arcos de mangle que se alzan del nido
    el = []
    for i, a in enumerate(np.linspace(-1.2, 1.2, 7)):
        base = v(0.13 * math.sin(a), -0.34, 1.57 + 0.16 * math.cos(a))
        el.append(U.diente(f"elite:cresta{i}", base, base + (0.20 * math.sin(a), 0.0, 0.11 + 0.14 * math.cos(a)), 0.038, "head", i, "mascara"))
    for x in (-1, 1):
        el.append(U.raiz(f"elite:arco{x}", [(x * 0.30, 0.34, 1.60), (x * 0.66, 0.40, 1.88), (x * 0.56, 0.36, 2.28)], 0.06, 0.006, "chest", "madera", 6, 0.03, 6, x + 2))
        el.append(U.raiz(f"elite:gancho{x}", [(x * 0.64, 0.40, 1.93), (x * 0.82, 0.30, 2.06)], 0.030, 0.004, "chest", "madera", 5, 0.01, 4, x + 5))
    c.sheet(el)
    U.ajustar(c, 10500)

    def clips(rig):
        out = bp.clips(rig, pose, ground=c.ground)
        return mover_sueltos(rig, out)
    c.clips = clips
    return c


def mover_sueltos(rig, out):
    """Huevos que se desprenden y larva que sale volando: corrimientos sobre los clips ya armados."""
    ch = rig.ix["chest"]
    for name, cl in out.items():
        n = cl["n"]
        tracks = {b: np.zeros((n, 3)) for b in list(HUEVOS) + ["larva"]}
        for k in range(n):
            x = k / (n - 1) * cl["len"]
            D, pos = core.pose_of(rig, cl, k)

            def hacia(bone, goal):
                i = rig.ix[bone]
                now = pos[ch] + D[ch] @ (rig.head[i] - rig.head[ch])
                return D[ch].T @ (goal - now)

            def local(bone, off):
                return rig.R[rig.ix[bone]].T @ off
            for j, (egg, (nest, floor)) in enumerate(HUEVOS.items()):
                off = np.zeros(3)
                if name == "summon":
                    fall = float(arc(x, (0, 0), (0.62 + 0.09 * j, 0), (1.0, 1), (1.5, 1)))
                    if x < 1.30:
                        off = hacia(egg, floor) * fall + (0, 0, 0.30 * math.sin(math.pi * fall) * (fall < 1))
                    elif x < 1.5:                     # uno nuevo asoma desde adentro del cuerpo
                        off = (v(0, 0.14, 1.36) - nest) * (1 - float(arc(x, (1.30, 0), (1.48, 1))))
                elif name == "death":
                    fall = float(arc(x, (0, 0), (0.7 + 0.1 * j, 0), (1.35 + 0.1 * j, 1), (1.7, 1)))
                    off = hacia(egg, floor) * fall
                elif name == "hit":
                    off = v(0, 0, 0.05) * math.sin(math.pi * k / (n - 1)) * (1 + j * 0.4)
                tracks[egg][k] = local(egg, off)
            off = np.zeros(3)
            if name == "cast":
                if x < 1.0:
                    off = v(0, -0.02, 0.16) * float(arc(x, (0, 0), (0.75, 1), (1.0, 1)))
                elif x < 1.18:
                    u = (x - 1.0) / 0.18
                    off = v(0, -0.02 - 1.5 * u, 0.16 + 0.25 * u)
                else:                                 # otra larva sube desde el pecho
                    off = v(0, 0.40, -0.02) * (1 - float(arc(x, (1.18, 0), (1.45, 1))))
            elif name == "death":
                off = hacia("larva", v(0.30, -0.70, 0.07)) * float(arc(x, (0, 0), (0.6, 0), (1.3, 1), (1.7, 1)))
            tracks["larva"][k] = local("larva", off)
        for b, p in tracks.items():
            cl["tracks"][b]["p"] = p
    return out


def pose(name, t, x):
    """Lenta y bamboleante: acuna a la larva, se agacha para poner."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    ph = TAU * t
    P.hand["l"], P.hand["r"] = v(0.02, -0.02, 0), v(-0.02, -0.02, 0)
    cuna = dict(l=[0.0, 0.0, 0.0], r=[0.0, 0.0, 0.0])   # sube, abre, estira
    larva = [0.0, 0.0]

    def cradle(sube=0.0, abre=0.0, estira=0.0):
        for k in "lr":
            a = cuna[k]
            a[0] += sube
            a[1] += abre
            a[2] += estira
    if name == "idle":
        b = s(ph)
        P.off = v(0.02 * s(ph), 0, -0.02 + 0.012 * s(2 * ph))
        P.hips = E(0, 0.02 * s(ph), 0.02 * s(ph))
        P.chest = E(0.025 * b, 0.03 * s(ph + 1))
        P.head = E(0.04 * s(ph + 2), 0.14 * s(ph - 0.7), 0.10 * s(ph))
        P.hand["l"] = v(0.02, -0.02, 0.015 * s(ph - 1))
        P.hand["r"] = v(-0.02, -0.02, 0.015 * s(ph - 2))
        cuna["l"][0], cuna["r"][0] = 0.08 * s(ph), -0.08 * s(ph)     # mece
        larva = [0.10 * s(ph), 0.12 * s(2 * ph)]
    elif name in ("walk", "run"):
        fast = name == "run"
        amp, duty = (0.23, 0.48) if fast else (0.16, 0.66)
        ly, lz = bp.step(t, duty, amp, 0.13 if fast else 0.08)
        ry, rz = bp.step(t + 0.5, duty, amp, 0.13 if fast else 0.08)
        P.foot["l"], P.foot["r"] = v(0, ly, lz), v(0, ry, rz)
        P.off = v(0.08 * s(ph), 0, -0.06 + 0.035 * abs(s(ph)))
        P.hips = E(0, 0.08 * s(ph), 0.09 * s(ph))
        P.spine = E(0.12 if fast else 0.04, 0, -0.05 * s(ph))
        P.chest = E(0.08 if fast else 0.02, -0.10 * s(ph), -0.05 * s(ph))
        P.head = E(-0.10 if fast else 0.0, 0.08 * s(ph), 0.0)
        P.hand["l"] = v(0.04, -0.16 * s(ph) - (0.08 if fast else 0), 0.06 * abs(s(ph)))
        P.hand["r"] = v(-0.04, 0.16 * s(ph) - (0.08 if fast else 0), 0.06 * abs(s(ph)))
        cradle(sube=0.10 * s(2 * ph))
        larva = [0.15 * s(2 * ph), 0.1 * s(ph)]
    elif name == "summon":  # se agacha, aprieta las manos contra el piso y se sacude los huevos
        k = arc(x, (0, 0), (0.6, 0.8), (0.95, 1), (1.22, 1), (1.5, 0))
        sh = s(x * 38) * arc(x, (0, 0), (0.4, 0), (0.75, 1), (1.05, 0.4), (1.2, 0))
        P.off = v(0.02 * sh, 0.06 * k, -0.28 * k)
        P.spine = E(0.26 * k, 0, 0.05 * sh)
        P.chest = E(0.22 * k, 0.10 * sh, 0.08 * sh)
        P.head = E(-0.30 * k, 0, 0.1 * sh)
        P.hand["l"] = v(0.02, -0.02, 0) + k * v(0.12, -0.20, -0.02)
        P.hand["r"] = v(-0.02, -0.02, 0) + k * v(-0.12, -0.20, -0.02)
        cradle(sube=-0.15 * k, estira=-0.2 * k)
    elif name == "cast":  # alza la larva con los brazos chicos y la arroja
        a, g = U.golpe(x)
        P.spine = E(-0.10 * a + 0.22 * g)
        P.chest = E(-0.16 * a + 0.20 * g, -0.12 * a + 0.08 * g)
        P.head = E(0.12 * a - 0.20 * g)
        P.off = v(0, 0.07 * a - 0.12 * g, -0.04 * a - 0.06 * g)
        cradle(sube=0.55 * a + 0.25 * g, estira=-0.25 * a + 1.0 * g, abre=0.6 * g)
        P.hand["l"] = v(0.02, -0.02, 0) + a * v(0.14, 0.06, 0.30) + g * v(0.14, 0.14, 0.16)
        P.hand["r"] = v(-0.02, -0.02, 0) + a * v(-0.14, 0.06, 0.30) + g * v(-0.14, 0.14, 0.16)
        larva = [-0.4 * a, 1.4 * g]
    elif name == "cast_big":  # levanta las dos manazas y las hunde en el barro
        a, g = U.golpe(x)
        P.hand["l"] = v(0.02, -0.02, 0) + a * v(0.04, -0.06, 0.92) + g * v(-0.14, -0.40, 0.02)
        P.hand["r"] = v(-0.02, -0.02, 0) + a * v(-0.04, -0.06, 0.92) + g * v(0.14, -0.40, 0.02)
        P.spine = E(-0.18 * a + 0.30 * g)
        P.chest = E(-0.16 * a + 0.22 * g)
        P.head = E(-0.22 * a - 0.10 * g)
        P.off = v(0, 0.05 * a - 0.08 * g, -0.20 * g)
        cradle(abre=0.2 * a)
    elif name in ("attack_a", "attack_b", "attack_c"):  # manotazo de costado / de las dos manos
        a, g = U.golpe(x)
        P.hand["r"] = v(-0.02, -0.02, 0) + a * v(-0.30, 0.20, 0.55) + g * v(0.48, -0.50, 0.30)
        P.hand["l"] = v(0.02, -0.02, 0) + (a * v(0.30, 0.20, 0.55) + g * v(-0.48, -0.50, 0.30) if name == "attack_b" else a * v(0.10, -0.10, 0.10))
        yaw = 0.0 if name == "attack_b" else -0.45 * a + 0.45 * g
        P.chest = E(-0.10 * a + 0.20 * g, yaw)
        P.spine = E(-0.08 * a + 0.18 * g)
        P.off = v(0, 0.06 * a - 0.13 * g, -0.08 * g)
        cradle(estira=-0.2 * a)
    elif name == "taunt":  # se golpea el pecho y chilla
        k = arc(t, (0, 0), (0.2, 1), (0.8, 1), (1, 0))
        bang = max(0.0, s(bp.TAU * 3 * t)) * k
        P.hand["l"] = v(0.02, -0.02, 0) + k * v(0.20, -0.16, 0.60) - bang * v(0.30, 0.0, 0.10)
        P.hand["r"] = v(-0.02, -0.02, 0) + k * v(-0.20, -0.16, 0.60) + bang * v(0.30, 0.0, 0.10)
        P.chest = E(-0.16 * k, 0.10 * k * s(ph * 3))
        P.head = E(-0.30 * k, 0, 0.14 * k * s(ph * 4))
        cradle(sube=0.3 * k, abre=0.3 * k)
        larva = [0.3 * k * s(ph * 5), 0.2 * k]
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        P.spine, P.chest = E(-0.10 * k), E(-0.14 * k, 0.18 * k)
        P.head = E(-0.22 * k, -0.2 * k, 0.15 * k)
        P.off = v(0, 0.07 * k, -0.03 * k)
        P.hand["l"] = v(0.02 + 0.10 * k, -0.02, 0.14 * k)
        P.hand["r"] = v(-0.02 - 0.10 * k, -0.02, 0.14 * k)
        cradle(abre=-0.15 * k, estira=-0.2 * k)
    elif name == "stagger":
        k = arc(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0))
        P.spine = E(0.14 * k, 0, 0.14 * k * s(t * 8))
        P.chest = E(0.14 * k, 0.16 * k * s(t * 6))
        P.head = E(0.22 * k, 0.3 * k * s(t * 11))
        P.off = v(0.08 * k * s(t * 7), 0.09 * k, -0.14 * k)
        P.hand["l"] = v(0.02 + 0.14 * k, -0.08 * k, 0.10 * k)
        P.hand["r"] = v(-0.02 - 0.14 * k, -0.08 * k, 0.10 * k)
        P.foot["r"] = v(0, 0.16 * k, 0)
        cradle(abre=0.25 * k)
    elif name == "block":  # se curva y cubre la larva con las manazas
        k = min(1.0, t * 2.2)
        P.off = v(0, 0.02 * k, -0.18 * k)
        P.spine, P.chest, P.head = E(0.10 * k), E(0.10 * k), E(0.15 * k)
        P.hand["l"] = v(0.02, -0.02, 0) + k * v(-0.42, -0.46, 0.34)
        P.hand["r"] = v(-0.02, -0.02, 0) + k * v(0.42, -0.46, 0.44)
        cradle(estira=-0.35 * k)
    elif name == "dodge":
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        P.off = v(0, 0.18 * k, -0.08 * k)
        P.chest = E(-0.16 * k)
        P.foot["l"], P.foot["r"] = v(0, 0.13 * k, 0.09 * k), v(0, 0.20 * k, 0.04 * k)
        cradle(estira=-0.2 * k)
    elif name == "death":  # se derrumba de costado y suelta la puesta
        k = arc(x, (0, 0), (0.6, 1), (1.7, 1))
        f = arc(x, (0, 0), (0.55, 0), (1.25, 1), (1.36, 0.95), (1.5, 1), (1.7, 1))
        P.off = v(0.14 * f, -0.04 * f, -0.36 * k - 0.24 * f)
        P.hips = E(0.20 * f, 0, 0.62 * f)
        P.spine = E(0.20 * k + 0.20 * f, 0.15 * f, 0.30 * f)
        P.chest = E(0.14 * k + 0.16 * f, -0.2 * f, 0.34 * f)
        P.head = E(0.30 * k + 0.1 * f, 0.4 * f, 0.45 * f)
        P.hand["l"] = v(0.02 + 0.20 * f, -0.02 - 0.20 * f, 0.20 * f)
        P.hand["r"] = v(-0.02 + 0.10 * f, -0.02 - 0.34 * f, 0.24 * f)
        P.foot["l"], P.foot["r"] = v(0.10 * f, -0.12 * f, 0), v(-0.02 * f, 0.18 * k, 0)
        cradle(abre=0.7 * f, sube=-0.3 * f)
    elif name == "spawn":  # sube del barro doblada sobre la larva y después abre los brazos
        k = arc(x, (0, 0), (1.0, 0.92), (1.3, 1.02), (1.5, 1), (1.7, 1))
        g = arc(x, (0, 0), (0.85, 0), (1.4, 1), (1.7, 1))
        b = 1 - g
        P.root_off = v(0.015 * s(x * 35) * (1 - min(1, k)), 0, -2.3 * (1 - k))
        P.spine, P.chest, P.head = E(0.30 * b), E(0.24 * b), E(0.40 * b)
        P.hand["l"] = v(0.02, -0.02, 0) + b * v(-0.30, -0.36, 0.30)
        P.hand["r"] = v(-0.02, -0.02, 0) + b * v(0.30, -0.36, 0.36)
        cradle(estira=-0.3 * b)
        # termina en el primer cuadro de idle
        w = arc(x, (0, 0), (1.35, 0), (1.7, 1))
        P.off = v(0, 0, -0.02 * w)
        P.head = E(0.40 * b + 0.04 * s(2) * w, 0.14 * s(-0.7) * w)
        P.hand["l"] = P.hand["l"] + w * v(0, 0, 0.015 * s(-1))
        P.hand["r"] = P.hand["r"] + w * v(0, 0, 0.015 * s(-2))
    loc = dict(larva=E(larva[0], 0, larva[1]))
    for k, sx in (("l", 1), ("r", -1)):
        sube, abre, estira = cuna[k]
        loc[f"cuna_{k}1"] = E(-0.55 * sube - 0.35 * estira, sx * 0.35 * abre, 0)
        loc[f"cuna_{k}2"] = E(-0.30 * sube - 0.20 * estira, sx * (0.25 * abre + 0.35 * estira * 0.6), 0)
    P.local = loc
    return P
