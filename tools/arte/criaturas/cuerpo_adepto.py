"""Adepto del Círculo: una persona (cara, manos, pantalón, botas) con abrigo largo abierto, capucha y, a la espalda, el
anillo roto del Círculo que gira despacio. Élite: segundo anillo con púas y corona."""
import math

import numpy as np

import bipedo as bp
import core
import garb
import sdf
from bipedo import E, arc, v
from fam_util import hand, ring, sleeve

J = dict(root=(0, 0, 0), hips=(0, 0, 0.98), spine=(0, 0, 1.11), chest=(0, 0.005, 1.30), head=(0, -0.01, 1.56))
J.update({"upperarm.l": (0.19, 0, 1.46), "lowerarm.l": (0.28, 0.01, 1.19), "hand.l": (0.30, -0.06, 0.93),
          "handslot.l": (0.30, -0.08, 0.86),
          "upperarm.r": (-0.19, 0, 1.46), "lowerarm.r": (-0.28, 0.01, 1.19), "hand.r": (-0.30, -0.06, 0.93),
          "handslot.r": (-0.30, -0.08, 0.86)})
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperleg.{s}": (x * 0.10, 0, 0.94), f"lowerleg.{s}": (x * 0.12, -0.02, 0.52),
              f"foot.{s}": (x * 0.135, 0.02, 0.09), f"toes.{s}": (x * 0.14, -0.13, 0.03)})
RING = np.array((0.0, 0.20, 1.66))
EXTRA = {"aro": ("chest", tuple(RING), tuple(RING + (0, 0, 0.15)))}


def build(cid="adepto_anillo"):
    c = core.Creature(cid, tex=1024, emis=4.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -0.40, 1.42), (0, 0, 1.08)
    c.mats = dict(
        coat=dict(c="3a2246", c2="24142e", c2s=6.0, kind="cloth", rough=0.9, trim="b09048", burn_hem=0.015, cav=0.65),
        tunic=dict(c="8a7a5c", c2="5e5240", kind="cloth", rough=0.92, trim="3a2246", burn_hem=0.02),
        hood=dict(c="44264e", c2="2a1634", kind="cloth", rough=0.92, trim="b09048", cav=0.5),
        pants=dict(c="2e2a28", c2="1c1a19", kind="cloth", rough=0.94),
        leather=dict(c="4a2e1c", c2="2c1b10", kind="hide", rough=0.6, hi=0.7),
        sash=dict(c="7a1e24", c2="480f15", kind="cloth", rough=0.85, trim="c09a4c"),
        skin=dict(c="b88a70", c2="8a5e4c", kind="hide", rough=0.55, hi=0.45, bump=0.35, cav=0.75),
        hair=dict(c="1c120c", c2="322014", kind="fur", rough=0.7),
        steel=dict(c="8a8a92", c2="55555e", kind="metal", rough=0.34, metal=0.95, rust="3a2a22"),
        gold=dict(c="b8903e", kind="metal", rough=0.36, metal=0.92, rust="3c3420", hi=0.95),
        iron=dict(c="3e3a44", kind="metal", rough=0.46, metal=0.85, hi=0.85, crack_glow=("a050ff", 8.0, 0.05, -0.1)),
        rune=dict(c="b060ff", glow=("a850ff", 1.0)),
        dark=dict(c="120c0a", rough=1.0),
        page=dict(c="c9b98e", c2="8f7c55", rough=0.85))
    c.apagados = ["elite"]
    H = {k: np.array(x, float) for k, x in J.items()}

    def part(name, bone, tris, mat, voxel=0.0065, k=0.012, noise=((0.0015, 45, 1),), **kw):
        return c.body(name, voxel, int(tris * 0.72), mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)

    # ---- torso vestido
    to = part("torso", "chest", 800, "tunic", 0.0085, 0.04, ((0.003, 22, 2),))
    to.cap((0, 0.005, 1.18), (0, 0.005, 1.32), 0.105, 0.135, squash=(1.1, 0.8, 1.0))
    to.ell((0, 0.0, 1.38), (0.170, 0.118, 0.12))
    to.cap((-0.16, 0.0, 1.45), (0.16, 0.0, 1.45), 0.058)
    ab = part("vientre", "spine", 260, "tunic", 0.009, 0.03)
    ab.cap((0, 0.005, 1.05), (0, 0.005, 1.19), 0.112, 0.105, squash=(1.1, 0.8, 1.0))
    pv = part("cadera", "hips", 260, "pants", 0.009, 0.04)
    pv.ell((0, 0.01, 0.98), (0.135, 0.105, 0.10))
    # ---- cabeza: cara de persona (nariz, cejas, mentón, ojos) con barba corta
    nk = part("cuello", "head", 110, "skin", 0.0055, 0.008)
    nk.cap((0, 0.0, 1.48), (0, -0.012, 1.60), 0.048, 0.044)
    hd = part("cara", "head", 950, "skin", 0.0042, 0.016, ())
    hd.ell((0, -0.015, 1.665), (0.082, 0.096, 0.110))
    hd.ell((0, -0.055, 1.605), (0.058, 0.052, 0.038))
    hd.cap((-0.045, -0.092, 1.695), (0.045, -0.092, 1.695), 0.014)
    hd.cap((0, -0.108, 1.685), (0, -0.128, 1.642), 0.009, 0.016, k=0.008)
    for x in (-1, 1):
        hd.ell((x * 0.032, -0.108, 1.675), (0.019, 0.018, 0.012), sub=True, k=0.008)
        hd.ell((x * 0.084, -0.005, 1.665), (0.012, 0.022, 0.030))
    hd.cap((-0.022, -0.106, 1.614), (0.022, -0.106, 1.614), 0.004, sub=True, k=0.003, mat="dark")
    for x in (-1, 1):
        ey = part(f"ojo{x}", "head", 40, "rune", 0.003, 0.001, ())
        ey.ell((x * 0.032, -0.097, 1.675), (0.010, 0.006, 0.0055))
    bd = part("barba", "head", 240, "hair", 0.0045, 0.01, ((0.003, 70, 6),))
    bd.cap((-0.052, -0.055, 1.612), (0, -0.098, 1.578), 0.016, 0.022)
    bd.cap((0.052, -0.055, 1.612), (0, -0.098, 1.578), 0.016, 0.022)
    bd.cap((0, -0.095, 1.578), (0, -0.098, 1.535), 0.020, 0.004)
    hood = part("capucha", "head", 900, "hood", 0.0065, 0.02, ((0.0035, 16, 3),))
    hood.ell((0, 0.012, 1.70), (0.130, 0.140, 0.140))
    hood.limb([(0, 0.05, 1.79), (0, 0.13, 1.76), (0, 0.17, 1.64)], [0.07, 0.045, 0.01])
    hood.ell((0, -0.10, 1.655), (0.098, 0.165, 0.130), sub=True, k=0.010, mat="dark")
    hood.ell((0, 0.0, 1.54), (0.075, 0.085, 0.07), sub=True, k=0.008, mat="dark")
    lip = [(0.102 * math.sin(a), -0.092 - 0.030 * math.cos(a), 1.665 + 0.135 * math.cos(a)) for a in np.linspace(-2.6, 2.6, 30)]
    c.sheet(sdf.tube("vuelta_capucha", lip, 0.009, "head", "hood", seg=5))
    c.sheet(sdf.tube("diadema", [(0.082 * math.sin(a), -0.02 - 0.092 * math.cos(a), 1.725) for a in np.linspace(-1.5, 1.5, 16)],
                     0.005, "head", "gold", seg=4))
    # ---- abrigo abierto, faldón de la túnica, esclavina, cinturón y fajín
    c.sheet(garb.robe("abrigo", J, [(1.47, 0.20, 0.135, 0.0), (1.30, 0.175, 0.14, 0.0), (1.10, 0.135, 0.115, 0.0),
                                    (0.92, 0.19, 0.155, 0.01), (0.55, 0.23, 0.20, 0.02), (0.27, 0.27, 0.235, 0.04)], "coat",
                      folds=0.016, nfold=8, nu=48, nv=20, open_front=0.48, ragged=0.08, seed=6, follow=0.6))
    c.sheet(garb.robe("faldon", J, [(1.08, 0.122, 0.102, 0.0), (0.92, 0.155, 0.13, 0.0), (0.64, 0.17, 0.15, 0.0)], "tunic",
                      folds=0.008, nfold=9, nu=36, nv=8, ragged=0.10, seed=2, follow=0.7))
    c.sheet(garb.robe("esclavina", J, [(1.545, 0.085, 0.085, 0.0), (1.47, 0.245, 0.165, 0.0), (1.32, 0.265, 0.185, 0.01)], "hood",
                      folds=0.010, nfold=10, nu=44, nv=7, open_front=0.30, ragged=0.20, seed=9))
    c.sheet(sdf.tube("fajin", ring((0, 0, 1.075), 0.138, 0.118, 36, 0.01), 0.030, "spine", "sash", seg=6, closed=True))
    c.sheet(garb.robe("punta_fajin", J, [(1.07, 0.13, 0.135, 0.0), (0.62, 0.15, 0.20, 0.0)], "sash", folds=0.003,
                      arc=(-0.05, 0.42), nu=5, nv=10, ragged=0.35, seed=4, follow=0.6))
    c.sheet(sdf.tube("cinto", ring((0, 0, 1.02), 0.145, 0.123, 36), 0.014, "hips", "leather", seg=5, closed=True))
    hb = part("hebilla", "hips", 120, "gold", 0.0038, 0.003)
    hb.torus((0, -0.133, 1.02), 0.030, 0.008, (90, 0, 0))
    hb.ell((0, -0.133, 1.02), (0.012, 0.008, 0.012), mat="rune")
    for i, (x, y) in enumerate(((-0.155, -0.06), (-0.17, 0.05))):
        pc = part(f"bolsa{i}", "hips", 140, "leather", 0.005, 0.01)
        pc.box((x, y, 0.955), (0.028, 0.040, 0.045), (0, -8, 0), round_=0.016)
        pc.box((x - 0.012, y, 0.99), (0.024, 0.044, 0.014), (0, -8, 0), round_=0.006)
    bk = part("libro", "hips", 260, "leather", 0.0048, 0.003, sharp=30)
    bk.box((0.205, -0.03, 0.88), (0.030, 0.070, 0.095), (0, -10, 0), round_=0.008)
    bk.box((0.207, -0.037, 0.88), (0.021, 0.072, 0.086), (0, -10, 0), round_=0.003, mat="page", k=0.001)
    for dz in (-0.05, 0.05):
        bk.box((0.207, -0.03, 0.88 + dz), (0.036, 0.076, 0.010), (0, -10, 0), round_=0.003, mat="gold", k=0.002)
    c.sheet(sdf.chain("cadena_libro", (0.135, -0.04, 1.02), (0.20, -0.03, 0.985), "hips", "steel", link=0.026, thick=0.004, sag=0.02))
    # broche del Círculo y correas que sostienen el anillo
    br = part("broche", "chest", 140, "gold", 0.0038, 0.003)
    br.torus((0, -0.163, 1.41), 0.034, 0.008, (90, 0, 0))
    br.ell((0, -0.160, 1.41), (0.014, 0.008, 0.014), mat="rune")
    for x in (-1, 1):
        c.sheet(sdf.tube(f"correa{x}", [(x * 0.02, -0.158, 1.40), (x * 0.14, -0.13, 1.47), (x * 0.14, 0.02, 1.53), (x * 0.05, 0.15, 1.45)],
                         [0.014] * 4, "chest", "leather", seg=5))
    # ---- brazos: manga del abrigo, brazal de cuero y mano
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        sleeve(c, f"manga_{s}", [a + (-x * 0.03, 0, 0.012), e, e + (h - e) * 0.45], [0.068, 0.050, 0.060],
               [f"upperarm.{s}", f"lowerarm.{s}"], "coat", ragged=0.03, seed=5 + x)
        br_ = part(f"brazal_{s}", f"lowerarm.{s}", 220, "leather", 0.0048, 0.006)
        br_.cap(e + (h - e) * 0.30, h + (0, 0, 0.012), 0.036, 0.026)
        for u in (0.45, 0.82):
            c.sheet(sdf.tube(f"hebilla_{s}{int(u * 100)}", ring(e + (h - e) * u, 0.037 - 0.008 * u, 0.037 - 0.008 * u, 14), 0.005,
                             f"lowerarm.{s}", "gold", seg=4, closed=True))
        hand(c, f"mano_{s}", f"hand.{s}", h, down=(0, -0.3, -1), side=(0, -1, 0), tris=260, size=1.05)
        # piernas y botas
        hp, kn, an = H[f"upperleg.{s}"], H[f"lowerleg.{s}"], H[f"foot.{s}"]
        th = part(f"muslo_{s}", f"upperleg.{s}", 220, "pants", 0.0085, 0.02, ((0.004, 18, 4),))
        th.cap(hp, kn, 0.078, 0.052)
        sh = part(f"pierna_{s}", f"lowerleg.{s}", 200, "pants", 0.008, 0.02, ((0.003, 22, 5),))
        sh.cap(kn, an + (0, 0, 0.10), 0.053, 0.040)
        bt = part(f"caña_{s}", f"lowerleg.{s}", 220, "leather", 0.0065, 0.008)
        bt.cap(kn + (an - kn) * 0.38, an + (0, 0, 0.02), 0.060, 0.048)
        bt.torus(tuple(kn + (an - kn) * 0.38), 0.056, 0.014, mat="leather")
        ft = part(f"bota_{s}", f"foot.{s}", 260, "leather", 0.006, 0.02)
        ft.cap(an + (0, 0.005, 0.0), (an[0], 0.02, 0.055), 0.050, 0.054)
        ft.cap((an[0], 0.03, 0.050), (an[0] + x * 0.008, -0.14, 0.038), 0.052, 0.034, squash=(1.0, 1.0, 0.72))
        ft.box((an[0], -0.04, 0.012), (0.052, 0.125, 0.012), round_=0.006, mat="dark")
    # daga curva al cinto
    dg = part("daga", "hips", 200, "steel", 0.0042, 0.003)
    dg.limb([(-0.16, -0.10, 0.98), (-0.20, -0.11, 0.86), (-0.21, -0.15, 0.74)], [0.016, 0.013, 0.002])
    dg.cap((-0.16, -0.10, 0.98), (-0.145, -0.09, 1.07), 0.013, 0.014, mat="leather")
    dg.cap((-0.19, -0.12, 0.985), (-0.13, -0.08, 0.975), 0.009, mat="gold")

    # ---- el Círculo: anillo de hierro partido arriba a la izquierda, con runas, dientes y esquirlas sueltas
    def circ(r, a, y=0.0):
        return RING + (r * math.sin(a), y, r * math.cos(a))
    seg_ = [sdf.tube("anillo", [circ(0.42, a) for a in np.linspace(0.75, math.tau + 0.20, 56)], list(np.linspace(0.030, 0.022, 56)),
                     "aro", "iron", seg=8),
            sdf.tube("anillo_int", [circ(0.335, a) for a in np.linspace(1.15, math.tau - 0.15, 48)], 0.009, "aro", "gold", seg=5)]
    for i in range(10):
        a = 1.0 + i * 0.52
        seg_.append(sdf.shard(f"diente{i}", circ(0.43, a), circ(0.50 + 0.035 * (i % 3), a + 0.05), 0.022, "aro", "iron", seed=i))
        seg_.append(sdf.tube(f"radio{i}", [circ(0.335, a + 0.2), circ(0.41, a + 0.2)], 0.007, "aro", "gold", seg=4))
        seg_.append(sdf.shard(f"runa{i}", circ(0.375, a, -0.035), circ(0.375, a + 0.16, -0.035), 0.022, "aro", "rune", seg=4, seed=i))
    for i, (a, r) in enumerate(((0.38, 0.44), (0.52, 0.49), (0.62, 0.40))):
        seg_.append(sdf.shard(f"trozo{i}", circ(r, a - 0.06), circ(r, a + 0.07), 0.030, "aro", "iron", seg=5, seed=20 + i))
    seg_.append(sdf.tube("mastil", [(0, 0.14, 1.34), (0, 0.20, 1.34), (0, 0.20, 1.26)], 0.018, "chest", "iron", seg=6))
    for a in (2.45, 3.83):
        seg_.append(sdf.tube(f"tirante{a}", [(0, 0.18, 1.42), circ(0.41, a)], 0.012, "chest", "iron", seg=5))
    c.sheet(seg_)
    # ---- élite: segundo anillo de púas largas, corona y hombreras con punta
    el = [sdf.tube("elite:anillo", [circ(0.56, a, 0.05) for a in np.linspace(-2.3, 2.3, 46)], 0.020, "aro", "gold", seg=6)]
    for i in range(11):
        a = -2.2 + 0.44 * i
        el.append(sdf.shard(f"elite:pua{i}", circ(0.57, a, 0.05), circ(0.72 + 0.08 * (i % 2), a, 0.05), 0.030, "aro", "iron", seed=i))
        if i % 2 == 0:
            el.append(sdf.shard(f"elite:gema{i}", circ(0.52, a, 0.03), circ(0.62, a, 0.03), 0.024, "aro", "rune", seg=5, seed=i))
    for i in range(5):
        a = -0.8 + 0.4 * i
        p = np.array((0.10 * math.sin(a), -0.02 - 0.08 * math.cos(a), 1.80))
        el.append(sdf.shard(f"elite:corona{i}", p, p + (0.07 * math.sin(a), -0.01, 0.11 + 0.05 * (i % 2 == 0)), 0.018, "head", "gold",
                            seed=i))
    for s, x in (("l", 1), ("r", -1)):
        for i in range(3):
            p = np.array((x * (0.21 + 0.012 * i), -0.04 + 0.04 * i, 1.49))
            el.append(sdf.shard(f"elite:hombro{s}{i}", p, p + (x * 0.14, 0, 0.10 - 0.025 * i), 0.038, f"upperarm.{s}", "iron", seed=i))
    c.sheet(el)

    c.clips = lambda rig: bp.clips(rig, pose, ground=lambda D, pos: c.ground(D, pos) - 0.012)
    return c


def pose(name, t, x):
    """Persona entrenada: anda erguido y medido; conjura trazando círculos y el anillo responde con giros."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    base = dict(l=v(0.01, -0.01, 0.0), r=v(-0.01, -0.01, 0.0))
    P.hand["l"], P.hand["r"] = base["l"].copy(), base["r"].copy()
    spin = 0.0   # radianes

    def hands(lo, ro):
        P.hand["l"], P.hand["r"] = base["l"] + lo, base["r"] + ro

    if name == "idle":
        b = s(TAU * t)
        P.off = v(0.018 * s(TAU * t), 0, -0.008 + 0.006 * s(2 * TAU * t))
        P.chest = E(0.02 * b, 0.03 * s(TAU * t + 1), 0)
        P.head = E(0.02 * s(TAU * t + 2), 0.20 * s(TAU * t + 1.3) * abs(b), 0)
        # la mano derecha rueda una esfera invisible
        P.hand["r"] = base["r"] + v(0.06 + 0.02 * s(TAU * 2 * t), -0.16 + 0.02 * np.cos(TAU * 2 * t), 0.22)
        P.wrist["r"] = E(0, 0.6, 0)
        spin = 0.10 * b
    elif name in ("walk", "run"):
        fast = name == "run"
        amp, duty = (0.42, 0.40) if fast else (0.24, 0.60)
        ly, lz = bp.step(t, duty, amp, 0.20 if fast else 0.09)
        ry, rz = bp.step(t + 0.5, duty, amp, 0.20 if fast else 0.09)
        P.foot["l"], P.foot["r"] = v(0, ly, lz), v(0, ry, rz)
        w = s(TAU * t)
        P.off = v(0.02 * w, 0, (-0.07 if fast else -0.035) + 0.03 * abs(np.cos(TAU * t)))
        P.hips = E(0, 0.06 * w, 0)
        P.spine = E(0.22 if fast else 0.03, -0.08 * w, 0)
        P.chest = E(0.10 if fast else 0.0, -0.10 * w, 0)
        P.head = E(-0.20 if fast else -0.01, 0.12 * w, 0)
        swing = 0.24 if fast else 0.13
        hands(v(0.02, swing * w, 0.14 if fast else 0.01), v(-0.02, -swing * w, 0.14 if fast else 0.01))
        spin = 0.05 * s(2 * TAU * t)
    elif name == "attack_a":  # traza un círculo con la derecha y lo empuja
        g = arc(x, (0, 0), (0.80, 1), (0.9, 1), (1.45, 0))
        go = arc(x, (0, 0), (0.90, 0), (1.0, 1), (1.20, 1), (1.45, 0))
        q = arc(x, (0, 0), (0.15, 0), (0.80, TAU), (1.45, TAU))
        k = g * (1 - go)
        hands(go * v(0.10, 0.12, 0.10) + k * v(0.06, -0.10, 0.25),
              k * v(0.10 + 0.20 * s(q), -0.22, 0.50 + 0.20 * np.cos(q)) + go * v(0.14, -0.42, 0.45))
        P.chest = E(-0.06 * k + 0.12 * go, -0.35 * k + 0.30 * go, 0)
        P.spine = E(-0.04 * k + 0.10 * go)
        P.head = E(0.0, 0.25 * k - 0.2 * go, 0)
        P.off = v(0, 0.05 * k - 0.12 * go, -0.07 * go)
        P.foot["r"] = v(0, -0.18 * go, 0.07 * s(np.pi * min(1, max(0, (x - 0.82) / 0.22))))
        spin = arc(x, (0, 0), (0.85, -1.2), (1.05, 2.4), (1.45, 0))
    elif name in ("attack_b", "attack_c"):  # puñal de sombra: estocada de abajo / revés alto
        g = arc(x, (0, 0), (0.70, 1), (0.88, 1.05), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.01, 1), (1.20, 1), (1.45, 0))
        if name == "attack_b":
            hands(g * v(0.04, -0.28, 0.45) + go * v(0.08, 0.20, 0.10), g * v(-0.08, 0.30, 0.20) + go * v(0.14, -0.44, 0.40))
            P.chest = E(0.14 * go, -0.55 * g + 0.40 * go, 0)
            P.off = v(0, 0.08 * g - 0.18 * go, -0.08 * g - 0.10 * go)
            P.foot["l"] = v(0, -0.24 * go, 0.09 * s(np.pi * min(1, max(0, (x - 0.82) / 0.22))))
        else:
            hands(g * v(0.10, 0.06, 0.10) + go * v(0.06, 0.20, 0.06), g * v(0.42, -0.20, 0.55) + go * v(-0.34, -0.24, 0.50))
            P.chest = E(0.02, 0.60 * g - 0.55 * go, 0)
            P.off = v(0, -0.08 * go, -0.06 * go)
        P.spine = E(-0.05 * g + 0.14 * go)
        P.head = E(-0.08 * go, 0.2 * g - 0.1 * go, 0)
        spin = 1.4 * go - 0.8 * g
    elif name in ("cast", "cast_big", "summon"):
        k = arc(x, (0, 0), (0.75, 1), (0.9, 1), (1.5, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.03, 1), (1.25, 0.9), (1.5, 0))
        if name == "cast":  # las dos manos forman el anillo ante el pecho y lo sueltan
            hands(k * v(-0.16, -0.20, 0.42) + go * v(0.04, -0.24, 0.02), k * v(0.16, -0.20, 0.34) + go * v(-0.04, -0.24, 0.08))
            P.chest = E(-0.08 * k + 0.12 * go)
            P.off = v(0, 0.04 * k - 0.09 * go, -0.05 * go)
            spin = 2.6 * k + 0.6 * go
        elif name == "cast_big":  # alza las manos sobre la cabeza y las baja abriendo la grieta
            hands(k * v(0.10, -0.06, 0.80) - go * v(-0.14, 0.24, 0.62), k * v(-0.10, -0.06, 0.80) - go * v(0.14, 0.24, 0.62))
            P.spine = E(-0.18 * k + 0.34 * go)
            P.chest = E(-0.14 * k + 0.20 * go)
            P.head = E(-0.36 * k + 0.34 * go)
            P.off = v(0, -0.10 * go, 0.02 * k - 0.20 * go)
            P.foot["l"] = v(0, -0.14 * go, 0)
            spin = arc(x, (0, 0), (0.9, TAU), (1.5, TAU))
        else:  # rodilla a tierra y la mano en el suelo llama a los huesos
            hands(go * v(0.10, -0.05, 0.20) + k * v(0.06, -0.16, 0.30), k * v(-0.04, -0.22, 0.55) - go * v(0.0, 0.14, 0.62))
            P.off = v(0, 0, -0.30 * go)
            P.spine = E(-0.10 * k + 0.42 * go)
            P.chest = E(0.22 * go)
            P.head = E(-0.20 * k - 0.10 * go)
            P.foot["r"] = v(0, 0.26 * go, 0)
            spin = arc(x, (0, 0), (1.5, -TAU))
    elif name == "taunt":  # abre los brazos: el anillo da una vuelta completa
        up = arc(t, (0, 0), (0.2, 1), (0.8, 1), (1, 0))
        hands(up * v(0.40, -0.08, 0.40), up * v(-0.40, -0.08, 0.40))
        P.chest = E(-0.12 * up)
        P.head = E(-0.22 * up, 0, 0.06 * s(TAU * 2 * t) * up)
        P.foot["l"], P.foot["r"] = v(0.07, 0, 0) * up, v(-0.07, 0, 0) * up
        spin = TAU * arc(t, (0, 0), (0.15, 0), (0.85, 1), (1, 1))
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        P.spine, P.chest = E(-0.18 * k), E(-0.14 * k, 0.28 * k, -0.08 * k)
        P.head = E(-0.34 * k, 0.3 * k, 0.15 * k)
        P.off = v(0, 0.09 * k, -0.04 * k)
        hands(k * v(0.14, -0.04, 0.16), k * v(-0.06, -0.12, 0.22))
        spin = -0.6 * k
    elif name == "stagger":
        k = arc(t, (0, 0), (0.2, 1), (0.7, 0.85), (1, 0))
        P.spine = E(0.20 * k, 0, 0.18 * k * s(t * 8))
        P.chest = E(0.14 * k, 0.25 * k * s(t * 7), 0)
        P.head = E(0.30 * k, 0.4 * k * s(t * 11), 0.25 * k * s(t * 13))
        P.off = v(0.07 * k * s(t * 8), 0.09 * k, -0.13 * k)
        hands(k * v(0.20, -0.02, 0.12), k * v(-0.20, -0.02, 0.12))
        P.foot["r"] = v(0, 0.20 * k, 0)
        spin = 1.5 * k * s(t * 9)
    elif name == "block":  # antebrazos en aspa
        k = min(1.0, t * 2.2)
        hands(k * v(-0.20, -0.20, 0.45), k * v(0.18, -0.24, 0.55))
        P.head = E(0.14 * k)
        P.chest = E(0.06 * k)
        P.off = v(0, 0.04 * k, -0.08 * k)
        spin = 0.8 * k
    elif name == "dodge":  # el paso: se pliega y gira sobre sí
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        P.off = v(0, 0.14 * k, -0.18 * k)
        P.chest = E(0.12 * k, -0.5 * k, 0)
        P.foot["l"], P.foot["r"] = v(0, 0.10 * k, 0.10 * k), v(0, 0.22 * k, 0.05 * k)
        hands(k * v(-0.14, -0.18, 0.35), k * v(0.14, -0.14, 0.25))
        spin = 2.0 * k
    elif name == "death":  # cae de rodillas, mira arriba y se desploma de costado
        k = arc(x, (0, 0), (0.55, 1), (1.7, 1))
        f = arc(x, (0, 0), (0.60, 0), (1.15, 1), (1.27, 0.93), (1.4, 1), (1.7, 1))
        P.off = v(0.14 * f, 0.02 * f, -0.42 * k - 0.34 * f)
        P.hips = E(0, 0.95 * f, 0.1 * f)
        P.spine = E(0.10 * k, 0.25 * f, 0)
        P.chest = E(-0.08 * k + 0.1 * f, 0.20 * f, 0)
        P.head = E(-0.35 * k * (1 - f) + 0.2 * f, 0.35 * f, 0.2 * f)
        hands(v(0.10, -0.05, 0.06) * k + f * v(0.10, -0.20, 0.20), v(-0.10, -0.05, 0.06) * k + f * v(0.02, -0.30, 0.16))
        P.foot["l"] = v(0.04 * f, 0.34 * k, 0)
        P.foot["r"] = v(-0.04 * f, 0.20 * k, 0)
        spin = 2.2 * f
    elif name == "spawn":  # sale de una grieta: asciende girando, con el anillo como aspa
        k = arc(x, (0, 0), (0.95, 1), (1.7, 1))
        g = arc(x, (0, 0), (0.8, 0), (1.5, 1), (1.7, 1))
        P.root_off = v(0, 0, -2.2 * (1 - k))
        P.root = E(0, -TAU * k, 0)
        P.head = E(0.45 * (1 - g))
        hands((1 - g) * v(-0.16, -0.16, 0.40), (1 - g) * v(0.16, -0.20, 0.32))
        spin = TAU * 2 * arc(x, (0, 0), (1.7, 1))
    P.local["aro"] = E(0, 0, spin)
    return P
