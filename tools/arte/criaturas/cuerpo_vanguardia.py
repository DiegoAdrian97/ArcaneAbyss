"""Vanguardia de Latón: alta y rígida. Armadura de latón de placas rectas, yelmo en torre con cresta, pavés angosto en
el antebrazo, alabarda más alta que ella y una vara con aisladores a la espalda. Marcha a paso de desfile, sin mecerse.
Élite: cresta doble, pararrayos en los hombros y hoja cargada."""
import numpy as np

import bipedo as bp
import core
import humano as hu
import sdf
from bipedo import E, arc, v

J = hu.joints(1.09, shoulder=0.225, hip=0.11, stance=0.125, arm=1.02)


def build(cid="vanguardia_laton"):
    c = core.Creature(cid, tex=1024, emis=4.0)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J)
    c.mouth, c.centre = (0, -0.45, 1.55), (0, 0, 1.14)
    c.mats = hu.base_mats(
        plate=dict(c="c89640", c2="80591e", kind="metal", rough=0.30, metal=0.96, hi=1.0, rust="3c6050", rusty=0.45),
        dplate=dict(c="7a5a28", c2="4a3414", kind="metal", rough=0.42, metal=0.92, rust="2c4a3c", rusty=0.6),
        sash=dict(c="1c4a54", c2="0e2c34", kind="cloth", rough=0.9, trim="d0a040", burn_hem=0.012),
        porc=dict(c="d8d2c0", c2="a8a292", kind="bone", rough=0.25, hi=0.8, bump=0.4),
        spark=dict(c="7ae8ff", glow=("60d8ff", 1.0)))
    c.apagados = ["elite"]
    g = hu.Gente(c, J)
    H, P = g.H, g.part
    k = 1.09
    g.torso("dleather", w=1.0)
    o = g.head(beard=0, hair=False)
    g.arms("dplate", r=(0.064, 0.052, 0.040), bracer="plate", glove="dleather", size=1.14)
    g.legs("dplate", "plate", r=(0.086, 0.060, 0.048))
    # ---- coraza recta de láminas, faldar en placas, hombreras cuadradas
    br = P("coraza", "chest", 700, "plate", 0.0065, 0.010, sharp=38)
    br.box((0, -0.004, 1.37 * k), (0.185, 0.128, 0.150), round_=0.045, taper=0.22)
    br.box((0, -0.134, 1.37 * k), (0.012, 0.014, 0.135), round_=0.006)
    for dz in (-0.07, 0.04):
        br.box((0, -0.128, 1.37 * k + dz), (0.13, 0.010, 0.006), sub=True, k=0.002, mat="dplate")
    ab = P("launas", "spine", 320, "plate", 0.0058, 0.004, sharp=35)
    for i in range(3):
        ab.box((0, 0.0, (1.07 + 0.065 * i) * k), (0.150 - 0.004 * i, 0.118, 0.030), round_=0.022)
    for s, x in (("l", 1), ("r", -1)):
        sh = H[f"upperarm.{s}"]
        pa = P(f"hombrera_{s}", f"upperarm.{s}", 320, "plate", 0.0058, 0.006, sharp=35)
        pa.box(sh + (x * 0.035, 0, 0.030), (0.078, 0.095, 0.040), (0, x * 24, 0), round_=0.022)
        pa.box(sh + (x * 0.070, 0, -0.028), (0.045, 0.085, 0.030), (0, x * 48, 0), round_=0.012)
        pa.box(sh + (-x * 0.005, 0, -0.045), (0.070, 0.11, 0.055), (0, x * 24, 0), sub=True, k=0.004, mat="dplate")
        kn = H[f"lowerleg.{s}"]
        rk = P(f"rodillera_{s}", f"lowerleg.{s}", 150, "plate", 0.005, 0.006, sharp=35)
        rk.box(kn + (0, -0.055, 0.02), (0.046, 0.022, 0.085), round_=0.012, taper=0.45)
        hp = H[f"upperleg.{s}"]
        fd = P(f"escarcela_{s}", f"upperleg.{s}", 200, "plate", 0.0058, 0.006, sharp=35)
        fd.box(hp + (x * 0.05, -0.075, -0.17), (0.060, 0.016, 0.130), (6, 0, -x * 16), round_=0.010)
    # ---- yelmo en torre: cilindro facetado, visera en T y cresta de lámina
    hm = P("yelmo", "head", 800, "plate", 0.0048, 0.008, sharp=38)
    hm.box(o + (0, 0.0, 0.015), (0.098, 0.108, 0.135), round_=0.055)
    hm.box(o + (0, -0.115, 0.022), (0.060, 0.035, 0.010), sub=True, k=0.002, mat="dark")
    hm.box(o + (0, -0.115, -0.040), (0.011, 0.035, 0.065), sub=True, k=0.002, mat="dark")
    hm.box(o + (0, 0.0, 0.180), (0.013, 0.115, 0.070), round_=0.010, taper=-0.0, mat="dplate", k=0.004)
    hm.ell(o + (0, -0.135, 0.24), (0.04, 0.07, 0.06), sub=True, k=0.004, mat="dplate")
    for x in (-1, 1):
        hm.ell(o + (x * 0.104, 0, -0.02), (0.018, 0.028, 0.028), mat="dplate", k=0.003)
    gg = P("gorjal", "chest", 220, "dplate", 0.0055, 0.008)
    gg.torus((0, -0.004, 1.525 * k), 0.088, 0.030)
    g.belt("cinto", (0, 0, 1.04 * k), 0.168, 0.135, 0.022, "hips", "dleather")
    g.skirt("pano", [(1.04 * k, 0.155, 0.145, 0.0), (0.75 * k, 0.175, 0.170, 0.0), (0.38 * k, 0.185, 0.190, 0.01)], "sash", folds=0.004,
            nfold=6, arc=(-0.42, 0.42), nu=8, nv=14, ragged=0.10, seed=2, follow=0.55)
    # ---- vara de cobre con aisladores a la espalda (conduce la carga)
    ro = P("vara", "chest", 260, "copper", 0.005, 0.003)
    ro.cap((0.075, 0.185, 1.25 * k), (0.075, 0.20, 1.86 * k), 0.016, 0.013)
    ro.ell((0.075, 0.20, 1.885 * k), (0.030, 0.030, 0.038), mat="spark")
    for i in range(3):
        ro.ell((0.075, 0.195, (1.64 + 0.05 * i) * k), (0.040, 0.040, 0.014), mat="porc", k=0.002)
    fx = P("zocalo", "chest", 160, "dplate", 0.005, 0.006)
    fx.box((0.06, 0.155, 1.33 * k), (0.050, 0.035, 0.070), round_=0.012)
    g.tube("cable", [(0.075, 0.20, 1.45), (0.22, 0.12, 1.38), (0.30, 0.03, 1.20)], 0.009, "chest", "copper")

    # ---- pavés angosto en el antebrazo izquierdo
    h = H["handslot.l"]
    ctr = h + (0.085, -0.070, 0.09)
    sd = P("paves", "hand.l", 520, "plate", 0.0065, 0.004, sharp=35)
    sd.box(ctr, (0.115, 0.018, 0.300), round_=0.012)
    sd.box(ctr + (0, -0.024, 0), (0.022, 0.012, 0.270), round_=0.006, mat="dplate")
    for dz in (-0.19, 0.19):
        sd.box(ctr + (0, -0.022, dz), (0.095, 0.010, 0.014), round_=0.004, mat="copper")
    sd.ell(ctr + (0, -0.036, 0.0), (0.036, 0.022, 0.036), mat="spark", k=0.003)
    # ---- alabarda: asta vertical, hoja de hacha, pico y lanza
    hr = H["handslot.r"]

    def at(z, y=0.0, x=0.0):
        return hr + (x, y, z)
    sf = P("asta", "hand.r", 340, "wood", 0.0058, 0.004)
    sf.cap(at(-0.75), at(1.05), 0.020, 0.019)
    sf.ell(at(-0.77), (0.028, 0.028, 0.035), mat="plate")
    for z in (-0.10, 0.14, 0.92):
        sf.torus(tuple(at(z)), 0.022, 0.008, mat="copper", k=0.002)
    hd = P("moharra", "hand.r", 620, "steel", 0.0045, 0.003, ((0.001, 45, 3),), sharp=30)
    hd.box(at(1.17, -0.115), (0.009, 0.095, 0.150), round_=0.008)
    for z in (1.02, 1.32):
        hd.ell(at(z, -0.185), (0.04, 0.085, 0.075), sub=True, k=0.003)
    hd.cap(at(1.17, -0.01), at(1.21, 0.19), 0.028, 0.002, squash=(0.35, 1, 1))
    hd.cap(at(1.05), at(1.56), 0.030, 0.002, squash=(0.35, 1, 1))
    hd.ell(at(1.17), (0.024, 0.034, 0.075), mat="plate", k=0.004)
    g.tube("borlas", [at(1.0, 0.02), at(0.90, 0.09), at(0.76, 0.10)], [0.012, 0.022, 0.004], "hand.r", "sash", seg=5)

    # ---- élite: cresta doble, pararrayos en los hombros y chispas en la hoja
    el = []
    for x in (-1, 1):
        sh = H["upperarm.l" if x > 0 else "upperarm.r"]
        bone = "upperarm.l" if x > 0 else "upperarm.r"
        a = sh + (x * 0.06, 0.04, 0.05)
        el.append(sdf.tube(f"elite:varilla{x}", [a, a + (x * 0.08, 0.02, 0.34)], [0.011, 0.007], bone, "copper", seg=5))
        el.append(sdf.shard(f"elite:punta{x}", a + (x * 0.078, 0.019, 0.33), a + (x * 0.10, 0.025, 0.43), 0.024, bone, "spark", seg=5, seed=x + 2))
        el.append(sdf.shard(f"elite:ala{x}", o + (x * 0.08, 0.0, 0.08), o + (x * 0.27, 0.08, 0.30), 0.045, "head", "plate", seg=4, seed=x + 5))
    for i in range(6):
        a = at(1.04 + 0.09 * i, -0.19 if 0 < i < 5 else -0.05)
        el.append(sdf.shard(f"elite:chispa{i}", a, a + (0.03 * (-1) ** i, -0.11, 0.07), 0.016, "hand.r", "spark", seg=4, seed=i))
    c.sheet(el)
    hu.animar(c, STYLE, own)
    return c


STYLE = dict(
    hands=dict(l=(-0.01, -0.14, 0.20), r=(-0.12, -0.12, 0.26)), aim=dict(l=(0.0, -0.10, 0.0), r=(0.0, 0.0, -0.04)),
    crouch=0.012, lean=0.0, twist=0.0, head=0.02, lead=0.05, weight=0.006, fall="back",
    rise=dict(r=(0.2, 0, 0)), drop=dict(l=(0.6, 0, 0), r=(-0.3, 0, -0.8)),
    walk=dict(amp=0.26, duty=0.62, lift=0.17, sink=0.015, bob=0.012, sway=0.004, hip=0.02, lean=0.0, shoulder=0.015,
              swing=0.03, arm=dict(l=0.3, r=0.0)),
    run=dict(amp=0.34, duty=0.50, lift=0.20, sink=0.05, bob=0.03, sway=0.006, hip=0.04, lean=0.10, shoulder=0.04,
             swing=0.06, arm=dict(l=0.4, r=0.0)),
    block=dict(l=(-0.14, -0.20, 0.28), al=(0.0, 0.0, 0.0), r=(0.02, -0.06, 0.04), lean=0.10, z=-0.10),
    atk=dict(
        attack_a=dict(w=dict(l=(0.02, 0.08, 0.04), r=(-0.06, 0.12, 0.08), turn=-0.25, y=0.08, z=-0.06),
                      h=dict(l=(-0.08, -0.30, 0.20), al=(0.0, 0.1, 0), r=(-0.08, 0.10, 0.06), turn=0.30, lean=0.24, y=-0.24, z=-0.06), step=0.30),
        attack_b=dict(w=dict(r=(-0.46, -0.16, 0.50), ar=(1.40, -1.65, 0), l=(0.10, -0.16, 0.14), turn=-0.95, lean=0.02, z=-0.10),
                      h=dict(r=(0.18, -0.40, 0.44), ar=(1.45, 0.95, 0), l=(0.14, 0.08, 0.02), turn=0.95, lean=0.14, z=-0.14, y=-0.08), step=0.24, foot="r"),
        attack_c=dict(w=dict(r=(-0.06, 0.20, 0.06), ar=(1.35, -0.10, 0), l=(0.0, -0.06, 0.06), lean=0.06, y=0.14, z=-0.12),
                      h=dict(r=(0.04, -0.34, 0.20), ar=(1.50, 0.05, 0), l=(-0.06, -0.20, 0.16), lean=0.34, y=-0.34, z=-0.10), step=0.42),
        cast=dict(w=dict(r=(0.06, -0.14, 0.34), ar=(-0.45, 0, 0), head=-0.1),
                  h=dict(r=(0.10, -0.36, 0.34), ar=(1.45, 0.1, 0), lean=0.16, y=-0.10), step=0.18),
        cast_big=dict(w=dict(r=(0.06, -0.14, 0.62), ar=(0.0, 0, 0), l=(0.08, -0.08, 0.50), lean=-0.14, head=-0.25),
                      h=dict(r=(0.06, -0.18, 0.18), ar=(0.05, 0, 0), l=(0.0, -0.16, 0.10), lean=0.22, z=-0.22)),
        summon=dict(w=dict(r=(0.02, -0.16, 0.58), head=-0.2), h=dict(r=(0.02, -0.18, 0.54), head=-0.15))))


def own(name, t, x, P):
    s, TAU = np.sin, bp.TAU
    if name == "idle":  # golpea el piso con la contera, una vez por vuelta
        k = arc(t, (0, 0), (0.55, 0), (0.68, 1), (0.74, 0), (1, 0))
        P.hand["r"] = P.hand["r"] + v(0, 0, 0.14) * k
    elif name == "taunt":  # presenta armas: alza la alabarda recta y la planta
        k = arc(t, (0, 0), (0.2, 1), (0.65, 1), (0.74, -0.15), (0.85, 0), (1, 0))
        P.hand["r"] = P.hand["r"] + v(0.14, -0.14, 0.34) * k
        P.hand["l"] = P.hand["l"] + v(-0.12, -0.08, 0.12) * max(0.0, k)
        P.head = E(-0.16 * max(0.0, k)) @ P.head
        P.chest = E(-0.08 * k) @ P.chest
