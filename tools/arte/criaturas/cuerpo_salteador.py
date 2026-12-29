"""Salteador del camino: flaco, agazapado, cara tapada, capa corta deshilachada de un solo lado, una sola hombrera y un
machete ancho de punta pesada que lleva abierto, lejos del cuerpo. Élite: cresta de clavos y un segundo filo al hombro."""
import numpy as np

import bipedo as bp
import core
import humano as hu
import sdf
from bipedo import arc, v

J = hu.joints(0.99, shoulder=0.19, stance=0.15, stoop=0.07)


def build(cid="salteador_camino"):
    c = core.Creature(cid, tex=1024, emis=2.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J)
    c.mouth, c.centre = (0, -0.35, 1.40), (0, 0, 1.02)
    c.mats = hu.base_mats(
        jerkin=dict(c="6a4426", c2="40280f", kind="hide", rough=0.65, hi=0.7),
        cape=dict(c="4c5238", c2="2c301f", kind="cloth", rough=0.95, burn_hem=0.02),
        scarf=dict(c="8e2a20", c2="561610", kind="cloth", rough=0.9),
        stud=dict(c="8c8478", kind="metal", rough=0.4, metal=0.9, rust="5a3a22", rusty=0.6))
    c.apagados = ["elite"]
    g = hu.Gente(c, J)
    H, P = g.H, g.part
    g.torso("linen", w=0.96)
    o = g.o()
    g.caras((1.0, 0.92, 1.18))
    g.barbas()
    g.opcion("toca_a", lambda: g.pelo("corto"))
    g.opcion("toca_b", lambda: g.cofia("scarf"))

    def embozado():
        mz = P("embozo", "head", 240, "scarf", 0.0058, 0.012, ((0.003, 40, 4),))
        mz.ell(o + (0, -0.038, -0.052), (0.090, 0.090, 0.056))
        mz.ell(o + (0, -0.02, -0.110), (0.080, 0.080, 0.045))
        mz.ell(o + (0, -0.075, 0.022), (0.12, 0.07, 0.038), sub=True, k=0.006, mat="scarf")
        cp = P("capuchon", "head", 420, "cape", 0.0062, 0.016, ((0.003, 18, 3),))
        cp.ell(o + (0, 0.018, 0.028), (0.115, 0.125, 0.122))
        cp.ell(o + (0, -0.095, -0.010), (0.092, 0.135, 0.112), sub=True, k=0.008, mat="dark")
        cp.limb([o + (0, 0.08, 0.10), o + (0, 0.16, 0.06), o + (0, 0.17, -0.04)], [0.055, 0.030, 0.006])
    g.opcion("toca_c", embozado)
    pan = P("panuelo", "chest", 220, "scarf", 0.006, 0.012, ((0.003, 36, 4),))
    pan.torus((0, -0.015, H["chest"][2] + 0.165), 0.072, 0.028)
    pan.cap((0, -0.085, H["chest"][2] + 0.165), (0.01, -0.12, H["chest"][2] + 0.06), 0.035, 0.004)
    g.arms("linen", bracer="dleather", glove="skin")
    g.legs("pants", "leather")
    # ---- coleto de cuero abierto, faldón corto, cinturón con bolsas y cuchillo
    je = P("quita_ropa:coleto", "chest", 620, "jerkin", 0.0075, 0.02, ((0.003, 24, 9),))
    je.cap(H["spine"] + (0, 0, 0.03), H["chest"] + (0, 0, 0.06), 0.118, 0.148, squash=(1.1, 0.82, 1.0))
    je.box((0, -0.14, 1.27), (0.025, 0.07, 0.19), round_=0.01, sub=True, k=0.006, mat="linen")
    g.skirt("quita_ropa:faldon", [(1.08, 0.135, 0.112, 0.01), (0.90, 0.175, 0.145, 0.01), (0.74, 0.185, 0.16, 0.02)], "jerkin", folds=0.006,
            nu=36, nv=8, open_front=0.45, ragged=0.30, seed=3)
    g.belt("cinto", (0, 0.01, 1.035), 0.145, 0.122, 0.017, "hips", "dleather")
    hb = P("hebilla", "hips", 100, "brass", 0.0038, 0.003)
    hb.torus((0.02, -0.125, 1.035), 0.028, 0.008, (90, 0, 0))
    for i, (x, y) in enumerate(((0.16, -0.05), (0.14, 0.09))):
        pc = P(f"bolsa{i}", "hips", 140, "leather", 0.005, 0.01)
        pc.box((x, y, 0.965), (0.030, 0.042, 0.048), (0, 8, 0), round_=0.016)
    g.tube("banda", [(0.17, -0.09, 1.45), (0.03, -0.17, 1.28), (-0.13, -0.12, 1.08), (-0.16, 0.03, 1.02)], [0.017] * 4, "chest", "dleather")
    g.tube("vaina", [(0.17, 0.02, 1.02), (0.21, 0.07, 0.82)], [0.020, 0.012], "hips", "dleather")
    ca = P("quita_ropa:caperuza", "chest", 420, "cape", 0.0075, 0.03, ((0.004, 18, 2),))
    ca.ell((0, 0.12, 1.47), (0.15, 0.075, 0.075))
    ca.limb([(0, 0.13, 1.45), (0, 0.19, 1.38), (0, 0.19, 1.28)], [0.065, 0.04, 0.008])
    g.skirt("quita_ropa:capa", [(1.49, 0.215, 0.155, 0.01), (1.28, 0.27, 0.19, 0.03), (0.98, 0.29, 0.22, 0.06), (0.72, 0.31, 0.24, 0.09)], "cape",
            folds=0.020, nfold=9, arc=(1.25, 3.9), nu=30, nv=16, ragged=0.42, seed=5, holes=0.08, follow=0.45)
    # ---- una sola hombrera, a la izquierda, con clavos
    pa = P("hombrera", "upperarm.l", 420, "jerkin", 0.0055, 0.008)
    sh = H["upperarm.l"]
    pa.ell(sh + (0.025, 0, 0.012), (0.082, 0.092, 0.062), (0, 24, 0))
    pa.ell(sh + (0.000, 0, -0.050), (0.075, 0.095, 0.08), sub=True, k=0.006)
    for i, dy in enumerate((-0.05, 0.0, 0.05)):
        a = sh + (0.06, dy, 0.055)
        c.sheet(sdf.shard(f"clavo{i}", a, a + (0.035, dy * 0.3, 0.035), 0.012, "upperarm.l", "stud", seed=i))
    # ---- machete: mango, guarda y hoja ancha que engorda hacia la punta, mellada
    h = H["handslot.r"]
    gr = P("mango", "hand.r", 120, "dleather", 0.0045, 0.004)
    gr.cap(h + (0, 0.075, 0.0), h + (0, -0.075, 0.0), 0.017, 0.019)
    gr.ell(h + (0, 0.085, 0), (0.024, 0.022, 0.024), mat="iron")
    gr.box(h + (0, -0.085, 0), (0.016, 0.012, 0.050), round_=0.006, mat="iron")
    bl = P("hoja", "hand.r", 620, "steel", 0.0045, 0.003, ((0.0015, 45, 6),), sharp=35)
    bl.box(h + (0, -0.25, 0.005), (0.009, 0.165, 0.040), round_=0.006)
    bl.box(h + (0, -0.47, -0.012), (0.009, 0.105, 0.072), (-6, 0, 0), round_=0.006, chisel=4)
    bl.cap(h + (0, -0.52, 0.035), h + (0, -0.63, 0.082), 0.012, 0.002, squash=(0.6, 1, 1))
    for y, z, r in ((-0.33, -0.050, 0.022), (-0.46, -0.095, 0.018), (-0.20, 0.056, 0.015)):
        bl.ell(h + (0, y, z), (0.03, r, r), sub=True, k=0.002, mat="iron")

    # ---- élite: cresta de clavos en la hombrera, collar de hierro y segundo filo a la espalda
    el = []
    for i in range(5):
        a = sh + (0.035 + 0.012 * (i % 2), -0.07 + 0.035 * i, 0.06)
        el.append(sdf.shard(f"elite:cresta{i}", a, a + (0.11, 0, 0.11 - 0.012 * i), 0.022, "upperarm.l", "iron", seed=i))
    el.append(sdf.tube("elite:asta", [(-0.16, 0.20, 1.05), (0.12, 0.21, 1.62)], 0.017, "chest", "wood", seg=5))
    el.append(sdf.shard("elite:filo", (0.11, 0.21, 1.60), (0.27, 0.22, 1.93), 0.065, "chest", "steel", seg=4, seed=2))
    el.append(sdf.tube("elite:collar", hu.ring((0, 0.03, 1.47), 0.11, 0.10, 20), 0.016, "chest", "iron", seg=5, closed=True))
    c.sheet(el)
    hu.animar(c, STYLE, own)
    return c


STYLE = dict(
    hands=dict(l=(0.04, -0.14, 0.14), r=(-0.20, -0.02, 0.10)), aim=dict(r=(0.20, -1.10, 0.0)),
    crouch=0.10, lean=0.16, twist=-0.22, head=-0.12, lead=0.13, spread=0.02, weight=0.035, fall="knees",
    walk=dict(amp=0.27, duty=0.58, lift=0.11, sink=0.13, bob=0.045, sway=0.035, hip=0.10, lean=0.06, shoulder=0.16,
              swing=0.11, arm=dict(l=1.3, r=0.35), limp=0.0),
    run=dict(amp=0.46, duty=0.38, lift=0.23, sink=0.13, bob=0.05, sway=0.02, hip=0.14, lean=0.34, shoulder=0.24,
             swing=0.22, up=0.08, arm=dict(l=1.2, r=0.45)),
    block=dict(r=(0.18, -0.20, 0.38), ar=(-1.2, 0.9, 0.0), l=(-0.10, -0.20, 0.30), lean=0.10, z=-0.06),
    atk=dict(
        attack_a=dict(w=dict(r=(-0.04, 0.14, 0.68), ar=(-2.0, -0.2, 0), l=(-0.04, -0.20, 0.25), turn=-0.55, lean=-0.18, y=0.06),
                      h=dict(r=(0.30, -0.34, 0.14), ar=(0.55, 0.45, 0), l=(0.10, 0.16, 0.05), turn=0.55, lean=0.30, y=-0.14, z=-0.08), step=0.22),
        attack_b=dict(w=dict(r=(0.42, -0.14, 0.40), ar=(-0.2, 1.5, 0), l=(0.12, -0.02, 0.22), turn=0.75, lean=0.02, z=-0.05),
                      h=dict(r=(-0.26, -0.26, 0.45), ar=(-0.1, -1.2, 0), l=(0.08, 0.12, 0.08), turn=-0.70, lean=0.12, y=-0.12, z=-0.08), step=0.25, foot="r"),
        attack_c=dict(w=dict(r=(-0.08, 0.20, 0.18), ar=(0.0, -0.3, 0), l=(-0.12, -0.14, 0.28), turn=0.45, lean=0.20, y=0.10, z=-0.14),
                      h=dict(r=(0.06, -0.40, 0.42), ar=(0.1, 0.0, 0), l=(0.14, 0.18, 0.15), turn=-0.20, lean=0.38, y=-0.30, z=-0.10), step=0.42),
        cast=dict(w=dict(l=(-0.04, 0.10, 0.55), turn=0.35, lean=-0.10), h=dict(l=(-0.06, -0.38, 0.40), turn=-0.30, lean=0.18, y=-0.08), step=0.15),
        cast_big=dict(w=dict(r=(-0.05, 0.05, 0.75), ar=(-1.7, 0, 0), l=(0.05, 0.05, 0.75), lean=-0.22, head=-0.25),
                      h=dict(r=(0.05, -0.28, 0.20), ar=(0.7, 0.2, 0), l=(0.08, -0.20, 0.10), lean=0.30, z=-0.14)),
        summon=dict(w=dict(l=(0.02, -0.14, 0.72), head=-0.3, lean=-0.14), h=dict(l=(0.18, -0.10, 0.66), head=-0.2, turn=0.3))))


def own(name, t, x, P):
    s, TAU = np.sin, bp.TAU
    if name == "idle":  # mira a los costados y se golpea el muslo con el plano
        k = arc(t, (0, 0), (0.55, 0), (0.68, 1), (0.80, 0), (1, 0))
        P.head = bp.E(0, 0.45 * s(TAU * t), 0) @ P.head
        P.hand["r"] = P.hand["r"] + v(0, -0.02, 0.10) * k
    elif name == "taunt":  # se pasa el filo por el antebrazo y llama con la otra mano
        k = arc(t, (0, 0), (0.18, 1), (0.82, 1), (1, 0))
        P.hand["r"] = P.hand["r"] + v(-0.04, -0.22, 0.48) * k
        P.aim["r"] = bp.E(0.2 - 0.9 * k + 0.25 * k * s(TAU * 3 * t), -1.10 + 2.05 * k, 0)
        P.hand["l"] = P.hand["l"] + v(0.14, -0.26, 0.36 + 0.07 * s(TAU * 5 * t)) * k
        P.head = bp.E(-0.18 * k, 0, 0.16 * k * s(TAU * 2 * t)) @ P.head
        P.chest = bp.E(-0.12 * k) @ P.chest
