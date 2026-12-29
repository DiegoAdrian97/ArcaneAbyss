"""La Viuda: de la cintura para arriba una mujer de luto con velo y peineta; debajo, ocho patas finas y un vientre enorme.
Las patas de adelante son las "piernas" del esqueleto (IK de bipedo); las otras seis se resuelven aquí con el mismo IK."""
import math

import numpy as np

import bipedo as bp
import core
import sdf
from bipedo import E, arc, v
from fam_util import hand, hang, ring, sleeve

J = dict(root=(0, 0, 0), hips=(0, 0.02, 0.72), spine=(0, -0.05, 0.93), chest=(0, -0.07, 1.14), head=(0, -0.09, 1.45))
J.update({"upperarm.l": (0.155, -0.07, 1.34), "lowerarm.l": (0.29, -0.05, 1.09), "hand.l": (0.31, -0.21, 0.92),
          "handslot.l": (0.31, -0.24, 0.86),
          "upperarm.r": (-0.155, -0.07, 1.34), "lowerarm.r": (-0.29, -0.05, 1.09), "hand.r": (-0.31, -0.21, 0.92),
          "handslot.r": (-0.31, -0.24, 0.86)})
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperleg.{s}": (x * 0.14, -0.06, 0.70), f"lowerleg.{s}": (x * 0.70, -0.16, 1.02),
              f"foot.{s}": (x * 0.74, -0.66, 0.045), f"toes.{s}": (x * 0.77, -0.71, 0.02)})
# las otras tres parejas: (cadera, rodilla, punta) del lado izquierdo
PATAS = [((0.17, 0.05, 0.70), (0.70, 0.16, 1.19), (1.03, -0.12, 0.012)),
         ((0.17, 0.12, 0.70), (0.66, 0.34, 1.17), (0.98, 0.45, 0.012)),
         ((0.13, 0.20, 0.70), (0.46, 0.66, 1.08), (0.66, 0.98, 0.012))]
LEGS = []   # (sufijo, lado, cadera, rodilla, punta)
for i, (a, b, c_) in enumerate(PATAS):
    for s, x in (("l", 1), ("r", -1)):
        LEGS.append((f"{i + 2}{s}", x, *(np.array((x * p[0], p[1], p[2]), float) for p in (a, b, c_))))
EXTRA = {"vientre": ("hips", (0, 0.20, 0.78), (0, 0.55, 1.0)), "velo": ("head", (0, 0.02, 1.58), (0, 0.16, 1.20))}
for n, x, a, b, c_ in LEGS:
    EXTRA[f"pata{n}"] = ("hips", tuple(a), tuple(b))
    EXTRA[f"tarso{n}"] = (f"pata{n}", tuple(b), tuple(c_))


def build(cid="viuda_tejedora"):
    c = core.Creature(cid, tex=1024, emis=4.0)
    c.propio, c.outward, c.ligero = True, True, True
    c.veil = 0.78
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -0.30, 1.48), (0, 0.05, 0.95)
    c.core, c.core_bone, c.light = (0, 0.55, 0.72), "vientre", "ff2a50"
    c.mats = dict(
        chitin=dict(c="3a2830", c2="1a1016", c2s=8.0, rough=0.28, hi=1.0, cav=0.5),
        joint=dict(c="6a1c26", c2="3a0e16", kind="hide", rough=0.4),
        fur=dict(c="2a1c22", c2="160e12", kind="fur", rough=0.85),
        mark=dict(c="e0203c", glow=("e0203c", 0.7)),
        dress=dict(c="241826", c2="120c16", kind="cloth", rough=0.9, trim="6a5a70", cav=0.6),
        veil=dict(c="4a3a50", c2="2a2030", kind="cloth", rough=0.85, trim="8a7a90", hi=0.8),
        lace=dict(c="b0a0b4", c2="6a5a72", kind="cloth", rough=0.8),
        skin=dict(c="d0c2c4", c2="9a868e", kind="hide", rough=0.5, hi=0.5, cav=0.8, bump=0.4),
        lips=dict(c="7a1222", rough=0.3),
        silver=dict(c="c0bcc8", c2="6a6474", kind="metal", rough=0.32, metal=0.95, rust="2a2630"),
        silk=dict(c="ddd8e0", c2="a8a2b4", rough=0.45, hi=0.8),
        eye=dict(c="ff3050", glow=("ff2848", 1.0)))
    H = {k: np.array(x, float) for k, x in J.items()}

    def part(name, bone, tris, mat, voxel=0.006, k=0.01, noise=((0.0015, 45, 1),), **kw):
        return c.body(name, voxel, int(tris * 0.84), mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)

    # ---- cefalotórax y vientre con su reloj de arena
    ce = part("cefalotorax", "hips", 700, "chitin", 0.0085, 0.03)
    ce.ell((0, 0.04, 0.70), (0.19, 0.22, 0.12))
    ce.cap((0, 0.0, 0.74), (0, -0.045, 0.92), 0.12, 0.085)
    ab = part("vientre", "vientre", 1200, "chitin", 0.01, 0.05, ((0.004, 14, 3),))
    ab.ell((0, 0.56, 0.90), (0.29, 0.36, 0.27), (24, 0, 0))
    ab.cap((0, 0.22, 0.74), (0, 0.38, 0.82), 0.07, 0.12)
    ab.cap((0, 0.82, 0.98), (0, 0.97, 0.99), 0.07, 0.012)
    mark = part("marca", "vientre", 220, "mark", 0.006, 0.01, ())
    mark.cap((0, 0.50, 1.165), (0, 0.58, 1.175), 0.055, 0.008)
    mark.cap((0, 0.73, 1.165), (0, 0.63, 1.175), 0.060, 0.008)
    hairs = []
    rng = np.random.default_rng(8)
    centre = np.array((0, 0.56, 0.90))
    for i in range(34):
        d = rng.normal(0, 1, 3)
        d[2] = abs(d[2])
        d /= np.linalg.norm(d)
        p = centre + d * (0.28, 0.34, 0.26)
        hairs.append(sdf.shard(f"cerda{i}", p, p + d * 0.05 + (0, 0.045, 0), 0.008, "vientre", "fur", seg=3, seed=i))
    c.sheet(hairs)
    # quelíceros bajo la cintura
    for x in (-1, 1):
        q = part(f"queliceros{x}", "hips", 180, "chitin", 0.0048, 0.008)
        q.cap((x * 0.055, -0.14, 0.70), (x * 0.075, -0.24, 0.60), 0.036, 0.024)
        q.cap((x * 0.075, -0.24, 0.60), (x * 0.03, -0.27, 0.49), 0.018, 0.002, mat="joint")
        for i, (dx, z) in enumerate(((0.045, 0.76), (0.10, 0.74))):
            e = part(f"ocelo{x}_{i}", "hips", 30, "eye", 0.0035, 0.001, ())
            e.ell((x * dx, -0.165 + i * 0.018, z), (0.016, 0.012, 0.016))
    # ---- ocho patas: fémur, rodilla con espolón y tarso que se afina hasta la aguja
    def leg(tag, bone_a, bone_b, a, b, tip, r):
        f = part(f"femur{tag}", bone_a, 280, "chitin", 0.0065, 0.008)
        d = (b - a) / np.linalg.norm(b - a)
        f.limb([a, a + (b - a) * 0.5 + (0, 0, 0.025), b - d * 0.015], [r, r * 0.95, r * 0.6])
        f.ell(b - d * 0.012, (r * 0.95,) * 3, mat="joint")
        t = part(f"tarso{tag}", bone_b, 300, "chitin", 0.0058, 0.008)
        mid = b + (tip - b) * 0.55 + np.array((np.sign(a[0]) * 0.035, 0, 0.02))
        t.limb([b, mid, tip], [r * 0.72, r * 0.45, 0.006])
        t.ell(mid, (r * 0.6,) * 3, mat="joint")
        sp = []
        for i, u in enumerate((0.04, 0.55)):
            p = b + (tip - b) * u
            out = np.array((np.sign(a[0]) * 0.5, -0.1, 0.8))
            sp.append(sdf.shard(f"espolon{tag}_{i}", p, p + out * (0.11 - 0.04 * i), 0.018 - 0.005 * i, bone_b, "chitin", seed=i))
        c.sheet(sp)
    for s, x in (("l", 1), ("r", -1)):
        leg(f"1{s}", f"upperleg.{s}", f"lowerleg.{s}", H[f"upperleg.{s}"], H[f"lowerleg.{s}"], H[f"foot.{s}"] + (0, 0, -0.033), 0.047)
        ft = part(f"uña{s}", f"foot.{s}", 90, "joint", 0.004, 0.004)
        ft.cap(H[f"foot.{s}"] + (0, 0, -0.005), H[f"toes.{s}"] + (0, 0, -0.008), 0.014, 0.003)
    for n, x, a, b, tip in LEGS:
        leg(n, f"pata{n}", f"tarso{n}", a, b, tip, 0.043 if n[0] != "4" else 0.038)

    # ---- la mujer: corpiño, hombros, cuello y rostro pálido
    body = part("corpiño", "chest", 700, "dress", 0.007, 0.03)
    body.cap((0, -0.055, 1.00), (0, -0.075, 1.16), 0.062, 0.092, bone="spine", squash=(1.15, 0.85, 1.0))
    body.ell((0, -0.07, 1.23), (0.125, 0.092, 0.11))
    body.cap((-0.13, -0.07, 1.32), (0.13, -0.07, 1.32), 0.040)
    for x in (-1, 1):
        body.ell((x * 0.052, -0.135, 1.24), (0.048, 0.044, 0.048))
    nk = part("cuello", "head", 130, "skin", 0.005, 0.008)
    nk.cap((0, -0.08, 1.35), (0, -0.095, 1.47), 0.030, 0.027)
    hd = part("cara", "head", 900, "skin", 0.0042, 0.016, ())
    hd.ell((0, -0.105, 1.545), (0.078, 0.086, 0.098))
    hd.cap((0, -0.14, 1.50), (0, -0.155, 1.47), 0.040, 0.020)
    hd.cap((0, -0.192, 1.565), (0, -0.208, 1.525), 0.007, 0.012, k=0.008)
    for x in (-1, 1):
        hd.ell((x * 0.030, -0.192, 1.558), (0.019, 0.016, 0.010), sub=True, k=0.008)
    hd.ell((0, -0.188, 1.497), (0.022, 0.009, 0.007), mat="lips", k=0.004)
    for x in (-1, 1):
        ey = part(f"ojo{x}", "head", 40, "eye", 0.0032, 0.001, ())
        ey.ell((x * 0.030, -0.180, 1.557), (0.010, 0.006, 0.0045))
    ha = part("cabello", "head", 500, "fur", 0.0065, 0.02, ((0.003, 40, 2),))
    ha.ell((0, -0.07, 1.59), (0.093, 0.095, 0.085))
    ha.ell((0, 0.02, 1.54), (0.062, 0.060, 0.060))
    ha.ell((0, -0.17, 1.53), (0.072, 0.075, 0.095), sub=True, k=0.008)
    comb = []
    for i, ang in enumerate((-56, -28, 0, 28, 56)):
        a = math.radians(ang)
        p = np.array((0.07 * math.sin(a), -0.05, 1.63 + 0.03 * math.cos(a)))
        comb.append(sdf.shard(f"peineta{i}", p, p + (0.20 * math.sin(a), 0.03, 0.17 * math.cos(a) + 0.03), 0.018, "head", "silver", seed=i))
    comb.append(sdf.tube("diadema", [(0.085 * math.sin(a), -0.075 - 0.075 * math.cos(a), 1.615) for a in np.linspace(-1.9, 1.9, 18)],
                         0.008, "head", "silver", seg=5))
    c.sheet(comb)
    # velo: nace de la peineta, cae a los costados y por la espalda hasta la cintura (la cara queda libre)
    def veil_w(p, u, k):
        down = float(np.clip((1.52 - p[2]) / 0.35, 0, 1))
        return {"head": 1 - down, "velo": down} if 0 < down < 1 else {"velo" if down >= 1 else "head": 1.0}

    def veil_fn(u, k):
        a = 0.95 + (2 * math.pi - 1.9) * u
        r = 0.095 + 0.20 * k + 0.014 * math.sin(a * 11) * k
        return (math.sin(a) * r, -0.06 - math.cos(a) * r * 0.85 + 0.05 * k, 1.665 - 0.72 * k ** 1.15 - 0.012 * math.cos(a))
    c.sheet(sdf.cloth("velo", veil_fn, 40, 16, veil_w, "veil", ragged=0.18, seed=3, veil=True, holes=0.06))
    c.sheet(sdf.tube("velo_borde", [veil_fn(u, 0.02) for u in np.linspace(0, 1, 30)], 0.007, "head", "lace", seg=4))
    # gola de encaje, broche y cintura de tela en jirones sobre la unión
    c.sheet(sdf.tube("gargantilla", ring((0, -0.085, 1.40), 0.036, 0.036, 20), 0.008, "head", "lace", seg=5, closed=True))
    br = []
    for i in range(14):
        a = -1.9 + 3.8 * i / 13
        p = np.array((0.11 * math.sin(a), -0.075 - 0.085 * math.cos(a), 1.33 - 0.02 * math.cos(a)))
        br.append(sdf.shard(f"encaje{i}", p, p + (0.06 * math.sin(a), -0.035 * math.cos(a), -0.055), 0.016, "chest", "lace", seed=i))
    br.append(sdf.shard("broche", (0, -0.185, 1.33), (0, -0.19, 1.25), 0.025, "chest", "silver", seg=5))
    c.sheet(br)
    for i, a0 in enumerate(np.linspace(0, math.tau, 8)[:-1]):
        def fn(u, k, a0=a0, i=i):
            a = a0 + u * 0.85
            r = 0.085 + 0.17 * k
            return (math.sin(a) * r, -0.035 - math.cos(a) * r, 0.99 - (0.30 + 0.08 * (i % 3)) * k + 0.11 * k * k)
        c.sheet(sdf.cloth(f"falda{i}", fn, 6, 8, lambda p, u, k: {"spine": 1 - k, "hips": k} if 0 < k < 1 else
                          {"hips" if k >= 1 else "spine": 1.0}, "dress", ragged=0.55, seed=i + 2))
    # ---- brazos finos de guante largo; en la izquierda un huso, en la derecha el hilo
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        u = part(f"brazo_{s}", f"upperarm.{s}", 200, "skin", 0.005)
        u.cap(a, e, 0.030, 0.021)
        f = part(f"antebrazo_{s}", f"lowerarm.{s}", 200, "dress", 0.0048)
        f.cap(e, h, 0.022, 0.015)
        f.ell(e, (0.023, 0.023, 0.023))
        sleeve(c, f"manga_{s}", [a + (-x * 0.02, 0, 0.015), a + (e - a) * 0.6], [0.050, 0.064], [f"upperarm.{s}"], "veil",
               ragged=0.16, seed=4 + x, veil=True)
        sleeve(c, f"puño_{s}", [e + (h - e) * 0.45, e + (h - e) * 0.95], [0.030, 0.058], [f"lowerarm.{s}"], "lace", ragged=0.06,
               seed=8 + x)
        hand(c, f"mano_{s}", f"hand.{s}", h, down=(0, -0.55, -1), side=(0, -1, 0), tris=380, size=0.95, claw=0.045)
    h = H["hand.l"]
    sp = part("huso", "hand.l", 220, "silver", 0.004, 0.004)
    sp.cap(h + (0.02, -0.06, -0.20), h + (0.02, -0.06, 0.04), 0.007, 0.007)
    sp.ell(h + (0.02, -0.06, -0.13), (0.030, 0.030, 0.050), mat="silk")
    sp.cap(h + (0.02, -0.06, -0.20), h + (0.02, -0.06, -0.25), 0.010, 0.001)
    for i, (bone, p, ln) in enumerate((("hand.r", H["hand.r"] + (0, -0.06, -0.08), 0.42), ("vientre", (0.02, 0.96, 0.98), 0.55),
                                       ("lowerarm.l", H["lowerarm.l"], 0.30), ("pata2l", (0.68, -0.05, 1.17), 0.40),
                                       ("pata3r", (-0.66, 0.34, 1.12), 0.50))):
        hang(c, f"hilo{i}", p, ln, bone, "silk", r=0.0045, drop=0.03, seed=i)
    c.clips = lambda rig: bp.clips(rig, pose, ground=c.ground)
    return c


def _leg(P, n, a, b, tip, off, hips_turn, target):
    """Las seis patas de atrás: el mismo IK de dos huesos, en el marco de la cadera."""
    hip_rest = np.array(J["hips"], float)
    hips = hip_rest + off
    at = hips + hips_turn @ (a - hip_rest)
    D1, D2, _ = bp._ik(at, b, tip, a, target, hips_turn, (0, 0, 1))
    P.local[f"pata{n}"] = hips_turn.T @ D1
    P.local[f"tarso{n}"] = D1.T @ D2


def pose(name, t, x):
    """Quieta como una viuda y de golpe rápida: camina en tandas de cuatro patas, repiquetea y apuñala con las de adelante."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    P.hand["l"], P.hand["r"] = v(-0.03, -0.04, 0.05), v(0.03, -0.04, 0.05)
    move = {n: np.zeros(3) for n, *_ in LEGS}
    front = dict(l=np.zeros(3), r=np.zeros(3))
    abdo, veil = 0.0, 0.0
    curl = 0.0

    def arms(out, fwd, up):
        P.hand["l"] = v(-0.03 + out, -0.04 - fwd, 0.05 + up)
        P.hand["r"] = v(0.03 - out, -0.04 - fwd, 0.05 + up)

    if name == "idle":
        b = s(TAU * t)
        P.off = v(0, 0.01 * s(TAU * t), 0.018 * s(TAU * t))
        P.chest = E(0.02 * b, 0.06 * s(TAU * t + 1), 0)
        P.head = E(0.10 + 0.05 * s(TAU * t + 2), 0.20 * s(TAU * t) ** 3, 0.12 * s(TAU * t + 0.5))
        arms(0.015 * b, 0.02 * s(TAU * 2 * t), 0.02 * b)
        tap = max(0.0, s(TAU * 3 * t)) ** 4
        move["2l"] = v(0, -0.02, 0.13) * tap * (t < 0.34)
        move["3r"] = v(0, 0, 0.11) * tap * (t > 0.66)
        abdo, veil = 0.06 * s(TAU * t - 1), 0.04 * s(TAU * t - 0.7)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp, duty, lift = (0.22, 0.52, 0.17) if fast else (0.13, 0.62, 0.11)
        cyc = t * (1 if fast else 1)
        for n in [f"{i}{sd}" for i in (1, 2, 3, 4) for sd in "lr"]:
            group = (int(n[0]) + (n[1] == "r")) % 2
            dy, dz = bp.step(cyc + 0.5 * group + 0.04 * int(n[0]), duty, amp, lift)
            if n[0] == "1":
                front[n[1]] = v(0, dy, dz)
            else:
                move[n] = v(0, dy, dz)
        P.off = v(0.02 * s(TAU * t), 0, -0.05 if fast else 0.012 * s(2 * TAU * t))
        P.hips = E(0, 0, 0.05 * s(TAU * t))
        P.spine = E(0.20 if fast else 0.02, 0, -0.05 * s(TAU * t))
        P.head = E(-0.10 if fast else 0.08, -0.06 * s(TAU * t), 0.05)
        arms(0.06 if fast else 0.0, -0.10 if fast else 0.02 * s(TAU * t), 0.0)
        abdo, veil = 0.10 * s(2 * TAU * t), (-0.30 if fast else -0.10) + 0.05 * s(2 * TAU * t)
    elif name in ("attack_a", "attack_c"):  # se alza sobre las de atrás y clava las de adelante / tajo con una sola
        g = arc(x, (0, 0), (0.70, 1), (0.88, 1.05), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.0, 1), (1.20, 1), (1.45, 0))
        both = name == "attack_a"
        front["l"] = g * v(-0.20, 0.10, 0.90) + go * v(-0.34, -0.20, 0.0)
        if both:
            front["r"] = g * v(0.20, 0.10, 0.90) + go * v(0.34, -0.20, 0.0)
        else:
            front["l"] = g * v(0.18, 0.10, 0.75) + go * v(-0.66, -0.16, 0.12)
        P.hips = E(-0.28 * g + 0.10 * go, 0, 0 if both else 0.30 * g - 0.35 * go)
        P.off = v(0, 0.10 * g - 0.20 * go, 0.08 * g - 0.10 * go)
        P.spine = E(-0.10 * g + 0.28 * go)
        P.head = E(0.10 - 0.20 * g + 0.20 * go)
        arms(0.20 * g - 0.04 * go, 0.20 * go - 0.06 * g, 0.20 * g + 0.04 * go)
        abdo, veil = -0.20 * g + 0.14 * go, 0.15 * g - 0.30 * go
    elif name == "attack_b":  # embestida baja con los quelíceros
        g = arc(x, (0, 0), (0.75, 1), (0.9, 1), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.01, 1), (1.20, 1), (1.45, 0))
        P.off = v(0, 0.14 * g - 0.30 * go, -0.16 * g - 0.20 * go)
        P.hips = E(0.20 * go - 0.08 * g)
        P.spine = E(0.30 * go - 0.14 * g)
        P.head = E(-0.20 * go + 0.10)
        arms(0.24 * g - 0.10 * go, 0.30 * go - 0.14 * g, 0.16 * g + 0.10 * go)
        front["l"], front["r"] = go * v(-0.06, -0.14, 0), go * v(0.06, -0.14, 0)
        abdo, veil = 0.30 * go, -0.35 * go
    elif name in ("cast", "cast_big", "summon"):  # hila: las manos se abren, el vientre sube y palpita
        k = arc(x, (0, 0), (0.75, 1), (0.9, 1), (1.5, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.03, 1), (1.25, 0.9), (1.5, 0))
        big = 1.0 if name != "cast" else 0.6
        if name == "cast":
            P.hand["l"] = v(-0.03, -0.04, 0.05) + k * v(-0.10, -0.08, 0.45) + go * v(0, -0.22, -0.04)
            P.hand["r"] = v(0.03, -0.04, 0.05) + k * v(0.06, -0.14, 0.38) + go * v(-0.04, -0.20, 0.02)
        elif name == "summon":
            arms(0.26 * k + 0.06 * go, 0.06 * k + 0.10 * go, 0.62 * k - 0.20 * go)
        else:
            arms(-0.12 * k + 0.45 * go, 0.20 * k - 0.04 * go, 0.20 * k + 0.20 * go)
        P.spine = E(-0.16 * k * big + 0.20 * go)
        P.chest = E(-0.10 * k + 0.08 * go)
        P.head = E(0.10 - 0.45 * k + 0.35 * go, 0, 0.05 * s(x * 40) * k)
        P.off = v(0, 0, 0.09 * k * big - 0.14 * go)
        abdo = 0.45 * k * big + 0.05 * s(x * 30) * k - 0.15 * go
        veil = 0.10 * k - 0.20 * go
        front["l"], front["r"] = k * big * v(0.0, -0.04, 0.34), k * big * v(0.0, -0.04, 0.34)
    elif name == "taunt":  # se levanta el velo de un tirón, ladea la cabeza y repiquetea las ocho
        up = arc(t, (0, 0), (0.18, 1), (0.82, 1), (1, 0))
        P.head = E(0.10 - 0.25 * up, 0, 0.55 * up * s(TAU * 1.5 * t))
        arms(0.10 * up, 0.08 * up, 0.55 * up)
        for i, n in enumerate([f"{j}{sd}" for j in (2, 3, 4) for sd in "lr"]):
            move[n] = v(0, 0, 0.14) * max(0.0, s(TAU * 3 * t + i * 2.1)) * up
        front["l"] = v(0, 0, 0.30) * max(0.0, s(TAU * 3 * t)) * up
        front["r"] = v(0, 0, 0.30) * max(0.0, -s(TAU * 3 * t)) * up
        P.off = v(0, 0, 0.10 * up)
        abdo, veil = 0.30 * up + 0.08 * s(TAU * 5 * t) * up, 0.35 * up
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        P.spine, P.chest = E(-0.20 * k), E(-0.14 * k, 0.25 * k, -0.08 * k)
        P.head = E(0.10 - 0.42 * k, 0.3 * k, 0.25 * k)
        P.off = v(0, 0.10 * k, -0.07 * k)
        arms(0.16 * k, -0.04 * k, 0.16 * k)
        abdo, veil = -0.12 * k, 0.25 * k
    elif name == "stagger":
        k = arc(t, (0, 0), (0.2, 1), (0.7, 0.85), (1, 0))
        P.off = v(0.09 * k * s(t * 8), 0.08 * k, -0.24 * k)
        P.hips = E(0, 0.12 * k * s(t * 6), 0.10 * k * s(t * 9))
        P.spine = E(0.26 * k, 0, 0.18 * k * s(t * 8))
        P.head = E(0.10 + 0.34 * k, 0.4 * k * s(t * 11), 0.3 * k * s(t * 13))
        arms(0.12 * k, 0.0, -0.06 * k)
        move["2r"] = v(0, 0.14, 0.06) * k
        front["l"] = v(0.05, 0.12, 0.08) * k
        abdo, veil = -0.14 * k, 0.12 * k * s(t * 9)
    elif name == "block":  # cierra las patas de adelante como una jaula
        k = min(1.0, t * 2.2)
        front["l"], front["r"] = k * v(-0.54, 0.05, 0.56), k * v(0.54, 0.05, 0.56)
        arms(-0.16 * k, 0.04 * k, 0.34 * k)
        P.head = E(0.10 + 0.20 * k)
        P.off = v(0, 0.05 * k, -0.05 * k)
        abdo = 0.2 * k
    elif name == "dodge":
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        P.off = v(0, 0.20 * k, 0.14 * k)
        for n in move:
            move[n] = v(0, 0.16 * k, 0.10 * k)
        front["l"], front["r"] = v(0, 0.12, 0.16) * k, v(0, 0.12, 0.16) * k
        abdo, veil = 0.18 * k, -0.35 * k
    elif name == "death":  # las patas se le cierran debajo, el vientre toca el piso y la cabeza cae
        k = arc(x, (0, 0), (0.55, 1), (1.7, 1))
        f = arc(x, (0, 0), (0.45, 0), (1.15, 1), (1.27, 0.93), (1.4, 1), (1.7, 1))
        P.off = v(0, 0, -0.30 * k - 0.16 * f)
        P.hips = E(0.08 * f, 0.22 * f, 0)
        P.spine = E(0.20 * k + 0.45 * f, 0, 0.25 * f)
        P.chest = E(0.30 * f)
        P.head = E(0.10 + 0.55 * f, 0.3 * f, 0.45 * f)
        arms(0.10 * f, 0.10 * f, -0.08 * f)
        curl = f
        abdo, veil = -0.34 * f, 0.1 * f
    elif name == "spawn":  # sube desde el piso con las patas plegadas y las abre una por una
        k = arc(x, (0, 0), (0.7, 0.9), (1.0, 1), (1.7, 1))
        g = arc(x, (0, 0), (0.6, 0), (1.45, 1), (1.7, 1))
        P.root_off = v(0, 0, -1.9 * (1 - k))
        curl = 1 - g
        P.spine = E(0.50 * (1 - g))
        P.head = E(0.10 + 0.55 * (1 - g))
        arms(-0.14 * (1 - g), 0.06 * (1 - g), 0.22 * (1 - g))
        abdo = -0.2 * (1 - g)
    off = P.off
    turn = P.root @ P.hips
    for n, sx, a, b, tip in LEGS:
        target = tip + move[n] + curl * np.array((-sx * 0.42, (a[1] - tip[1]) * 0.35, 0.10))
        _leg(P, n, a, b, tip, off, P.hips, target)
    for side, sx in (("l", 1), ("r", -1)):
        P.foot[side] = front[side] + curl * v(-sx * 0.42, 0.28, 0.10)
    P.local["vientre"] = E(abdo)
    P.local["velo"] = E(veil)
    return P
