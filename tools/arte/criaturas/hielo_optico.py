"""Óptico del glaciar: encapuchado con abrigo largo de pieles, la cara es un racimo de lentes, bastón-telescopio con
prisma y lentes sueltas que orbitan. cast: apunta el telescopio y tira el haz; cast_big: abre las lentes en abanico."""
import math

import numpy as np

import bipedo as bp
import fam_util
import hielo_util as hu
import sdf
from hielo_util import E, arc, v

J = dict(root=(0, 0, 0), hips=(0, 0, 0.98), spine=(0, 0, 1.13), chest=(0, 0, 1.31), head=(0, -0.03, 1.60))
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperarm.{s}": (x * 0.21, 0.0, 1.50), f"lowerarm.{s}": (x * 0.39, 0.07, 1.26), f"hand.{s}": (x * 0.43, -0.09, 1.03),
              f"handslot.{s}": (x * 0.44, -0.13, 0.96),
              f"upperleg.{s}": (x * 0.11, 0, 0.93), f"lowerleg.{s}": (x * 0.125, -0.025, 0.52),
              f"foot.{s}": (x * 0.135, 0.02, 0.11), f"toes.{s}": (x * 0.135, -0.14, 0.035)})
# lentes en órbita: hueso -> (ángulo desde el frente hacia +X, radio, altura, tamaño)
LENS = dict(lente1=(1.75, 0.56, 1.72, 0.105), lente2=(3.25, 0.52, 1.92, 0.085), lente3=(-1.95, 0.60, 1.45, 0.092))
STAFF = v(-0.44, -0.13, 0)


def lens_at(a, r, z):
    return v(r * math.sin(a), -r * math.cos(a), z)


def build(cid="optico_glaciar"):
    c = hu.creature(cid, emis=5.0)
    extra = {n: ("root", (0, 0, 0), (0, 0, 0.2)) for n in LENS}
    c.bones = bp.bones(J, extra)
    c.mouth, c.centre = (-0.28, -0.98, 1.48), (0, 0, 1.15)
    c.mats = hu.mats(
        coat=dict(c="42587c", c2="2b3a58", c2s=8.0, kind="fur", rough=0.92, bump=2.0, hi=0.6),
        fur=dict(c="e2dccb", c2="aaa28e", c2s=20.0, kind="fur", rough=0.96, bump=2.8, cav=0.7),
        lining=dict(c="232c40", c2="171d2c", kind="cloth", rough=0.95, trim="b9c8d6"),
        leather=dict(c="4a3c34", c2="2c231f", kind="hide", rough=0.65, hi=0.8),
        brass=dict(c="b8975a", kind="metal", rough=0.32, metal=0.92, rust="3a4a4c", hi=1.0, frost=0.15),
        tube=dict(c="6c7686", c2="454e5e", kind="metal", rough=0.38, metal=0.85, rust="2a3442", hi=1.0, frost=0.3))
    rng = np.random.default_rng(23)

    def part(name, bone, tris, mat, voxel=0.0055, k=0.01, noise=((0.002, 40, 5),), **kw):
        return hu.part(c, name, bone, tris, mat, voxel=voxel, k=k, noise=noise, **kw)

    # ---- abrigo: busto macizo de piel, cuello de vellón
    t = c.body("abrigo", 0.0072, 1300, "coat", bone="chest", k=0.045, blend=0.04, noise=((0.004, 34, 1), (0.007, 14, 2)))
    t.ell((0, 0.015, 1.38), (0.19, 0.145, 0.19), bone="chest")
    t.cap((-0.17, 0.01, 1.48), (0.17, 0.01, 1.48), 0.085, bone="chest")
    t.cap((0, 0.01, 1.28), (0, 0.01, 1.08), 0.145, 0.135, bone="spine", squash=(1.1, 0.9, 1))
    t.ell((0, 0.01, 0.98), (0.17, 0.13, 0.11), bone="hips")
    col = c.body("cuello", 0.0062, 560, "fur", bone="chest", k=0.02, blend=0.03, noise=((0.008, 34, 3), (0.010, 17, 4)))
    for i in range(14):
        a = i * math.tau / 14
        front = max(0.0, math.cos(a))
        col.ell((0.165 * math.sin(a), 0.01 - 0.135 * math.cos(a), 1.545 - 0.075 * front ** 2), (0.070, 0.062, 0.058), bone="chest")
    belt = part("cinto", "hips", 260, "leather", noise=())
    belt.torus((0, 0.008, 1.02), 0.155, 0.024)
    belt.box((0, -0.165, 1.02), (0.038, 0.018, 0.034), round_=0.008, mat="brass")
    for x, z in ((0.10, 0.91), (-0.13, 0.90)):
        belt.cap((x, -0.155, 1.01), (x, -0.165, z), 0.006, mat="leather")
        belt.torus((x, -0.17, z - 0.035), 0.030, 0.008, (90, 0, 0), mat="brass")
        belt.ell((x, -0.17, z - 0.035), (0.026, 0.007, 0.026), mat="glow")

    # ---- faldón largo abierto adelante, con ruedo de vellón
    def skirt_w(p, u, k):
        d = float(sdf.smooth(0.98, 0.45, p[2]))
        side = float(sdf.smooth(-0.09, 0.09, p[0]))
        legs = d * 0.85
        low = float(sdf.smooth(0.60, 0.38, p[2])) * 0.6
        W = {"hips": 1 - legs, "upperleg.l": legs * side * (1 - low), "lowerleg.l": legs * side * low,
             "upperleg.r": legs * (1 - side) * (1 - low), "lowerleg.r": legs * (1 - side) * low}
        return {n: x for n, x in W.items() if x > 0.002}

    def skirt_pt(a, k, extra_r=0.0):
        r = 0.158 + 0.15 * k ** 1.1 + extra_r + 0.012 * math.sin(a * 9) * k
        return (math.sin(a) * r * 1.08, 0.012 - math.cos(a) * r * 0.9, 1.02 - 0.82 * k)
    gap = 0.30
    c.sheet(sdf.cloth("faldon", lambda u, k: skirt_pt(gap + (math.tau - 2 * gap) * u, k), 30, 11, skirt_w, "coat", ragged=0.10, seed=3))
    c.sheet(sdf.cloth("forro", lambda u, k: skirt_pt(gap - 0.08 + (math.tau - 2 * gap + 0.16) * u, k * 0.98, -0.016), 20, 8, skirt_w, "lining", ragged=0.05, seed=4))
    trim = []

    def tuft(bone_w, p, d, L, r):
        p, d = np.array(p, float), np.array(d, float) / np.linalg.norm(d)
        s = sdf.shard(f"vellon{len(trim)}", p - d * L * 0.4, p + d * L, r, "hips", "fur", seg=4, seed=len(trim))
        s.W = [dict(bone_w)] * len(s.V)
        s.smooth = True
        trim.append(s)
    for i in range(34):                                  # ruedo
        a = gap + (math.tau - 2 * gap) * i / 33
        p = skirt_pt(a, 0.93)
        tuft(skirt_w(p, 0, 0), p, (math.sin(a) * 0.5, -math.cos(a) * 0.5, -1), 0.070, 0.030)
    for u in (gap, math.tau - gap):                      # solapas
        for i in range(10):
            p = skirt_pt(u, i / 10.5)
            tuft(skirt_w(p, 0, 0), p, (rng.uniform(-0.2, 0.2), -0.4, -1), 0.060, 0.026)
    c.sheet(trim)

    # ---- mangas, puños de piel y guantes
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = (np.array(J[f"{n}.{s}"], float) for n in ("upperarm", "lowerarm", "hand"))
        fam_util.sleeve(c, f"manga_{s}", [a, e, h * 0.92 + e * 0.08], [0.082, 0.064, 0.072], [f"upperarm.{s}", f"lowerarm.{s}"], "coat", seg=12, n=6)
        cuff = part(f"puno_{s}", f"lowerarm.{s}", 260, "fur", voxel=0.0052, noise=((0.008, 40, 6),))
        d = (h - e) / np.linalg.norm(h - e)
        side = np.cross(d, (0, 1, 0))
        side /= np.linalg.norm(side)
        up = np.cross(d, side)
        for i in range(8):
            q = i * math.tau / 8
            cuff.ell(h - d * 0.035 + (side * math.cos(q) + up * math.sin(q)) * 0.052, (0.031, 0.031, 0.031))
        fa = part(f"antebrazo_{s}", f"lowerarm.{s}", 100, "lining")
        fa.cap(e, h, 0.038, 0.030)
        if s == "r":                                     # puño cerrado sobre el bastón
            g = part("guante_r", "hand.r", 270, "leather", voxel=0.0045, k=0.008)
            g.cap(h, (STAFF[0], -0.11, 0.99), 0.032, 0.040)
            g.ell((STAFF[0], -0.125, 0.975), (0.045, 0.045, 0.058))
            for z in (0.945, 0.975, 1.005):
                g.torus((STAFF[0], -0.13, z), 0.033, 0.013)
        else:
            fam_util.hand(c, "guante_l", "hand.l", h, down=(0.1, -0.35, -1), side=(0, -1, 0), mat="leather", tris=520, size=1.05)
        leg = part(f"pierna_{s}", f"lowerleg.{s}", 160, "lining")
        leg.cap(J[f"lowerleg.{s}"], J[f"foot.{s}"], 0.055, 0.048)
        th = part(f"muslo_{s}", f"upperleg.{s}", 120, "lining")
        th.cap(J[f"upperleg.{s}"], J[f"lowerleg.{s}"], 0.070, 0.055)
        bt = part(f"bota_{s}", f"foot.{s}", 340, "leather", voxel=0.0055, k=0.02)
        fx = x * 0.135
        bt.cap((fx, 0.02, 0.24), (fx, 0.015, 0.075), 0.060, 0.062)
        bt.cap((fx, 0.02, 0.055), (fx, -0.14, 0.048), 0.062, 0.050, squash=(1.1, 1, 0.8))
        bt.torus((fx, 0.02, 0.245), 0.058, 0.026, mat="fur")

    # ---- capucha honda y cara de lentes
    hd = part("capucha", "head", 720, "coat", voxel=0.0062, k=0.03)
    hd.ell((0, 0.005, 1.74), (0.150, 0.155, 0.165), (-8, 0, 0))
    hd.cap((0, 0.05, 1.86), (0, 0.17, 1.91), 0.065, 0.006)
    hd.cap((0, 0.02, 1.66), (0, 0.02, 1.54), 0.11, 0.14)
    hd.ell((0, -0.125, 1.705), (0.105, 0.135, 0.130), sub=True, k=0.012, mat="dark")
    rim = part("vivo", "head", 320, "fur", voxel=0.0055, noise=((0.008, 40, 8),))
    for i in range(18):
        a = i * math.tau / 18
        rim.ell((0.112 * math.sin(a), -0.108 - 0.018 * math.cos(a), 1.712 + 0.142 * math.cos(a)), (0.028, 0.030, 0.028))
    mask = part("montura", "head", 480, "brass", voxel=0.0045, k=0.004, noise=())
    eyes = part("lentes_cara", "head", 260, "glow", voxel=0.0040, k=0.001, noise=())
    mask.ell((0, -0.045, 1.70), (0.080, 0.050, 0.100), mat="dark")
    for x, z, r, y in ((0.0, 1.715, 0.047, -0.125), (-0.053, 1.768, 0.028, -0.096), (0.055, 1.752, 0.022, -0.102),
                       (0.045, 1.655, 0.030, -0.104), (-0.048, 1.650, 0.019, -0.098)):
        mask.cap((x * 0.6, -0.06, z), (x, y + 0.012, z), r * 0.75, r)
        mask.torus((x, y, z), r, 0.0085, (90, 0, 0))
        eyes.ell((x, y - 0.001, z), (r * 0.74, 0.008, r * 0.74))
    mask.cap((0, -0.175, 1.715), (0, -0.19, 1.715), 0.004, mat="brass")

    # ---- bastón-telescopio: tubos que se ensanchan, anillos de bronce, objetivo y prisma
    sx, sy = STAFF[0], STAFF[1]
    st = part("baston", "hand.r", 420, "tube", voxel=0.0055, k=0.004, noise=())
    for z0, z1, r in ((0.17, 0.62, 0.019), (0.62, 1.22, 0.027), (1.22, 1.52, 0.037), (1.52, 1.78, 0.050)):
        st.cap((sx, sy, z0), (sx, sy, z1), r)
    br = part("virolas", "hand.r", 440, "brass", voxel=0.005, k=0.004, noise=())
    for z, r in ((0.62, 0.024), (1.22, 0.034), (1.52, 0.046), (1.79, 0.060)):
        br.torus((sx, sy, z), r, 0.012)
    br.cap((sx, sy, 0.17), (sx, sy, 0.10), 0.020, 0.008)
    br.cap((sx, sy, 1.36), (sx, sy - 0.075, 1.40), 0.012)
    br.torus((sx, sy - 0.085, 1.40), 0.022, 0.008, (90, 0, 0))
    for x in (-1, 1):                                      # horquilla que sostiene el prisma
        br.limb([(sx + x * 0.055, sy, 1.79), (sx + x * 0.085, sy, 1.87), (sx + x * 0.04, sy, 1.95)], [0.012, 0.009, 0.006])
    pr = part("prisma", "hand.r", 120, "ice", voxel=0.0048, k=0.002, noise=(), sharp=30)
    hu.prism(pr, (sx, sy, 1.81), (sx, sy, 2.00), 0.045, tip=0.07, base_tip=0.05)
    core = part("foco", "hand.r", 60, "glow", voxel=0.004, noise=())
    core.ell((sx, sy - 0.035, 1.89), (0.022, 0.022, 0.032))

    # ---- lentes sueltas
    for n, (a, r, z, size) in LENS.items():
        p = lens_at(a, r, z)
        deg = math.degrees(a)
        m = part(f"{n}_aro", n, 210, "brass", voxel=0.0055, k=0.004, noise=())
        m.torus(p, size, 0.015, (90, 0, deg))
        radial = v(math.sin(a), -math.cos(a), 0)
        tang = v(math.cos(a), math.sin(a), 0)
        for q in (tang, -tang, v(0, 0, 1)):
            m.cap(p + q * size, p + q * (size + 0.045), 0.009, 0.002)
        g = part(f"{n}_vidrio", n, 100, "ice", voxel=0.0048, k=0.002, noise=())
        g.ell(p, (size * 0.95, 0.014, size * 0.95), (0, 0, deg))
        pup = part(f"{n}_luz", n, 50, "glow", voxel=0.004, noise=())
        pup.ell(p + radial * 0.008, (size * 0.30, 0.015, size * 0.30), (0, 0, deg))
    fr = []
    hu.spikes(fr, rng, "h_hombro", "chest", (0.17, 0.04, 1.55), (0.6, 0.4, 1), 4, 0.11, 0.022, 0.035)
    hu.spikes(fr, rng, "h_espalda", "chest", (-0.04, 0.15, 1.46), (0, 1, 0.5), 5, 0.12, 0.022, 0.06)
    c.sheet(fr)
    # ---- élite: aureola de prismas detrás de la capucha
    el = []
    for i, a in enumerate(np.linspace(-2.0, 2.0, 9)):
        d = v(math.sin(a), 0, math.cos(a))
        base = v(0, 0.17, 1.72) + d * 0.24
        el.append(sdf.shard(f"elite:rayo{i}", base, base + d * (0.30 if i % 2 == 0 else 0.19), 0.034, "head", "ice", seg=6, seed=i))
    el.append(sdf.tube("elite:aro", [(0.25 * math.sin(a), 0.17, 1.72 + 0.25 * math.cos(a)) for a in np.linspace(-2.2, 2.2, 24)],
                       0.010, "head", "brass", seg=5))
    c.sheet(el)

    c.clips = lambda rig: bp.clips(rig, pose, ground=c.ground)
    return c


def orbit(P, turn=0.0, fan=0.0, bob=0.0, drop=0.0):
    """turn: giro común (rad); fan 0..1: las tres al frente; drop 0..1: caen al piso."""
    for i, (n, (a, r, z, _)) in enumerate(LENS.items()):
        goal = (-0.75, 0.0, 0.75)[(1, 2, 0)[i]]
        d = (goal - a + math.pi) % math.tau - math.pi
        ang = a + turn * (1 - fan) + d * fan
        tang = v(math.cos(ang), math.sin(ang), 0)            # eje horizontal perpendicular al radio
        tilt = drop * math.atan2(z - 0.05, r) + bob * math.sin(i * 2.1) - fan * 0.04 * (1 - i)
        c, s = math.cos(tilt), math.sin(tilt)
        K = np.array(((0, -tang[2], tang[1]), (tang[2], 0, -tang[0]), (-tang[1], tang[0], 0)))
        R = np.eye(3) + s * K + (1 - c) * K @ K
        P.local[n] = R @ bp.E(0, ang - a)


def pose(name, t, x):
    """Meticuloso: se apoya en el telescopio como bastón, ladea la cabeza para enfocar y las lentes nunca paran."""
    P = bp.Pose()
    s, TAU = math.sin, bp.TAU
    f = lambda *k: float(arc(x, *k))
    rest_r, rest_l = v(-0.02, -0.04, 0.02), v(0.02, -0.03, 0.02)
    P.hand["r"], P.hand["l"] = rest_r, rest_l
    P.aim["r"] = E()
    P.spine, P.chest, P.head = E(0.05), E(0.04), E(0.02)
    turn, fan, bob, drop = 0.0, 0.0, 0.04 * s(TAU * t), 0.0
    level = 1.48                                            # pitch que deja el telescopio apuntando al frente
    if name == "idle":
        b = s(TAU * t)
        P.off = v(0.012 * b, 0, -0.025 + 0.007 * s(2 * TAU * t))
        P.chest = E(0.04 + 0.018 * b, 0.05 * s(TAU * t + 1))
        P.head = E(0.02 + 0.06 * s(2 * TAU * t), 0.30 * s(TAU * t), 0.16 * s(TAU * t - 1.2))
        P.hand["l"] = rest_l + v(0.02, -0.12 - 0.02 * b, 0.16 + 0.025 * s(TAU * t - 1))
        P.wrist["l"] = E(-0.7 + 0.12 * s(2 * TAU * t))
        turn = 0.25 * s(TAU * t)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp = 0.34 if fast else 0.21
        for side, ph in (("l", 0.0), ("r", 0.5)):
            dy, dz = bp.step(t + ph, 0.45 if fast else 0.62, amp, 0.16 if fast else 0.08)
            P.foot[side] = v(0, dy, dz)
        P.off = v(0.025 * s(TAU * t), 0, -0.07 + 0.035 * abs(s(TAU * t)))
        P.hips = E(0, 0.09 * s(TAU * t), 0.03 * s(TAU * t))
        P.spine = E(0.20 if fast else 0.07)
        P.chest = E(0.06, -0.14 * s(TAU * t))
        P.head = E(-0.16 if fast else -0.03, 0.10 * s(TAU * t))
        P.hand["l"] = rest_l + v(0.02, 0.18 * s(TAU * t) + (0.08 if fast else 0), 0.05)
        if fast:                                           # corre con el tubo cruzado, como un fusil
            P.hand["r"] = v(0.05, -0.12, 0.20 + 0.02 * s(2 * TAU * t))
            P.aim["r"] = E(0.95, 0.30)
        else:                                              # lo planta a cada paso
            P.hand["r"] = rest_r + v(0, -0.14 * math.cos(TAU * t), 0.06 * max(0, s(TAU * t)))
            P.aim["r"] = E(0.16 * math.cos(TAU * t))
        turn = 0.3 * s(TAU * t)
    elif name in ("cast", "attack_b"):                     # apunta el telescopio: enfoca y tira el haz
        k = f((0, 0), (0.6, 1), (0.8, 1), (1.18, 1), (1.45, 0))
        focus = f((0, 0), (0.5, 0.3), (0.9, 1), (1.0, 0), (1.45, 0))
        kick = f((0, 0), (0.94, 0), (1.02, 1), (1.2, 0.3), (1.45, 0))
        P.hand["r"] = rest_r * (1 - k) + k * v(0.24, -0.20 + 0.10 * kick, 0.42)
        P.aim["r"] = E(level * k - 0.10 * kick, 0.45 * k)
        P.hand["l"] = rest_l * (1 - k) + k * v(-0.50, -0.34 + 0.08 * kick, 0.40)     # sostiene el tubo
        P.chest = E(0.04 + 0.04 * focus - 0.12 * kick, -0.45 * k)
        P.head = E(0.10 * k - 0.15 * kick, 0.42 * k, -0.20 * k)
        P.spine = E(0.05 + 0.08 * focus - 0.08 * kick)
        P.off = v(0, -0.05 * focus + 0.09 * kick, -0.025 - 0.08 * k)
        P.foot["l"], P.foot["r"] = v(0.02, -0.17 * k, 0), v(-0.03, 0.15 * k, 0)
        turn = 2.2 * focus
    elif name == "cast_big":                               # alza el prisma y despliega las lentes delante
        k = f((0, 0), (0.7, 1), (0.9, 1), (1.45, 0))
        go = f((0, 0), (0.86, 0), (1.0, 1), (1.22, 1), (1.45, 0))
        P.hand["r"] = rest_r + v(-0.12, -0.10, 0.62) * k + v(0.04, -0.20, -0.22) * go
        P.aim["r"] = E(-0.25 * k + 0.85 * go, -0.15 * k)
        P.hand["l"] = rest_l + v(0.20, -0.18, 0.52) * k + v(0.04, -0.16, -0.12) * go
        P.wrist["l"] = E(-1.1 * k + 0.5 * go)
        P.chest = E(0.04 - 0.18 * k + 0.22 * go)
        P.head = E(-0.22 * k + 0.22 * go)
        P.off = v(0, -0.08 * go, -0.025 - 0.07 * go)
        P.foot["l"] = v(0.04 * k, -0.12 * go, 0)
        fan = f((0, 0), (0.8, 1), (1.22, 1), (1.45, 0))
    elif name in ("attack_a", "attack_c"):                 # golpe de bastón con las dos manos
        up = f((0, 0), (0.55, 0.9), (0.8, 1), (0.9, 1), (1.0, 0), (1.45, 0))
        hit = f((0, 0), (0.9, 0), (1.0, 1), (1.16, 1), (1.45, 0))
        P.hand["r"] = rest_r + v(-0.06, 0.12, 0.60) * up + v(0.14, -0.34, 0.22) * hit
        P.aim["r"] = E(-0.9 * up + 1.45 * hit, -0.2 * up + 0.2 * hit)
        P.hand["l"] = rest_l + v(-0.06, -0.20, 0.30) * up + v(0.02, 0.10, 0.10) * hit
        P.chest = E(0.04 - 0.16 * up + 0.26 * hit, -0.45 * up + 0.35 * hit)
        P.spine = E(0.05 + 0.16 * hit)
        P.off = v(0, 0.05 * up - 0.12 * hit, -0.025 - 0.09 * hit)
        P.foot["l"] = v(0, -0.22 * hit, 0.08 * up * (x < 1.0))
        turn = -1.2 * up + 1.2 * hit
    elif name == "summon":                                 # mira el cielo por el tubo y las lentes giran
        k = float(arc(t, (0, 0), (0.25, 1), (0.8, 1), (1, 0)))
        P.hand["r"] = rest_r + v(0.12, -0.15, 0.55) * k
        P.aim["r"] = E(0.65 * k)
        P.hand["l"] = rest_l + v(0.24, -0.05, 0.45) * k
        P.chest = E(0.04 - 0.22 * k)
        P.head = E(-0.45 * k)
        turn = math.tau * 2 * float(arc(t, (0, 0), (1, 1)))
        bob = 0.18 * k
    elif name == "taunt":                                  # se quita el frío de las lentes y ladea la cabeza
        k = float(arc(t, (0, 0), (0.2, 1), (0.8, 1), (1, 0)))
        rub = s(TAU * 5 * t) * k
        P.hand["l"] = rest_l + v(-0.32, -0.20, 0.68) * k + v(0.035 * rub, 0, 0.02 * math.cos(TAU * 5 * t) * k)
        P.wrist["l"] = E(-1.5 * k)
        P.head = E(0.02 + 0.10 * k, 0.1 * k, 0.55 * k * float(arc(t, (0, 0), (0.5, 1), (0.6, -1), (1, -1))))
        P.chest = E(0.04 + 0.06 * k, -0.15 * k)
        turn = math.pi * k * s(TAU * t)
        bob = 0.14 * k * s(TAU * 3 * t)
    elif name == "hit":
        k = float(arc(t, (0, 0), (0.3, 1), (1, 0)))
        P.spine, P.chest = E(0.05 - 0.16 * k), E(0.04 - 0.20 * k, 0.22 * k)
        P.head = E(0.02 - 0.4 * k, -0.3 * k, 0.2 * k)
        P.off = v(0, 0.09 * k, -0.025 - 0.04 * k)
        P.hand["l"] = rest_l + v(0.14, 0.06, 0.24) * k
        turn, bob = -0.6 * k, 0.15 * k
    elif name == "stagger":
        k = float(arc(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        P.spine = E(0.05 + 0.20 * k, 0, 0.12 * k * s(t * 9))
        P.chest = E(0.04 + 0.18 * k, 0.2 * k * s(t * 7))
        P.head = E(0.35 * k, 0.4 * k * s(t * 13), 0.3 * k * s(t * 9))
        P.off = v(0.05 * k * s(t * 8), 0.09 * k, -0.025 - 0.15 * k)
        P.hand["l"] = rest_l + v(0.20, -0.02, 0.22) * k
        P.foot["l"] = v(0, 0.18 * k, 0)
        turn, bob = 1.5 * k * s(t * 5), 0.2 * k * s(t * 10)
    elif name == "block":
        k = min(1.0, t * 2.2)
        P.hand["r"] = rest_r * (1 - k) + k * v(0.22, -0.24, 0.32)
        P.aim["r"] = E(0, 0) @ hu.Ry(1.15 * k)              # el tubo atravesado delante
        P.hand["l"] = rest_l + v(-0.34, -0.30, 0.32) * k
        P.chest, P.head = E(0.04 + 0.12 * k), E(0.14 * k)
        P.off = v(0, 0.04 * k, -0.025 - 0.11 * k)
        fan = 0.9 * k
    elif name == "dodge":                                  # se desplaza como un reflejo: salto atrás girando las lentes
        k = float(arc(t, (0, 0), (0.45, 1), (1, 0)))
        P.off = v(0, 0.20 * k, -0.025 - 0.06 * k)
        P.chest = E(0.04 + 0.14 * k, 0.5 * k)
        P.foot["l"], P.foot["r"] = v(0, 0.16 * k, 0.13 * k), v(0, 0.26 * k, 0.07 * k)
        turn = 2.5 * k
    elif name == "death":                                  # cae de rodillas, de bruces, y las lentes se estrellan
        k = f((0, 0), (0.55, 1), (1.7, 1))
        w = f((0, 0), (0.55, 0), (1.2, 1), (1.3, 0.93), (1.45, 1), (1.7, 1))
        P.off = v(0, -0.10 * w, -0.025 - 0.46 * k - 0.24 * w)
        P.hips = E(0.75 * w, 0, 0.10 * w)
        P.spine = E(0.05 + 0.42 * w, 0.12 * w)
        P.chest = E(0.04 + 0.34 * w)
        P.head = E(0.2 * k + 0.2 * w, 0.6 * w)
        P.hand["r"] = rest_r + v(-0.18, -0.20, 0.30) * w
        P.aim["r"] = E(0.45 * w, -0.3 * w) @ hu.Ry(-0.9 * w)
        P.hand["l"] = rest_l + v(0.16, -0.30, 0.26) * w
        P.foot["l"], P.foot["r"] = v(0.04 * k, 0.24 * k, 0.02 * k), v(-0.04 * k, 0.34 * k, 0.02 * k)
        drop = f((0, 0), (0.4, 0), (1.05, 1), (1.7, 1))
        turn = 1.2 * drop
    elif name == "spawn":                                  # emerge encogido y enfoca
        k = f((0, 0), (1.05, 1), (1.7, 1))
        g = f((0, 0), (0.8, 0), (1.4, 1), (1.7, 1))
        P = pose("idle", 0.0, 0.0)
        P.root_off = v(0, 0, -2.15 * (1 - k))
        P.spine = E(0.05 + 0.40 * (1 - g))
        P.chest = E(0.04 + 0.35 * (1 - g))
        P.head = E(0.5 * (1 - g), 0, 0)
        P.off = P.off + v(0, 0, -0.30 * (1 - g))
        P.hand["l"] = P.hand["l"] + v(-0.25, -0.10, 0.25) * (1 - g)
        orbit(P, turn=-math.tau * (1 - g), bob=0.0)
        return P
    orbit(P, turn, fan, bob, drop)
    return P
