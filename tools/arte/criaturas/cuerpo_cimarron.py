"""Toro cimarrón: una mole de ceniza. Giba altísima, cabeza colgada por debajo del lomo, testuz como un yunque, astas
largas hacia adelante, cuartos traseros flacos, costras de ceniza con brasa en las grietas y una soga cortada. Camina
pesado y embiste con la cabeza al ras. Élite: astas mayores con puntas de brasa, placas en la giba y estacas clavadas."""
import math

import numpy as np

import bestia
import core
import quad
import sdf
from anims import kf
from deformar import estirar

B = bestia.bones(
    dict(hips=((0, 0.60, 1.05), (0, 0.80, 1.06)), spine1=((0, 0.34, 1.08), (0, 0.10, 1.14)), chest=((0, 0.04, 1.16), (0, -0.32, 1.22)),
         neck=((0, -0.40, 1.10), (0, -0.70, 0.96)), head=((0, -0.70, 0.96), (0, -1.10, 0.78)), jaw=((0, -0.82, 0.82), (0, -1.08, 0.66)),
         tail1=((0, 0.80, 1.14), (0, 0.95, 0.96)), tail2=((0, 0.95, 0.96), (0, 1.00, 0.70)), tail3=((0, 1.00, 0.70), (0, 1.02, 0.44))),
    ((0.20, -0.16, 1.30), (0.29, -0.34, 0.92), (0.31, -0.18, 0.56), (0.31, -0.28, 0.14), (0.31, -0.34, 0.05)),
    ((0.20, 0.64, 1.00), (0.27, 0.46, 0.68), (0.25, 0.74, 0.40), (0.25, 0.64, 0.14), (0.25, 0.58, 0.05)))


def build(cid="toro_cimarron"):
    c = core.Creature(cid, tex=1024, emis=3.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = B
    c.hands = ("paw_fr", "paw_fl")
    c.mouth, c.centre = (0, -1.14, 0.70), (0, -0.05, 1.05)
    c.mats = dict(
        hide=dict(c="3c3432", c2="221c1c", c2s=5.0, kind="hide", rough=0.82, bump=1.6, crack_glow=("ff5a14", 3.2, 0.030, -0.30), hi=0.8),
        ash=dict(c="8c847c", c2="55504c", c2s=9.0, kind="stone", rough=0.92, bump=1.4),
        mane=dict(c="1c1410", c2="3a2820", kind="fur", rough=0.92, bump=2.0),
        horn=dict(c="c0ae88", c2="4a3c2c", c2s=8.0, kind="bone", rough=0.42, hi=0.95, bump=1.4),
        nose=dict(c="6a4440", c2="3a2422", kind="hide", rough=0.3, hi=0.8),
        eye=dict(c="ff5010", glow=("ff3a08", 0.9)),
        ember=dict(c="ff7a1c", glow=("ff5a0c", 1.0)),
        iron=dict(c="55504c", kind="metal", rough=0.45, metal=0.88, rust="6a3a20", rusty=0.7),
        rope=dict(c="8a7048", c2="5a4428", kind="cloth", rough=0.95),
        scar=dict(c="a0685c", c2="603830", kind="hide", rough=0.5),
        dark=dict(c="100a08", rough=1.0))
    c.apagados = ["elite"]

    b = c.body("torso", 0.012, 5800, "hide", bone="chest", k=0.075, blend=0.045, noise=((0.007, 18, 1), (0.018, 6, 2)))
    b.ell((0, -0.18, 1.14), (0.36, 0.40, 0.38), (8, 0, 0), bone="chest")
    b.ell((0, -0.14, 1.44), (0.25, 0.32, 0.20), (-6, 0, 0), bone="chest")           # giba
    b.cap((0, 0.02, 1.10), (0, 0.46, 1.04), 0.27, 0.21, bone="spine1", squash=(1, 1, 0.95))
    b.ell((0, 0.64, 1.05), (0.245, 0.24, 0.235), bone="hips")
    b.cap((0, -0.38, 1.17), (0, -0.72, 0.99), 0.27, 0.16, bone="neck", squash=(0.82, 1, 1))
    b.cap((0, -0.40, 0.90), (0, -0.66, 0.80), 0.12, 0.055, bone="neck", squash=(0.45, 1, 1.2))      # papada
    b.ell((0, -0.34, 0.90), (0.22, 0.17, 0.22), bone="chest", k=0.05)
    for x in (-1, 1):
        b.ell((x * 0.16, 0.68, 1.17), (0.09, 0.11, 0.07), bone="hips", k=0.04)
    bestia.legs(b, c, B, dict(sh=0.165, el=0.095, wr=0.062, paw=0.095, hip=0.175, knee=0.088, hock=0.052), hoof=True)
    b.limb([B["tail1"][1], B["tail2"][1], B["tail3"][1], B["tail3"][2]], [0.060, 0.040, 0.030, 0.022], ["tail1", "tail2", "tail3"], k=0.02)

    def part(name, bone, tris, mat, voxel=0.0075, k=0.018, noise=((0.003, 32, 5),), **kw):
        return c.body(name, voxel, tris, mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)
    hd = part("cabeza", "head", 1900, "hide", k=0.03)
    hd.ell((0, -0.775, 0.975), (0.185, 0.130, 0.135), (26, 0, 0))
    hd.cap((0, -0.80, 0.95), (0, -1.06, 0.755), 0.130, 0.088, squash=(1.0, 1, 0.92))
    hd.ell((0, -1.07, 0.745), (0.105, 0.070, 0.070), (30, 0, 0), mat="nose")
    for x in (-1, 1):
        hd.ell((x * 0.048, -1.128, 0.758), (0.024, 0.028, 0.018), sub=True, k=0.006, mat="dark")
        hd.cap((x * 0.045, -0.865, 1.035), (x * 0.150, -0.80, 1.04), 0.036, 0.045)
        hd.ell((x * 0.125, -0.885, 0.975), (0.030, 0.026, 0.018), sub=True, k=0.008, mat="dark")
        hd.cap((x * 0.17, -0.76, 1.01), (x * 0.31, -0.73, 0.96), 0.046, 0.006, squash=(1, 0.6, 1))
    plate = part("testuz", "head", 520, "ash", 0.0065, 0.006, ((0.006, 26, 3),), sharp=35)
    plate.box((0, -0.855, 1.045), (0.110, 0.050, 0.075), (42, 0, 0), round_=0.028, chisel=9, seed=4)
    jw = part("mandibula", "jaw", 520, "hide", 0.0065)
    jw.cap((0, -0.82, 0.815), (0, -1.04, 0.665), 0.085, 0.052, squash=(1.1, 1, 0.55))
    for x in (-1, 1):
        ey = part(f"ojo{x}", "head", 60, "eye", 0.0035, 0.001, ())
        ey.ell((x * 0.122, -0.903, 0.975), (0.018, 0.012, 0.012))
        hn = part(f"asta{x}", "head", 650, "horn", 0.0062, 0.02, ((0.002, 30, 6),))
        hn.limb([(x * 0.13, -0.79, 1.07), (x * 0.32, -0.80, 1.12), (x * 0.45, -0.93, 1.14), (x * 0.45, -1.10, 1.17), (x * 0.39, -1.22, 1.25)],
                [0.060, 0.049, 0.036, 0.022, 0.003])
        for i, u in enumerate((0.20, 0.25, 0.30)):
            hn.torus((x * u, -0.795 - 0.004 * i, 1.096 + 0.008 * i), 0.052 - 0.002 * i, 0.007, (0, 72, x * 4), k=0.008)
    ring = [(0.045 * math.sin(a), -1.14 - 0.012 * math.cos(a), 0.705 + 0.045 * math.cos(a)) for a in np.linspace(0, math.tau, 17)[:-1]]
    c.sheet(sdf.tube("argolla", ring, 0.009, "head", "iron", seg=5, closed=True))
    # ---- costras de ceniza en el lomo, crin negra en la giba y el testuz, borla y soga cortada
    for i, (y, z, w, bone) in enumerate(((-0.30, 1.585, 0.11, "chest"), (-0.08, 1.625, 0.13, "chest"), (0.14, 1.475, 0.10, "chest"),
                                         (0.34, 1.30, 0.10, "spine1"), (0.56, 1.285, 0.12, "hips"))):
        pl = part(f"costra{i}", bone, 220, "ash", 0.0075, 0.008, ((0.009, 20, i),), sharp=35)
        pl.box((0.02 * (-1) ** i, y, z - 0.015), (w, 0.085, 0.035), (-8 if i < 2 else 14, 6 * (-1) ** i, 9 * i), round_=0.016, chisel=12, seed=i)
    rng = np.random.default_rng(17)
    fur = []

    def lock(bone, base, d, length, r, mat="mane"):
        base, d = np.array(base, float), np.array(d, float)
        fur.append(sdf.shard(f"mechon{len(fur)}", base - d / np.linalg.norm(d) * 0.02, base + d / np.linalg.norm(d) * length, r, bone, mat,
                             seg=3, seed=len(fur)))
    for i in range(36):
        y = rng.uniform(-0.62, 0.02)
        x = rng.uniform(-0.12, 0.12)
        z = float(np.interp(y, (-0.62, -0.42, -0.2, 0.02), (1.17, 1.40, 1.60, 1.56)))
        lock("neck" if y < -0.40 else "chest", (x, y, z - abs(x) * 0.5), (x * 2.0, 0.5, 0.8), rng.uniform(0.09, 0.18), 0.032)
    for i in range(10):
        lock("head", (rng.uniform(-0.09, 0.09), -0.76, 1.10), (rng.uniform(-0.4, 0.4), -0.25, 0.8), rng.uniform(0.07, 0.12), 0.022)
    for i in range(18):
        a = i * 1.9
        lock("tail3", (0.015 * math.cos(a), 1.02 + 0.015 * math.sin(a), 0.47), (math.cos(a) * 0.3, math.sin(a) * 0.3 + 0.1, -1.0),
             rng.uniform(0.12, 0.26), 0.026)
    for i in range(12):
        x = rng.uniform(-0.06, 0.06)
        lock("neck", (x, -0.56 + rng.uniform(-0.08, 0.08), 0.76), (x, 0.1, -1.0), rng.uniform(0.09, 0.17), 0.024)
    collar = [(0.215 * math.sin(a), -0.55 + 0.03 * math.cos(a), 1.02 + 0.26 * math.cos(a)) for a in np.linspace(0, math.tau, 29)[:-1]]
    fur.append(sdf.tube("soga", collar, 0.022, "neck", "rope", seg=6, closed=True))
    fur.append(sdf.tube("cabo", [(0.10, -0.55, 0.78), (0.19, -0.58, 0.56), (0.21, -0.56, 0.36)], [0.022, 0.018, 0.010], "neck", "rope", seg=5))
    for bone, a, b_ in (("chest", (0.355, -0.30, 1.24), (0.355, -0.02, 1.02)), ("hips", (-0.235, 0.56, 1.14), (-0.225, 0.78, 0.98))):
        a, b_ = np.array(a), np.array(b_)
        fur.append(sdf.tube(f"tajo{len(fur)}", [a, (a + b_) / 2 + (np.sign(a[0]) * 0.02, 0, 0), b_], [0.003, 0.014, 0.003], bone, "scar", seg=4))
    c.sheet(fur)

    # ---- élite: astas más largas con la punta encendida, placas en los hombros y estacas clavadas en la giba
    el = []
    for x in (-1, 1):
        el.append(sdf.tube(f"elite:asta{x}", [(x * 0.45, -1.08, 1.17), (x * 0.50, -1.24, 1.28), (x * 0.43, -1.36, 1.40)],
                           [0.026, 0.017, 0.003], "head", "ember", seg=7))
        el.append(sdf.tube(f"elite:asta_b{x}", [(x * 0.33, -0.80, 1.12), (x * 0.52, -0.74, 1.30), (x * 0.54, -0.82, 1.44)],
                           [0.034, 0.022, 0.003], "head", "horn", seg=7))
    for i, (x, y) in enumerate(((-0.14, -0.22), (0.16, -0.06), (-0.10, 0.10), (0.08, -0.30))):
        a = np.array((x, y, 1.48))
        d = np.array((x * 1.4, 0.35, 1.0))
        tip = a + d / np.linalg.norm(d) * 0.55
        el.append(sdf.tube(f"elite:estaca{i}", [a, tip], [0.022, 0.018], "chest", "rope", seg=6))
        el.append(sdf.shard(f"elite:trapo{i}", tip - (0, 0, 0.02), tip + (0.04, 0.14, -0.06), 0.035, "chest", "scar", seg=3, seed=i))
    c.sheet(el)
    for x, S in ((1, "l"), (-1, "r")):
        pl = part(f"elite:paleta_{S}", f"scap_f{S}", 260, "ash", 0.0075, 0.008, ((0.009, 18, 2),), sharp=35)
        pl.box((x * 0.375, -0.24, 1.17), (0.040, 0.15, 0.14), (16, x * 20, 0), round_=0.014, chisel=11, seed=8 + x)
    estirar(c, ((0, 0.92, 2.2), (0, 0.76, 2.04)), ((0, 2.2), (1.28, 1.28)))
    c.clips = lambda rig: bestia.clips(rig, c.ground, overlay)
    return c


def overlay(P, name, t):
    """Pesado: paso de cuatro tiempos con la testa que cabecea, resoplidos, pata que rasca y la embestida al ras."""
    TAU, s = quad.TAU, math.sin
    x = t * quad.LEN[name]
    P.tail = (P.tail[0] * 0.5, P.tail[1])
    if name == "idle":  # resopla, se sacude las moscas con el rabo y rasca una vez
        scrape = float(kf(t, (0, 0), (0.55, 0), (0.65, 1), (0.85, 1), (0.95, 0), (1, 0)))
        P.off = np.array((0.02 * s(TAU * t), 0, -0.012 + 0.008 * s(TAU * 2 * t)))
        P.spine = 0.02 * s(TAU * 2 * t)
        P.neck, P.head = 0.05 + 0.20 * scrape + 0.03 * s(TAU * 2 * t), 0.02
        P.nyaw, P.hyaw, P.hroll = 0.0, 0.20 * s(TAU * t + 0.6), 0.0
        P.jaw = 0.04 + 0.05 * max(0.0, s(TAU * 3 * t))
        P.tail = (0.05, 0.6 * s(TAU * 3 * t))
        P.feet = dict(fr=(0.05 * scrape + 0.10 * scrape * s(TAU * 8 * t), 0.09 * scrape * max(0.0, s(TAU * 8 * t)), 0.7 * scrape))
    elif name == "walk":  # cuatro tiempos, un casco por vez
        P.feet = {}
        quad.gait(P, t, (0.25, 0.75, 0.0, 0.5), 0.74, 0.24, 0.12, 0.8)
        P.off = np.array((0.045 * s(TAU * t), 0, -0.06 + 0.02 * s(TAU * 2 * t)))
        P.roll, P.yaw = 0.045 * s(TAU * t), 0.0
        P.spine = 0.02 * s(TAU * 2 * t)
        P.neck, P.head = 0.08 + 0.10 * s(TAU * 2 * t + 0.8), -0.03
        P.nyaw = -0.10 * s(TAU * t)
        P.tail = (0.0, 0.25 * s(TAU * t))
    elif name == "run":  # galope de carga: testa baja, lomo que sube y baja
        P.feet = {}
        quad.gait(P, t, (0.55, 0.70, 0.0, 0.14), 0.40, 0.34, 0.22, 1.1)
        u = TAU * t
        P.spine = 0.14 * math.cos(u - TAU * 0.75)
        P.off = np.array((0, 0, -0.08 + 0.09 * max(0, s(u - TAU * 0.2))))
        P.pitch = 0.10 * s(u - TAU * 0.3)
        P.neck, P.head, P.jaw = 0.28 - 0.08 * s(u), 0.05, 0.14
        P.tail = (0.9 + 0.2 * s(u), 0.2 * s(u))
    elif name == "attack_a":  # cornada: baja la testa de costado y la levanta de un tirón
        down = float(kf(x, (0, 0), (0.70, 1), (0.88, 1.05), (1.0, 0), (1.45, 0)))
        up = float(kf(x, (0, 0), (0.88, 0), (1.02, 1), (1.20, 1), (1.45, 0)))
        P.feet = {}
        P.off = np.array((0, 0.12 * down - 0.22 * up, -0.14 * down - 0.02 * up))
        P.pitch = 0.08 * down - 0.14 * up
        P.neck = 0.42 * down - 0.42 * up
        P.head = 0.20 * down - 0.55 * up
        P.nyaw, P.hyaw = 0.38 * down - 0.34 * up, 0.30 * down - 0.30 * up
        P.hroll = 0.35 * down - 0.45 * up
        P.jaw = 0.1 + 0.25 * up
        P.tail = (0.3 * down, 0.5 * up)
    elif name == "attack_b":  # embestida: rasca el piso bajando las astas y arranca; el galope sigue hasta el final
        wind = float(kf(x, (0, 0), (0.35, 1), (0.90, 1), (1.05, 0), (2.0, 0)))
        go = float(kf(x, (0, 0), (0.90, 0), (1.05, 1), (1.80, 1), (2.0, 0)))
        P.feet, u = {}, TAU * (x - 1.0) * 2.4
        if go > 0:
            quad.gait(P, (x - 1.0) * 2.4 % 1.0, (0.55, 0.70, 0.0, 0.14), 0.40, 0.34 * go, 0.22 * go, 1.1)
        if wind > 0.05 and x < 1.0:
            stroke = max(0.0, s(TAU * (x - 0.25) * 2.8))
            P.feet["fr"] = (0.16 * wind * s(TAU * (x - 0.25) * 2.8), 0.13 * wind * stroke, 0.9 * wind * stroke)
        P.off = np.array((0, 0.24 * wind - 0.14 * go, -0.16 * wind - 0.09 * go + 0.06 * go * max(0, s(u))))
        P.pitch = 0.10 * wind + 0.09 * go + 0.06 * go * s(u)
        P.spine = 0.12 * go * math.cos(u)
        P.neck, P.head = 0.40 * wind + 0.46 * go, 0.14 * wind + 0.12 * go
        P.nyaw = P.hyaw = P.roll = 0.0
        P.jaw = 0.08 + 0.2 * go
        P.tail = (0.3 * wind + 1.1 * go, 0.5 * s(TAU * x * 3) * wind)
    elif name in ("attack_c", "cast"):  # pisotón: se alza apenas y cae con las dos manos
        up = float(kf(x, (0, 0), (0.72, 1), (0.88, 1), (1.02, 0), (1.45, 0)))
        hit = float(kf(x, (0, 0), (0.88, 0), (1.02, 1), (1.22, 1), (1.45, 0)))
        P.off = np.array((0, 0.08 * up - 0.05 * hit, -0.12 * hit))
        P.pitch = -0.30 * up + 0.07 * hit
        P.feet = dict(fl=(-0.08 * up, 0.32 * up, 1.1 * up), fr=(-0.06 * up, 0.26 * up, 1.1 * up))
        P.neck, P.head, P.jaw = 0.1 * up + 0.3 * hit, 0.25 * up + 0.1 * hit, 0.4 * up + 0.1 * hit
        P.nyaw = P.hyaw = P.roll = 0.0
    elif name in ("taunt", "summon", "cast_big"):  # muge con el hocico al cielo y sacude la testa
        up = float(kf(t, (0, 0), (0.25, 1), (0.75, 1), (1, 0)))
        P.feet = {}
        P.off = np.array((0, 0.06 * up, -0.05 * up))
        P.pitch = -0.04 * up
        P.neck, P.head = -0.38 * up, -0.42 * up
        P.hroll = 0.30 * s(TAU * 4 * t) * up
        P.nyaw = 0.0
        P.jaw = 0.1 + 0.55 * up
        P.tail = (0.6 * up, 0.6 * s(TAU * 3 * t) * up)
    if name == "stagger":   # con las patas cortas la testa llega al piso: que no se clave las astas
        P.feet = {k: (f[0] * 0.4, f[1] * 0.3, f[2] * 0.3) for k, f in P.feet.items()}
        P.off = P.off * (1.0, 1.0, 0.35)
        P.neck, P.head, P.pitch = P.neck - 0.35, P.head - 0.25, P.pitch * 0.3
