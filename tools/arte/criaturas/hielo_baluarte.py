"""Baluarte de cuarzo: fortaleza andante de cristales hexagonales. Torre con almenas y agujas, brazo izquierdo
escudo-muro de columnas, brazo derecho ariete, núcleo prismático en el pecho.
attack_a: planta el escudo delante; attack_b: rompehielos con el ariete; cast_big: se afirma, abre el pecho y suelta el haz."""
import math

import numpy as np

import bipedo as bp
import hielo_util as hu
import sdf
from hielo_util import E, arc, v

J = dict(root=(0, 0, 0), hips=(0, 0, 0.98), spine=(0, 0, 1.15), chest=(0, 0, 1.35), head=(0, -0.08, 2.08))
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperarm.{s}": (x * 0.52, 0, 1.86), f"lowerarm.{s}": (x * 0.75, 0.05, 1.42), f"hand.{s}": (x * 0.80, -0.08, 1.00),
              f"handslot.{s}": (x * 0.81, -0.13, 0.86),
              f"upperleg.{s}": (x * 0.23, 0, 0.93), f"lowerleg.{s}": (x * 0.31, -0.06, 0.54),
              f"foot.{s}": (x * 0.35, 0.02, 0.19), f"toes.{s}": (x * 0.35, -0.22, 0.05)})
CZ = 1.56


def build(cid="baluarte_cuarzo"):
    c = hu.creature(cid, emis=4.5)
    c.bones = bp.bones(J)
    c.mouth, c.centre = (0, -0.48, CZ), (0, 0, 1.40)
    c.core, c.core_bone, c.light = (0, -0.24, CZ), "chest", "7fdcff"
    c.mats = hu.mats(
        quartz=dict(c="cfe4ee", c2="86aac6", c2s=5.0, rough=0.16, hi=1.0, cav=0.6, bump=0.7, crack_glow=("66d8ff", 4.5, 0.028, -0.2)),
        smoky=dict(c="6d86a8", c2="3c4e6e", c2s=6.0, rough=0.2, hi=1.0, cav=0.7, bump=0.7),
        stone=dict(c="69727f", c2="48505c", kind="stone", rough=0.9, bump=1.6, frost=0.3, hi=0.8),
        deep=dict(c="343c4a", c2="232936", kind="stone", rough=0.92, bump=1.4),
        iron=dict(c="40454e", kind="metal", rough=0.45, metal=0.85, hi=0.95, frost=0.25, rust="2a3440"),
        hot=dict(c="e8fcff", glow=("c8f4ff", 1.2)),
        cavity=dict(c="0c1c30", kind="stone", crack_glow=("5fd8ff", 9.0, 0.13, 0.3)))
    rng = np.random.default_rng(9)

    def part(name, bone, tris, mat="stone", voxel=0.0115, noise=((0.004, 15, 3),), k=0.006):
        return c.body(name, voxel, tris, mat, bone=bone, rigid=bone, k=k, noise=noise, sharp=32)

    def block(name, bone, at, half, rot=(0, 0, 0), tris=300, mat="stone", cuts=6, seed=0, taper=0.0):
        p = part(name, bone, tris, mat)
        p.box(at, half, rot, round_=min(half) * 0.18, chisel=cuts, seed=seed, taper=taper)
        return p

    def col(p, a, b, r, tip=0.0, base=0.0, mat=None, tw=0.0):
        hu.prism(p, a, b, r, tip=tip, base_tip=base, mat=mat, twist=tw, k=0.003)

    # ---- torreón: un anillo de columnas alrededor del núcleo, abierto al frente
    keep = part("torreon", "chest", 1500, "quartz", voxel=0.011)
    for i, (a, top, r, mat) in enumerate(((0.95, 1.97, 0.115, "smoky"), (1.55, 2.06, 0.125, "quartz"), (2.20, 1.98, 0.13, "smoky"),
                                          (2.85, 2.10, 0.12, "quartz"), (-2.85, 2.04, 0.125, "smoky"), (-2.20, 2.12, 0.12, "quartz"),
                                          (-1.55, 1.99, 0.13, "smoky"), (-0.95, 1.93, 0.115, "quartz"))):
        x, y = math.sin(a) * 0.30, 0.02 - math.cos(a) * 0.20
        col(keep, (x * 0.85, y * 0.85, 1.24), (x, y, top), r, tip=0.06, base=0.10, mat=mat, tw=i * 0.4)
    keep.box((0, 0.07, 1.60), (0.20, 0.10, 0.34), round_=0.03, mat="deep")
    keep.ell((0, -0.24, CZ), (0.16, 0.17, 0.24), sub=True, k=0.008, mat="cavity")
    # marco del núcleo: dos dinteles de piedra y jambas de hierro
    frame = part("marco", "chest", 420, "stone", voxel=0.0095)
    frame.box((0, -0.235, CZ + 0.30), (0.22, 0.055, 0.050), round_=0.012, chisel=4, seed=2)
    frame.box((0, -0.225, CZ - 0.29), (0.18, 0.055, 0.045), round_=0.012, chisel=4, seed=3)
    for x in (-1, 1):
        frame.box((x * 0.175, -0.225, CZ), (0.026, 0.035, 0.28), (0, x * 4, 0), round_=0.008, mat="iron")
    # ---- núcleo: prisma de dos puntas, con un aro
    co = part("nucleo", "chest", 260, "glow", voxel=0.007, noise=())
    col(co, (0, -0.19, CZ - 0.19), (0, -0.19, CZ + 0.19), 0.085, tip=0.12, base=0.12)
    lens = part("lente", "chest", 160, "hot", voxel=0.006, noise=())
    col(lens, (0, -0.285, CZ - 0.085), (0, -0.285, CZ + 0.085), 0.030, tip=0.06, base=0.06)
    c.sheet(sdf.tube("aro", [(0.135 * math.sin(a), -0.255, CZ + 0.135 * math.cos(a)) for a in np.linspace(0, math.tau, 13)[:-1]],
                     0.014, "chest", "iron", seg=5, closed=True))
    # ---- adarve: parapeto y almenas sobre los hombros
    wall = part("adarve", "chest", 700, "stone", voxel=0.0105)
    wall.box((0, 0.02, 1.99), (0.44, 0.24, 0.055), round_=0.015, chisel=5, seed=4)
    for x in (-0.38, -0.20, 0.20, 0.38):
        wall.box((x, -0.18, 2.085), (0.055, 0.050, 0.062), round_=0.010, chisel=2, seed=int(x * 50) + 30)
    for x in (-0.28, 0.0, 0.28):
        wall.box((x, 0.22, 2.085), (0.070, 0.050, 0.062), round_=0.010, chisel=2, seed=int(x * 50) + 60)
    spire = part("agujas", "chest", 560, "quartz", voxel=0.0095)
    for i, (x, y, top, r, lean) in enumerate(((-0.30, 0.14, 2.62, 0.075, -0.12), (-0.17, 0.20, 2.42, 0.055, -0.03), (0.34, 0.13, 2.44, 0.060, 0.11),
                                              (0.45, 0.06, 2.24, 0.040, 0.16), (-0.44, 0.06, 2.34, 0.048, -0.17))):
        col(spire, (x, y, 1.98), (x + lean, y + 0.05, top), r, tip=r * 2.4, mat="smoky" if i % 2 else "quartz", tw=i)
    # ---- cabeza: garita con aspillera y techo de cristal
    hd = part("cabeza", "head", 500, "stone", voxel=0.0085)
    col(hd, (0, -0.09, 2.01), (0, -0.11, 2.24), 0.125, tw=math.pi / 6)
    col(hd, (0, -0.11, 2.22), (0, -0.11, 2.42), 0.135, tip=0.18, mat="quartz", tw=math.pi / 6)
    hd.box((0, -0.235, 2.14), (0.085, 0.06, 0.018), sub=True, k=0.004, mat="cavity")
    hd.box((0, -0.228, 2.185), (0.125, 0.03, 0.022), round_=0.006, mat="iron")
    eye = part("ojo", "head", 80, "hot", voxel=0.0045, noise=())
    eye.box((0, -0.182, 2.14), (0.072, 0.014, 0.012), round_=0.006)
    # ---- cintura y pelvis
    block("cintura", "spine", (0, 0.01, 1.16), (0.17, 0.14, 0.09), tris=260, mat="deep", seed=5)
    pv = block("pelvis", "hips", (0, 0, 0.99), (0.28, 0.18, 0.11), tris=420, seed=6)
    col(pv, (0, -0.17, 1.02), (0, -0.21, 0.66), 0.085, tip=0.14, mat="smoky", tw=0.5)
    for x in (-1, 1):
        col(pv, (x * 0.22, -0.11, 1.02), (x * 0.27, -0.15, 0.78), 0.055, tip=0.09, mat="quartz")
    # ---- hombros: racimos; brazos: un fuste cada uno
    for s, x in (("l", 1), ("r", -1)):
        sh = block(f"hombro_{s}", f"upperarm.{s}", (x * 0.57, 0.0, 1.89), (0.15, 0.17, 0.12), (0, x * 20, 0), 450, seed=8 + x)
        col(sh, (x * 0.58, 0.02, 1.92), (x * 0.76, 0.04, 2.24), 0.075, tip=0.16, mat="quartz")
        col(sh, (x * 0.62, -0.08, 1.90), (x * 0.86, -0.12, 2.06), 0.052, tip=0.11, mat="smoky")
        col(sh, (x * 0.55, 0.11, 1.92), (x * 0.62, 0.23, 2.17), 0.048, tip=0.10, mat="smoky")
        a, e, h = (np.array(J[f"{n}.{s}"], float) for n in ("upperarm", "lowerarm", "hand"))
        up = part(f"brazo_{s}", f"upperarm.{s}", 200, "deep")
        col(up, a + (e - a) * 0.15, e - (e - a) * 0.08, 0.095, tip=0.04, base=0.04)
        fa = part(f"ante_{s}", f"lowerarm.{s}", 260, "smoky")
        col(fa, e + (h - e) * 0.02, h - (h - e) * 0.05, 0.11, tip=0.05, base=0.07, tw=0.3)
    # ---- izquierda: escudo-muro
    w = part("muro", "hand.l", 1450, "quartz", voxel=0.0115)
    for i, (x, top, bot, r, mat) in enumerate(((0.69, 1.66, 0.50, 0.095, "smoky"), (0.84, 1.90, 0.40, 0.105, "quartz"),
                                               (1.01, 1.74, 0.37, 0.108, "smoky"), (1.18, 1.96, 0.42, 0.100, "quartz"),
                                               (1.32, 1.56, 0.54, 0.085, "smoky"))):
        y = -0.30 + abs(x - 1.01) * 0.10
        col(w, (x, y, bot), (x, y, top), r, tip=r * 1.5, base=r * 0.8, mat=mat, tw=math.pi / 2)
    band = part("flejes", "hand.l", 340, "iron", voxel=0.0095)
    for z in (0.70, 1.34):
        band.box((1.00, -0.375, z), (0.375, 0.022, 0.048), round_=0.010)
        for x in (0.70, 0.93, 1.10, 1.30):
            band.ell((x, -0.40, z), (0.026, 0.022, 0.026))
    band.box((0.92, -0.17, 1.02), (0.12, 0.10, 0.07), round_=0.02)          # agarre
    boss = part("umbo", "hand.l", 180, "stone", voxel=0.0085)
    col(boss, (1.01, -0.36, 1.02), (1.01, -0.50, 1.02), 0.12, tip=0.08)
    gem = part("gema", "hand.l", 60, "glow", voxel=0.0055, noise=())
    col(gem, (1.01, -0.47, 1.02), (1.01, -0.52, 1.02), 0.040, tip=0.03)
    # ---- derecha: ariete (un cuarzo enorme zunchado en hierro)
    h = np.array(J["hand.r"], float)
    d = v(-0.12, -0.72, -0.56)
    d /= np.linalg.norm(d)
    a0 = h - d * 0.36
    ram = part("ariete", "hand.r", 1100, "quartz", voxel=0.0105)
    col(ram, a0, h + d * 0.78, 0.165, tip=0.28, base=0.12)
    for off, L, r in ((v(-0.12, 0.02, 0.09), 0.46, 0.062), (v(0.11, 0.04, 0.09), 0.34, 0.052), (v(-0.07, -0.09, -0.11), 0.38, 0.055)):
        col(ram, h + off + d * 0.10, h + off * 1.5 + d * (0.10 + L), r, tip=r * 2.2, base=r, mat="smoky")
    col(ram, h + d * 0.0, h + v(0.02, 0.0, 0.10), 0.09, mat="stone")
    zun = part("zunchos", "hand.r", 420, "iron", voxel=0.009)
    for u, rr in ((-0.20, 0.182), (0.08, 0.195), (0.46, 0.188)):
        col(zun, h + d * (u - 0.035), h + d * (u + 0.035), rr)
    # ---- piernas: contrafuertes de columnas
    for s, x in (("l", 1), ("r", -1)):
        th = part(f"muslo_{s}", f"upperleg.{s}", 260, "deep")
        col(th, (x * 0.23, 0, 0.93), (x * 0.31, -0.06, 0.56), 0.11, tip=0.04, base=0.05)
        sh = part(f"canilla_{s}", f"lowerleg.{s}", 520, "smoky", voxel=0.011)
        col(sh, (x * 0.33, -0.03, 0.15), (x * 0.31, -0.08, 0.57), 0.125, tip=0.09, base=0.02, tw=0.5)
        col(sh, (x * 0.45, 0.02, 0.15), (x * 0.46, -0.02, 0.63), 0.070, tip=0.11, mat="quartz")
        col(sh, (x * 0.31, 0.11, 0.15), (x * 0.28, 0.11, 0.50), 0.068, tip=0.09, mat="quartz", tw=1.0)
        ft = block(f"pie_{s}", f"foot.{s}", (x * 0.37, -0.04, 0.085), (0.175, 0.23, 0.080), (0, 0, x * 8), 340, seed=20 + x)
        for dx in (-0.09, 0.05):
            col(ft, (x * (0.37 + dx), -0.16, 0.09), (x * (0.39 + dx * 1.4), -0.38, 0.05), 0.048, tip=0.09, mat="quartz")
    # ---- escarcha: agujas chicas en las juntas
    fr = []
    hu.spikes(fr, rng, "h_hombro", "upperarm.l", (0.68, 0.06, 1.96), (0.5, 0.4, 1), 4, 0.18, 0.038, 0.07)
    hu.spikes(fr, rng, "h_lomo", "chest", (0.0, 0.27, 1.84), (0, 1, 0.55), 8, 0.30, 0.055, 0.13)
    hu.spikes(fr, rng, "h_adarve", "chest", (0.0, -0.20, 1.93), (0, -0.15, -1), 6, 0.11, 0.018, 0.20, jit=0.12)
    hu.spikes(fr, rng, "h_codo_r", "lowerarm.r", (-0.80, 0.09, 1.40), (-0.6, 0.7, 0.3), 4, 0.20, 0.038, 0.04)
    hu.spikes(fr, rng, "h_muro", "hand.l", (1.02, -0.29, 0.40), (0, 0, -1), 5, 0.10, 0.022, 0.20, jit=0.15)
    c.sheet(fr)
    # ---- élite: corona de agujas largas detrás de la garita y púas en el escudo
    el = []
    for i, a in enumerate(np.linspace(-1.25, 1.25, 7)):
        base = v(math.sin(a) * 0.30, 0.22, 1.98 + 0.10 * math.cos(a))
        el.append(sdf.shard(f"elite:corona{i}", base, base + v(math.sin(a), 0.12, math.cos(a)) * (0.90 if i % 2 == 0 else 0.68),
                            0.075, "chest", "ice", seg=6, seed=i))
    for i, z in enumerate((0.62, 1.02, 1.45)):
        el.append(sdf.shard(f"elite:pua{i}", (1.32, -0.28, z), (1.62, -0.38, z + 0.08), 0.062, "hand.l", "ice", seg=6, seed=i + 9))
    c.sheet(el)

    c.clips = lambda rig: bp.clips(rig, pose, ground=c.ground, apoyar=("death",))
    return c


def base():
    P = bp.Pose()
    P.spine = E(0.02)
    P.hand["l"], P.hand["r"] = v(0.04, -0.02, 0), v(-0.04, -0.04, 0.02)
    P.aim["l"], P.aim["r"] = E(), E()                 # escudo y ariete se orientan desde el pecho, no desde el antebrazo
    return P


def pose(name, t, x):
    """Lento y a plomo: cada paso hunde la torre; el escudo siempre entre el núcleo y lo que lo amenaza."""
    P = base()
    s, TAU = math.sin, bp.TAU
    f = lambda *k: float(arc(x, *k))
    lh, rh = v(0.04, -0.02, 0), v(-0.04, -0.04, 0.02)

    def shield_front(k):                               # escudo al centro, delante del pecho
        return lh + k * v(-0.70, -0.52, 0.30), E(0, -0.04 * k)
    if name == "idle":
        b = s(TAU * t)
        P.off = v(0, 0, -0.022 + 0.014 * b)
        P.chest = E(0.018 * b, 0.05 * s(TAU * t + 2))
        P.head = E(0, 0.45 * s(TAU * t) * abs(s(TAU * t)))
        P.hand["l"] = lh + v(0, 0, 0.012 * s(TAU * t - 0.8))
        P.hand["r"] = rh + v(0, 0.02 * s(TAU * t), 0.018 * s(TAU * t - 1.6))
    elif name in ("walk", "run"):
        fast = name == "run"
        amp = 0.34 if fast else 0.24
        for side, ph in (("l", 0.0), ("r", 0.5)):
            dy, dz = bp.step(t + ph, 0.56 if fast else 0.66, amp, 0.16 if fast else 0.10)
            P.foot[side] = v(0, dy, dz)
        drop = abs(math.cos(TAU * t))
        P.off = v(0.055 * s(TAU * t), 0, -0.03 - 0.075 * drop ** 3)
        P.hips = E(0, 0.07 * s(TAU * t), 0.035 * s(TAU * t))
        P.spine = E(0.16 if fast else 0.07)
        P.chest = E(0.03 * drop, -0.11 * s(TAU * t), -0.04 * s(TAU * t))
        P.head = E(-0.10 if fast else -0.03, 0.08 * s(TAU * t))
        P.hand["l"] = lh + (v(-0.32, -0.30, 0.18) if fast else v(0, 0.07 * s(TAU * t), 0))
        P.hand["r"] = rh + v(-0.05, 0.16 * s(TAU * t + math.pi) + (0.12 if fast else 0), 0.03)
    elif name == "attack_a":                           # alza el muro y lo clava delante
        up = f((0, 0), (0.55, 0.9), (0.8, 1), (0.9, 1), (1.0, 0), (1.45, 0))
        set_ = f((0, 0), (0.9, 0), (1.0, 1), (1.22, 1), (1.45, 0))
        k = min(1.0, up + set_)
        P.hand["l"], P.aim["l"] = shield_front(k)
        P.hand["l"] = P.hand["l"] + v(0, 0, 0.26 * up - 0.16 * set_)
        P.hand["r"] = rh + v(-0.10 * k, 0.28 * k, 0.12 * k)
        P.spine = E(0.02 - 0.08 * up + 0.14 * set_)
        P.chest = E(0.08 * set_, -0.16 * k)
        P.head = E(0.14 * set_, 0.1 * k)
        P.off = v(0, -0.08 * set_, 0.01 * up - 0.19 * set_)
        P.foot["l"] = v(0.02 * k, -0.22 * set_ - 0.10 * up, 0.14 * s(math.pi * min(1, max(0, (x - 0.7) / 0.3))))
        P.foot["r"] = v(-0.05 * set_, 0.14 * set_, 0)
    elif name in ("attack_b", "attack_c"):             # rompehielos: el ariete va atrás y barre horizontal
        back = f((0, 0), (0.55, 0.9), (0.8, 1), (0.9, 1.02), (1.02, 0), (1.45, 0))
        go = f((0, 0), (0.88, 0), (1.01, 1), (1.2, 1.04), (1.45, 0))
        P.hand["r"] = rh + back * v(-0.22, 0.46, 0.42) + go * v(0.34, -0.52, 0.22)
        P.aim["r"] = E(-0.50 * back - 0.55 * go, -0.55 * back + 0.75 * go)
        P.hand["l"] = lh + back * v(-0.22, -0.34, 0.20) + go * v(0.16, 0.14, 0.05)
        P.aim["l"] = E(0, 0.25 * go)
        P.spine = E(0.02 - 0.06 * back + 0.16 * go)
        P.chest = E(-0.06 * back + 0.14 * go, -0.62 * back + 0.66 * go)
        P.hips = E(0, -0.22 * back + 0.24 * go)
        P.head = E(0.05 * go, 0.45 * back - 0.45 * go)
        P.off = v(0, 0.10 * back - 0.18 * go, -0.06 * back - 0.15 * go)
        P.foot["r"] = v(-0.04, 0.10 * back - 0.26 * go, 0.12 * s(math.pi * min(1, max(0, (x - 0.76) / 0.26))))
    elif name == "cast_big":                           # aparta escudo y ariete, carga el prisma y lo descubre
        k = f((0, 0), (0.6, 0.9), (0.8, 1), (0.9, 1), (1.45, 0))
        go = f((0, 0), (0.88, 0), (1.0, 1), (1.3, 1), (1.45, 0))
        hum = s(x * 60) * f((0, 0), (0.3, 0), (0.9, 1), (1.0, 0.25), (1.3, 0.2), (1.45, 0))
        P.hand["l"] = lh + v(0.20, 0.16, 0.20) * k
        P.hand["r"] = rh + v(-0.18, 0.18, 0.18) * k
        P.aim["l"], P.aim["r"] = E(0, 0.45 * k), E(0.1 * k, -0.45 * k)
        P.spine = E(0.02 - 0.13 * k + 0.20 * go, 0, 0.012 * hum)
        P.chest = E(-0.12 * k + 0.16 * go)
        P.head = E(-0.20 * k + 0.20 * go)
        P.off = v(0.008 * hum, 0.07 * go, -0.15 * max(k, go))
        for side, sx in (("l", 1), ("r", -1)):
            P.foot[side] = v(sx * 0.11 * min(1, k + go), 0, 0)
    elif name == "cast":                               # disparo corto: hombros atrás y adelante el núcleo
        k = f((0, 0), (0.75, 1), (0.9, 1), (1.45, 0))
        go = f((0, 0), (0.88, 0), (1.0, 1), (1.18, 0.8), (1.45, 0))
        P.hand["l"] = lh + v(0.12, 0.14, 0.14) * k
        P.hand["r"] = rh + v(-0.12, 0.20, 0.16) * k
        P.aim["l"], P.aim["r"] = E(0, 0.3 * k), E(0, -0.3 * k)
        P.chest = E(-0.14 * k + 0.24 * go)
        P.off = v(0, 0.05 * k - 0.09 * go, -0.07 * k)
    elif name == "summon":                             # alza el ariete y golpea el suelo con él
        up = f((0, 0), (0.55, 1), (0.85, 1), (1.05, 0), (1.5, 0))
        hit = f((0, 0), (0.85, 0), (1.03, 1), (1.25, 1), (1.5, 0))
        P.hand["r"] = rh + v(-0.12, -0.10, 0.85) * up + v(-0.05, -0.34, -0.02) * hit
        P.aim["r"] = E(-1.2 * up + 0.35 * hit)
        P.hand["l"] = lh + v(0.10, -0.05, 0.12) * up
        P.chest = E(-0.18 * up + 0.16 * hit)
        P.spine = E(0.02 + 0.14 * hit)
        P.head = E(-0.25 * up)
        P.off = v(0, 0, -0.17 * hit)
    elif name == "taunt":                              # golpea el muro con el ariete, dos veces
        up = float(arc(t, (0, 0), (0.18, 1), (0.82, 1), (1, 0)))
        bang = float(arc(t, (0, 0), (0.22, 0), (0.37, 1), (0.50, 0.1), (0.66, 1), (0.82, 0), (1, 0)))
        P.hand["l"], P.aim["l"] = shield_front(0.55 * up)
        P.hand["r"] = rh + v(-0.10, -0.14, 0.34) * up + v(0.36, -0.14, 0.0) * bang
        P.aim["r"] = E(-0.7 * up, 0.55 * bang)
        P.chest = E(-0.06 * up, -0.22 * up + 0.34 * bang)
        P.head = E(-0.20 * up + 0.2 * bang)
        P.off = v(0, 0, -0.07 * up)
    elif name == "hit":
        k = float(arc(t, (0, 0), (0.3, 1), (1, 0)))
        P.spine, P.chest = E(0.02 - 0.10 * k), E(-0.10 * k, 0.12 * k)
        P.head = E(-0.25 * k, -0.2 * k)
        P.off = v(0, 0.09 * k, -0.05 * k)
        P.hand["l"] = lh + v(0.05, 0.08, 0.06) * k
        P.hand["r"] = rh + v(-0.05, 0.10, 0.08) * k
    elif name == "stagger":                            # el peso lo vence: clava el ariete para no caer
        k = float(arc(t, (0, 0), (0.22, 1), (0.7, 0.85), (1, 0)))
        P.spine = E(0.02 + 0.22 * k, 0, 0.07 * k * s(t * 9))
        P.chest = E(0.18 * k, 0.18 * k * s(t * 7))
        P.head = E(0.35 * k, 0.3 * k * s(t * 12))
        P.off = v(0.06 * k * s(t * 7), 0.10 * k, -0.24 * k)
        P.hand["l"] = lh + v(0.14, 0.02, 0.22) * k
        P.hand["r"] = rh + v(-0.10, -0.24, 0.10) * k
        P.aim["r"] = E(0.45 * k)
        P.foot["r"] = v(0, 0.24 * k, 0)
    elif name == "block":
        k = min(1.0, t * 1.7)
        P.hand["l"], P.aim["l"] = shield_front(k)
        P.hand["r"] = rh + v(-0.05, 0.24, 0.12) * k
        P.chest = E(0.10 * k, -0.14 * k)
        P.head = E(0.18 * k)
        P.off = v(0, 0, -0.17 * k)
    elif name == "dodge":
        k = float(arc(t, (0, 0), (0.45, 1), (1, 0)))
        P.off = v(0, 0.16 * k, -0.11 * k)
        P.chest = E(-0.12 * k)
        P.foot["l"], P.foot["r"] = v(0, 0.14 * k, 0.07 * k), v(0, 0.24 * k, 0.03 * k)
    elif name == "death":                              # ceden las piernas y la torre se desploma de bruces
        k = f((0, 0), (0.55, 1), (1.7, 1))
        w = f((0, 0), (0.55, 0), (1.2, 1), (1.3, 0.93), (1.45, 1), (1.7, 1))
        P.off = v(0, -0.16 * w, -0.44 * k - 0.14 * w)
        P.hips = E(0.55 * w, 0, 0.14 * w)
        P.spine = E(0.02 + 0.38 * w, 0.18 * w, 0.14 * k)
        P.chest = E(0.45 * w, 0.2 * w)
        P.head = E(0.5 * w + 0.2 * k, 0.4 * w)
        P.hand["l"] = lh + v(0.22 * w, -0.34 * w, 0.30 * w)
        P.hand["r"] = rh + v(-0.26 * w, -0.34 * w, 0.30 * w)
        P.aim["l"], P.aim["r"] = E(0.45 * w, 0.5 * w), E(-0.5 * w, -0.5 * w)
        P.foot["l"], P.foot["r"] = v(0.10 * k, -0.06 * k, 0), v(-0.08 * k, 0.28 * k, 0)
    elif name == "spawn":                              # sube del hielo encogido tras el muro y se yergue
        k = f((0, 0), (1.05, 1), (1.7, 1))
        g = f((0, 0), (0.75, 0), (1.45, 1), (1.7, 1))
        P = pose("idle", 0.0, 0.0)
        P.root_off = v(0, 0, -2.75 * (1 - k))
        P.hand["l"] = P.hand["l"] + (1 - g) * v(-0.55, -0.40, 0.35)
        P.hand["r"] = P.hand["r"] + (1 - g) * v(0.0, -0.22, 0.20)
        P.spine = E(0.02 + 0.40 * (1 - g))
        P.chest = E(0.30 * (1 - g))
        P.head = E(0.4 * (1 - g))
        P.off = P.off + v(0, 0, -0.30 * (1 - g))
    return P
