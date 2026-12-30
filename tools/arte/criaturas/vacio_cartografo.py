"""Cartógrafo del fin: sabio delgado de túnica con mapas colgando, cabeza hecha de una esfera armilar que gira, un
compás gigante de bastón y pergaminos que flotan a su alrededor."""
import math

import numpy as np

import bipedo as bp
import core
import fam_util as fu
import sdf
import vacio_util as vu
from bipedo import E, arc, v

J = dict(root=(0, 0, 0), hips=(0, 0, 0.98), spine=(0, 0, 1.10), chest=(0, 0, 1.28), head=(0, -0.01, 1.55))
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperarm.{s}": (x * 0.18, 0, 1.47), f"lowerarm.{s}": (x * 0.33, 0.04, 1.22), f"hand.{s}": (x * 0.40, -0.10, 0.99),
              f"handslot.{s}": (x * 0.41, -0.13, 0.93),
              f"upperleg.{s}": (x * 0.09, 0, 0.94), f"lowerleg.{s}": (x * 0.10, -0.03, 0.52),
              f"foot.{s}": (x * 0.11, 0.02, 0.09), f"toes.{s}": (x * 0.11, -0.14, 0.025)})
ORB = (0.0, -0.02, 1.75)
EXTRA = {f"aro{i}": ("head", ORB, (ORB[0], ORB[1], ORB[2] + 0.12 + 0.02 * i)) for i in range(3)}
EXTRA.update(mapa_f=("hips", (0, -0.17, 1.02), (0, -0.22, 0.55)), mapa_b=("chest", (0, 0.17, 1.40), (0, 0.30, 0.80)),
             mapa_l=("hips", (0.17, 0.0, 1.02), (0.27, 0.0, 0.60)), mapa_r=("hips", (-0.17, 0.0, 1.02), (-0.27, 0.0, 0.60)))
# pergaminos: (ángulo, radio, altura, ancho, caída)
SCROLLS = ((0.95, 0.56, 1.52, 0.20, 0.30), (-1.15, 0.60, 1.66, 0.17, 0.24), (2.35, 0.55, 1.22, 0.19, 0.28), (-2.55, 0.52, 1.40, 0.16, 0.22))
for i in range(len(SCROLLS)):
    EXTRA[f"perg{i}"] = ("chest", (0, 0, 1.30), (0, 0, 1.42))


def build(cid="cartografo_fin"):
    c = core.Creature(cid, tex=1024, emis=4.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.regional, c.apagados = True, ["elite"]
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -0.24, 1.75), (0, 0, 1.1)
    c.mats = vu.mats()
    c.mats["violet"].update(burn_hem=0.022, trim="a88438")
    c.mats["mapa"] = dict(c="c4b28c", c2="7e6846", c2s=8.0, kind="cloth", rough=0.9, cav=0.5, script=("3a1660", 34), burn_hem=0.022,
                          trim="6f5626")
    H = {k: np.array(x, float) for k, x in J.items()}
    orb = np.array(ORB)

    def part(name, bone, tris, mat="obs", voxel=0.0055, noise=((0.0012, 45, 1),), k=0.008, **kw):
        return c.body(name, voxel, tris, mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)

    # ---- la túnica: un solo paño del pecho al piso, con pliegues
    prof = ((1.49, 0.085, 0.075), (1.42, 0.185, 0.115), (1.20, 0.125, 0.105), (1.02, 0.135, 0.115), (0.70, 0.21, 0.19), (0.35, 0.27, 0.26), (0.035, 0.34, 0.33))
    zs = np.array([p[0] for p in prof])[::-1]

    def robe(u, k):
        z = 1.49 - (1.49 - 0.035) * k
        rx = float(np.interp(z, zs, [p[1] for p in prof][::-1]))
        ry = float(np.interp(z, zs, [p[2] for p in prof][::-1]))
        th = u * math.tau
        w = min(1.0, max(0.0, (1.0 - z) * 1.6)) * 0.030 * (math.sin(th * 9) + 0.5 * math.sin(th * 17 + 1))
        return (math.sin(th) * (rx + w), -math.cos(th) * (ry + w), z)

    def robe_w(p, u, k):
        z = p[2]
        if z > 1.30:
            return {"chest": 1.0}
        if z > 1.05:
            f = float((z - 1.05) / 0.25)
            return {"chest": f, "spine": 1 - f}
        if z > 0.90:
            f = float((z - 0.90) / 0.15)
            return {"spine": f, "hips": 1 - f}
        low = float(np.clip((0.90 - z) / 0.6, 0, 1)) * 0.6
        side = float(np.clip(0.5 + p[0] / 0.3, 0, 1))
        return {n: x for n, x in (("hips", 1 - low), ("lowerleg.l", low * side), ("lowerleg.r", low * (1 - side))) if x > 0.002}
    c.sheet(sdf.cloth("tunica", robe, 36, 25, robe_w, "violet", ragged=0.07, seed=5, closed=True))
    under = part("talle", "chest", 420, "violet", 0.0065)
    under.ell((0, 0.0, 1.36), (0.13, 0.085, 0.14))
    belt = part("faja", "hips", 420, "gold", 0.0055)
    belt.torus((0, 0, 1.02), 0.128, 0.022)
    belt.ell((0, -0.14, 1.02), (0.045, 0.022, 0.045))
    gem = part("broche", "hips", 80, "glow", 0.0045, ())
    gem.ell((0, -0.162, 1.02), (0.022, 0.012, 0.022))
    # ---- cuello alto y esclavina de placas
    col = part("cuello", "chest", 620, "obs", 0.0055)
    col.cap((0, 0, 1.44), (0, 0.0, 1.56), 0.040, 0.032)
    for x in (-1, 1):
        col.box((x * 0.15, 0.0, 1.475), (0.095, 0.105, 0.018), (0, x * 24, 0), round_=0.012, chisel=4, seed=2 + x)
        col.cap((x * 0.07, 0.07, 1.47), (x * 0.17, 0.12, 1.70), 0.028, 0.004, squash=(1, 0.45, 1))
    col.cap((0, 0.085, 1.45), (0, 0.15, 1.74), 0.034, 0.004, squash=(1.3, 0.45, 1))
    trim = [(math.sin(a) * 0.205, -math.cos(a) * 0.14, 1.43 - 0.06 * max(0, math.cos(a))) for a in np.linspace(0, math.tau, 29)[:-1]]
    c.sheet(sdf.tube("collar", trim, 0.011, "chest", "gold", seg=5, closed=True))
    pend = part("colgante", "chest", 160, "gold", 0.0045, ())
    pend.torus((0, -0.155, 1.30), 0.040, 0.009, (90, 0, 0))
    pend.cap((0, -0.155, 1.36), (0, -0.155, 1.24), 0.006, 0.006)
    # ---- la cabeza: una esfera armilar; adentro, un astro negro con una pupila de luz
    stem = part("nuca", "head", 140, "gold", 0.0045)
    stem.cap((0, -0.01, 1.54), (0, -0.015, 1.63), 0.022, 0.012)
    stem.ell((0, -0.015, 1.625), (0.038, 0.038, 0.014))
    astro = part("astro", "head", 300, "crack", 0.0045)
    astro.ell(orb, (0.062, 0.062, 0.062))
    ey = part("ojo", "head", 90, "hot", 0.0035, ())
    ey.ell(orb + (0, -0.060, 0), (0.020, 0.012, 0.032))
    for i, (r, th, plane) in enumerate(((0.120, 0.010, "xy"), (0.146, 0.010, "xz"), (0.176, 0.012, "yz"))):
        def pt(a, i=i, r=r, plane=plane):
            ca, sa = math.cos(a) * r, math.sin(a) * r
            return orb + (np.array((ca, sa, 0)) if plane == "xy" else np.array((ca, 0, sa)) if plane == "xz" else np.array((0, ca, sa)))
        c.sheet(sdf.tube(f"armila{i}", [pt(a) for a in np.linspace(0, math.tau, 33)[:-1]], th, f"aro{i}", "gold", seg=5, closed=True))
        for j in range(6):                                              # marcas y cuentas sobre cada aro
            a = j * math.tau / 6 + i * 0.4
            p = pt(a)
            d = (p - orb) / r
            c.sheet(sdf.shard(f"marca{i}_{j}", p - d * 0.008, p + d * (0.045 if j % 3 == 0 else 0.024), 0.012, f"aro{i}",
                              "hot" if j % 3 == 0 else "ivory", seg=4, seed=i * 7 + j))
    # ---- brazos: mangas anchas y manos largas de marfil
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        fu.sleeve(c, f"manga_{s}", [a + (-x * 0.02, 0, 0.0), e, h + (e - h) * 0.16], [0.062, 0.060, 0.105],
                  [f"upperarm.{s}", f"lowerarm.{s}"], "violet", seg=14, n=8, ragged=0.07, seed=3 + x)
        arm = part(f"antebrazo_{s}", f"lowerarm.{s}", 220, "ivory", 0.0055)
        arm.cap(e + (h - e) * 0.45, h, 0.020, 0.016)
        fu.hand(c, f"mano_{s}", f"hand.{s}", h, down=(0, -0.35, -1), side=(0, -1, 0), mat="ivory", tris=370, size=1.15, claw=0.025)
    # ---- el compás: dos patas largas, cuadrante de oro y punta que raya el mundo
    h = H["hand.r"]
    piv = np.array((h[0] - 0.02, -0.14, 1.58))
    foot_a = np.array((h[0] + 0.01, -0.14, 0.04))
    foot_b = np.array((h[0] - 0.27, -0.14, 0.12))
    cp = part("compas", "hand.r", 900, "gold", 0.0055, ((0.0008, 40, 3),), 0.006)
    cp.ell(piv, (0.055, 0.030, 0.055))
    cp.torus(piv + (0, 0, 0.095), 0.038, 0.012, (90, 0, 0))
    cp.cap(piv + (0, 0, 0.03), piv + (0, 0, 0.065), 0.016, 0.016)
    for f in (foot_a, foot_b):
        m = piv + (f - piv) * 0.80
        cp.cap(piv, m, 0.020, 0.018)
        cp.ell(m, (0.030, 0.026, 0.030))
        cp.cap(m, f, 0.020, 0.002, mat="obs")
    quad_ = [piv + (np.array((math.sin(a), 0, -math.cos(a))) * 0.52) for a in np.linspace(math.atan2(foot_b[0] - piv[0], piv[2] - foot_b[2]) - 0.08, 0.10, 16)]
    c.sheet(sdf.tube("cuadrante", quad_, 0.013, "hand.r", "gold", seg=5))
    for j in (2, 5, 8, 11, 14):
        p = quad_[j]
        d = (p - piv) / np.linalg.norm(p - piv)
        c.sheet(sdf.shard(f"grado{j}", p, p + d * 0.05, 0.010, "hand.r", "hot", seg=4, seed=j))
    pg = part("estrella", "hand.r", 120, "glow", 0.0045, ())
    pg.ell(piv + (0, -0.030, 0), (0.026, 0.012, 0.026))
    # ---- mapas colgando: del cinto, a los lados y uno grande a la espalda
    def mapa(tag, bone, top, width, drop, side, out, seed):
        top, side, out = np.array(top, float), np.array(side, float), np.array(out, float)

        def fn(u, k):
            return top + side * (u - 0.5) * width * (1 + 0.25 * k) - (0, 0, drop * k) + out * (0.09 * k + 0.014 * math.sin(u * 8 + seed) * k)
        c.sheet(sdf.cloth(tag, fn, 8, 12, lambda p, u, k: {bone: 1.0}, "mapa", ragged=0.16, seed=seed, holes=0.05))
        c.sheet(sdf.tube(tag + "v", [fn(u, 0) for u in (-0.08, 0.3, 0.7, 1.08)], 0.015, bone, "gold", seg=5))
    mapa("mapa_f", "mapa_f", (0, -0.165, 0.99), 0.17, 0.56, (1, 0, 0), (0, -1.5, 0), 3)
    mapa("mapa_l", "mapa_l", (0.165, 0.02, 0.99), 0.19, 0.46, (0, 1, 0), (1.4, 0, 0), 4)
    mapa("mapa_r", "mapa_r", (-0.165, 0.02, 0.99), 0.19, 0.40, (0, 1, 0), (-1.4, 0, 0), 6)
    mapa("mapa_b", "mapa_b", (0, 0.16, 1.40), 0.34, 0.92, (1, 0, 0), (0, 1.8, 0), 8)
    # ---- pergaminos flotantes
    def scroll(tag, bone, ang, r, z, w, drop, seed, mat="mapa"):
        d = np.array((math.sin(ang), -math.cos(ang), 0))
        side = np.array((-d[1], d[0], 0))
        top = d * r + (0, 0, z + drop / 2)

        def fn(u, k):
            return top + side * (u - 0.5) * w - (0, 0, drop * k) + d * 0.05 * math.sin(k * 4.5 + seed) * (0.4 + k)
        c.sheet(sdf.cloth(tag, fn, 6, 10, lambda p, u, k: {bone: 1.0}, mat, ragged=0.1, seed=seed))
        for k, rr in ((0.0, 0.024), (1.0, 0.017)):
            a, b_ = fn(-0.10, k), fn(1.10, k)
            c.sheet(sdf.tube(f"{tag}r{int(k)}", [a, (a + b_) / 2, b_], rr, bone, "ivory", seg=7),
                    sdf.shard(f"{tag}p{int(k)}a", a, a - side * 0.05, 0.022, bone, "gold", seed=seed),
                    sdf.shard(f"{tag}p{int(k)}b", b_, b_ + side * 0.05, 0.022, bone, "gold", seed=seed + 1))
        mid = fn(0.5, 0.45) + d * 0.012
        c.sheet(sdf.tube(f"{tag}sello", [mid + side * 0.045 * math.cos(a) + np.array((0, 0, 0.045 * math.sin(a))) for a in np.linspace(0, math.tau, 13)[:-1]],
                         0.005, bone, "glow", seg=4, closed=True))
    for i, (ang, r, z, w, drop) in enumerate(SCROLLS):
        scroll(f"pergamino{i}", f"perg{i}", ang, r, z, w, drop, 10 + i)
    # ---- élite: un cuarto aro inclinado y constelación de astillas sobre la cabeza
    halo = [orb + np.array((0.27 * math.cos(a), 0.27 * math.sin(a) * 0.45, 0.27 * math.sin(a) * 0.9)) for a in np.linspace(0, math.tau, 37)[:-1]]
    c.sheet(sdf.tube("elite:orbita", halo, 0.009, "aro1", "glow", seg=4, closed=True))
    for i, a in enumerate(np.linspace(-1.3, 1.3, 5)):
        p = orb + np.array((0.34 * math.sin(a), 0.05, 0.34 * math.cos(a)))
        c.sheet(sdf.shard(f"elite:astro{i}", p - (0, 0, 0.07), p + (math.sin(a) * 0.08, 0, 0.12 * math.cos(a) + 0.03), 0.038, "head", "gold", seg=4, seed=i))

    c.clips = lambda rig: bp.clips(rig, pose_fn(rig), ground=c.ground, apoyar=("death", "walk", "run", "stagger"))
    return c


def pose_fn(rig):
    def pose(name, t, x):
        P = bp.Pose()
        s, TAU = math.sin, bp.TAU
        ph = TAU * t
        P.spine, P.head = E(0.03), E(0.02)
        rest_l, rest_r = v(0.02, -0.06, 0.02), v(-0.03, -0.02, 0.0)
        P.hand["l"], P.hand["r"] = rest_l, rest_r
        comp = E(0.04)                     # orientación del compás respecto del pecho
        spin = [0.0, 0.0, 0.0]             # giro de cada aro
        perg = [0.14 * s(ph + i * 1.7) for i in range(4)]
        lift = [0.035 * s(ph + i * 2.1) for i in range(4)]
        maps = dict(f=0.0, b=0.0, l=0.0, r=0.0)
        if name in ("idle", "walk", "run"):
            spin = [ph, -ph, ph]

        def cast_pose(k, go):
            P.hand["r"] = rest_r + v(0.14, -0.26, 0.42) * k + v(0.04, -0.20, 0.02) * go
            P.hand["l"] = rest_l + v(-0.20, -0.22, 0.36) * k + v(0.02, -0.14, 0.06) * go

        if name == "idle":
            b = s(ph)
            P.off = v(0.008 * s(ph + 1), 0, -0.012 + 0.008 * b)
            P.chest = E(0.02 * b, 0.04 * s(ph + 2))
            P.head = E(0.04 * s(ph - 1), 0.22 * s(ph))
            P.hand["l"] = rest_l + v(0.03 * s(ph), -0.04 - 0.03 * b, 0.10 + 0.04 * s(ph - 0.8))
            maps = dict(f=0.05 * b, b=0.04 * s(ph - 1), l=0.05 * s(ph - 2), r=-0.05 * s(ph - 2))
        elif name in ("walk", "run"):
            fast = name == "run"
            amp = 0.30 if fast else 0.19
            for side, off in (("l", 0.0), ("r", 0.5)):
                dy, dz = bp.step(t + off, 0.45 if fast else 0.64, amp, 0.13 if fast else 0.07)
                P.foot[side] = v(0, dy, dz)
            P.off = v(0.02 * s(ph), 0, -0.04 + 0.03 * abs(s(ph)))
            P.spine = E(0.20 if fast else 0.07)
            P.chest = E(0.08 if fast else 0.02, -0.08 * s(ph))
            P.head = E(-0.18 if fast else -0.04)
            P.hand["l"] = rest_l + v(0.03, (0.20 if fast else 0.0) + 0.12 * s(ph), 0.08)
            P.hand["r"] = rest_r + (v(0.0, 0.05, 0.28) if fast else v(0, -0.10 * s(ph), 0.05 + 0.05 * abs(s(ph))))
            comp = E(1.15) if fast else E(0.04 + 0.16 * s(ph))
            trail = 0.75 if fast else 0.22
            maps = dict(f=-0.10 - 0.3 * abs(s(ph)), b=trail + 0.10 * s(2 * ph), l=0.2 * trail + 0.08 * s(ph), r=-0.2 * trail + 0.08 * s(ph))
            perg = [0.10 * s(ph + i) - (0.25 if fast else 0.0) * math.sin(SCROLLS[i][0]) for i in range(4)]
        elif name == "cast":  # alinea los aros y dispara el horizonte con la punta del compás
            k = arc(x, (0, 0), (0.7, 1), (1.15, 1), (1.45, 0))
            go = arc(x, (0, 0), (0.86, 0), (1.0, 1), (1.18, 0.8), (1.45, 0))
            back = arc(x, (0, 0), (0.7, 1), (0.86, 1), (1.0, 0), (1.45, 0))
            cast_pose(k, go)
            comp = E(0.04 + 1.48 * k)
            P.chest = E(-0.10 * back + 0.18 * go, -0.30 * back + 0.22 * go)
            P.hips = E(0, -0.12 * back + 0.10 * go)
            P.off = v(0, 0.06 * back - 0.12 * go, -0.04 * k)
            P.foot["l"] = v(0, -0.18 * k, 0)
            P.head = E(0.10 * go)
            w = arc(x, (0, 0), (0.95, 1), (1.45, 1))
            spin = [TAU * 2 * w, -TAU * 2 * w, TAU * 1 * w]
            perg = [0.9 * back * (1 if i % 2 else -1) - 0.3 * go for i in range(4)]
            maps = dict(f=-0.2 * go, b=0.35 * go, l=0.15 * go, r=-0.15 * go)
        elif name == "cast_big":  # levanta el compás, lo clava y traza: el plano se rompe
            up = arc(x, (0, 0), (0.7, 1), (0.88, 1), (1.0, 0), (1.45, 0))
            plant = arc(x, (0, 0), (0.88, 0), (1.0, 1), (1.22, 1), (1.45, 0))
            P.hand["r"] = rest_r + v(0.16, -0.14, 0.82) * up + v(0.16, -0.40, 0.14) * plant
            P.hand["l"] = rest_l + v(0.22, -0.08, 0.62) * up + v(0.24, -0.20, 0.30) * plant
            comp = E(-0.45 * up + 0.12 * plant, 0, 0)
            P.spine = E(0.03 - 0.16 * up + 0.22 * plant)
            P.chest = E(-0.14 * up + 0.16 * plant)
            P.head = E(-0.30 * up + 0.22 * plant)
            P.off = v(0, -0.04 * plant, -0.05 * plant)
            w = arc(x, (0, 0), (1.45, 1))
            spin = [TAU * 4 * w, -TAU * 3 * w, TAU * 2 * w]
            perg = [TAU * arc(x, (0, 0), (1.0, 0.6), (1.45, 1)) for i in range(4)]
            lift = [0.28 * up - 0.10 * plant for i in range(4)]
            maps = dict(f=-0.5 * plant, b=0.8 * plant + 0.2 * up, l=0.6 * plant, r=-0.6 * plant)
        elif name == "attack_a":  # estocada con la punta del compás
            back = arc(x, (0, 0), (0.7, 1), (0.88, 1), (1.0, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.88, 0), (1.0, 1), (1.18, 1), (1.45, 0))
            P.hand["r"] = rest_r + v(-0.02, 0.20, 0.34) * back + v(0.16, -0.46, 0.44) * go
            comp = E(0.04 + 1.6 * max(back, go))
            P.chest = E(0.12 * go, -0.45 * back + 0.35 * go)
            P.off = v(0, 0.06 * back - 0.18 * go, -0.05 * max(back, go))
            P.foot["l"] = v(0, -0.22 * go, 0)
            maps = dict(f=-0.2 * go, b=0.4 * go, l=0.1 * go, r=-0.1 * go)
        elif name in ("attack_b", "attack_c"):  # barre un arco con el compás
            back = arc(x, (0, 0), (0.7, 1), (0.86, 1), (1.0, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.86, 0), (1.03, 1), (1.2, 1), (1.45, 0))
            sgn = 1 if name == "attack_b" else -1
            P.hand["r"] = rest_r + v(-0.14, 0.04, 0.52) * back + v(0.42, -0.34, 0.36) * go
            comp = E(1.35 * max(back, go), sgn * (-1.3 * back + 1.1 * go))
            P.chest = E(0.10 * go, sgn * (-0.55 * back + 0.60 * go))
            P.hips = E(0, sgn * (-0.15 * back + 0.15 * go))
            P.off = v(0, -0.10 * go, -0.06 * go)
            spin = [TAU * arc(x, (0, 0), (1.45, 1))] * 3
        elif name in ("summon", "taunt"):
            end = 1.5 if name == "summon" else 1.8
            k = arc(x, (0, 0), (0.45, 1), (end - 0.4, 1), (end, 0))
            P.hand["l"] = rest_l + v(0.06, -0.20, 0.66) * k
            P.hand["r"] = rest_r + v(0.0, -0.06, 0.20) * k
            P.head = E(-0.30 * k, 0.35 * s(x * 7) * k * (name == "taunt"))
            P.chest = E(-0.12 * k)
            comp = E(0.04, 0, 0.30 * s(x * 9) * k)
            w = arc(x, (0, 0), (end, 1))
            spin = [TAU * 3 * w, -TAU * 2 * w, TAU * 3 * w]
            perg = [TAU * arc(x, (0, 0), (end, 1)) for i in range(4)]
            lift = [0.16 * k * (1 + 0.3 * s(x * 8 + i)) for i in range(4)]
        elif name == "block":
            k = min(1.0, t * 2.2)
            P.hand["r"] = rest_r + v(0.30, -0.28, 0.46) * k
            P.hand["l"] = rest_l + v(-0.26, -0.26, 0.38) * k
            comp = E(0.0, 0, -0.45 * k)
            P.off = v(0, 0.02 * k, -0.07 * k)
            perg = [(-SCROLLS[i][0] + (0.5 if i % 2 else -0.5) * (1 + i // 2 * 0.6)) * k for i in range(4)]
            spin = [1.57 * k, 1.57 * k, 0]
        elif name == "hit":
            k = arc(t, (0, 0), (0.3, 1), (1, 0))
            P.spine, P.chest = E(0.03 - 0.18 * k), E(-0.14 * k, 0.22 * k)
            P.head = E(-0.35 * k, -0.3 * k)
            P.off = v(0, 0.08 * k, -0.04 * k)
            P.hand["l"] = rest_l + v(0.14, 0.08, 0.18) * k
            spin = [1.2 * k, -1.5 * k, 0.9 * k]
            perg = [0.5 * k * (-1) ** i for i in range(4)]
            maps = dict(f=-0.3 * k, b=-0.2 * k, l=0.25 * k, r=-0.25 * k)
        elif name == "stagger":
            k = arc(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0))
            P.spine, P.chest = E(0.03 + 0.20 * k, 0, 0.14 * k * s(t * 8)), E(0.18 * k, 0.2 * k * s(t * 6))
            P.head = E(0.35 * k, 0.4 * k * s(t * 11), 0.3 * k * s(t * 9))
            P.off = v(0.06 * k * s(t * 7), 0.09 * k, -0.13 * k)
            P.hand["l"] = rest_l + v(0.14, -0.05, 0.14) * k
            spin = [2.5 * k * s(t * 9), 2.0 * k * s(t * 13), 1.8 * k * s(t * 7)]
            lift = [-0.18 * k for i in range(4)]
            P.foot["r"] = v(0, 0.16 * k, 0)
        elif name == "dodge":
            k = arc(t, (0, 0), (0.45, 1), (1, 0))
            P.off = v(0, 0.16 * k, -0.09 * k)
            P.chest = E(-0.16 * k, 0.5 * k)
            P.foot["l"], P.foot["r"] = v(0, 0.14 * k, 0.09 * k), v(0, 0.22 * k, 0.04 * k)
            perg = [2.0 * k for i in range(4)]
            maps = dict(f=-0.5 * k, b=-0.2 * k, l=0.3 * k, r=-0.3 * k)
        elif name == "death":  # los aros se salen de eje, los pergaminos caen y se va de rodillas
            k = arc(x, (0, 0), (0.55, 1), (1.7, 1))
            f = arc(x, (0, 0), (0.55, 0), (1.25, 1), (1.36, 0.94), (1.5, 1), (1.7, 1))
            P.off = v(0.04 * f, -0.06 * f, -0.46 * k - 0.30 * f)
            P.hips = E(0.55 * f, 0, 0.55 * f)
            P.spine = E(0.03 + 0.45 * f, 0.2 * f, 0.25 * f)
            P.chest = E(0.40 * f, 0.2 * f, 0.2 * f)
            P.head = E(0.5 * k, 0.4 * f, 0.5 * f)
            P.hand["l"] = rest_l + v(0.22, -0.26, 0.30) * f
            P.hand["r"] = rest_r + v(-0.22, -0.22, 0.34) * f
            P.foot["l"], P.foot["r"] = v(0.08 * k, -0.06 * k, 0), v(-0.06 * k, 0.24 * k, 0)
            comp = E(1.2 * f, 0, -1.2 * f)
            spin = [1.2 * f, 1.9 * f, 0.6 * f]
            lift = [-(SCROLLS[i][2] - 0.55) * f for i in range(4)]
            maps = dict(f=-0.9 * f, b=0.9 * f, l=0.9 * f, r=-0.3 * f)
        elif name == "spawn":  # brota del suelo y los aros se arman
            k = arc(x, (0, 0), (1.05, 1), (1.7, 1))
            g = arc(x, (0, 0), (0.8, 0), (1.5, 1), (1.7, 1))
            P.root_off = v(0.012 * s(x * 40) * (1 - k), 0, -2.1 * (1 - k))
            P.spine = E(0.03 + 0.30 * (1 - g))
            P.head = E(0.5 * (1 - g))
            P.hand["l"] = rest_l + v(-0.16, -0.10, 0.20) * (1 - g)
            spin = [TAU * 3 * g, -TAU * 2 * g, TAU * 2 * g]
            perg = [3.0 * (1 - g) * (-1) ** i for i in range(4)]
            lift = [-0.45 * (1 - g) for i in range(4)]

        P.aim["r"] = comp
        P.local = dict(aro0=E(spin[0]), aro1=E(0, spin[1]), aro2=E(0, 0, spin[2]),
                       mapa_f=E(maps["f"]), mapa_b=E(maps["b"]), mapa_l=E(0, 0, -maps["l"]), mapa_r=E(0, 0, -maps["r"]))
        # pergaminos: giran alrededor del cuerpo; el alto se logra inclinando hacia el lado donde están
        for i, (ang, r, z, w, drop) in enumerate(SCROLLS):
            d = np.array((math.sin(ang), -math.cos(ang), 0))
            tip = math.atan2(z - 1.30, r)
            new = max(-1.2, min(1.2, math.atan2(z + lift[i] - 1.30, r)))
            axis = np.cross(d, (0, 0, 1.0))
            P.local[f"perg{i}"] = E(0, perg[i]) @ vu.aim((d * math.cos(tip) + (0, 0, math.sin(tip))), (d * math.cos(new) + (0, 0, math.sin(new))))
        return P
    return pose
