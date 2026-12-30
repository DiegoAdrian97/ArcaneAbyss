"""Heraldo de la sima: alto y solemne, máscara de marfil partida, trompeta-cuerno larguísima, estandarte rasgado a la
espalda, corona de fragmentos flotantes y seis alas de esquirlas. summon toca la trompeta; cast señala con el estandarte."""
import math

import numpy as np

import bipedo as bp
import core
import fam_util as fu
import sdf
import vacio_util as vu
from bipedo import E, arc, v

J = dict(root=(0, 0, 0), hips=(0, 0, 1.06), spine=(0, 0, 1.18), chest=(0, 0, 1.36), head=(0, -0.01, 1.68))
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperarm.{s}": (x * 0.22, 0, 1.58), f"lowerarm.{s}": (x * 0.37, 0.04, 1.31), f"hand.{s}": (x * 0.43, -0.14, 1.07),
              f"handslot.{s}": (x * 0.44, -0.17, 1.01),
              f"upperleg.{s}": (x * 0.10, 0, 1.02), f"lowerleg.{s}": (x * 0.11, -0.03, 0.56),
              f"foot.{s}": (x * 0.12, 0.02, 0.09), f"toes.{s}": (x * 0.12, -0.14, 0.025)})
CROWN = (0.0, -0.02, 1.99)
EXTRA = {"estandarte": ("chest", (0.15, 0.19, 1.40), (0.15, 0.21, 1.75)), "corona": ("head", CROWN, (0, -0.02, 2.14))}
WINGS = ((1.55, 58.0, 0.82), (1.43, 16.0, 0.74), (1.30, -30.0, 0.66))       # altura, ángulo sobre la horizontal, largo
for s, x in (("l", 1), ("r", -1)):
    for i, (z, a, L) in enumerate(WINGS):
        r = math.radians(a)
        p = (x * 0.10, 0.17 + 0.02 * i, z)
        EXTRA[f"ala_{s}{i}"] = ("chest", p, (p[0] + x * math.cos(r) * 0.25, p[1] + 0.04, p[2] + math.sin(r) * 0.25))
# trompeta en reposo: de la boquilla (arriba) a la campana (abajo y adelante), agarrada por la derecha
D0 = np.array((0.0, -0.56, -0.83)) / np.linalg.norm((0.0, -0.56, -0.83))
GRIP = np.array(J["hand.r"], float)
BOCA = GRIP - D0 * 0.34


def build(cid="heraldo_sima"):
    c = core.Creature(cid, tex=1024, emis=4.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.regional, c.apagados = True, ["elite"]
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -0.45, 1.83), (0, 0, 1.2)
    c.mats = vu.mats()
    c.mats["violet"].update(burn_hem=0.025, hem_glow=vu.GLOW)
    c.mats["pendon"] = dict(c="4a2275", c2="2a1048", c2s=7.0, kind="cloth", rough=0.9, cav=0.5, trim="a88438", burn_hem=0.03, hem_glow=vu.GLOW)
    H = {k: np.array(x, float) for k, x in J.items()}

    def part(name, bone, tris, mat="obs", voxel=0.0058, noise=((0.0015, 40, 1),), k=0.01, **kw):
        return c.body(name, voxel, int(tris * 0.70), mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)

    # ---- torso: peto alto de obsidiana agrietada, gola y hombreras
    t = part("peto", "chest", 900, "crack", 0.0065, k=0.022)
    t.ell((0, -0.005, 1.47), (0.165, 0.115, 0.165))
    t.cap((-0.17, 0, 1.56), (0.17, 0, 1.56), 0.062)
    t.cap((0, 0, 1.40), (0, 0, 1.24), 0.095, 0.072)
    wa = part("talle", "spine", 260, "obs")
    wa.cap((0, 0, 1.25), (0, 0, 1.12), 0.072, 0.085)
    rib = part("filigrana", "chest", 420, "gold", 0.0048, (), 0.005)
    rib.cap((0, -0.120, 1.60), (0, -0.112, 1.30), 0.012, 0.006)
    for x in (-1, 1):
        rib.limb([(0, -0.122, 1.52), (x * 0.075, -0.118, 1.55), (x * 0.14, -0.082, 1.61)], [0.011, 0.009, 0.005])
        rib.limb([(0, -0.121, 1.40), (x * 0.07, -0.108, 1.42), (x * 0.125, -0.070, 1.48)], [0.009, 0.007, 0.004])
    gem = part("sello", "chest", 110, "glow", 0.0042, ())
    gem.ell((0, -0.126, 1.52), (0.030, 0.018, 0.042))
    for s, x in (("l", 1), ("r", -1)):
        sh = part(f"hombrera_{s}", f"upperarm.{s}", 360, "gold", 0.0055, k=0.008, sharp=40)
        a = H[f"upperarm.{s}"]
        sh.ell(a + (x * 0.035, 0, 0.030), (0.098, 0.110, 0.072), (0, x * 30, 0))
        sh.ell(a + (x * 0.030, 0, -0.020), (0.090, 0.104, 0.064), (0, x * 30, 0), sub=True, k=0.005, mat="dark")
        sh.cap(a + (x * 0.06, 0, 0.07), a + (x * 0.19, 0.02, 0.24), 0.028, 0.002, squash=(1, 0.55, 1))
    belt = part("faja", "hips", 380, "gold", 0.0055)
    belt.torus((0, 0, 1.12), 0.098, 0.024)
    belt.box((0, -0.115, 1.11), (0.045, 0.016, 0.055), round_=0.008, chisel=4, seed=2)
    pv = part("cadera", "hips", 320, "obs", 0.0065)
    pv.ell((0, 0, 1.05), (0.125, 0.10, 0.085))
    # ---- cabeza: máscara de marfil, serena y partida, bajo una cresta
    hd = part("mascara", "head", 700, "ivory", 0.0045, ((0.0008, 50, 2),), 0.012)
    hd.ell((0, -0.035, 1.80), (0.078, 0.082, 0.115))
    hd.cap((0, -0.02, 1.68), (0, -0.03, 1.74), 0.030, 0.045)
    hd.cap((0, -0.117, 1.83), (0, -0.126, 1.775), 0.006, 0.012)
    for x in (-1, 1):
        hd.ell((x * 0.033, -0.118, 1.818), (0.027, 0.022, 0.0085), (0, x * 12, 0), sub=True, k=0.004, mat="dark")
    hd.limb([(0.012, -0.108, 1.92), (-0.004, -0.122, 1.87), (0.012, -0.124, 1.84)], [0.006, 0.006, 0.004], sub=True, k=0.003, mat="glow")
    hd.box((0, -0.12, 1.743), (0.022, 0.02, 0.0035), round_=0.002, sub=True, k=0.002, mat="dark")
    ey = part("ojos", "head", 80, "hot", 0.0032, ())
    for x in (-1, 1):
        ey.ell((x * 0.033, -0.099, 1.818), (0.020, 0.006, 0.0055))
    hood = part("cresta", "head", 520, "obs", 0.0052, k=0.012, sharp=40)
    hood.ell((0, 0.018, 1.81), (0.098, 0.088, 0.128))
    hood.ell((0, -0.055, 1.795), (0.090, 0.095, 0.13), sub=True, k=0.006, mat="dark")
    hood.limb([(0, -0.035, 1.925), (0, 0.04, 1.975), (0, 0.13, 1.90)], [0.016, 0.024, 0.004], squash=(0.45, 1, 1))
    for x in (-1, 1):
        hood.cap((x * 0.08, 0.02, 1.79), (x * 0.13, 0.09, 1.96), 0.024, 0.002, squash=(0.6, 1, 1))
    # ---- falda: paño interior y tres hiladas de placas
    def skirt_w(p):
        low = float(np.clip((1.02 - p[2]) / 0.55, 0, 1)) * 0.65
        side = float(np.clip(0.5 + p[0] / 0.26, 0, 1))
        return {n: x for n, x in (("hips", 1 - low), ("lowerleg.l", low * side), ("lowerleg.r", low * (1 - side))) if x > 0.002}

    def skirt(u, k):
        z = 1.10 - 1.04 * k
        r = 0.105 + 0.20 * k ** 1.3
        th = u * math.tau
        w = 0.022 * k * (math.sin(th * 10) + 0.5 * math.sin(th * 19))
        return (math.sin(th) * (r + w), -math.cos(th) * (r + w) * 0.9, z)
    c.sheet(sdf.cloth("falda", skirt, 28, 14, lambda p, u, k: skirt_w(p), "violet", ragged=0.12, seed=8, closed=True))
    for tier, (z, drop, n, rr, mat) in enumerate(((1.085, 0.26, 10, 0.130, "obs"), (0.89, 0.28, 11, 0.176, "crack"), (0.68, 0.30, 12, 0.232, "obs"))):
        for i in range(n):
            a = math.tau * (i + 0.5 * (tier % 2)) / n
            d = np.array((math.sin(a), -math.cos(a) * 0.9, 0))
            side = np.array((math.cos(a), math.sin(a) * 0.9, 0))
            w = rr * math.pi / n * 1.25
            top = d * rr + (0, 0, z)
            bot = d * (rr + 0.062) + (0, 0, z - drop * (1 if i % 2 else 0.82))
            mid = top + (bot - top) * 0.62 + d * 0.008
            V = [top - side * w * 0.8, top + side * w * 0.8, mid + side * w, bot, mid - side * w]
            c.sheet(sdf.Sheet(f"placa{tier}_{i}", V, [(0, 4, 2, 1), (4, 3, 2)], [skirt_w(p) for p in V], mat, smooth_=False))
            c.sheet(edge_tube(f"canto{tier}_{i}", [V[4], V[3], V[2]], 0.0065, skirt_w, "gold"))
    # ---- brazos: mangas, antebrazos y manos
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        arm = part(f"brazo_{s}", f"upperarm.{s}", 220, "obs")
        arm.cap(a + (e - a) * 0.1, e, 0.042, 0.030)
        fa = part(f"antebrazo_{s}", f"lowerarm.{s}", 340, "ivory", 0.0052)
        fa.cap(e, h, 0.026, 0.020)
        fa.cap(e + (h - e) * 0.30, e + (h - e) * 0.80, 0.042, 0.032, mat="gold")
        fu.sleeve(c, f"manga_{s}", [a + (-x * 0.01, 0, -0.01), e, e + (h - e) * 0.45], [0.058, 0.060, 0.094],
                  [f"upperarm.{s}", f"lowerarm.{s}"], "violet", seg=12, n=6, ragged=0.10, seed=11 + x)
        fu.hand(c, f"mano_{s}", f"hand.{s}", h, down=(0, -0.3, -1), side=(0, -1, 0), mat="ivory", tris=340, size=1.15, claw=0.018)
    # ---- la trompeta: cuerno larguísimo con virolas de oro y campana abierta
    at = lambda u, off=0.0: BOCA + D0 * u + np.array((0, 0.83, -0.56)) * off
    pts = [at(0.0), at(0.30), at(0.62, -0.012), at(0.94, -0.018), at(1.18, 0.0), at(1.34, 0.022)]
    c.sheet(sdf.tube("cuerno", pts, [0.015, 0.019, 0.027, 0.038, 0.056, 0.082], "hand.r", "ivory", seg=12))
    lip = at(1.45, 0.045)
    c.sheet(sdf.tube("campana", [pts[-1], at(1.41, 0.036), lip], [0.082, 0.112, 0.150], "hand.r", "gold", seg=16),
            sdf.tube("boca", [lip - D0 * 0.012, lip - D0 * 0.10], [0.135, 0.050], "hand.r", "dark", seg=16),
            sdf.tube("aliento", ring_at(lip - D0 * 0.045, D0, 0.075), 0.010, "hand.r", "glow", seg=4, closed=True))
    for i, (u, off, r) in enumerate(((0.01, 0, 0.026), (0.22, -0.003, 0.028), (0.47, -0.008, 0.032), (0.80, -0.015, 0.043), (1.10, -0.004, 0.058), (1.45, 0.045, 0.152))):
        c.sheet(sdf.tube(f"virola{i}", ring_at(at(u, off), D0, r), 0.012 if i == 5 else 0.009, "hand.r", "gold", seg=5, closed=True))
    for i in range(3):
        p = at(0.55 + i * 0.22, 0.02 + 0.012 * i)
        c.sheet(sdf.shard(f"diente{i}", p, p + (0, 0.075, -0.035), 0.018, "hand.r", "obs", seg=4, seed=i))
    # ---- estandarte rasgado
    base = np.array((0.15, 0.20, 0.82))
    top = np.array((0.15, 0.22, 2.23))
    pole = part("asta", "estandarte", 420, "gold", 0.0065, (), 0.008)
    pole.cap(base, top, 0.016, 0.014)
    pole.cap(top + (-0.27, 0, -0.10), top + (0.27, 0, -0.10), 0.015, 0.015)
    pole.cap(top, top + (0, 0, 0.15), 0.030, 0.001, squash=(1, 0.4, 1))
    for x in (-1, 1):
        pole.ell(top + (x * 0.28, 0, -0.10), (0.028, 0.028, 0.028))
        pole.cap(top + (x * 0.02, 0, -0.02), top + (x * 0.13, 0, 0.09), 0.015, 0.002)
    pole.ell(base, (0.026, 0.026, 0.040))
    flag = lambda u, k: (top[0] + (u - 0.5) * 0.48 * (1 - 0.12 * k), top[1] + 0.02 + 0.045 * math.sin(u * 7 + k * 4) * k, top[2] - 0.11 - 0.86 * k)
    c.sheet(sdf.cloth("pendon", flag, 12, 18, lambda p, u, k: {"estandarte": 1.0}, "pendon", ragged=0.42, seed=17, holes=0.12))
    centre = np.array((top[0], top[1] + 0.035, top[2] - 0.40))
    for dy in (-0.075, 0.03):                                     # emblema por las dos caras: un ojo que cae
        p = centre + (0, dy + 0.03, 0)
        c.sheet(sdf.tube(f"ojo_a{int(dy < 0)}", ring_at(p, np.array((0, 1.0, 0)), 0.085), 0.011, "estandarte", "gold", seg=4, closed=True),
                sdf.shard(f"ojo_b{int(dy < 0)}", p + (0, 0, 0.055), p - (0, 0, 0.19), 0.036, "estandarte", "glow", seg=4, seed=2))
    # ---- corona de fragmentos y seis alas de esquirlas
    crown = np.array(CROWN)
    for i in range(9):
        a = math.tau * i / 9
        p = crown + (0.175 * math.sin(a), -0.175 * math.cos(a), 0.012 * math.sin(a * 3))
        L = 0.17 if i == 0 else 0.11 if i % 2 else 0.075
        c.sheet(sdf.shard(f"corona{i}", p - (0, 0, 0.035), p + (math.sin(a) * 0.035, -math.cos(a) * 0.035, L), 0.026, "corona",
                          "gold" if i % 3 == 0 else "obs", seg=4, seed=i))
        c.sheet(sdf.shard(f"chispa{i}", p - (0, 0, 0.038), p - (0, 0, 0.085), 0.010, "corona", "glow", seg=4, seed=i + 20))
    for s, x in (("l", 1), ("r", -1)):
        for i, (z, a, L) in enumerate(WINGS):
            bone = f"ala_{s}{i}"
            p = np.array(EXTRA[bone][1])
            r = math.radians(a)
            d = np.array((x * math.cos(r), 0.10, math.sin(r)))
            n = np.array((-x * math.sin(r), 0.0, math.cos(r)))
            blade = part(f"pluma_{s}{i}", bone, 280, "obs", 0.0065, (), 0.006, sharp=35)
            blade.limb([p + d * 0.17, p + d * (0.17 + L * 0.42) + n * 0.035, p + d * (0.17 + L)], [0.026, 0.050, 0.002], squash=(1, 0.32, 1))
            blade.cap(p + d * 0.19, p + d * (0.17 + L * 0.85) + n * 0.022, 0.009, 0.003, mat="hot", k=0.002)
            for j in range(4):
                q = p + d * (0.20 + L * 0.19 * j) - n * (0.055 + 0.006 * j) + (0, 0.015, 0)
                tip = q + d * L * (0.30 - 0.02 * j) - n * (0.19 - 0.022 * j)
                c.sheet(sdf.shard(f"barba_{s}{i}{j}", q, tip, 0.033, bone, "shade" if j % 2 else "crack", seg=4, seed=i * 4 + j))
            c.sheet(sdf.shard(f"raiz_{s}{i}", p + d * 0.14, p + d * 0.04, 0.030, bone, "gold", seg=4, seed=i))
    # ---- élite: aureola partida y dos alas cortas más arriba
    for i, a in enumerate(np.linspace(-2.3, 2.3, 11)):
        p = np.array((0.34 * math.sin(a), 0.12, 1.84 + 0.34 * math.cos(a)))
        q = np.array((0.34 * math.sin(a + 0.33), 0.12, 1.84 + 0.34 * math.cos(a + 0.33)))
        c.sheet(sdf.tube(f"elite:aro{i}", [p, q], 0.016, "head", "gold", seg=5),
                sdf.shard(f"elite:rayo{i}", p, p + np.array((math.sin(a), 0, math.cos(a))) * 0.14, 0.022, "head", "hot", seg=4, seed=i))
    for s, x in (("l", 1), ("r", -1)):
        c.sheet(sdf.shard(f"elite:cuchilla_{s}", (x * 0.30, 0.16, 1.80), (x * 0.66, 0.20, 2.36), 0.07, f"ala_{s}0", "crack", seg=4, seed=5))

    c.clips = lambda rig: bp.clips(rig, pose_fn(rig), ground=c.ground, apoyar=("death",))
    return c


def edge_tube(name, pts, r, weights, mat):
    t = sdf.tube(name, pts, r, "hips", mat, seg=4)
    t.W = [weights(pts[k // 4]) for k in range(len(t.V))]
    return t


def ring_at(centre, axis, r, n=14):
    a = np.array(axis, float) / np.linalg.norm(axis)
    u = np.cross(a, (1.0, 0.1, 0.2))
    u /= np.linalg.norm(u)
    w = np.cross(a, u)
    return [centre + (u * math.cos(t) + w * math.sin(t)) * r for t in np.linspace(0, math.tau, n + 1)[:-1]]


def pose_fn(rig):
    def blow(d):
        """Orientación de la mano derecha y corrimiento de la muñeca para soplar apuntando hacia d."""
        R = vu.aim(D0, d)
        target = np.array((0.0, -0.14, 1.75)) + np.array(d) / np.linalg.norm(d) * 0.34
        return R, target - GRIP

    def pose(name, t, x):
        P = bp.Pose()
        s, TAU = math.sin, bp.TAU
        ph = TAU * t
        P.spine, P.head = E(0.02), E(0.02)
        rest_l, rest_r = v(0.02, -0.04, 0.02), v(-0.02, -0.02, 0.02)
        P.hand["l"], P.hand["r"] = rest_l, rest_r
        horn = E(0)
        flag = E(0)                                   # estandarte
        spread = [0.06 * s(ph - i * 0.9) for i in range(3)]     # >0 alas levantadas
        fold = 0.0                                    # >0 alas hacia adelante
        spin, crown_off = 0.14 * s(ph), 0.0

        def trumpet(k, d):
            R, off = blow(d)
            P.hand["r"] = rest_r + (off - rest_r) * k
            return vu.aim(D0, D0 + (R @ D0 - D0) * k)

        if name == "idle":
            b = s(ph)
            P.off = v(0.006 * s(ph + 1), 0, -0.010 + 0.008 * b)
            P.chest = E(0.02 * b)
            P.head = E(0.05 * s(ph - 1), 0.12 * s(ph))
            P.hand["l"] = rest_l + v(0.02, -0.02, 0.015 * b)
            flag = E(0.02 * b, 0, 0.03 * s(ph + 2))
        elif name in ("walk", "run"):
            fast = name == "run"
            amp = 0.32 if fast else 0.20
            for side, off in (("l", 0.0), ("r", 0.5)):
                dy, dz = bp.step(t + off, 0.44 if fast else 0.66, amp, 0.15 if fast else 0.07)
                P.foot[side] = v(0, dy, dz)
            P.off = v(0.018 * s(ph), 0, -0.04 + 0.03 * abs(s(ph)))
            P.spine = E(0.18 if fast else 0.05)
            P.chest = E(0.08 if fast else 0.01, -0.07 * s(ph))
            P.head = E(-0.18 if fast else -0.02)
            P.hand["l"] = rest_l + v(0.02, (0.18 if fast else 0.0) + 0.11 * s(ph), 0.05)
            P.hand["r"] = rest_r + v(-0.04, 0.02 - 0.03 * s(ph), 0.20 if fast else 0.10)
            horn = E(-0.60 if fast else -0.22 + 0.04 * s(2 * ph))
            flag = E(0.30 if fast else 0.08 + 0.03 * s(2 * ph), 0, 0.05 * s(ph))
            spread = [(-0.22 if fast else 0.0) + 0.10 * s(2 * ph - i * 0.9) for i in range(3)]
            fold = -0.35 if fast else -0.08
        elif name == "summon":  # alza la trompeta y toca: las alas se abren con la nota
            k = arc(x, (0, 0), (0.55, 1), (1.22, 1), (1.5, 0))
            note = arc(x, (0, 0), (0.75, 0), (1.0, 1), (1.22, 0.9), (1.5, 0))
            horn = trumpet(k, (0.0, -0.80, 0.30 + 0.30 * note))
            P.hand["l"] = rest_l + v(-0.34, -0.26, 0.76) * k
            P.spine = E(0.02 - 0.10 * k - 0.06 * note)
            P.chest = E(-0.10 * k - 0.08 * note, 0, 0.012 * s(x * 70) * note)
            P.head = E(-0.06 * k - 0.14 * note)
            P.off = v(0, 0.03 * note, 0)
            spread = [(0.20 + 0.10 * i) * note - 0.15 * (k - note) + 0.04 * s(x * 40 + i) * note for i in range(3)]
            fold = 0.2 * k - 0.5 * note
            spin, crown_off = TAU * arc(x, (0, 0), (1.5, 1)), 0.10 * note
            flag = E(-0.10 * note)
        elif name == "cast":  # señala con el estandarte
            back = arc(x, (0, 0), (0.7, 1), (0.86, 1), (1.0, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.84, 0), (1.0, 1), (1.22, 1), (1.45, 0))
            flag = E(-0.32 * back + 1.45 * go, 0, 0.10 * back)
            P.hand["l"] = rest_l + v(0.06, 0.14, 0.62) * back + v(-0.14, -0.40, 0.50) * go
            P.hand["r"] = rest_r + v(-0.10, 0.06, 0.04) * (back + go)
            P.chest = E(-0.14 * back + 0.20 * go, 0.30 * back - 0.20 * go)
            P.spine = E(0.02 + 0.10 * go)
            P.head = E(-0.08 * back + 0.04 * go, -0.20 * back)
            P.off = v(0, 0.05 * back - 0.10 * go, -0.03 * go)
            P.foot["l"] = v(0, -0.20 * go, 0)
            spread = [0.35 * back - 0.10 * go for i in range(3)]
            fold = -0.3 * back + 0.5 * go
            spin = TAU * arc(x, (0, 0), (1.45, 1))
        elif name == "cast_big":  # sumidero: clava la campana al suelo y las alas se cierran sobre él
            up = arc(x, (0, 0), (0.7, 1), (0.88, 1), (1.0, 0), (1.45, 0))
            hit = arc(x, (0, 0), (0.88, 0), (1.0, 1), (1.24, 1), (1.45, 0))
            P.hand["r"] = rest_r + v(0.10, -0.24, 0.72) * up + v(0.08, -0.34, 0.34) * hit
            P.hand["l"] = rest_l + v(-0.10, -0.18, 0.72) * up + v(0.20, -0.14, 0.14) * hit
            horn = E(-0.85 * up + 0.35 * hit)
            P.spine = E(0.02 - 0.14 * up + 0.18 * hit)
            P.chest = E(-0.14 * up + 0.14 * hit)
            P.head = E(-0.28 * up + 0.22 * hit)
            P.off = v(0, -0.05 * hit, 0.03 * up - 0.12 * hit)
            spread = [(0.45 - 0.05 * i) * up - (0.35 - 0.2 * i) * hit for i in range(3)]
            fold = -0.35 * up + 1.05 * hit
            flag = E(-0.20 * up + 0.35 * hit)
            spin, crown_off = TAU * 2 * arc(x, (0, 0), (1.45, 1)), 0.18 * up - 0.05 * hit
        elif name == "attack_a":  # golpe con la trompeta, de arriba abajo
            back = arc(x, (0, 0), (0.65, 1), (0.88, 1), (1.0, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.88, 0), (1.0, 1), (1.18, 1), (1.45, 0))
            P.hand["r"] = rest_r + v(-0.08, 0.14, 0.75) * back + v(0.20, -0.40, 0.34) * go
            horn = E(-1.9 * back - 0.55 * go)
            P.chest = E(-0.14 * back + 0.24 * go, -0.40 * back + 0.35 * go)
            P.spine = E(0.02 + 0.14 * go)
            P.off = v(0, 0.05 * back - 0.14 * go, -0.08 * go)
            P.foot["l"] = v(0, -0.22 * go, 0)
            spread = [0.25 * back - 0.15 * go for i in range(3)]
            fold = 0.3 * go
        elif name in ("attack_b", "attack_c"):  # revés con las alas
            back = arc(x, (0, 0), (0.65, 1), (0.86, 1), (1.0, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.86, 0), (1.02, 1), (1.2, 1), (1.45, 0))
            P.chest = E(0.10 * go, 0.55 * back - 0.50 * go)
            P.hips = E(0, 0.16 * back - 0.16 * go)
            P.hand["l"] = rest_l + v(0.14, 0.16, 0.42) * back + v(-0.24, -0.40, 0.40) * go
            P.hand["r"] = rest_r + v(-0.08, -0.10, 0.20) * back + v(-0.12, 0.10, 0.22) * go
            horn = E(-0.5 * go, -0.4 * go)
            P.off = v(0, -0.10 * go, -0.06 * go)
            spread = [0.20 * back for i in range(3)]
            fold = -0.5 * back + 1.15 * go
        elif name == "taunt":
            end = 1.8
            k = arc(x, (0, 0), (0.5, 1), (1.35, 1), (end, 0))
            P.hand["l"] = rest_l + v(0.20, -0.06, 0.55) * k
            P.hand["r"] = rest_r + v(-0.14, -0.10, 0.45) * k
            horn = E(-1.3 * k)
            P.head = E(-0.22 * k, 0.3 * s(x * 5) * k)
            P.chest = E(-0.14 * k)
            spread = [(0.45 - 0.1 * i) * k + 0.08 * s(x * 14 - i) * k for i in range(3)]
            fold = -0.3 * k
            flag = E(0, 0, 0.18 * s(x * 7) * k)
            spin, crown_off = TAU * 2 * arc(x, (0, 0), (end, 1)), 0.08 * k
        elif name == "block":
            k = min(1.0, t * 2.2)
            P.hand["r"] = rest_r + v(0.34, -0.20, 0.42) * k
            P.hand["l"] = rest_l + v(-0.28, -0.22, 0.40) * k
            horn = E(-0.9 * k, 0.9 * k)
            P.off = v(0, 0.02 * k, -0.07 * k)
            spread = [(-0.15 + 0.15 * i) * k for i in range(3)]
            fold = 1.45 * k
        elif name == "hit":
            k = arc(t, (0, 0), (0.3, 1), (1, 0))
            P.spine, P.chest = E(0.02 - 0.16 * k), E(-0.14 * k, 0.2 * k)
            P.head = E(-0.32 * k, -0.25 * k)
            P.off = v(0, 0.08 * k, -0.04 * k)
            P.hand["l"] = rest_l + v(0.14, 0.06, 0.18) * k
            spread = [0.35 * k, 0.2 * k, 0.05 * k]
            fold = -0.3 * k
            flag, spin, crown_off = E(-0.3 * k), 1.0 * k, -0.04 * k
        elif name == "stagger":
            k = arc(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0))
            P.spine, P.chest = E(0.02 + 0.20 * k, 0, 0.12 * k * s(t * 8)), E(0.18 * k, 0.2 * k * s(t * 6))
            P.head = E(0.35 * k, 0.35 * k * s(t * 11))
            P.off = v(0.06 * k * s(t * 7), 0.09 * k, -0.14 * k)
            P.hand["l"] = rest_l + v(0.12, -0.05, 0.12) * k
            horn = E(-0.75 * k)
            spread = [-0.45 * k + 0.2 * k * s(t * 13 + i) for i in range(3)]
            flag, spin, crown_off = E(0.25 * k, 0, 0.2 * k * s(t * 9)), 2.0 * k * s(t * 7), -0.07 * k
            P.foot["r"] = v(0, 0.16 * k, 0)
        elif name == "dodge":
            k = arc(t, (0, 0), (0.45, 1), (1, 0))
            P.off = v(0, 0.16 * k, -0.09 * k)
            P.chest = E(-0.14 * k)
            P.foot["l"], P.foot["r"] = v(0, 0.14 * k, 0.09 * k), v(0, 0.22 * k, 0.04 * k)
            spread = [0.2 * k, 0.1 * k, 0.0]
            fold = 1.0 * k
        elif name == "death":  # se le apagan las alas, cae de rodillas y el estandarte se vence
            k = arc(x, (0, 0), (0.55, 1), (1.7, 1))
            f = arc(x, (0, 0), (0.6, 0), (1.25, 1), (1.36, 0.94), (1.5, 1), (1.7, 1))
            P.off = v(-0.04 * f, -0.06 * f, -0.52 * k - 0.30 * f)
            P.hips = E(0.60 * f, 0, -0.40 * f)
            P.spine = E(0.02 + 0.42 * f, -0.2 * f, -0.2 * f)
            P.chest = E(0.38 * f, -0.2 * f, -0.2 * f)
            P.head = E(0.55 * k, -0.35 * f, -0.3 * f)
            P.hand["l"] = rest_l + v(0.20, -0.24, 0.30) * f
            P.hand["r"] = rest_r + v(-0.22, -0.26, 0.34) * f
            P.foot["l"], P.foot["r"] = v(0.08 * k, -0.06 * k, 0), v(-0.06 * k, 0.24 * k, 0)
            horn = E(-0.95 * f, 0.5 * f)
            flag = E(0.25 * f, 0, -1.45 * f)
            spread = [-(1.15 - 0.3 * i) * f for i in range(3)]
            fold = 0.25 * f
            spin, crown_off = 1.2 * f, -0.10 * f
        elif name == "spawn":  # sube tocando la trompeta y despliega las alas
            k = arc(x, (0, 0), (1.05, 1), (1.7, 1))
            g = arc(x, (0, 0), (0.85, 0), (1.45, 1), (1.7, 1))
            call = arc(x, (0, 0), (0.45, 1), (1.15, 1), (1.6, 0))
            P.root_off = v(0.012 * s(x * 40) * (1 - k), 0, -2.6 * (1 - k))
            horn = trumpet(call, (0.0, -0.75, 0.55))
            P.hand["l"] = rest_l + v(-0.34, -0.26, 0.76) * call
            P.head = E(-0.12 * call)
            spread = [-(1.0 - 0.2 * i) * (1 - g) for i in range(3)]
            fold = 0.9 * (1 - g)
            flag = E(0.2 * (1 - g))
            spin = TAU * 2 * g

        P.aim["r"] = horn
        P.local = dict(estandarte=flag, corona=E(0, spin))
        for s_, sx in (("l", 1), ("r", -1)):
            for i in range(3):
                P.local[f"ala_{s_}{i}"] = E(0, -sx * fold, -sx * spread[i])
        return P
    return pose
