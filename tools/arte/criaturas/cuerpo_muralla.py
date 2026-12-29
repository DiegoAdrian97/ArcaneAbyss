"""Guardia de la Orden: una muralla que marcha. Yelmo cerrado con cresta, gorguera, peto, tabardo azul, escudo de cometa
del mentón a la rodilla y espada larga. Anda corto, con el escudo adelante. Élite: penacho, púas en el escudo y capa."""
import numpy as np

import bipedo as bp
import core
import humano as hu
import sdf
from bipedo import E, arc, v

J = hu.joints(1.03, shoulder=0.215, hip=0.11, stance=0.17)


def build(cid="guardia_muralla"):
    c = core.Creature(cid, tex=1024, emis=3.0)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J)
    c.mouth, c.centre = (0, -0.42, 1.45), (0, 0, 1.08)
    c.mats = hu.base_mats(
        plate=dict(c="8e929c", c2="565a66", kind="metal", rough=0.36, metal=0.95, hi=1.0, rust="4a3a30", rusty=0.35),
        tabard=dict(c="243c6e", c2="152446", kind="cloth", rough=0.9, trim="c8a050", burn_hem=0.012),
        cape=dict(c="1c2c52", c2="101a32", kind="cloth", rough=0.92, trim="c8a050", burn_hem=0.015),
        paint=dict(c="2a467e", c2="1a2c54", kind="hide", rough=0.55, hi=0.7),
        gold=dict(c="c09a48", kind="metal", rough=0.34, metal=0.93, rust="3c3420", hi=0.95))
    c.apagados = ["elite"]
    g = hu.Gente(c, J)
    H, P = g.H, g.part
    k = 1.03
    g.torso("dleather", w=1.05)
    o = g.o()
    g.caras((1.05, 0.95, 1.2))
    g.barbas()
    g.arms("iron", r=(0.066, 0.054, 0.040), bracer="plate", glove="dleather", size=1.12)
    g.legs("iron", "plate", r=(0.090, 0.062, 0.048))
    # ---- peto, gorguera, hombreras, rodilleras
    br = P("peto", "chest", 700, "plate", 0.0065, 0.015)
    br.ell((0, -0.005, 1.385 * k), (0.188, 0.142, 0.150))
    br.cap((0, 0.0, 1.22 * k), (0, 0.0, 1.34 * k), 0.130, 0.158, squash=(1.12, 0.84, 1.0))
    br.box((0, -0.145, 1.34 * k), (0.008, 0.02, 0.13), round_=0.006)
    gg = P("gorguera", "chest", 260, "plate", 0.0055, 0.008)
    gg.torus((0, -0.005, 1.525 * k), 0.085, 0.028)
    for s, x in (("l", 1), ("r", -1)):
        sh = H[f"upperarm.{s}"]
        pa = P(f"hombrera_{s}", f"upperarm.{s}", 340, "plate", 0.0058, 0.008)
        pa.ell(sh + (x * 0.022, 0, 0.015), (0.092, 0.100, 0.070), (0, x * 26, 0))
        pa.ell(sh + (x * 0.055, 0, -0.040), (0.066, 0.092, 0.040), (0, x * 40, 0))
        pa.ell(sh + (-x * 0.01, 0, -0.050), (0.078, 0.11, 0.085), sub=True, k=0.006)
        kn = H[f"lowerleg.{s}"]
        rk = P(f"rodillera_{s}", f"lowerleg.{s}", 130, "plate", 0.005, 0.008)
        rk.ell(kn + (0, -0.055, 0.005), (0.052, 0.035, 0.064))
        g.tube(f"aro_rod_{s}", hu.ring(kn + (0, -0.006, 0), 0.064, 0.064, 18), 0.008, f"lowerleg.{s}", "gold", closed=True)
    # ---- yelmo cerrado: cúpula, visera con ranura, cresta de oro y cota al cuello
    def cerrado():
        hm = P("yelmo", "head", 900, "plate", 0.0048, 0.010)
        hm.ell(o + (0, 0.0, 0.020), (0.106, 0.118, 0.122))
        hm.cap(o + (0, -0.03, 0.0), o + (0, -0.02, -0.095), 0.095, 0.088)
        hm.box(o + (0, -0.122, 0.010), (0.066, 0.04, 0.009), sub=True, k=0.002, mat="dark")
        hm.box(o + (0, -0.125, -0.050), (0.005, 0.04, 0.040), sub=True, k=0.002, mat="dark")
        for x in (-1, 1):
            for i in range(3):
                hm.ell(o + (x * (0.028 + 0.016 * i), -0.108 + 0.008 * i, -0.055), (0.005, 0.014, 0.005), sub=True, k=0.001, mat="dark")
        hm.cap(o + (0, -0.11, 0.09), o + (0, 0.0, 0.158), 0.010, 0.014, mat="gold", k=0.004)
        hm.cap(o + (0, 0.0, 0.158), o + (0, 0.11, 0.08), 0.014, 0.010, mat="gold", k=0.004)
    g.opcion("toca_a", cerrado)

    def capellina():
        g.cofia("iron", nudo=False)
        cp = P("capellina", "head", 520, "plate", 0.0052, 0.008, sharp=38)
        cp.ell(o + (0, 0.004, 0.095), (0.112, 0.122, 0.082))
        cp.ell(o + (0, 0.004, 0.062), (0.175, 0.182, 0.016))
        cp.ell(o + (0, 0.004, 0.030), (0.100, 0.112, 0.055), sub=True, k=0.004, mat="dark")
        cp.cap(o + (0, -0.07, 0.165), o + (0, 0.08, 0.160), 0.010, 0.010, mat="gold", k=0.004)
    g.opcion("toca_b", capellina)

    def bacinete():
        bc = P("bacinete", "head", 560, "plate", 0.0052, 0.008)
        bc.ell(o + (0, 0.012, 0.040), (0.108, 0.120, 0.118))
        bc.cap(o + (0, 0.01, 0.12), o + (0, 0.035, 0.215), 0.052, 0.004)
        for x in (-1, 1):
            bc.cap(o + (x * 0.088, -0.02, 0.0), o + (x * 0.066, -0.05, -0.095), 0.030, 0.018)
        bc.ell(o + (0, -0.115, -0.005), (0.078, 0.085, 0.082), sub=True, k=0.006, mat="dark")
        bc.cap(o + (0, -0.11, 0.075), o + (0, -0.128, -0.02), 0.009, 0.007, k=0.003, mat="gold")
    g.opcion("toca_c", bacinete)
    g.skirt("cota_cuello", [(1.60 * k, 0.078, 0.084, 0.0), (1.52 * k, 0.130, 0.118, 0.0), (1.45 * k, 0.175, 0.150, 0.0)], "iron",
            folds=0.006, nfold=14, nu=40, nv=6, ragged=0.10, seed=1)
    # ---- tabardo delantero y trasero, cinturón
    for name, arcs, seed in (("tabardo_f", (-0.62, 0.62), 2), ("tabardo_b", (2.52, 3.76), 5)):
        g.skirt("quita_ropa:" + name, [(1.40 * k, 0.175, 0.166, 0.0), (1.20 * k, 0.165, 0.152, 0.0), (1.02 * k, 0.185, 0.160, 0.0), (0.80 * k, 0.205, 0.185, 0.0),
                       (0.48 * k, 0.215, 0.200, 0.01)], "tabard", folds=0.006, nfold=7, arc=arcs, nu=14, nv=18, ragged=0.08,
                seed=seed, follow=0.55)
    g.skirt("cota", [(1.06 * k, 0.165, 0.138, 0.0), (0.92 * k, 0.190, 0.158, 0.0), (0.70 * k, 0.195, 0.170, 0.01)], "iron", folds=0.008,
            nfold=12, nu=40, nv=8, ragged=0.12, seed=7, follow=0.7)
    g.belt("cinto", (0, 0, 1.055 * k), 0.170, 0.160, 0.019, "hips", "dleather")
    sg = P("sello", "chest", 140, "gold", 0.0038, 0.003)
    sg.torus((0, -0.178, 1.34 * k), 0.040, 0.008, (90, 0, 0))
    sg.box((0, -0.180, 1.34 * k), (0.006, 0.006, 0.055), round_=0.002)
    sg.box((0, -0.180, 1.355 * k), (0.030, 0.006, 0.006), round_=0.002)
    g.tube("vaina", [(0.19, 0.0, 1.05), (0.23, 0.12, 0.62)], [0.028, 0.018], "hips", "dleather")

    # ---- escudo de cometa en el antebrazo izquierdo: alto, curvo, con borde y sol de la Orden
    h = H["handslot.l"]
    ctr = h + (0.065, -0.120, 0.17)
    sd = P("escudo", "hand.l", 900, "paint", 0.0065, 0.004, sharp=35)

    def outline(z):  # medio ancho según la altura
        return float(np.interp(z, (-0.55, -0.36, -0.08, 0.20, 0.38), (0.010, 0.085, 0.185, 0.215, 0.180)))
    zs = np.linspace(-0.53, 0.36, 13)
    for i in range(len(zs) - 1):
        zm = (zs[i] + zs[i + 1]) / 2
        w = outline(zm)
        for x in (-1, 0, 1):
            sd.box(ctr + (x * w * 0.62, abs(x) * 0.030, zm), (w * 0.40, 0.014, 0.040), (0, 0, x * 18), round_=0.010, k=0.012)
    rim = [ctr + (s_ * outline(z), 0.030, z) for s_, zz in ((1, zs), (-1, zs[::-1])) for z in zz]
    g.tube("borde", rim, 0.013, "hand.l", "plate", seg=6, closed=True)
    g.tube("nervio", [ctr + (0, -0.020, 0.34), ctr + (0, -0.026, 0.0), ctr + (0, -0.018, -0.50)], [0.010, 0.012, 0.005], "hand.l", "gold")
    bs = P("umbo", "hand.l", 200, "gold", 0.0042, 0.006)
    bs.ell(ctr + (0, -0.022, 0.10), (0.050, 0.030, 0.050))
    for i in range(8):
        a = i * 0.785
        c.sheet(sdf.shard(f"rayo{i}", ctr + (0.055 * np.sin(a), -0.020, 0.10 + 0.055 * np.cos(a)),
                          ctr + (0.135 * np.sin(a), -0.014, 0.10 + 0.135 * np.cos(a)), 0.016, "hand.l", "gold", seed=i))
    # ---- espada larga
    hr = H["handslot.r"]
    gr = P("puno", "hand.r", 130, "dleather", 0.0042, 0.003)
    gr.cap(hr + (0, 0.075, 0), hr + (0, -0.065, 0), 0.017)
    gr.ell(hr + (0, 0.095, 0), (0.027, 0.027, 0.027), mat="gold")
    gr.box(hr + (0, -0.082, 0), (0.018, 0.015, 0.100), round_=0.008, mat="gold")
    bl = P("hoja", "hand.r", 420, "steel", 0.0042, 0.002, sharp=30)
    bl.box(hr + (0, -0.45, 0), (0.009, 0.36, 0.033), round_=0.006)
    bl.cap(hr + (0, -0.80, 0), hr + (0, -0.90, 0), 0.030, 0.002, squash=(0.3, 1, 1))
    bl.box(hr + (0, -0.40, 0), (0.014, 0.28, 0.006), sub=True, k=0.002, mat="iron")

    # ---- élite: penacho rojo, púas en el escudo y capa larga
    el = [sdf.tube("elite:penacho", [o + (0, -0.02, 0.16), o + (0, 0.07, 0.27), o + (0, 0.19, 0.24), o + (0, 0.27, 0.10)],
                   [0.014, 0.050, 0.040, 0.004], "head", "tabard", seg=8)]
    for i, (x, z) in enumerate(((0.18, 0.28), (-0.18, 0.28), (0.20, 0.05), (-0.20, 0.05), (0.0, -0.20))):
        a = ctr + (x, 0.0, z)
        el.append(sdf.shard(f"elite:pua{i}", a, a + (x * 0.3, -0.13, 0.03), 0.028, "hand.l", "plate", seed=i))
    c.sheet(el)
    c.sheet(__import__("garb").robe("elite:capa", J, [(1.50 * k, 0.24, 0.165, 0.02), (1.20 * k, 0.26, 0.21, 0.07),
                                                     (0.75 * k, 0.30, 0.25, 0.10), (0.25 * k, 0.34, 0.29, 0.13)], "cape",
                                    folds=0.028, nfold=8, arc=(2.0, 4.3), nu=30, nv=18, ragged=0.25, seed=3, follow=0.4))
    hu.animar(c, STYLE, own)
    return c


STYLE = dict(
    hands=dict(l=(-0.02, -0.20, 0.24), r=(-0.10, -0.06, 0.12)), aim=dict(l=(0.0, -0.10, 0.0), r=(-0.45, -0.25, 0.0)),
    crouch=0.035, lean=0.04, twist=-0.14, head=0.03, lead=0.11, weight=0.008, fall="knees",
    rise=dict(r=(-0.4, 0, 0)), drop=dict(l=(1.3, 0, 0), r=(1.2, 0, 0)),
    walk=dict(amp=0.20, duty=0.66, lift=0.10, sink=0.035, bob=0.016, sway=0.012, hip=0.03, lean=0.02, shoulder=0.035,
              swing=0.05, arm=dict(l=0.0, r=1.0)),
    run=dict(amp=0.38, duty=0.44, lift=0.20, sink=0.07, bob=0.04, sway=0.01, hip=0.06, lean=0.19, shoulder=0.08,
             swing=0.14, arm=dict(l=0.1, r=1.1)),
    block=dict(l=(-0.08, -0.12, 0.22), al=(0.05, 0.05, 0.0), r=(-0.06, 0.05, 0.10), lean=0.12, z=-0.10, head=0.12),
    atk=dict(
        attack_a=dict(w=dict(r=(-0.06, 0.20, 0.34), ar=(-0.1, 0.0, 0), l=(0.04, -0.04, 0.02), turn=-0.5, y=0.07),
                      h=dict(r=(0.12, -0.44, 0.42), ar=(0.02, 0.05, 0), l=(0.14, 0.10, -0.02), turn=0.42, lean=0.20, y=-0.18, z=-0.06), step=0.26, foot="l"),
        attack_b=dict(w=dict(r=(0.0, 0.12, 0.74), ar=(-2.1, 0.0, 0), l=(0.02, -0.04, 0.10), turn=-0.35, lean=-0.20, y=0.05),
                      h=dict(r=(0.18, -0.36, 0.20), ar=(0.55, 0.30, 0), l=(0.18, 0.12, -0.04), turn=0.45, lean=0.30, y=-0.14, z=-0.10), step=0.24),
        attack_c=dict(w=dict(l=(0.0, 0.06, 0.04), r=(-0.08, 0.14, 0.14), turn=-0.35, lean=0.10, y=0.14, z=-0.12),
                      h=dict(l=(-0.02, -0.24, 0.20), al=(-0.05, 0.12, 0), r=(-0.10, 0.20, 0.20), turn=0.28, lean=0.34, y=-0.36, z=-0.07, head=-0.1), step=0.40, foot="r"),
        cast=dict(w=dict(r=(0.06, -0.14, 0.62), ar=(-1.55, 0.3, 0), head=-0.1),
                  h=dict(r=(0.10, -0.36, 0.48), ar=(0.0, 0.1, 0), turn=0.25, lean=0.12, y=-0.10), step=0.16),
        cast_big=dict(w=dict(r=(0.02, 0.02, 0.76), ar=(-1.6, 0, 0), l=(0.06, -0.02, 0.20), lean=-0.16, head=-0.2),
                      h=dict(r=(0.14, -0.26, 0.18), ar=(1.3, 0.15, 0), l=(0.0, -0.10, 0.02), lean=0.34, z=-0.20)),
        summon=dict(w=dict(r=(0.04, -0.08, 0.76), ar=(-1.55, 0, 0), head=-0.25), h=dict(r=(0.04, -0.14, 0.72), ar=(-1.45, 0, 0), head=-0.2))))


def own(name, t, x, P):
    s, TAU = np.sin, bp.TAU
    if name == "idle":  # firme; cada tanto gira la cabeza en seco, como en una ronda
        k = arc(t, (0, 0), (0.30, 0), (0.36, 1), (0.60, 1), (0.66, 0), (1, 0))
        P.head = E(0, 0.55 * k, 0) @ P.head
    elif name == "taunt":  # dos golpes de pomo contra el escudo
        k = arc(t, (0, 0), (0.15, 1), (0.85, 1), (1, 0))
        beat = max(0.0, s(TAU * 2 * (t - 0.25))) ** 3 if 0.25 < t < 0.75 else 0.0
        P.hand["l"] = P.hand["l"] + v(-0.08, -0.08, 0.10) * k
        P.hand["r"] = P.hand["r"] + v(0.12, -0.28, 0.36) * k + v(0.14, 0, 0) * beat
        P.aim["r"] = E(-0.45 - 1.0 * k, -0.25 - 0.3 * beat, 0)
        P.head = E(0.10 * beat) @ P.head
        P.foot["l"] = P.foot["l"] + v(0.04 * k, -0.04 * k, 0.07 * s(np.pi * min(1, t / 0.2)) if t < 0.2 else 0)
