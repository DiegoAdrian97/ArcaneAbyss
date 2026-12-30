"""Mano errante: mano gigante de marfil agrietado que camina sobre los dedos, con un ojo en el dorso y una guadaña de
sombra articulada que sale del muñón y se arquea por encima como la cola de un alacrán."""
import math

import numpy as np

import core
import sdf
import vacio_util as vu
from bipedo import E, v
from vacio_util import TAU, x_

# dedo: (ángulo desde el frente, radio de base, de nudillo, de falange, de punta, altura del nudillo, z de la falange, grosor)
FINGERS = dict(f1=(78, 0.19, 0.42, 0.55, 0.57, 0.77, 0.32, 0.052),   # meñique
               f2=(33, 0.23, 0.53, 0.71, 0.73, 0.90, 0.39, 0.062),
               f3=(-9, 0.24, 0.57, 0.78, 0.81, 0.97, 0.42, 0.066),
               f4=(-55, 0.22, 0.53, 0.70, 0.72, 0.88, 0.38, 0.064),
               f5=(-128, 0.18, 0.40, 0.56, 0.60, 0.64, 0.28, 0.078))  # pulgar
ARM = ((0.03, 0.40, 0.76), (0.07, 0.58, 0.95), (0.05, 0.47, 1.16), (0.01, 0.18, 1.23))


def radial(a):
    return np.array((math.sin(math.radians(a)), -math.cos(math.radians(a)), 0.0))


B = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.14, 0.60), (0, 0.02, 0.62)),
    "chest": ("hips", (0, 0.02, 0.62), (0, -0.20, 0.64)),
    "head": ("chest", (0, -0.10, 0.70), (0, -0.20, 0.82)),
    "parpado": ("head", (0, -0.06, 0.82), (0, -0.20, 0.87)),
    "munon": ("hips", (0, 0.20, 0.64), ARM[0]),
    "s1": ("munon", ARM[0], ARM[1]),
    "s2": ("s1", ARM[1], ARM[2]),
    "s3": ("s2", ARM[2], ARM[3]),
    "hoja": ("s3", ARM[3], (0.0, -0.45, 1.07)),
}
PTS = {}
for n, (ang, rb, r1, r2, rt, z1, z2, th) in FINGERS.items():
    d = radial(ang)
    PTS[n] = [d * rb + (0, 0.02, 0.62), d * r1 + (0, 0.02, z1), d * r2 + (0, 0.02, z2), d * rt + (0, 0.02, 0.035)]
    B[n + "a"] = ("chest", tuple(PTS[n][0]), tuple(PTS[n][1]))
    B[n + "b"] = (n + "a", tuple(PTS[n][1]), tuple(PTS[n][2]))
    B[n + "c"] = (n + "b", tuple(PTS[n][2]), tuple(PTS[n][3]))


def build(cid="mano_errante"):
    c = core.Creature(cid, tex=1024, emis=5.0)
    c.propio, c.outward, c.ligero = True, True, True
    c.regional, c.apagados = True, ["elite"]
    c.bones = B
    c.hands = ("hoja", "f4c")
    c.mouth, c.centre = (0, -0.34, 0.90), (0, 0, 0.65)
    c.mats = vu.mats()
    c.mats["marfil"] = dict(c.mats["ivory"], crack_glow=(vu.GLOW, 5.0, 0.032, -0.14))

    # ---- palma: maciza, con los tendones marcados en el dorso
    p = c.body("palma", 0.0072, 1650, "marfil", bone="chest", k=0.045, blend=0.04, noise=((0.004, 22, 2), (0.008, 8, 3)))
    p.ell((0, 0.02, 0.63), (0.25, 0.26, 0.13), (6, 0, 0))
    p.ell((-0.07, 0.10, 0.60), (0.15, 0.14, 0.11))
    for n in FINGERS:
        base = PTS[n][0]
        p.cap((0, 0.10, 0.72), base + (0, 0, 0.055), 0.028, 0.050, k=0.02)
    p.ell((0, -0.13, 0.75), (0.135, 0.11, 0.095), (-30, 0, 0), sub=True, k=0.015, mat="dark")
    p.ell((0, 0.0, 0.50), (0.12, 0.13, 0.05), sub=True, k=0.02, mat="dark")
    # ---- el ojo: globo hundido, iris que arde y párpado de obsidiana
    eye = vu.rigid(c, "ojo", "head", 500, "ivory", 0.005, 0.003, ())
    eye.ell((0, -0.115, 0.745), (0.098, 0.088, 0.085))
    iris = vu.rigid(c, "iris", "head", 260, "glow", 0.004, 0.002, ())
    d = np.array((0, -0.80, 0.60))
    iris.ell(np.array((0, -0.115, 0.745)) + d * 0.078, (0.050, 0.030, 0.050), (-37, 0, 0))
    pup = vu.rigid(c, "pupila", "head", 80, "dark", 0.0035, 0.001, ())
    pup.ell(np.array((0, -0.115, 0.745)) + d * 0.108, (0.010, 0.008, 0.040), (-37, 0, 0))
    lid = vu.rigid(c, "parpado", "parpado", 420, "obs", 0.0055, 0.006, (), sharp=40)
    lid.ell((0, -0.105, 0.775), (0.135, 0.125, 0.092), (-22, 0, 0))
    lid.ell((0, -0.115, 0.735), (0.114, 0.108, 0.095), (-22, 0, 0), sub=True, k=0.004)
    lid.box((0, -0.19, 0.68), (0.18, 0.14, 0.095), (-30, 0, 0), sub=True, k=0.006)
    for x in (-0.07, 0.0, 0.07):
        lid.cap((x, -0.10, 0.855), (x * 1.6, -0.03, 0.935 - abs(x) * 0.3), 0.018, 0.002, mat="gold")
    ring = [(0.128 * math.cos(a), -0.135 + 0.072 * math.sin(a), 0.742 - 0.058 * math.sin(a)) for a in np.linspace(0, math.tau, 25)[:-1]]
    c.sheet(sdf.tube("cerco", ring, 0.014, "head", "gold", seg=5, closed=True))
    # ---- cinco dedos de tres falanges, con uñas de obsidiana y aros de oro
    for n, (ang, rb, r1, r2, rt, z1, z2, th) in FINGERS.items():
        a, b_, cc, t = PTS[n]
        for bone, p0, p1, r0, rr, tris in ((n + "a", a, b_, th * 1.12, th * 0.82, 305), (n + "b", b_, cc, th * 0.85, th * 0.62, 250)):
            s = vu.rigid(c, bone, bone, tris, "marfil", 0.0062, 0.016, ((0.0025, 35, 4),))
            u = (p1 - p0) / np.linalg.norm(p1 - p0)
            s.cap(p0 + u * 0.020, p1 - u * 0.020, r0 * 0.74, rr * 0.72)
            s.ell(p0 + u * 0.022, (r0, r0, r0 * 0.95))
            s.ell(p1 - u * 0.022, (rr, rr, rr * 0.95))
        tip = vu.rigid(c, n + "c", n + "c", 260, "ivory", 0.0055, 0.008, ((0.002, 35, 4),))
        u = (t - cc) / np.linalg.norm(t - cc)
        tip.ell(cc + u * 0.015, (th * 0.66, th * 0.66, th * 0.66))
        tip.cap(cc + u * 0.02, cc + (t - cc) * 0.62, th * 0.55, th * 0.40)
        tip.cap(cc + (t - cc) * 0.55, t, th * 0.46, 0.004, mat="obs", k=0.004)
        mid = a + (b_ - a) * 0.55
        c.sheet(sdf.tube(f"aro_{n}", ring_around(mid, b_ - a, th * 0.93), 0.010, n + "a", "gold", seg=4, closed=True))
    # ---- muñón de la muñeca: cortado, con un brazal de oro
    m = vu.rigid(c, "munon", "munon", 650, "marfil", 0.0065, 0.02, ((0.006, 24, 5),))
    m.cap((0, 0.18, 0.64), (0.02, 0.37, 0.745), 0.135, 0.115)
    m.ell((0.035, 0.45, 0.79), (0.085, 0.085, 0.085), sub=True, k=0.012, mat="dark")
    m.ell((0.02, 0.37, 0.75), (0.055, 0.05, 0.055), mat="glow", k=0.006)
    c.sheet(sdf.tube("brazal", ring_around(np.array((0.008, 0.28, 0.695)), np.array((0.02, 0.19, 0.105)), 0.135), 0.024, "munon", "gold", seg=6, closed=True),
            sdf.tube("brazal2", ring_around(np.array((0.016, 0.34, 0.73)), np.array((0.02, 0.19, 0.105)), 0.126), 0.012, "munon", "gold", seg=4, closed=True))
    for i, a in enumerate(np.linspace(0, math.tau, 8)[:-1]):          # esquirlas de hueso roto en el borde
        base = np.array((0.02 + 0.09 * math.sin(a), 0.36 - 0.035 * math.cos(a), 0.74 + 0.085 * math.cos(a)))
        c.sheet(sdf.shard(f"rotura{i}", base, base + (0.03 * math.sin(a), 0.08 + 0.02 * (i % 3), 0.04 + 0.02 * math.cos(a)), 0.022, "munon", "ivory", seg=4, seed=i))
    # ---- brazo de sombra: tres tramos que flotan separados, y la hoja
    for i, bone in enumerate(("s1", "s2", "s3")):
        p0, p1 = np.array(ARM[i]), np.array(ARM[i + 1])
        u = (p1 - p0) / np.linalg.norm(p1 - p0)
        s = vu.rigid(c, f"sombra{i}", bone, 320, "shade", 0.006, 0.012, ((0.006, 28, 6),))
        s.cap(p0 + u * 0.05, p1 - u * 0.05, 0.048 - i * 0.004, 0.030 - i * 0.002)
        s.ell((p0 + p1) / 2, (0.055 - i * 0.006, 0.055 - i * 0.006, 0.055 - i * 0.006))
        j = vu.rigid(c, f"nudo{i}", bone, 110, "glow", 0.005, 0.002, ((0.004, 45, 7),))
        j.ell(p0 + u * 0.005, (0.030, 0.030, 0.030))
        c.sheet(sdf.shard(f"humo{i}", (p0 + p1) / 2, (p0 + p1) / 2 + (0, 0.11, 0.05 + 0.03 * i), 0.032, bone, "shade", seg=4, seed=i))
    bl = vu.rigid(c, "guadana", "hoja", 900, "obs", 0.0055, 0.008, (), sharp=35)
    pts = [np.array(q, float) for q in ((0.0, 0.19, 1.23), (0, -0.10, 1.32), (0, -0.40, 1.24), (0, -0.62, 1.01), (0, -0.70, 0.74))]
    rad = [0.045, 0.098, 0.090, 0.058, 0.003]
    bl.limb(pts, rad, squash=(0.20, 1, 1))
    bl.ell(pts[0], (0.055, 0.06, 0.055), mat="gold")
    bl.cap(pts[0] + (0, 0, 0.02), pts[0] + (0, 0.15, 0.10), 0.030, 0.002)
    for i in range(1, 4):
        a, b_ = pts[i], pts[i + 1]
        off = np.array((0, 0.035, -0.070)) * (rad[i] / 0.09)
        off2 = np.array((0, 0.035, -0.070)) * (rad[i + 1] / 0.09)
        bl.limb([a + off, b_ + off2], [0.018, 0.015], squash=(0.45, 1, 1), mat="hot", k=0.002)
    # ---- élite: púas de oro en los nudillos y segunda hoja
    for n in FINGERS:
        b_ = PTS[n][1]
        c.sheet(sdf.shard(f"elite:pua_{n}", b_, b_ + radial(FINGERS[n][0]) * 0.08 + (0, 0, 0.17), 0.034, n + "a", "gold", seg=5, seed=3))
    sp = vu.rigid(c, "elite:hoja2", "hoja", 450, "obs", 0.0055, 0.006, (), sharp=35)
    sp.limb([(0, 0.17, 1.25), (0, 0.42, 1.42), (0, 0.66, 1.39), (0, 0.80, 1.21)], [0.06, 0.07, 0.042, 0.002], squash=(0.2, 1, 1))

    c.clips = lambda rig: vu.clips(rig, pose_fn(rig), ground=c.ground, apoyar=("death", "idle", "walk"), hundir=("spawn",))
    return c


def ring_around(centre, axis, r, n=12):
    a = np.array(axis, float) / np.linalg.norm(axis)
    u = np.cross(a, (0.2, 0.3, 0.9))
    u /= np.linalg.norm(u)
    w = np.cross(a, u)
    return [centre + (u * math.cos(t) + w * math.sin(t)) * r for t in np.linspace(0, math.tau, n + 1)[:-1]]


def pose_fn(rig):
    hd = lambda n: rig.head[rig.ix[n]]
    ORDER = dict(f1=0.0, f3=0.2, f5=0.4, f2=0.6, f4=0.8)

    def pose(name, t, x):
        P = vu.Pose()
        s = math.sin
        body = v(0, 0, 0)
        tilt, yaw, roll = 0.0, 0.0, 0.0                 # palma
        foot = {n: v(0, 0, 0) for n in FINGERS}         # corrimiento de la falange
        curl = {n: 0.0 for n in FINGERS}                # >0 mete la punta hacia adentro
        arm = [E(0), E(0), E(0), E(0)]                  # s1, s2, s3, hoja
        lid, eye_y, eye_p = 0.0, 0.0, 0.0

        def fist(k, lift=0.0):
            for n, f in FINGERS.items():
                inward = -radial(f[0])
                foot[n] = foot[n] + inward * (0.40 * k) * (f[3] / 0.7) + v(0, 0, lift * k)
                curl[n] = curl[n] + 1.5 * k

        if name == "idle":
            b = s(TAU * t)
            body = v(0.01 * s(TAU * t + 1), 0, -0.015 + 0.025 * b)
            tilt = 0.03 * s(TAU * t - 0.6)
            tap = max(0.0, s(TAU * 4 * t)) * (t < 0.5)
            foot["f4"] = v(0, 0, 0.14 * tap)
            arm = [E(0, 0.14 * s(TAU * t)), E(0.06 * s(TAU * t - 0.7), 0.10 * s(TAU * t - 1.0)),
                   E(0.08 * s(TAU * t - 1.4)), E(0.14 * s(TAU * t - 2.1), 0.12 * s(TAU * t))]
            eye_y = 0.5 * s(TAU * t) ** 3
            lid = max(0.0, s(TAU * t + 2.2)) ** 24
        elif name in ("walk", "run"):
            fast = name == "run"
            amp, lift, duty = (0.24, 0.24, 0.45) if fast else (0.15, 0.15, 0.66)
            for n, ph in ORDER.items():
                dy, dz = vu.step(t + ph, duty, amp, lift)
                foot[n] = v(0, dy, dz)
            body = v(0.03 * s(TAU * t), 0, (-0.05 if fast else -0.02) + 0.035 * s(TAU * 2 * t))
            tilt = (0.16 if fast else 0.04) + 0.03 * s(TAU * 2 * t)
            yaw, roll = 0.07 * s(TAU * t), 0.07 * s(TAU * t + 1.2)
            arm = [E(0.15 if fast else 0, -0.16 * s(TAU * t)), E(0.25 if fast else 0.05 * s(TAU * 2 * t), -0.12 * s(TAU * t - 0.6)),
                   E(0.08 * s(TAU * 2 * t - 1)), E(0.14 * s(TAU * 2 * t - 2))]
        elif name == "attack_a":  # guadañazo: carga atrás a la derecha y barre de lado a lado
            back = x_(x, (0, 0), (0.6, 0.9), (0.82, 1), (0.9, 1), (1.0, 0), (1.45, 0))
            sweep = x_(x, (0, 0), (1.0, 0), (1.16, 1), (1.45, 0))
            low = max(back, x_(x, (0, 0), (0.86, 0), (0.96, 1), (1.2, 1), (1.45, 0)))
            swing = -1.9 * back + 1.7 * sweep
            body = v(0.06 * back - 0.08 * sweep, 0.10 * back - 0.20 * sweep, -0.12 * low)
            yaw = -0.35 * back + 0.45 * sweep
            tilt = -0.10 * back + 0.22 * low
            arm = [E(0.35 * low, swing * 0.62), E(0.40 * low, swing * 0.18), E(0.15 * low, swing * 0.12),
                   E(0.10 * low, swing * 0.10, 1.35 * low)]
            foot["f3"] = v(0, -0.14 * low, 0)
            foot["f2"] = v(0.08 * low, -0.05, 0)
            eye_y = swing * 0.25
        elif name == "attack_b":  # se empina y clava la guadaña desde arriba
            up = x_(x, (0, 0), (0.7, 1), (0.86, 1), (1.0, 0), (1.45, 0))
            hit = x_(x, (0, 0), (0.88, 0), (1.0, 1), (1.2, 1), (1.45, 0))
            body = v(0, 0.10 * up - 0.18 * hit, 0.05 * up - 0.14 * hit)
            tilt = -0.45 * up + 0.35 * hit
            arm = [E(-0.25 * up + 0.65 * hit), E(-0.25 * up + 0.40 * hit), E(-0.20 * up + 0.22 * hit), E(-0.30 * up + 0.15 * hit)]
            for n in ("f3", "f4"):
                foot[n] = v(0, -0.05 * up, 0.42 * up)
            eye_p = -0.3 * up
        elif name == "attack_c":  # capirotazo del índice y del medio
            back = x_(x, (0, 0), (0.75, 1), (0.9, 1), (1.0, 0), (1.45, 0))
            go = x_(x, (0, 0), (0.9, 0), (1.0, 1), (1.18, 1), (1.45, 0))
            body = v(0, 0.14 * back - 0.22 * go, -0.08 * max(back, go))
            tilt = -0.2 * back + 0.15 * go
            for n in ("f3", "f4"):
                foot[n] = v(0, 0.40 * back - 0.30 * go, 0.34 * back + 0.20 * go)
                curl[n] = 1.3 * back - 0.6 * go
            arm = [E(0.2 * go), E(0.2 * go), E(-0.2 * back), E(-0.3 * back + 0.2 * go)]
        elif name in ("cast", "cast_big", "summon", "taunt"):  # se para y muestra el ojo
            end = dict(cast=1.45, cast_big=1.45, summon=1.5, taunt=1.8)[name]
            k = x_(x, (0, 0), (0.7, 1), (1.15, 1), (end, 0))
            go = x_(x, (0, 0), (0.88, 0), (1.0, 1), (1.2, 0.7), (end, 0))
            big = 1.0 if name != "cast" else 0.7
            body = v(0, 0.06 * k - 0.10 * go, 0.14 * k * big)
            tilt = -0.55 * k * big + 0.25 * go
            for n in ("f3", "f4"):
                foot[n] = v(0, 0.0, (0.55 if name != "taunt" else 0.30 + 0.25 * max(0, s(x * 14 + (n == "f4") * 3))) * k * big)
                curl[n] = -0.4 * k
            foot["f2"] = v(0.10 * k, 0, 0)
            arm = [E(-0.15 * k), E(-0.2 * k), E(-0.2 * k + 0.3 * go), E(-0.5 * k + 0.9 * go, 0.3 * s(x * 30) * k)]
            lid = -0.6 * k
        elif name == "hit":
            k = x_(t, (0, 0), (0.3, 1), (1, 0))
            body = v(0.03 * k, 0.14 * k, -0.08 * k)
            tilt, roll, yaw = -0.22 * k, 0.16 * k, 0.15 * k
            foot["f3"], foot["f4"] = v(0, 0.06 * k, 0.16 * k), v(0, 0.06 * k, 0.10 * k)
            arm = [E(-0.2 * k, 0.3 * k), E(-0.15 * k), E(0.2 * k), E(0.4 * k)]
            lid = k
        elif name == "stagger":
            k = x_(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0))
            body = v(0.11 * k * s(t * 8), 0.09 * k, -0.20 * k)
            roll, tilt = 0.30 * k * s(t * 9), 0.15 * k
            for i, n in enumerate(FINGERS):
                foot[n] = radial(FINGERS[n][0]) * 0.07 * k + v(0, 0, 0.09 * k * max(0, s(t * 17 + i * 2)))
            arm = [E(0.5 * k, 0.5 * k * s(t * 7)), E(0.4 * k), E(0.4 * k * s(t * 11)), E(0.5 * k)]
            eye_y, lid = 0.7 * k * s(t * 19), 0.5 * k
        elif name == "block":  # se agacha y cierra los dedos delante, la hoja cubre
            k = min(1.0, t * 2.2)
            body = v(0, 0.05 * k, -0.24 * k)
            for n in ("f2", "f3", "f4"):
                foot[n] = v(-radial(FINGERS[n][0])[0] * 0.16 * k, 0.14 * k, 0.34 * k)
                curl[n] = -0.2 * k
            arm = [E(0.35 * k), E(0.35 * k), E(0.2 * k), E(0.1 * k, 0, 1.0 * k)]
            lid = 0.7 * k
        elif name == "dodge":  # se cierra en puño
            k = x_(t, (0, 0), (0.45, 1), (0.62, 1), (1, 0))
            body = v(0, 0.04 * k, -0.34 * k)
            fist(k)
            tilt = 0.12 * k
            arm = [E(0.55 * k), E(0.75 * k), E(0.7 * k), E(0.55 * k)]
            lid = k
        elif name == "death":  # se abre, se desploma y los dedos se van crispando
            k = x_(x, (0, 0), (0.35, 1), (0.6, 0), (1.7, 0))
            f = x_(x, (0, 0), (0.45, 0), (1.05, 1), (1.18, 0.93), (1.3, 1), (1.7, 1))
            g = x_(x, (0, 0), (1.2, 0), (1.7, 1))
            body = v(0, 0, 0.14 * k - 0.40 * f)
            tilt, roll = -0.25 * k + 0.10 * f, 0.24 * f
            for n, fg in FINGERS.items():
                foot[n] = radial(fg[0]) * (0.12 * f - 0.17 * g) + v(0, 0, 0.05 * g)
                curl[n] = -0.25 * f + 0.8 * g
            arm = [E(-0.3 * k + 0.85 * f, 0.5 * f), E(0.75 * f, 0.3 * f), E(0.55 * f), E(-0.2 * k + 0.35 * f, 0, 1.45 * f)]
            lid = f
        elif name == "spawn":  # sale de la tierra hecha un puño y se abre dedo por dedo
            k = x_(x, (0, 0), (0.9, 1), (1.7, 1))
            P.off["root"] = v(0.015 * s(x * 40) * (1 - k), 0, -1.6 * (1 - k))
            for i, (n, fg) in enumerate(FINGERS.items()):
                g = x_(x, (0, 0), (0.65 + i * 0.1, 0), (1.05 + i * 0.1, 1), (1.7, 1))
                foot[n] = -radial(fg[0]) * 0.34 * (1 - g) + v(0, 0, 0.26 * math.sin(math.pi * g))
                curl[n] = 1.3 * (1 - g)
            g = x_(x, (0, 0), (0.9, 0), (1.5, 1), (1.7, 1))
            arm = [E(0.6 * (1 - g)), E(0.8 * (1 - g)), E(0.7 * (1 - g)), E(0.6 * (1 - g))]
            lid = 1 - x_(x, (0, 0), (1.3, 0), (1.5, 1), (1.7, 1))

        P.off["hips"] = body
        P.rot["hips"] = E(tilt, yaw, roll)
        P.rot["head"] = E(eye_p, eye_y)
        P.rot["parpado"] = E(0.62 * lid)
        for bone, R in zip(("s1", "s2", "s3", "hoja"), arm):
            P.rot[bone] = R
        root = P.off.get("root", v(0, 0, 0))
        for n, fg in FINGERS.items():
            d = radial(fg[0])
            side = np.array((-d[1], d[0], 0))           # eje para meter la punta hacia el centro
            tipr = vu.aim((0, 0, -1), (-d[0] * math.sin(curl[n]), -d[1] * math.sin(curl[n]), -math.cos(curl[n])))
            base = hd(n + "c")
            tgt = base + foot[n] + root
            tgt[2] = max(tgt[2], root[2] + 0.12)
            P.ik[n + "a"] = (n + "b", n + "c", tgt, tipr, (d[0] * 0.2, d[1] * 0.2, 1.0))
        return P
    return pose
