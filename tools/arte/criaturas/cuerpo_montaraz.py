"""Fiera del monte: un felino-lobo macizo y corto, cruz alta, gola de pelo erizado, hocico chato con colmillos que
asoman, orejas con penacho y cola corta. Anda al trote nervioso, huele, se eriza y salta. Élite: cresta de púas de pelo,
colmillos largos y collar de trampa roto."""
import math

import numpy as np

import bestia
import core
import quad
import sdf
from anims import kf
from deformar import estirar

B = bestia.bones(
    dict(hips=((0, 0.34, 0.66), (0, 0.48, 0.68)), spine1=((0, 0.14, 0.70), (0, -0.04, 0.74)), chest=((0, -0.10, 0.78), (0, -0.34, 0.82)),
         neck=((0, -0.36, 0.80), (0, -0.54, 0.86)), head=((0, -0.54, 0.86), (0, -0.86, 0.84)), jaw=((0, -0.60, 0.80), (0, -0.84, 0.77)),
         tail1=((0, 0.48, 0.68), (0, 0.64, 0.72)), tail2=((0, 0.64, 0.72), (0, 0.78, 0.72)), tail3=((0, 0.78, 0.72), (0, 0.90, 0.68))),
    ((0.12, -0.20, 0.86), (0.19, -0.30, 0.62), (0.21, -0.17, 0.39), (0.21, -0.32, 0.09), (0.21, -0.45, 0.035)),
    ((0.15, 0.36, 0.64), (0.21, 0.18, 0.43), (0.20, 0.45, 0.23), (0.20, 0.36, 0.07), (0.20, 0.24, 0.035)))


def build(cid="fiera_montaraz"):
    c = core.Creature(cid, tex=1024, emis=3.0)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = B
    c.hands = ("paw_fr", "paw_fl")
    c.mouth, c.centre = (0, -0.90, 0.83), (0, -0.05, 0.68)
    c.mats = dict(
        pelt=dict(c="8a5c34", c2="573418", c2s=6.0, kind="fur", rough=0.9, rosette=("2c180c", 9.0), bump=1.6),
        mane=dict(c="4a2c18", c2="6e4a28", kind="fur", rough=0.92, bump=2.0),
        belly=dict(c="c0a478", c2="94764e", kind="fur", rough=0.92),
        nose=dict(c="22130e", kind="hide", rough=0.35),
        flesh=dict(c="5a1c18", c2="832c20", kind="hide", rough=0.4),
        fang=dict(c="e0d4b0", c2="a8946a", kind="bone", rough=0.35, hi=0.9),
        claw=dict(c="201a16", kind="bone", rough=0.3, hi=0.9),
        eye=dict(c="ffc030", glow=("ffa810", 0.7)),
        iron=dict(c="55504c", kind="metal", rough=0.5, metal=0.85, rust="6a3a20", rusty=0.8),
        scar=dict(c="9a6a5a", c2="6a3a30", kind="hide", rough=0.5),
        dark=dict(c="140c08", rough=1.0))
    c.apagados = ["elite"]

    b = c.body("torso", 0.0090, 6600, "pelt", bone="chest", k=0.05, blend=0.035, noise=((0.005, 24, 1), (0.012, 8, 2)))
    b.ell((0, -0.17, 0.72), (0.21, 0.27, 0.22), (6, 0, 0), bone="chest")
    b.ell((0, -0.18, 0.87), (0.17, 0.20, 0.11), bone="chest")
    b.cap((0, -0.02, 0.73), (0, 0.28, 0.68), 0.155, 0.125, bone="spine1", squash=(1, 1, 0.95))
    b.ell((0, 0.37, 0.66), (0.175, 0.19, 0.165), bone="hips")
    b.cap((0, -0.34, 0.80), (0, -0.56, 0.86), 0.15, 0.11, bone="neck", squash=(0.95, 1, 1))
    b.cap((0, -0.10, 0.60), (0, 0.22, 0.60), 0.11, 0.07, bone="spine1", mat="belly", k=0.04)
    b.ell((0, -0.30, 0.66), (0.14, 0.12, 0.14), bone="chest", mat="belly", k=0.03)
    bestia.legs(b, c, B, dict(sh=0.105, el=0.060, wr=0.042, paw=0.072, hip=0.135, knee=0.066, hock=0.040))
    b.limb([B["tail1"][1], B["tail2"][1], B["tail3"][1], B["tail3"][2]], [0.070, 0.062, 0.055, 0.035], ["tail1", "tail2", "tail3"], k=0.02)

    def part(name, bone, tris, mat, voxel=0.0058, k=0.015, noise=((0.002, 40, 5),), **kw):
        return c.body(name, voxel, tris, mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)
    hd = part("cabeza", "head", 1800, "pelt", k=0.02)
    hd.ell((0, -0.62, 0.885), (0.130, 0.115, 0.105))
    hd.cap((0, -0.66, 0.855), (0, -0.83, 0.845), 0.078, 0.052, squash=(1.15, 1, 0.8))
    for x in (-1, 1):
        hd.ell((x * 0.085, -0.66, 0.835), (0.058, 0.066, 0.052))
        hd.cap((x * 0.025, -0.72, 0.935), (x * 0.085, -0.66, 0.945), 0.022, 0.028)
        hd.ell((x * 0.055, -0.735, 0.905), (0.022, 0.022, 0.014), sub=True, k=0.006, mat="dark")
        hd.cap((x * 0.085, -0.57, 0.95), (x * 0.135, -0.54, 1.075), 0.042, 0.006, squash=(1, 0.5, 1))
        hd.ell((x * 0.108, -0.578, 1.005), (0.014, 0.018, 0.038), (0, x * 24, 0), sub=True, k=0.004, mat="nose")
    hd.ell((0, -0.838, 0.868), (0.034, 0.026, 0.022), mat="nose", k=0.004)
    hd.box((0, -0.79, 0.792), (0.085, 0.13, 0.022), round_=0.01, sub=True, k=0.006, mat="flesh")
    jw = part("mandibula", "jaw", 600, "belly", k=0.014)
    jw.cap((0, -0.60, 0.790), (0, -0.805, 0.768), 0.052, 0.034, squash=(1.3, 1, 0.55))
    jw.cap((0, -0.64, 0.803), (0, -0.79, 0.786), 0.030, 0.018, squash=(1.4, 1, 0.4), mat="flesh", k=0.003)
    for x in (-1, 1):
        ey = part(f"ojo{x}", "head", 50, "eye", 0.003, 0.001, ())
        ey.ell((x * 0.055, -0.727, 0.904), (0.015, 0.008, 0.009))
    teeth = []
    for x in (-1, 1):
        teeth.append(sdf.shard(f"colmillo_s{x}", (x * 0.055, -0.80, 0.822), (x * 0.060, -0.815, 0.742), 0.016, "head", "fang", seed=x + 2))
        teeth.append(sdf.shard(f"colmillo_i{x}", (x * 0.040, -0.80, 0.780), (x * 0.044, -0.806, 0.832), 0.011, "jaw", "fang", seed=x + 4))
    for i in range(5):
        x = -0.028 + 0.014 * i
        teeth.append(sdf.shard(f"ds{i}", (x, -0.815, 0.818), (x, -0.82, 0.793), 0.0065, "head", "fang", seed=i))
        teeth.append(sdf.shard(f"di{i}", (x, -0.80, 0.782), (x, -0.804, 0.804), 0.0055, "jaw", "fang", seed=i + 9))
    c.sheet(teeth)
    # ---- gola y cresta de mechones, orejas con penacho, rabo en borla
    rng = np.random.default_rng(8)
    fur = []

    def lock(bone, base, d, length, r, mat="mane"):
        base, d = np.array(base, float), np.array(d, float)
        fur.append(sdf.shard(f"mechon{len(fur)}", base - d / np.linalg.norm(d) * 0.015, base + d / np.linalg.norm(d) * length, r, bone, mat,
                             seg=3, seed=len(fur)))
    for ring, (y, z, rx, rz, L, bone) in enumerate(((-0.50, 0.85, 0.125, 0.125, 0.12, "neck"), (-0.42, 0.83, 0.150, 0.150, 0.16, "neck"),
                                                    (-0.33, 0.81, 0.170, 0.165, 0.17, "chest"))):
        for i in range(17):
            a = -2.5 + 5.0 * i / 16 + ring * 0.15
            n = np.array((math.sin(a), 0, math.cos(a)))
            lock(bone, (n[0] * rx, y + rng.uniform(-0.03, 0.03), z + n[2] * rz), (n[0] * 0.55, 1.0, n[2] * 0.55 - 0.1),
                 L * rng.uniform(0.75, 1.15), 0.030)
    for i in range(14):
        y = -0.24 + 0.05 * i
        bone = "chest" if y < -0.04 else "spine1" if y < 0.26 else "hips"
        z = float(np.interp(y, (-0.24, -0.1, 0.1, 0.46), (0.965, 0.95, 0.85, 0.81)))
        lock(bone, (rng.uniform(-0.025, 0.025), y, z), (rng.uniform(-0.2, 0.2), 0.9, 0.55), 0.11, 0.022)
    for x in (-1, 1):
        for i in range(3):
            lock("head", (x * 0.133, -0.54, 1.065), (x * (0.2 + 0.2 * i), 0.3 * i, 1.0), 0.07, 0.010)
    for i in range(12):
        a = i * 2.4
        lock("tail3", (0, 0.86, 0.69), (math.cos(a) * 0.5, 1.0, math.sin(a) * 0.5 - 0.1), rng.uniform(0.10, 0.17), 0.028)
    for bone, a, b_ in (("chest", (0.195, -0.26, 0.82), (0.215, -0.08, 0.66)), ("hips", (-0.172, 0.28, 0.73), (-0.165, 0.46, 0.60)),
                        ("head", (0.06, -0.70, 0.95), (0.10, -0.72, 0.86))):
        a, b_ = np.array(a), np.array(b_)
        fur.append(sdf.tube(f"tajo{len(fur)}", [a, (a + b_) / 2 + (np.sign(a[0]) * 0.012, -0.008, 0), b_], [0.002, 0.008, 0.002], bone, "scar", seg=4))
    c.sheet(fur)

    # ---- élite: púas de pelo duro, sables y cepo roto al cuello
    el = []
    for i in range(9):
        y = -0.42 + 0.07 * i
        bone = "neck" if y < -0.36 else "chest" if y < -0.04 else "spine1"
        z = float(np.interp(y, (-0.42, -0.25, 0.14), (0.95, 0.96, 0.84)))
        el.append(sdf.shard(f"elite:pua{i}", (0, y, z), (0.02 * (-1) ** i, y + 0.14, z + 0.27 - 0.012 * i), 0.038, bone, "mane", seed=i))
    for x in (-1, 1):
        el.append(sdf.tube(f"elite:sable{x}", [(x * 0.070, -0.80, 0.83), (x * 0.098, -0.86, 0.76), (x * 0.085, -0.87, 0.66)],
                           [0.020, 0.015, 0.002], "head", "fang", seg=6))
    collar = [(0.19 * math.sin(a), -0.44 + 0.03 * math.cos(a), 0.83 + 0.19 * math.cos(a)) for a in np.linspace(0, math.tau, 25)[:-1]]
    el.append(sdf.tube("elite:cepo", collar, 0.022, "neck", "iron", seg=5, closed=True))
    el.extend(sdf.chain("elite:cadena", (0.04, -0.46, 0.64), (0.14, -0.50, 0.34), "neck", "iron", link=0.055, thick=0.009, sag=0.02))
    c.sheet(el)
    estirar(c, ((0, 0.62, 1.3), (0, 0.90, 1.58)), ((0, 1.3), (0.70, 0.70)))
    c.clips = lambda rig: bestia.clips(rig, c.ground, overlay)
    return c


def overlay(P, name, t):
    """Trote nervioso en diagonales, olfateo, salto con las manos por delante y rugido con el lomo erizado."""
    TAU, s = quad.TAU, math.sin
    x = t * quad.LEN[name]
    if name == "idle":  # huele el aire, sacude la cabeza y agita el rabo
        sniff = float(kf(t, (0, 0), (0.2, 0), (0.32, 1), (0.55, 1), (0.66, 0), (1, 0)))
        shake = float(kf(t, (0, 0), (0.72, 0), (0.78, 1), (0.9, 0), (1, 0)))
        P.off = np.array((0.025 * s(TAU * t), 0, -0.02 + 0.008 * s(TAU * 2 * t)))
        P.neck, P.head = -0.30 * sniff + 0.05, 0.10 * sniff
        P.hyaw, P.hroll = 0.35 * s(TAU * t), 0.45 * shake * s(TAU * 9 * t)
        P.jaw = 0.08 + 0.06 * sniff * abs(s(TAU * 14 * t))
        P.tail = (0.25, 0.55 * s(TAU * 2 * t))
    elif name == "walk":  # trote corto: diagonales juntas, con rebote
        P.feet = {}
        quad.gait(P, t, (0.0, 0.5, 0.5, 0.0), 0.56, 0.24, 0.13, 1.1)
        P.off = np.array((0, 0, -0.05 + 0.035 * abs(s(TAU * t))))
        P.spine = 0.02 * s(TAU * 2 * t)
        P.neck, P.head = 0.12 + 0.05 * s(TAU * 2 * t), -0.08
        P.yaw, P.nyaw, P.hyaw = 0.0, 0.0, 0.10 * s(TAU * t)
        P.tail = (0.3, 0.35 * s(TAU * t))
    elif name == "run":  # galope en saltos: las dos manos casi juntas, las dos patas casi juntas
        P.feet = {}
        quad.gait(P, t, (0.50, 0.58, 0.0, 0.07), 0.30, 0.36, 0.28, 1.4)
        u = TAU * t
        P.spine = 0.30 * math.cos(u - TAU * 0.80)
        P.off = np.array((0, 0, -0.07 + 0.14 * max(0, s(u - TAU * 0.16))))
        P.pitch = 0.16 * s(u - TAU * 0.33)
        P.neck, P.head, P.jaw = 0.18 - 0.14 * s(u - TAU * 0.3), -0.12, 0.30
        P.tail = (0.25 + 0.35 * s(u), 0.0)
    elif name == "attack_a":  # zarpazo doble: se para en las patas y descarga las dos manos
        up = float(kf(x, (0, 0), (0.70, 1), (0.88, 1), (1.02, 0), (1.45, 0)))
        hit = float(kf(x, (0, 0), (0.86, 0), (1.02, 1), (1.20, 1), (1.45, 0)))
        P.off = np.array((0, 0.10 * up - 0.18 * hit, -0.03 * up - 0.11 * hit))
        P.pitch = -0.55 * up + 0.10 * hit
        P.spine = -0.10 * up + 0.10 * hit
        P.roll = 0.0
        f = (-0.10 * up - 0.34 * hit, 0.42 * up, 1.1 * up)
        P.feet = dict(fl=f, fr=(f[0] - 0.05 * up, f[1] * 0.85 + 0.0, f[2]))
        P.neck, P.head = 0.30 * up + 0.25 * hit, 0.10 * up - 0.2 * hit
        P.nyaw, P.jaw = 0.0, 0.75 * up + 0.2 * hit
        P.tail = (0.4 * up, 0.0)
    elif name in ("attack_c", "cast"):  # tarascón bajo con sacudida
        go = float(kf(x, (0, 0), (0.75, -0.6), (1.0, 1), (1.2, 1), (1.45, 0)))
        P.off = np.array((0, -0.20 * go, -0.07 * abs(go)))
        P.neck, P.head = 0.30 * go, -0.20 * go
        P.hroll = 0.5 * s(TAU * 6 * t) * (1.0 < x < 1.25)
        P.jaw = float(kf(x, (0, 0.1), (0.75, 0.8), (0.98, 0.9), (1.05, 0.05), (1.45, 0.1)))
    elif name in ("taunt", "summon", "cast_big"):  # se agazapa, arquea el lomo y ruge
        up = float(kf(t, (0, 0), (0.22, 1), (0.82, 1), (1, 0)))
        P.off = np.array((0, 0.08 * up, -0.14 * up))
        P.spine = -0.26 * up
        P.pitch = 0.14 * up
        P.neck, P.head = 0.28 * up, -0.55 * up
        P.hyaw = 0.14 * s(TAU * 5 * t) * up
        P.jaw = 0.1 + 0.8 * up + 0.08 * s(TAU * 13 * t) * up
        P.tail = (0.8 * up, 0.5 * s(TAU * 3 * t) * up)
        P.feet = dict(fl=(-0.12 * up, 0, 0), fr=(-0.12 * up, 0, 0))
