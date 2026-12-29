"""El Primer Arcanista: el hechizo que nunca terminó de decirse. Una figura de tres metros y medio escrita entera: túnica de
páginas, estola de renglones, máscara sin boca suelta sobre el cuello, un anillo de runas al que le falta un tramo, dos brazos
de tinta, dos brazos chicos de más que sostienen el libro abierto en el pecho, un cálamo como lanza y hojas que giran."""
import math

import numpy as np

import bipedo as bp
import core
import garb
import sdf
from bipedo import E, arc, v
from fam_util import hand, ring, sleeve

J = dict(root=(0, 0, 0), hips=(0, 0, 1.80), spine=(0, 0, 2.02), chest=(0, 0.02, 2.34), head=(0, -0.04, 3.14))
J.update({"upperarm.l": (0.46, 0, 2.82), "lowerarm.l": (0.80, 0.04, 2.24), "hand.l": (1.00, -0.16, 1.72),
          "handslot.l": (1.04, -0.20, 1.58),
          "upperarm.r": (-0.46, 0, 2.82), "lowerarm.r": (-0.86, 0.04, 2.26), "hand.r": (-1.14, -0.18, 1.76),
          "handslot.r": (-1.20, -0.22, 1.63)})
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperleg.{s}": (x * 0.19, 0, 1.70), f"lowerleg.{s}": (x * 0.21, -0.05, 1.00),
              f"foot.{s}": (x * 0.22, 0.03, 0.30), f"toes.{s}": (x * 0.22, -0.20, 0.17)})
HALO = np.array((0.0, 0.34, 3.36))
EXTRA = {"anillo": ("chest", tuple(HALO), tuple(HALO + (0, 0, 0.3))),
         "orbita": ("chest", (0, 0, 2.3), (0, 0, 2.6)), "orbita2": ("chest", (0, 0, 2.6), (0, 0, 2.9))}
THIN = dict(l=((0.30, -0.02, 2.46), (0.50, -0.32, 2.14), (0.24, -0.60, 2.20)),
            r=((-0.30, -0.02, 2.46), (-0.50, -0.32, 2.14), (-0.24, -0.60, 2.20)))
for s, (a, e, h) in THIN.items():
    EXTRA[f"fino_{s}"] = ("chest", a, e)
    EXTRA[f"fino2_{s}"] = (f"fino_{s}", e, h)
INK = "ff3fb4"


def build(cid="primer_arcanista"):
    c = core.Creature(cid, tex=1536, emis=5.0)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -0.90, 2.55), (0, 0, 2.0)
    c.core, c.core_bone, c.light = (0, -0.50, 2.50), "chest", INK
    H = {k: np.array(x, float) for k, x in J.items()}
    c.mats = dict(
        page=dict(c="cbbd9c", c2="9a8767", c2s=3.0, kind="cloth", rough=0.92, script=("2a1630", 17), burn_hem=0.09, hem_glow=INK,
                  cav=0.7),
        stole=dict(c="4a1f3e", c2="2a1026", kind="cloth", rough=0.85, script=("ff9ad8", 11), trim="b9924e"),
        ink=dict(c="15101f", c2="241530", c2s=6.0, rough=0.3, hi=0.9, bump=1.3, crack_glow=(INK, 5.0, 0.028, -0.1)),
        dark=dict(c="0a0710", kind="hide", rough=0.85),
        gold=dict(c="b9924e", kind="metal", rough=0.34, metal=0.95, rust="3a2b3c", rusty=0.55, hi=1.0),
        mask=dict(c="e2dac6", c2="b4a890", c2s=7.0, kind="bone", rough=0.55, bump=0.7, crack_glow=(INK, 6.0, 0.018, 0.05)),
        leather=dict(c="3a1f22", kind="hide", rough=0.6),
        rune=dict(c=INK, glow=(INK, 1.0)),
        hot=dict(c="ffd0ee", glow=("ffc0e8", 1.3)))

    def part(name, bone, tris, mat, voxel=0.011, k=0.015, noise=((0.004, 18, 2),), **kw):
        return c.body(name, voxel, tris, mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)

    # ---- torso de tinta y cuello cortado: la máscara flota sobre él
    tr = part("torso", "chest", 1100, "ink", 0.018, 0.08, ((0.012, 9, 3),))
    tr.ell((0, 0.02, 2.62), (0.34, 0.24, 0.32))
    tr.cap((-0.36, 0.02, 2.82), (0.36, 0.02, 2.82), 0.13)
    tr.cap((0, 0.02, 2.02), (0, 0.02, 2.44), 0.15, 0.24)
    nk = part("cuello", "chest", 420, "ink", 0.010)
    nk.cap((0, 0.0, 2.86), (0, -0.02, 3.00), 0.10, 0.045)
    for i, z in enumerate((3.02, 3.08)):
        c.sheet(sdf.tube(f"gota{i}", ring((0, -0.03, z), 0.07 - 0.02 * i, 0.07 - 0.02 * i, 18), 0.012, "head", "rune", seg=4, closed=True))
    mk = part("mascara", "head", 1900, "mask", 0.0075, 0.02)
    mk.ell((0, -0.07, 3.40), (0.19, 0.15, 0.28))
    mk.ell((0, -0.11, 3.20), (0.10, 0.09, 0.11))
    mk.ell((0, 0.08, 3.40), (0.21, 0.19, 0.30), sub=True, k=0.02, mat="dark")
    mk.cap((0, -0.215, 3.52), (0, -0.245, 3.37), 0.016, 0.028)
    for x in (-1, 1):
        mk.ell((x * 0.078, -0.215, 3.45), (0.052, 0.05, 0.020), (0, x * 12, 0), sub=True, k=0.008, mat="dark")
    ey = part("ojos", "head", 160, "rune", 0.005, 0.001, ())
    for x in (-1, 1):
        ey.ell((x * 0.078, -0.172, 3.45), (0.040, 0.012, 0.010), (0, x * 12, 0))
    # donde iría la boca, la mordaza: tres grapas
    c.sheet([sdf.tube(f"grapa{i}", [(x, -0.19, 3.225 - 0.0 * i), (x, -0.215, 3.26), (x, -0.19, 3.295)], 0.007, "head", "gold", seg=4)
             for i, x in enumerate((-0.05, 0.0, 0.05))])
    # corona de plumas de escribir
    quills = []
    for i, a in enumerate((-1.25, -0.82, -0.40, 0.0, 0.40, 0.82, 1.25)):
        base = np.array((0.17 * math.sin(a), 0.01, 3.40 + 0.23 * math.cos(a)))
        d = np.array((math.sin(a) * 0.9, 0.22, math.cos(a)))
        L = 0.62 - 0.11 * abs(a) + 0.06 * (i % 2)
        quills.append(sdf.shard(f"pluma{i}", base, base + d * L, 0.052, "head", "page" if i % 2 else "stole", seg=4, seed=i))
        quills.append(sdf.tube(f"nervio{i}", [tuple(base), tuple(base + d * L * 1.04)], [0.012, 0.002], "head", "gold", seg=4))
    c.sheet(quills)
    # ---- el anillo sin terminar (le falta el tramo de arriba a la derecha) con sus signos
    def circ(a, r):
        return (HALO[0] + r * math.sin(a), HALO[1], HALO[2] + r * math.cos(a))
    a0, a1 = 1.20, math.tau + 0.25
    for i, (r, th) in enumerate(((0.82, 0.026), (0.66, 0.012))):
        c.sheet(sdf.tube(f"anillo{i}", [circ(a, r) for a in np.linspace(a0, a1 - 0.25 * i, 64)], [0.004] + [th] * 62 + [0.004],
                         "anillo", "gold", seg=6))
    glyphs = []
    for i in range(12):
        a = a0 + 0.15 + (a1 - a0 - 0.5) * i / 11
        d = np.array((math.sin(a), 0.0, math.cos(a)))
        s_ = np.array((math.cos(a), 0.0, -math.sin(a)))
        p = HALO + d * 0.74 + (0, -0.02, 0)
        for k, (u0, v0, u1, v1) in enumerate(((0, -0.05, 0, 0.05), (-0.035, 0.02 * (i % 3 - 1), 0.035, 0.025), (-0.02, -0.04, 0.03, -0.01))):
            glyphs.append(sdf.tube(f"signo{i}_{k}", [tuple(p + s_ * u0 + d * v0), tuple(p + s_ * u1 + d * v1)], 0.008, "anillo", "rune",
                                   seg=4))
    for i, t_ in enumerate((0.12, 0.30, 0.55)):    # el tramo que falta, en pedazos que no llegan
        a = a1 + (a0 + math.tau - a1) * t_
        glyphs.append(sdf.shard(f"resto{i}", circ(a, 0.82), circ(a + 0.09, 0.86 + 0.05 * i), 0.030, "anillo", "gold", seed=i + 3))
    c.sheet(glyphs)
    # ---- hombreras: tomos cerrados con cantoneras
    for s, x in (("l", 1), ("r", -1)):
        a = H[f"upperarm.{s}"]
        for i in range(3):
            book = part(f"tomo_{s}{i}", f"upperarm.{s}", 420, "leather" if i != 1 else "page", 0.010, 0.006, ((0.002, 30, 1),), sharp=35)
            book.box(a + (x * (0.02 + 0.04 * i), 0.02 - 0.02 * i, 0.10 + 0.085 * i), (0.25 - 0.04 * i, 0.22 - 0.02 * i, 0.038),
                     (0, -x * 14, x * (12 - 14 * i)), round_=0.012)
        c.sheet(sdf.chain(f"cadena_{s}", a + (x * 0.22, -0.16, 0.08), (x * 0.20, -0.30, 2.34), f"upperarm.{s}", "gold", link=0.075,
                          thick=0.011, sag=0.16))
    # ---- túnica de páginas, estola y hojas sueltas cosidas en capas
    c.sheet(garb.robe("tunica", J, [(2.60, 0.34, 0.25, 0.0), (2.20, 0.22, 0.18, 0.0), (1.90, 0.20, 0.17, 0.0), (1.55, 0.34, 0.28, 0.0),
                                    (0.90, 0.40, 0.36, 0.02), (0.22, 0.66, 0.62, 0.08)],
                      "page", folds=0.035, nfold=13, nu=80, nv=32, ragged=0.16, seed=2, follow=0.3))
    rng = np.random.default_rng(17)
    for i in range(9):
        a0_ = 0.45 + i * 0.60
        z0 = 1.86 - 0.05 * (i % 3)
        c.sheet(garb.robe(f"hoja_falda{i}", J, [(z0, 0.30, 0.26, 0.0), (z0 - 0.55, 0.47, 0.43, 0.03), (z0 - 1.00 - 0.2 * (i % 2), 0.58, 0.55, 0.07)],
                          "page", folds=0.004, arc=(a0_, a0_ + 0.46), nu=6, nv=12, ragged=0.30, seed=30 + i, follow=0.3))
    for i, x0 in enumerate((-0.30, 0.30)):
        c.sheet(garb.robe(f"estola{i}", J, [(2.78, 0.33, 0.30, 0.0), (2.10, 0.25, 0.23, 0.0), (1.20, 0.43, 0.45, 0.02),
                                            (0.55, 0.57, 0.60, 0.07)],
                          "stole", folds=0.003, arc=(x0 - 0.13, x0 + 0.13), nu=6, nv=28, ragged=0.12, seed=6 + i, follow=0.3))
    c.sheet(sdf.tube("faja", ring((0, 0, 1.92), 0.215, 0.185, 40), 0.045, "spine", "leather", seg=7, closed=True))
    seal = part("sello", "spine", 340, "gold", 0.007, 0.004, ())
    seal.torus((0, -0.21, 1.92), 0.085, 0.020, (90, 0, 0))
    seal.ell((0, -0.205, 1.92), (0.050, 0.030, 0.050), mat="rune")
    c.sheet(sdf.cloth("cola", lambda u, k: ((u - 0.5) * 2 * (0.30 + 0.55 * k),
                                            0.16 + 0.80 * k ** 1.5 - 0.16 * (abs(u - 0.5) * 2) ** 2 * (1 - k) + 0.04 * math.sin(u * 27) * k,
                                            2.78 - 2.55 * k), 28, 30,
                      lambda p, u, k: {"chest": float(max(0.0, 1 - k * 2.0)), "hips": float(min(1.0, k * 2.0))}, "page",
                      ragged=0.26, seed=44, holes=0.08))
    # ---- brazos de tinta con mangas de pergamino y manos largas
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        sleeve(c, f"manga_{s}", [a + (-x * 0.05, 0, 0.0), e, e + (h - e) * 0.35], [0.13, 0.13, 0.25],
               [f"upperarm.{s}", f"lowerarm.{s}"], "page", seg=24, n=10, ragged=0.28, seed=7 + x)
        up = part(f"brazo_{s}", f"upperarm.{s}", 320, "ink", 0.011)
        up.cap(a, e, 0.085, 0.060)
        fa = part(f"antebrazo_{s}", f"lowerarm.{s}", 620, "ink", 0.009)
        fa.cap(e, h, 0.062, 0.046)
        for i, q in enumerate((0.55, 0.70, 0.85)):
            c.sheet(sdf.tube(f"banda_{s}{i}", ring(e + (h - e) * q, 0.068 - 0.005 * i, 0.068 - 0.005 * i, 18), 0.013, f"lowerarm.{s}",
                             "rune" if i == 1 else "gold", seg=4, closed=True))
        hand(c, f"mano_{s}", f"hand.{s}", h, down=(x * 0.15, -0.35, -1), side=(0, -1, 0), mat="ink", tris=900, size=2.1, claw=0.09)
        ft = part(f"pie_{s}", f"foot.{s}", 220, "ink", 0.011, 0.04)
        ft.cap((x * 0.22, 0.02, 0.34), (x * 0.22, -0.12, 0.19), 0.07, 0.022)
    # ---- brazos chicos y el libro abierto
    for s, (a, e, h) in THIN.items():
        a, e, h = (np.array(p, float) for p in (a, e, h))
        u = part(f"fino_{s}", f"fino_{s}", 240, "ink", 0.008)
        u.cap(a, e, 0.050, 0.030)
        f = part(f"fino2_{s}", f"fino2_{s}", 240, "ink", 0.007)
        f.cap(e, h, 0.032, 0.022)
        d = (h - e) / np.linalg.norm(h - e)
        hand(c, f"mano_fina_{s}", f"fino2_{s}", h, down=d, side=(0, 0, 1), mat="ink", tris=420, size=1.0, claw=0.04)
    for x in (-1, 1):
        cover = part(f"tapa{x}", "chest", 260, "leather", 0.008, 0.004, ())
        cover.box((x * 0.155, -0.625, 2.235), (0.155, 0.022, 0.215), (20, 0, x * 16), round_=0.010)
        leaf = part(f"folio{x}", "chest", 260, "page", 0.008, 0.004, ())
        leaf.box((x * 0.142, -0.658, 2.245), (0.138, 0.018, 0.195), (20, 0, x * 16), round_=0.008)
    c.sheet(sdf.tube("lomo", [(0, -0.56, 2.02), (0, -0.66, 2.44)], 0.024, "chest", "gold", seg=6))
    core_ = part("palabra", "chest", 260, "hot", 0.006, 0.004, ())
    core_.ell((0, -0.70, 2.50), (0.045, 0.045, 0.065))
    c.sheet([sdf.tube(f"trazo{i}", [(0, -0.70, 2.50), (0.10 * math.sin(a), -0.72, 2.50 + 0.10 * math.cos(a)),
                                    (0.19 * math.sin(a + 0.5), -0.70, 2.50 + 0.19 * math.cos(a + 0.5))], [0.010, 0.007, 0.002], "chest",
                      "rune", seg=4) for i, a in enumerate((-1.3, -0.45, 0.45, 1.3))])
    # ---- el cálamo: una pluma de su tamaño que usa de lanza
    h = H["hand.r"] + (-0.02, -0.07, -0.13)
    c.sheet(sdf.tube("asta", [h + (0, 0, k) for k in np.linspace(-1.25, 1.35, 22)], [0.012] + [0.034] * 20 + [0.022], "hand.r", "ink",
                     seg=7))
    nib = part("plumin", "hand.r", 420, "gold", 0.0075, 0.004, (), sharp=35)
    nib.cap(h + (0, 0, -1.22), h + (0, 0, -1.55), 0.075, 0.004, squash=(1, 0.45, 1))
    nib.box(h + (0, 0, -1.44), (0.006, 0.08, 0.10), sub=True, k=0.002, mat="rune")
    for z in (-1.20, -0.30, 0.20, 1.30):
        c.sheet(sdf.tube(f"virola{int(z * 100)}", ring(h + (0, 0, z), 0.048, 0.048, 16), 0.014, "hand.r", "gold", seg=4, closed=True))
    barbs = []
    for i in range(13):
        z = 0.45 + i * 0.075
        w = 0.34 * math.sin(math.pi * (i + 1.5) / 16)
        for side in (-1, 1):
            barbs.append(sdf.shard(f"barba{i}{side}", h + (0, 0, z), h + (side * w * 0.35, side * w * 0.9, z + 0.22), 0.040, "hand.r",
                                   "stole", seed=i * 2 + side + 1))
    c.sheet(barbs)
    # ---- hojas en órbita, dos vueltas a distinta altura
    def page(name, centre, yaw, pitch, w, h_, bone, seed):
        u_ = np.array((math.cos(yaw), math.sin(yaw), 0.0))
        w_ = np.array((-math.sin(yaw) * math.sin(pitch), math.cos(yaw) * math.sin(pitch), math.cos(pitch)))
        n_ = np.cross(u_, w_)
        o = np.array(centre)
        return sdf.cloth(name, lambda a, b: o + u_ * (a - 0.5) * w + w_ * (0.5 - b) * h_ + n_ * 0.06 * math.sin(a * math.pi) *
                         (1 + b), 7, 9, lambda p, a, b: {bone: 1.0}, "page", ragged=0.12, seed=seed)
    for i in range(7):
        a = math.tau * i / 7 + 0.3
        c.sheet(page(f"vuela{i}", (1.55 * math.sin(a), 1.20 * math.cos(a), 1.25 + 0.30 * math.sin(a * 2)), a + rng.uniform(-0.6, 0.6),
                     rng.uniform(-0.7, 0.7), 0.26, 0.34, "orbita", 50 + i))
    for i in range(5):
        a = math.tau * i / 5 + 1.0
        c.sheet(page(f"vuela_alta{i}", (1.30 * math.sin(a), 1.10 * math.cos(a), 3.55 + 0.22 * math.sin(a * 3)), a + rng.uniform(-0.8, 0.8),
                     rng.uniform(-0.9, 0.9), 0.18, 0.24, "orbita2", 70 + i))

    c.clips = lambda rig: bp.clips(rig, lambda *a: pose(rig, *a), ground=c.ground, dur=DUR)
    return c


DUR = dict(idle=4.2, walk=2.1, run=1.35, death=2.6, spawn=2.4, taunt=2.6)


def pose(rig, name, t, x):
    """Se mueve como quien escribe: lento, a trazos. El libro queda quieto en el pecho mientras no dice nada; al decir, los
    brazos chicos lo abren. El cálamo es bastón, lanza y pluma."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    rest = dict(l=v(0.06, -0.06, 0.04), r=v(-0.02, -0.04, 0.0))
    P.hand["l"], P.hand["r"] = rest["l"].copy(), rest["r"].copy()
    tilt = E(0.0)
    turn, halo, open_, lift_arm = t, 0.0, 0.0, 0.0    # vueltas de las hojas, giro del anillo, libro abierto
    float_, legs = 0.10, 0.0
    P.chest, P.head = E(0.0), E(0.05)

    def add(side, dx, dy, dz):
        P.hand[side] = rest[side] + v(dx, dy, dz)

    if name == "idle":
        b = s(TAU * t)
        float_ = 0.10 + 0.05 * b
        P.chest = E(0.02 * s(TAU * t + 1), 0.05 * s(TAU * t))
        P.head = E(0.05 + 0.05 * s(TAU * 2 * t), 0.20 * s(TAU * t + 2), 0.07 * s(TAU * t))
        add("l", 0.06 * b, -0.10 - 0.08 * s(TAU * t + 1), 0.16 + 0.12 * b)
        add("r", 0, 0, 0.03 * b)
        halo, open_ = 0.12 * s(TAU * t), 0.10 * max(0.0, s(TAU * 2 * t))
    elif name in ("walk", "run"):
        fast = name == "run"
        float_ = 0.12 + 0.04 * s(2 * TAU * t)
        P.spine = E(0.24 if fast else 0.07, 0, 0.03 * s(TAU * t))
        P.chest = E(0.08 if fast else 0.0, 0.12 * s(TAU * t))
        P.head = E(-0.22 if fast else -0.02, -0.09 * s(TAU * t))
        add("l", 0.16 if fast else 0.08, (0.55 if fast else 0.05) - 0.16 * s(TAU * t), 0.20 + 0.10 * s(TAU * t))
        add("r", -0.06, 0.20 if fast else -0.16 * s(TAU * t), 0.16 + 0.12 * max(0.0, s(TAU * t)))
        tilt = E(0.55 if fast else 0.10 + 0.14 * s(TAU * t))
        legs = 0.75 if fast else 0.30
        turn, halo = t * (2 if fast else 1), 0.15 * s(TAU * t)
    elif name == "attack_a":    # traza una línea: el cálamo sube y raya el aire en diagonal
        g = arc(x, (0, 0), (0.70, 1), (0.88, 1.05), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.0, 1), (1.18, 1), (1.45, 0))
        add("r", -0.20 * g + 1.00 * go, 0.10 * g - 0.75 * go, 1.25 * g + 0.05 * go)
        add("l", 0.25 * g, 0.20 * go, 0.20 * g)
        tilt = E(-0.3 * g + 0.9 * go, -0.7 * g + 0.9 * go)
        P.chest = E(-0.10 * g + 0.22 * go, -0.45 * g + 0.45 * go)
        P.spine = E(0.16 * go)
        P.head = E(0.05, 0.3 * g - 0.3 * go)
        float_, legs = 0.10 + 0.10 * g - 0.04 * go, 0.3 * go
    elif name == "attack_b":    # tacha: clava el plumín delante con todo el peso
        g = arc(x, (0, 0), (0.75, 1), (0.9, 1.04), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.9, 0), (1.0, 1), (1.22, 1), (1.45, 0))
        add("r", 0.45 * g + 0.70 * go, -0.30 * g - 0.90 * go, 1.45 * g + 0.38 * go)
        add("l", -0.20 * g + 0.30 * go, -0.40 * g, 0.80 * g)
        tilt = E(-0.35 * g - 0.75 * go)
        P.spine, P.chest = E(-0.16 * g + 0.30 * go), E(-0.10 * g + 0.22 * go)
        float_ = 0.10 + 0.25 * g - 0.14 * go
        open_ = 0.5 * g
    elif name == "attack_c":    # cierra el libro de un golpe: onda desde el pecho
        g = arc(x, (0, 0), (0.70, 1), (0.9, 1), (1.02, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.9, 0), (1.02, 1), (1.22, 1), (1.45, 0))
        add("l", 0.70 * g - 0.35 * go, -0.20 * g - 0.80 * go, 0.75 * g + 0.45 * go)
        add("r", -0.45 * g + 0.20 * go, -0.20 * g - 0.55 * go, 0.55 * g + 0.30 * go)
        P.chest = E(-0.18 * g + 0.16 * go)
        P.head = E(0.05 - 0.2 * g + 0.2 * go)
        open_, halo, turn = 1.0 * g - 0.6 * go, TAU / 6 * go, arc(x, (0, 0), (1.45, 1))
    elif name == "cast":        # dicta: la izquierda escribe en el aire, sílaba por sílaba
        k = arc(x, (0, 0), (0.65, 1), (1.20, 1), (1.45, 0))
        scratch = s(x * 26) * arc(x, (0, 0), (0.3, 1), (0.95, 1), (1.05, 0))
        push = arc(x, (0, 0), (0.9, 0), (1.02, 1), (1.22, 0.8), (1.45, 0))
        add("l", -0.45 * k + 0.14 * scratch, -0.80 * k - 0.30 * push, 0.95 * k + 0.10 * s(x * 17) * k)
        add("r", -0.10 * k, 0.10 * k, 0.25 * k)
        P.chest = E(0.10 * push, -0.28 * k)
        P.head = E(0.05 + 0.06 * scratch, 0.18 * k)
        open_, halo, turn = 0.7 * k, TAU / 8 * push, arc(x, (0, 0), (1.45, 1))
    elif name in ("cast_big", "summon"):   # abre el libro, alza el cálamo y el anillo da la vuelta que le falta
        k = arc(x, (0, 0), (0.80, 1), (0.92, 1), (1.45, 0))
        go = arc(x, (0, 0), (0.92, 0), (1.02, 1), (1.22, 1), (1.45, 0))
        add("l", 0.55 * k - 0.10 * go, -0.30 * k - 0.40 * go, 1.45 * k - 0.70 * go)
        add("r", -0.20 * k, -0.35 * k - 0.30 * go, 1.35 * k - 0.45 * go)
        tilt = E(0.25 * go, 0, 0.0)
        P.spine, P.chest = E(-0.12 * k + 0.14 * go), E(-0.14 * k + 0.16 * go)
        P.head = E(0.05 - 0.40 * k + 0.30 * go)
        float_ = 0.10 + 0.45 * k - 0.15 * go
        open_, lift_arm = k, 0.25 * k
        halo, turn = TAU * arc(x, (0, 0), (0.35, 0), (1.15, 1), (1.45, 1)), arc(x, (0, 0), (1.45, 2))
        legs = 0.25 * k
    elif name == "taunt":       # pasa las páginas, levanta la máscara y el anillo gira entero
        up = arc(t, (0, 0), (0.2, 1), (0.8, 1), (1, 0))
        add("l", 0.55 * up, -0.35 * up, 1.00 * up)
        add("r", -0.45 * up, -0.20 * up, 0.55 * up)
        tilt = E(0, -0.35 * up)
        P.head = E(0.05 - 0.25 * up, 0, 0.30 * s(TAU * 2 * t) * up)
        P.chest = E(-0.14 * up)
        float_ = 0.10 + 0.30 * up
        open_, halo, turn = up * (0.6 + 0.4 * s(TAU * 5 * t)), TAU * arc(t, (0, 0), (1, 1)), arc(t, (0, 0), (1, 3))
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        P.spine, P.chest = E(-0.12 * k), E(-0.12 * k, 0.20 * k)
        P.head = E(0.05 - 0.45 * k, -0.3 * k, 0.3 * k)
        P.off = v(0, 0.16 * k, 0)
        add("l", 0.35 * k, 0.10 * k, 0.45 * k)
        add("r", -0.25 * k, 0.10 * k, 0.20 * k)
        legs, halo, open_ = -0.3 * k, -0.4 * k, -0.3 * k
    elif name == "stagger":     # se le borran las letras: se dobla sobre el cálamo
        k = arc(t, (0, 0), (0.2, 1), (0.75, 0.9), (1, 0))
        float_ = 0.10 * (1 - k)
        P.spine = E(0.26 * k, 0, 0.10 * k)
        P.chest = E(0.24 * k, -0.18 * k)
        P.head = E(0.05 + 0.40 * k, 0.3 * k * s(t * 9), 0.3 * k)
        P.off = v(0.06 * k * s(t * 7), 0.08 * k, -0.30 * k)
        add("r", 0.45 * k, -0.45 * k, 0.45 * k)
        add("l", -0.30 * k, -0.35 * k, 0.25 * k)
        halo, open_ = 0.7 * k * s(t * 9), -0.4 * k
    elif name == "block":
        k = min(1.0, t * 2.4)
        add("r", 0.75 * k, -0.75 * k, 0.70 * k)
        add("l", -0.55 * k, -0.70 * k, 0.90 * k)
        tilt = E(0, 0.9 * k)
        P.head = E(0.05 + 0.2 * k)
        open_ = -0.4 * k
    elif name == "dodge":
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        P.off = v(0, 0.34 * k, 0)
        P.spine = E(0.18 * k)
        float_ = 0.10 + 0.14 * k
        legs, turn = -0.7 * k, t
    elif name == "death":       # intenta la última palabra: sube, se le cae el anillo y se derrumba
        up = arc(x, (0, 0), (0.7, 1), (1.1, 1), (1.5, 0), (2.6, 0))
        k = arc(x, (0, 0), (1.1, 0), (1.6, 1), (2.6, 1))
        f = arc(x, (0, 0), (1.45, 0), (2.05, 1), (2.18, 0.94), (2.32, 1), (2.6, 1))
        float_ = 0.10 * (1 - k) + 0.50 * up
        P.off = v(0, 0, -0.85 * k)
        P.root = E(0.80 * f)
        P.spine = E(-0.22 * up + 0.24 * k)
        P.chest = E(-0.24 * up + 0.20 * k)
        P.head = E(0.05 - 0.55 * up + 0.50 * k, 0.45 * f, 0.3 * f)
        add("l", 0.60 * up + 0.30 * f, -0.30 * up - 0.3 * k, 1.10 * up + 0.10 * f)
        add("r", -0.30 * up - 0.35 * f, -0.30 * k, 0.70 * up + 0.20 * f)
        tilt = E(0, 1.45 * f)
        open_, halo = up - 0.5 * f, 2.6 * f * f
        turn = x * 0.6 if x < 1.4 else 0.84
        legs = 0.2 * up
    elif name == "spawn":       # se escribe de la nada: baja plegado, abre el libro y queda entero
        k = arc(x, (0, 0), (1.3, 1), (2.4, 1))
        g = arc(x, (0, 0), (1.1, 0), (2.1, 1), (2.4, 1))
        float_ = 0.10 + 2.4 * (1 - k) ** 2
        P.root = E(0, TAU * k)
        P.spine = E(0.30 * (1 - g))
        P.chest = E(0.22 * (1 - g))
        P.head = E(0.05 + 0.55 * (1 - g))
        add("l", -0.45 * (1 - g), -0.55 * (1 - g), 0.80 * (1 - g))
        add("r", 0.45 * (1 - g), -0.45 * (1 - g), 0.55 * (1 - g))
        open_, halo, turn, legs = -0.8 * (1 - g), -TAU * (1 - g), x, 0.5 * (1 - g)
    P.root_off = v(0, 0, float_)
    for side, extra in (("l", 0.0), ("r", 0.12)):
        P.foot[side] = v(0, 0.40 * legs + extra * legs, 0.22 * abs(legs) + extra * 0.2)
        P.sole[side] = 0.6 + 0.3 * legs
    D = bp.solve(rig, P)[0]
    P.wrist["r"] = D[rig.ix["lowerarm.r"]].T @ D[rig.ix["chest"]] @ tilt
    for side, sx in (("l", 1), ("r", -1)):
        P.local[f"fino_{side}"] = E(-lift_arm, sx * 0.30 * open_, 0)
        P.local[f"fino2_{side}"] = E(-lift_arm * 0.5, sx * 0.30 * open_, 0)
    P.local["orbita"] = E(0, TAU / 7 * turn if name != "idle" else TAU * t / 7)
    P.local["orbita2"] = E(0, -TAU / 5 * turn if name != "idle" else -TAU * t / 5)
    P.local["anillo"] = E(0, 0, halo)
    return P
