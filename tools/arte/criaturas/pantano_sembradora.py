"""Sembradora de esporas: mujer-hongo alta y fina. Sombrero muy ancho con láminas que brillan, falda de velo de micelio,
brazos larguísimos y bolsa de semillas. cast = saca una semilla de la bolsa y la lanza; cast_big = vuelca el sombrero,
lo sacude y suelta las esporas."""
import math

import numpy as np

import bipedo as bp
import fam_util
import pantano_util as U
import sdf
from bipedo import E, arc, v

J = dict(root=(0, 0, 0), hips=(0, 0.02, 0.99), spine=(0, 0.035, 1.14), chest=(0, 0.02, 1.32), head=(0, -0.02, 1.57))
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperarm.{s}": (x * 0.165, 0.02, 1.45), f"lowerarm.{s}": (x * 0.37, 0.06, 1.17), f"hand.{s}": (x * 0.47, -0.05, 0.86),
              f"handslot.{s}": (x * 0.49, -0.08, 0.77),
              f"upperleg.{s}": (x * 0.085, 0.02, 0.94), f"lowerleg.{s}": (x * 0.095, -0.01, 0.52),
              f"foot.{s}": (x * 0.11, 0.035, 0.085), f"toes.{s}": (x * 0.115, -0.09, 0.025)})
EXTRA = {"sombrero": ("head", (0, -0.01, 1.73), (0, 0.0, 1.98)), "saco": ("hips", (-0.19, -0.03, 1.02), (-0.22, -0.05, 0.84))}


def build(cid="sembradora_esporas"):
    c = U.nueva(cid, emis=4.0)
    c.veil = 0.82
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (-0.15, -0.52, 1.40), (0, 0, 1.15)
    c.mats.update(
        cutis=dict(c="c8c39a", c2="8a9468", c2s=11.0, kind="hide", rough=0.5, bump=0.9, hi=0.8),
        tallo=dict(c="6a5434", c2="3c3a1e", c2s=14.0, kind="bone", rough=0.8, bump=2.0, moss=0.3, moss_c="52661f"),
        sombrero=dict(c="a84426", c2="6e2416", c2s=8.0, kind="hide", rough=0.32, bump=1.4, hi=1.0,
                      patch=[((0.20, -0.14, 1.95), (0.09, 0.09, 0.09), "d8b862"), ((-0.24, 0.10, 1.94), (0.11, 0.11, 0.10), "d8b862"),
                             ((0.08, 0.27, 1.93), (0.08, 0.08, 0.08), "d8b862"), ((-0.06, -0.30, 1.90), (0.06, 0.06, 0.08), "d8b862")]),
        lamina=dict(c="d8ff80", glow=("a8ff30", 0.62)),
        velo=dict(c="d4cca4", c2="8c8a5a", c2s=10.0, kind="cloth", rough=0.85, cav=0.5, hi=0.7, burn_hem=0.02, hem_glow=U.ACIDO),
        cuero=dict(c="5c3a1e", c2="33200f", kind="hide", rough=0.6, bump=1.6))
    H = {k: np.array(x, float) for k, x in J.items()}
    rng = np.random.default_rng(17)

    t = U.soft(c, "torso", 1700, "tallo", voxel=0.0065, k=0.025, blend=0.04, noise=((0.0035, 30, 1),))
    t.ell((0, 0.02, 0.98), (0.105, 0.085, 0.085), bone="hips")
    t.limb([(0, 0.02, 1.01), (0, 0.035, 1.15), (0, 0.025, 1.30)], [0.078, 0.058, 0.085], ["spine", "spine"])
    t.ell((0, 0.012, 1.375), (0.125, 0.088, 0.110), bone="chest")
    t.cap((-0.15, 0.02, 1.44), (0.15, 0.02, 1.44), 0.045, bone="chest")
    t.cap((0, 0.015, 1.45), (0, -0.015, 1.57), 0.043, 0.038, bone="chest", mat="cutis")
    for x in (-1, 1):
        t.ell((x * 0.055, -0.055, 1.37), (0.055, 0.048, 0.055), bone="chest", mat="tallo", k=0.02)
    t.ell((0, -0.095, 1.39), (0.018, 0.03, 0.10), bone="chest", mat="cutis", k=0.012)
    core = U.part(c, "brote", "chest", 90, "acido", 0.0048, 0.004, ((0.005, 40, 3),))
    core.ell((0, -0.105, 1.36), (0.022, 0.020, 0.034))

    # ---- cara lisa y pálida, ojos sin párpados, boca cosida por fibras
    hd = U.part(c, "cara", "head", 800, "cutis", 0.0048, 0.018, ((0.0012, 50, 2),))
    hd.ell((0, -0.035, 1.645), (0.078, 0.080, 0.102), (6, 0, 0))
    hd.cap((0, -0.075, 1.60), (0, -0.088, 1.565), 0.040, 0.012)
    for x in (-1, 1):
        hd.ell((x * 0.032, -0.115, 1.652), (0.024, 0.026, 0.015), (0, -x * 18, 0), sub=True, k=0.008, mat="oscuro")
    hd.box((0, -0.108, 1.597), (0.024, 0.02, 0.0035), round_=0.002, sub=True, k=0.003, mat="oscuro")
    hd.cap((0, -0.015, 1.70), (0, -0.01, 1.78), 0.060, 0.072, mat="tallo")
    for x in (-1, 1):
        U.part(c, f"ojo{x}", "head", 50, "acido", 0.0035, 0.001, ()).ell((x * 0.032, -0.100, 1.652), (0.015, 0.009, 0.008), (0, -x * 18, 0))
    hairs = []
    for i in range(16):
        a = 0.9 + (math.tau - 1.8) * i / 15
        hairs.append(U.cuelga(f"fibra{i}", (0.082 * math.sin(a), -0.02 - 0.082 * math.cos(a), 1.73), rng.uniform(0.16, 0.34), "head", "velo", 0.010, 0.02, i))
    c.sheet(hairs)

    # ---- sombrero: domo ancho de borde caído, láminas luminosas abajo y velo roto colgando del borde
    cap = U.part(c, "sombrero", "sombrero", 2200, "sombrero", 0.0075, 0.02, ((0.004, 22, 5),))
    cap.ell((0, 0.0, 1.815), (0.47, 0.45, 0.165))
    cap.ell((0, 0.0, 1.885), (0.27, 0.26, 0.135), k=0.05)
    cap.ell((0, 0.0, 1.715), (0.445, 0.425, 0.155), sub=True, k=0.012, mat="cutis")
    cap.cap((0, -0.01, 1.74), (0, 0.0, 1.89), 0.075, 0.080, mat="cutis")
    for i, (x, y, z, r) in enumerate(((0.20, -0.14, 1.955, 0.045), (-0.24, 0.10, 1.945, 0.058), (0.08, 0.27, 1.935, 0.040), (-0.06, -0.31, 1.915, 0.028))):
        cap.ell((x, y, z), (r, r, r * 0.45), mat="sombrero", k=0.008)

    def under(rx, a, lift=0.0):
        """punto de la cara de abajo del sombrero."""
        z = 1.715 + 0.155 * math.sqrt(max(0, 1 - rx * rx)) + lift
        return (0.445 * rx * math.sin(a), -0.425 * rx * math.cos(a), z)
    gills = []
    for i in range(34):
        a = math.tau * i / 34
        V, F, edge = [], [], []
        rs = (0.20, 0.45, 0.68, 0.86, 0.97)
        for j, r in enumerate(rs):
            drop = 0.050 * math.sin(math.pi * (j + 0.6) / 5) * (1.0 if i % 2 == 0 else 0.6)
            V += [under(r, a, 0.012), under(r, a, -drop)]
            edge += [0.2, 0.2]
            if j:
                k = 2 * j - 2
                F.append((k, k + 1, k + 3, k + 2))
        gills.append(sdf.Sheet(f"lamina{i}", V, F, [{"sombrero": 1.0}] * len(V), "lamina", smooth_=False, edge=edge))
    c.sheet(gills)
    skirt_edge = []
    for i in range(22):
        a = math.tau * (i + 0.5) / 22
        front = math.cos(a) > 0.7
        p = (0.455 * math.sin(a), -0.435 * math.cos(a), 1.775)
        skirt_edge.append(U.cuelga(f"jiron{i}", p, rng.uniform(0.03, 0.07) if front else rng.uniform(0.10, 0.30), "sombrero", "velo", 0.028 if i % 3 else 0.014, 0.02, i))
    c.sheet(skirt_edge)

    # ---- brazos largos de hifas, manos de dedos finos
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        up = U.part(c, f"brazo_{s}", f"upperarm.{s}", 300, "cutis", 0.0058, 0.015)
        up.cap(a, e, 0.036, 0.022)
        up.ell(a, (0.052, 0.050, 0.052), mat="tallo")
        fo = U.part(c, f"antebrazo_{s}", f"lowerarm.{s}", 340, "cutis", 0.0052, 0.012)
        fo.ell(e, (0.027, 0.027, 0.027), mat="tallo")
        fo.cap(e, h, 0.022, 0.017)
        fo.cap(e + (x * 0.02, 0.015, 0), h + (x * 0.012, 0.01, 0.02), 0.010, 0.008, mat="tallo")
        fam_util.hand(c, f"mano_{s}", f"hand.{s}", h, (x * 0.2, -0.35, -1), (0, -1, 0), "cutis", 460, 1.25, claw=0.03)
        fr = []
        for i in range(6):
            p = e + (h - e) * (i / 8) + (0, 0.015, -0.012)
            fr.append(U.cuelga(f"manga{s}{i}", p, 0.12 + 0.20 * rng.random(), f"lowerarm.{s}", "velo", 0.030, 0.02, i + 3 * (x + 1)))
        c.sheet(fr)
        # pies-raíz
        leg = U.part(c, f"muslo_{s}", f"upperleg.{s}", 200, "tallo", 0.0065, 0.015)
        leg.cap(H[f"upperleg.{s}"], H[f"lowerleg.{s}"], 0.050, 0.034)
        sh = U.part(c, f"canilla_{s}", f"lowerleg.{s}", 200, "tallo", 0.0065, 0.015)
        sh.cap(H[f"lowerleg.{s}"], H[f"foot.{s}"], 0.036, 0.030)
        ft = U.part(c, f"pie_{s}", f"foot.{s}", 260, "tallo", 0.0055, 0.012)
        f_ = H[f"foot.{s}"]
        for k in (-1, 0, 1):
            ft.limb([f_, (f_[0] + k * 0.035, -0.04, 0.032), (f_[0] + k * 0.065, -0.14 + 0.02 * abs(k), 0.016)], [0.032, 0.022, 0.007])
        ft.cap(f_, (f_[0], 0.12, 0.022), 0.028, 0.012)

    # ---- hongos en los hombros y esclavina de micelio
    for i, (x, y, z, r, bone) in enumerate(((0.20, 0.03, 1.50, 0.070, "upperarm.l"), (0.14, 0.08, 1.52, 0.045, "chest"),
                                            (-0.19, 0.05, 1.50, 0.055, "upperarm.r"), (0.02, 0.11, 1.33, 0.050, "chest"),
                                            (0.115, 0.04, 1.10, 0.042, "spine"))):
        U.hongo(c, f"hongo{i}", bone, (x * 0.8, y * 0.8, z - 0.05), (x, y, z + 0.015), r, "ocre", 150, (0, x * 90, 0))

    def ring_sheet(name, rings, weights, nu, nv, arc_=(0, math.tau), ragged=0.3, seed=0, holes=0.0, folds=0.0):
        z = np.array([r[0] for r in rings])
        prm = np.array([r[1:] for r in rings])

        def fn(u, k):
            i = k * (len(rings) - 1)
            a = min(int(i), len(rings) - 2)
            f = i - a
            zz = z[a] + (z[a + 1] - z[a]) * f
            rx, ry, cy = prm[a] + (prm[a + 1] - prm[a]) * f
            th = arc_[0] + (arc_[1] - arc_[0]) * u
            w = folds * min(1, k * 1.6) * (math.sin(th * 9 + seed) + 0.5 * math.sin(th * 17 + 2.3))
            return (math.sin(th) * (rx + w), cy - math.cos(th) * (ry + w), zz)
        c.sheet(sdf.cloth(name, fn, nu, nv, weights, "velo", ragged=ragged, seed=seed, veil=True, holes=holes))

    ring_sheet("esclavina", [(1.515, 0.075, 0.065, 0.01), (1.45, 0.22, 0.12, 0.02), (1.30, 0.24, 0.17, 0.04)],
               lambda p, u, k: {"chest": 1.0}, 36, 6, arc_=(0.6, math.tau - 0.6), ragged=0.6, seed=5, holes=0.2, folds=0.012)

    def skirt_w(p, u, k):
        z, x = p[2], p[0]
        f = float(np.clip((0.98 - z) / 0.30, 0, 0.85))
        low = float(np.clip((0.55 - z) / 0.30, 0, 1))
        l = float(np.clip(0.5 + x / 0.20, 0, 1))
        w = {"hips": 1 - f, "upperleg.l": f * l * (1 - low * 0.6), "upperleg.r": f * (1 - l) * (1 - low * 0.6),
             "lowerleg.l": f * l * low * 0.6, "lowerleg.r": f * (1 - l) * low * 0.6}
        return {n: q for n, q in w.items() if q > 0.001}
    ring_sheet("falda", [(1.06, 0.095, 0.085, 0.02), (0.92, 0.17, 0.14, 0.03), (0.60, 0.22, 0.19, 0.04), (0.30, 0.29, 0.26, 0.05),
                         (0.10, 0.38, 0.36, 0.06)], skirt_w, 44, 14, ragged=0.28, seed=2, holes=0.17, folds=0.020)
    ring_sheet("enagua", [(1.04, 0.085, 0.075, 0.02), (0.80, 0.15, 0.13, 0.03), (0.42, 0.18, 0.16, 0.05)], skirt_w, 28, 8, ragged=0.55, seed=9,
               holes=0.12, folds=0.014)
    belt = [(0.11 * math.sin(a), 0.02 - 0.095 * math.cos(a), 1.04 + 0.012 * math.sin(a * 2)) for a in np.linspace(0, math.tau, 21)[:-1]]
    c.sheet(sdf.tube("cinto", belt, 0.017, "hips", "cuero", seg=5, closed=True))

    # ---- bolsa de semillas en la cadera derecha, con la boca abierta y las semillas encendidas
    bag = U.part(c, "bolsa", "saco", 520, "cuero", 0.0058, 0.025, ((0.004, 28, 6),))
    bag.ell((-0.22, -0.045, 0.875), (0.090, 0.085, 0.100))
    bag.cap((-0.215, -0.045, 0.93), (-0.20, -0.045, 0.99), 0.055, 0.066)
    bag.ell((-0.20, -0.05, 1.005), (0.048, 0.048, 0.045), sub=True, k=0.006, mat="oscuro")
    for i, (dx, dy, dz) in enumerate(((0.0, 0.0, 0.0), (-0.025, -0.02, 0.012), (0.02, 0.018, 0.006), (0.0, -0.028, -0.004))):
        U.part(c, f"semilla{i}", "saco", 50, "acido", 0.0045, 0.003, ()).ell((-0.20 + dx, -0.05 + dy, 0.985 + dz), (0.020, 0.018, 0.026), (20 * i, 30, 0))
    c.sheet(sdf.tube("asa", [(-0.20, -0.045, 0.99), (-0.12, -0.08, 1.04), (-0.08, -0.07, 1.05)], 0.011, ["saco", "saco", "hips"], "cuero", seg=4),
            sdf.tube("bandolera", [(-0.10, -0.075, 1.05), (-0.02, -0.11, 1.22), (0.07, -0.085, 1.40), (0.12, -0.02, 1.49)],
                     0.012, ["hips", "spine", "chest", "chest"], "cuero", seg=4))

    # ---- élite: segundo sombrero de púas sobre el primero y brotes en la espalda
    el = []
    for i in range(9):
        a = math.tau * i / 9
        base = v(0.33 * math.sin(a), -0.31 * math.cos(a), 1.91)
        el.append(U.diente(f"elite:pua{i}", base, base + (0.18 * math.sin(a), -0.17 * math.cos(a), 0.17), 0.040, "sombrero", i, "ocre"))
    for x in (-1, 1):
        for i in range(2):
            el.append(U.raiz(f"elite:brote{x}{i}", [(x * 0.06, 0.08, 1.38 - 0.12 * i), (x * 0.33, 0.24, 1.55 - 0.1 * i), (x * 0.46, 0.20, 1.82 - 0.14 * i)],
                             0.028, 0.008, "chest", "tallo", 5, 0.01, seed=i))
    c.sheet(el)
    for x in (-1, 1):
        for i in range(2):
            U.part(c, f"elite:bulbo{x}{i}", "chest", 110, "lamina", 0.0065, 0.005, ()).ell((x * 0.46, 0.20, 1.84 - 0.14 * i), (0.04, 0.04, 0.05))
    U.ajustar(c, 10400)
    c.clips = lambda rig: bp.clips(rig, pose, ground=c.ground)
    return c


def pose(name, t, x):
    """Camina como quien siembra: pasos largos y lentos, el sombrero se balancea a destiempo."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    ph = TAU * t
    P.hand["l"], P.hand["r"] = v(0.02, -0.02, 0), v(-0.02, -0.02, 0)
    hat_p, hat_y, hat_r = 0.0, 0.0, 0.0
    bag = [0.0, 0.0]
    if name == "idle":
        b = s(ph)
        P.off = v(0.012 * s(ph + 1), 0, -0.012 + 0.008 * b)
        P.spine = E(0.015 * b, 0, 0.02 * s(ph + 1))
        P.chest = E(0.02 * b, 0.05 * s(ph + 2))
        P.head = E(0.02 * s(ph - 1), 0.12 * s(ph), 0.07 * s(ph - 0.5))
        P.hand["l"] = v(0.02, -0.03 + 0.02 * s(ph), 0.025 * s(ph - 1))
        P.hand["r"] = v(-0.02, -0.03 - 0.02 * s(ph), 0.025 * s(ph - 2.4))
        hat_p, hat_r = 0.03 * s(ph - 1.4), 0.04 * s(ph - 0.9)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp, duty = (0.30, 0.42) if fast else (0.20, 0.62)
        ly, lz = bp.step(t, duty, amp, 0.17 if fast else 0.08)
        ry, rz = bp.step(t + 0.5, duty, amp, 0.17 if fast else 0.08)
        P.foot["l"], P.foot["r"] = v(0, ly, lz), v(0, ry, rz)
        P.off = v(0.03 * s(ph), 0, -0.05 + 0.03 * abs(s(ph)))
        P.hips = E(0, 0.10 * s(ph), 0.04 * s(ph))
        P.spine = E(0.16 if fast else 0.05, -0.06 * s(ph))
        P.chest = E(0.10 if fast else 0.02, -0.14 * s(ph))
        P.head = E(-0.16 if fast else -0.02, 0.08 * s(ph))
        P.hand["l"] = v(0.04, (0.20 if fast else 0.02) - 0.14 * s(ph), 0.14 if fast else 0.02)
        P.hand["r"] = v(-0.04, (0.20 if fast else 0.02) + 0.14 * s(ph), 0.14 if fast else 0.02)
        hat_p = (0.08 if fast else 0.02) + 0.05 * s(2 * ph - 1.2)
        hat_r = 0.06 * s(ph - 1.0)
        bag = [0.18 * s(2 * ph), 0.15 * s(ph)]
    elif name == "cast":  # mano a la bolsa, brazo atrás y arriba, latigazo
        take = arc(x, (0, 0), (0.30, 1), (0.42, 1), (0.66, 0), (1.45, 0))
        up = arc(x, (0, 0), (0.34, 0), (0.80, 1), (0.88, 1), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.02, 1), (1.17, 1), (1.45, 0))
        P.hand["r"] = v(-0.02, -0.02, 0) + take * v(0.26, -0.07, 0.12) + up * v(-0.06, 0.20, 0.86) + go * v(0.33, -0.56, 0.52)
        P.wrist["r"] = E(-1.0 * up + 0.3 * go)
        P.hand["l"] = v(0.02, -0.02, 0) + up * v(-0.12, -0.42, 0.45) + go * v(0.10, 0.18, 0.08)
        P.chest = E(-0.10 * up + 0.20 * go, -0.55 * up - 0.12 * take + 0.40 * go)
        P.spine = E(0.05 * take - 0.12 * up + 0.22 * go)
        P.head = E(0.22 * take - 0.08 * go, -0.28 * take + 0.22 * up - 0.15 * go)
        P.off = v(0, 0.05 * up - 0.10 * go, -0.03 * take - 0.06 * go)
        P.foot["l"] = v(0, -0.20 * go, 0)
        hat_p, hat_r = -0.08 * up + 0.14 * go, 0.05 * up
        bag = [0.25 * take, 0]
    elif name == "cast_big":  # se inclina, sacude el sombrero y lo descarga hacia adelante
        k = arc(x, (0, 0), (0.55, 1), (1.22, 1), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.0, 1), (1.18, 1), (1.45, 0))
        sh = s(x * 34) * arc(x, (0, 0), (0.35, 0), (0.75, 1), (1.15, 0.8), (1.45, 0))
        P.spine = E(0.16 * k + 0.22 * go)
        P.chest = E(0.06 * k + 0.16 * go, 0.10 * sh)
        P.head = E(0.30 * k + 0.22 * go - 0.20 * (1 - go) * k, 0.22 * sh, 0.20 * sh)
        hat_p = -0.10 * k + 0.30 * go
        hat_r, hat_y = 0.28 * sh, 0.55 * sh
        P.hand["l"] = v(0.02, -0.02, 0) + k * v(0.22, -0.14, 0.34) + go * v(0.08, 0.14, 0.10)
        P.hand["r"] = v(-0.02, -0.02, 0) + k * v(-0.22, -0.14, 0.34) + go * v(-0.08, 0.14, 0.10)
        P.off = v(0.02 * sh, 0, -0.08 * k - 0.07 * go)
        bag = [0.2 * sh, 0.2 * sh]
    elif name in ("attack_a", "attack_b", "attack_c"):  # arañazo de arriba abajo con una o las dos manos
        a, g = U.golpe(x)
        both = name == "attack_b"
        P.hand["r"] = v(-0.02, -0.02, 0) + a * v(-0.12, 0.12, 0.78) + g * v(0.30, -0.46, 0.30)
        if both:
            P.hand["l"] = v(0.02, -0.02, 0) + a * v(0.12, 0.12, 0.78) + g * v(-0.30, -0.46, 0.30)
        else:
            P.hand["l"] = v(0.02, -0.02, 0) + a * v(0.06, -0.25, 0.35)
        yaw = 0.0 if both else -0.45 * a + 0.45 * g
        P.chest = E(-0.14 * a + 0.24 * g, yaw)
        P.spine = E(-0.10 * a + 0.22 * g)
        P.off = v(0, 0.06 * a - 0.14 * g, -0.08 * g)
        P.foot["l"] = v(0, -0.18 * g, 0)
        hat_p = -0.1 * a + 0.2 * g
    elif name in ("summon", "taunt"):  # gira las manos en alto y el sombrero da vueltas
        k = arc(t, (0, 0), (0.28, 1), (0.76, 1), (1, 0))
        P.hand["l"] = v(0.02, -0.02, 0) + k * v(0.24 + 0.06 * s(ph * 3), -0.14, 0.70)
        P.hand["r"] = v(-0.02, -0.02, 0) + k * v(-0.24 - 0.06 * s(ph * 3), -0.14, 0.70)
        P.chest = E(-0.14 * k, 0.16 * k * s(ph * 2))
        P.head = E(-0.22 * k, 0, 0.14 * k * s(ph * 2))
        P.off = v(0, 0, -0.03 * k)
        hat_y, hat_r = 0.9 * k * s(ph * 2), 0.10 * k * s(ph * 3)
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        P.spine, P.chest = E(-0.14 * k), E(-0.18 * k, 0.25 * k)
        P.head = E(-0.25 * k, -0.2 * k, 0.2 * k)
        P.off = v(0, 0.08 * k, -0.04 * k)
        P.hand["l"] = v(0.02 + 0.16 * k, -0.02, 0.22 * k)
        P.hand["r"] = v(-0.02 - 0.10 * k, -0.02 + 0.06 * k, 0.14 * k)
        hat_p, hat_r = -0.25 * k, 0.18 * k
        bag = [-0.3 * k, 0]
    elif name == "stagger":
        k = arc(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0))
        P.spine = E(0.20 * k, 0, 0.16 * k * s(t * 8))
        P.chest = E(0.16 * k, 0.2 * k * s(t * 7))
        P.head = E(0.28 * k, 0.3 * k * s(t * 11), 0.25 * k * s(t * 9))
        P.off = v(0.06 * k * s(t * 7), 0.09 * k, -0.15 * k)
        P.hand["l"] = v(0.02 + 0.14 * k, -0.06 * k, 0.12 * k)
        P.hand["r"] = v(-0.02 - 0.14 * k, -0.06 * k, 0.12 * k)
        P.foot["r"] = v(0, 0.16 * k, 0)
        hat_p, hat_r = 0.2 * k, 0.3 * k * s(t * 12)
    elif name == "block":  # se agacha bajo el sombrero
        k = min(1.0, t * 2.2)
        P.off = v(0, 0.02 * k, -0.34 * k)
        P.spine, P.chest, P.head = E(0.22 * k), E(0.14 * k), E(0.20 * k)
        hat_p = 0.28 * k
        P.hand["l"] = v(0.02, -0.02, 0) + k * v(-0.36, -0.22, 0.50)
        P.hand["r"] = v(-0.02, -0.02, 0) + k * v(0.36, -0.22, 0.44)
    elif name == "dodge":
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        P.off = v(0, 0.18 * k, -0.08 * k)
        P.chest = E(-0.22 * k)
        P.foot["l"], P.foot["r"] = v(0, 0.14 * k, 0.10 * k), v(0, 0.22 * k, 0.05 * k)
        P.hand["l"] = v(0.02 + 0.22 * k, -0.02 - 0.10 * k, 0.28 * k)
        P.hand["r"] = v(-0.02 - 0.22 * k, -0.02 - 0.10 * k, 0.28 * k)
        hat_p = -0.2 * k
    elif name == "death":  # se marchita: caen las rodillas y el sombrero la tapa
        k = arc(x, (0, 0), (0.6, 1), (1.7, 1))
        f = arc(x, (0, 0), (0.55, 0), (1.25, 1), (1.36, 0.95), (1.5, 1), (1.7, 1))
        P.off = v(0, -0.02 * f, -0.46 * k - 0.30 * f)
        P.hips = E(0.55 * f, 0, 0.18 * f)
        P.spine = E(0.20 * k + 0.45 * f, 0, 0.12 * f)
        P.chest = E(0.18 * k + 0.30 * f)
        P.head = E(0.35 * k + 0.20 * f, 0.25 * f, 0.20 * f)
        P.hand["l"] = v(0.02 + 0.18 * f, -0.02 - 0.22 * f, 0.10 * f)
        P.hand["r"] = v(-0.02 - 0.18 * f, -0.02 - 0.22 * f, 0.10 * f)
        P.foot["l"], P.foot["r"] = v(0.05 * k, -0.05 * k, 0), v(-0.05 * k, 0.18 * k, 0)
        hat_p, hat_r = 0.25 * f, 0.22 * f
        bag = [-0.4 * f, 0]
    elif name == "spawn":  # brota: primero el sombrero cerrado, después el cuerpo se estira
        k = arc(x, (0, 0), (0.95, 0.9), (1.25, 1.03), (1.45, 1), (1.7, 1))
        g = arc(x, (0, 0), (0.8, 0), (1.35, 1), (1.7, 1))
        P.root_off = v(0.01 * s(x * 40) * (1 - k), 0, -2.1 * (1 - k))
        b = 1 - g
        P.spine, P.chest, P.head = E(0.35 * b), E(0.28 * b, 0.5 * b), E(0.45 * b)
        P.hand["l"] = v(0.02, -0.02, 0) + b * v(-0.34, -0.20, 0.40)
        P.hand["r"] = v(-0.02, -0.02, 0) + b * v(0.34, -0.20, 0.40)
        hat_p = 0.25 * b
        hat_y = 2.0 * b
        # al terminar queda en el primer cuadro de idle
        w = arc(x, (0, 0), (1.35, 0), (1.7, 1))
        P.off = v(0.012 * s(1) * w, 0, -0.012 * w)
        P.hand["l"] += w * v(0, -0.01, 0.025 * s(-1))
        P.hand["r"] += w * v(0, -0.01, 0.025 * s(-2.4))
    P.local = dict(sombrero=E(hat_p, hat_y, hat_r), saco=E(bag[0], 0, bag[1]))
    return P
