"""Saboteador del Faro: agazapado y escurridizo, cabeza envuelta con un solo lente, bandolera de cartuchos, barrilete de
pólvora a la cadera, mecha enrollada a la espalda, una bomba encendida en la derecha y un garfio en la izquierda.
Anda a zancadas largas, casi sentado. Élite: segundo barrilete, bengalas y placa en la cara."""
import math

import numpy as np

import bipedo as bp
import core
import humano as hu
import sdf
from bipedo import E, arc, v
from deformar import estirar

J = hu.joints(0.96, shoulder=0.175, hip=0.095, stance=0.15, stoop=0.11, arm=1.06)


def build(cid="saboteador_mecha"):
    c = core.Creature(cid, tex=1024, emis=4.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J)
    c.mouth, c.centre = (-0.1, -0.55, 1.10), (0, 0, 0.92)
    c.mats = hu.base_mats(
        wrap=dict(c="7a2a1c", c2="481610", kind="cloth", rough=0.94, burn_hem=0.02, hem_glow="ff6a18"),
        suit=dict(c="2c2624", c2="181412", kind="cloth", rough=0.95),
        vest=dict(c="4a3424", c2="2a1c12", kind="hide", rough=0.6, hi=0.7),
        paper=dict(c="b04830", c2="7c2c1c", kind="cloth", rough=0.85),
        bomb=dict(c="2a282c", c2="18161a", kind="metal", rough=0.45, metal=0.8, hi=0.9, rust="4a2c1c", rusty=0.5),
        fire=dict(c="ffb040", glow=("ff7a10", 1.0)),
        lens=dict(c="ff9a50", glow=("ff5a14", 0.8)))
    c.apagados = ["elite"]
    g = hu.Gente(c, J)
    H, P = g.H, g.part
    g.torso("suit", w=0.92)
    o = g.o()
    g.caras((0.92, 0.85, 1.05))
    g.arms("suit", r=(0.052, 0.042, 0.031), bracer="vest", glove="dleather", size=1.05)
    g.legs("suit", "vest", r=(0.072, 0.050, 0.038))
    # ---- chaleco, cintos y bandolera de cartuchos
    ve = P("quita_ropa:chaleco", "chest", 420, "vest", 0.007, 0.015, ((0.003, 28, 2),))
    ve.cap(H["spine"] + (0, 0, 0.02), H["chest"] + (0, 0, 0.07), 0.116, 0.142, squash=(1.1, 0.83, 1.0))
    g.belt("cinto", (0, 0.035, 1.02), 0.140, 0.118, 0.018, "hips", "dleather")
    band = [np.array(p) for p in ((0.17, -0.07, 1.34), (0.06, -0.155, 1.22), (-0.07, -0.135, 1.08), (-0.14, -0.05, 1.00))]
    g.tube("bandolera", band, 0.019, "chest", "dleather")
    for i in range(3):
        u = i / 2 * 1.15
        a = band[int(u)] + (band[min(int(u) + 1, 3)] - band[int(u)]) * (u - int(u))
        ch = P(f"cartucho{i}", "chest", 110, "paper", 0.004, 0.002)
        ch.cap(a + (0.008, -0.012, -0.030), a + (0.018, -0.014, 0.045), 0.023)
        ch.cap(a + (0.022, -0.014, 0.045), a + (0.024, -0.015, 0.072), 0.006, mat="rope", k=0.002)
    # ---- cabeza envuelta, un lente a la izquierda, capucha de trapos con puntas
    def vendado():
        wr = P("vendas", "head", 620, "wrap", 0.005, 0.012, ((0.004, 45, 3),))
        wr.ell(o + (0, 0.004, 0.015), (0.100, 0.110, 0.108))
        wr.ell(o + (0, -0.035, -0.070), (0.078, 0.080, 0.058))
        wr.box(o + (0, -0.11, 0.018), (0.075, 0.035, 0.014), sub=True, k=0.004, mat="dark")
        ln = P("lente", "head", 180, "brass", 0.0035, 0.003)
        ln.cap(o + (0.036, -0.08, 0.016), o + (0.040, -0.138, 0.016), 0.027)
        ln.ell(o + (0.040, -0.140, 0.016), (0.022, 0.010, 0.022), mat="lens", k=0.001)
        for i, (x, z) in enumerate(((0.06, 0.02), (-0.07, -0.03))):
            g.tube_o(f"cabo{i}", [o + (x, 0.08, z), o + (x * 1.8, 0.17, z - 0.07), o + (x * 2.0, 0.20, z - 0.20)], [0.028, 0.018, 0.004],
                   "head", "wrap", seg=4)
    g.opcion("toca_a", vendado)

    def antiparras():
        cp = P("gorra", "head", 420, "vest", 0.0055, 0.012)
        cp.ell(o + (0, 0.012, 0.035), (0.102, 0.114, 0.100))
        for x in (-1, 1):
            cp.cap(o + (x * 0.092, 0.012, 0.02), o + (x * 0.082, -0.02, -0.095), 0.030, 0.018)
        cp.ell(o + (0, -0.11, -0.015), (0.092, 0.078, 0.078), sub=True, k=0.006)
        for x in (-1, 1):
            gl = P(f"antiparra{x}", "head", 130, "brass", 0.0035, 0.002)
            gl.torus(tuple(o + (x * 0.036, -0.102, 0.040)), 0.025, 0.008, (78, 0, 0))
            gl.ell(o + (x * 0.036, -0.097, 0.040), (0.023, 0.008, 0.023), mat="lens", k=0.001)
    g.opcion("toca_b", antiparras)

    def tapabocas():
        g.pelo("melena")
        tb = P("tapabocas", "head", 260, "wrap", 0.0055, 0.012, ((0.003, 40, 4),))
        tb.ell(o + (0, -0.040, -0.060), (0.090, 0.092, 0.050))
        tb.ell(o + (0, -0.02, -0.11), (0.078, 0.078, 0.042))
    g.opcion("toca_c", tapabocas)
    g.skirt("quita_ropa:harapo", [(1.40, 0.175, 0.13, 0.05), (1.22, 0.215, 0.16, 0.06), (1.05, 0.23, 0.18, 0.07)], "wrap", folds=0.018,
            nfold=9, open_front=0.9, nu=34, nv=8, ragged=0.55, seed=6, holes=0.1)
    g.skirt("quita_ropa:faldilla", [(1.03, 0.14, 0.12, 0.035), (0.84, 0.175, 0.15, 0.035), (0.66, 0.18, 0.165, 0.04)], "suit", folds=0.012,
            arc=(0.8, 5.5), nu=30, nv=8, ragged=0.5, seed=3)
    # ---- barrilete a la cadera izquierda, rollo de mecha a la espalda
    bc = np.array((0.235, 0.085, 0.90))
    kg = P("barrilete", "hips", 420, "wood", 0.0055, 0.006)
    kg.cap(bc + (0, -0.055, 0), bc + (0, 0.055, 0), 0.078)
    for dy in (-0.075, 0.075):
        kg.torus(tuple(bc + (0, dy, 0)), 0.076, 0.011, (90, 0, 0), mat="iron", k=0.002)
    g.tube("correa_barril", [bc + (-0.03, 0, 0.09), (0.15, 0.03, 1.02)], 0.012, "hips", "dleather")
    g.tube("mecha_barril", [bc + (0.01, 0.09, 0.02), bc + (0.05, 0.16, 0.06), bc + (0.02, 0.18, 0.12)], 0.007, "hips", "rope")
    coil = [(-0.02 + (0.105 - 0.01 * (i // 22)) * math.cos(i / 22 * math.tau), 0.20 + 0.012 * (i // 22),
             1.20 + (0.105 - 0.01 * (i // 22)) * math.sin(i / 22 * math.tau)) for i in range(70)]
    g.tube("rollo_mecha", coil, 0.012, "chest", "rope", seg=4)
    g.tube("cabo_mecha", [coil[-1], (0.14, 0.22, 1.02), (0.12, 0.18, 0.80), (0.16, 0.16, 0.64)], 0.008, "chest", "rope", seg=4)
    ember = P("brasa", "chest", 100, "fire", 0.0035, 0.002)
    ember.ell((0.16, 0.16, 0.635), (0.016, 0.016, 0.022))
    # ---- la carga: segundo barrilete a la derecha y un atado de cargas largas cruzado sobre los hombros
    k2 = P("barrilete_der", "hips", 340, "wood", 0.0055, 0.006)
    k2.cap((-0.235, 0.085, 0.83), (-0.235, 0.085, 0.95), 0.085)
    for z in (0.81, 0.97):
        k2.torus((-0.235, 0.085, z), 0.083, 0.011, mat="iron", k=0.002)
    for i, (dy, dz, L) in enumerate(((0.0, 0.0, 0.43), (0.085, 0.035, 0.37), (0.04, 0.095, 0.40))):
        at = P(f"carga{i}", "chest", 300, "paper", 0.0065, 0.004)
        at.cap((-L, 0.235 + dy, 1.33 + dz), (L, 0.235 + dy, 1.33 + dz), 0.048)
        for x in (-1, 1):
            at.torus((x * (L - 0.09), 0.235 + dy, 1.33 + dz), 0.048, 0.010, (0, 90, 0), mat="iron", k=0.002)
    for x in (-0.22, 0.22):
        g.tube(f"atadura{x}", [(x, 0.20, 1.29), (x, 0.36, 1.33), (x, 0.28, 1.48), (x, 0.19, 1.40), (x, 0.20, 1.29)], 0.010, "chest", "rope")

    # ---- bomba en la derecha (colgada del puño) y garfio en la izquierda
    hr = H["handslot.r"]
    bm = P("bomba", "hand.r", 420, "bomb", 0.0048, 0.004)
    ctr = hr + (-0.005, -0.045, -0.045)
    bm.ell(ctr, (0.072, 0.072, 0.072))
    bm.torus(tuple(ctr), 0.070, 0.008, mat="iron", k=0.002)
    bm.cap(ctr + (0, -0.04, 0.05), ctr + (0, -0.06, 0.085), 0.020, mat="brass", k=0.002)
    g.tube("mecha_bomba", [ctr + (0, -0.06, 0.085), ctr + (-0.02, -0.09, 0.12), ctr + (-0.01, -0.13, 0.11)], 0.006, "hand.r", "rope", seg=4)
    for i in range(5):
        a = ctr + (-0.01, -0.13, 0.11)
        d = np.array((math.cos(i * 1.9) * 0.5, -0.5, math.sin(i * 1.9) * 0.8))
        c.sheet(sdf.shard(f"llama{i}", a, a + d * 0.06, 0.012, "hand.r", "fire", seg=3, seed=i))
    hl = H["handslot.l"]
    hk = P("garfio", "hand.l", 320, "iron", 0.0042, 0.003)
    hk.cap(hl + (0, 0.07, 0), hl + (0, -0.20, 0), 0.015, 0.013)
    hk.limb([hl + (0, -0.20, 0), hl + (0, -0.29, 0.02), hl + (0, -0.30, -0.06), hl + (0, -0.23, -0.095)], [0.015, 0.014, 0.011, 0.002])
    hk.cap(hl + (0, 0.07, 0), hl + (0, -0.05, 0), 0.019, mat="dleather")

    # ---- élite: segundo barrilete, bengalas encendidas a la espalda y placa remachada en la cara
    el = []
    for i, (x, l_) in enumerate(((-0.13, 0.55), (-0.08, 0.66), (0.10, 0.58))):
        a = np.array((x, 0.20, 1.12))
        tip = a + (x * 0.8, 0.10, l_)
        el.append(sdf.tube(f"elite:bengala{i}", [a, tip], [0.022, 0.022], "chest", "paper", seg=6))
        el.append(sdf.shard(f"elite:fuego{i}", tip - (0, 0, 0.02), tip + (x * 0.15, 0.02, 0.13), 0.035, "chest", "fire", seg=5, seed=i))
    c.sheet(el)
    pl = P("elite:placa", "head", 260, "iron", 0.0042, 0.004, sharp=35)
    pl.box(o + (-0.030, -0.112, -0.040), (0.055, 0.014, 0.060), (0, 0, -10), round_=0.008)
    for dz in (-0.04, 0.04):
        pl.ell(o + (-0.068, -0.126, -0.040 + dz), (0.008, 0.008, 0.008), mat="brass", k=0.001)
    estirar(c, ((0, 0.09, 0.95, 2.0), (0, 0.08, 0.66, 1.71)), ((0, 0.95, 1.2), (1.45, 1.25, 1.08)), ((0, 0.09, 0.50, 0.95), (0, 0, -0.14, 0.05)))
    hu.animar(c, STYLE, own)
    return c


STYLE = dict(
    hands=dict(l=(0.04, -0.18, 0.18), r=(-0.12, -0.08, 0.12)), aim=dict(l=(0.10, 0.45, 0.0)),
    crouch=0.17, lean=0.30, twist=0.16, head=-0.30, lead=0.17, spread=0.035, weight=0.045, fall="back",
    rise=dict(l=(-0.3, 0, 0)), drop=dict(l=(1.2, 0, 0)),
    walk=dict(amp=0.33, duty=0.55, lift=0.15, sink=0.20, bob=0.035, sway=0.045, hip=0.14, lean=0.05, shoulder=0.18,
              swing=0.15, arm=dict(l=0.6, r=0.8)),
    run=dict(amp=0.50, duty=0.34, lift=0.28, sink=0.18, bob=0.05, sway=0.02, hip=0.16, lean=0.30, shoulder=0.22,
             swing=0.24, up=0.05, arm=dict(l=0.9, r=1.0)),
    block=dict(l=(-0.12, -0.22, 0.38), al=(-1.2, -0.6, 0), r=(0.10, -0.14, 0.34), lean=0.06, z=-0.04),
    atk=dict(
        attack_a=dict(w=dict(l=(0.14, -0.02, 0.44), al=(-1.4, 0.3, 0), turn=0.6, lean=-0.14),
                      h=dict(l=(-0.22, -0.32, 0.12), al=(0.6, -0.4, 0), turn=-0.55, lean=0.20, y=-0.14, z=-0.04), step=0.24, foot="r"),
        attack_b=dict(w=dict(l=(0.10, -0.34, 0.10), al=(0.1, 0.3, 0), r=(-0.10, 0.14, 0.22), turn=-0.3, y=0.04),
                      h=dict(l=(-0.04, 0.12, 0.14), al=(0.0, 0.8, 0), r=(0.20, -0.36, 0.34), turn=0.6, lean=0.16, y=-0.14), step=0.22),
        attack_c=dict(w=dict(l=(0.02, 0.06, 0.20), r=(-0.06, 0.08, 0.16), y=0.10, z=-0.10, lean=-0.06),
                      h=dict(l=(-0.08, -0.34, 0.34), al=(0.2, -0.3, 0), r=(0.08, -0.34, 0.30), lean=0.34, y=-0.32, z=-0.04, head=-0.2), step=0.40),
        cast=dict(w=dict(r=(-0.14, 0.24, 0.62), l=(-0.02, -0.26, 0.34), turn=-0.75, lean=-0.20, y=0.08),
                  h=dict(r=(0.20, -0.42, 0.52), l=(0.14, 0.10, 0.02), turn=0.60, lean=0.24, y=-0.18, z=-0.02, head=-0.1), step=0.30),
        cast_big=dict(w=dict(r=(0.04, -0.04, 0.66), l=(0.04, -0.10, 0.40), lean=-0.16, head=-0.16),
                      h=dict(r=(0.18, -0.34, 0.16), l=(0.06, -0.16, 0.22), lean=0.20, z=-0.11, head=0.2), step=0.20),
        summon=dict(w=dict(r=(0.02, -0.14, 0.66), head=-0.25), h=dict(r=(-0.12, -0.10, 0.64), head=-0.2, turn=-0.3))))


def own(name, t, x, P):
    s, TAU = np.sin, bp.TAU
    if name == "idle":  # sopesa la bomba en la palma y mira por encima del hombro
        P.hand["r"] = P.hand["r"] + v(0, -0.03, 0.05 * max(0.0, s(TAU * 3 * t)) * (t < 0.66))
        k = arc(t, (0, 0), (0.66, 0), (0.74, 1), (0.92, 1), (1, 0))
        P.head = E(0, -0.8 * k, 0) @ P.head
        P.chest = E(0, -0.25 * k, 0) @ P.chest
    elif name == "taunt":  # sacude la bomba junto al oído y se ríe encogido
        k = arc(t, (0, 0), (0.2, 1), (0.82, 1), (1, 0))
        j = s(TAU * 7 * t) * k
        P.hand["r"] = P.hand["r"] + v(-0.02, -0.06, 0.62 + 0.04 * j) * k
        P.head = E(0.05 * j * j, -0.35 * k, -0.22 * k) @ P.head
        P.spine = E(0.06 * abs(j)) @ P.spine
        P.hand["l"] = P.hand["l"] + v(0.12, 0.02, -0.06) * k
    elif name == "cast_big":  # planta la carga: rodilla abajo
        k = arc(x, (0, 0), (0.80, 0), (1.0, 1), (1.20, 1), (1.45, 0))
        P.foot["r"] = P.foot["r"] + v(0, 0.22, 0) * k
