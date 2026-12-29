"""Archimaga Selene: una mujer alta, pálida, de pelo ceniza largo (el mismo que en la ciudad), que flota a un palmo del piso. Vestido de noche con ruedo
de vacío, mangas enormes, cuello alto de plata, tiara de medialuna, bastón con un anillo que encierra un agujero negro y un aro
roto a la espalda (por ahí mira del otro lado). Esquirlas y un orbe cautivo en órbita."""
import math

import numpy as np

import bipedo as bp
import core
import garb
import sdf
from bipedo import E, arc, v
from fam_util import hand, ring, sleeve

J = dict(root=(0, 0, 0), hips=(0, 0, 1.24), spine=(0, 0, 1.38), chest=(0, 0.01, 1.56), head=(0, -0.01, 1.94))
J.update({"upperarm.l": (0.19, 0, 1.80), "lowerarm.l": (0.31, 0.02, 1.51), "hand.l": (0.38, -0.08, 1.24),
          "handslot.l": (0.39, -0.11, 1.16),
          "upperarm.r": (-0.19, 0, 1.80), "lowerarm.r": (-0.34, 0.02, 1.51), "hand.r": (-0.45, -0.12, 1.26),
          "handslot.r": (-0.47, -0.15, 1.19)})
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperleg.{s}": (x * 0.10, 0, 1.18), f"lowerleg.{s}": (x * 0.11, -0.03, 0.70),
              f"foot.{s}": (x * 0.11, 0.02, 0.24), f"toes.{s}": (x * 0.11, -0.10, 0.15)})
ORB = np.array((0.78, 0.05, 2.02))
EXTRA = {"orbita": ("chest", (0, 0, 1.6), (0, 0, 1.85)), "aro": ("chest", (0, 0.34, 1.98), (0, 0.34, 2.2)),
         "pelo": ("head", (0, 0.10, 2.06), (0, 0.22, 1.66))}
GLOW = "b06cff"


def build(cid="archimaga_selene"):
    c = core.Creature(cid, tex=1536, emis=5.0)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -0.62, 1.80), (0, 0, 1.45)
    c.core, c.core_bone, c.light = (0, -0.20, 1.74), "chest", GLOW
    H = {k: np.array(x, float) for k, x in J.items()}
    c.mats = dict(
        robe=dict(c="2a2456", c2="141030", c2s=5.0, kind="cloth", rough=0.9, hem_glow=GLOW, burn_hem=0.08, cav=0.6,
                  trim="aab2d8"),
        under=dict(c="4b3f86", c2="2a2456", kind="cloth", rough=0.85, trim="c8cce0"),
        cape=dict(c="191332", c2="0b0818", kind="cloth", rough=0.95, hem_glow=GLOW, burn_hem=0.10),
        silver=dict(c="c4c8da", kind="metal", rough=0.3, metal=0.95, rust="3c3a66", rusty=0.45, hi=1.0),
        skin=dict(c="d9c6c4", c2="b79aa6", c2s=9.0, kind="hide", rough=0.5, bump=0.25, cav=0.45, hi=0.3),
        lips=dict(c="6a3a68", rough=0.35),
        hair=dict(c="c4beb6", c2="8b8490", c2s=26.0, rough=0.42, hi=0.9, cav=0.6),
        wood=dict(c="241c33", c2="3a2c4c", kind="bone", rough=0.6, bump=1.2),
        dark=dict(c="0c0814", kind="hide", rough=0.9),
        eye=dict(c=GLOW, glow=("d6a8ff", 1.1)),
        void=dict(c="180a30", c2="05020c", c2s=10.0, rough=0.15, hi=1.0, crack_glow=(GLOW, 8.0, 0.09, 0.3)),
        vglow=dict(c=GLOW, glow=(GLOW, 1.1)))

    def part(name, bone, tris, mat, voxel=0.006, k=0.01, noise=(), **kw):
        return c.body(name, voxel, tris, mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)

    # ---- cabeza: cara de mujer (frente, pómulos, nariz, labios, mentón), orejas tapadas por el pelo
    hd = part("cara", "head", 1900, "skin", 0.0042, 0.02)
    hd.ell((0, -0.005, 2.075), (0.087, 0.100, 0.108))
    hd.ell((0, -0.035, 2.020), (0.068, 0.070, 0.062))
    hd.ell((0, -0.078, 1.985), (0.027, 0.026, 0.024))
    for x in (-1, 1):
        hd.ell((x * 0.043, -0.072, 2.040), (0.030, 0.028, 0.022))
        hd.ell((x * 0.034, -0.102, 2.075), (0.022, 0.020, 0.013), sub=True, k=0.008)
    hd.cap((0, -0.098, 2.082), (0, -0.112, 2.043), 0.008, 0.012, k=0.008)
    hd.ell((0, -0.097, 2.012), (0.026, 0.012, 0.008), mat="lips", k=0.004)
    hd.ell((0, -0.095, 1.999), (0.021, 0.012, 0.008), mat="lips", k=0.004)
    nk = part("cuello", "head", 260, "skin", 0.005, 0.012)
    nk.cap((0, 0.0, 1.86), (0, -0.004, 2.0), 0.042, 0.036)
    ey = part("ojos", "head", 120, "eye", 0.0028, 0.001)
    for x in (-1, 1):
        ey.ell((x * 0.034, -0.090, 2.074), (0.014, 0.008, 0.0065))
    for x in (-1, 1):
        c.sheet(sdf.tube(f"ceja{x}", [(x * 0.014, -0.104, 2.092), (x * 0.036, -0.103, 2.099), (x * 0.060, -0.085, 2.095)],
                         [0.004, 0.0038, 0.0015], "head", "hair", seg=4))
    # ---- pelo: casco, dos mechones a los lados de la cara y una cabellera que flota hacia atrás
    cap = part("pelo_casco", "head", 1100, "hair", 0.005, 0.02, ((0.004, 45, 3),))
    cap.ell((0, 0.018, 2.100), (0.106, 0.112, 0.112))
    cap.ell((0, -0.105, 2.050), (0.078, 0.085, 0.112), sub=True, k=0.012)
    cap.ell((0, 0.075, 2.02), (0.080, 0.070, 0.105))
    rng = np.random.default_rng(3)
    locks = []
    for x in (-1, 1):
        for i in range(3):
            locks.append(sdf.tube(f"mechon{x}{i}", [(x * (0.075 + 0.008 * i), -0.055 + 0.025 * i, 2.13), (x * (0.105 + 0.012 * i), -0.065 + 0.02 * i, 2.02),
                                                    (x * (0.11 + 0.02 * i), -0.10 + 0.02 * i, 1.86), (x * (0.13 + 0.03 * i), -0.13 + 0.01 * i, 1.66 - 0.05 * i)],
                                  [0.017, 0.016, 0.012, 0.002], "head", "hair", seg=5))
    for i in range(17):
        a = math.radians(95 + i * 170 / 16)
        d = np.array((math.sin(a), -math.cos(a), 0.0))
        top = d * 0.090 + (0, 0.02, 2.12)
        wave = rng.uniform(-0.04, 0.04)
        pts = [top, d * 0.13 + (wave, 0.07, 1.96), d * 0.17 + (-wave, 0.20, 1.74), d * 0.23 + (wave, 0.33, 1.52 + rng.uniform(-0.14, 0.10)),
               d * 0.30 + (-wave, 0.45, 1.38 + rng.uniform(-0.20, 0.16))]
        locks.append(sdf.tube(f"cabello{i}", pts, [0.024, 0.028, 0.022, 0.013, 0.002], ["head", "head", "pelo", "pelo", "pelo"],
                              "hair", seg=5))
    c.sheet(locks)
    # ---- tiara de medialuna y cuello alto de plata
    tiara = [sdf.tube("tiara", ring((0, 0.0, 2.155), 0.098, 0.106, 30), 0.008, "head", "silver", seg=5, closed=True)]
    horn = [(0.19 * math.sin(a), -0.085, 2.355 - 0.19 * math.cos(a)) for a in np.linspace(-2.15, 2.15, 27)]
    tiara.append(sdf.tube("luna", horn, [0.002 + 0.022 * math.cos(a * 0.70) ** 2 for a in np.linspace(-2.15, 2.15, 27)], "head",
                          "silver", seg=6))
    tiara.append(sdf.shard("gema", (0, -0.112, 2.14), (0, -0.118, 2.225), 0.022, "head", "vglow", seg=5, seed=2))
    c.sheet(tiara)
    collar = []
    for i, (ang, h, w) in enumerate(((75, 0.14, 0.036), (105, 0.23, 0.045), (140, 0.34, 0.050), (180, 0.40, 0.052), (220, 0.34, 0.050),
                                     (255, 0.23, 0.045), (285, 0.14, 0.036))):
        a = math.radians(ang)
        d = np.array((math.sin(a), -math.cos(a), 0.0))
        side = np.array((math.cos(a), math.sin(a), 0.0))
        lo, mid, tip = d * 0.11 + (0, 0, 1.80), d * 0.19 + (0, 0, 1.80 + h * 0.55), d * (0.21 + h * 0.2) + (0, 0, 1.80 + h)
        V, F = [], []
        for p, ww in ((lo, w), (mid, w * 0.85), (tip, w * 0.06)):
            V += [p - side * ww, p + d * 0.012, p + side * ww, p - d * 0.008]
        for row in range(2):
            for k in range(4):
                p0, p1 = row * 4 + k, row * 4 + (k + 1) % 4
                F.append((p0, p0 + 4, p1 + 4, p1))
        F += [(0, 1, 2, 3), (11, 10, 9, 8)]
        collar.append(sdf.Sheet(f"cuello{i}", V, F, [{"chest": 1.0}] * len(V), "silver", smooth_=False, edge=[0.02, 9, 0.02, 9] * 3))
    c.sheet(collar)
    c.sheet(sdf.tube("gola", ring((0, 0.01, 1.83), 0.14, 0.115, 36), 0.016, "chest", "silver", seg=6, closed=True))
    # ---- torso entallado, hombros y corsé
    tr = part("talle", "chest", 1400, "under", 0.008, 0.05)
    tr.ell((0, 0.01, 1.68), (0.135, 0.095, 0.15))
    for x in (-1, 1):
        tr.ell((x * 0.056, -0.055, 1.695), (0.056, 0.052, 0.050))
    tr.cap((-0.15, 0.01, 1.785), (0.15, 0.01, 1.785), 0.048)
    tr.cap((0, 0.01, 1.40), (0, 0.01, 1.58), 0.078, 0.11)
    tr.cap((0, -0.01, 1.83), (0, 0, 1.87), 0.055, 0.045, mat="skin")
    bro = part("broche", "chest", 260, "silver", 0.004, 0.004)
    bro.torus((0, -0.118, 1.74), 0.040, 0.009, (90, 0, 0))
    bro.ell((0, -0.112, 1.74), (0.024, 0.016, 0.024), mat="vglow")
    for i in range(4):
        z = 1.63 - 0.065 * i
        c.sheet(sdf.tube(f"corse{i}", ring((0, 0.01, z), 0.130 - 0.012 * i, 0.103 - 0.006 * i, 30), 0.007, "chest" if z > 1.5 else "spine",
                         "silver", seg=4, closed=True))
    c.sheet(sdf.tube("faja", ring((0, 0.005, 1.38), 0.100, 0.092, 30), 0.024, "spine", "dark", seg=6, closed=True))
    c.sheet(sdf.chain("cinta", (-0.09, -0.10, 1.37), (0.09, -0.10, 1.37), "spine", "silver", link=0.035, thick=0.005, sag=0.13))
    # ---- vestido: falda larga que se abre en jirones, sobrefalda abierta adelante y manto a la espalda
    c.sheet(garb.robe("vestido", J, [(1.40, 0.10, 0.092, 0.0), (1.20, 0.16, 0.135, 0.0), (0.80, 0.17, 0.165, 0.01),
                                     (0.42, 0.27, 0.27, 0.03), (0.13, 0.43, 0.45, 0.08)],
                      "robe", folds=0.030, nfold=12, nu=88, nv=36, ragged=0.24, seed=4, follow=0.35))
    c.sheet(garb.robe("sobrefalda", J, [(1.39, 0.115, 0.107, 0.0), (1.18, 0.19, 0.165, 0.0), (0.72, 0.24, 0.24, 0.03),
                                        (0.26, 0.42, 0.44, 0.10)],
                      "under", folds=0.025, nfold=9, nu=64, nv=26, ragged=0.42, seed=8, follow=0.35, arc=(0.62, math.tau - 0.62)))
    for i, x0 in enumerate((-0.55, 0.55)):
        c.sheet(garb.robe(f"cinta_f{i}", J, [(1.36, 0.11, 0.115, 0.0), (0.90, 0.20, 0.215, 0.0), (0.34, 0.30, 0.37, 0.05)], "cape",
                          folds=0.0, arc=(x0 * 0.5 - 0.09, x0 * 0.5 + 0.09), nu=5, nv=18, ragged=0.35, seed=15 + i, follow=0.35))
    c.sheet(sdf.cloth("manto", lambda u, k: ((u - 0.5) * 2 * (0.17 + 0.48 * k),
                                             0.085 + 0.50 * k ** 1.4 - 0.12 * (abs(u - 0.5) * 2) ** 2 * (1 - k) + 0.03 * math.sin(u * 23) * k,
                                             1.80 - 1.52 * k), 30, 28,
                      lambda p, u, k: {"chest": float(max(0.0, 1 - k * 2.2)), "hips": float(min(1.0, k * 2.2))}, "cape",
                      ragged=0.30, seed=21, holes=0.07))
    # ---- brazos: manga de campana, antebrazo y manos de dedos largos
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        sleeve(c, f"manga_{s}", [a + (-x * 0.03, 0, 0.0), e, e + (h - e) * 0.62], [0.052, 0.058, 0.145],
               [f"upperarm.{s}", f"lowerarm.{s}"], "robe", seg=22, n=10, ragged=0.20, seed=5 + x)
        fa = part(f"antebrazo_{s}", f"lowerarm.{s}", 260, "skin", 0.0045)
        fa.cap(e + (h - e) * 0.25, h, 0.028, 0.019)
        c.sheet(sdf.tube(f"brazal_{s}", ring(e + (h - e) * 0.80, 0.027, 0.027, 16), 0.006, f"lowerarm.{s}", "silver", seg=4, closed=True))
        hand(c, f"mano_{s}", f"hand.{s}", h, down=(0, -0.35, -1), side=(0, -1, 0), tris=520, size=1.0, claw=0.02)
        sh = part(f"hombrera_{s}", f"upperarm.{s}", 420, "silver", 0.0048)
        sh.ell(a + (x * 0.03, 0, 0.012), (0.078, 0.082, 0.050), (0, x * 22, 0))
        sh.ell(a + (x * 0.03, 0, -0.022), (0.070, 0.090, 0.040), (0, x * 22, 0), sub=True, k=0.004, mat="dark")
        ft = part(f"pie_{s}", f"foot.{s}", 160, "dark", 0.006, 0.02)
        ft.cap((x * 0.11, 0.02, 0.24), (x * 0.11, -0.09, 0.14), 0.036, 0.018)
    # ---- bastón: vara retorcida y un anillo de plata con un agujero negro adentro
    h = H["hand.r"] + (-0.01, -0.03, -0.07)
    pts = [h + (0.018 * math.sin(k * 2.6), 0.018 * math.cos(k * 2.6), k) for k in np.linspace(-0.95, 0.98, 26)]
    c.sheet(sdf.tube("vara", pts, [0.010] + [0.022] * 24 + [0.030], "hand.r", "wood", seg=7))
    for z in (-0.95, -0.55, 0.16, 0.34, 0.95):
        c.sheet(sdf.tube(f"virola{int(z * 100)}", ring(h + (0, 0, z), 0.031, 0.031, 16), 0.009, "hand.r", "silver", seg=4, closed=True))
    top = h + (0, 0, 1.22)
    for i, r in enumerate((0.215, 0.165)):
        c.sheet(sdf.tube(f"anillo{i}", [top + (r * math.sin(a), 0.012 * i, -r * math.cos(a)) for a in np.linspace(-2.75 + i * 2.6, 2.75 + i * 2.6, 40)],
                         [0.004 + 0.016 * math.cos(q) ** 2 for q in np.linspace(-1.35, 1.35, 40)], "hand.r", "silver", seg=6))
    bh = part("agujero", "hand.r", 520, "void", 0.0055, 0.004, ((0.008, 26, 2),))
    bh.ell(top, (0.078, 0.078, 0.078))
    c.sheet(sdf.tube("disco", [top + (0.125 * math.sin(a), 0.070 * math.cos(a), 0.038 * math.cos(a) + 0.02 * math.sin(a))
                               for a in np.linspace(0, math.tau, 40)[:-1]], 0.009, "hand.r", "vglow", seg=4, closed=True))
    c.sheet([sdf.shard(f"punta{i}", top + d, top + d * 1.9, 0.022, "hand.r", "silver", seed=i)
             for i, d in enumerate((v(0, 0, 0.19), v(0.165, 0, 0.11), v(-0.165, 0, 0.11)))])
    # ---- aro roto a la espalda: la puerta por la que mira
    halo = []
    for i, (a0, a1) in enumerate(((-2.45, -1.15), (-0.85, 0.55), (0.80, 1.35), (1.60, 2.45))):
        arcp = [(0.56 * math.sin(a), 0.36, 1.98 + 0.56 * math.cos(a)) for a in np.linspace(a0, a1, 18)]
        halo.append(sdf.tube(f"aro{i}", arcp, [0.004] + [0.022] * 16 + [0.004], "aro", "silver", seg=6))
        halo.append(sdf.tube(f"aro_luz{i}", [(p[0] * 0.9, p[1], 1.98 + (p[2] - 1.98) * 0.9) for p in arcp], 0.006, "aro", "vglow", seg=4))
    for i, a in enumerate((-2.3, -1.6, -0.95, -0.15, 0.65, 1.5, 2.2)):
        d = np.array((math.sin(a), 0.0, math.cos(a)))
        p = np.array((0, 0.36, 1.98)) + d * 0.58
        halo.append(sdf.shard(f"aro_pico{i}", p, p + d * (0.16 + 0.10 * (i % 2)), 0.030, "aro", "void", seed=i + 4))
    c.sheet(halo)
    # ---- orbe cautivo en su jaula y esquirlas de vacío en órbita
    orb = part("orbe", "orbita", 620, "void", 0.0055, 0.004, ((0.010, 22, 3),))
    orb.ell(ORB, (0.085, 0.085, 0.085))
    for i in range(3):
        a = math.pi * i / 3
        c.sheet(sdf.tube(f"jaula{i}", [ORB + (0.13 * math.sin(t) * math.cos(a), 0.13 * math.sin(t) * math.sin(a), 0.13 * math.cos(t))
                                       for t in np.linspace(0, math.tau, 26)[:-1]], 0.007, "orbita", "silver", seg=4, closed=True))
    rng = np.random.default_rng(11)
    shards = []
    for i in range(14):
        a = math.tau * i / 14 + 0.2
        if abs(math.sin(a) - 1) < 0.1:
            continue
        p = np.array((0.82 * math.sin(a), 0.70 * math.cos(a), 1.10 + 0.55 * (i % 3) * 0.55 + rng.uniform(-0.1, 0.1)))
        d = rng.uniform(-0.6, 0.6, 3) + (0, 0, 1)
        shards.append(sdf.shard(f"esq{i}", p, p + d / np.linalg.norm(d) * rng.uniform(0.09, 0.19), 0.032, "orbita", "void", seed=i))
    c.sheet(shards)

    c.clips = lambda rig: bp.clips(rig, lambda *a: pose(rig, *a), ground=c.ground, dur=DUR)
    return c


DUR = dict(idle=4.0, walk=1.8, run=1.0, death=2.2, spawn=2.0, taunt=2.4)
FLOAT = 0.14


def pose(rig, name, t, x):
    """Flota: no camina, se desliza con las piernas colgando. El bastón siempre derecho salvo cuando lo usa."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    rest = dict(l=v(0.02, -0.08, 0.06), r=v(-0.05, -0.04, 0.02))
    P.hand["l"], P.hand["r"] = rest["l"].copy(), rest["r"].copy()
    tilt = E(0.0)                   # inclinación del bastón respecto del pecho
    turn, hair, halo, float_ = t, 0.0, 0.0, FLOAT
    legs = 0.0                      # cuánto se le van las piernas hacia atrás al desplazarse
    P.chest, P.head = E(-0.03), E(0.04)

    def add(side, dx, dy, dz):
        P.hand[side] = rest[side] + v(dx, dy, dz)

    if name == "idle":
        b = s(TAU * t)
        float_ = FLOAT + 0.045 * b
        P.chest = E(-0.03 + 0.02 * s(TAU * t + 1), 0.04 * s(TAU * t))
        P.head = E(0.02, 0.16 * s(TAU * t + 2), 0.08 * s(TAU * t))
        add("l", 0.04 * b, -0.03 * b, 0.07 * s(TAU * t + 1.4))
        add("r", 0, 0, 0.02 * b)
        hair, halo = 0.10 * s(TAU * t - 1), 0.12 * s(TAU * t + 2)
        legs = 0.10 + 0.04 * b
    elif name in ("walk", "run"):
        fast = name == "run"
        b = s(TAU * t)
        float_ = FLOAT + (0.03 if fast else 0.02) * s(2 * TAU * t)
        P.spine = E(0.30 if fast else 0.09)
        P.chest = E(0.08 if fast else 0.0, 0.07 * b)
        P.head = E(-0.28 if fast else -0.04, -0.05 * b)
        add("l", 0.14 if fast else 0.05, 0.30 if fast else 0.04, 0.10 + 0.04 * b)
        add("r", -0.02, 0.16 if fast else 0.02, 0.05)
        tilt = E(0.45 if fast else 0.10)
        legs = (0.85 if fast else 0.35) + 0.06 * b
        hair, halo = (0.75 if fast else 0.30) + 0.08 * s(2 * TAU * t), 0.1 * b
        turn = t * (2 if fast else 1)
    elif name == "attack_a":    # golpe seco de bastón, de arriba hacia abajo
        g = arc(x, (0, 0), (0.70, 1), (0.88, 1.05), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.0, 1), (1.18, 1), (1.45, 0))
        add("r", 0.02 * g, 0.06 * g - 0.34 * go, 0.52 * g + 0.10 * go)
        add("l", 0.10 * g, -0.08 * g, 0.10 * g)
        tilt = E(-0.55 * g + 1.25 * go)
        P.spine, P.chest = E(0.16 * go), E(-0.03 - 0.12 * g + 0.20 * go, -0.25 * g + 0.25 * go)
        legs, hair = 0.25 * go, 0.4 * go
    elif name == "attack_b":    # barrido del bastón a lo ancho
        g = arc(x, (0, 0), (0.70, 1), (0.88, 1), (1.02, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.02, 1), (1.2, 0.9), (1.45, 0))
        add("r", -0.30 * g + 0.45 * go, 0.05 * g - 0.38 * go, 0.34 * g + 0.20 * go)
        add("l", 0.20 * go, 0.12 * go, 0.05)
        tilt = E(0.3 * g + 1.2 * go, 0, -1.0 * g + 0.6 * go)
        P.chest = E(-0.03, -0.65 * g + 0.60 * go)
        P.head = E(0.04, 0.4 * g - 0.35 * go)
        legs, hair = 0.2, 0.3 * go
    elif name == "attack_c":    # las dos manos juntan un agujero entre ellas y lo sueltan
        g = arc(x, (0, 0), (0.75, 1), (0.9, 1), (1.02, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.02, 1), (1.22, 0.9), (1.45, 0))
        add("l", -0.24 * g - 0.10 * go, -0.26 * g - 0.42 * go, 0.34 * g + 0.40 * go)
        add("r", 0.20 * g + 0.14 * go, -0.16 * g - 0.34 * go, 0.20 * g + 0.34 * go)
        tilt = E(0.4 * g + 0.9 * go, 0, 0.3 * g)
        P.chest = E(-0.03 - 0.10 * g + 0.16 * go)
        P.off = v(0, -0.10 * go, 0)
        legs, hair, halo = 0.35 * go, -0.2 * g + 0.5 * go, TAU / 4 * go
    elif name == "cast":        # apunta la izquierda abierta, palma al frente
        k = arc(x, (0, 0), (0.70, 1), (1.15, 1), (1.45, 0))
        rec = arc(x, (0, 0), (0.95, 0), (1.02, 1), (1.3, 0))
        add("l", -0.20 * k, -0.52 * k + 0.12 * rec, 0.52 * k)
        add("r", -0.10 * k, 0.06 * k, 0.14 * k)
        tilt = E(-0.15 * k)
        P.wrist["l"] = E(-1.3 * k)
        P.chest = E(-0.03 - 0.10 * rec, -0.30 * k)
        P.head = E(0.04, 0.22 * k)
        float_ = FLOAT + 0.05 * k
        legs, hair, halo = 0.2 * k, 0.45 * rec, TAU / 6 * k
    elif name in ("cast_big", "summon"):   # sube, abre los brazos como un eclipse y lo cierra
        k = arc(x, (0, 0), (0.80, 1), (0.92, 1), (1.45, 0))
        go = arc(x, (0, 0), (0.92, 0), (1.02, 1), (1.22, 1), (1.45, 0))
        add("l", 0.32 * k - 0.04 * go, -0.08 * k - 0.30 * go, 0.82 * k - 0.45 * go)
        add("r", -0.30 * k + 0.04 * go, -0.08 * k - 0.30 * go, 0.72 * k - 0.40 * go)
        tilt = E(-0.2 * k + 0.6 * go, 0, -0.35 * k)
        P.spine, P.chest = E(-0.12 * k + 0.14 * go), E(-0.03 - 0.16 * k + 0.16 * go)
        P.head = E(0.04 - 0.40 * k + 0.30 * go)
        float_ = FLOAT + 0.45 * k - 0.20 * go
        legs, hair, halo = 0.30 * k, -0.4 * k + 0.6 * go, TAU * arc(x, (0, 0), (1.45, 1))
        turn = arc(x, (0, 0), (1.45, 2))
    elif name == "taunt":       # una vuelta entera sobre sí misma, el manto y el pelo detrás
        k = arc(t, (0, 0), (0.15, 0), (0.75, 1), (1, 1))
        up = arc(t, (0, 0), (0.2, 1), (0.78, 1), (1, 0))
        P.root = E(0, TAU * k)
        float_ = FLOAT + 0.25 * up
        add("l", 0.30 * up, -0.10 * up, 0.40 * up)
        add("r", -0.20 * up, -0.05 * up, 0.30 * up)
        P.head = E(0.04 - 0.14 * up, 0, 0.18 * up)
        legs, hair, halo, turn = 0.3 * up, 0.9 * up, -TAU * k, t * 3
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        P.spine, P.chest = E(-0.16 * k), E(-0.03 - 0.14 * k, 0.24 * k)
        P.head = E(0.04 - 0.3 * k, -0.25 * k, 0.2 * k)
        P.off = v(0, 0.14 * k, 0)
        add("l", 0.22 * k, 0.06 * k, 0.24 * k)
        add("r", -0.14 * k, 0.08 * k, 0.10 * k)
        legs, hair = -0.35 * k, -0.5 * k
    elif name == "stagger":     # pierde la altura, se apoya en el bastón
        k = arc(t, (0, 0), (0.2, 1), (0.75, 0.9), (1, 0))
        float_ = FLOAT * (1 - k)
        P.spine = E(0.24 * k, 0, 0.12 * k)
        P.chest = E(-0.03 + 0.26 * k, -0.2 * k)
        P.head = E(0.04 + 0.34 * k, 0, 0.3 * k * s(t * 9))
        P.off = v(0.04 * k * s(t * 7), 0.05 * k, -0.14 * k)
        add("r", 0.14 * k, -0.22 * k, 0.04 * k)
        add("l", -0.16 * k, -0.20 * k, 0.16 * k)
        legs, hair, halo = -0.1 * k, 0.3 * k * s(t * 6), 0.6 * k * s(t * 8)
    elif name == "block":
        k = min(1.0, t * 2.4)
        add("r", 0.24 * k, -0.30 * k, 0.28 * k)
        add("l", -0.32 * k, -0.36 * k, 0.42 * k)
        tilt = E(0, 0, 0.55 * k)
        P.head = E(0.04 + 0.2 * k)
        legs = 0.2 * k
    elif name == "dodge":       # se desvanece hacia atrás
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        P.off = v(0, 0.28 * k, 0)
        P.spine = E(0.22 * k)
        float_ = FLOAT + 0.10 * k
        add("l", 0.2 * k, -0.2 * k, 0.2 * k)
        legs, hair, turn = -0.7 * k, -0.9 * k, t * 2
    elif name == "death":       # la sostiene el vacío un momento y la suelta: cae de rodillas y de bruces
        up = arc(x, (0, 0), (0.55, 1), (0.85, 1), (1.25, 0), (2.2, 0))
        k = arc(x, (0, 0), (0.9, 0), (1.35, 1), (2.2, 1))
        f = arc(x, (0, 0), (1.2, 0), (1.75, 1), (1.87, 0.94), (2.0, 1), (2.2, 1))
        float_ = FLOAT * (1 - k) + 0.35 * up
        P.off = v(0, 0, -0.62 * k)
        P.root = E(0.92 * f)
        P.spine = E(-0.25 * up + 0.20 * k)
        P.chest = E(-0.03 - 0.25 * up + 0.18 * k)
        P.head = E(0.04 - 0.5 * up + 0.40 * k, 0.4 * f)
        add("l", 0.30 * up + 0.25 * f, -0.2 * k - 0.1 * f, 0.30 * up + 0.3 * f)
        add("r", -0.25 * up - 0.20 * f, -0.2 * k, 0.20 * up + 0.2 * f)
        tilt = E(1.3 * f, 0, -0.4 * f)
        legs, hair, halo, turn = 0.3 * up, -0.6 * up + 0.5 * f, TAU / 2 * f, x * 0.7 * (x < 1.2) + 0.84 * (x >= 1.2)
    elif name == "spawn":       # sale de la grieta plegada y se abre
        k = arc(x, (0, 0), (1.1, 1), (2.0, 1))
        g = arc(x, (0, 0), (0.8, 0), (1.7, 1), (2.0, 1))
        float_ = FLOAT + 1.6 * (1 - k) ** 2
        P.root = E(0, TAU * k)
        P.spine = E(0.30 * (1 - g))
        P.head = E(0.04 + 0.5 * (1 - g))
        add("l", -0.26 * (1 - g), -0.26 * (1 - g), 0.45 * (1 - g))
        add("r", 0.20 * (1 - g), -0.22 * (1 - g), 0.30 * (1 - g))
        legs, hair, halo, turn = 0.5 * (1 - g), 1.0 * (1 - k), TAU * g, x
    if name != "death":
        P.root_off = v(0, 0, float_)
    else:
        P.root_off = v(0, 0, max(0.0, float_))
    for side, extra in (("l", 0.0), ("r", 0.12)):
        P.foot[side] = v(0, 0.30 * legs + extra * legs, 0.16 * abs(legs) + extra * 0.2)
        P.sole[side] = 0.55 + 0.35 * legs
    D = bp.solve(rig, P)[0]
    P.wrist["r"] = D[rig.ix["lowerarm.r"]].T @ D[rig.ix["chest"]] @ tilt
    P.local["orbita"] = E(0, TAU / 7 * turn if name != "idle" else TAU * t / 7)
    P.local["aro"] = E(0, 0, halo * 0.25)
    P.local["pelo"] = E(hair * 0.55, 0.06 * s(TAU * t))
    return P
