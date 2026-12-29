"""Vigía de la Luna (coloso_lunar): centinela de piedra pálida tallado para mirar el cielo. Una medialuna enorme detrás de la
cabeza, capucha de piedra, pecho hueco con una luna adentro, cadera partida en un aro que flota, manos que casi tocan el piso:
la derecha es una hoz de piedra, la izquierda sostiene una luna llena. Piedras en órbita alrededor."""
import math

import numpy as np

import bipedo as bp
import core
import sdf
from bipedo import E, arc, v
from fam_util import ring

J = dict(root=(0, 0, 0), hips=(0, 0, 2.02), spine=(0, 0, 2.40), chest=(0, 0.02, 2.85), head=(0, -0.12, 3.86))
J.update({"upperarm.l": (0.92, 0, 3.55), "lowerarm.l": (1.34, 0.06, 2.62), "hand.l": (1.50, -0.14, 1.68),
          "handslot.l": (1.53, -0.20, 1.42),
          "upperarm.r": (-0.92, 0, 3.55), "lowerarm.r": (-1.34, 0.06, 2.62), "hand.r": (-1.50, -0.14, 1.68),
          "handslot.r": (-1.53, -0.20, 1.42)})
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperleg.{s}": (x * 0.34, 0, 1.90), f"lowerleg.{s}": (x * 0.45, -0.09, 1.08),
              f"foot.{s}": (x * 0.52, 0.05, 0.30), f"toes.{s}": (x * 0.53, -0.36, 0.09)})
HALO = np.array((0.0, 0.30, 4.08))
EXTRA = {"luna": ("chest", tuple(HALO), tuple(HALO + (0, 0, 0.3))),
         "orbita": ("chest", (0, 0, 2.85), (0, 0, 3.15))}
GLOW = "9fd4ff"


def build(cid="coloso_lunar"):
    c = core.Creature(cid, tex=1536, emis=4.0)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -1.05, 3.1), (0, 0, 2.6)
    c.core, c.core_bone, c.light = (0, -0.42, 3.06), "chest", GLOW
    H = {k: np.array(x, float) for k, x in J.items()}
    c.mats = dict(
        stone=dict(c="a9aebb", c2="767d92", c2s=3.0, kind="stone", rough=0.82, bump=1.6, crack_glow=(GLOW, 2.4, 0.020, -0.25),
                   hi=0.8),
        dark=dict(c="434a63", c2="2a2f45", kind="stone", rough=0.9, bump=1.4),
        silver=dict(c="c6ccd8", kind="metal", rough=0.32, metal=0.95, rust="4a5570", rusty=0.5, hi=1.0),
        moon=dict(c="e8f2ff", c2="9fc0ea", c2s=5.0, glow=("b8ddff", 0.9)),
        core=dict(c=GLOW, glow=(GLOW, 1.2)),
        cavity=dict(c="10162c", kind="stone", crack_glow=(GLOW, 9, 0.14, 0.4)),
        cloth=dict(c="262c50", c2="171b33", kind="cloth", rough=0.95, trim="c6ccd8", burn_hem=0.05))

    def part(name, bone, tris, mat="stone", voxel=0.022, noise=((0.012, 7, 3), (0.028, 2.6, 4)), k=0.03):
        return c.body(name, voxel, tris, mat, bone=bone, rigid=bone, k=k, noise=noise, sharp=35)

    def block(name, bone, centre, half, rot=(0, 0, 0), tris=600, mat="stone", cuts=12, taper=0.0, seed=0, voxel=0.022):
        p = part(name, bone, tris, mat, voxel)
        p.box(centre, half, rot, round_=0.05, chisel=cuts, taper=taper, seed=seed)
        return p

    # ---- torso: cuña ancha con el pecho hueco y la luna adentro
    ch = part("pecho", "chest", 2600)
    ch.box((0, 0.03, 3.28), (0.66, 0.40, 0.46), round_=0.18, taper=0.0, chisel=10, seed=3)
    ch.ell((0, 0.10, 3.55), (0.82, 0.42, 0.30))
    ch.cap((0, 0.02, 2.82), (0, 0.02, 3.10), 0.30, 0.46)
    ch.ell((0, -0.42, 3.10), (0.30, 0.26, 0.34), sub=True, k=0.03, mat="cavity")
    lm = part("luna_pecho", "chest", 700, "moon", 0.014, ((0.008, 14, 2),))
    lm.ell((0, -0.24, 3.10), (0.20, 0.17, 0.20))
    lm.ell((0.11, -0.36, 3.17), (0.15, 0.12, 0.15), sub=True, k=0.02, mat="core")
    cage = [sdf.tube(f"aro_pecho{i}", [(0.34 * math.sin(a), -0.44 - 0.02 * i, 3.10 + 0.38 * math.cos(a))
                                        for a in np.linspace(a0, a0 + 2.3, 16)], 0.035, "chest", "silver", seg=6)
            for i, a0 in enumerate((0.45, 3.55))]
    c.sheet(cage)
    wa = part("talle", "spine", 700, "dark")
    wa.cap((0, 0.02, 2.30), (0, 0.02, 2.82), 0.17, 0.27)
    for z in (2.42, 2.60):
        wa.torus((0, 0.02, z), 0.25, 0.05)
    # ---- cadera: aro de piedra partido que no toca a las piernas
    pv = part("cadera", "hips", 1200)
    pv.torus((0, 0.0, 2.06), 0.42, 0.13)
    pv.box((0, -0.45, 2.06), (0.10, 0.20, 0.16), sub=True, k=0.02, mat="cavity")
    pv.ell((0, -0.40, 2.06), (0.06, 0.06, 0.09), mat="core")
    pv.cap((0, 0.02, 1.98), (0, 0.02, 2.30), 0.22, 0.16, mat="dark")
    # ---- cabeza: capucha de piedra, cara lisa con una sola rendija vertical
    hd = part("capucha", "head", 1800, voxel=0.016, noise=((0.007, 11, 2),))
    hd.ell((0, -0.10, 4.16), (0.33, 0.36, 0.40))
    hd.cap((0, -0.10, 4.40), (0, 0.06, 4.66), 0.20, 0.03)
    hd.ell((0, -0.02, 3.90), (0.40, 0.34, 0.16))
    hd.ell((0, -0.46, 4.08), (0.22, 0.28, 0.32), sub=True, k=0.02, mat="cavity")
    mk = part("cara", "head", 700, "silver", 0.010, ((0.003, 20, 1),), 0.012)
    mk.ell((0, -0.21, 4.08), (0.155, 0.12, 0.25))
    mk.box((0, -0.34, 4.08), (0.016, 0.06, 0.17), sub=True, k=0.006, mat="core")
    mk.ell((0, -0.29, 4.10), (0.022, 0.05, 0.13), mat="core")
    # ---- la medialuna: detrás de la cabeza, puntas hacia arriba
    def crescent(name, centre, r, thick, gap, bone, mat, tris, depth=0.07):
        p = part(name, bone, tris, mat, 0.018, ((0.006, 9, 2),), 0.01)
        cx, cy, cz = centre
        p.ell(centre, (r, depth, r))
        p.ell((cx, cy, cz + gap), (r - thick * 0.4, depth * 4, r - thick * 0.4), sub=True, k=0.012)
        return p
    crescent("medialuna", HALO + (0, 0.12, 0.06), 1.12, 0.36, 0.50, "luna", "silver", 2800, 0.085)
    for i, a in enumerate((-2.25, -1.5, -0.75, 0, 0.75, 1.5, 2.25)):
        p = HALO + (0.98 * math.sin(a), 0.10, 0.06 - 0.98 * math.cos(a))
        gem = part(f"fase{i}", "luna", 120, "moon", 0.012, (), 0.006)
        gem.ell(p, (0.085 - 0.008 * abs(i - 3), 0.12, 0.085 - 0.008 * abs(i - 3)))
    # ---- hombros, brazos largos y manos
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        sh = part(f"hombro_{s}", f"upperarm.{s}", 1400)
        sh.ell(a + (x * 0.10, 0, 0.10), (0.36, 0.38, 0.30))
        sh.ell(a + (x * 0.10, 0, -0.16), (0.34, 0.40, 0.16), sub=True, k=0.02, mat="dark")
        up = part(f"brazo_{s}", f"upperarm.{s}", 600, "dark")
        up.cap(a, a + (e - a) * 0.86, 0.14, 0.12)
        fa = part(f"antebrazo_{s}", f"lowerarm.{s}", 1500)
        fa.cap(e + (h - e) * 0.10, e + (h - e) * 0.90, 0.15, 0.27)
        fa.ell(e, (0.17, 0.17, 0.17), mat="dark")
        for q in (0.34, 0.74):
            c.sheet(sdf.tube(f"brazal_{s}{int(q * 9)}", [tuple(e + (h - e) * q + o) for o in
                                                          (np.array((ux, uy, 0)) for ux, uy, _ in ring((0, 0, 0), 0.17 + 0.11 * q, 0.17 + 0.11 * q, 22))],
                             0.035, f"lowerarm.{s}", "silver", seg=5, closed=True))
        palm = part(f"mano_{s}", f"hand.{s}", 800, voxel=0.016, noise=((0.006, 10, 2),))
        palm.box(h + (0, -0.01, -0.12), (0.16, 0.17, 0.15), round_=0.07, chisel=6, seed=x + 2)
        for i in (-1, 0, 1):
            b0 = h + (i * 0.11, -0.10, -0.22)
            palm.limb([b0, b0 + (i * 0.03, -0.10, -0.14), b0 + (i * 0.02, -0.06, -0.30)], [0.058, 0.045, 0.02])
    # derecha: la hoz, una medialuna de filo que sale de la muñeca hacia adelante
    h = H["hand.r"]
    hz = part("hoz", "hand.r", 1400, "silver", 0.016, ((0.004, 14, 1),), 0.008)
    hc = h + (0, -0.52, -0.20)
    hz.ell(hc, (0.055, 0.62, 0.62))
    hz.ell(hc + (0, -0.06, 0.26), (0.2, 0.53, 0.53), sub=True, k=0.01)
    hz.cap(h + (0, 0.04, -0.10), h + (0, -0.36, -0.20), 0.07, 0.05)
    # izquierda: la luna llena flotando bajo la palma
    orb = part("luna_mano", "hand.l", 900, "moon", 0.016, ((0.012, 8, 3),), 0.01)
    oc = H["hand.l"] + (0.02, -0.34, -0.28)
    orb.ell(oc, (0.24, 0.24, 0.24))
    for i, d in enumerate(((0.12, -0.2, 0.08), (-0.14, -0.16, -0.10), (0.02, -0.14, 0.2), (0.2, 0.02, -0.1))):
        orb.ell(oc + np.array(d), (0.07, 0.07, 0.07), sub=True, k=0.02)
    c.sheet(sdf.tube("aro_mano", [tuple(oc + (0.34 * math.sin(a), 0.34 * math.cos(a) * 0.6, 0.34 * math.cos(a) * 0.8))
                                  for a in np.linspace(0, math.tau, 30)[:-1]], 0.018, "hand.l", "silver", seg=4, closed=True))
    # ---- piernas: zancos de piedra que se ensanchan al pie
    for s, x in (("l", 1), ("r", -1)):
        hp, kn, an = H[f"upperleg.{s}"], H[f"lowerleg.{s}"], H[f"foot.{s}"]
        th = part(f"muslo_{s}", f"upperleg.{s}", 800, "dark")
        th.cap(hp, kn, 0.19, 0.13)
        sn = part(f"canilla_{s}", f"lowerleg.{s}", 1300)
        sn.cap(kn + (an - kn) * 0.08, an + (0, 0, 0.02), 0.17, 0.27)
        block(f"rodillera_{s}", f"lowerleg.{s}", tuple(kn + (0, -0.15, 0.03)), (0.15, 0.08, 0.20), (6, 0, 0), 350, "silver",
              seed=4 + x, voxel=0.014)
        ft = part(f"pie_{s}", f"foot.{s}", 900)
        ft.box((an[0], -0.10, 0.175), (0.27, 0.36, 0.13), round_=0.08, chisel=9, seed=7 + x)
        ft.cap(an, (an[0], 0.02, 0.22), 0.16, 0.18)
    # ---- tabardo delante y detrás: paños de noche con filo de plata y tres losas colgando
    for name, y, w, back in (("tabardo_f", -0.50, 0.27, False), ("tabardo_b", 0.50, 0.42, True)):
        c.sheet(sdf.cloth(name, lambda u, k, y=y, w=w, back=back: ((u - 0.5) * 2 * w * (1 + k * 0.25),
                                                                   y + (0.22 if back else -0.06) * k + 0.02 * math.sin(u * 19),
                                                                   2.08 - k * (1.55 if back else 1.20)),
                          14, 16, lambda p, u, k: {"hips": 1.0}, "cloth", ragged=0.22, seed=len(name) + int(back)))
    for i, z in enumerate((1.86, 1.55, 1.24)):
        block(f"losa{i}", "hips", (0, -0.57 - 0.02 * i, z), (0.14 - 0.02 * i, 0.035, 0.11), (0, 0, 0), 200,
              "silver" if i == 1 else "stone", cuts=5, seed=20 + i, voxel=0.012)
    # ---- piedras en órbita, cada una con su filo encendido
    rng = np.random.default_rng(9)
    for i in range(6):
        a = math.tau * i / 6 + 0.35
        o = (2.20 * math.sin(a), 1.75 * math.cos(a), 2.55 + 0.42 * math.sin(a * 2 + 1))
        block(f"satelite{i}", "orbita", o, tuple(rng.uniform(0.08, 0.17, 3)), tuple(rng.uniform(-60, 60, 3)), 260, seed=30 + i,
              cuts=14, voxel=0.014)

    c.clips = lambda rig: bp.clips(rig, pose, ground=c.ground, dur=DUR)
    return c


DUR = dict(idle=4.0, walk=2.0, run=1.3, death=2.4, spawn=2.4, taunt=2.4)


def pose(name, t, x):
    """No pisa fuerte: se mece como una marea. La medialuna gira lenta, las piedras no paran; para golpear se inclina entero."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    P.spine, P.chest, P.head = E(0.02), E(0.03), E(0.10)
    for side, sx in (("l", 1), ("r", -1)):
        P.hand[side] = v(sx * 0.06, -0.05, 0.02)
        P.foot[side] = v(sx * 0.02, 0, 0)
    turn, roll, spread = t, 0.0, 0.0      # órbita (en sextos de vuelta), giro de la medialuna

    def hands(l=None, r=None):
        if l is not None:
            P.hand["l"] = v(*l)
        if r is not None:
            P.hand["r"] = v(*r)

    if name == "idle":
        b = s(TAU * t)
        P.off = v(0.07 * s(TAU * t), 0, -0.08 + 0.03 * s(2 * TAU * t))
        P.hips = E(0, 0, 0.03 * s(TAU * t))
        P.chest = E(0.03 + 0.02 * b, 0.05 * s(TAU * t + 1), -0.04 * s(TAU * t))
        P.head = E(-0.06 - 0.16 * max(0, s(TAU * t)), 0.18 * s(TAU * t + 2))
        hands((0.10, -0.08, 0.06 * b), (-0.10, -0.08, -0.06 * b))
        roll = 0.08 * s(TAU * t)
    elif name in ("walk", "run"):
        fast = name == "run"
        for side, ph in (("l", 0.0), ("r", 0.5)):
            y, z = bp.step(t + ph, 0.50 if fast else 0.68, 0.70 if fast else 0.46, 0.45 if fast else 0.28)
            P.foot[side] = P.foot[side] + v(0, y, z)
        w = s(TAU * t)
        P.off = v(0.14 * w, 0, (-0.20 if fast else -0.14) + 0.07 * abs(w))
        P.hips = E(0, 0.14 * w, -0.05 * w)
        P.spine = E(0.20 if fast else 0.05, -0.05 * w, 0.07 * w)
        P.chest = E(0.10 if fast else 0.02, -0.18 * w)
        P.head = E(-0.16 if fast else 0.04, 0.10 * w)
        sw = 0.55 if fast else 0.30
        hands((0.10, -sw * w + (0.30 if fast else -0.05), 0.08 + 0.10 * abs(w)),
              (-0.10, sw * w + (0.30 if fast else -0.05), 0.08 + 0.10 * abs(w)))
        turn, roll = t * (2 if fast else 1), 0.06 * w
    elif name == "attack_a":   # revés de hoz: abre el brazo derecho y siega a la altura de las rodillas
        g = arc(x, (0, 0), (0.75, 1), (0.9, 1.05), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.9, 0), (1.0, 1), (1.18, 1), (1.45, 0))
        P.hand["r"] = v(-0.06, -0.05, 0.02) + g * v(-0.45, 0.60, 1.05) + go * v(1.60, -1.05, 0.35)
        hands(l=v(0.06, -0.05, 0.02) + g * v(0.0, -0.6, 0.4) + go * v(0.3, 0.4, 0.1))
        P.spine = E(0.02 + 0.24 * go, -0.30 * g + 0.34 * go)
        P.chest = E(0.03 - 0.06 * g + 0.14 * go, -0.55 * g + 0.45 * go)
        P.head = E(0.10, 0.35 * g - 0.25 * go)
        P.off = v(0, -0.22 * go, -0.08 - 0.20 * go)
        P.foot["l"] = P.foot["l"] + v(0, -0.45 * go, 0)
        turn, roll = arc(x, (0, 0), (0.9, -0.3), (1.2, 1.2), (1.45, 1)), -0.3 * g + 0.35 * go
    elif name == "attack_b":   # eclipse: las dos manos sobre la cabeza y al piso
        g = arc(x, (0, 0), (0.75, 1), (0.9, 1.04), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.9, 0), (1.0, 1), (1.2, 1), (1.45, 0))
        for side, sx in (("l", 1), ("r", -1)):
            P.hand[side] = v(sx * 0.06, -0.05, 0.02) + g * v(-sx * 0.10, -0.55, 2.90) + go * v(-sx * 0.45, -1.35, 0.55)
        P.spine = E(0.02 - 0.22 * g + 0.42 * go)
        P.chest = E(0.03 - 0.16 * g + 0.26 * go)
        P.head = E(0.10 - 0.30 * g + 0.05 * go)
        P.off = v(0, -0.20 * go, -0.08 + 0.05 * g - 0.45 * go)
        turn = arc(x, (0, 0), (1.45, 2))
    elif name == "attack_c":   # pozo de gravedad: abre los brazos, atrae y cierra de golpe
        g = arc(x, (0, 0), (0.70, 1), (0.9, 1), (1.02, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.9, 0), (1.02, 1), (1.22, 1), (1.45, 0))
        for side, sx in (("l", 1), ("r", -1)):
            P.hand[side] = v(sx * 0.06, -0.05, 0.02) + g * v(sx * 0.80, -0.30, 1.50) + go * v(-sx * 0.95, -1.20, 1.00)
        P.chest = E(0.03 - 0.20 * g + 0.22 * go)
        P.spine = E(0.02 - 0.10 * g + 0.22 * go)
        P.head = E(0.10 - 0.25 * g + 0.20 * go)
        P.off = v(0, -0.10 * go, -0.08 + 0.06 * g - 0.30 * go)
        turn, roll, spread = arc(x, (0, 0), (0.9, 2), (1.45, 3)), 0.5 * g, 0.9 * g - 0.35 * go
    elif name == "cast":       # ofrece la luna llena hacia adelante: de ahí sale el rayo
        k = arc(x, (0, 0), (0.70, 1), (1.15, 1), (1.45, 0))
        rec = arc(x, (0, 0), (0.95, 0), (1.02, 1), (1.3, 0))
        hands(l=v(0.06, -0.05, 0.02) + k * v(-0.80, -1.55 + 0.25 * rec, 1.55),
              r=v(-0.06, -0.05, 0.02) + k * v(-0.20, 0.40, 0.30))
        P.chest = E(0.03 - 0.10 * rec, -0.24 * k)
        P.head = E(0.10, 0.14 * k)
        P.off = v(0, -0.05 * k + 0.10 * rec, -0.08)
        turn, roll = arc(x, (0, 0), (1.45, 1)), 0.25 * k
    elif name in ("cast_big", "summon"):   # llama a la luna: sube flotando con los brazos abiertos y la suelta
        k = arc(x, (0, 0), (0.80, 1), (0.92, 1), (1.45, 0))
        go = arc(x, (0, 0), (0.92, 0), (1.02, 1), (1.22, 1), (1.45, 0))
        for side, sx in (("l", 1), ("r", -1)):
            P.hand[side] = v(sx * 0.06, -0.05, 0.02) + k * v(-sx * 0.10, -0.40, 2.65) + go * v(sx * 0.45, -0.45, -0.55)
        lift = 0.45 * k - 0.20 * go
        P.root_off = v(0, 0, max(0.0, lift))
        P.foot["l"] = P.foot["l"] + v(0, 0.10 * k, 0)
        P.spine = E(0.02 - 0.14 * k + 0.18 * go)
        P.chest = E(0.03 - 0.18 * k + 0.18 * go)
        P.head = E(0.10 - 0.55 * k + 0.35 * go)
        P.off = v(0, 0, -0.08 - 0.30 * go)
        turn, roll, spread = arc(x, (0, 0), (1.45, 3)), TAU * arc(x, (0, 0), (0.95, 1), (1.45, 1)), 0.6 * k
    elif name == "taunt":      # la medialuna da una vuelta entera mientras mira al cielo
        up = arc(t, (0, 0), (0.2, 1), (0.82, 1), (1, 0))
        hands((0.55 * up, -0.30 * up, 0.90 * up), (-0.55 * up, -0.30 * up, 0.90 * up))
        P.chest = E(0.03 - 0.20 * up)
        P.head = E(0.10 - 0.55 * up)
        P.off = v(0, 0, -0.08)
        turn, roll, spread = arc(t, (0, 0), (1, 4)), TAU * arc(t, (0, 0), (0.15, 0), (0.85, 1), (1, 1)), 0.5 * up
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        P.spine, P.chest = E(0.02 - 0.12 * k), E(0.03 - 0.12 * k, 0.18 * k)
        P.head = E(0.10 - 0.3 * k, -0.2 * k)
        P.off = v(0, 0.14 * k, -0.08 - 0.05 * k)
        hands((0.45 * k, 0.1 * k, 0.3 * k), (-0.45 * k, 0.1 * k, 0.3 * k))
        roll, spread = -0.25 * k, 0.4 * k
    elif name == "stagger":
        k = arc(t, (0, 0), (0.2, 1), (0.75, 0.9), (1, 0))
        P.spine = E(0.02 + 0.30 * k, 0, 0.10 * k)
        P.chest = E(0.03 + 0.24 * k, -0.20 * k)
        P.head = E(0.10 + 0.35 * k, 0.25 * k * s(t * 9))
        P.off = v(0.10 * k * s(t * 6), 0.10 * k, -0.08 - 0.55 * k)
        P.foot["r"] = P.foot["r"] + v(0, 0.55 * k, 0)
        hands((0.25 * k, -0.45 * k, 0.05), (-0.25 * k, -0.45 * k, 0.05))
        roll, spread = 0.45 * k * s(t * 7), -0.3 * k
    elif name == "block":      # cruza la hoz delante de la luna del pecho
        k = min(1.0, t * 2.2)
        hands((-0.60 * k, -0.95 * k, 1.25 * k), (0.95 * k, -1.00 * k, 1.75 * k))
        P.head = E(0.10 + 0.2 * k)
        P.off = v(0, 0, -0.08 - 0.18 * k)
    elif name == "dodge":
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        P.root_off = v(0, 0, 0.18 * k)
        P.off = v(0, 0.30 * k, -0.08 - 0.10 * k)
        P.chest = E(0.03 - 0.14 * k)
        P.foot["l"], P.foot["r"] = P.foot["l"] + v(0, 0.2 * k, 0), P.foot["r"] + v(0, 0.45 * k, 0.05 * k)
        hands((0.3 * k, -0.5 * k, 0.4 * k), (-0.3 * k, -0.5 * k, 0.4 * k))
    elif name == "death":      # se le apaga la luna: cae de rodillas y se vence hacia adelante
        k = arc(x, (0, 0), (0.8, 1), (2.4, 1))
        f = arc(x, (0, 0), (0.9, 0), (1.75, 1), (1.9, 0.93), (2.05, 1), (2.4, 1))
        P.off = v(0, 0, -0.08 - 0.90 * k)
        P.root = E(0.95 * f)
        P.spine = E(0.02 + 0.24 * k)
        P.chest = E(0.03 + 0.20 * k, 0.2 * f, 0.12 * f)
        P.head = E(0.10 + 0.45 * k, 0.4 * f)
        hands((0.45 * f, -0.3 * k, 0.5 * f), (-0.45 * f, -0.3 * k, 0.5 * f))
        turn, roll, spread = arc(x, (0, 0), (1.6, 0.8), (2.4, 0.8)), 1.1 * f, -0.55 * f
    elif name == "spawn":      # baja del cielo encogido y abre la medialuna al tocar el piso
        k = arc(x, (0, 0), (1.3, 1), (2.4, 1))
        g = arc(x, (0, 0), (1.1, 0), (2.1, 1), (2.4, 1))
        P.root_off = v(0, 0, 5.0 * (1 - k) ** 2)
        P.spine = E(0.02 + 0.30 * (1 - g))
        P.chest = E(0.03 + 0.25 * (1 - g))
        P.head = E(0.10 + 0.5 * (1 - g))
        P.off = v(0, 0, -0.08 - 0.45 * (1 - g) * k)
        hands((-0.55 * (1 - g), -0.6 * (1 - g), 0.6 * (1 - g)), (0.55 * (1 - g), -0.6 * (1 - g), 0.6 * (1 - g)))
        turn, roll, spread = arc(x, (0, 0), (2.4, 3)), TAU * g, -0.5 * (1 - g)
    P.local["orbita"] = E(0.18 * spread, TAU / 6 * turn, 0.0)
    P.local["luna"] = E(0, 0, roll)
    return P
