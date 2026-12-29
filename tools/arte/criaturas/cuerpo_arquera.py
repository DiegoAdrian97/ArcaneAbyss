"""Tiradora del camino: menuda y erguida, capucha en pico, arco recurvo más alto que su hombro en la izquierda, aljaba
cruzada con las plumas asomando y media capa al otro lado. Tensa de verdad: la cuerda son dos huesos. Élite: segunda
aljaba, puntas en el arco y pluma larga."""
import numpy as np

import bipedo as bp
import core
import humano as hu
import sdf
from bipedo import E, arc, v

J = hu.joints(0.93, shoulder=0.170, hip=0.095, stance=0.115, stoop=0.01)
GRIP = np.array(J["handslot.l"], float)
HALF = 0.62                       # medio arco
NOCK = GRIP + (0, 0.085, 0)       # la cuerda pasa por detrás del puño
EXTRA = {"cuerda_a": ("hand.l", tuple(NOCK + (0, 0, HALF)), tuple(NOCK)),
         "cuerda_b": ("hand.l", tuple(NOCK - (0, 0, HALF)), tuple(NOCK))}


def build(cid="arquera_camino"):
    c = core.Creature(cid, tex=1024, emis=2.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0.05, -0.40, 1.30), (0, 0, 0.98)
    c.hands = ("handslot.r", "handslot.l")
    c.mats = hu.base_mats(
        tunic=dict(c="2f4a3c", c2="1c3026", kind="cloth", rough=0.93, trim="8a6a34", burn_hem=0.012),
        hood=dict(c="7a4a26", c2="4c2c16", kind="cloth", rough=0.93, trim="d0a85a", cav=0.6),
        shirt=dict(c="b09a78", c2="7c6a50", kind="cloth", rough=0.92),
        hair=dict(c="7a3a18", c2="a0582a", kind="fur", rough=0.68),
        fletch=dict(c="c8c0ac", c2="a02c20", c2s=20.0, kind="fur", rough=0.8),
        horn=dict(c="c4b08a", c2="8a7048", kind="bone", rough=0.45, hi=0.9))
    c.apagados = ["elite"]
    g = hu.Gente(c, J)
    H, P = g.H, g.part
    g.torso("tunic", w=0.86, d=0.95)
    o = g.o()
    g.caras((0.82, 0.74, 0.94))
    g.arms("shirt", r=(0.050, 0.040, 0.028), bracer="leather", size=0.95)
    g.legs("pants", "dleather", r=(0.070, 0.048, 0.034), toe=0.9)
    k = 0.93
    # ---- corsé de cuero, faldón corto en picos, cinturón
    cs = P("quita_ropa:corse", "spine", 380, "leather", 0.007, 0.015, ((0.0025, 30, 3),))
    cs.cap((0, 0.006, 1.05 * k), (0, 0.006, 1.20 * k), 0.113 * 0.90, 0.110 * 0.90, squash=(1.1, 0.82, 1.0))
    g.skirt("quita_ropa:faldon", [(1.08 * k, 0.118, 0.100, 0.0), (0.92 * k, 0.165, 0.135, 0.01), (0.70 * k, 0.185, 0.165, 0.02)], "tunic",
            folds=0.014, nfold=7, nu=40, nv=9, open_front=0.30, ragged=0.38, seed=8)
    g.belt("cinto", (0, 0.006, 1.04 * k), 0.128, 0.108, 0.015, "hips", "dleather")
    pc = P("morral", "hips", 160, "leather", 0.005, 0.01)
    pc.box((0.13, 0.085, 0.88), (0.035, 0.040, 0.050), (0, 0, 30), round_=0.018)
    def encapuchada():
        g.tube_o("trenza", [o + (-0.07, 0.02, -0.04), o + (-0.11, -0.04, -0.17), o + (-0.10, -0.11, -0.30), o + (-0.09, -0.13, -0.40)],
                 [0.026, 0.022, 0.017, 0.006], "head", "hair", seg=6)
        fr = P("flequillo", "head", 180, "hair", 0.0045, 0.01, ((0.004, 60, 8),))
        fr.cap(o + (-0.05, -0.07, 0.085), o + (0.055, -0.075, 0.065), 0.022, 0.018)
        hood = P("capucha", "head", 700, "hood", 0.0062, 0.02, ((0.003, 16, 3),))
        hood.ell(o + (0, 0.016, 0.022), (0.118, 0.128, 0.130))
        hood.limb([o + (0, 0.0, 0.11), o + (0, -0.02, 0.19), o + (0, 0.08, 0.23)], [0.085, 0.040, 0.006])
        hood.ell(o + (0, -0.095, -0.012), (0.090, 0.150, 0.122), sub=True, k=0.010, mat="dark")
        hood.ell(o + (0, -0.01, -0.135), (0.072, 0.082, 0.075), sub=True, k=0.008, mat="dark")
    g.opcion("toca_a", encapuchada)

    def rodete():
        g.pelo("rodete")
        g.tube_o("vincha", hu.ring(o + (0, 0, 0.045), 0.096, 0.108, 22), 0.012, "head", "hood", closed=True)
    g.opcion("toca_b", rodete)

    def gorro():
        g.pelo("melena")
        gr = P("gorro", "head", 320, "leather", 0.0055, 0.012)
        gr.ell(o + (0, 0.008, 0.085), (0.112, 0.125, 0.062))
        gr.ell(o + (0, -0.11, 0.075), (0.070, 0.070, 0.016))
        g.tube_o("pluma_gorro", [o + (0.08, 0.0, 0.11), o + (0.13, 0.08, 0.19), o + (0.12, 0.17, 0.20)], [0.004, 0.020, 0.003], "head", "fletch", seg=4)
    g.opcion("toca_c", gorro)
    g.skirt("quita_ropa:manteo", [(1.55 * k, 0.085, 0.085, 0.0), (1.45 * k, 0.215, 0.145, 0.01), (1.30 * k, 0.225, 0.17, 0.03)], "hood",
            folds=0.010, nfold=9, nu=40, nv=7, open_front=0.45, ragged=0.30, seed=2)
    g.skirt("quita_ropa:media_capa", [(1.42 * k, 0.20, 0.15, 0.02), (1.10 * k, 0.21, 0.18, 0.08), (0.62 * k, 0.24, 0.23, 0.15)], "hood",
            folds=0.018, nfold=8, arc=(2.35, 3.95), nu=14, nv=14, ragged=0.40, seed=12, follow=0.35)
    # ---- aljaba cruzada a la espalda con flechas
    a, b = np.array((0.09, 0.17, 0.99)), np.array((-0.14, 0.20, 1.37))
    q = P("aljaba", "chest", 320, "leather", 0.006, 0.006)
    q.cap(a, b, 0.040, 0.058)
    d = (b - a) / np.linalg.norm(b - a)
    q.cap(b - d * 0.02, b + d * 0.05, 0.040, sub=True, k=0.003, mat="dark")
    g.tube("aro_aljaba", [b + np.array((0.062 * np.cos(t), 0.062 * np.sin(t), 0.035 * np.cos(t))) for t in np.linspace(0, 6.283, 18)[:-1]],
           0.008, "chest", "dleather", closed=True)
    g.tube("correa", [b - d * 0.1, (-0.11, -0.04, 1.34), (0.0, -0.135, 1.16), (0.12, -0.07, 0.98), a + d * 0.06], 0.012, "chest", "dleather")
    rng = np.random.default_rng(4)
    arrows = []
    for i in range(7):
        base = b + rng.uniform(-0.028, 0.028, 3)
        tip = base + d * rng.uniform(0.17, 0.25) + rng.uniform(-0.03, 0.03, 3)
        arrows.append(sdf.tube(f"flecha{i}", [base - d * 0.05, tip], [0.006, 0.006], "chest", "wood", seg=4))
        arrows.append(sdf.shard(f"pluma{i}", tip - d * 0.09, tip + d * 0.02, 0.024, "chest", "fletch", seg=3, seed=i))
    c.sheet(arrows)
    # ---- arco recurvo en la izquierda (vertical, palas que se curvan hacia el frente y vuelven en la punta)
    profile = [(-HALF, 0.02), (-HALF * 0.94, 0.085), (-HALF * 0.78, 0.040), (-HALF * 0.5, -0.040), (-HALF * 0.2, -0.030), (0.0, 0.0),
               (HALF * 0.2, -0.030), (HALF * 0.5, -0.040), (HALF * 0.78, 0.040), (HALF * 0.94, 0.085), (HALF, 0.02)]
    pts = [GRIP + (0, y, z) for z, y in profile]
    pts[0], pts[-1] = NOCK - (0, 0, HALF), NOCK + (0, 0, HALF)
    g.tube("arco", pts, [0.008, 0.011, 0.014, 0.019, 0.022, 0.024, 0.022, 0.019, 0.014, 0.011, 0.008], "hand.l", "wood", seg=7)
    gr = P("puno_arco", "hand.l", 130, "dleather", 0.0045, 0.003)
    gr.cap(GRIP + (0, 0, -0.065), GRIP + (0, 0, 0.065), 0.027)
    g.tube("punta_a", [pts[-2], pts[-1]], [0.016, 0.010], "hand.l", "horn", seg=6)
    g.tube("punta_b", [pts[1], pts[0]], [0.016, 0.010], "hand.l", "horn", seg=6)
    for bone, sg in (("cuerda_a", 1), ("cuerda_b", -1)):
        g.tube(bone, [NOCK + (0, 0, sg * HALF), NOCK - (0, 0, sg * 0.05)], 0.0042, bone, "linen", seg=4)
    # cuchillo en la cadera derecha
    kn = P("cuchillo", "hips", 180, "steel", 0.004, 0.003)
    kn.limb([(-0.155, -0.03, 0.93), (-0.185, -0.04, 0.78), (-0.19, -0.06, 0.72)], [0.016, 0.012, 0.002])
    kn.cap((-0.155, -0.03, 0.93), (-0.14, -0.025, 1.02), 0.014, 0.014, mat="dleather")

    # ---- élite: pluma larga en la capucha, púas de hueso en el arco y manojo de flechas negras
    el = [sdf.tube("elite:pluma", [o + (0.09, 0.02, 0.07), o + (0.17, 0.10, 0.20), o + (0.20, 0.24, 0.26)], [0.006, 0.030, 0.004], "head", "fletch", seg=4)]
    for i, (z, sg) in enumerate(((HALF * 0.55, -1), (HALF * 0.8, -1), (-HALF * 0.55, -1), (-HALF * 0.8, -1))):
        a_ = GRIP + (0, -0.02, z)
        el.append(sdf.shard(f"elite:pua{i}", a_, a_ + (0, -0.11, 0.05 * np.sign(z)), 0.018, "hand.l", "horn", seed=i))
    for i in range(6):
        base = np.array((0.13, 0.17, 1.30)) + rng.uniform(-0.03, 0.03, 3)
        tip = base + (0.12 + 0.01 * i, 0.02, 0.22)
        el.append(sdf.tube(f"elite:flecha{i}", [(0.02, 0.17, 1.05), tip], [0.006, 0.006], "chest", "iron", seg=4))
        el.append(sdf.shard(f"elite:aleta{i}", tip - (0.05, 0, 0.09), tip + (0.01, 0, 0.02), 0.025, "chest", "fletch", seg=3, seed=i))
    c.sheet(el)
    hu.animar(c, STYLE, own)
    return c


STYLE = dict(
    hands=dict(l=(0.07, -0.10, 0.13), r=(-0.03, -0.02, 0.02)), aim=dict(l=(0.0, 0.0, 0.55)),
    crouch=0.025, lean=0.02, twist=0.34, head=0.0, lead=0.07, weight=0.028, fall="front",
    rise=dict(l=(0.9, 0, 0)), drop=dict(l=(1.4, 0, 0)),
    walk=dict(amp=0.20, duty=0.60, lift=0.07, sink=0.03, bob=0.022, sway=0.012, hip=0.13, roll=0.05, lean=0.02, shoulder=0.05,
              swing=0.09, arm=dict(l=0.3, r=1.0)),
    run=dict(amp=0.40, duty=0.36, lift=0.26, sink=0.05, bob=0.055, sway=0.012, hip=0.12, lean=0.22, shoulder=0.12,
             swing=0.20, up=0.14, arm=dict(l=0.4, r=1.2)),
    block=dict(l=(-0.12, -0.24, 0.30), al=(0.0, 0.0, -0.9), r=(0.20, -0.16, 0.34), lean=0.08),
    atk=dict(
        attack_a=dict(w=dict(l=(0.16, 0.04, 0.22), al=(-0.3, 0, 0.6), turn=0.6, lean=-0.06),
                      h=dict(l=(-0.26, -0.28, 0.34), al=(0.2, 0, -1.3), turn=-0.6, lean=0.14, y=-0.10), step=0.18, foot="r"),
        attack_b=dict(w=dict(r=(-0.02, 0.22, 0.35), turn=-0.6, lean=-0.08, y=0.05),
                      h=dict(r=(0.22, -0.40, 0.42), turn=0.55, lean=0.20, y=-0.14, z=-0.06), step=0.24),
        attack_c=dict(w=dict(r=(0.0, 0.14, 0.14), turn=-0.35, z=-0.12),
                      h=dict(r=(0.14, -0.42, 0.24), turn=0.30, lean=0.26, y=-0.20, z=-0.08), step=0.30),
        summon=dict(w=dict(r=(-0.04, -0.04, 0.78), head=-0.2), h=dict(r=(0.10, -0.12, 0.70), head=-0.15))))


def own(name, t, x, P):
    s, TAU = np.sin, bp.TAU
    draw = 0.0
    if name in ("cast", "cast_big"):  # perfil, arco al frente, tensa hasta la mejilla y suelta en 1.0
        T = bp.LEN[name]
        raise_ = arc(x, (0, 0), (0.34, 1), (1.20, 1), (T, 0))
        pull = arc(x, (0, 0), (0.22, 0), (0.80, 1), (0.96, 1.04), (T, 1.04))
        let = arc(x, (0, 0), (0.97, 0), (1.02, 1), (T, 1))
        draw = 0.34 * pull * (1 - let)
        high = name == "cast_big"
        P.chest = E(-0.05 * raise_ - (0.20 * raise_ if high else 0), 0.34 - 0.90 * raise_, 0)
        P.head = E(-0.20 * raise_ if high else 0.0, -0.30 + 0.76 * raise_, 0)
        P.hand["l"] = P.hand["l"] * (1 - raise_) + v(0.00, -0.46, 0.50 + (0.16 if high else 0.0)) * raise_
        P.aim["l"] = E(-0.35 * raise_ if high else 0.0, 0.62 * raise_, 0.55 * (1 - raise_))
        reach = v(0.36, -0.36, 0.48)            # junto a la cuerda
        cheek = v(0.17, -0.09, 0.50)            # la mano en la mejilla
        go = arc(x, (0, 0), (0.24, 1), (T, 1))
        P.hand["r"] = P.hand["r"] * (1 - go) + (reach + (cheek - reach) * pull + v(-0.12, 0.14, 0.02) * let) * go * raise_ \
            + P.hand["r"] * go * (1 - raise_)
        if high:  # rodilla a tierra
            P.off = P.off + v(0, 0.03, -0.30) * raise_
            P.foot["r"] = P.foot["r"] + v(0, 0.30, 0) * raise_
    elif name == "idle":  # sopesa el arco y mira lejos
        k = arc(t, (0, 0), (0.5, 0), (0.62, 1), (0.85, 1), (0.95, 0), (1, 0))
        P.hand["r"] = P.hand["r"] + v(0.10, -0.06, 0.62) * k
        P.head = E(0.08 * k, -0.5 * k, 0) @ P.head
    elif name == "taunt":  # tensa en vacío al cielo y suelta, después se toca la garganta
        k = arc(t, (0, 0), (0.2, 1), (0.6, 1), (0.75, 0), (1, 0))
        k2 = arc(t, (0, 0), (0.7, 0), (0.82, 1), (0.94, 1), (1, 0))
        P.hand["l"] = P.hand["l"] + v(-0.05, -0.34, 0.50) * k
        P.aim["l"] = E(-0.7 * k, 0.1, 0.55 * (1 - k))
        P.hand["r"] = P.hand["r"] + v(0.24, -0.22, 0.52) * k + v(0.20, -0.20, 0.46) * k2
        draw = 0.22 * k * (t < 0.55)
        P.head = E(-0.25 * k, 0.2 * k2, 0.14 * k2) @ P.head
    elif name == "dodge":  # salto corto hacia atrás
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        P.root_off = v(0, 0.0, 0.22 * k)
        P.foot["l"] = P.foot["l"] + v(0, -0.14 * k, 0.06 * k)
    a = np.arcsin(min(0.9, draw / HALF))
    P.local["cuerda_a"], P.local["cuerda_b"] = E(a), E(-a)
