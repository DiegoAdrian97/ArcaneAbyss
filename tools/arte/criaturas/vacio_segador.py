"""Segador de grietas: cuatro patas, las delanteras son dos guadañas de obsidiana plegadas como mantis; cuello largo,
cabeza en cuña partida en vertical y espinas que flotan sobre el lomo (las clava en attack_b)."""
import math

import numpy as np

import core
import sdf
import vacio_util as vu
from bipedo import E, v
from vacio_util import TAU, x_

SPIKES = ((-0.02, -0.20, 1.13, 0.20), (0.05, -0.05, 1.14, 0.27), (-0.05, 0.09, 1.10, 0.30), (0.05, 0.22, 1.04, 0.25),
          (-0.03, 0.35, 0.99, 0.20), (0.02, 0.48, 0.92, 0.15))
B = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.40, 0.68), (0, 0.55, 0.68)),
    "chest": ("hips", (0, 0.08, 0.74), (0, -0.26, 0.82)),
    "neck1": ("chest", (0, -0.30, 0.86), (0, -0.47, 1.05)),
    "neck2": ("neck1", (0, -0.47, 1.05), (0, -0.66, 1.14)),
    "head": ("neck2", (0, -0.66, 1.14), (0, -0.98, 1.06)),
    "jaw_l": ("head", (0.025, -0.68, 1.14), (0.04, -0.98, 1.06)),
    "jaw_r": ("head", (-0.025, -0.68, 1.14), (-0.04, -0.98, 1.06)),
    "cola1": ("hips", (0, 0.55, 0.68), (0, 0.82, 0.74)),
    "cola2": ("cola1", (0, 0.82, 0.74), (0, 1.08, 0.70)),
}
for S, x in (("l", 1), ("r", -1)):
    B.update({
        f"brazo_{S}": ("chest", (x * 0.14, -0.22, 0.86), (x * 0.31, 0.02, 1.02)),
        f"ante_{S}": (f"brazo_{S}", (x * 0.31, 0.02, 1.02), (x * 0.30, -0.46, 0.15)),
        f"hoja_{S}": (f"ante_{S}", (x * 0.30, -0.46, 0.15), (x * 0.33, -0.55, 0.95)),
        f"muslo_{S}": ("hips", (x * 0.15, 0.42, 0.66), (x * 0.28, 0.20, 0.44)),
        f"cana_{S}": (f"muslo_{S}", (x * 0.28, 0.20, 0.44), (x * 0.26, 0.62, 0.27)),
        f"pie_{S}": (f"cana_{S}", (x * 0.26, 0.62, 0.27), (x * 0.27, 0.44, 0.04)),
    })
for i, (x, y, z, h) in enumerate(SPIKES):
    B[f"esp{i}"] = ("chest" if y < 0.3 else "hips", (x, y, z), (x, y + h * 0.5, z + h * 0.8))


def build(cid="segador_grietas"):
    c = core.Creature(cid, tex=1024, emis=5.0)
    c.propio, c.outward, c.ligero = True, True, True
    c.regional, c.apagados = True, ["elite"]
    c.bones = B
    c.hands = ("hoja_r", "hoja_l")
    c.mouth, c.centre = (0, -0.98, 1.08), (0, -0.1, 0.75)
    c.mats = vu.mats()
    H = lambda n: np.array(B[n][1], float)

    # ---- tronco: tórax en quilla, cintura de avispa y abdomen facetado
    b = c.body("torso", 0.008, 2000, "crack", bone="chest", k=0.035, blend=0.035, noise=((0.004, 20, 2),))
    b.ell((0, -0.16, 0.82), (0.15, 0.22, 0.17), (18, 0, 0), bone="chest")
    b.cap((0, -0.02, 0.77), (0, 0.28, 0.70), 0.075, 0.055, bone="chest")
    b.ell((0, 0.43, 0.68), (0.145, 0.19, 0.13), (-8, 0, 0), bone="hips")
    b.limb([(0, 0.55, 0.69), (0, 0.82, 0.74), (0, 1.10, 0.70)], [0.075, 0.042, 0.008], ["cola1", "cola2"])
    for i, (y, z) in enumerate(((-0.02, 0.83), (0.07, 0.81), (0.16, 0.79), (0.25, 0.77))):  # anillos de la cintura
        b.ell((0, y, z - 0.02), (0.085 - i * 0.006, 0.038, 0.075 - i * 0.005), bone="chest" if i < 3 else "hips", mat="obs", k=0.006)
    pl = c.body("placas", 0.006, 750, "obs", bone="chest", k=0.006, blend=0.03, sharp=35, noise=())
    for y, z, w, bone in ((-0.24, 0.98, 0.11, "chest"), (-0.11, 0.99, 0.13, "chest"), (0.37, 0.80, 0.12, "hips"), (0.50, 0.77, 0.09, "hips")):
        pl.box((0, y, z), (w, 0.075, 0.022), (-16, 0, 0), round_=0.012, chisel=7, seed=int(y * 90) + 50, bone=bone)
    neck = c.body("cuello", 0.006, 900, "obs", bone="neck1", k=0.012, blend=0.025, noise=((0.002, 30, 3),))
    neck.limb([(0, -0.28, 0.86), (0, -0.47, 1.05), (0, -0.67, 1.14)], [0.072, 0.048, 0.042], ["neck1", "neck2"])
    for i in range(6):
        u = (i + 0.5) / 6
        a, z = (-0.28 - 0.39 * u), float(np.interp(u, (0, 0.5, 1), (0.86, 1.06, 1.14)))
        neck.ell((0, a, z), (0.062 - 0.02 * u, 0.024, 0.062 - 0.018 * u), (35 - 30 * u, 0, 0),
                 bone="neck1" if u < 0.5 else "neck2", mat="crack", k=0.004)
    # ---- cabeza: cuña partida en vertical, luz adentro y dientes de marfil
    base = vu.rigid(c, "nuca", "head", 320, "obs", 0.0055)
    base.ell((0, -0.68, 1.14), (0.085, 0.07, 0.085))
    base.cap((0, -0.70, 1.14), (0, -0.88, 1.09), 0.022, 0.008, mat="glow")
    teeth = []
    for S, x in (("l", 1), ("r", -1)):
        g = vu.rigid(c, f"cuna_{S}", f"jaw_{S}", 520, "obs", 0.0055, 0.008, ((0.0015, 35, 4),), sharp=35)
        g.limb([(x * 0.058, -0.69, 1.155), (x * 0.052, -0.85, 1.115), (x * 0.012, -1.04, 1.05)], [0.082, 0.052, 0.006], squash=(0.62, 1, 1.2))
        g.box((x * 0.13, -0.80, 1.13), (0.05, 0.30, 0.20), (0, 0, x * 10), round_=0.005, sub=True, k=0.004)
        g.box((-x * 0.042, -0.90, 1.11), (0.05, 0.22, 0.20), round_=0.003, sub=True, k=0.003, mat="dark")
        g.limb([(x * 0.04, -0.66, 1.21), (x * 0.075, -0.58, 1.29), (x * 0.085, -0.45, 1.31)], [0.026, 0.014, 0.002], mat="ivory")
        g.ell((x * 0.070, -0.775, 1.155), (0.012, 0.045, 0.012), (16, 0, x * 8), mat="hot", k=0.002)
        for i in range(5):
            y, z = -0.76 - i * 0.052, 1.085 - i * 0.008
            teeth.append(sdf.shard(f"d{S}{i}", (x * 0.022, y, z), (-x * 0.012, y - 0.012, z - 0.008), 0.009, f"jaw_{S}", "ivory", seed=i))
    c.sheet(teeth)
    # ---- guadañas delanteras y patas traseras
    for S, x in (("l", 1), ("r", -1)):
        sh, el, wr = H(f"brazo_{S}"), H(f"ante_{S}"), H(f"hoja_{S}")
        up = c.body(f"brazo_{S}", 0.006, 420, "obs", bone=f"brazo_{S}", rigid=f"brazo_{S}", k=0.012)
        up.cap(sh, el, 0.058, 0.032)
        up.ell(sh, (0.07, 0.085, 0.085), mat="crack")
        up.ell(el, (0.042, 0.042, 0.042), mat="gold")
        fa = vu.rigid(c, f"ante_{S}", f"ante_{S}", 520, "obs", 0.0055)
        fa.cap(el, wr, 0.040, 0.026)
        fa.cap(el + (wr - el) * 0.18, el + (wr - el) * 0.75, 0.052, 0.030, squash=(0.5, 1, 1), mat="crack")
        fa.cap(el, el + (0, 0.12, 0.09), 0.026, 0.002)
        for t in (0.35, 0.5, 0.65):
            p = el + (wr - el) * t
            fa.cap(p, p + (0, -0.085, 0.005), 0.012, 0.001, mat="ivory", k=0.003)
        ft = vu.rigid(c, f"garra_{S}", f"hoja_{S}", 180, "obs", 0.0055)
        ft.ell(wr, (0.042, 0.048, 0.042), mat="gold")
        ft.cap(wr, wr + (0, -0.075, -0.125), 0.032, 0.008)
        ft.cap(wr, wr + (x * 0.075, 0.01, -0.125), 0.022, 0.006)
        # la hoja: media luna ancha y fina que sube desde el nudillo
        bl = vu.rigid(c, f"filo_{S}", f"hoja_{S}", 900, "obs", 0.0055, 0.008, (), sharp=35)
        pts = [wr, wr + (x * 0.03, -0.21, 0.20), wr + (x * 0.04, -0.26, 0.48), wr + (x * 0.035, -0.15, 0.74), wr + (x * 0.02, 0.07, 0.90)]
        rad = [0.040, 0.092, 0.095, 0.062, 0.003]
        bl.limb(pts, rad, squash=(0.19, 1, 1))
        for i in range(4):                                    # filo interior: la curva hueca
            a, d = pts[i], pts[i + 1]
            bl.limb([a + (0, 0.010, -0.004), d + (0, 0.010, -0.004)], [rad[i] * 0.22, rad[i + 1] * 0.22], squash=(0.45, 1, 1), mat="hot", k=0.002)
        bl.limb([pts[0] + (0, -0.04, 0), pts[1] + (0, -0.07, 0.01), pts[2] + (0, -0.075, 0.01), pts[3] + (0, -0.05, 0.02)],
                [0.014, 0.020, 0.018, 0.008], mat="gold", k=0.003)
        hp, kn, hk, toe = H(f"muslo_{S}"), H(f"cana_{S}"), H(f"pie_{S}"), np.array(B[f"pie_{S}"][2])
        th = vu.rigid(c, f"muslo_{S}", f"muslo_{S}", 300, "crack", 0.0065)
        th.cap(hp, kn, 0.088, 0.038, squash=(0.7, 1, 1))
        sn = vu.rigid(c, f"cana_{S}", f"cana_{S}", 240, "obs")
        sn.cap(kn, hk, 0.042, 0.024)
        sn.ell(kn, (0.036, 0.042, 0.04), mat="gold")
        sn.cap(kn, kn + (0, -0.09, 0.07), 0.024, 0.001)
        fo = vu.rigid(c, f"pie_{S}", f"pie_{S}", 280, "obs", 0.0055)
        fo.cap(hk, toe, 0.028, 0.022)
        fo.cap(toe, toe + (0, -0.12, -0.02), 0.022, 0.003)
        fo.cap(toe, toe + (x * 0.08, -0.06, -0.022), 0.018, 0.003)
        fo.cap(toe, toe + (0, 0.07, -0.022), 0.016, 0.003)
    # ---- espinas que flotan sobre el lomo, con una astilla de luz en la base
    for i, (x, y, z, h) in enumerate(SPIKES):
        a, t = np.array((x, y, z)), np.array(B[f"esp{i}"][2])
        c.sheet(sdf.shard(f"espina{i}", a, a + (t - a) * 1.15, 0.045, f"esp{i}", "obs", seg=5, seed=i),
                sdf.shard(f"brasa{i}", a + (0, 0, 0.02), a - (0, 0.02, 0.075), 0.022, f"esp{i}", "glow", seg=4, seed=i + 7))
    # ---- élite: segunda fila de espinas grandes en abanico y cuernos largos
    for i, (bone, a, d) in enumerate((("chest", (0.17, -0.20, 0.99), (0.22, 0.10, 0.34)), ("chest", (-0.17, -0.20, 0.99), (-0.22, 0.10, 0.34)),
                                      ("hips", (0.13, 0.42, 0.80), (0.20, 0.20, 0.28)), ("hips", (-0.13, 0.42, 0.80), (-0.20, 0.20, 0.28)))):
        c.sheet(sdf.shard(f"elite:pua{i}", a, np.add(a, d), 0.05, bone, "crack", seg=5, seed=i))
    for S, x in (("l", 1), ("r", -1)):
        h = c.body(f"elite:cuerno_{S}", 0.0055, 420, "ivory", bone=f"jaw_{S}", rigid=f"jaw_{S}", k=0.008)
        h.limb([(x * 0.06, -0.70, 1.20), (x * 0.20, -0.66, 1.36), (x * 0.24, -0.50, 1.46), (x * 0.20, -0.34, 1.45)], [0.030, 0.022, 0.012, 0.002])

    c.clips = lambda rig: vu.clips(rig, pose_fn(rig), ground=c.ground, apoyar=("death", "idle", "walk"), hundir=("spawn",))
    return c


def pose_fn(rig):
    hd = lambda n: rig.head[rig.ix[n]]

    def pose(name, t, x):
        P = vu.Pose()
        s = math.sin
        body = v(0, 0, 0)                     # corrimiento de la cadera
        hp, cp, cy, hy = 0.0, 0.0, 0.0, 0.0   # pitch cadera/pecho, yaw pecho/cadera
        n1, n2, hd_, ny, roll, hroll = 0.0, 0.0, 0.0, 0.0, 0.0, 0.0
        jaw = 0.10
        front = dict(l=v(0, 0, 0), r=v(0, 0, 0))   # corrimiento del nudillo
        blade = dict(l=E(0), r=E(0))               # giro de la hoja respecto del mundo
        hind = dict(l=v(0, 0, 0), r=v(0, 0, 0))
        tail = (0.0, 0.0)
        hover, gather = 1.0, 0.0                   # espinas: amplitud de flote, pegadas al lomo
        stab = 0.0                                 # espinas clavadas adelante
        rise = 0.0

        if name == "idle":
            b = s(TAU * t)
            body = v(0.012 * s(TAU * t + 1), 0, -0.02 + 0.014 * b)
            n1, n2, hd_ = 0.05 * b, -0.04 * b, 0.06 * s(TAU * t - 1)
            ny = 0.22 * s(TAU * t) ** 3
            jaw = 0.08 + 0.18 * max(0, s(TAU * 2 * t)) ** 4
            hroll = 0.16 * s(TAU * t + 2) ** 3
            tail = (0.08 * b, 0.25 * s(TAU * t))
        elif name in ("walk", "run"):
            fast = name == "run"
            amp, lift = (0.30, 0.22) if fast else (0.20, 0.12)
            duty = 0.42 if fast else 0.64
            for d, k, ph in ((front, "l", 0.0), (front, "r", 0.5), (hind, "l", 0.55), (hind, "r", 0.05)):
                dy, dz = vu.step(t + ph, duty, amp, lift)
                d[k] = v(0, dy, dz)
            body = v(0.025 * s(TAU * t), 0, (-0.09 if fast else -0.04) + 0.025 * s(TAU * 2 * t))
            cy, hy = 0.10 * s(TAU * t), -0.08 * s(TAU * t)
            cp = 0.10 if fast else 0.03
            n1, n2 = (0.35, 0.05) if fast else (0.14, 0.04)
            hd_ = -0.20 if fast else -0.06
            ny = -0.08 * s(TAU * t)
            tail = (0.10 * s(TAU * 2 * t), 0.3 * s(TAU * t))
            for k, ph in (("l", 0.0), ("r", 0.5)):
                blade[k] = E(0.20 * max(0, s(TAU * (t + ph))) - (0.0 if not fast else 0.1))
        elif name == "attack_a":  # tijera: abre las dos guadañas y las cierra cruzadas delante
            back = x_(x, (0, 0), (0.6, 0.9), (0.82, 1), (0.9, 1), (1.0, 0), (1.45, 0))
            cut = x_(x, (0, 0), (0.88, 0), (1.0, 1), (1.18, 1), (1.45, 0))
            body = v(0, 0.14 * back - 0.26 * cut, -0.10 * back - 0.10 * cut)
            cp = -0.34 * back + 0.20 * cut
            n1, n2, hd_ = -0.20 * back + 0.35 * cut, 0.15 * cut, 0.2 * back - 0.25 * cut
            jaw = 0.1 + 0.55 * back + 0.25 * cut
            for k, sx in (("l", 1), ("r", -1)):
                front[k] = v(sx * (0.34 * back - 0.33 * cut), 0.02 * back - 0.40 * cut, 0.72 * back + 0.42 * cut)
                blade[k] = E(0.55 * back + 1.25 * cut, sx * (0.75 * back - 0.85 * cut), sx * (0.3 * back))
            hover = 1 + back
            tail = (0.3 * back - 0.2 * cut, 0)
        elif name == "attack_b":  # se alza, junta las espinas en alto y las clava adelante
            up = x_(x, (0, 0), (0.55, 1), (0.82, 1), (1.0, 0), (1.45, 0))
            stab = x_(x, (0, 0), (0.82, 0), (1.0, 1), (1.22, 1), (1.45, 0))
            rise = up
            body = v(0, 0.08 * up - 0.08 * stab, -0.16 * up - 0.14 * stab)
            cp = -0.28 * up + 0.30 * stab
            n1, n2, hd_ = -0.30 * up + 0.45 * stab, 0.2 * stab, 0.15 * up - 0.2 * stab
            jaw = 0.1 + 0.3 * up + 0.7 * stab
            for k, sx in (("l", 1), ("r", -1)):
                front[k] = v(sx * 0.16 * (up + stab), -0.08 * stab, 0.05 * up)
                blade[k] = E(-0.25 * up + 0.35 * stab, sx * 0.25 * up)
            tail = (0.5 * up - 0.3 * stab, 0)
        elif name == "attack_c":  # punzada con una sola guadaña
            back = x_(x, (0, 0), (0.7, 1), (0.88, 1), (1.0, 0), (1.45, 0))
            go = x_(x, (0, 0), (0.88, 0), (1.0, 1), (1.18, 1), (1.45, 0))
            body = v(0, 0.12 * back - 0.22 * go, -0.08 * max(back, go))
            cy = -0.35 * back + 0.35 * go
            front["r"] = v(-0.08 * back + 0.12 * go, 0.28 * back - 0.50 * go, 0.55 * back + 0.62 * go)
            blade["r"] = E(-0.3 * back + 1.55 * go)
            n1, hd_ = 0.2 * go, -0.2 * go
            jaw = 0.1 + 0.4 * go
        elif name in ("cast", "cast_big", "summon", "taunt"):  # se alza y chilla con la cabeza abierta
            T = dict(cast=(0.75, 1.0), cast_big=(0.75, 1.0), summon=(0.5, 0.95), taunt=(0.45, 1.35))[name]
            end = dict(cast=1.45, cast_big=1.45, summon=1.5, taunt=1.8)[name]
            k = x_(x, (0, 0), (T[0], 1), (T[1] + 0.15, 1), (end, 0))
            body = v(0, 0.06 * k, -0.06 * k)
            cp = -0.36 * k
            n1, n2, hd_ = -0.15 * k, -0.25 * k, -0.20 * k
            jaw = 0.1 + 0.9 * k + 0.08 * s(x * 50) * k
            for side, sx in (("l", 1), ("r", -1)):
                wide = 1.0 if name != "cast" else 0.6
                front[side] = v(sx * 0.26 * k * wide, -0.02, 0.62 * k * wide)
                blade[side] = E(0.3 * k, sx * 0.6 * k, sx * 0.3 * k)
            hover, rise = 1 + 2 * k, 0.55 * k
            tail = (0.45 * k, 0.3 * s(x * 9) * k)
        elif name == "hit":
            k = x_(t, (0, 0), (0.3, 1), (1, 0))
            body = v(0.03 * k, 0.13 * k, -0.07 * k)
            cp, cy = -0.14 * k, 0.18 * k
            n1, hd_, ny = -0.3 * k, -0.2 * k, 0.45 * k
            jaw = 0.1 + 0.5 * k
            front["l"], front["r"] = v(0.06 * k, 0.05 * k, 0.14 * k), v(0, 0.08 * k, 0)
            hover = 1 + 3 * k
        elif name == "stagger":
            k = x_(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0))
            body = v(0.10 * k * s(t * 8), 0.12 * k, -0.22 * k)
            cp, roll = 0.20 * k, 0.18 * k * s(t * 9)
            n1, n2, hd_, ny = 0.3 * k, 0.2 * k, 0.3 * k, 0.45 * k * s(t * 11)
            jaw = 0.1 + 0.4 * k
            front["l"], front["r"] = v(0.14 * k, -0.04, 0), v(-0.14 * k, 0.10 * k, 0)
            hover = 1 + 3 * k
        elif name == "block":  # cruza las hojas delante de la cabeza
            k = min(1.0, t * 2.2)
            body = v(0, 0.08 * k, -0.20 * k)
            n1, hd_ = 0.40 * k, -0.2 * k
            for side, sx in (("l", 1), ("r", -1)):
                front[side] = v(-sx * 0.22 * k, -0.18 * k, (0.34 if side == "l" else 0.26) * k)
                blade[side] = E(0.15 * k, -sx * 0.55 * k, -sx * 0.25 * k)
            gather = k
        elif name == "dodge":  # se pliega sobre sí mismo hasta casi nada
            k = x_(t, (0, 0), (0.5, 1), (0.62, 1), (1, 0))
            body = v(0, -0.02 * k, -0.42 * k)
            cp, hp = 0.20 * k, -0.15 * k
            n1, n2, hd_ = 0.95 * k, 0.55 * k, -0.2 * k
            jaw = 0.10 * (1 - k)
            for side, sx in (("l", 1), ("r", -1)):
                front[side] = v(-sx * 0.17 * k, 0.24 * k, 0)
                blade[side] = E(-0.95 * k, -sx * 0.25 * k)
                hind[side] = v(-sx * 0.10 * k, -0.14 * k, 0)
            gather, tail = k, (-0.5 * k, 1.4 * k)
        elif name == "death":
            k = x_(x, (0, 0), (0.4, 1), (1.7, 1))
            f = x_(x, (0, 0), (0.45, 0), (1.15, 1), (1.3, 0.94), (1.45, 1), (1.7, 1))
            body = v(0.05 * f, 0, -0.30 * k - 0.24 * f)
            roll = 0.55 * f
            cp = 0.25 * f
            n1, n2, hd_ = 0.9 * f - 0.4 * k * (1 - f), 0.7 * f, 0.1 * f
            ny, jaw, hroll = 0.5 * f, 0.1 + 0.6 * k, 0.7 * f
            for side, sx in (("l", 1), ("r", -1)):
                front[side] = v(sx * 0.20 * f, -0.14 * f, 0)
                blade[side] = E(0.9 * f, sx * 0.55 * f, sx * 1.15 * f)
                hind[side] = v(sx * 0.14 * f, 0.14 * f, 0)
            hover, tail = 1 - f, (-0.6 * f, 0.6 * f)
        elif name == "spawn":  # trepa desde una grieta, plegado, y se despliega
            k = x_(x, (0, 0), (0.95, 1), (1.7, 1))
            g = x_(x, (0, 0), (0.7, 0), (1.45, 1), (1.7, 1))
            P.off["root"] = v(0.01 * s(x * 40) * (1 - k), 0, -1.55 * (1 - k))
            body = v(0, 0, -0.34 * (1 - g))
            n1, n2 = 0.9 * (1 - g), 0.5 * (1 - g)
            jaw = 0.1 + 0.8 * x_(x, (0, 0), (1.2, 0), (1.4, 1), (1.7, 0))
            for side, sx in (("l", 1), ("r", -1)):
                front[side] = v(sx * 0.14 * (1 - g), -0.06 * (1 - g), 0.55 * math.sin(math.pi * g))
                blade[side] = E(-0.8 * (1 - g))
            gather = 1 - g

        P.off["hips"] = body
        P.rot["hips"] = E(hp, hy, roll * 0.6)
        P.rot["chest"] = E(cp, cy, roll * 0.4)
        P.rot["neck1"] = E(n1, ny * 0.5)
        P.rot["neck2"] = E(n2, ny * 0.5)
        P.rot["head"] = E(hd_, ny * 0.5, hroll)
        for side, sx in (("l", 1), ("r", -1)):
            P.rot[f"jaw_{side}"] = E(0, sx * jaw * 0.55, 0)
        P.rot["cola1"] = E(tail[0], tail[1])
        P.rot["cola2"] = E(tail[0], tail[1] * 1.3)
        root = P.off.get("root", v(0, 0, 0))
        for side, sx in (("l", 1), ("r", -1)):
            P.ik[f"brazo_{side}"] = (f"ante_{side}", f"hoja_{side}", hd(f"hoja_{side}") + front[side] + root, blade[side], (sx * 0.3, 1, 0.4))
            P.ik[f"muslo_{side}"] = (f"cana_{side}", f"pie_{side}", hd(f"pie_{side}") + hind[side] + root, E(0), (0, -1, 0))
        # espinas: flotan, se pegan al lomo o salen disparadas a clavarse delante
        D, pos, _ = vu.solve(rig, P)
        for i, (sx_, sy, sz, h) in enumerate(SPIKES):
            n = f"esp{i}"
            j = rig.ix[n]
            par = rig.parent[j]
            here = pos[j] + D[par] @ v(0, 0, hover * 0.022 * s(TAU * (t * (1 if name in vu.LOOPS else 2) + i * 0.17)) - 0.09 * gather + rise * (0.18 + 0.02 * i))
            rest_dir = np.subtract(B[n][2], B[n][1])
            d = D[par] @ rest_dir
            d = d / np.linalg.norm(d)
            if rise:
                d = d + (np.array(((i - 2.5) * 0.10, -0.15, 1.0)) - d) * rise
            if stab:
                tgt = np.array(((i - 2.5) * 0.22, -1.15 - 0.12 * (i % 2), 0.30))
                arc = np.array((0, 0, 0.55 * math.sin(math.pi * stab)))
                here = here + (tgt - here) * stab + arc
                d = d + (np.array(((i - 2.5) * 0.05, -0.35, -1.0)) - d) * stab
            if name == "death" or gather:
                fall = x_(x, (0, 0), (0.5, 0), (1.2, 1), (1.7, 1)) if name == "death" else 0.0
                if fall:
                    tgt = np.array(((i - 2.5) * 0.19 + 0.2, sy + 0.12 * (i % 2), 0.045))
                    here = here + (tgt - here) * fall
                    P.follow[n] = 1 - fall
                    d = d + (np.array((1.0, (i % 3) - 1.0, 0.0)) - d) * fall
                elif gather:
                    d = d + (np.array((0, 1.0, 0.15)) - d) * gather
            P.wpos[n] = here
            P.abs[n] = vu.aim(rest_dir, d)
        return P
    return pose
