"""Pastor de las cumbres: gigante encorvado con capa de lana y cencerros, cabeza de cabra montés de cuernos largos,
cayado curvo con farol helado. summon: golpea el cayado y sopla el cuerno; cast: lo clava y abre la línea de falla."""
import math

import numpy as np

import bipedo as bp
import fam_util
import hielo_util as hu
import sdf
from hielo_util import E, arc, v

J = dict(root=(0, 0, 0), hips=(0, 0.10, 1.02), spine=(0, 0.08, 1.20), chest=(0, 0.02, 1.40), head=(0, -0.34, 1.74))
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperarm.{s}": (x * 0.37, -0.08, 1.64), f"lowerarm.{s}": (x * 0.56, 0.06, 1.33), f"hand.{s}": (x * 0.60, -0.15, 1.02),
              f"handslot.{s}": (x * 0.61, -0.20, 0.95),
              f"upperleg.{s}": (x * 0.18, 0.09, 0.97), f"lowerleg.{s}": (x * 0.23, -0.05, 0.56),
              f"foot.{s}": (x * 0.26, 0.09, 0.15), f"toes.{s}": (x * 0.26, -0.13, 0.05)})
ST = v(-0.63, -0.21, 0)                                  # eje del cayado
FAROL = v(-0.63, -0.55, 1.93)                            # de dónde cuelga el farol
BELLS = dict(cencerro1=(0.13, -0.335, 1.36, 0.085), cencerro2=(-0.10, -0.32, 1.27, 0.070), cencerro3=(0.30, 0.34, 1.17, 0.095),
             cencerro4=(-0.24, 0.40, 1.08, 0.080))
MOUTHPIECE = v(-0.09, -0.05, 0.13)                       # boquilla del cuerno respecto de la mano izquierda
MUZZLE = v(0, -0.70, 1.66)


def build(cid="pastor_cumbres"):
    c = hu.creature(cid, emis=4.8)
    extra = {n: ("chest", (x, y, z), (x, y, z - 0.15)) for n, (x, y, z, _) in BELLS.items()}
    extra["farol"] = ("hand.r", tuple(FAROL), tuple(FAROL - (0, 0, 0.2)))
    c.bones = bp.bones(J, extra)
    c.mouth, c.centre = (-0.40, -1.30, 1.22), (0, 0, 1.25)
    c.mats = hu.mats(
        wool=dict(c="d9d1bc", c2="a29a84", c2s=10.0, kind="fur", rough=0.96, bump=2.8, cav=0.75),
        cape=dict(c="8a8574", c2="5e5a50", c2s=8.0, kind="fur", rough=0.95, bump=2.2),
        hide=dict(c="39414f", c2="262d39", kind="hide", rough=0.8, bump=1.6, frost=0.2),
        face=dict(c="7d8694", c2="555d6b", kind="fur", rough=0.9),
        horn=dict(c="6b6254", c2="37302a", c2s=22.0, kind="bone", rough=0.55, bump=2.2, hi=0.85, frost=0.35),
        wood=dict(c="5a4636", c2="33271d", c2s=14.0, kind="bone", rough=0.85, bump=2.0, frost=0.3),
        bronze=dict(c="9c7c48", kind="metal", rough=0.45, metal=0.9, rust="3a5a58", hi=1.0, frost=0.25),
        iron=dict(c="454b55", kind="metal", rough=0.45, metal=0.85, hi=0.9, frost=0.35),
        hoof=dict(c="2a2a30", kind="bone", rough=0.4, hi=0.8))
    rng = np.random.default_rng(41)

    def part(name, bone, tris, mat, voxel=0.0065, k=0.012, noise=((0.002, 40, 5),), **kw):
        return hu.part(c, name, bone, tris, mat, voxel=voxel, k=k, noise=noise, **kw)

    # ---- torso enorme y encorvado
    t = c.body("torso", 0.0085, 900, "hide", bone="chest", k=0.06, blend=0.05, noise=((0.005, 22, 1), (0.008, 9, 2)))
    t.ell((0, -0.04, 1.50), (0.31, 0.23, 0.27), (22, 0, 0), bone="chest")
    t.cap((-0.30, -0.07, 1.64), (0.30, -0.07, 1.64), 0.12, bone="chest")
    t.cap((0, -0.14, 1.66), (0, -0.32, 1.73), 0.12, 0.085, bone="chest")
    t.ell((0, 0.06, 1.23), (0.22, 0.18, 0.17), bone="spine")
    t.ell((0, 0.09, 1.03), (0.23, 0.17, 0.13), bone="hips")
    # ---- giba y cogote de lana
    w = c.body("lana", 0.0082, 1500, "wool", bone="chest", k=0.016, blend=0.035, noise=((0.007, 28, 3), (0.012, 12, 4)))
    w.ell((0, 0.10, 1.65), (0.30, 0.20, 0.21), (25, 0, 0))
    for y, z, rx, n, r in ((-0.14, 1.78, 0.23, 7, 0.085), (0.02, 1.86, 0.29, 8, 0.105), (0.18, 1.79, 0.30, 8, 0.110),
                           (0.27, 1.62, 0.27, 7, 0.100), (0.27, 1.44, 0.22, 6, 0.085)):
        for i in range(n):
            a = -1.8 + 3.6 * i / (n - 1) + rng.uniform(-0.1, 0.1)
            w.ell((math.sin(a) * rx, y + rng.uniform(-0.03, 0.03), z - 0.13 + math.cos(a) * 0.13),
                  (r * 0.95, r * 0.95, r * 0.8), (rng.uniform(-25, 25), math.degrees(a) * 0.4, 0))
    for x in (-1, 1):                                    # pelerina sobre los hombros
        for i in range(5):
            w.ell((x * (0.36 + 0.02 * math.sin(i * 2)), -0.20 + 0.085 * i, 1.72 - 0.012 * abs(i - 2)), (0.085, 0.062, 0.062), (0, x * 25, 0))
    locks = []

    def tuft(W, p, d, L, r, mat="wool"):
        p, d = np.array(p, float), np.array(d, float) / np.linalg.norm(d)
        s = sdf.shard(f"mechon{len(locks)}", p - d * 0.025, p + d * L, r, "chest", mat, seg=4, seed=len(locks))
        s.W = [dict(W)] * len(s.V)
        locks.append(s)
    for x in (-1, 1):
        for i in range(7):
            tuft({"chest": 1.0}, (x * (0.40 - 0.015 * i * (i > 3)), -0.21 + 0.075 * i, 1.67), (x * 0.3, 0.1, -1), rng.uniform(0.12, 0.22), 0.036)
    for i in range(9):
        a = -1.0 + 0.25 * i
        tuft({"chest": 1.0}, (0.19 * math.sin(a), -0.27, 1.62 - 0.02 * math.cos(a)), (math.sin(a) * 0.3, -0.25, -1), rng.uniform(0.11, 0.19), 0.034)

    # ---- capa larga de lana
    def cape_w(p, u, k):
        hip = float(sdf.smooth(1.34, 1.08, p[2]))
        leg = float(sdf.smooth(0.95, 0.40, p[2])) * 0.7
        side = float(sdf.smooth(-0.15, 0.15, p[0]))
        W = {"chest": 1 - hip, "hips": hip * (1 - leg), "upperleg.l": hip * leg * side, "upperleg.r": hip * leg * (1 - side)}
        return {n: a for n, a in W.items() if a > 0.002}

    def cape(u, k, inset=0.0):
        a = 1.15 + (math.tau - 2.30) * u                  # 0 = frente
        rx = float(np.interp(k, (0, 0.3, 1), (0.36, 0.42, 0.48))) - inset
        ry = float(np.interp(k, (0, 0.3, 1), (0.30, 0.34, 0.37))) - inset
        fold = 0.022 * math.sin(a * 11) * k
        return (math.sin(a) * (rx + fold), 0.06 - math.cos(a) * (ry + fold), 1.68 - 1.28 * k)
    c.sheet(sdf.cloth("capa", cape, 22, 10, cape_w, "cape", ragged=0.22, seed=5, holes=0.03))
    for row, (k, n, L) in enumerate(((0.34, 15, 0.16), (0.62, 17, 0.17), (0.90, 19, 0.15))):
        for i in range(n):
            u = (i + 0.5 * (row % 2)) / n
            p = np.array(cape(u, k, -0.012))
            tuft(cape_w(p, u, k), p, (p[0] * 0.5, p[1] * 0.5, -1), L * rng.uniform(0.8, 1.2), 0.036)
    c.sheet(locks)

    # ---- cabeza de cabra montés
    hd = part("cabeza", "head", 750, "face", voxel=0.0058, k=0.025)
    hd.ell((0, -0.40, 1.82), (0.115, 0.125, 0.125), (20, 0, 0))
    hd.cap((0, -0.45, 1.81), (0, -0.64, 1.68), 0.090, 0.052, squash=(0.95, 1, 1.05))
    hd.cap((0, -0.30, 1.72), (0, -0.40, 1.81), 0.085, 0.095)
    hd.cap((0, -0.46, 1.75), (0, -0.61, 1.64), 0.040, 0.034)
    hd.box((0, -0.645, 1.648), (0.062, 0.05, 0.007), (30, 0, 0), round_=0.004, sub=True, k=0.004, mat="dark")
    for x in (-1, 1):
        hd.cap((x * 0.04, -0.49, 1.875), (x * 0.115, -0.43, 1.87), 0.026, 0.030)
        hd.ell((x * 0.088, -0.495, 1.833), (0.028, 0.028, 0.017), sub=True, k=0.006, mat="dark")
        hd.ell((x * 0.027, -0.672, 1.695), (0.010, 0.018, 0.012), (0, x * 30, 0), sub=True, k=0.004, mat="dark")
        hd.cap((x * 0.11, -0.37, 1.81), (x * 0.27, -0.34, 1.77), 0.034, 0.005, squash=(1, 0.55, 1.1))
    for x in (-1, 1):
        ey = part(f"ojo{x}", "head", 50, "glow", voxel=0.0032, k=0.001, noise=())
        ey.ell((x * 0.086, -0.492, 1.832), (0.020, 0.013, 0.012), (0, 0, x * 35))
    beard = []
    for i in range(9):
        x = (i % 3 - 1) * 0.022
        y = -0.60 + 0.035 * (i // 3)
        beard.append(sdf.shard(f"barba{i}", (x, y, 1.66), (x * 1.6, y + 0.02, 1.44 - 0.04 * (i // 3 == 1) - 0.03 * (i % 3 == 1)), 0.026, "head", "wool", seg=4, seed=i))
    c.sheet(beard)
    ice = []
    for x in (-1, 1):                                    # cuernos en cimitarra, con nudos
        h = part(f"cuerno{x}", "head", 420, "horn", voxel=0.0062, k=0.006, noise=((0.002, 60, 7),))
        pts = [v(x * 0.062, -0.42, 1.91), v(x * 0.11, -0.39, 2.09), v(x * 0.19, -0.27, 2.23), v(x * 0.29, -0.09, 2.29),
               v(x * 0.39, 0.09, 2.24), v(x * 0.48, 0.22, 2.10), v(x * 0.55, 0.26, 1.96)]
        rad = [0.058, 0.052, 0.045, 0.037, 0.029, 0.019, 0.006]
        h.limb(pts, rad)
        for i in range(10):
            u = 0.25 + i * 0.42
            j = int(u)
            q = pts[j] + (pts[j + 1] - pts[j]) * (u - j)
            r = rad[j] + (rad[j + 1] - rad[j]) * (u - j)
            d = (pts[j + 1] - pts[j]) / np.linalg.norm(pts[j + 1] - pts[j])
            h.ell(q + v(0, -0.6, 0.8) * r * 0.55, (r * 0.95, r * 0.75, r * 0.6))
        hu.spikes(ice, rng, f"carambano{x}", "head", pts[3] - (0, 0, 0.03), (0, 0, -1), 3, 0.10, 0.013, 0.02, jit=0.1)

    # ---- brazos largos de piel curtida, muñequeras de lana
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = (np.array(J[f"{n}.{s}"], float) for n in ("upperarm", "lowerarm", "hand"))
        u = part(f"brazo_{s}", f"upperarm.{s}", 220, "hide", voxel=0.0068, k=0.025)
        u.cap(a, e, 0.115, 0.075)
        u.ell(a + (e - a) * 0.4, (0.10, 0.10, 0.13))
        f = part(f"ante_{s}", f"lowerarm.{s}", 200, "hide", voxel=0.0062, k=0.02)
        f.cap(e, h, 0.072, 0.055)
        f.ell(e, (0.082, 0.082, 0.082))
        band = part(f"lanilla_{s}", f"lowerarm.{s}", 170, "wool", voxel=0.0058, noise=((0.008, 34, 6),))
        d = (h - e) / np.linalg.norm(h - e)
        side = np.cross(d, (0, 1, 0))
        side /= np.linalg.norm(side)
        up = np.cross(d, side)
        for i in range(8):
            q = i * math.tau / 8
            band.ell(h - d * 0.09 + (side * math.cos(q) + up * math.sin(q)) * 0.055, (0.036, 0.036, 0.046))
    g = part("mano_r", "hand.r", 300, "hide", voxel=0.0055, k=0.01)
    h = np.array(J["hand.r"], float)
    g.cap(h, (ST[0], -0.19, 0.99), 0.050, 0.055)
    g.ell((ST[0], -0.20, 0.97), (0.065, 0.065, 0.080))
    for z in (0.93, 0.975, 1.02):
        g.torus((ST[0], -0.21, z), 0.042, 0.020)
    fam_util.hand(c, "mano_l", "hand.l", np.array(J["hand.l"], float), down=(0.05, -0.4, -1), side=(0, -1, 0), mat="hide", tris=300, size=1.55)

    # ---- piernas de cabra con pezuña hendida
    for s, x in (("l", 1), ("r", -1)):
        hp, kn, an = (np.array(J[f"{n}.{s}"], float) for n in ("upperleg", "lowerleg", "foot"))
        th = part(f"muslo_{s}", f"upperleg.{s}", 160, "hide", voxel=0.0075, k=0.02)
        th.cap(hp, kn, 0.125, 0.082)
        sh = part(f"canilla_{s}", f"lowerleg.{s}", 160, "hide", voxel=0.0065)
        sh.cap(kn, an, 0.078, 0.052)
        sh.ell(kn, (0.084, 0.090, 0.084))
        fl = part(f"flecos_{s}", f"lowerleg.{s}", 130, "wool", voxel=0.0062, noise=((0.008, 34, 8),))
        for i in range(6):
            q = i * math.tau / 6
            fl.cap((x * 0.26 + 0.05 * math.cos(q), 0.07 + 0.05 * math.sin(q), 0.27), (x * 0.26 + 0.085 * math.cos(q), 0.07 + 0.085 * math.sin(q), 0.15), 0.035, 0.014)
        ft = part(f"pezuna_{s}", f"foot.{s}", 180, "hoof", voxel=0.0058, k=0.008, sharp=40)
        fx = x * 0.26
        ft.cap((fx, 0.09, 0.16), (fx, -0.01, 0.06), 0.055, 0.072)
        ft.cap((fx, 0.00, 0.055), (fx, -0.11, 0.045), 0.082, 0.070, squash=(1, 1, 0.65))
        ft.box((fx, -0.13, 0.05), (0.007, 0.075, 0.07), sub=True, k=0.003, mat="dark")

    # ---- cinto, correas y cencerros
    belt = part("cinto", "hips", 200, "wood", voxel=0.0072, noise=())
    belt.torus((0, 0.09, 1.07), 0.21, 0.030)
    belt.ell((0, -0.125, 1.07), (0.060, 0.022, 0.060), mat="bronze")
    c.sheet(sdf.cloth("delantal", lambda u, k: ((u - 0.5) * 0.30 * (1 - 0.15 * k), -0.135 - 0.02 * k, 1.05 - 0.55 * k), 8, 9,
                      lambda p, u, k: {"hips": 1.0}, "cape", ragged=0.35, seed=8))
    cords = [sdf.tube("collera", [(0.13, -0.335, 1.38), (0.19, -0.29, 1.56), (0.24, -0.15, 1.74)], 0.014, "chest", "wood", seg=5),
             sdf.tube("collera2", [(-0.10, -0.32, 1.29), (-0.18, -0.29, 1.52), (-0.24, -0.15, 1.74)], 0.014, "chest", "wood", seg=5)]
    for n, (x, y, z, r) in BELLS.items():
        b = part(n, n, 170, "bronze", voxel=0.0055, k=0.006, noise=((0.001, 40, 2),), sharp=40)
        b.cap((x, y, z - r * 0.5), (x, y, z - r * 2.0), r * 0.55, r * 0.85, squash=(1.1, 0.8, 1))
        b.torus((x, y, z - r * 0.18), r * 0.25, r * 0.09, (90, 0, 0))
        b.ell((x, y, z - r * 2.25), (r * 0.78, r * 0.55, r * 0.9), sub=True, k=0.005, mat="dark")
        b.ell((x, y, z - r * 2.05), (r * 0.18, r * 0.18, r * 0.26), mat="iron")
        cords.append(sdf.tube(f"{n}_tira", [(x, y + (0.02 if y < 0 else -0.03), z + 0.10), (x, y, z - r * 0.15)], 0.012, n, "wood", seg=4))
    c.sheet(cords)

    # ---- cayado: vara nudosa, gancho vuelto hacia adelante y farol helado
    st = part("cayado", "hand.r", 600, "wood", voxel=0.0062, k=0.012, noise=((0.003, 30, 9), (0.005, 12, 10)))
    sx, sy = ST[0], ST[1]
    st.limb([(sx, sy, 0.09), (sx - 0.012, sy, 0.75), (sx + 0.008, sy, 1.40), (sx, sy, 1.98), (sx, sy - 0.04, 2.18),
             (sx, sy - 0.17, 2.28), (sx, sy - 0.31, 2.21), (sx, sy - 0.35, 2.08), (sx, sy - 0.29, 2.00), (sx, sy - 0.23, 2.05)],
            [0.030, 0.037, 0.038, 0.042, 0.042, 0.036, 0.032, 0.028, 0.023, 0.014])
    for z in (1.20, 1.90):
        st.torus((sx, sy, z), 0.042, 0.013, mat="iron")
    fx_, fy, fz = FAROL
    hang = [sdf.tube("cadena", [(fx_, fy, 2.19), (fx_, fy, fz)], 0.008, "farol", "iron", seg=4)]
    c.sheet(hang)
    la = part("farol_armazon", "farol", 340, "iron", voxel=0.0048, k=0.004, noise=(), sharp=40)
    la.cap((fx_, fy, fz), (fx_, fy, fz - 0.05), 0.012, 0.085)
    la.torus((fx_, fy, fz - 0.055), 0.078, 0.012)
    la.torus((fx_, fy, fz - 0.23), 0.078, 0.014)
    la.ell((fx_, fy, fz - 0.245), (0.075, 0.075, 0.020))
    for i in range(4):
        a = i * math.tau / 4 + 0.78
        la.cap((fx_ + 0.078 * math.cos(a), fy + 0.078 * math.sin(a), fz - 0.055), (fx_ + 0.078 * math.cos(a), fy + 0.078 * math.sin(a), fz - 0.23), 0.010)
    fl = part("farol_luz", "farol", 100, "glow", voxel=0.005, noise=())
    hu.prism(fl, (fx_, fy, fz - 0.215), (fx_, fy, fz - 0.075), 0.048, tip=0.05, base_tip=0.04)
    hu.spikes(ice, rng, "farol_hielo", "farol", (fx_, fy, fz - 0.25), (0, 0, -1), 5, 0.11, 0.016, 0.045, jit=0.15)
    hu.spikes(ice, rng, "cayado_hielo", "hand.r", (sx, sy - 0.20, 2.23), (0, 0, -1), 3, 0.09, 0.012, 0.05, jit=0.1)
    # ---- cuerno de soplar, en la izquierda
    m = np.array(J["hand.l"], float) + MOUTHPIECE
    bw = part("bocina", "hand.l", 300, "horn", voxel=0.0055, k=0.006)
    hpts = [m, m + (0.055, -0.02, -0.08), m + (0.11, -0.07, -0.14), m + (0.16, -0.15, -0.14), m + (0.20, -0.23, -0.09)]
    bw.limb(hpts, [0.015, 0.024, 0.033, 0.045, 0.066])
    bw.ell(hpts[-1] + (0.02, -0.03, 0.02), (0.052, 0.052, 0.052), sub=True, k=0.006, mat="dark")
    for i in (0, 3):
        bw.ell(hpts[i], (0.022 + 0.017 * i,) * 3, mat="bronze", k=0.002)
    c.sheet(ice)
    # ---- élite: cornamenta doble y púas de hielo en la giba
    el = []
    for x in (-1, 1):
        el.append(sdf.tube(f"elite:cuerno{x}", [(x * 0.11, -0.37, 1.86), (x * 0.27, -0.43, 1.94), (x * 0.40, -0.52, 2.07), (x * 0.42, -0.60, 2.24)],
                           [0.040, 0.030, 0.019, 0.002], "head", "ice", seg=6))
    for i, (px, py, pz, L) in enumerate(((0, 0.10, 1.96, 0.46), (0.18, 0.16, 1.90, 0.36), (-0.18, 0.16, 1.90, 0.36), (0, 0.29, 1.80, 0.36),
                                          (0.30, 0.10, 1.78, 0.28), (-0.30, 0.10, 1.78, 0.28))):
        el.append(sdf.shard(f"elite:pua{i}", (px, py, pz - 0.05), (px * 1.8, py + L * 0.55, pz + L * 0.75), 0.060, "chest", "ice", seg=6, seed=i))
    c.sheet(el)

    c.clips = lambda rig: bp.clips(rig, pose, ground=c.ground)
    return c


def blow(P, k):
    """Lleva la boquilla del cuerno al hocico (k 0..1)."""
    if k <= 0:
        return
    sh, rest = v(*J["upperarm.l"]), v(*J["hand.l"])
    Dc = P.root @ P.hips @ P.spine @ P.chest
    chest = v(*J["chest"])
    Dh = P.head
    muzzle = v(*J["head"]) + Dh @ (MUZZLE - v(*J["head"]))       # en el marco del pecho
    aim = E(0.15, -0.15)
    goal = muzzle - aim @ MOUTHPIECE
    off = (goal - chest) - (sh - chest) - (rest - sh)
    P.hand["l"] = P.hand["l"] * (1 - k) + off * k
    P.aim["l"] = E(0.15 * k, -0.15 * k)


def pose(name, t, x):
    """Camina como quien sube una cuesta, apoyado en el cayado; los cencerros van siempre medio paso tarde."""
    P = bp.Pose()
    s, TAU = math.sin, bp.TAU
    f = lambda *k: float(arc(x, *k))
    rest_r, rest_l = v(0, -0.02, 0.02), v(0.01, -0.02, 0.02)
    P.hand["r"], P.hand["l"] = rest_r, rest_l
    P.aim["r"] = E()
    P.spine, P.chest, P.head = E(0.03), E(0.04), E(0.0)
    swing, lamp = 0.0, (0.0, 0.0)
    if name == "idle":
        b = s(TAU * t)
        P.off = v(0.02 * s(TAU * t + 1), 0, -0.03 + 0.010 * b)
        P.chest = E(0.04 + 0.025 * b, 0.04 * s(TAU * t + 2))
        P.head = E(-0.03 * b, 0.35 * s(TAU * t) * abs(s(TAU * t)), 0.06 * s(TAU * t - 1))
        P.hand["l"] = rest_l + v(0, 0, 0.015 * s(TAU * t - 0.7))
        swing = 0.07 * s(TAU * 2 * t)
        lamp = (0.08 * s(TAU * t), 0.06 * s(TAU * t + 1.4))
    elif name in ("walk", "run"):
        fast = name == "run"
        amp = 0.36 if fast else 0.24
        for side, ph in (("l", 0.0), ("r", 0.5)):
            dy, dz = bp.step(t + ph, 0.48 if fast else 0.64, amp, 0.18 if fast else 0.11)
            P.foot[side] = v(0, dy, dz)
        P.off = v(0.05 * s(TAU * t), 0, -0.08 + 0.05 * abs(s(TAU * t)))
        P.hips = E(0, 0.10 * s(TAU * t), 0.05 * s(TAU * t))
        P.spine = E(0.18 if fast else 0.07, 0, -0.03 * s(TAU * t))
        P.chest = E(0.08 if fast else 0.04, -0.14 * s(TAU * t))
        P.head = E(-0.20 if fast else -0.05 + 0.05 * s(2 * TAU * t), 0.08 * s(TAU * t))
        P.hand["l"] = rest_l + v(0, 0.22 * s(TAU * t), 0.04)
        if fast:                                           # trota con el cayado en ristre
            P.hand["r"] = v(0.04, -0.06 - 0.10 * s(TAU * t), 0.20 + 0.04 * s(2 * TAU * t))
            P.aim["r"] = E(0.45)
        else:                                              # clava el cayado y se empuja
            P.hand["r"] = rest_r + v(0, -0.18 * math.cos(TAU * t), 0.08 * max(0, -s(TAU * t)))
            P.aim["r"] = E(0.18 * math.cos(TAU * t))
        swing = 0.35 * s(2 * TAU * t - 1.2)
        lamp = (0.22 * s(TAU * t - 1.0), 0.14 * s(TAU * t - 0.4))
    elif name == "summon":                                 # dos golpes de cayado y un toque largo de cuerno
        lift = float(arc(t, (0, 0), (0.12, 1), (0.22, 0), (0.32, 1), (0.44, 0), (1, 0)))
        horn = float(arc(t, (0, 0), (0.38, 0), (0.55, 1), (0.88, 1), (1, 0)))
        P.hand["r"] = rest_r + v(-0.02, -0.08, 0.28) * lift
        P.chest = E(0.04 + 0.12 * (1 - lift) * float(arc(t, (0, 0), (0.2, 1), (0.5, 0), (1, 0))) - 0.24 * horn)
        P.spine = E(0.03 - 0.10 * horn)
        P.head = E(-0.30 * horn)
        P.off = v(0, 0, -0.03 - 0.08 * horn - 0.05 * max(0, s(TAU * 4.5 * t)) * (t < 0.45))
        blow(P, horn)
        swing = 0.4 * s(t * 40) * (t < 0.6) * (1 - t)
        lamp = (0.3 * s(t * 30) * (1 - t), 0.2 * s(t * 23) * (1 - t))
    elif name in ("cast", "attack_b"):                     # alza el cayado con las dos manos y lo clava delante
        up = f((0, 0), (0.6, 0.95), (0.8, 1), (0.9, 1.02), (1.0, 0), (1.45, 0))
        hit = f((0, 0), (0.9, 0), (1.0, 1), (1.25, 1), (1.45, 0))
        P.hand["r"] = rest_r + v(0.22, -0.20, 0.55) * up + v(0.22, -0.36, 0.30) * hit
        P.aim["r"] = E(-0.22 * up + 0.10 * hit, 0.0)
        P.hand["l"] = rest_l + v(-0.62, -0.44, 0.34) * up + v(-0.66, -0.42, 0.14) * hit
        P.spine = E(0.03 - 0.16 * up + 0.24 * hit)
        P.chest = E(0.04 - 0.16 * up + 0.22 * hit)
        P.head = E(-0.10 * up - 0.12 * hit)
        P.off = v(0, 0.05 * up - 0.16 * hit, -0.03 + 0.02 * up - 0.24 * hit)
        P.foot["l"] = v(0.05 * (up + hit), -0.20 * hit - 0.08 * up, 0.12 * s(math.pi * min(1, max(0, (x - 0.75) / 0.25))))
        P.foot["r"] = v(-0.05 * (up + hit), 0.14 * hit, 0)
        swing = -0.4 * up + 0.5 * hit
        lamp = (0.5 * up - 0.7 * hit + 0.2 * s(x * 18) * (x > 1.0) * (1.45 - x), 0)
    elif name == "cast_big":                               # viento norte: enrolla el cuerpo y barre en redondo
        wind = f((0, 0), (0.65, 0.95), (0.8, 1), (0.9, 1), (1.03, 0), (1.45, 0))
        go = f((0, 0), (0.88, 0), (1.02, 1), (1.22, 1.05), (1.45, 0))
        P.hand["r"] = rest_r + v(-0.10, 0.20, 0.45) * wind + v(0.40, -0.38, 0.42) * go
        P.aim["r"] = E(-0.3 * wind + 1.0 * go, -0.6 * wind + 0.8 * go)
        P.hand["l"] = rest_l + v(-0.28, -0.36, 0.34) * wind + v(0.20, 0.10, 0.45) * go
        P.chest = E(0.04 + 0.10 * wind - 0.14 * go, -0.60 * wind + 0.62 * go)
        P.hips = E(0, -0.24 * wind + 0.24 * go)
        P.head = E(0.10 * wind - 0.20 * go, 0.35 * wind - 0.35 * go)
        P.off = v(0, 0, -0.03 - 0.16 * wind - 0.05 * go)
        swing = -0.5 * wind + 0.8 * go
        lamp = (0.5 * go, -0.7 * wind + 0.9 * go)
    elif name in ("attack_a", "attack_c"):                 # cayadazo
        up = f((0, 0), (0.55, 0.9), (0.8, 1), (0.9, 1), (1.0, 0), (1.45, 0))
        hit = f((0, 0), (0.9, 0), (1.0, 1), (1.18, 1), (1.45, 0))
        P.hand["r"] = rest_r + v(-0.08, 0.18, 0.75) * up + v(0.25, -0.34, 0.26) * hit
        P.aim["r"] = E(-0.75 * up + 1.15 * hit, -0.2 * up + 0.3 * hit)
        P.hand["l"] = rest_l + v(0.04, -0.30, 0.30) * up + v(0.06, 0.16, 0.10) * hit
        P.chest = E(0.04 - 0.18 * up + 0.28 * hit, -0.45 * up + 0.35 * hit)
        P.spine = E(0.03 + 0.14 * hit)
        P.off = v(0, 0.05 * up - 0.14 * hit, -0.03 - 0.12 * hit)
        P.foot["l"] = v(0, -0.22 * hit, 0.10 * up * (x < 1.0))
        swing = -0.3 * up + 0.5 * hit
        lamp = (-0.6 * up + 0.8 * hit, 0)
    elif name == "taunt":                                  # sacude la cornamenta y hace sonar los cencerros
        k = float(arc(t, (0, 0), (0.18, 1), (0.82, 1), (1, 0)))
        sh = s(TAU * 4 * t) * k
        P.chest = E(0.04 - 0.14 * k, 0.16 * sh, 0.10 * sh)
        P.head = E(-0.15 * k + 0.25 * sh, 0.30 * sh, 0.30 * s(TAU * 4 * t + 1) * k)
        P.hand["r"] = rest_r + v(-0.04, -0.10, 0.20) * k
        P.hand["l"] = rest_l + v(0.20, -0.14, 0.40) * k
        P.off = v(0.05 * sh, 0, -0.03 - 0.10 * k)
        swing = 0.9 * sh
        lamp = (0.3 * sh, 0.25 * sh)
    elif name == "hit":
        k = float(arc(t, (0, 0), (0.3, 1), (1, 0)))
        P.spine, P.chest = E(0.03 - 0.12 * k), E(0.04 - 0.16 * k, 0.18 * k)
        P.head = E(-0.35 * k, -0.3 * k, 0.2 * k)
        P.off = v(0, 0.10 * k, -0.03 - 0.05 * k)
        P.hand["l"] = rest_l + v(0.14, 0.08, 0.20) * k
        swing, lamp = 0.6 * k, (0.5 * k, 0.2 * k)
    elif name == "stagger":
        k = float(arc(t, (0, 0), (0.22, 1), (0.7, 0.8), (1, 0)))
        P.spine = E(0.03 + 0.18 * k, 0, 0.10 * k * s(t * 9))
        P.chest = E(0.04 + 0.20 * k, 0.18 * k * s(t * 7))
        P.head = E(0.30 * k, 0.4 * k * s(t * 12), 0.25 * k * s(t * 9))
        P.off = v(0.06 * k * s(t * 7), 0.11 * k, -0.03 - 0.20 * k)
        P.hand["l"] = rest_l + v(0.14, -0.10, 0.10) * k
        P.hand["r"] = rest_r + v(0.06, -0.18, 0.28) * k
        P.foot["l"] = v(0, 0.22 * k, 0)
        swing, lamp = 0.7 * k * s(t * 14), (0.6 * k * s(t * 11), 0.4 * k * s(t * 8))
    elif name == "block":
        k = min(1.0, t * 2.0)
        P.hand["r"] = rest_r + v(0.38, -0.30, 0.34) * k
        P.aim["r"] = E(0.08 * k) @ hu.Ry(0.55 * k)
        P.hand["l"] = rest_l + v(-0.36, -0.36, 0.40) * k
        P.chest, P.head = E(0.04 + 0.12 * k), E(0.12 * k)
        P.off = v(0, 0.03 * k, -0.03 - 0.14 * k)
    elif name == "dodge":
        k = float(arc(t, (0, 0), (0.45, 1), (1, 0)))
        P.off = v(0, 0.20 * k, -0.03 - 0.08 * k)
        P.chest = E(0.04 - 0.14 * k)
        P.foot["l"], P.foot["r"] = v(0, 0.16 * k, 0.10 * k), v(0, 0.24 * k, 0.05 * k)
        swing = -0.6 * k
    elif name == "death":                                  # se arrodilla apoyado en el cayado y se acuesta de lado
        k = f((0, 0), (0.6, 1), (1.7, 1))
        w = f((0, 0), (0.65, 0), (1.3, 1), (1.4, 0.94), (1.52, 1), (1.7, 1))
        P.off = v(0.10 * w, -0.04 * w, -0.03 - 0.48 * k - 0.22 * w)
        P.hips = E(0.30 * w, 0, 0.95 * w)
        P.spine = E(0.03 + 0.14 * k, 0, 0.25 * w)
        P.chest = E(0.04 + 0.25 * k, 0, 0.18 * w)
        P.head = E(0.30 * k, 0.2 * w, 0.25 * w)
        P.hand["r"] = rest_r + v(-0.05, -0.30, 0.20) * k
        P.aim["r"] = E(0.35 * k + 0.95 * w, 0, ) @ hu.Ry(-0.35 * w)
        P.hand["l"] = rest_l + v(-0.20, -0.30, 0.30) * w
        P.foot["l"], P.foot["r"] = v(0.02 * k, 0.26 * k, 0.02 * k), v(-0.02 * k, 0.34 * k, 0.02 * k)
        swing = 0.5 * s(x * 14) * (1 - w) * k
        lamp = (-1.2 * w, 0.3 * w)
    elif name == "spawn":                                  # se levanta de la nieve: primero el farol, después él
        k = f((0, 0), (1.05, 1), (1.7, 1))
        g = f((0, 0), (0.75, 0), (1.45, 1), (1.7, 1))
        P = pose("idle", 0.0, 0.0)
        P.root_off = v(0, 0, -2.55 * (1 - k))
        P.spine = E(0.03 + 0.35 * (1 - g))
        P.chest = E(0.04 + 0.35 * (1 - g))
        P.head = E(0.45 * (1 - g))
        P.off = P.off + v(0, 0, -0.30 * (1 - g))
        P.hand["r"] = P.hand["r"] + v(-0.02, -0.12, 0.30) * (1 - g)
        sh = s(x * 24) * (1 - g)
        for i, n in enumerate(BELLS):
            P.local[n] = E(0.4 * sh * (-1) ** i)
        return P
    for i, n in enumerate(BELLS):
        front = 1 if BELLS[n][1] < 0 else -1
        # al caer, los cencerros quedan pegados al cuerpo en vez de atravesar el suelo
        P.local[n] = E(swing * front * (1 - 0.15 * i), 0, swing * 0.4 * (-1) ** i)
    P.local["farol"] = E(lamp[0], 0, lamp[1])
    return P
