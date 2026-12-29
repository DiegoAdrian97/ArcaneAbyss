"""Esbirro óseo: esqueleto rearmado con huesos de más. Costillas abiertas, mandíbula colgante, joroba de fémures, un
tercer brazo atrofiado, cuchilla de hueso. Variantes vacío (partes que faltan y flotan), hielo (carámbanos y placas),
pantano (hongos, raíces, barro que chorrea) y piezas de élite."""
import numpy as np

import bipedo as bp
import core
import sdf
from bipedo import E, arc, v

J = dict(root=(0, 0, 0), hips=(0, 0.05, 0.74), spine=(0, 0.09, 0.87), chest=(0, 0.08, 1.02), head=(0, -0.13, 1.17))
J.update({"upperarm.l": (0.20, -0.02, 1.14), "lowerarm.l": (0.31, 0.04, 0.89), "hand.l": (0.35, -0.08, 0.64),
          "handslot.l": (0.355, -0.11, 0.58),
          "upperarm.r": (-0.20, -0.02, 1.14), "lowerarm.r": (-0.31, 0.04, 0.89), "hand.r": (-0.35, -0.10, 0.65),
          "handslot.r": (-0.355, -0.13, 0.59)})
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperleg.{s}": (x * 0.11, 0.05, 0.70), f"lowerleg.{s}": (x * 0.155, -0.10, 0.40),
              f"foot.{s}": (x * 0.175, 0.07, 0.085), f"toes.{s}": (x * 0.18, -0.09, 0.025)})
EXTRA = {"jaw": ("head", (0, -0.19, 1.19), (0, -0.30, 1.08)),
         "sobra": ("chest", (-0.07, 0.17, 1.08), (-0.24, 0.30, 0.98)),
         "sobra2": ("sobra", (-0.24, 0.30, 0.98), (-0.27, 0.19, 0.80))}


def build(cid="esbirro_rearmado"):
    c = core.Creature(cid, tex=1024, emis=5.0)
    c.propio, c.outward = True, True
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -0.36, 1.18), (0, 0, 0.9)
    H = {k: np.array(x, float) for k, x in J.items()}

    def mats(bone, bone2, eye, rag):
        return dict(
            bone=dict(c=bone, c2=bone2, kind="bone", rough=0.68, cav=0.75, hi=0.75, bump=1.6),
            old=dict(c=bone2, c2="6a5236", c2s=9.0, kind="bone", rough=0.8, cav=0.9, bump=2.0),
            dark=dict(c="241a14", kind="bone"),
            sinew=dict(c="4a1c18", c2="241012", kind="hide", rough=0.45, bump=1.5),
            rag=dict(c=rag, kind="cloth", rough=0.95, burn_hem=0.03),
            iron=dict(c="4a4640", kind="metal", rough=0.45, metal=0.85, rusty=0.8, rust="6a3a20"),
            eye=dict(c=eye, glow=(eye, 1.0)))
    c.mats = mats("ddcfa6", "a48c64", "5dffb0", "4a2a22")
    c.mats.update(
        void=dict(c="2a1248", c2="140824", c2s=10.0, rough=0.25, hi=1.0, crack_glow=("b45cff", 9.0, 0.09, 0.3)),
        vglow=dict(c="c070ff", glow=("b050ff", 1.0)))
    c.mats.update(
        ice=dict(c="bfe6f2", c2="5d9cc4", c2s=9.0, rough=0.16, hi=1.0, cav=0.5, bump=0.6, crack_glow=("7fe8ff", 7.0, 0.05, 0.0)),
        fungus=dict(c="b9a23a", c2="6b7a1e", c2s=14.0, rough=0.55, hi=0.9, bump=1.5),
        gill=dict(c="b8ff5a", glow=("a8f040", 0.85)),
        root=dict(c="3a2c1e", c2="4b5433", kind="bone", rough=0.95, bump=2.0),
        mud=dict(c="241d12", c2="3c3a1c", kind="hide", rough=0.18, hi=0.6))
    c.variantes = dict(
        vacio=dict(mats=mats("8e86a8", "4a3f66", "d060ff", "1c1230"), muestra=["vacio"], oculta=["quita"]),
        hielo=dict(mats=mats("c4d6e2", "6f8aa6", "46dcff", "1e3246"), muestra=["hielo"], tex=704),
        pantano=dict(mats=mats("9a9560", "55572c", "c4ff3a", "26301a"), muestra=["pantano"], tex=704))
    c.apagados = ["vacio", "hielo", "pantano", "elite"]

    def part(name, bone, tris, mat="bone", voxel=0.0055, k=0.01, noise=((0.0025, 45, 1),)):
        return c.body(name, voxel, tris, mat, bone=bone, rigid=bone, k=k, noise=noise)

    # ---- columna encorvada: vértebras con apófisis, sube en joroba y baja al cuello
    path = ((0, 0.06, 0.76), (0, 0.11, 0.86), (0, 0.155, 0.96), (0, 0.175, 1.06), (0, 0.15, 1.15), (0, 0.06, 1.19), (0, -0.05, 1.18), (0, -0.12, 1.18))
    P = np.array(path)
    for bone, lo, hi, n in (("hips", 0, 1, 2), ("spine", 1, 2, 3), ("chest", 2, 7, 9)):
        sp = part(f"columna_{bone}", bone, 420 if bone == "chest" else 180)
        for i in range(n):
            u = lo + (hi - lo) * (i + 0.5) / n
            a = P[int(u)] + (P[min(int(u) + 1, len(P) - 1)] - P[int(u)]) * (u - int(u))
            sp.ell(a, (0.036, 0.034, 0.022))
            out = np.array((0, 0.075, 0.028 if a[1] > 0.1 else 0.07))
            sp.cap(a, a + out, 0.015, 0.003)
            sp.cap(a + (-0.052, 0, 0), a + (0.052, 0, 0), 0.008, 0.008)
    # ---- costillas abiertas como una trampa: salen de la espalda y no se cierran adelante
    for x, side in ((1, "l"), (-1, "r")):
        name = "costillas_l" if x > 0 else "quita:costillas_r"
        rb = part(name, "chest", 800, k=0.008)
        for i, (z, y, w, spread) in enumerate(((1.13, 0.15, 0.13, 0.00), (1.07, 0.17, 0.17, 0.035), (1.00, 0.165, 0.18, 0.06), (0.93, 0.14, 0.15, 0.05))):
            rb.limb([(x * 0.02, y, z), (x * w, y - 0.06, z - 0.01), (x * (w + spread), -0.06, z - 0.05),
                     (x * (w * 0.75 + spread * 1.9), -0.17 - spread, z - 0.035 + 0.02 * i)], [0.019, 0.017, 0.014, 0.003])
    st = part("esternon", "chest", 130, "old")
    st.cap((0.02, -0.10, 1.08), (0.05, -0.08, 0.95), 0.022, 0.009)
    pv = part("pelvis", "hips", 420, k=0.02)
    pv.ell((0, 0.05, 0.75), (0.10, 0.065, 0.062))
    for x in (-1, 1):
        pv.ell((x * 0.095, 0.06, 0.79), (0.062, 0.028, 0.082), (0, x * 34, 0))
        pv.ell((x * 0.052, -0.005, 0.735), (0.028, 0.05, 0.028), sub=True, k=0.006, mat="dark")
    heart = part("brasa", "chest", 140, "eye", 0.005)
    heart.ell((0.02, 0.03, 1.03), (0.035, 0.038, 0.045))
    heart.cap((0.02, 0.03, 1.03), (0, 0.14, 1.06), 0.010, 0.008)
    # ---- calavera ladeada y adelantada, mandíbula suelta
    hd = part("craneo", "head", 1050, k=0.014, voxel=0.005)
    t = 0.022
    hd.cap((0, -0.11, 1.175), (t, -0.19, 1.215), 0.022, 0.030)
    hd.ell((t, -0.215, 1.265), (0.092, 0.110, 0.088), (14, 12, 0))
    hd.ell((t, -0.285, 1.215), (0.060, 0.052, 0.044), (10, 12, 0))
    for x, r in ((-1, 0.031), (1, 0.023)):
        hd.ell((t + x * 0.037, -0.318, 1.256 - x * 0.008), (r, 0.042, r), sub=True, k=0.005, mat="dark")
    hd.cap((t, -0.33, 1.232), (t, -0.335, 1.205), 0.004, 0.011, sub=True, k=0.002, mat="dark")
    hd.box((t - 0.02, -0.20, 1.345), (0.004, 0.09, 0.02), (14, 24, 8), round_=0.002, sub=True, k=0.002, mat="dark")
    jw = part("mandibula", "jaw", 340, "old", 0.0045)
    jw.limb([(t - 0.072, -0.20, 1.215), (t - 0.050, -0.27, 1.115), (t - 0.004, -0.325, 1.095), (t + 0.044, -0.275, 1.118),
             (t + 0.070, -0.195, 1.22)], [0.012, 0.015, 0.018, 0.015, 0.012])
    ey = part("ojos", "head", 80, "eye", 0.003, 0.001, ())
    ey.ell((t - 0.037, -0.295, 1.263), (0.015, 0.009, 0.014))
    ey.ell((t + 0.037, -0.295, 1.247), (0.009, 0.007, 0.008))
    teeth = []
    for i in range(6):
        x = t - 0.038 + i * 0.0152
        y = -0.325 + abs(i - 2.5) * 0.007
        teeth.append(sdf.shard(f"ds{i}", (x, y, 1.190), (x, y - 0.006, 1.158 - (i % 3) * 0.007), 0.0065, "head", "bone", seed=i))
        teeth.append(sdf.shard(f"di{i}", (x, y + 0.004, 1.103), (x, y - 0.004, 1.135 + (i % 2) * 0.01), 0.0060, "jaw", "old", seed=i + 9))
    c.sheet(teeth)
    # ---- lo que le sobra: media calavera en el hombro, fémures cruzados en la joroba, tercer brazo
    sk = part("media_calavera", "chest", 420, "old", 0.005, 0.012)
    sk.ell((-0.17, 0.08, 1.21), (0.062, 0.066, 0.058), (0, -30, 25))
    sk.ell((-0.20, 0.02, 1.215), (0.021, 0.035, 0.021), sub=True, k=0.004, mat="dark")
    sk.ell((-0.145, 0.028, 1.19), (0.014, 0.03, 0.014), sub=True, k=0.004, mat="dark")
    sk.box((-0.10, 0.06, 1.17), (0.06, 0.09, 0.08), (0, -35, 0), sub=True, k=0.006, mat="dark")
    hump = part("joroba", "chest", 520, "old")
    for a, b in (((-0.15, 0.20, 0.92), (0.14, 0.17, 1.40)), ((0.17, 0.19, 0.98), (-0.07, 0.24, 1.35))):
        hump.cap(a, b, 0.019, 0.017)
        for p in (a, b):
            for d in (-0.018, 0.018):
                hump.ell((p[0] + d, p[1], p[2]), (0.026, 0.024, 0.024))
    a1 = part("sobra_a", "sobra", 190, "old")
    a1.limb([EXTRA["sobra"][1], EXTRA["sobra"][2]], [0.016, 0.022])
    a2 = part("sobra_b", "sobra2", 320, "old", 0.0045)
    a2.limb([EXTRA["sobra2"][1], EXTRA["sobra2"][2]], [0.018, 0.009])
    for k in (-1, 0, 1):
        a2.limb([(-0.27, 0.19, 0.80), (-0.27 + k * 0.035, 0.15, 0.73), (-0.27 + k * 0.035, 0.09, 0.71)], [0.011, 0.008, 0.002])
    # ---- brazos y piernas: cada hueso suelto, con nudos en las puntas
    def long_bone(name, bone, a, b, r, mat="bone", tris=240, twin=False):
        p = part(name, bone, tris, mat, 0.005, 0.014)
        d = (b - a) / np.linalg.norm(b - a)
        a, b = a + d * 0.014, b - d * 0.014
        for off in ((-0.014, 0.014) if twin else (0,)):
            p.limb([a + (0, off, 0), (a + b) / 2 + (0, off * 1.5, 0), b + (0, off, 0)], [r, r * 0.62, r * 0.9])
        p.ell(a, (r * 1.45, r * 1.3, r * 1.3))
        p.ell(b, (r * 1.35, r * 1.2, r * 1.2))
        return p
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        long_bone(f"humero_{s}", f"upperarm.{s}", a, e, 0.026)
        pre = "quita:" if x > 0 else ""
        long_bone(f"{pre}antebrazo_{s}", f"lowerarm.{s}", e, h, 0.020, twin=True, tris=300)
        hand = part(f"{pre}mano_{s}", f"hand.{s}", 380, "bone", 0.0045, 0.006)
        hand.ell(h + (0, -0.005, -0.015), (0.033, 0.028, 0.030))
        for k in range(3 if x > 0 else 2):
            base = h + ((k - 1) * 0.028, -0.01, -0.03)
            hand.limb([h, base, base + ((k - 1) * 0.012, -0.045, -0.04), base + ((k - 1) * 0.016, -0.05, -0.10)], [0.016, 0.013, 0.009, 0.002])
        hp, kn, an = H[f"upperleg.{s}"], H[f"lowerleg.{s}"], H[f"foot.{s}"]
        long_bone(f"femur_{s}", f"upperleg.{s}", hp, kn, 0.030, tris=260)
        long_bone(f"tibia_{s}", f"lowerleg.{s}", kn, an, 0.024, twin=x < 0, tris=280)
        cap = part(f"rotula_{s}", f"lowerleg.{s}", 90, "old")
        cap.ell(kn + (0, -0.04, 0.005), (0.028, 0.018, 0.036))
        ft = part(f"pie_{s}", f"foot.{s}", 260, "bone", 0.005, 0.01)
        for k in (-1, 0, 1):
            ft.limb([an, (an[0] + k * 0.028, 0.0, 0.035), (an[0] + k * 0.048, -0.11, 0.019)], [0.022, 0.016, 0.006])
        ft.cap(an, (an[0], 0.13, 0.026), 0.024, 0.013)
    # ---- arma: un omóplato afilado sobre un fémur, en la derecha
    h = H["hand.r"]
    haft = part("mango", "hand.r", 200, "old")
    haft.cap(h + (0, 0.09, 0.01), h + (0, -0.20, -0.02), 0.020, 0.024)
    haft.ell(h + (0, 0.10, 0.01), (0.033, 0.033, 0.033))
    bl = part("cuchilla", "hand.r", 650, "bone", 0.0045, 0.004, ((0.0025, 45, 6),))
    x0 = h[0]
    bl.box((x0, -0.40, 0.66), (0.012, 0.20, 0.085), (-8, 0, 0), round_=0.008, chisel=5)
    bl.box((x0, -0.62, 0.71), (0.010, 0.09, 0.055), (24, 0, 0), round_=0.005, chisel=5)
    bl.cap((x0, -0.62, 0.75), (x0, -0.73, 0.84), 0.022, 0.002)
    for y, z, r in ((-0.34, 0.575, 0.040), (-0.50, 0.565, 0.032), (-0.56, 0.76, 0.022)):
        bl.ell((x0, y, z), (0.04, r, r * 0.85), sub=True, k=0.003)
    bl.ell((x0, -0.42, 0.67), (0.035, 0.030, 0.022), sub=True, k=0.003, mat="dark")
    # ---- tendones y trapos
    tendons = []
    for i, (bone, a, b) in enumerate((("chest", (0.02, 0.14, 1.12), (-0.17, 0.09, 1.19)), ("chest", (-0.05, 0.17, 1.00), (0.10, 0.20, 1.24)),
                                      ("lowerarm.r", (-0.31, 0.05, 0.89), (-0.35, -0.07, 0.68)), ("upperleg.l", (0.11, 0.06, 0.69), (0.155, -0.08, 0.43)),
                                      ("lowerleg.r", (-0.155, -0.08, 0.40), (-0.18, 0.05, 0.12)), ("head", (0.01, -0.12, 1.20), (-0.04, -0.21, 1.20)))):
        a, b = np.array(a, float), np.array(b, float)
        tendons.append(sdf.tube(f"t{i}", [a, (a * 2 + b) / 3 + (0.024, 0.018, -0.01), (a + b * 2) / 3 - (0.02, 0.01, 0.01), b],
                                [0.009, 0.005, 0.006, 0.009], bone, "sinew", seg=4))
    c.sheet(tendons)
    for name, x, w in (("trapo_f", 0.0, 0.085), ("trapo_b", -0.02, 0.10)):
        y = -0.035 if name == "trapo_f" else 0.135
        c.sheet(sdf.cloth(name, lambda u, k, x=x, w=w, y=y: (x + (u - 0.5) * 2 * w * (1 + k * 0.3), y + (y - 0.05) * k * 0.5 + 0.01 * np.sin(u * 17),
                                                             0.76 - k * 0.34), 10, 8, lambda p, u, k: {"hips": 1.0}, "rag", ragged=0.55, seed=len(name), holes=0.12))

    # ---- vacío: lo que falta (antebrazo izquierdo y costillas derechas) flota corrido, con esquirlas y un corazón negro
    fa = part("vacio:ante", "lowerarm.l", 360, "bone")
    e, h = H["lowerarm.l"], H["hand.l"]
    for a, b, off in ((0.08, 0.36, (0.07, -0.02, 0.01)), (0.50, 0.72, (0.11, 0.035, -0.01)), (0.82, 0.96, (0.06, -0.04, 0.0))):
        fa.cap(e + (h - e) * a + off, e + (h - e) * b + off, 0.022, 0.017)
    fh = part("vacio:mano", "hand.l", 300, "old", 0.0045, 0.005)
    for k in range(4):
        base = h + (0.055 + 0.022 * k, -0.03 - 0.02 * (k % 2), -0.03 - 0.035 * k)
        fh.limb([base, base + (0.012, -0.03, -0.045)], [0.014, 0.003])
    rr = part("vacio:costillas", "chest", 520, "old")
    for i, z in enumerate((1.15, 1.05, 0.95)):
        rr.limb([(-0.17 - 0.03 * i, 0.06, z + 0.02), (-0.27 - 0.02 * i, -0.04, z), (-0.22, -0.14, z - 0.01)], [0.014, 0.012, 0.003])
        rr.limb([(-0.05, 0.14, z), (-0.11, 0.11, z - 0.005)], [0.018, 0.010])
    core_ = part("vacio:pozo", "chest", 200, "vglow", 0.005)
    core_.ell((-0.09, -0.01, 1.02), (0.040, 0.040, 0.050))
    shards = []
    rng = np.random.default_rng(5)
    for i in range(12):
        side = -1 if i < 8 else 1
        bone = "chest" if i < 8 else "lowerarm.l"
        p = np.array((-0.15, -0.02, 1.03)) + rng.uniform((-0.13, -0.10, -0.10), (0.05, 0.10, 0.19)) if side < 0 else \
            (e + h) / 2 + rng.uniform((-0.02, -0.08, -0.12), (0.13, 0.06, 0.12))
        d = rng.uniform(-1, 1, 3) + (0, 0, 1.4)
        shards.append(sdf.shard(f"vacio:esq{i}", p, p + d / np.linalg.norm(d) * rng.uniform(0.05, 0.11), 0.018, bone, "void", seed=i))
    c.sheet(shards)

    # ---- hielo: la joroba cristalizada, carámbanos en costillas, mandíbula y codos, escarcha en el cráneo
    rng = np.random.default_rng(13)
    ice = []

    def spikes(bone, base, direction, n, length, r, spread):
        for _ in range(n):
            d = np.array(direction, float) + rng.uniform(-0.3, 0.3, 3)
            a = np.array(base, float) + rng.uniform(-spread, spread, 3)
            ice.append(sdf.shard(f"hielo:p{len(ice)}", a - d * 0.02, a + d / np.linalg.norm(d) * length * rng.uniform(0.55, 1.15),
                                 r * rng.uniform(0.7, 1.2), bone, "ice", seg=5, seed=len(ice)))
    spikes("chest", (-0.05, 0.22, 1.24), (-0.35, 0.6, 1), 8, 0.28, 0.045, 0.07)
    spikes("chest", (0.09, 0.21, 1.10), (0.6, 0.8, 0.5), 5, 0.20, 0.035, 0.05)
    spikes("head", (t, -0.19, 1.34), (0, 0.35, 1), 5, 0.14, 0.022, 0.05)
    for x in (-1, 1):
        spikes("chest", (x * 0.19, -0.02, 0.97), (x * 0.15, 0, -1), 4, 0.13, 0.017, 0.035)
    spikes("jaw", (t, -0.30, 1.085), (0, -0.05, -1), 5, 0.10, 0.012, 0.035)
    for side, sx in (("l", 1), ("r", -1)):
        e_ = H[f"lowerarm.{side}"]
        spikes(f"lowerarm.{side}", e_ + (sx * 0.02, 0.03, 0), (sx * 0.5, 0.7, -0.4), 3, 0.15, 0.025, 0.02)
        spikes(f"lowerleg.{side}", H[f"lowerleg.{side}"] + (sx * 0.03, 0.01, -0.06), (sx, 0.3, 0.3), 2, 0.10, 0.020, 0.02)
    spikes("hand.r", (H["hand.r"][0], -0.55, 0.64), (0, -0.2, -1), 4, 0.12, 0.020, 0.06)
    c.sheet(ice)
    for name, bone, at, half, rot in (("placa_h", "upperarm.l", (0.245, 0.0, 1.17), (0.055, 0.06, 0.03), (0, 30, 10)),
                                      ("placa_j", "chest", (0.0, 0.215, 1.02), (0.09, 0.025, 0.10), (-12, 0, 8))):
        p = part(f"hielo:{name}", bone, 170, "ice", 0.006, noise=((0.006, 24, 2),))
        p.box(at, half, rot, round_=0.012, chisel=10, seed=len(name))

    # ---- pantano: hongos en el cráneo y la joroba, raíces que lo atan, barro que chorrea
    for i, (x, y, z, r, bone) in enumerate(((0.07, -0.19, 1.37, 0.055, "head"), (-0.12, 0.21, 1.30, 0.085, "chest"),
                                            (0.11, 0.23, 1.17, 0.062, "chest"), (-0.04, 0.26, 1.02, 0.048, "spine"),
                                            (0.24, -0.01, 1.22, 0.045, "upperarm.l"))):
        stem = part(f"pantano:tallo{i}", bone, 60, "root", 0.006)
        stem.cap((x * 0.85, y * 0.85, z - 0.07), (x, y, z + 0.02), r * 0.32, r * 0.22)
        cap = part(f"pantano:sombrero{i}", bone, 150, "fungus", 0.0055, noise=((0.005, 34, 3),))
        cap.ell((x, y, z + 0.04), (r, r * 1.05, r * 0.5), (rng.uniform(-18, 18), x * 90, 0))
        cap.ell((x, y, z + 0.012), (r * 0.8, r * 0.85, r * 0.32), (0, x * 90, 0), sub=True, k=0.004, mat="gill")
    roots = []
    for bone, a, b, r in (("upperarm.r", H["upperarm.r"], H["lowerarm.r"], 0.052), ("lowerarm.l", H["lowerarm.l"], H["hand.l"], 0.045),
                          ("upperleg.l", H["upperleg.l"], H["lowerleg.l"], 0.050), ("lowerleg.r", H["lowerleg.r"], H["foot.r"], 0.040),
                          ("chest", np.array((-0.16, 0.10, 0.94)), np.array((0.16, 0.13, 1.19)), 0.060)):
        d = (b - a) / np.linalg.norm(b - a)
        u = np.cross(d, (1, 0.1, 0.2))
        u /= np.linalg.norm(u)
        w = np.cross(d, u)
        pts = [a + (b - a) * q + (u * np.cos(q * 14 + len(roots)) + w * np.sin(q * 14 + len(roots))) * r for q in np.linspace(0.05, 0.95, 16)]
        roots.append(sdf.tube(f"pantano:raiz{len(roots)}", pts, list(np.linspace(0.011, 0.004, 16)), bone, "root", seg=4))
    for i, (bone, x, y, z) in enumerate((("chest", -0.17, -0.04, 1.02), ("chest", 0.18, -0.03, 0.99), ("chest", -0.06, -0.12, 0.97),
                                         ("jaw", t - 0.03, -0.31, 1.10), ("jaw", t + 0.04, -0.27, 1.11), ("lowerarm.r", -0.31, 0.04, 0.87),
                                         ("lowerarm.l", 0.32, 0.01, 0.83), ("hips", 0.12, 0.07, 0.73), ("hips", -0.10, 0.02, 0.73),
                                         ("hand.r", -0.35, -0.50, 0.60), ("hand.r", -0.35, -0.38, 0.58), ("head", t + 0.08, -0.22, 1.24))):
        L = rng.uniform(0.07, 0.17)
        roots.append(sdf.tube(f"pantano:barro{i}", [(x, y, z), (x * 1.03, y, z - L * 0.4), (x * 1.03, y, z - L * 0.75), (x * 1.03, y, z - L)],
                              [0.015, 0.007, 0.004, 0.011], bone, "mud", seg=4))
    c.sheet(roots)

    # ---- élite: cornamenta de costillas, púas en la columna, hombrera de cráneos
    horns = part("elite:cuernos", "head", 420, "old", 0.0045, 0.008)
    for x in (-1, 1):
        horns.limb([(t + x * 0.06, -0.20, 1.31), (t + x * 0.17, -0.17, 1.39), (t + x * 0.20, -0.22, 1.50), (t + x * 0.14, -0.30, 1.55)],
                   [0.024, 0.018, 0.012, 0.002])
        horns.limb([(t + x * 0.17, -0.17, 1.39), (t + x * 0.27, -0.14, 1.44)], [0.013, 0.002])
    quills = part("elite:puas", "chest", 420, "bone", 0.0045, 0.006)
    for i, (y, z, h_) in enumerate(((0.20, 0.99, 0.15), (0.22, 1.08, 0.20), (0.21, 1.16, 0.22), (0.12, 1.21, 0.18))):
        for x in (-1, 1):
            quills.cap((x * 0.045, y, z), (x * (0.09 + i * 0.015), y + h_ * 0.7, z + h_), 0.019, 0.002)
    pa = part("elite:hombrera", "upperarm.l", 500, "bone", 0.005, 0.012)
    pa.ell((0.245, -0.01, 1.19), (0.075, 0.070, 0.062))
    pa.ell((0.27, -0.07, 1.19), (0.022, 0.03, 0.022), sub=True, k=0.004, mat="dark")
    pa.ell((0.23, -0.075, 1.185), (0.018, 0.03, 0.018), sub=True, k=0.004, mat="dark")
    for k in (-1, 0, 1):
        pa.cap((0.27, 0.01 + k * 0.045, 1.23), (0.36, 0.01 + k * 0.08, 1.33), 0.020, 0.002)

    c.clips = lambda rig: bp.clips(rig, pose, ground=c.ground)
    return c


def pose(name, t, x):
    """Rearmado y mal encajado: tirones, cojera, la mandíbula golpea sola y el brazo de más se crispa."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    P.spine, P.chest = E(0.06), E(0.04, 0.0, 0.05)
    P.head = E(-0.03, 0, 0.10)
    P.hand["l"], P.hand["r"] = v(0.02, -0.03, 0.02), v(-0.02, -0.03, 0.02)
    jaw, spare = 0.12, 0.0
    if name == "idle":
        b = s(TAU * t)
        tic = max(0.0, s(TAU * 3 * t)) ** 8 * (t > 0.55)
        P.off = v(0.015 * b, 0, -0.03 + 0.008 * s(2 * TAU * t))
        P.chest = E(0.04 + 0.03 * b, 0.05 * s(TAU * t + 1), 0.06)
        P.head = E(-0.03 + 0.04 * s(TAU * t + 2), 0.28 * s(TAU * t) * abs(s(TAU * t)), 0.10 + 0.45 * tic)
        jaw, spare = 0.10 + 0.20 * max(0, s(TAU * 4 * t)) * (t < 0.3), 0.25 * b + 0.8 * tic
        P.hand["l"] = v(0.02, -0.03, 0.02 + 0.02 * b)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp = 0.34 if fast else 0.22
        duty = 0.42 if fast else 0.62
        ly, lz = bp.step(t, duty, amp, 0.17 if fast else 0.10)
        ry, rz = bp.step(t + 0.46, duty + 0.08, amp, 0.11 if fast else 0.035)    # cojea de la derecha
        P.foot["l"], P.foot["r"] = v(0, ly, lz), v(0, ry, rz)
        bob = abs(s(TAU * t))
        P.off = v(0.045 * s(TAU * t), 0, -0.07 + 0.05 * bob - 0.025 * max(0, -s(TAU * t)))
        P.hips = E(0, 0.14 * s(TAU * t), 0.07 * s(TAU * t))
        P.spine = E(0.22 if fast else 0.08, 0, -0.06 * s(TAU * t))
        P.chest = E(0.12 if fast else 0.05, -0.22 * s(TAU * t), 0.08)
        P.head = E(-0.20 if fast else -0.02, 0.12 * s(TAU * t), 0.10 + 0.14 * s(TAU * t - 1.2))
        P.hand["l"] = v(0.04, -0.05 - (0.22 if fast else 0.10) * s(TAU * t), 0.10 if fast else 0.03)
        P.hand["r"] = v(-0.04, 0.10 * s(TAU * t) + (0.12 if fast else 0.0), 0.10 if fast else 0.05)
        jaw, spare = 0.16 + 0.22 * abs(s(2 * TAU * t)), 0.5 * s(2 * TAU * t)
    elif name == "attack_a":  # tajo: levanta la cuchilla por detrás de la cabeza y la clava en diagonal
        up = arc(x, (0, 0), (0.5, 0.8), (0.8, 1), (0.9, 1), (1.0, 0), (1.45, 0))
        down = arc(x, (0, 0), (0.9, 0), (1.0, 1), (1.18, 1), (1.45, 0))
        P.hand["r"] = v(-0.02, -0.03, 0.02) + up * v(-0.02, 0.16, 0.78) + down * v(0.30, -0.24, 0.20)
        P.wrist["r"] = E(-1.3 * up + 0.2 * down)
        P.hand["l"] = v(0.02, -0.03, 0.02) + up * v(0.06, -0.22, 0.28) + down * v(0.10, 0.16, 0.05)
        P.spine = E(0.06 - 0.20 * up + 0.28 * down)
        P.chest = E(0.04 - 0.12 * up + 0.20 * down, -0.55 * up + 0.45 * down, 0.05)
        P.off = v(0, 0.06 * up - 0.14 * down, -0.02 * up - 0.10 * down)
        P.foot["l"] = v(0, -0.20 * down, 0.10 * up * (x < 1.0))
        jaw = 0.12 + 0.6 * up + 0.3 * down
        spare = up - down
    elif name in ("attack_b", "attack_c"):  # estocada con todo el cuerpo / revés
        back = arc(x, (0, 0), (0.65, 1), (0.85, 1.05), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.01, 1), (1.18, 1), (1.45, 0))
        if name == "attack_b":
            P.hand["r"] = v(-0.02, -0.03, 0.02) + back * v(-0.06, 0.30, 0.30) + go * v(0.20, -0.36, 0.34)
            P.hand["l"] = v(0.02, -0.03, 0.02) + back * v(0.04, -0.30, 0.34) + go * v(0.18, 0.22, 0.1)
            P.chest = E(0.04 + 0.22 * go, -0.6 * back + 0.35 * go, 0.05)
        else:
            P.hand["r"] = v(-0.02, -0.03, 0.02) + back * v(0.42, -0.14, 0.42) + go * v(-0.30, -0.24, 0.45)
            P.hand["l"] = v(0.02, -0.03, 0.02) + back * v(0.14, 0.10, 0.1) + go * v(0.04, 0.20, 0.2)
            P.chest = E(0.04, 0.65 * back - 0.70 * go, 0.05)
        P.spine = E(0.06 + 0.20 * go - 0.05 * back)
        P.off = v(0, 0.08 * back - 0.20 * go, -0.07 * back - 0.09 * go)
        P.foot["r"] = v(0, 0.08 * back - 0.24 * go, 0.08 * s(np.pi * min(1, max(0, (x - 0.8) / 0.25))))
        P.head = E(-0.12 * go, 0.25 * back - 0.15 * go, 0.10)
        jaw, spare = 0.12 + 0.55 * back + 0.25 * go, back
    elif name in ("cast", "summon", "cast_big"):  # se arquea, abre las costillas y vomita / llama
        k = arc(x, (0, 0), (0.75, 1), (0.9, 1), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.02, 1), (1.2, 0.8), (1.45, 0))
        big = 1.0 if name == "cast_big" else 0.7
        P.spine = E(0.06 - 0.28 * k * big + 0.30 * go)
        P.chest = E(0.04 - 0.22 * k * big + 0.22 * go, 0, 0.05 + 0.04 * s(t * 60) * k)
        P.head = E(-0.35 * k + 0.30 * go, 0, 0.10 - 0.10 * k)
        P.hand["l"] = v(0.02, -0.03, 0.02) + k * v(0.22 * big, -0.08, 0.40 * big) - go * v(0, 0.14, 0.18)
        P.hand["r"] = v(-0.02, -0.03, 0.02) + k * v(-0.22 * big, -0.08, 0.40 * big) - go * v(0, 0.14, 0.18)
        P.off = v(0, 0.05 * k - 0.07 * go, -0.08 * k * big)
        jaw, spare = 0.12 + 0.95 * k, k * s(t * 40)
    elif name == "taunt":  # castañetea, sacude el cráneo y golpea la cuchilla contra las costillas
        up = arc(t, (0, 0), (0.15, 1), (0.85, 1), (1, 0))
        bang = max(0.0, s(TAU * 2.5 * (t - 0.2))) * (0.2 < t < 0.8)
        P.hand["r"] = v(-0.02, -0.03, 0.02) + up * v(0.0, -0.20, 0.42) + bang * v(0.20, 0.06, -0.04)
        P.hand["l"] = v(0.02, -0.03, 0.02) + up * v(0.20, -0.05, 0.30)
        P.chest = E(0.04 - 0.14 * up, 0.18 * s(TAU * 2.5 * t) * up, 0.05)
        P.head = E(-0.25 * up, 0.35 * s(t * 30) * up, 0.10)
        P.off = v(0, 0, -0.09 * up)
        jaw, spare = 0.12 + 0.75 * up * max(0, s(t * 55)), s(t * 35) * up
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        P.spine, P.chest = E(0.06 - 0.22 * k), E(0.04 - 0.16 * k, 0.3 * k, 0.05 - 0.12 * k)
        P.head = E(-0.03 - 0.45 * k, -0.35 * k, 0.10 + 0.25 * k)
        P.off = v(0, 0.08 * k, -0.04 * k)
        P.hand["l"] = v(0.02 + 0.14 * k, -0.03 + 0.08 * k, 0.02 + 0.18 * k)
        jaw, spare = 0.12 + 0.6 * k, 1.2 * k
    elif name == "stagger":
        k = arc(t, (0, 0), (0.18, 1), (0.7, 0.8), (1, 0))
        P.spine = E(0.06 + 0.20 * k, 0, 0.18 * k * s(t * 9))
        P.chest = E(0.04 + 0.18 * k, 0.3 * k * s(t * 7), 0.05)
        P.head = E(0.30 * k, 0.5 * k * s(t * 14), 0.10 + 0.4 * k * s(t * 11))
        P.off = v(0.05 * k * s(t * 8), 0.09 * k, -0.14 * k)
        P.hand["l"] = v(0.02 + 0.12 * k, -0.03, 0.02 + 0.14 * k)
        P.hand["r"] = v(-0.02 - 0.12 * k, -0.03, 0.02 + 0.14 * k)
        P.foot["r"] = v(0, 0.17 * k, 0)
        jaw, spare = 0.12 + 0.7 * k, k * s(t * 20)
    elif name == "block":
        k = min(1.0, t * 2.2)
        P.hand["r"] = v(-0.02, -0.03, 0.02) + k * v(0.30, -0.14, 0.45)
        P.hand["l"] = v(0.02, -0.03, 0.02) + k * v(-0.08, -0.20, 0.42)
        P.chest, P.head = E(0.04 + 0.12 * k, 0, 0.05), E(0.15 * k, 0, 0.10)
        P.off = v(0, 0.03 * k, -0.10 * k)
    elif name == "dodge":
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        P.off = v(0, 0.18 * k, -0.08 * k)
        P.chest = E(0.04 - 0.20 * k, 0, 0.05)
        P.foot["l"], P.foot["r"] = v(0, 0.16 * k, 0.12 * k), v(0, 0.24 * k, 0.07 * k)
        jaw = 0.4 * k
    elif name == "death":  # se le aflojan las piezas: cae de rodillas, la cabeza cuelga y se va de costado
        k = arc(x, (0, 0), (0.5, 1), (1.7, 1))
        f = arc(x, (0, 0), (0.55, 0), (1.15, 1), (1.27, 0.93), (1.4, 1), (1.7, 1))
        P.off = v(0.06 * f, -0.04 * f, -0.30 * k - 0.24 * f)
        P.hips = E(0.3 * f, 0, 0.75 * f)
        P.spine = E(0.06 + 0.35 * k, 0.3 * f, 0.35 * f)
        P.chest = E(0.04 + 0.3 * k, -0.4 * f, 0.30 * f)
        P.head = E(0.7 * k - 0.3 * f, 0.6 * f, 0.10 + 0.7 * f)
        P.hand["l"] = v(0.02 + 0.22 * f, -0.03 - 0.12 * f, 0.02 + 0.28 * f)
        P.hand["r"] = v(-0.02 - 0.16 * f, -0.03 - 0.18 * f, 0.02 + 0.20 * f)
        P.foot["l"], P.foot["r"] = v(0.12 * f, -0.14 * f, 0), v(-0.02 * f, 0.18 * k, 0)
        jaw, spare = 0.12 + 1.0 * k, -k
    elif name == "spawn":  # trepa desde abajo a tirones y la cabeza se le acomoda al final
        k = arc(x, (0, 0), (0.35, 0.3), (0.55, 0.34), (0.95, 0.75), (1.1, 0.78), (1.4, 1), (1.7, 1))
        g = arc(x, (0, 0), (0.9, 0), (1.45, 1), (1.7, 1))
        P.root_off = v(0.015 * s(x * 45) * (1 - k), 0, -1.25 * (1 - k))
        P.spine = E(0.06 - 0.30 * (1 - g))
        P.chest = E(0.04, 0.25 * s(x * 12) * (1 - g), 0.05)
        P.head = E(-0.03, 0, 0.10 + 1.0 * (1 - arc(x, (0, 0), (1.35, 0), (1.55, 1), (1.7, 1))))
        P.hand["l"] = v(0.02, -0.03, 0.02) + v(0.10, -0.26, 0.55) * (1 - g)
        P.hand["r"] = v(-0.02, -0.03, 0.02) + v(-0.08, -0.26, 0.60) * (1 - g)
        jaw, spare = 0.12 + 0.7 * (1 - g), s(x * 18) * (1 - g)
    P.local = dict(jaw=E(jaw * 0.75), sobra=E(0.2 * spare, 0.35 * spare), sobra2=E(-0.6 * spare, 0, 0.2 * spare))
    return P
