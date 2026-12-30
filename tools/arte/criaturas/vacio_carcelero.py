"""Carcelero de la sima: coloso jaula. El torso son barrotes de obsidiana con el núcleo preso adentro, el yelmo no tiene
cara, los brazos terminan en cadenas gruesas con grilletes que usa de látigo y del cinto le cuelgan llaves enormes."""
import math

import numpy as np

import bipedo as bp
import core
import sdf
import vacio_util as vu
from bipedo import E, arc, v

J = dict(root=(0, 0, 0), hips=(0, 0, 0.98), spine=(0, 0, 1.12), chest=(0, 0, 1.30), head=(0, -0.03, 1.94))
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperarm.{s}": (x * 0.52, 0, 1.82), f"lowerarm.{s}": (x * 0.74, 0.03, 1.52), f"hand.{s}": (x * 0.84, -0.08, 1.22),
              f"handslot.{s}": (x * 0.85, -0.10, 1.11),
              f"upperleg.{s}": (x * 0.22, 0, 0.94), f"lowerleg.{s}": (x * 0.29, -0.07, 0.55),
              f"foot.{s}": (x * 0.33, 0.03, 0.17), f"toes.{s}": (x * 0.33, -0.20, 0.05)})
LINK = 0.26                                  # largo de cada tramo de cadena
EXTRA = {}
for s, x in (("l", 1), ("r", -1)):
    top = np.array(J[f"hand.{s}"])
    for k in range(3):
        EXTRA[f"cad_{s}{k}"] = (f"hand.{s}" if k == 0 else f"cad_{s}{k - 1}", tuple(top - (0, 0, LINK * k)), tuple(top - (0, 0, LINK * (k + 1))))
    EXTRA[f"grillo_{s}"] = (f"cad_{s}2", tuple(top - (0, 0, LINK * 3)), tuple(top - (0, 0, LINK * 3 + 0.2)))
KEYS = ((0.11, -0.25, 0.99), (-0.08, -0.27, 0.99), (-0.38, -0.12, 0.99))
for i, p in enumerate(KEYS):
    EXTRA[f"llave{i}"] = ("hips", p, (p[0], p[1], p[2] - 0.30))


def build(cid="carcelero_sima"):
    c = core.Creature(cid, tex=1024, emis=4.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.regional, c.apagados = True, ["elite"]
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -0.40, 1.95), (0, 0, 1.35)
    c.core, c.core_bone, c.light = (0, -0.02, 1.50), "chest", vu.GLOW
    c.mats = vu.mats()
    c.mats["iron"] = dict(c="3b3448", c2="241e30", kind="metal", rough=0.36, metal=0.85, rust="2a1830", rusty=0.5, hi=1.0)

    def part(name, bone, tris, mat="obs", voxel=0.0095, noise=((0.004, 18, 3),), k=0.012):
        return c.body(name, voxel, int(tris * 0.57), mat, bone=bone, rigid=bone, k=k, noise=noise, sharp=38)

    # ---- la jaula: dos aros, barrotes combados y la reja partida al frente
    cage = part("jaula", "chest", 2300, "obs", 0.0085, ((0.002, 26, 2),), 0.01)
    for i in range(11):
        a = math.tau * (i + 0.5) / 11
        sx, cy = math.sin(a), -math.cos(a)
        pts = [(sx * 0.21, cy * 0.18, 1.20), (sx * 0.36, cy * 0.29, 1.38), (sx * 0.41, cy * 0.31, 1.58), (sx * 0.36, cy * 0.27, 1.80), (sx * 0.24, cy * 0.19, 1.90)]
        if cy < -0.93:                                                 # el barrote de adelante está roto
            cage.limb(pts[:2], [0.027, 0.012])
            cage.limb(pts[3:], [0.012, 0.027])
        else:
            cage.limb(pts, [0.028, 0.026, 0.026, 0.028, 0.030])
    for z, rx, ry, r, mat, tag in ((1.20, 0.22, 0.19, 0.045, "gold", "a"), (1.58, 0.42, 0.32, 0.024, "iron", "b"), (1.90, 0.26, 0.21, 0.050, "gold", "c")):
        pts = [(math.sin(a) * rx, -math.cos(a) * ry, z) for a in np.linspace(0, math.tau, 23)[:-1]]
        c.sheet(sdf.tube(f"aro_{tag}", pts, r, "chest", mat, seg=5, closed=True))
    base = part("cuenco", "chest", 380, "crack")
    base.ell((0, 0, 1.19), (0.21, 0.18, 0.075))
    base.cap((0, 0, 1.18), (0, 0, 1.08), 0.10, 0.07)
    # ---- el preso: núcleo con cadenas que lo atan a los barrotes
    co = part("nucleo", "chest", 600, "glow", 0.0075, ((0.016, 15, 9),))
    co.ell((0, -0.01, 1.50), (0.13, 0.12, 0.15))
    ho = part("pupila", "chest", 160, "hot", 0.0065, ())
    ho.ell((0, -0.12, 1.51), (0.040, 0.030, 0.080))
    links = []
    for i, end in enumerate(((0.34, -0.14, 1.78), (-0.34, -0.14, 1.78), (0.30, -0.16, 1.28), (-0.30, -0.16, 1.28))):
        a = np.array((0, -0.03, 1.50)) + (np.array(end) - (0, -0.03, 1.50)) * 0.25
        links += sdf.chain(f"atadura{i}_", a, end, "chest", "gold", link=0.075, thick=0.010)
    c.sheet(links)
    # ---- yugo y placas de los hombros
    yk = part("yugo", "chest", 700, "crack")
    yk.box((0, 0.02, 1.96), (0.44, 0.17, 0.075), (-4, 0, 0), round_=0.035, chisel=14, seed=3)
    yk.box((0, 0.17, 1.80), (0.17, 0.08, 0.17), (8, 0, 0), round_=0.03, chisel=8, seed=4)
    for x in (-1, 1):
        sp = part(f"cresta_{'l' if x > 0 else 'r'}", "chest", 220, "obs")
        sp.cap((x * 0.30, 0.05, 2.00), (x * 0.40, 0.14, 2.30), 0.065, 0.004, squash=(0.6, 1, 1))
        sp.cap((x * 0.17, 0.10, 2.01), (x * 0.20, 0.20, 2.18), 0.042, 0.003, squash=(0.6, 1, 1))
    # ---- yelmo campana, sin cara: una rendija de luz partida
    hm = part("yelmo", "head", 850, "obs", 0.0072, ((0.0015, 30, 5),), 0.02)
    hm.ell((0, -0.07, 2.20), (0.145, 0.150, 0.115))
    hm.cap((0, -0.07, 2.19), (0, -0.07, 2.02), 0.143, 0.172)
    hm.box((0, -0.235, 2.12), (0.016, 0.060, 0.125), round_=0.004, sub=True, k=0.004, mat="dark")
    slit = part("rendija", "head", 80, "hot", 0.0055, (), 0.003)
    slit.box((0, -0.185, 2.12), (0.010, 0.024, 0.11), round_=0.005)
    hb = part("visera", "head", 420, "gold", 0.0065, ((0.001, 40, 2),), 0.006)
    hb.torus((0, -0.07, 2.02), 0.176, 0.020)
    for x in (-1, 1):
        hb.cap((x * 0.028, -0.225, 2.03), (x * 0.028, -0.19, 2.27), 0.013, 0.008)
    hb.cap((0, -0.07, 2.30), (0, -0.07, 2.42), 0.030, 0.006)
    # ---- cintura y cinto
    block = part("vertebra", "spine", 260, "iron")
    block.ell((0, 0.02, 1.08), (0.10, 0.09, 0.075))
    pv = part("pelvis", "hips", 520, "crack")
    pv.box((0, 0, 0.95), (0.24, 0.15, 0.085), round_=0.035, chisel=10, seed=8)
    belt = part("cinto", "hips", 420, "gold", 0.0085, ((0.002, 30, 2),))
    belt.box((0, -0.16, 0.97), (0.23, 0.030, 0.042), round_=0.012)
    belt.torus((0, -0.20, 0.96), 0.060, 0.018, (90, 0, 0))
    for y, w in ((-0.17, 0.10), (0.17, 0.14)):
        c.sheet(sdf.cloth(f"faldon{int(y > 0)}", lambda u, k, y=y, w=w: ((u - 0.5) * 2 * w * (1 + 0.25 * k), y * (1 + 0.4 * k), 0.95 - 0.52 * k),
                          8, 9, lambda p, u, k: {"hips": 1.0}, "violet", ragged=0.4, seed=int(y * 20) + 9, holes=0.08))
    # ---- llaves enormes
    for i, p in enumerate(KEYS):
        p = np.array(p, float)
        n = 0.92 if i == 0 else 0.76
        k = part(f"llave{i}", f"llave{i}", 260, "gold" if i != 1 else "ivory", 0.0065, ((0.0008, 40, 2),), 0.004)
        k.torus(p - (0, 0.0, 0.11 * n), 0.062 * n, 0.018 * n, (90, 0, i * 25))
        k.cap(p - (0, 0, 0.17 * n), p - (0, 0, 0.46 * n), 0.020 * n, 0.018 * n)
        for z, w in ((0.45, 0.085), (0.38, 0.060)):
            k.box(p + (w * n * 0.5, 0, -z * n), (w * n * 0.55, 0.013, 0.020 * n), round_=0.004)
        c.sheet(sdf.chain(f"colg{i}_", p, p - (0, 0, 0.09), f"llave{i}", "iron", link=0.055, thick=0.008))
    # ---- brazos flotantes, grilletes y cadenas
    for s, x in (("l", 1), ("r", -1)):
        H = lambda n: np.array(J[f"{n}.{s}"], float)
        a, e, h = H("upperarm"), H("lowerarm"), H("hand")
        sh = part(f"hombro_{s}", f"upperarm.{s}", 560, "crack")
        sh.box(a + (x * 0.05, 0, 0.04), (0.15, 0.17, 0.13), (0, x * 26, x * 6), round_=0.05, chisel=14, seed=11 + x)
        sh.cap(a + (x * 0.10, 0, 0.11), a + (x * 0.26, 0.03, 0.34), 0.060, 0.004)
        hr = part(f"filo_{s}", f"upperarm.{s}", 220, "gold", 0.007, ())
        hr.torus(a + (x * 0.09, 0, -0.07), 0.12, 0.022, (0, -x * 36, 0))
        up = part(f"brazo_{s}", f"upperarm.{s}", 260)
        up.cap(a + (e - a) * 0.28, a + (e - a) * 0.86, 0.085, 0.072)
        fa = part(f"ante_{s}", f"lowerarm.{s}", 460, "crack")
        fa.cap(e + (h - e) * 0.10, e + (h - e) * 0.82, 0.095, 0.135)
        cf = part(f"grillete_{s}", f"hand.{s}", 380, "iron", 0.0075, ((0.0015, 30, 2),))
        cf.torus(h + (0, 0, 0.05), 0.115, 0.036, (-8, x * 16, 0))
        cf.torus(h + (0, 0, -0.01), 0.070, 0.028, (90, 0, 0))
        cf.ell(h + (0, 0, 0.07), (0.085, 0.085, 0.07), mat="obs")
        for k in range(3):
            top = np.array(EXTRA[f"cad_{s}{k}"][1])
            c.sheet(sdf.chain(f"cadena_{s}{k}_", top + (0, 0, 0.02), top - (0, 0, LINK + 0.015), f"cad_{s}{k}", "iron", link=0.115, thick=0.022))
        g = np.array(EXTRA[f"grillo_{s}"][1])
        gr = part(f"cepo_{s}", f"grillo_{s}", 440, "iron", 0.0075, ((0.0015, 30, 2),))
        gr.torus(g + (0, 0, -0.12), 0.095, 0.032, (90, 0, 0))
        gr.box(g + (0, 0, -0.03), (0.050, 0.045, 0.040), round_=0.015)
        for dx in (-1, 1):
            gr.cap(g + (dx * 0.09, 0, -0.14), g + (dx * 0.18, 0, -0.19), 0.028, 0.003, mat="obs")
        jt = part(f"sello_{s}", f"grillo_{s}", 90, "glow", 0.0065, (), 0.002)
        jt.ell(g + (0, -0.045, -0.03), (0.022, 0.016, 0.022))
        # piernas: cortas y pesadas
        hp, kn, an = H("upperleg"), H("lowerleg"), H("foot")
        th = part(f"muslo_{s}", f"upperleg.{s}", 320)
        th.cap(hp + (kn - hp) * 0.12, hp + (kn - hp) * 0.84, 0.092, 0.080)
        sn = part(f"canilla_{s}", f"lowerleg.{s}", 520, "crack")
        sn.box((kn + an) / 2 + (0, 0, -0.005), (0.125, 0.140, 0.185), (0, -x * 4, 0), round_=0.05, taper=-0.0, chisel=12, seed=20 + x)
        sn.ell(kn + (0, -0.11, 0.01), (0.075, 0.055, 0.085), mat="gold")
        ft = part(f"pie_{s}", f"foot.{s}", 420, "obs")
        ft.box((x * 0.34, -0.04, 0.095), (0.140, 0.210, 0.085), (0, 0, x * 8), round_=0.035, chisel=8, seed=30 + x)
        ft.box((x * 0.35, -0.23, 0.06), (0.11, 0.07, 0.05), (0, 0, x * 10), round_=0.02, chisel=4, seed=33)
    # ---- élite: corona de rejas y púas en los antebrazos
    cr = part("elite:corona", "head", 560, "gold", 0.0075, ((0.001, 30, 2),), 0.006)
    for i, a in enumerate(np.linspace(-1.5, 1.5, 7)):
        base_ = np.array((0.155 * math.sin(a), -0.07 + 0.02, 2.20 + 0.06 * math.cos(a)))
        cr.cap(base_, base_ + np.array((math.sin(a) * 0.22, 0.05, math.cos(a) * 0.30)), 0.020, 0.004)
    for x in (-1, 1):
        c.sheet([sdf.shard(f"elite:reja_{x}{i}", (x * (0.36 + i * 0.07), 0.08, 1.98), (x * (0.46 + i * 0.12), 0.24, 2.55 - i * 0.10), 0.040,
                           "chest", "crack", seg=4, seed=i) for i in range(3)])

    c.clips = lambda rig: bp.clips(rig, pose_fn(rig), ground=c.ground, apoyar=("death", "idle", "walk"))
    return c


def pose_fn(rig):
    def heading(th, drop):
        """Dirección de cadena: th=0 adelante, >0 hacia la izquierda; drop=1 cuelga, -1 apunta arriba."""
        flat = math.sqrt(max(0.0, 1 - drop * drop))
        return np.array((math.sin(th) * flat, -math.cos(th) * flat, -drop))

    def chains(P, dirs):
        """dirs(lado, k) -> dirección de mundo del tramo k (3 = grillete). Ningún tramo atraviesa el piso."""
        D, pos, _ = bp.solve(rig, P)
        for s in "lr":
            parent = D[rig.ix[f"hand.{s}"]]
            z = float(pos[rig.ix[f"hand.{s}"]][2])
            for k in range(4):
                bone = f"cad_{s}{k}" if k < 3 else f"grillo_{s}"
                L = LINK if k < 3 else 0.20
                d = np.array(dirs(s, k), float)
                d /= np.linalg.norm(d)
                low = 0.11 if k < 2 else 0.07
                if z + d[2] * L < low:
                    dz = max(-0.99, min(0.6, (low - z) / L))
                    flat = d[:2] if np.linalg.norm(d[:2]) > 1e-3 else np.array((0.0, -1.0))
                    d = np.array((*(flat / np.linalg.norm(flat) * math.sqrt(1 - dz * dz)), dz))
                z += d[2] * L
                world = vu.aim((0, 0, -1), d)
                P.local[bone] = parent.T @ world
                parent = world

    def pose(name, t, x):
        P = bp.Pose()
        s, TAU = math.sin, bp.TAU
        P.spine, P.head = E(0.05), E(0.03)
        P.hand["l"], P.hand["r"] = v(0.02, -0.04, 0), v(-0.02, -0.04, 0)
        sway = {"l": (0.0, 0.0), "r": (0.0, 0.0)}           # (balanceo adelante, costado) de la cadena colgada
        custom = None
        keys = [0.0, 0.0]                                    # balanceo de las llaves (pitch, roll)
        ph = TAU * t

        def both(dx, dy, dz):
            P.hand["l"], P.hand["r"] = v(dx, dy, dz), v(-dx, dy, dz)

        if name == "idle":
            b = s(ph)
            P.off = v(0.014 * s(ph + 1), 0, -0.025 + 0.018 * b)
            P.chest = E(0.025 * b, 0.03 * s(ph + 2))
            P.head = E(0.04, 0.35 * s(ph) ** 3)
            both(0.03 + 0.02 * b, -0.04, 0.02 * b)
            sway = dict(l=(0.08 * s(ph - 0.5), 0.05 * s(ph)), r=(0.08 * s(ph - 2.0), -0.05 * s(ph + 1)))
            keys = [0.10 * s(ph + 1), 0.08 * s(ph)]
        elif name in ("walk", "run"):
            fast = name == "run"
            amp = 0.33 if fast else 0.24
            for side, off, sx in (("l", 0.0, 1), ("r", 0.5, -1)):
                dy, dz = bp.step(t + off, 0.55 if fast else 0.66, amp, 0.17 if fast else 0.10)
                P.foot[side] = v(0, dy, dz)
                swing = s(ph + off * TAU)
                P.hand[side] = v(sx * 0.03, (0.22 if fast else 0.0) + 0.14 * swing, 0.06)
                sway[side] = ((0.75 if fast else 0.15) + 0.22 * s(ph + off * TAU - 1.0), sx * 0.04)
            P.off = v(0.07 * s(ph), 0, -0.075 + 0.045 * abs(s(ph)))
            P.hips = E(0, 0.09 * s(ph + 0.5), 0.05 * s(ph))
            P.spine = E(0.18 if fast else 0.08)
            P.chest = E(0.06 + 0.03 * s(2 * ph), -0.13 * s(ph + 0.5), -0.05 * s(ph))
            P.head = E(-0.14 if fast else -0.04, 0.09 * s(ph))
            keys = [0.30 * s(2 * ph), 0.20 * s(ph)]
        elif name == "attack_a":  # barrida: las cadenas quedan atrás a la derecha y cruzan todo el frente
            up = arc(x, (0, 0), (0.6, 0.9), (0.82, 1), (0.9, 1), (1.0, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.86, 0), (1.0, 1), (1.18, 1), (1.45, 0))
            after = arc(x, (0, 0), (1.0, 0), (1.2, 1), (1.45, 0))
            P.chest = E(-0.10 * up + 0.18 * go, -0.70 * up + 0.25 * go + 0.45 * after)
            P.hips = E(0, -0.22 * up + 0.12 * go + 0.1 * after)
            P.spine = E(0.05 + 0.10 * go)
            P.hand["r"] = v(-0.02, -0.04, 0) + up * v(-0.12, 0.25, 0.55) + go * v(0.42, -0.62, 0.52) + after * v(0.45, 0.10, -0.1)
            P.hand["l"] = v(0.02, -0.04, 0) + up * v(-0.35, -0.35, 0.40) + go * v(-0.30, -0.55, 0.45) + after * v(0.25, 0.30, -0.15)
            P.off = v(0, 0.05 * up - 0.12 * go, -0.06 * up - 0.14 * go)
            P.foot["l"] = v(0, -0.22 * max(go, after), 0)
            act = arc(x, (0, 0), (0.4, 1), (1.22, 1), (1.45, 0))
            angle = lambda tt: arc(tt, (0, 0), (0.55, -2.3), (0.84, -2.5), (1.0, 0.0), (1.15, 1.55), (1.45, 0))

            def custom(side, k):
                th = angle(x - 0.035 * k) + (0.22 if side == "l" else -0.05)
                flat = heading(th, 0.16 + 0.05 * k - 0.10 * go)
                return flat * act + np.array((0, 0, -1.0)) * (1 - act)
        elif name == "attack_b":  # fosa: las dos cadenas por encima de la cabeza y al piso
            up = arc(x, (0, 0), (0.62, 1), (0.85, 1.04), (1.0, 0), (1.45, 0))
            hit = arc(x, (0, 0), (0.86, 0), (1.01, 1), (1.22, 1), (1.45, 0))
            both(0.02 - 0.18 * up - 0.34 * hit, -0.04 + 0.05 * up - 0.52 * hit, 0.98 * up + 0.10 * hit)
            P.spine = E(0.05 - 0.24 * up + 0.40 * hit)
            P.chest = E(-0.18 * up + 0.30 * hit)
            P.head = E(0.03 - 0.3 * up + 0.2 * hit)
            P.off = v(0, 0.04 * up - 0.10 * hit, 0.02 * up - 0.24 * hit)
            for side, sx in (("l", 1), ("r", -1)):
                P.foot[side] = v(sx * 0.07 * max(up, hit), 0, 0)
            a = lambda tt: arc(tt, (0, math.pi), (0.7, 0.45), (0.85, 0.3), (1.02, 1.75), (1.2, 1.75), (1.45, math.pi))
            keep = arc(x, (0, 0), (0.35, 1), (1.25, 1), (1.45, 0))

            def custom(side, k):
                ang = a(x - 0.028 * k)                # 0 = arriba, pi/2 = adelante, pi = abajo
                sx = 1 if side == "l" else -1
                d = np.array((-sx * 0.05, -math.sin(ang), math.cos(ang)))
                return d * keep + np.array((0, 0, -1.0)) * (1 - keep)
        elif name == "attack_c":  # ariete: agacha el yelmo y carga arrastrando las cadenas
            k_ = arc(x, (0, 0), (0.55, 1), (1.3, 1), (1.45, 0))
            run = max(0.0, x - 0.8) / 0.55
            P.spine, P.chest = E(0.05 + 0.40 * k_), E(0.26 * k_, 0.18 * s(run * 14) * (x > 0.85))
            P.head = E(-0.20 * k_)
            P.off = v(0, -0.10 * k_, -0.18 * k_)
            both(0.02 + 0.10 * k_, -0.04 + 0.34 * k_, 0.20 * k_)
            for side, o in (("l", 0.0), ("r", 0.5)):
                dy, dz = bp.step(run * 1.5 + o, 0.55, 0.32, 0.18) if 0.8 < x < 1.35 else (-0.16 * k_ * (side == "l"), 0.0)
                P.foot[side] = v(0, dy, dz)

            def custom(side, k):
                sx = 1 if side == "l" else -1
                flat = heading(math.pi - sx * 0.25, 0.25 + 0.1 * s(x * 22 + k))
                return flat * k_ + np.array((0, 0, -1.0)) * (1 - k_)
        elif name in ("cast", "cast_big", "summon", "taunt"):  # abre los brazos y las cadenas se levantan solas
            end = dict(cast=1.45, cast_big=1.45, summon=1.5, taunt=1.8)[name]
            k_ = arc(x, (0, 0), (0.72, 1), (0.9, 1), (end - 0.2, 0.8), (end, 0))
            go = arc(x, (0, 0), (0.88, 0), (1.01, 1), (1.2, 0.8), (end, 0))
            big = 1.0 if name in ("cast_big", "taunt") else 0.7
            both(0.02 + 0.16 * k_ * big, -0.04 - 0.18 * go, 0.62 * k_ * big - 0.20 * go)
            P.spine = E(0.05 - 0.22 * k_ + 0.26 * go)
            P.chest = E(-0.18 * k_ + 0.22 * go, 0, 0.02 * s(x * 50) * k_)
            P.head = E(-0.35 * k_ + 0.30 * go, 0.5 * s(x * 8) * k_ * (name == "taunt"))
            P.off = v(0, 0, -0.10 * go)
            keys = [0.5 * s(x * 14) * k_, 0.4 * s(x * 11) * k_]

            def custom(side, k):
                sx = 1 if side == "l" else -1
                wave = 0.30 * s(x * 9 - k * 1.3)
                d = np.array((sx * (0.9 + 0.1 * k), -0.25 * go + 0.25 * wave, -0.35 + 0.42 * k * k_ * big + 0.3 * wave - 0.3 * go * k))
                if name == "taunt":
                    d = np.array((sx * (0.7 + wave), -0.5 * s(x * 10 + (side == "r") * 2), -0.25 + 0.25 * k + wave))
                return d * k_ + np.array((0, 0, -1.0)) * (1 - k_)
        elif name == "hit":
            k_ = arc(t, (0, 0), (0.3, 1), (1, 0))
            P.spine, P.chest = E(0.05 - 0.14 * k_), E(-0.14 * k_, 0.16 * k_)
            P.head = E(0.03 - 0.28 * k_, -0.25 * k_)
            P.off = v(0, 0.09 * k_, -0.04 * k_)
            both(0.02 + 0.10 * k_, -0.04, 0.10 * k_)
            sway = dict(l=(-0.5 * k_, 0.2 * k_), r=(-0.4 * k_, -0.2 * k_))
            keys = [-0.5 * k_, 0.3 * k_]
        elif name == "stagger":
            k_ = arc(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0))
            P.spine, P.chest = E(0.05 + 0.24 * k_, 0, 0.16 * k_ * s(t * 8)), E(0.18 * k_, 0.22 * k_ * s(t * 6))
            P.head = E(0.30 * k_, 0.35 * k_ * s(t * 11))
            P.off = v(0.07 * k_ * s(t * 7), 0.10 * k_, -0.20 * k_)
            both(0.02 + 0.08 * k_, -0.06, 0.16 * k_)
            sway = dict(l=(0.45 * k_ * s(t * 9), 0.3 * k_), r=(-0.45 * k_ * s(t * 9), -0.3 * k_))
            P.foot["r"] = v(0, 0.22 * k_, 0)
        elif name == "block":  # cruza los antebrazos delante de la jaula
            k_ = min(1.0, t * 1.8)
            P.hand["l"] = v(0.02, -0.04, 0) + k_ * v(-0.66, -0.44, 0.34)
            P.hand["r"] = v(-0.02, -0.04, 0) + k_ * v(0.66, -0.36, 0.20)
            P.head = E(0.22 * k_)
            P.off = v(0, 0, -0.14 * k_)
            sway = dict(l=(0.1 * k_, 0), r=(0.1 * k_, 0))
        elif name == "dodge":
            k_ = arc(t, (0, 0), (0.45, 1), (1, 0))
            P.off = v(0, 0.16 * k_, -0.11 * k_)
            P.chest = E(-0.16 * k_)
            P.foot["l"], P.foot["r"] = v(0, 0.14 * k_, 0.07 * k_), v(0, 0.22 * k_, 0.02 * k_)
            sway = dict(l=(-0.7 * k_, 0), r=(-0.7 * k_, 0))
        elif name == "death":  # caen las cadenas, ceden las rodillas y la jaula se va de bruces
            k_ = arc(x, (0, 0), (0.55, 1), (1.7, 1))
            f = arc(x, (0, 0), (0.6, 0), (1.25, 1), (1.36, 0.94), (1.5, 1), (1.7, 1))
            P.off = v(0, -0.12 * f, -0.40 * k_ - 0.18 * f)
            P.hips = E(0.55 * f, 0, 0.12 * f)
            P.spine = E(0.05 + 0.42 * f, 0.12 * f, 0.10 * k_)
            P.chest = E(0.42 * f, 0.15 * f)
            P.head = E(0.55 * k_, 0.45 * f)
            P.hand["l"] = v(0.02 + 0.20 * f, -0.04 - 0.30 * f, 0.34 * f)
            P.hand["r"] = v(-0.02 - 0.26 * f, -0.04 - 0.24 * f, 0.34 * f)
            P.foot["l"], P.foot["r"] = v(0.10 * k_, -0.08 * k_, 0), v(-0.08 * k_, 0.25 * k_, 0)
            keys = [-0.9 * f, 0.5 * f]

            def custom(side, k):
                sx = 1 if side == "l" else -1
                d = np.array((sx * 0.6, -0.8 + 0.3 * k, -0.15))
                return d * f + np.array((0, 0, -1.0)) * (1 - f)
        elif name == "spawn":  # trepa desde abajo tirando de las cadenas
            k_ = arc(x, (0, 0), (1.1, 1), (1.7, 1))
            g = arc(x, (0, 0), (0.7, 0), (1.4, 1), (1.7, 1))
            P.root_off = v(0.015 * s(x * 40) * (1 - k_), 0, -2.6 * (1 - k_))
            P.spine = E(0.05 + 0.45 * (1 - g))
            P.head = E(0.40 * (1 - g))
            both(0.02 + 0.05 * (1 - g), -0.04 - 0.40 * (1 - g), 0.90 * math.sin(math.pi * min(1, x / 1.4)))
            P.off = v(0, 0, -0.22 * (1 - g))

        keyrot = {f"llave{i}": E(keys[0] * (1 - 0.25 * i), 0, keys[1] * (-1) ** i) for i in range(3)}
        P.local = dict(keyrot)
        D, _, _ = bp.solve(rig, P)
        hips = D[rig.ix["hips"]]
        for i in range(3):                                   # las llaves cuelgan a plomo aunque la cadera gire
            P.local[f"llave{i}"] = hips.T @ keyrot[f"llave{i}"]

        def hang(side, k):
            fwd, out = sway[side]
            lag = 1 + 0.45 * k
            return np.array((out * lag, fwd * lag, -1.0))
        chains(P, custom or hang)
        return P
    return pose
