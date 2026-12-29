"""Hechicero: columna de tela alta y estrecha, cuello de placas en abanico, una lámpara por cabeza, dos brazos finos de más
que salen de la espalda y tres manos sueltas que orbitan con su fuego. Variantes hielo, pantano y vacío, y élite."""
import math

import numpy as np

import bipedo as bp
import core
import garb
import sdf
from bipedo import E, arc, v
from fam_util import hand, hang, ring, sleeve

J = dict(root=(0, 0, 0), hips=(0, 0, 1.02), spine=(0, 0, 1.17), chest=(0, 0.01, 1.36), head=(0, -0.01, 1.70))
J.update({"upperarm.l": (0.17, 0, 1.57), "lowerarm.l": (0.25, 0.01, 1.30), "hand.l": (0.25, -0.07, 1.04),
          "handslot.l": (0.25, -0.09, 0.97),
          "upperarm.r": (-0.17, 0, 1.57), "lowerarm.r": (-0.25, 0.01, 1.30), "hand.r": (-0.25, -0.07, 1.04),
          "handslot.r": (-0.25, -0.09, 0.97)})
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperleg.{s}": (x * 0.085, 0, 0.98), f"lowerleg.{s}": (x * 0.09, -0.03, 0.54),
              f"foot.{s}": (x * 0.095, 0.02, 0.09), f"toes.{s}": (x * 0.095, -0.12, 0.028)})
THIN = dict(l=((0.07, 0.10, 1.47), (0.34, 0.17, 1.60), (0.46, -0.02, 1.38)),
            r=((-0.07, 0.10, 1.36), (-0.31, 0.19, 1.20), (-0.42, 0.0, 1.03)))  # a distinta altura: asimétrico
EXTRA = {"orbita": ("chest", (0, 0, 1.74), (0, 0, 1.90))}
for s, (a, e, h) in THIN.items():
    EXTRA[f"fino_{s}"] = ("chest", a, e)
    EXTRA[f"fino2_{s}"] = (f"fino_{s}", e, h)
ORBS = [(0.55 * math.sin(a), -0.55 * math.cos(a), z) for a, z in ((0.85, 1.88), (2.95, 2.02), (5.05, 1.76))]
LAMP = np.array((0.0, -0.01, 1.93))


def build(cid="hechicero_lampara"):
    c = core.Creature(cid, tex=1024, emis=5.0)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -0.42, 1.55), (0, 0, 1.15)
    c.core, c.core_bone, c.light = tuple(LAMP), "head", "ff8a2a"

    def mats(robe, robe2, hood, metal, ember, frost=0.0, moss=0.0):
        return dict(
            robe=dict(c=robe, c2=robe2, c2s=7.0, kind="cloth", rough=0.93, burn_hem=0.06, hem_glow=ember, cav=0.6, frost=frost * 0.6,
                      moss=moss * 0.5),
            under=dict(c=hood, c2=robe2, kind="cloth", rough=0.95, trim=metal, burn_hem=0.04, frost=frost * 0.4),
            plate=dict(c=metal, c2="4a3a28", kind="metal", rough=0.38, metal=0.9, rust="33261c", hi=0.95, frost=frost, moss=moss),
            iron=dict(c="4a4642", kind="metal", rough=0.45, metal=0.85, hi=0.8, frost=frost),
            leather=dict(c="3a2a1e", kind="hide", rough=0.62),
            skin=dict(c="a08a78", c2="6a574c", kind="hide", rough=0.55, frost=frost * 0.35, moss=moss * 0.35),
            dark=dict(c="14100e", kind="hide", rough=0.9),
            fire=dict(c=ember, glow=(ember, 1.0)),
            hot=dict(c="ffe6b0", glow=("ffd890", 1.3)))
    c.mats = mats("5a2a3c", "351c2c", "7a5a34", "b08840", "ff7a1e")
    c.mats.update(
        ice=dict(c="c8eaf6", c2="5f9fc8", c2s=9.0, rough=0.14, hi=1.0, cav=0.4, crack_glow=("7fe8ff", 8.0, 0.05, 0.05)),
        cap=dict(c="9a5a2c", c2="c8a050", c2s=30.0, rough=0.5, hi=0.6),
        stem=dict(c="cdbf9a", c2="8a7c58", rough=0.7),
        rootm=dict(c="3a3420", c2="5a5a28", kind="hide", rough=0.75, moss=0.8),
        mud=dict(c="2c2c12", c2="4a4a18", rough=0.18, hi=0.9),
        void=dict(c="2a1248", c2="140824", c2s=10.0, rough=0.2, hi=1.0, crack_glow=("b45cff", 9.0, 0.09, 0.3)),
        vglow=dict(c="c070ff", glow=("b050ff", 1.0)))
    c.variantes = dict(
        hielo=dict(mats=mats("5a7894", "2c4260", "9ab4c4", "b8c8d4", "5fd8ff", frost=0.85), muestra=["hielo"], luz="6fe0ff"),
        pantano=dict(mats=mats("48501f", "26300f", "6a5c30", "7a6a38", "b8e83a", moss=0.75), muestra=["pantano"], luz="b0e040"),
        vacio=dict(mats=mats("2a1c48", "140e28", "4a3470", "6a5a92", "c060ff"), muestra=["vacio"], oculta=["quita"], luz="b060ff"))
    c.apagados = ["hielo", "pantano", "vacio", "elite"]
    H = {k: np.array(x, float) for k, x in J.items()}

    def part(name, bone, tris, mat, voxel=0.006, k=0.01, noise=((0.0018, 45, 1),), **kw):
        return c.body(name, voxel, int(tris * 0.8), mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)

    # ---- cuerpo bajo la tela: torso angosto y cuello largo
    t = part("torso", "chest", 420, "dark", 0.009, 0.04)
    t.cap((0, 0.01, 1.36), (0, 0.01, 1.54), 0.085, 0.09)
    t.cap((-0.12, 0.005, 1.56), (0.12, 0.005, 1.56), 0.052)
    nk = part("cuello", "head", 200, "iron", 0.0055, 0.004)
    nk.cap((0, -0.005, 1.63), (0, -0.01, 1.80), 0.030, 0.026)
    for z in (1.68, 1.73, 1.78):
        nk.torus((0, -0.008, z), 0.034, 0.009)
    # ---- cabeza-lámpara: cuenco, jaula de varillas torcidas, llama y techo en punta
    base = part("lampara_base", "head", 420, "plate", 0.005, 0.006)
    base.ell(LAMP + (0, 0, -0.115), (0.092, 0.092, 0.034))
    base.ell(LAMP + (0, 0, -0.085), (0.066, 0.066, 0.028), sub=True, k=0.004, mat="dark")
    base.torus(LAMP + (0, 0, -0.092), 0.092, 0.012)
    bars = []
    for i in range(5):
        a = math.tau * i / 5 + 0.62
        p = [LAMP + (r * math.sin(a + tw), -r * math.cos(a + tw), z)
             for r, z, tw in ((0.082, -0.09, 0), (0.125, -0.02, 0.12), (0.118, 0.06, 0.22), (0.070, 0.115, 0.30))]
        bars.append(sdf.tube(f"var{i}", p, [0.009, 0.0075, 0.0075, 0.009], "head", "plate", seg=4))
    c.sheet(bars)
    fl = part("llama", "head", 260, "fire", 0.0045, 0.02)
    fl.ell(LAMP + (0, 0, -0.035), (0.045, 0.045, 0.055))
    fl.cap(LAMP + (0, 0, -0.02), LAMP + (0.022, -0.008, 0.075), 0.032, 0.003)
    fl.ell(LAMP + (0, -0.012, -0.045), (0.026, 0.040, 0.030), mat="hot")
    roof = part("quita:techo", "head", 380, "plate", 0.005, 0.008)
    roof.cap(LAMP + (0, 0, 0.115), LAMP + (0, 0, 0.165), 0.092, 0.045, squash=(1, 1, 0.55))
    roof.cap(LAMP + (0, 0, 0.16), LAMP + (0.018, 0.02, 0.29), 0.028, 0.003)
    roof.torus(LAMP + (0, 0, 0.11), 0.090, 0.010)
    # ---- cuello de placas: abanico alrededor, alto atrás, bajo y abierto adelante
    plates = []
    for i, (ang, h, w) in enumerate(((58, 0.14, 0.055), (92, 0.22, 0.062), (126, 0.32, 0.068), (158, 0.43, 0.066),
                                     (202, 0.37, 0.070), (236, 0.28, 0.062), (270, 0.20, 0.060), (305, 0.11, 0.050))):
        a = math.radians(ang)
        d = np.array((math.sin(a), -math.cos(a), 0.0))
        side = np.array((math.cos(a), math.sin(a), 0.0))
        lo = d * 0.13 + (0, 0, 1.585)
        mid = d * 0.21 + (0, 0, 1.585 + h * 0.55)
        tip = d * (0.24 + h * 0.18) + (0, 0, 1.585 + h)
        V, F = [], []
        for p, ww in ((lo, w), (mid, w * 0.9), (tip, w * 0.08)):
            V += [p - side * ww, p + d * 0.022, p + side * ww, p - d * 0.006]
        for row in range(2):
            for k in range(4):
                p0, p1 = row * 4 + k, row * 4 + (k + 1) % 4
                F.append((p0, p0 + 4, p1 + 4, p1))
        F += [(0, 1, 2, 3), (11, 10, 9, 8)]
        name = f"quita:placa{i}" if i in (4, 5, 6) else f"placa{i}"
        plates.append(sdf.Sheet(name, V, F, [{"chest": 1.0}] * len(V), "plate", smooth_=False, edge=[0.02, 9, 0.02, 9] * 3))
    c.sheet(plates)
    c.sheet(sdf.tube("gola", ring((0, 0.01, 1.60), 0.155, 0.13, 40), 0.022, "chest", "plate", seg=6, closed=True))
    # ---- túnica estrecha, peto largo y sobrefalda en tiras
    c.sheet(garb.robe("tunica", J, [(1.60, 0.155, 0.115, 0.0), (1.38, 0.13, 0.11, 0.0), (1.16, 0.095, 0.085, 0.0),
                                    (0.95, 0.135, 0.12, 0.0), (0.50, 0.155, 0.15, 0.01), (0.045, 0.235, 0.215, 0.02)],
                      "robe", folds=0.020, nfold=11, nu=72, nv=30, ragged=0.10, seed=3, follow=0.45))
    c.sheet(garb.robe("peto", J, [(1.56, 0.11, 0.14, 0.0), (1.17, 0.085, 0.112, 0.0), (0.62, 0.11, 0.19, 0.0), (0.16, 0.14, 0.255, 0.01)],
                      "under", folds=0.003, arc=(-0.38, 0.38), nu=12, nv=26, ragged=0.22, seed=5, follow=0.45))
    for i, a0 in enumerate((1.2, 2.3, 3.25, 4.35)):
        c.sheet(garb.robe(f"tira{i}", J, [(1.12, 0.12, 0.11, 0.0), (0.62 - 0.1 * (i % 2), 0.19, 0.185, 0.01)], "under",
                          folds=0.002, arc=(a0, a0 + 0.42), nu=5, nv=10, ragged=0.5, seed=11 + i, follow=0.45))
    c.sheet(sdf.tube("faja", ring((0, 0, 1.16), 0.112, 0.10, 32), 0.030, "spine", "leather", seg=6, closed=True))
    c.sheet(sdf.chain("cadena", (-0.10, -0.12, 1.15), (0.09, -0.12, 1.14), "spine", "iron", link=0.038, thick=0.006, sag=0.14))
    # ---- brazos: manga acampanada, antebrazo huesudo y mano de dedos largos
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        sleeve(c, f"manga_{s}", [a + (-x * 0.02, 0, 0.01), e, e + (h - e) * 0.55], [0.055, 0.050, 0.095],
               [f"upperarm.{s}", f"lowerarm.{s}"], "robe", ragged=0.09, seed=2 + x)
        fa = part(f"antebrazo_{s}", f"lowerarm.{s}", 160, "skin", 0.005)
        fa.cap(e + (h - e) * 0.3, h, 0.024, 0.017)
        hand(c, f"mano_{s}", f"hand.{s}", h, down=(0, -0.45, -1), side=(0, -1, 0), tris=315, size=1.15, claw=0.03)
        ft = part(f"pie_{s}", f"foot.{s}", 140, "leather", 0.007, 0.02)
        ft.cap((x * 0.095, 0.04, 0.05), (x * 0.095, -0.12, 0.038), 0.045, 0.030)
    # ---- brazos finos de la espalda
    for s, (a, e, h) in THIN.items():
        a, e, h = (np.array(p, float) for p in (a, e, h))
        pre = "quita:" if s == "r" else ""
        u = part(f"{pre}fino_{s}", f"fino_{s}", 200, "skin", 0.0048)
        u.cap(a, e, 0.026, 0.016)
        u.ell(e, (0.024, 0.024, 0.024))
        f = part(f"{pre}fino2_{s}", f"fino2_{s}", 190, "skin", 0.0045)
        f.cap(e, h, 0.016, 0.011)
        d = (h - e) / np.linalg.norm(h - e)
        hand(c, f"{pre}mano_fina_{s}", f"fino2_{s}", h, down=d, side=(0, 0, 1), tris=225, size=0.95, claw=0.04)
        c.sheet(sdf.tube(f"{pre}ajorca_{s}", ring(e + (h - e) * 0.8, 0.022, 0.022, 14), 0.006, f"fino2_{s}", "plate", seg=4,
                         closed=True))
    # ---- manos sueltas que orbitan, cada una con su llama
    for i, o in enumerate(ORBS):
        o = np.array(o)
        hand(c, f"orbe_mano{i}", "orbita", o, down=(0, 0, -1), side=(o[1], -o[0], 0), tris=210, size=0.95, claw=0.03)
        f = part(f"orbe_fuego{i}", "orbita", 120, "fire", 0.0045, 0.012)
        f.ell(o + (0, 0, 0.055), (0.030, 0.030, 0.034))
        f.cap(o + (0, 0, 0.06), o + (0.012, 0, 0.135), 0.022, 0.002)
        c.sheet(sdf.tube(f"orbe_puño{i}", ring(o + (0, 0, -0.004), 0.030, 0.030, 14), 0.007, "orbita", "plate", seg=4, closed=True))

    # ---- hielo: agujas que crecen del cuello y la lámpara, placas sobre los hombros, carámbanos
    ice = []
    rng = np.random.default_rng(7)
    for i, ang in enumerate((100, 135, 170, 195, 230)):
        a = math.radians(ang)
        d = np.array((math.sin(a), -math.cos(a), 0.0))
        p = d * 0.20 + (0, 0, 1.66 + 0.05 * i % 0.1)
        ice.append(sdf.shard(f"hielo:ag{i}", p, p + d * rng.uniform(0.16, 0.30) + (0, 0, rng.uniform(0.28, 0.46)), 0.040, "chest", "ice",
                             seg=5, seed=i))
    for i in range(6):
        a = math.tau * i / 6
        p = LAMP + (0.085 * math.sin(a), -0.085 * math.cos(a), 0.12)
        ice.append(sdf.shard(f"hielo:co{i}", p, p + (0.07 * math.sin(a), -0.07 * math.cos(a), 0.10 + 0.05 * (i % 3)), 0.022, "head",
                             "ice", seed=i + 20))
    for i, o in enumerate(ORBS):
        o = np.array(o)
        ice.append(sdf.shard(f"hielo:or{i}", o + (0, 0, -0.10), o + (0, 0, -0.25), 0.022, "orbita", "ice", seed=i + 30))
    for s, x in (("l", 1), ("r", -1)):
        for i in range(3):
            p = np.array((x * (0.16 + 0.03 * i), 0.0, 1.60))
            ice.append(sdf.shard(f"hielo:ho{s}{i}", p, p + (x * (0.06 + 0.04 * i), 0.01 * i, 0.17 - 0.035 * i), 0.034, f"upperarm.{s}",
                                 "ice", seg=5, seed=i + 40))
        e = H[f"lowerarm.{s}"] + (H[f"hand.{s}"] - H[f"lowerarm.{s}"]) * 0.45
        for i in range(3):
            p = e + (x * 0.01, -0.05 + 0.04 * i, -0.06)
            ice.append(sdf.shard(f"hielo:ca{s}{i}", p, p + (0, 0, -0.11 - 0.03 * i), 0.016, f"lowerarm.{s}", "ice", seed=i + 50))
    c.sheet(ice)
    # ---- pantano: hongos sobre cuello y hombros, raíces que abrazan la lámpara, barro que chorrea
    for i, (p, r) in enumerate((((0.20, 0.07, 1.64), 0.075), ((0.24, 0.01, 1.71), 0.045), ((-0.18, 0.13, 1.72), 0.095),
                                ((-0.11, 0.20, 1.86), 0.055), ((0.07, 0.19, 1.60), 0.06))):
        p = np.array(p)
        m = part(f"pantano:hongo{i}", "chest", 220, "cap", 0.006, 0.006)
        m.ell(p, (r, r, r * 0.45))
        m.ell(p + (0, 0, -r * 0.32), (r * 0.82, r * 0.82, r * 0.28), sub=True, k=0.004, mat="stem")
        m.cap(p + (0, 0, -r * 1.1), p, r * 0.22, r * 0.2, mat="stem")
    for i in range(4):
        a = math.tau * i / 4 + 0.3
        pts = [LAMP + (r * math.sin(a + tw), -r * math.cos(a + tw), z)
               for r, z, tw in ((0.06, -0.16, 0), (0.15, -0.06, 0.5), (0.13, 0.08, 1.2), (0.05, 0.16, 1.9))]
        c.sheet(sdf.tube(f"pantano:raiz{i}", pts, [0.016, 0.014, 0.011, 0.004], "head", "rootm", seg=5))
        hang(c, f"pantano:barba{i}", pts[1], 0.13 + 0.04 * i, "head", "rootm", r=0.008, drop=0.025, drop_mat="mud", seed=i)
    for i, (x, y, z, bone) in enumerate(((0.155, -0.02, 1.59, "chest"), (-0.155, -0.02, 1.59, "chest"), (0.06, -0.135, 1.58, "chest"),
                                         (0.31, 0.0, 1.14, "lowerarm.l"), (-0.31, 0.0, 1.14, "lowerarm.r"),
                                         (-0.09, -0.13, 1.14, "spine"), (0.11, -0.10, 1.13, "spine"))):
        hang(c, f"pantano:baba{i}", (x, y, z), 0.12 + 0.035 * (i % 3), bone, "mud", r=0.012, drop=0.035, seed=i + 9)
    # ---- vacío: techo, tres placas y un brazo fino arrancados; los restos flotan corridos alrededor de un pozo
    vr = part("vacio:techo", "head", 260, "plate", 0.005, 0.008)
    vr.cap(LAMP + (0.06, 0.03, 0.27), LAMP + (0.075, 0.035, 0.31), 0.085, 0.040, squash=(1, 1, 0.55))
    vr.cap(LAMP + (0.08, 0.04, 0.33), LAMP + (0.14, 0.07, 0.44), 0.024, 0.003)
    pozo = part("vacio:pozo", "chest", 200, "vglow", 0.005)
    pozo.ell((-0.27, 0.10, 1.66), (0.042, 0.042, 0.050))
    sh = []
    rng = np.random.default_rng(5)
    for i in range(12):
        p = np.array((-0.30, 0.06, 1.68)) + rng.uniform((-0.13, -0.10, -0.14), (0.05, 0.14, 0.22))
        d = rng.uniform(-1, 1, 3) + (-0.3, 0, 1.2)
        sh.append(sdf.shard(f"vacio:pl{i}", p, p + d / np.linalg.norm(d) * rng.uniform(0.07, 0.17), 0.030, "chest", "void", seed=i))
    a, e, h = (np.array(p, float) for p in THIN["r"])
    for i, t_ in enumerate((0.15, 0.55, 0.95)):
        p = a + (e - a) * t_ + (-0.04, 0.02, -0.02 * i)
        sh.append(sdf.shard(f"vacio:br{i}", p, p + (e - a) * 0.22, 0.028, "fino_r", "void", seed=40 + i))
        p = e + (h - e) * t_ + (-0.05, -0.02, 0.0)
        sh.append(sdf.shard(f"vacio:an{i}", p, p + (h - e) * 0.20, 0.022, "fino2_r", "void", seed=50 + i))
    c.sheet(sh)

    # ---- élite: corona de púas sobre la lámpara, halo de hierro con velas detrás y hombreras en punta
    crown = []
    for i in range(7):
        a = math.tau * i / 7
        p = LAMP + (0.095 * math.sin(a), -0.095 * math.cos(a), 0.11)
        crown.append(sdf.shard(f"elite:pua{i}", p, p + (0.14 * math.sin(a), -0.14 * math.cos(a), 0.22 + 0.10 * (i % 2)), 0.026, "head",
                               "plate", seed=i))
    halo = [(0.43 * math.sin(a), 0.21, 1.78 + 0.43 * math.cos(a)) for a in np.linspace(-2.2, 2.2, 30)]
    crown.append(sdf.tube("elite:halo", halo, 0.020, "chest", "iron", seg=6))
    for i, p in enumerate(halo[::5]):
        p = np.array(p)
        d = (p - (0, 0.21, 1.78)) / 0.43
        crown.append(sdf.shard(f"elite:rayo{i}", p, p + d * 0.20, 0.026, "chest", "plate", seed=i + 8))
        crown.append(sdf.shard(f"elite:vela{i}", p + d * 0.22, p + d * 0.22 + (0, 0, 0.09), 0.022, "chest", "fire", seg=5, seed=i))
    for s, x in (("l", 1), ("r", -1)):
        for i in range(3):
            p = np.array((x * (0.17 + 0.02 * i), -0.04 + 0.04 * i, 1.61))
            crown.append(sdf.shard(f"elite:hom{s}{i}", p, p + (x * 0.17, 0.02 * i, 0.10 - 0.02 * i), 0.040, f"upperarm.{s}", "plate",
                                   seed=i + 60))
    c.sheet(crown)

    c.clips = lambda rig: bp.clips(rig, pose, ground=c.ground)
    return c


def pose(name, t, x):
    """No camina: se desliza tieso. La lámpara pendula, los brazos finos abanican y las manos sueltas giran a su alrededor."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    # manos juntas delante del vientre
    rest = dict(l=v(-0.10, -0.11, 0.20), r=v(0.10, -0.11, 0.25))
    P.hand["l"], P.hand["r"] = rest["l"].copy(), rest["r"].copy()
    turn = 0.0                       # vueltas de las manos sueltas (en tercios: el ciclo cierra)
    lift, fwd, bend = 0.0, 0.0, 0.0  # brazos finos
    lag = 0.0

    def both(k_up, k_fwd, k_in=0.0):
        for side, sx in (("l", 1), ("r", -1)):
            P.hand[side] = rest[side] + v(sx * k_in, -k_fwd, k_up)

    if name == "idle":
        b = s(TAU * t)
        turn = t
        P.off = v(0, 0, -0.012 + 0.012 * b)
        P.chest = E(0.02 * b)
        P.head = E(0.03 * s(TAU * t + 1.2), 0.07 * s(TAU * t), 0.09 * s(TAU * t + 0.6))
        P.hand["l"] = rest["l"] + v(0, 0, 0.025 * b)
        P.hand["r"] = rest["r"] - v(0, 0, 0.025 * b)
        lift, fwd, bend = 0.10 * s(TAU * t + 2), 0.08 * b, 0.16 * s(TAU * t + 1)
    elif name in ("walk", "run"):
        fast = name == "run"
        turn = t * (2 if fast else 1)
        ly, lz = bp.step(t, 0.66, 0.24 if fast else 0.13, 0.07 if fast else 0.035)
        ry, rz = bp.step(t + 0.5, 0.66, 0.24 if fast else 0.13, 0.07 if fast else 0.035)
        P.foot["l"], P.foot["r"] = v(0, ly, lz), v(0, ry, rz)
        P.off = v(0, -0.02 if fast else 0, -0.045 if fast else -0.018)
        P.spine = E(0.20 if fast else 0.04)
        P.chest = E(0.10 if fast else 0.02, 0.05 * s(TAU * t), 0)
        P.head = E(-0.16 if fast else 0.02, 0, 0.14 * s(TAU * t - 0.9))     # la lámpara se hamaca con retraso
        P.hand["l"] = rest["l"] + v(0.03, 0.10 if fast else 0.02, 0.02 * s(2 * TAU * t))
        P.hand["r"] = rest["r"] + v(-0.03, 0.10 if fast else 0.02, -0.02 * s(2 * TAU * t))
        lift, fwd, bend = 0.12 * s(2 * TAU * t), -0.60 if fast else -0.22, -0.3 if fast else 0.1 * s(TAU * t)
    elif name == "attack_a":  # junta el fuego sobre la lámpara y lo empuja con las dos manos
        g = arc(x, (0, 0), (0.70, 1), (0.88, 1.05), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.0, 1), (1.18, 0.9), (1.45, 0))
        turn = arc(x, (0, 0), (0.8, 0.45), (1.0, 1), (1.45, 1))
        both(0.55 * g + 0.30 * go, -0.06 * g + 0.36 * go, -0.04 * g + 0.06 * go)
        P.spine = E(-0.10 * g + 0.20 * go)
        P.chest = E(-0.14 * g + 0.14 * go)
        P.head = E(-0.20 * g + 0.22 * go)
        P.off = v(0, 0.07 * g - 0.12 * go, -0.04 * go)
        lift, fwd, bend = 0.75 * g - 0.1 * go, -0.2 * g + 0.8 * go, 0.6 * g - 0.4 * go
    elif name == "attack_b":  # reverencia seca: la lámpara baja como un martillo y los brazos finos se abren
        g = arc(x, (0, 0), (0.75, 1), (0.9, 1), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.01, 1), (1.20, 1), (1.45, 0))
        turn = arc(x, (0, 0), (1.0, 2 / 3), (1.45, 1))
        both(0.15 * g - 0.10 * go, -0.10 * g + 0.02 * go, 0.14 * go)
        P.spine = E(-0.16 * g + 0.40 * go)
        P.chest = E(-0.16 * g + 0.26 * go)
        P.head = E(-0.28 * g + 0.42 * go)
        P.off = v(0, 0.05 * g - 0.09 * go, -0.07 * go)
        lift, fwd, bend = 0.2 * g + 0.55 * go, 0.3 * go - 0.3 * g, -0.5 * go
    elif name == "attack_c":  # revés: el brazo derecho barre de un lado al otro
        g = arc(x, (0, 0), (0.70, 1), (0.88, 1), (1.02, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.02, 1), (1.20, 0.8), (1.45, 0))
        turn = arc(x, (0, 0), (1.45, 1))
        P.hand["r"] = rest["r"] + g * v(-0.40, 0.02, 0.40) + go * v(0.20, -0.36, 0.34)
        P.hand["l"] = rest["l"] + g * v(0.04, -0.22, 0.12) + go * v(0.14, 0.12, 0.0)
        P.chest = E(0.02, -0.55 * g + 0.55 * go, 0)
        P.head = E(0, 0.25 * g - 0.2 * go, 0)
        P.off = v(0.05 * g - 0.05 * go, -0.09 * go, -0.04 * go)
        lift, fwd, bend = 0.4 * g, 0.5 * go, 0.4 * g - 0.3 * go
    elif name in ("cast", "cast_big", "summon"):  # levanta los cuatro brazos en abanico y los cierra hacia adelante
        k = arc(x, (0, 0), (0.75, 1), (0.9, 1), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.02, 1), (1.22, 0.85), (1.45, 0))
        big = 1.0 if name == "cast_big" else 0.65
        turn = arc(x, (0, 0), (1.45, 2 if name == "cast_big" else 1))
        P.hand["l"] = rest["l"] + k * v(0.26 * big, -0.06, 0.46 * big) + go * v(-0.08, -0.26, -0.14)
        P.hand["r"] = rest["r"] + k * v(-0.26 * big, -0.06, 0.46 * big) + go * v(0.08, -0.26, -0.14)
        if name == "summon":  # en vez de empujar, tira hacia arriba
            P.hand["l"], P.hand["r"] = rest["l"] + k * v(0.18, -0.20, 0.55), rest["r"] + k * v(-0.18, -0.20, 0.55)
        P.spine = E(-0.12 * k * big + 0.18 * go)
        P.chest = E(-0.14 * k * big + 0.12 * go)
        P.head = E(-0.24 * k + 0.20 * go, 0, 0.05 * s(t * 45) * k)
        P.off = v(0, -0.06 * go, 0.035 * k - 0.07 * go)
        lift, fwd, bend = 0.85 * k * big, 0.55 * go, 0.35 * k - 0.5 * go
    elif name == "taunt":  # la lámpara da una vuelta entera sobre el cuello y las manos aplauden en el aire
        up = arc(t, (0, 0), (0.18, 1), (0.82, 1), (1, 0))
        turn = arc(t, (0, 0), (1, 2))
        P.head = E(0, TAU * arc(t, (0, 0), (0.2, 0), (0.75, 1), (1, 1)), 0)
        clap = max(0.0, s(TAU * 2.5 * t)) * up
        both(0.30 * up, 0.06 * up, -0.14 * up + 0.12 * clap)
        P.chest = E(-0.14 * up)
        P.off = v(0, 0, 0.03 * up)
        lift, fwd, bend = 0.8 * up, 0.25 * s(TAU * 3 * t) * up, 0.7 * s(TAU * 3 * t + 1) * up
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        P.spine, P.chest = E(-0.18 * k), E(-0.14 * k, 0.22 * k, -0.08 * k)
        P.head = E(-0.40 * k, 0.3 * k, 0.30 * k)
        P.off = v(0, 0.09 * k, -0.03 * k)
        both(0.16 * k, -0.06 * k, 0.16 * k)
        lift, fwd, bend = 0.5 * k, -0.4 * k, 0.5 * k
    elif name == "stagger":
        k = arc(t, (0, 0), (0.18, 1), (0.7, 0.8), (1, 0))
        turn = arc(t, (0, 0), (1, -1))
        P.spine = E(0.22 * k, 0, 0.16 * k * s(t * 8))
        P.chest = E(0.16 * k, 0.25 * k * s(t * 7), 0)
        P.head = E(0.34 * k, 0.4 * k * s(t * 10), 0.45 * k * s(t * 12))
        P.off = v(0.05 * k * s(t * 8), 0.09 * k, -0.06 * k)
        both(-0.10 * k, -0.04 * k, 0.14 * k)
        P.foot["r"] = v(0, 0.14 * k, 0)
        lift, fwd, bend = -0.45 * k, 0.2 * k * s(t * 9), -0.5 * k
    elif name == "block":  # cruza los antebrazos y los brazos finos hacen de reja
        k = min(1.0, t * 2.2)
        turn = 0.5 * k
        both(0.26 * k, 0.12 * k, -0.06 * k)
        P.head = E(0.14 * k)
        P.off = v(0, 0.03 * k, -0.06 * k)
        lift, fwd, bend = -0.15 * k, 1.05 * k, 0.5 * k
    elif name == "dodge":
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        turn = arc(t, (0, 0), (1, 1))
        P.off = v(0, 0.16 * k, -0.10 * k)
        P.chest = E(-0.20 * k)
        P.foot["l"], P.foot["r"] = v(0, 0.12 * k, 0.09 * k), v(0, 0.18 * k, 0.05 * k)
        both(0.05 * k, -0.14 * k, 0.10 * k)
        lift, fwd, bend = 0.2 * k, -0.6 * k, -0.2 * k
    elif name == "death":  # la columna se pliega de rodillas, la lámpara cae de lado y las manos se desploman
        k = arc(x, (0, 0), (0.55, 1), (1.7, 1))
        f = arc(x, (0, 0), (0.45, 0), (1.15, 1), (1.27, 0.94), (1.4, 1), (1.7, 1))
        turn = arc(x, (0, 0), (1.2, 0.8), (1.7, 0.8))
        P.off = v(0, 0.06 * f, -0.40 * k - 0.10 * f)
        P.spine = E(0.22 * k + 0.45 * f, 0, 0.20 * f)
        P.chest = E(0.20 * k + 0.35 * f, 0.3 * f, 0.15 * f)
        P.head = E(0.55 * f, 0.4 * f, 0.55 * f)
        both(-0.18 * f, -0.10 * f, 0.14 * f)
        lift, fwd, bend = -0.55 * f, 0.5 * f, -0.6 * f
        lag = f
    elif name == "spawn":  # sube enroscado, gira y se despliega placa por placa
        k = arc(x, (0, 0), (1.0, 1), (1.7, 1))
        g = arc(x, (0, 0), (0.7, 0), (1.45, 1), (1.7, 1))
        P.root_off = v(0, 0, -1.55 * (1 - k))
        P.root = E(0, TAU * k, 0)
        turn = arc(x, (0, 0), (1.7, 2))
        P.head = E(0.6 * (1 - g))
        P.chest = E(0.25 * (1 - g))
        both(0.25 * (1 - g), 0.0, -0.06 * (1 - g))
        lift, fwd, bend = -0.5 * (1 - g), 0.8 * (1 - g), 0.6 * (1 - g)
    P.local["orbita"] = E(0.55 * lag, TAU / 3 * turn, 0.25 * lag)
    for side, sx in (("l", 1), ("r", -1)):
        P.local[f"fino_{side}"] = E(0, -sx * fwd * 0.7, -sx * lift * 0.55)
        P.local[f"fino2_{side}"] = E(0, -sx * (fwd * 0.3 + bend * 0.25), -sx * bend * 0.5)
    return P
