"""Bobinador de las Agujas: encorvado bajo una bobina de cobre que le pasa la cabeza, con aisladores de porcelana,
antiparras redondas, abrigo aislante engomado, guantelete con bobina en la izquierda y pértiga de dos puntas en la
derecha. Anda a pasitos, cargado. Élite: segunda corona de aisladores y arcos encendidos."""
import math

import numpy as np

import bipedo as bp
import core
import humano as hu
import sdf
from bipedo import E, arc, v

J = hu.joints(0.97, shoulder=0.185, stance=0.155, stoop=0.14)
COIL = np.array((0.0, 0.34, 1.47))


def build(cid="bobinador_carrete"):
    c = core.Creature(cid, tex=1024, emis=4.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J)
    c.mouth, c.centre = (0, -0.55, 1.20), (0, 0.05, 1.02)
    c.mats = hu.base_mats(
        coat=dict(c="1e4a50", c2="102c32", kind="hide", rough=0.35, hi=0.8, bump=1.2),
        cap=dict(c="4a3020", c2="2c1a10", kind="hide", rough=0.5, bump=1.4),
        porc=dict(c="e0dac8", c2="aca694", kind="bone", rough=0.22, hi=0.8, bump=0.4),
        spark=dict(c="80ecff", glow=("58d0ff", 1.0)),
        lens=dict(c="b0f8ff", glow=("70e0ff", 0.55)))
    c.apagados = ["elite"]
    g = hu.Gente(c, J)
    H, P = g.H, g.part
    g.torso("coat", w=1.05, d=1.08)
    o = g.head(beard=1, hair=False)
    g.arms("coat", r=(0.066, 0.056, 0.038), bracer="dleather", glove="dleather", size=1.12)
    g.legs("pants", "dleather", r=(0.082, 0.056, 0.046), toe=1.05)
    # ---- abrigo engomado largo con cuello alto, correas, caja de bornes al pecho
    g.skirt("abrigo", [(1.34, 0.19, 0.17, 0.05), (1.10, 0.165, 0.145, 0.03), (0.92, 0.20, 0.175, 0.03), (0.66, 0.22, 0.195, 0.03),
                       (0.45, 0.235, 0.21, 0.04)], "coat", folds=0.010, nfold=7, nu=44, nv=16, open_front=0.22, ragged=0.06, seed=4, follow=0.6)
    g.skirt("cuello_alto", [(1.50, 0.115, 0.13, -0.08), (1.40, 0.145, 0.155, -0.02), (1.32, 0.20, 0.17, 0.04)], "coat", folds=0.004,
            open_front=0.55, nu=34, nv=5, ragged=0.0, seed=1)
    g.belt("cinto", (0, 0.05, 1.05), 0.16, 0.135, 0.020, "hips", "dleather")
    for x in (-1, 1):
        g.tube(f"correa{x}", [(x * 0.07, -0.085, 1.10), (x * 0.14, -0.10, 1.30), (x * 0.15, 0.0, 1.45), (x * 0.09, 0.19, 1.45)], 0.018,
               "chest", "dleather")
    bx = P("bornes", "chest", 260, "brass", 0.005, 0.004, sharp=30)
    bx.box((0, -0.135, 1.22), (0.070, 0.032, 0.055), round_=0.012)
    for x in (-1, 1):
        bx.cap((x * 0.035, -0.165, 1.24), (x * 0.035, -0.20, 1.24), 0.014, mat="porc", k=0.002)
    bx.ell((0, -0.168, 1.20), (0.018, 0.010, 0.018), mat="spark", k=0.002)
    # ---- gorro de cuero con orejeras y antiparras redondas
    cp = P("gorro", "head", 420, "cap", 0.0055, 0.012)
    cp.ell(o + (0, 0.012, 0.040), (0.098, 0.110, 0.092))
    for x in (-1, 1):
        cp.cap(o + (x * 0.090, 0.012, 0.02), o + (x * 0.086, -0.01, -0.085), 0.030, 0.022)
    cp.ell(o + (0, -0.11, -0.015), (0.095, 0.075, 0.075), sub=True, k=0.006)
    for x in (-1, 1):
        gl = P(f"antiparra{x}", "head", 140, "brass", 0.0035, 0.002)
        gl.torus(tuple(o + (x * 0.038, -0.105, 0.012)), 0.026, 0.008, (90, 0, 0))
        gl.ell(o + (x * 0.038, -0.100, 0.012), (0.024, 0.008, 0.024), mat="lens", k=0.001)
    g.tube("cinta", hu.ring(o + (0, 0, 0.012), 0.10, 0.112, 22), 0.007, "head", "dleather", closed=True)
    # ---- la bobina: carretel vertical de cobre sobre un bastidor, con discos, espiras y aisladores
    core_ = P("carretel", "chest", 700, "copper", 0.0065, 0.004)
    core_.cap(COIL + (0, 0, -0.26), COIL + (0, 0, 0.36), 0.075)
    for dz, r in ((-0.27, 0.165), (0.25, 0.175)):
        core_.ell(COIL + (0, 0, dz), (r, r * 0.85, 0.024), mat="wood", k=0.003)
    core_.ell(COIL + (0, 0, 0.41), (0.075, 0.075, 0.060), mat="brass", k=0.004)
    wire = []
    for i in range(150):
        a, u = i / 150 * math.tau * 11, i / 149
        r = 0.105 + 0.012 * math.sin(u * 9)
        wire.append(COIL + (r * math.cos(a), r * 0.85 * math.sin(a), -0.24 + 0.47 * u))
    g.tube("espiras", wire, 0.015, "chest", "copper", seg=4)
    fr = P("bastidor", "chest", 320, "iron", 0.0055, 0.004, sharp=30)
    for x in (-1, 1):
        fr.box((x * 0.17, 0.27, 1.40), (0.016, 0.020, 0.32), round_=0.006)
    for z in (1.16, 1.60):
        fr.box((0, 0.225, z), (0.175, 0.018, 0.020), round_=0.006)
    for x in (-1, 1):
        ins = P(f"aislador{x}", "chest", 240, "porc", 0.0045, 0.003)
        ins.cap((x * 0.17, 0.27, 1.70), (x * 0.25, 0.30, 1.86), 0.018, mat="iron")
        for i in range(3):
            u = 0.25 + 0.25 * i
            ins.ell((x * (0.17 + 0.08 * u), 0.27 + 0.03 * u, 1.70 + 0.16 * u), (0.040, 0.040, 0.013), (0, x * 26, 0), k=0.002)
        ins.ell((x * 0.258, 0.303, 1.885), (0.028, 0.028, 0.028), mat="spark", k=0.002)
    g.tube("arco_bobina", [(-0.258, 0.303, 1.885), (-0.09, 0.32, 1.94), (-0.03, 0.34, 1.88), (0.07, 0.34, 1.96), (0.258, 0.303, 1.885)],
           0.006, "chest", "spark", seg=4)
    g.tube("manguera", [(0.10, 0.27, 1.24), (0.27, 0.14, 1.18), (0.30, 0.02, 1.06), (0.30, -0.06, 0.93)], 0.016, "chest", "dleather")
    # ---- guantelete con bobina (izquierda) y pértiga de dos puntas (derecha)
    e, h = H["lowerarm.l"], H["hand.l"]
    gt = P("guantelete", "lowerarm.l", 340, "brass", 0.0045, 0.003)
    gt.cap(e + (h - e) * 0.40, e + (h - e) * 0.92, 0.050, 0.046)
    for u in (0.48, 0.60, 0.72, 0.84):
        gt.torus(tuple(e + (h - e) * u), 0.055, 0.010, (12, -14, 0), mat="copper", k=0.002)
    gt.ell(e + (h - e) * 0.65 + (0.055, 0, 0), (0.014, 0.020, 0.040), mat="spark", k=0.002)
    hr = H["handslot.r"]
    st = P("pertiga", "hand.r", 340, "wood", 0.0048, 0.003)
    st.cap(hr + (0, 0.16, 0), hr + (0, -0.42, 0), 0.018)
    st.ell(hr + (0, 0.17, 0), (0.026, 0.022, 0.026), mat="brass")
    for i in range(4):
        st.ell(hr + (0, -0.30 - 0.035 * i, 0), (0.038, 0.011, 0.038), mat="porc", k=0.002)
    pr = P("horquilla", "hand.r", 260, "copper", 0.0042, 0.003)
    for z in (-1, 1):
        pr.limb([hr + (0, -0.43, 0), hr + (0, -0.48, z * 0.055), hr + (0, -0.60, z * 0.045)], [0.016, 0.012, 0.005])
        pr.ell(hr + (0, -0.605, z * 0.045), (0.014, 0.014, 0.014), mat="spark")

    # ---- élite: corona de aisladores sobre el carretel y arcos entre las puntas
    el = []
    for i in range(6):
        a = i * math.tau / 6
        base = COIL + (0.13 * math.cos(a), 0.11 * math.sin(a), 0.27)
        tip = base + (0.13 * math.cos(a), 0.10 * math.sin(a), 0.22)
        el.append(sdf.tube(f"elite:varilla{i}", [base, tip], [0.012, 0.008], "chest", "iron", seg=5))
        el.append(sdf.shard(f"elite:chispa{i}", tip - (0, 0, 0.03), tip + (0.02, 0, 0.09), 0.030, "chest", "spark", seg=5, seed=i))
    el.append(sdf.tube("elite:arco", [hr + (0, -0.60, -0.045), hr + (0.03, -0.66, -0.01), hr + (-0.02, -0.65, 0.02), hr + (0, -0.60, 0.045)],
                       0.008, "hand.r", "spark", seg=4))
    c.sheet(el)
    hu.animar(c, STYLE, own)
    return c


STYLE = dict(
    hands=dict(l=(0.05, -0.12, 0.10), r=(-0.10, -0.12, 0.12)), aim=dict(r=(-0.35, -0.15, 0.0)),
    crouch=0.075, lean=0.10, twist=0.05, head=-0.14, lead=0.06, spread=0.015, weight=0.022, fall="front",
    rise=dict(r=(-0.4, 0, 0)), drop=dict(r=(1.3, 0, 0)),
    walk=dict(amp=0.14, duty=0.70, lift=0.055, sink=0.09, bob=0.022, sway=0.05, hip=0.04, roll=0.07, lean=0.05, shoulder=0.03,
              swing=0.05, arm=dict(l=1.0, r=0.5)),
    run=dict(amp=0.27, duty=0.52, lift=0.12, sink=0.12, bob=0.035, sway=0.04, hip=0.05, roll=0.06, lean=0.20, shoulder=0.06,
             swing=0.09, arm=dict(l=1.1, r=0.6)),
    block=dict(l=(-0.14, -0.26, 0.40), r=(0.12, -0.18, 0.28), ar=(-1.4, 0.8, 0), lean=0.08, z=-0.06),
    atk=dict(
        attack_a=dict(w=dict(r=(-0.04, 0.18, 0.24), ar=(-0.1, -0.2, 0), l=(0.02, -0.22, 0.28), turn=-0.45, y=0.06),
                      h=dict(r=(0.14, -0.38, 0.34), ar=(0.05, 0.15, 0), l=(0.10, 0.12, 0.04), turn=0.45, lean=0.18, y=-0.14, z=-0.04), step=0.20),
        attack_b=dict(w=dict(r=(-0.10, 0.02, 0.66), ar=(-1.8, -0.2, 0), l=(0.04, -0.12, 0.18), turn=-0.5, lean=-0.14),
                      h=dict(r=(0.22, -0.30, 0.16), ar=(0.45, 0.5, 0), l=(0.12, 0.10, 0.0), turn=0.55, lean=0.24, z=-0.10, y=-0.10), step=0.20, foot="r"),
        attack_c=dict(w=dict(l=(0.0, 0.12, 0.24), turn=0.45, y=0.06), h=dict(l=(-0.10, -0.42, 0.44), turn=-0.45, lean=0.20, y=-0.14), step=0.24, foot="r"),
        cast=dict(w=dict(r=(0.0, 0.14, 0.34), ar=(-0.3, -0.2, 0), l=(-0.14, -0.20, 0.34), turn=-0.35, lean=-0.06, y=0.05),
                  h=dict(r=(0.22, -0.42, 0.46), ar=(0.0, 0.1, 0), l=(0.06, -0.06, 0.14), turn=0.32, lean=0.14, y=-0.12, head=-0.08), step=0.18),
        cast_big=dict(w=dict(r=(0.04, -0.08, 0.70), ar=(-1.6, 0.15, 0), l=(-0.04, -0.08, 0.70), lean=-0.26, head=-0.22),
                      h=dict(r=(0.12, -0.34, 0.06), ar=(0.55, 0.15, 0), l=(-0.10, -0.32, 0.04), lean=0.34, z=-0.20)),
        summon=dict(w=dict(l=(0.04, -0.14, 0.64), r=(-0.04, -0.10, 0.60), ar=(-1.55, 0, 0), head=-0.2),
                    h=dict(l=(0.14, -0.14, 0.56), r=(-0.14, -0.10, 0.60), ar=(-1.55, 0, 0), head=-0.15))))


def own(name, t, x, P):
    s, TAU = np.sin, bp.TAU
    if name == "idle":  # se acomoda la carga y ajusta los bornes del pecho; a veces le da un chispazo
        k = arc(t, (0, 0), (0.25, 0), (0.38, 1), (0.60, 1), (0.72, 0), (1, 0))
        P.hand["l"] = P.hand["l"] + v(-0.20 + 0.02 * s(TAU * 6 * t), -0.14, 0.22) * k
        P.head = E(0.22 * k, -0.1 * k, 0) @ P.head
        jolt = arc(t, (0, 0), (0.80, 0), (0.83, 1), (0.90, 0), (1, 0))
        P.chest = E(-0.12 * jolt, 0, 0.08 * jolt) @ P.chest
        P.head = E(-0.2 * jolt, 0, 0.2 * jolt) @ P.head
    elif name in ("walk", "run"):  # la carga llega tarde al paso
        P.spine = E(0.035 * s(2 * TAU * t - 1.0)) @ P.spine
    elif name == "taunt":  # junta las puntas y sacude todo el cuerpo con la descarga
        k = arc(t, (0, 0), (0.2, 1), (0.8, 1), (1, 0))
        j = s(TAU * 11 * t) * k * (0.3 < t < 0.75)
        P.hand["l"] = P.hand["l"] + v(-0.16, -0.26, 0.40) * k
        P.hand["r"] = P.hand["r"] + v(0.14, -0.20, 0.34) * k + v(0, 0, 0.02 * j)
        P.aim["r"] = E(-0.35 - 0.5 * k, -0.15 + 1.2 * k, 0)
        P.chest = E(0.04 * j, 0.07 * j, 0) @ P.chest
        P.head = E(-0.2 * k + 0.08 * j, 0.1 * j, 0) @ P.head
