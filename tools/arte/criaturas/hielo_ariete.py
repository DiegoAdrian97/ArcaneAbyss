"""Ariete de cornisa: carnero de montaña macizo. Joroba de lana en mechones, dos cuernos en espiral enormes con hielo,
placas de escarcha en la frente y los hombros, pezuñas hendidas. attack_a: cornada hacia arriba y pisotón;
attack_b: escarba y carga con la cabeza baja."""
import math

import numpy as np

import bestia
import bipedo as bp
import hielo_util as hu
import quad
import sdf
from anims import kf

B = bestia.bones(
    dict(hips=((0, 0.36, 0.70), (0, 0.50, 0.70)), spine1=((0, 0.16, 0.74), (0, -0.02, 0.80)), chest=((0, -0.06, 0.82), (0, -0.30, 0.86)),
         neck=((0, -0.34, 0.86), (0, -0.52, 0.90)), head=((0, -0.52, 0.90), (0, -0.82, 0.76)), jaw=((0, -0.58, 0.80), (0, -0.78, 0.69)),
         tail1=((0, 0.52, 0.74), (0, 0.60, 0.74)), tail2=((0, 0.60, 0.74), (0, 0.66, 0.71)), tail3=((0, 0.66, 0.71), (0, 0.70, 0.66))),
    ((0.14, -0.14, 0.90), (0.22, -0.24, 0.62), (0.23, -0.14, 0.39), (0.23, -0.22, 0.12), (0.23, -0.31, 0.04)),
    ((0.15, 0.38, 0.68), (0.20, 0.24, 0.46), (0.20, 0.46, 0.27), (0.20, 0.38, 0.11), (0.20, 0.30, 0.04)))


def build(cid="ariete_cornisa"):
    c = hu.creature(cid, emis=5.0)
    c.bones = B
    c.hands = ("paw_fr", "paw_fl")
    c.mouth, c.centre = (0, -0.84, 0.76), (0, -0.05, 0.72)
    c.mats = hu.mats(
        pelt=dict(c="4c5664", c2="333b47", c2s=7.0, kind="fur", rough=0.92, bump=1.8),
        wool=dict(c="ded6c2", c2="aba490", c2s=11.0, kind="fur", rough=0.96, bump=2.6, cav=0.75),
        face=dict(c="8c94a0", c2="646c78", kind="fur", rough=0.9),
        horn=dict(c="6e665a", c2="39332c", c2s=20.0, kind="bone", rough=0.55, bump=2.2, hi=0.85, frost=0.35),
        frost=dict(c="d3e8f0", c2="86b4cc", c2s=14.0, kind="stone", rough=0.3, bump=0.8, hi=1.0, cav=0.6,
                   crack_glow=("7fe8ff", 9.0, 0.03, -0.1)),
        nose=dict(c="1d2028", kind="hide", rough=0.4))

    t = c.body("torso", 0.0085, 2900, "pelt", bone="chest", k=0.05, blend=0.04, noise=((0.005, 24, 1), (0.012, 8, 2)))
    t.ell((0, -0.14, 0.76), (0.24, 0.27, 0.25), (8, 0, 0), bone="chest")
    t.cap((0, -0.02, 0.76), (0, 0.28, 0.70), 0.18, 0.15, bone="spine1")
    t.ell((0, 0.37, 0.69), (0.20, 0.20, 0.18), bone="hips")
    t.cap((0, -0.30, 0.83), (0, -0.52, 0.89), 0.17, 0.115, bone="neck")
    bestia.legs(t, c, B, dict(sh=0.135, el=0.078, wr=0.054, paw=0.075, hip=0.155, knee=0.082, hock=0.052), hoof=True)
    t.limb([B["tail1"][1], B["tail2"][1], B["tail3"][2]], [0.075, 0.06, 0.02], ["tail1", "tail2"], k=0.02, mat="wool")

    # ---- joroba de lana: montón de vellones redondos que se muerden entre sí
    rng = np.random.default_rng(4)
    w = c.body("joroba", 0.0075, 2000, "wool", bone="chest", k=0.016, blend=0.03, noise=((0.006, 30, 3), (0.011, 14, 4)))
    w.ell((0, -0.10, 0.93), (0.22, 0.24, 0.17), bone="chest")
    for y, z, rx, n, r, bone in ((-0.33, 0.93, 0.16, 6, 0.070, "neck"), (-0.22, 1.01, 0.20, 7, 0.088, "chest"),
                                 (-0.08, 1.04, 0.21, 7, 0.095, "chest"), (0.06, 0.99, 0.19, 7, 0.085, "chest"),
                                 (0.19, 0.89, 0.16, 6, 0.070, "spine1")):
        for i in range(n):
            a = -1.75 + 3.5 * i / (n - 1) + rng.uniform(-0.12, 0.12)
            w.ell((math.sin(a) * rx, y + rng.uniform(-0.035, 0.035), z - 0.13 + math.cos(a) * 0.14),
                  (r * 0.85, r, r * 0.82), (rng.uniform(-25, 25), math.degrees(a) * 0.5, 0), bone=bone)
    locks = []

    def lock(bone, base, d, L, r, mat="wool"):
        base, d = np.array(base, float), np.array(d, float) / np.linalg.norm(d)
        locks.append(sdf.shard(f"mechon{len(locks)}", base - d * 0.02, base + d * L, r, bone, mat, seg=4, seed=len(locks)))
    for x in (-1, 1):                                    # flecos que cuelgan de la joroba y la papada
        for i in range(8):
            y = -0.32 + 0.075 * i
            bone = "neck" if i < 1 else "chest" if i < 5 else "spine1"
            lock(bone, (x * (0.20 - 0.008 * abs(i - 3)), y, 0.86 - 0.012 * i), (x * 0.35, 0.35, -1), rng.uniform(0.13, 0.22), 0.034)
    for i in range(9):
        lock("neck" if i < 6 else "chest", ((i % 3 - 1) * 0.05, -0.46 + 0.03 * (i // 3) + 0.02 * i, 0.76), ((i % 3 - 1) * 0.2, 0.25, -1),
             rng.uniform(0.10, 0.17), 0.030)
    c.sheet(locks)

    # ---- cabeza: testuz ancha, hocico romo, ojos cian
    hd = hu.part(c, "cabeza", "head", 950, "face", voxel=0.0055, k=0.022)
    hd.ell((0, -0.58, 0.91), (0.130, 0.105, 0.115), (25, 0, 0))
    hd.cap((0, -0.62, 0.895), (0, -0.80, 0.765), 0.093, 0.060, squash=(1.05, 1, 0.95))
    hd.ell((0, -0.815, 0.77), (0.058, 0.034, 0.040), (35, 0, 0), mat="nose", k=0.008)
    for x in (-1, 1):
        hd.cap((x * 0.045, -0.66, 0.945), (x * 0.12, -0.62, 0.935), 0.026, 0.030)          # arco de la ceja
        hd.ell((x * 0.092, -0.672, 0.900), (0.030, 0.026, 0.018), sub=True, k=0.006, mat="dark")
        hd.ell((x * 0.030, -0.845, 0.778), (0.012, 0.022, 0.010), (0, x * 30, 0), sub=True, k=0.004, mat="dark")
        hd.cap((x * 0.11, -0.54, 0.87), (x * 0.22, -0.50, 0.82), 0.036, 0.006, squash=(1, 0.55, 1), mat="pelt")
    jw = hu.part(c, "mandibula", "jaw", 350, "face", voxel=0.0055)
    jw.cap((0, -0.60, 0.795), (0, -0.765, 0.705), 0.052, 0.036, squash=(1.15, 1, 0.75))
    for x in (-1, 1):
        ey = hu.part(c, f"ojo{x}", "head", 60, "glow", voxel=0.003, k=0.001, noise=())
        ey.ell((x * 0.090, -0.668, 0.900), (0.022, 0.014, 0.014), (0, 0, x * 35))
    beard = []
    for i in range(7):
        x = (i - 3) * 0.016
        beard.append(sdf.shard(f"barba{i}", (x, -0.71 + abs(x) * 0.6, 0.715), (x * 1.5, -0.70, 0.56 + abs(x) * 1.2), 0.022, "jaw", "wool", seg=4, seed=i))
    c.sheet(beard)

    # ---- cuernos en espiral: nacen arriba, van atrás, bajan y vuelven adelante abriéndose
    ice = []
    for x, side in ((1, "l"), (-1, "r")):
        h = hu.part(c, f"cuerno_{side}", "head", 700, "horn", voxel=0.0062, k=0.006, noise=((0.002, 60, 7),))
        pts, rad = [], []
        for i in range(27):
            u = i / 26
            th = math.radians(112 - 360 * u)
            R = 0.205 - 0.065 * u
            pts.append(np.array((x * (0.078 + 0.29 * u ** 0.9), -0.505 + R * math.cos(th), 0.885 + R * math.sin(th))))
            rad.append(0.080 * (1 - u) ** 0.7 + 0.010)
        h.limb(pts, rad)
        for i in range(1, 22, 2):                        # anillos de crecimiento
            d = pts[i + 1] - pts[i - 1]
            d /= np.linalg.norm(d)
            h.cap(pts[i] - d * 0.008, pts[i] + d * 0.008, rad[i] * 1.14)
        rng2 = np.random.default_rng(20 + x)
        for i in (3, 7, 11, 16):                         # hielo pegado por fuera de la espiral
            out = pts[i] - (x * (0.078 + 0.29 * (i / 26) ** 0.9), -0.505, 0.885)
            out = out / np.linalg.norm(out) + (x * 0.35, 0, 0)
            hu.spikes(ice, rng2, f"hielo_cuerno{side}", "head", pts[i] + out * rad[i] * 0.5, out, 3, 0.11, 0.026, 0.022)
        hu.spikes(ice, rng2, f"punta{side}", "head", pts[-1], pts[-1] - pts[-3], 1, 0.09, 0.022, 0.0, jit=0.05)

    # ---- placas de escarcha: testuz y hombros
    def plate(name, bone, at, half, rot, tris=240, seed=0):
        p = hu.part(c, name, bone, tris, "frost", voxel=0.0062, k=0.008, noise=((0.005, 26, seed),), sharp=35)
        p.box(at, half, rot, round_=0.012, chisel=12, seed=seed)
        return p
    plate("testuz", "head", (0, -0.665, 0.985), (0.085, 0.035, 0.095), (-38, 0, 0), 340, 3)
    plate("caballete", "head", (0, -0.755, 0.885), (0.040, 0.020, 0.075), (-52, 0, 0), 180, 4)
    for x, side in ((1, "l"), (-1, "r")):
        plate(f"hombro_{side}", f"scap_f{side}", (x * 0.285, -0.20, 0.82), (0.036, 0.125, 0.12), (10, x * 14, x * 8), 320, 6 + x)
        plate(f"hombro2_{side}", f"scap_f{side}", (x * 0.27, -0.09, 0.93), (0.032, 0.095, 0.07), (25, x * 34, 0), 200, 9 + x)
        rng3 = np.random.default_rng(40 + x)
        hu.spikes(ice, rng3, f"hombrera{side}", f"scap_f{side}", (x * 0.29, -0.14, 0.93), (x * 0.7, 0.25, 0.8), 4, 0.13, 0.030, 0.045)
    hu.spikes(ice, np.random.default_rng(8), "barbilla", "jaw", (0, -0.72, 0.70), (0, -0.1, -1), 4, 0.07, 0.012, 0.035)
    c.sheet(ice)

    # ---- élite: cresta de cristales sobre la joroba y un tercer cuerno en ariete
    el = []
    rng = np.random.default_rng(11)
    for i, (y, z, L, bone) in enumerate(((-0.30, 1.06, 0.20, "neck"), (-0.18, 1.12, 0.32, "chest"), (-0.04, 1.14, 0.38, "chest"),
                                         (0.10, 1.07, 0.28, "chest"), (0.24, 0.92, 0.20, "spine1"))):
        hu.spikes(el, rng, "elite:cresta", bone, (0, y, z), (0, 0.45, 1), 1, L, 0.055, 0.01, jit=0.12)
        for x in (-1, 1):
            hu.spikes(el, rng, "elite:cresta", bone, (x * 0.09, y, z - 0.05), (x * 0.6, 0.35, 1), 1, L * 0.6, 0.038, 0.012, jit=0.1)
    el.append(sdf.shard("elite:estoque", (0, -0.70, 0.98), (0, -0.96, 1.18), 0.052, "head", "ice", seg=6, seed=2))
    c.sheet(el)

    c.clips = lambda rig: clips(rig, c.ground)
    return c


def clips(rig, ground):
    keep = dict(quad.LEN)
    quad.LEN.update(bp.LEN)                              # duraciones del contrato
    try:
        return bestia.clips(rig, ground, overlay)
    finally:
        quad.LEN.update(keep)


def overlay(P, name, t):
    """Pesado y terco: trote con la testuz baja; la cornada sube desde el piso y la carga va con los cuernos de punta."""
    s, TAU = math.sin, math.tau
    T = bp.LEN[name]
    x = t * T
    f = lambda *k: float(kf(x, *k))
    if name == "idle":
        P.jaw = 0.05 + 0.05 * max(0, s(TAU * 3 * t))     # rumia
        P.neck = 0.05 + 0.05 * s(TAU * t)
        stomp = max(0.0, s(TAU * (t - 0.55) * 4)) if 0.55 < t < 0.8 else 0.0
        P.feet["fr"] = (-0.02 * stomp, 0.09 * stomp, 0.7 * stomp)
    elif name == "walk":                                 # dos trancos por ciclo de 1,5 s
        quad.gait(P, t * 2, (0.25, 0.75, 0.0, 0.5), 0.64, 0.24, 0.12)
        P.off = np.array((0.025 * s(TAU * 2 * t), 0, -0.09 + 0.022 * s(TAU * 4 * t)))
        P.neck, P.head = 0.26 + 0.06 * s(TAU * 4 * t), -0.08
        P.roll = 0.035 * s(TAU * 2 * t)
        P.tail = (0.1, 0.3 * s(TAU * 2 * t))
    elif name == "run":
        quad.gait(P, t, (0.45, 0.55, 0.0, 0.10), 0.34, 0.36, 0.25, 1.2)
        P.neck, P.head = 0.42 + 0.06 * s(TAU * t), 0.05
    elif name == "attack_a":                             # baja la testuz, engancha hacia arriba y cae pisando
        P.feet, P.roll, P.nyaw = {}, 0.0, f((0, 0), (0.8, 0.12), (1.0, -0.10), (1.45, 0))
        P.neck = f((0, 0.05), (0.55, 0.75), (0.8, 0.85), (1.0, -0.55), (1.18, -0.45), (1.45, 0.05))
        P.head = f((0, -0.05), (0.8, 0.30), (1.0, -0.45), (1.18, -0.3), (1.45, -0.05))
        P.pitch = f((0, 0), (0.8, 0.10), (1.0, -0.40), (1.14, -0.30), (1.3, 0.06), (1.45, 0))
        P.off = np.array((0, f((0, 0), (0.8, 0.14), (1.0, -0.16), (1.45, 0)), f((0, -0.03), (0.8, -0.15), (1.0, 0.05), (1.3, -0.08), (1.45, -0.03))))
        up = kf(x, (0, (0, 0, 0)), (0.8, (0.04, 0.0, 0)), (1.0, (-0.20, 0.34, 1.3)), (1.14, (-0.26, 0.30, 1.1)), (1.27, (-0.14, 0, 0)), (1.45, (0, 0, 0)))
        P.feet["fl"] = tuple(up)
        P.feet["fr"] = tuple(kf(x, (0, (0, 0, 0)), (0.8, (0.04, 0, 0)), (1.0, (-0.14, 0.24, 1.0)), (1.14, (-0.22, 0.26, 1.0)), (1.29, (-0.10, 0, 0)), (1.45, (0, 0, 0))))
        P.jaw = f((0, 0.05), (0.8, 0.1), (1.0, 0.55), (1.45, 0.05))
        P.tail = (f((0, 0), (0.8, 0.5), (1.45, 0)), 0.0)
    elif name == "attack_b":                             # escarba dos veces y sale disparado con la cabeza baja
        P.feet = {}
        low = f((0, 0), (0.45, 0.85), (0.8, 1), (1.3, 1), (1.45, 0))
        P.neck, P.head = 0.05 + 0.88 * low, -0.05 + 0.38 * low
        P.off = np.array((0, f((0, 0), (0.8, 0.20), (1.0, -0.20), (1.3, -0.16), (1.45, 0)), f((0, -0.03), (0.8, -0.17), (1.0, -0.07), (1.3, -0.07), (1.45, -0.03))))
        P.pitch = f((0, 0), (0.8, 0.14), (1.0, 0.06), (1.3, 0.08), (1.45, 0))
        P.spine = f((0, 0), (0.8, 0.20), (1.0, -0.18), (1.2, 0.12), (1.45, 0))
        if x < 0.8:
            k = max(0.0, s(math.pi * ((x - 0.1) / 0.32))) if 0.1 < x < 0.74 else 0.0
            P.feet["fr"] = (0.16 * s(TAU * (x - 0.1) / 0.32) * (k > 0), 0.13 * k, 0.9 * k)
        elif x < 1.4:
            quad.gait(P, (x - 0.8) / 0.42, (0.45, 0.55, 0.0, 0.10), 0.3, 0.42, 0.24, 1.2)
        P.jaw = f((0, 0.05), (0.8, 0.45), (1.0, 0.2), (1.45, 0.05))
        P.tail = (f((0, 0), (0.8, 0.6), (1.45, 0)), 0.3 * s(x * 30) * (x < 0.8))
    elif name == "taunt":                                # escarba y sacude la cornamenta
        up = float(kf(t, (0, 0), (0.2, 1), (0.8, 1), (1, 0)))
        P.neck, P.head, P.pitch, P.spine = 0.05 + 0.5 * up, 0.15 * up, 0.04 * up, 0.0
        P.nyaw, P.hroll = 0.3 * s(TAU * 3 * t) * up, 0.3 * s(TAU * 3 * t + 1) * up
        P.off = np.array((0, 0.04 * up, -0.08 * up))
        k = max(0.0, s(TAU * 2.5 * t)) * up
        P.feet["fr"] = (0.14 * s(TAU * 2.5 * t + 1) * up, 0.12 * k, 0.9 * k)
    elif name == "block":
        k = min(1.0, t * 2.5)
        P.neck, P.head = 0.8 * k, 0.35 * k
    elif name == "death":                                # la joroba es ancha: queda volcado sin hundir el cuerno
        P.head *= 0.5
        P.nyaw = -0.25 * min(1.0, x)
