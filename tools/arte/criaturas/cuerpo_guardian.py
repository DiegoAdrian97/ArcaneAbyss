"""Guardián: coloso de bloques que flotan separados alrededor de un núcleo. Brazo izquierdo muro, derecho martillo,
cabeza hundida, arrastra la pierna y el martillo. Variantes hielo (agujas y placas), pantano (hongos, raíces, barro),
vacío (bloques que faltan y flotan), musgo (un árbol le crece en el lomo), El Primer Guardia (aro de runas, corona y
estandarte) y piezas de élite."""
import math

import numpy as np

import bipedo as bp
import core
import sdf
from bipedo import E, arc, v

EMBER = "ff8a1a"
J = dict(root=(0, 0, 0), hips=(0, 0, 0.98), spine=(0, 0, 1.14), chest=(0, 0, 1.36), head=(0, -0.20, 1.80))
J.update({"upperarm.l": (0.56, 0, 1.80), "lowerarm.l": (0.78, 0.03, 1.36), "hand.l": (0.86, -0.08, 0.94),
          "handslot.l": (0.88, -0.12, 0.80),
          "upperarm.r": (-0.56, 0, 1.80), "lowerarm.r": (-0.80, 0.03, 1.36), "hand.r": (-0.90, -0.08, 0.92),
          "handslot.r": (-0.92, -0.12, 0.76)})
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperleg.{s}": (x * 0.24, 0, 0.92), f"lowerleg.{s}": (x * 0.32, -0.07, 0.54),
              f"foot.{s}": (x * 0.37, 0.03, 0.17), f"toes.{s}": (x * 0.37, -0.22, 0.05)})


def build(cid="guardian_coloso"):
    c = core.Creature(cid, tex=1024, emis=4.5)
    c.propio, c.outward = True, True
    c.bones = bp.bones(J)
    c.mouth, c.centre = (0, -0.55, 1.82), (0, 0, 1.45)
    c.core, c.core_bone, c.light = (0, 0.40, 1.52), "chest", EMBER

    def mats(stone, stone2, moss, frost, glow):
        return dict(
            stone=dict(c=stone, c2=stone2, kind="stone", rough=0.88, bump=1.5, moss=moss, frost=frost,
                       crack_glow=(glow, 2.6, 0.024, -0.22), hi=0.75),
            dark=dict(c="3f3c3a" if not frost else "46536a", c2="2b2a29", kind="stone", rough=0.92, bump=1.4,
                      frost=frost * 0.5, moss=moss * 0.4),
            iron=dict(c="3d4046", kind="metal", rough=0.5, metal=0.85, hi=0.9, frost=frost * 0.6),
            bronze=dict(c="8a6434", kind="metal", rough=0.42, metal=0.9, rust="2f3a2a", hi=0.9, frost=frost * 0.4),
            core=dict(c=glow, glow=(glow, 1.0)),
            hot=dict(c="ffd070" if not frost else "d8f8ff", glow=("ffc050" if not frost else "bff0ff", 1.2)),
            cavity=dict(c="2a1810" if not frost else "0e2030", kind="stone", crack_glow=(glow, 9, 0.16, 0.45)))
    c.mats = mats("77716a", "54504b", 0.55, 0.0, EMBER)
    c.mats["ice"] = dict(c="bfe6f2", c2="5d9cc4", c2s=9.0, rough=0.16, hi=1.0, cav=0.5, bump=0.6,
                         crack_glow=("7fe8ff", 7.0, 0.05, 0.0))
    c.mats.update(
        fungus=dict(c="b9a23a", c2="6b7a1e", c2s=14.0, rough=0.55, hi=0.9, bump=1.5),
        gill=dict(c="b8ff5a", glow=("a8f040", 0.85)),
        root=dict(c="3a2c1e", c2="4b5433", kind="bone", rough=0.95, bump=2.0),
        mud=dict(c="241d12", c2="3c3a1c", kind="hide", rough=0.18, hi=0.6),
        leaf=dict(c="5f7a2a", c2="33481c", c2s=18.0, kind="hide", rough=0.8, bump=2.0),
        void=dict(c="2a1248", c2="140824", c2s=10.0, rough=0.25, hi=1.0, crack_glow=("b45cff", 9.0, 0.09, 0.3)),
        vglow=dict(c="c070ff", glow=("b050ff", 1.0)),
        gold=dict(c="c8a050", kind="metal", rough=0.35, metal=0.95, rust="3a4a50", hi=1.0),
        rune=dict(c="a8b4ff", glow=("8090ff", 1.0)),
        banner=dict(c="24305a", c2="161c34", kind="cloth", rough=0.95, trim="c8a050", burn_hem=0.04))

    def tinted(glow, hot, *a, moss_c=None):
        m = mats(*a, glow)
        m["hot"] = dict(c=hot, glow=(hot, 1.2))
        if moss_c:
            m["stone"]["moss_c"] = m["dark"]["moss_c"] = moss_c
        return m
    c.variantes = dict(
        hielo=dict(mats=mats("8796a6", "5c6a7e", 0.0, 0.9, "39d8ff"), muestra=["hielo"], luz="4fe3ff"),
        pantano=dict(mats=tinted("9cff3a", "d8ff80", "4c5040", "2c3024", 0.75, 0.0, moss_c="3a3a14"), muestra=["pantano"], luz="a8f040", tex=704),
        vacio=dict(mats=tinted("b45cff", "e0b0ff", "3a3052", "1e1832", 0.0, 0.0), muestra=["vacio"], oculta=["quita_hueco"], luz="b050ff", tex=704),
        musgo=dict(mats=tinted("ffb83a", "ffe090", "66684e", "43462f", 1.0, 0.0, moss_c="5f7a2a"), muestra=["musgo"], luz="ffc860", tex=704),
        primero=dict(mats=tinted("7a8cff", "d0d8ff", "b4aa94", "837a68", 0.05, 0.0), muestra=["primero"], luz="8090ff", tex=704))
    c.apagados = ["hielo", "pantano", "vacio", "musgo", "primero", "elite"]

    def part(name, bone, tris, mat="stone", voxel=0.011, noise=((0.007, 15, 3), (0.016, 5.5, 4)), k=0.01):
        return c.body(name, voxel, int(tris * 0.72), mat, bone=bone, rigid=bone, k=k, noise=noise, sharp=35)

    def block(name, bone, centre, half, rot=(0, 0, 0), tris=420, mat="stone", cuts=14, taper=0.0, seed=0, voxel=0.011):
        p = part(name, bone, tris, mat, voxel)
        p.box(centre, half, rot, round_=min(half) * 0.28, chisel=cuts, taper=taper, seed=seed)
        return p

    # ---- torso: seis bloques sueltos alrededor del núcleo; ventana adelante y atrás
    block("pecho_l", "chest", (0.27, -0.15, 1.62), (0.19, 0.16, 0.27), (8, -7, 4), 700, taper=0.35, seed=1)
    block("quita_hueco:pecho_r", "chest", (-0.30, -0.13, 1.57), (0.21, 0.18, 0.30), (7, 9, -5), 750, taper=0.3, seed=2)
    block("yugo", "chest", (-0.02, 0.06, 2.06), (0.42, 0.22, 0.12), (-12, -5, 0), 600, seed=3)
    block("quita_hueco:lomo", "chest", (-0.36, 0.13, 2.28), (0.20, 0.21, 0.15), (-18, 14, 10), 500, seed=4)
    block("aguja_a", "chest", (0.33, 0.14, 2.25), (0.11, 0.12, 0.11), (8, -12, 25), 240, seed=5)
    block("aguja_b", "chest", (0.40, 0.16, 2.47), (0.075, 0.08, 0.085), (-10, 18, -20), 180, seed=6)
    block("espalda_l", "chest", (0.32, 0.24, 1.60), (0.14, 0.11, 0.25), (-6, 8, 0), 360, seed=7)
    block("espalda_r", "chest", (-0.33, 0.25, 1.56), (0.15, 0.11, 0.27), (-6, -9, 0), 360, seed=8)
    co = part("nucleo", "chest", 700, "core", 0.009, ((0.012, 17, 9),))
    co.ell((0, 0.05, 1.54), (0.14, 0.15, 0.17))
    co.ell((0, -0.08, 1.55), (0.065, 0.05, 0.08), mat="hot")
    co.ell((0, 0.30, 1.52), (0.095, 0.085, 0.11))                       # lente trasera: el punto débil
    co.ell((0, 0.38, 1.52), (0.050, 0.040, 0.06), mat="hot")
    co.cap((0, 0.08, 1.54), (0, 0.30, 1.52), 0.04, 0.04)
    rim = part("aro", "chest", 420, "iron", 0.007, ((0.003, 30, 2),), 0.006)
    for z, sx in ((1.70, 1), (1.34, -1)):
        rim.cap((-0.17, 0.34, z), (0.17, 0.34, z + 0.03 * sx), 0.020, 0.020)
    rim.torus((0, 0.34, 1.52), 0.16, 0.022, (90, 0, 0))
    # ---- cintura y cadera
    block("vertebra", "spine", (0, 0.02, 1.23), (0.15, 0.13, 0.065), (0, 6, 12), 300, "dark", seed=9)
    block("pelvis", "hips", (0, 0, 1.00), (0.26, 0.17, 0.10), (0, -3, 0), 500, "dark", seed=10)
    block("faldon", "hips", (0.02, -0.21, 0.80), (0.10, 0.045, 0.14), (-9, 0, 0), 220, taper=0.4, cuts=5, seed=11)
    belt = part("cinto", "hips", 350, "bronze", 0.009, ((0.003, 30, 2),))
    belt.box((0, -0.175, 1.00), (0.20, 0.025, 0.045), round_=0.012)
    belt.ell((0, -0.205, 1.00), (0.065, 0.035, 0.065))
    # ---- cabeza hundida entre los bloques
    hd = block("cabeza", "head", (0, -0.31, 1.82), (0.14, 0.14, 0.12), (10, 0, 0), 700, voxel=0.008, seed=12)
    hd.box((0, -0.44, 1.90), (0.155, 0.05, 0.032), (22, 0, -4), round_=0.012)
    hd.box((0.01, -0.45, 1.745), (0.10, 0.05, 0.04), (-6, 0, 5), round_=0.012)
    hd.box((0, -0.45, 1.83), (0.095, 0.07, 0.020), sub=True, k=0.004, mat="cavity")
    eye = part("ojo", "head", 90, "hot", 0.006, (), 0.003)
    eye.box((0.015, -0.385, 1.83), (0.075, 0.014, 0.016), round_=0.007)
    # ---- brazo izquierdo: el muro
    block("hombro_l", "upperarm.l", (0.62, 0.0, 1.88), (0.17, 0.20, 0.15), (0, 24, 8), 520, seed=13)
    block("brazo_l", "upperarm.l", (0.69, 0.02, 1.57), (0.095, 0.11, 0.12), (0, -26, 0), 260, "dark", seed=14)
    block("ante_l", "lowerarm.l", (0.83, 0.0, 1.15), (0.12, 0.12, 0.17), (0, -12, 0), 340, seed=15)
    block("puno_l", "hand.l", (0.87, -0.06, 0.86), (0.105, 0.11, 0.09), (0, -10, 0), 260, "dark", seed=16)
    w = part("muro", "lowerarm.l", 1900, "stone", 0.012, ((0.008, 14, 6), (0.017, 4.5, 7)), 0.008)
    w.box((1.00, -0.28, 1.02), (0.34, 0.085, 0.66), (0, 0, -6), round_=0.035, chisel=12, seed=17)
    for x, h in ((0.74, 0.12), (1.01, 0.07), (1.24, 0.16)):             # almenas desparejas
        w.box((x, -0.28, 1.66 + h * 0.6), (0.085, 0.08, h), (0, (x - 1) * 14, -6), round_=0.02, chisel=4, seed=int(x * 9))
    for z in (0.70, 1.02, 1.34):                                         # juntas de mampostería
        w.box((1.0, -0.37, z), (0.34, 0.025, 0.012), (0, 0, -6), round_=0.006, sub=True, k=0.005, mat="dark")
    for x, z in ((0.88, 0.86), (1.12, 1.18), (0.92, 1.50)):
        w.box((x, -0.37, z), (0.012, 0.025, 0.15), (0, 0, -6), round_=0.006, sub=True, k=0.005, mat="dark")
    band = part("flejes", "lowerarm.l", 420, "iron", 0.008, ((0.002, 30, 2),))
    for z in (0.50, 1.55):
        band.box((1.00, -0.375, z), (0.355, 0.016, 0.040), (0, 0, -6), round_=0.010)
    # ---- brazo derecho: el martillo
    block("hombro_r", "upperarm.r", (-0.70, 0.0, 1.93), (0.23, 0.25, 0.19), (0, -20, -6), 800, seed=18)
    block("brazo_r", "upperarm.r", (-0.71, 0.02, 1.57), (0.11, 0.12, 0.13), (0, 26, 0), 300, "dark", seed=19)
    block("quita_hueco:ante_r", "lowerarm.r", (-0.86, 0.0, 1.15), (0.15, 0.16, 0.19), (0, 13, 0), 520, seed=20)
    block("puno_r", "hand.r", (-0.90, -0.08, 0.89), (0.12, 0.125, 0.085), (0, 8, 0), 260, "dark", seed=21)
    haft = part("mango", "hand.r", 260, "iron", 0.008, ((0.003, 30, 2),))
    haft.cap((-0.90, -0.09, 0.98), (-0.93, -0.14, 0.58), 0.052, 0.062)
    head = block("maza", "hand.r", (-0.95, -0.17, 0.47), (0.19, 0.33, 0.19), (8, 0, 0), 1100, seed=22)
    head.box((-0.95, -0.50, 0.43), (0.21, 0.07, 0.21), (8, 0, 0), round_=0.025, chisel=8, seed=23)
    head.box((-0.95, 0.16, 0.52), (0.15, 0.06, 0.15), (8, 0, 0), round_=0.025, chisel=6, seed=24)
    ring = part("zuncho", "hand.r", 300, "bronze", 0.008, ((0.002, 30, 2),))
    for y in (-0.36, 0.0):
        ring.box((-0.95, y, 0.475 - y * 0.14), (0.205, 0.028, 0.205), (8, 0, 0), round_=0.012)
    # ---- piernas cortas y gruesas
    for s, x in (("l", 1), ("r", -1)):
        block(f"muslo_{s}", f"upperleg.{s}", (x * 0.29, -0.03, 0.73), (0.11, 0.12, 0.125), (0, -x * 8, 0), 300, "dark", seed=25 + x)
        block(f"canilla_{s}", f"lowerleg.{s}", (x * 0.355, -0.01, 0.38), (0.165, 0.18, 0.15), (0, -x * 5, x * 6), 520, seed=28 + x)
        ft = block(f"pie_{s}", f"foot.{s}", (x * 0.38, -0.03, 0.112), (0.17, 0.22, 0.095), (0, 0, x * 8), 380, cuts=8, seed=31 + x)
        ft.box((x * 0.42, -0.24, 0.078), (0.12, 0.08, 0.06), (0, 0, x * 12), round_=0.025, chisel=4, seed=34)
    # ---- piedras sueltas que orbitan
    rocks = ((0.10, -0.30, 1.30, 0.045, "chest"), (-0.12, 0.30, 1.92, 0.055, "chest"), (0.52, -0.06, 2.10, 0.06, "chest"),
             (-0.60, 0.02, 1.33, 0.05, "upperarm.r"), (0.56, -0.02, 1.28, 0.04, "upperarm.l"), (0.14, 0.22, 2.30, 0.04, "chest"))
    for i, (x, y, z, r, bone) in enumerate(rocks):
        block(f"canto{i}", bone, (x, y, z), (r, r * 0.9, r * 1.15), (i * 23, i * 41, i * 17), 80, cuts=8, seed=40 + i, voxel=0.008)

    # ---- hielo: agujas que crecen y placas de escarcha
    rng = np.random.default_rng(7)
    ice = []

    def spikes(bone, base, direction, n, length, r, spread):
        for i in range(n):
            o = rng.uniform(-spread, spread, 3) * (1, 1, 0.3)
            d = np.array(direction, float) + rng.uniform(-0.35, 0.35, 3)
            a = np.array(base, float) + o
            ice.append(sdf.shard(f"hielo:p{len(ice)}", a - d * 0.05, a + d / np.linalg.norm(d) * length * rng.uniform(0.55, 1.15),
                                 r * rng.uniform(0.7, 1.2), bone, "ice", seg=5, seed=len(ice)))
    spikes("chest", (-0.36, 0.14, 2.38), (-0.45, 0.2, 1), 9, 0.46, 0.085, 0.12)
    spikes("chest", (0.02, 0.12, 2.14), (0, 0.45, 1), 6, 0.30, 0.06, 0.14)
    spikes("upperarm.r", (-0.85, 0.02, 2.06), (-1, 0, 0.75), 7, 0.36, 0.07, 0.09)
    spikes("upperarm.l", (0.68, 0.02, 2.0), (0.6, 0.1, 1), 4, 0.22, 0.05, 0.06)
    spikes("lowerarm.l", (1.24, -0.28, 1.55), (0.8, -0.1, 0.8), 5, 0.34, 0.06, 0.05)
    spikes("lowerarm.l", (0.95, -0.28, 1.73), (0.0, 0, 1), 5, 0.22, 0.045, 0.14)
    spikes("hand.r", (-0.95, -0.34, 0.38), (0, -0.2, -0.6), 5, 0.15, 0.040, 0.08)
    spikes("hand.r", (-1.10, -0.2, 0.55), (-1, -0.1, 0.25), 5, 0.22, 0.055, 0.08)
    spikes("head", (0, -0.42, 1.73), (0, -0.1, -1), 4, 0.13, 0.022, 0.07)
    c.sheet(ice)
    for name, bone, at, half, rot in (("placa_r", "upperarm.r", (-0.80, -0.20, 1.98), (0.14, 0.035, 0.15), (14, -20, 15)),
                                      ("placa_m", "lowerarm.l", (1.10, -0.39, 0.75), (0.17, 0.03, 0.26), (0, 10, -6)),
                                      ("placa_c", "chest", (-0.33, -0.33, 1.68), (0.12, 0.03, 0.15), (10, 12, -5))):
        p = part(f"hielo:{name}", bone, 260, "ice", 0.008, ((0.008, 16, 2),), 0.008)
        p.box(at, half, rot, round_=0.012, chisel=12, seed=len(name))

    # ---- pantano: repisas de hongos, raíces que cosen los bloques, barro que chorrea
    for i, (x, y, z, r, bone) in enumerate(((-0.62, 0.02, 2.14, 0.19, "upperarm.r"), (-0.30, 0.18, 2.44, 0.14, "chest"),
                                            (0.10, 0.16, 2.22, 0.10, "chest"), (0.62, 0.06, 2.05, 0.11, "upperarm.l"),
                                            (0.82, -0.28, 1.76, 0.09, "lowerarm.l"), (-0.95, -0.02, 0.70, 0.12, "hand.r"))):
        stem = part(f"pantano:tallo{i}", bone, 110, "root", 0.01)
        stem.cap((x, y, z - 0.14), (x, y, z + 0.03), r * 0.32, r * 0.22)
        cap = part(f"pantano:sombrero{i}", bone, 260, "fungus", 0.009, ((0.012, 14, 3),))
        cap.ell((x, y, z + 0.06), (r, r * 1.05, r * 0.45), (rng.uniform(-18, 18), rng.uniform(-20, 20), 0))
        cap.ell((x, y, z + 0.02), (r * 0.8, r * 0.85, r * 0.3), sub=True, k=0.005, mat="gill")

    def vine(tag, bone, a, b, r, rad, mat="root", turns=11):
        a, b = np.array(a, float), np.array(b, float)
        d = (b - a) / np.linalg.norm(b - a)
        u = np.cross(d, (1, 0.1, 0.2))
        u /= np.linalg.norm(u)
        w = np.cross(d, u)
        pts = [a + (b - a) * q + (u * np.cos(q * turns) + w * np.sin(q * turns)) * r for q in np.linspace(0, 1, 18)]
        return sdf.tube(tag, pts, list(np.linspace(rad, rad * 0.35, 18)), bone, mat, seg=5)

    def hang(tag, bone, at, L, mat, rad=0.026):
        x, y, z = at
        return sdf.tube(tag, [(x, y, z), (x * 1.02, y - 0.02, z - L * 0.4), (x * 1.02, y - 0.02, z - L * 0.75), (x * 1.02, y - 0.02, z - L)],
                        [rad, rad * 0.5, rad * 0.25, rad * 0.7], bone, mat, seg=4)
    wet = [vine("pantano:r0", "upperarm.r", (-0.66, 0.0, 2.02), (-0.76, 0.0, 1.46), 0.19, 0.032),
           vine("pantano:r1", "lowerarm.r", (-0.82, 0.0, 1.34), (-0.90, 0.0, 0.96), 0.19, 0.028),
           vine("pantano:r2", "chest", (-0.42, -0.14, 1.34), (0.40, -0.20, 1.90), 0.14, 0.030),
           vine("pantano:r3", "lowerleg.l", (0.32, -0.06, 0.56), (0.37, 0.02, 0.16), 0.20, 0.026)]
    for i, (bone, at, L) in enumerate((("lowerarm.l", (0.72, -0.37, 1.66), 0.55), ("lowerarm.l", (0.96, -0.38, 1.02), 0.42),
                                       ("lowerarm.l", (1.22, -0.37, 1.50), 0.62), ("chest", (-0.42, -0.28, 1.42), 0.34),
                                       ("chest", (0.30, -0.30, 1.44), 0.30), ("head", (-0.08, -0.47, 1.76), 0.20),
                                       ("head", (0.09, -0.47, 1.75), 0.28), ("upperarm.r", (-0.84, -0.18, 1.86), 0.44),
                                       ("hips", (-0.18, -0.19, 0.98), 0.36), ("hips", (0.20, -0.18, 0.98), 0.28),
                                       ("hand.r", (-1.10, -0.40, 0.40), 0.24), ("chest", (0.38, 0.24, 1.56), 0.50))):
        wet.append(hang(f"pantano:barro{i}", bone, at, L, "mud"))
    c.sheet(wet)

    # ---- vacío: pecho, lomo y antebrazo derecho partidos; los pedazos flotan alrededor del núcleo al aire
    for i, (bone, at, half) in enumerate((("chest", (-0.46, -0.20, 1.76), (0.09, 0.07, 0.11)), ("chest", (-0.24, -0.34, 1.42), (0.08, 0.05, 0.08)),
                                          ("chest", (-0.52, -0.08, 1.42), (0.06, 0.07, 0.09)), ("chest", (-0.56, 0.18, 2.42), (0.11, 0.12, 0.09)),
                                          ("chest", (-0.18, 0.16, 2.42), (0.08, 0.09, 0.07)), ("lowerarm.r", (-1.04, -0.06, 1.28), (0.08, 0.09, 0.10)),
                                          ("lowerarm.r", (-0.76, -0.10, 1.10), (0.07, 0.06, 0.08)), ("lowerarm.r", (-0.98, 0.14, 1.02), (0.06, 0.06, 0.09)))):
        block(f"vacio:trozo{i}", bone, at, half, (i * 29, i * 37, i * 13), 150, "stone", cuts=8, seed=60 + i, voxel=0.009)
    hole = []
    for i in range(22):
        bone, ctr = (("chest", (-0.34, -0.16, 1.62)), ("lowerarm.r", (-0.90, -0.02, 1.18)), ("chest", (-0.36, 0.14, 2.30)))[i % 3]
        a = np.array(ctr) + rng.uniform(-0.22, 0.22, 3)
        d = rng.uniform(-1, 1, 3) + (0, 0, 1.2)
        hole.append(sdf.shard(f"vacio:esq{i}", a, a + d / np.linalg.norm(d) * rng.uniform(0.09, 0.2), 0.036, bone, "void", seed=i))
    for i, (z, r) in enumerate(((2.46, 0.26), (2.56, 0.16))):
        ring = [(r * np.cos(a), -0.12 + r * 0.5 * np.sin(a), z + r * 0.25 * np.sin(a)) for a in np.linspace(0, math.tau, 25)[:-1]]
        hole.append(sdf.tube(f"vacio:aro{i}", ring, 0.014, "chest", "vglow", seg=4, closed=True))
    c.sheet(hole)

    # ---- musgo: un árbol torcido en el lomo, matas de hojas en hombros, cabeza y muro, lianas
    tree = part("musgo:arbol", "chest", 800, "root", 0.012, ((0.006, 20, 2),), 0.02)
    tree.limb([(-0.20, 0.14, 2.10), (-0.34, 0.20, 2.46), (-0.22, 0.22, 2.72), (-0.34, 0.20, 2.98)], [0.10, 0.072, 0.048, 0.018])
    tree.limb([(-0.34, 0.20, 2.46), (-0.62, 0.26, 2.62), (-0.70, 0.40, 2.84)], [0.052, 0.032, 0.008])
    tree.limb([(-0.22, 0.22, 2.72), (0.08, 0.18, 2.86), (0.22, 0.22, 3.04)], [0.036, 0.022, 0.006])
    for i, (bone, at, r) in enumerate((("chest", (-0.34, 0.20, 2.98), 0.17), ("chest", (-0.70, 0.40, 2.86), 0.13),
                                       ("chest", (0.22, 0.22, 3.04), 0.12), ("upperarm.r", (-0.76, 0.02, 2.13), 0.15),
                                       ("upperarm.l", (0.64, 0.02, 2.05), 0.11), ("head", (0.02, -0.28, 1.98), 0.10),
                                       ("lowerarm.l", (1.04, -0.27, 1.74), 0.15), ("chest", (0.10, 0.12, 2.20), 0.12))):
        m = part(f"musgo:mata{i}", bone, 230, "leaf", 0.011, ((0.035, 16, 5),), 0.03)
        for dx, dz, f in ((0.0, 0.0, 1.0), (-0.6, -0.15, 0.7), (0.6, -0.1, 0.65)):
            m.ell(np.array(at) + (dx * r, 0, dz * r), (r * f, r * f * 0.9, r * f * 0.6))
    green = [vine("musgo:l0", "upperarm.l", (0.66, 0.0, 1.98), (0.72, 0.02, 1.44), 0.15, 0.022, "leaf"),
             vine("musgo:l1", "lowerleg.r", (-0.32, -0.06, 0.56), (-0.37, 0.02, 0.16), 0.20, 0.024, "root")]
    for i, (bone, at, L) in enumerate((("lowerarm.l", (0.78, -0.37, 1.70), 0.72), ("lowerarm.l", (1.14, -0.38, 1.66), 0.50),
                                       ("upperarm.r", (-0.90, -0.08, 2.04), 0.66), ("upperarm.r", (-0.62, -0.24, 1.96), 0.40),
                                       ("chest", (-0.30, 0.34, 2.36), 0.80), ("chest", (0.30, -0.28, 1.86), 0.36))):
        green.append(hang(f"musgo:liana{i}", bone, at, L, "leaf", 0.022))
    c.sheet(green)

    # ---- El Primer Guardia: aro de runas a la espalda, corona rota de oro, brazales y estandarte entre las piernas
    halo = part("primero:aro", "chest", 620, "gold", 0.01, ((0.003, 24, 2),), 0.008)
    halo.torus((0, 0.42, 2.12), 0.68, 0.035, (90, 0, 0))
    halo.torus((0, 0.42, 2.12), 0.52, 0.018, (90, 0, 0))
    for i, a in enumerate(np.linspace(-2.2, 2.2, 7)):
        x, z = 0.80 * math.sin(a), 2.12 + 0.80 * math.cos(a)
        st = block(f"primero:runa{i}", "chest", (x, 0.42, z), (0.065, 0.045, 0.12), (0, math.degrees(a), 0), 130, "stone", cuts=5,
                   seed=70 + i, voxel=0.009)
        st.box((x, 0.37, z), (0.012, 0.02, 0.07), (0, math.degrees(a), 0), round_=0.004, sub=True, k=0.003, mat="rune")
    crown = part("primero:corona", "head", 420, "gold", 0.007, ((0.002, 30, 2),), 0.006)
    crown.torus((0, -0.31, 1.95), 0.15, 0.022, (8, 0, 0))
    for i, (a, h) in enumerate(((-1.4, 0.10), (-0.7, 0.20), (0.0, 0.28), (0.7, 0.13), (1.4, 0.19), (2.5, 0.08))):
        x, y = 0.15 * math.sin(a), -0.31 - 0.15 * math.cos(a)
        crown.cap((x, y, 1.95), (x * 1.3, -0.31 + (y + 0.31) * 1.3, 1.95 + h), 0.026, 0.004)
    brace = part("primero:brazal", "lowerarm.r", 260, "gold", 0.009, ((0.002, 30, 2),))
    brace.box((-0.86, 0.0, 1.15), (0.165, 0.175, 0.04), (0, 13, 0), round_=0.015)
    c.sheet(sdf.cloth("primero:estandarte", lambda u, k: ((u - 0.5) * 0.34 * (1 - 0.2 * k), -0.25 - 0.04 * k, 1.02 - 0.66 * k),
                      10, 14, lambda p, u, k: {"hips": 1.0}, "banner", ragged=0.3, seed=24, holes=0.08))

    # ---- élite: corona de menhires sobre la joroba, segunda pica en la maza, espolones en el muro
    for i, (x, z, h) in enumerate(((-0.46, 2.66, 0.19), (-0.22, 2.74, 0.15), (0.03, 2.60, 0.21), (0.27, 2.70, 0.13), (0.50, 2.66, 0.17))):
        p = block(f"elite:menhir{i}", "chest", (x, 0.14, z), (0.055, 0.06, h), (-10, x * 34, i * 20), 150, "dark", cuts=6,
                  taper=0.55, seed=50 + i, voxel=0.008)
        p.box((x, 0.072, z), (0.010, 0.02, h * 0.5), (-10, x * 34, 0), sub=True, k=0.003, mat="core")
    for i, (bone, a, b, r) in enumerate((("hand.r", (-1.10, -0.20, 0.50), (-1.36, -0.24, 0.56), 0.09),
                                         ("hand.r", (-0.95, -0.50, 0.44), (-0.95, -0.80, 0.40), 0.11),
                                         ("lowerarm.l", (1.28, -0.30, 1.28), (1.55, -0.34, 1.40), 0.075),
                                         ("lowerarm.l", (1.28, -0.30, 0.72), (1.55, -0.34, 0.74), 0.075),
                                         ("upperarm.r", (-0.78, 0.0, 2.08), (-0.98, 0.04, 2.55), 0.11),
                                         ("upperarm.l", (0.66, 0.0, 1.98), (0.80, 0.02, 2.32), 0.075))):
        p = part(f"elite:pica{i}", bone, 170, "bronze", 0.008, ((0.003, 24, 2),), 0.006)
        p.cap(a, b, r, 0.006)

    c.clips = lambda rig: bp.clips(rig, pose, ground=c.ground)
    return c


def pose(name, t, x):
    """Pesado: se apoya en el martillo, arrastra la pierna derecha, los golpes cargan mucho antes de caer."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    P.spine, P.head = E(0.07), E(0.05)
    P.hand["l"], P.hand["r"] = v(0.03, -0.02, 0), v(-0.03, -0.02, 0)

    def both(dx, dy, dz):  # manos espejadas
        P.hand["l"], P.hand["r"] = v(dx, dy, dz), v(-dx, dy, dz)
    if name == "idle":
        b = s(TAU * t)
        P.off = v(0.012 * s(TAU * t + 1), 0, -0.025 + 0.018 * b)
        P.chest = E(0.025 * b, 0.02 * s(TAU * t + 2))
        P.head = E(0.06 - 0.03 * b, 0.22 * s(TAU * t - 1) * max(0, s(TAU * t)))
        P.hand["l"] = v(0.02, -0.02, 0.012 * b)
        P.hand["r"] = v(-0.03, -0.03, -0.015 * b)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp = 0.34 if fast else 0.26
        ly, lz = bp.step(t, 0.58, amp, 0.17)
        ry, rz = bp.step(t + 0.5, 0.72, amp, 0.035)                  # la derecha no despega: arrastra
        P.foot["l"], P.foot["r"] = v(0, ly, lz), v(0, ry, rz)
        P.off = v(0.075 * s(TAU * t), 0, -0.075 + 0.045 * abs(s(TAU * t)))
        P.hips = E(0, 0.09 * s(TAU * t + 0.5), 0.045 * s(TAU * t))
        P.spine = E(0.14 if fast else 0.09)
        P.chest = E(0.05 + 0.03 * s(2 * TAU * t), -0.14 * s(TAU * t + 0.5), -0.05 * s(TAU * t))
        P.head = E(-0.10, 0.09 * s(TAU * t))
        P.hand["l"] = v(0.03, 0.16 * s(TAU * t), 0.02 * s(2 * TAU * t))
        P.hand["r"] = v(-0.06, 0.20 + 0.06 * s(TAU * t + 2.6), -0.10)  # el martillo va atrás, raspando
        P.sole["r"] = 0.10 * max(0, s(TAU * t))
    elif name == "attack_a":  # golpe: martillo arriba y atrás, cae adelante
        up = arc(x, (0, 0), (0.45, 0.6), (0.8, 1), (0.9, 1), (1.0, 0), (1.45, 0))
        down = arc(x, (0, 0), (0.9, 0), (1.0, 1), (1.2, 1), (1.45, 0))
        P.hand["r"] = v(-0.03, -0.02, 0) + up * v(-0.28, 0.22, 1.50) + down * v(0.42, -0.60, 0.34)
        P.wrist["r"] = E(-0.9 * up - 0.3 * down)
        P.hand["l"] = v(0.10, -0.06, 0.05) * up + v(0.14, 0.05, 0.10) * down + v(0.03, -0.02, 0)
        P.spine = E(0.07 - 0.22 * up + 0.34 * down)
        P.chest = E(-0.12 * up + 0.22 * down, -0.42 * up + 0.30 * down)
        P.hips = E(0, -0.15 * up + 0.12 * down)
        P.off = v(0, 0.08 * up - 0.14 * down, -0.04 * up - 0.16 * down)
        P.foot["l"] = v(0, -0.22 * down - 0.1 * up, 0.14 * up * (1 - down) * (x < 1.0))
    elif name == "attack_b":  # escudazo: el muro barre de afuera hacia adentro
        back = arc(x, (0, 0), (0.6, 1), (0.85, 1.05), (1.0, 0), (1.45, 0))
        swing = arc(x, (0, 0), (0.85, 0), (1.02, 1), (1.2, 1.05), (1.45, 0))
        P.chest = E(0.08 * swing, 0.75 * back - 0.70 * swing)
        P.hips = E(0, 0.22 * back - 0.22 * swing)
        P.spine = E(0.07 + 0.10 * swing)
        P.hand["l"] = v(0.03, -0.02, 0) + back * v(0.30, 0.20, 0.42) + swing * v(-0.12, -0.55, 0.50)
        P.hand["r"] = v(-0.03, -0.02, 0) + back * v(-0.10, -0.25, 0.1) + swing * v(-0.22, 0.30, 0.15)
        P.off = v(0.06 * back - 0.08 * swing, 0.05 * back - 0.10 * swing, -0.08 * max(back, swing))
        P.foot["r"] = v(-0.10 * swing, 0.18 * swing, 0)
        P.head = E(0.05, -0.45 * back + 0.35 * swing)
    elif name == "attack_c":  # embestida: se agazapa tras el muro y carga
        k = arc(x, (0, 0), (0.55, 1), (1.3, 1), (1.45, 0))
        run = max(0.0, x - 0.8) / 0.55
        P.spine, P.chest = E(0.07 + 0.30 * k), E(0.16 * k, -0.45 * k)
        P.head = E(-0.30 * k, 0.40 * k)
        P.off = v(0, -0.08 * k, -0.17 * k)
        P.hand["l"] = v(0.03, -0.02, 0) + k * v(-0.30, -0.42, 0.34)
        P.hand["r"] = v(-0.03, -0.02, 0) + k * v(-0.12, 0.42, 0.05)
        for side, ph in (("l", 0.0), ("r", 0.5)):
            dy, dz = bp.step(run * 1.4 + ph, 0.6, 0.30, 0.15) if 0.8 < x < 1.35 else (-0.18 * k * (side == "l"), 0.0)
            P.foot[side] = v(0, dy, dz)
    elif name in ("cast", "summon"):  # planta el muro y ofrece el núcleo
        k = arc(t, (0, 0), (0.55, 1), (0.8, 1), (1, 0))
        hit = arc(t, (0, 0), (0.55, 0), (0.69, 1), (1, 0))
        P.chest = E(-0.24 * k + 0.20 * hit)
        P.head = E(-0.30 * k)
        both(0.03 + 0.30 * k, -0.02 - 0.10 * k, 0.45 * k - 0.25 * hit)
        P.off = v(0, 0, -0.09 * k)
    elif name == "cast_big":  # se abre entero y golpea el suelo con las dos manos
        up = arc(x, (0, 0), (0.75, 1), (0.9, 1), (1.0, 0), (1.45, 0))
        down = arc(x, (0, 0), (0.9, 0), (1.02, 1), (1.2, 1), (1.45, 0))
        both(0.03 + 0.26 * up, -0.02 + 0.10 * up - 0.45 * down, 1.10 * up + 0.42 * down)
        P.hand["l"][2] += 0.17 * down
        P.spine = E(0.07 - 0.28 * up + 0.36 * down)
        P.chest = E(-0.18 * up + 0.24 * down)
        P.head = E(-0.35 * up + 0.15 * down)
        P.off = v(0, 0, 0.02 * up - 0.24 * down)
        for side, sx in (("l", 1), ("r", -1)):
            P.foot[side] = v(sx * 0.08 * (up + down), 0, 0)
    elif name == "taunt":  # golpea el muro con la maza, dos veces
        up = arc(t, (0, 0), (0.18, 1), (0.82, 1), (1, 0))
        bang = arc(t, (0, 0), (0.22, 0), (0.38, 1), (0.5, 0.15), (0.66, 1), (0.82, 0), (1, 0))
        P.hand["r"] = v(-0.03, -0.02, 0) + up * v(-0.05, -0.30, 0.55) + bang * v(0.55, -0.20, 0.0)
        P.hand["l"] = v(0.03, -0.02, 0) + up * v(-0.18, -0.34, 0.35)
        P.chest = E(-0.14 * up, -0.20 * up + 0.34 * bang)
        P.head = E(-0.28 * up + 0.20 * bang)
        P.off = v(0, 0, -0.07 * up)
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        P.spine, P.chest = E(0.07 - 0.14 * k), E(-0.12 * k, 0.16 * k)
        P.head = E(0.05 - 0.25 * k, -0.2 * k)
        P.off = v(0, 0.08 * k, -0.04 * k)
        both(0.03 + 0.08 * k, 0.04 * k, 0.05 * k)
    elif name == "stagger":
        k = arc(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0))
        P.spine, P.chest = E(0.07 + 0.22 * k, 0, 0.14 * k * s(t * 8)), E(0.20 * k, 0.2 * k * s(t * 6))
        P.head = E(0.35 * k, 0.3 * k * s(t * 11))
        P.off = v(0.06 * k * s(t * 7), 0.10 * k, -0.20 * k)
        both(0.03 + 0.14 * k, -0.02, 0.28 * k)
        P.foot["r"] = v(0, 0.22 * k, 0)
    elif name == "block":
        k = min(1.0, t * 1.6)
        P.chest = E(0.10 * k, -0.35 * k)
        P.hand["l"] = v(0.03, -0.02, 0) + k * v(-0.42, -0.40, 0.45)
        P.hand["r"] = v(-0.03, -0.02, 0) + k * v(0.0, 0.2, 0.1)
        P.off = v(0, 0, -0.14 * k)
        P.head = E(0.15 * k, 0.3 * k)
    elif name == "dodge":
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        P.off = v(0, 0.14 * k, -0.10 * k)
        P.chest = E(-0.16 * k)
        P.foot["l"], P.foot["r"] = v(0, 0.14 * k, 0.07 * k), v(0, 0.22 * k, 0.02 * k)
    elif name == "death":  # las rodillas ceden y los bloques se desploman hacia adelante
        k = arc(x, (0, 0), (0.55, 1), (1.7, 1))
        f = arc(x, (0, 0), (0.55, 0), (1.2, 1), (1.3, 0.94), (1.45, 1), (1.7, 1))
        P.off = v(0, -0.10 * f, -0.40 * k - 0.16 * f)
        P.hips = E(0.45 * f, 0, 0.20 * f)
        P.spine = E(0.07 + 0.35 * f, 0.2 * f, 0.15 * k)
        P.chest = E(0.45 * f, 0.25 * f, 0.10 * f)
        P.head = E(0.55 * f + 0.2 * k, 0.4 * f)
        P.hand["l"] = v(0.03 + 0.25 * f, -0.02 - 0.20 * f, 0.20 * f)
        P.hand["r"] = v(-0.03 - 0.30 * f, -0.02 - 0.25 * f, 0.25 * f)
        P.foot["l"], P.foot["r"] = v(0.10 * k, -0.08 * k, 0), v(-0.08 * k, 0.25 * k, 0)
    elif name == "spawn":  # sube de la tierra: primero el martillo, después se endereza
        k = arc(x, (0, 0), (1.1, 1), (1.7, 1))
        g = arc(x, (0, 0), (0.7, 0), (1.4, 1), (1.7, 1))
        P.root_off = v(0.02 * s(x * 40) * (1 - k), 0, -1.9 * (1 - k))
        P.spine = E(0.07 + 0.45 * (1 - g))
        P.chest = E(0.30 * (1 - g))
        P.head = E(0.5 * (1 - g) - 0.25 * arc(x, (0, 0), (1.3, 0), (1.45, 1), (1.7, 0)))
        P.hand["r"] = v(-0.03, -0.02, 0) + v(-0.15, -0.35, 1.3) * arc(x, (0, 1), (0.8, 1), (1.3, 0), (1.7, 0))
        P.off = v(0, 0, -0.18 * (1 - g))
    return P
