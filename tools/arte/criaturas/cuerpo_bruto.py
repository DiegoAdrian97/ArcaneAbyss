"""Bruto del camino: un armario. Hombros y panza enormes, cabeza rapada hundida, manto de piel sobre un solo hombro,
cadena cruzada, la caja del peaje al cinto y un garrote claveteado al hombro. Anda balanceándose. Élite: olla de hierro
en la cabeza, hombrera de púas y clavos largos en el garrote."""
import numpy as np

import bipedo as bp
import core
import humano as hu
import sdf
from bipedo import E, arc, v

J = hu.joints(1.02, shoulder=0.30, hip=0.155, stance=0.23, stoop=0.09, arm=1.03)


def build(cid="bruto_peaje"):
    c = core.Creature(cid, tex=1024, emis=2.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J)
    c.mouth, c.centre = (0, -0.45, 1.45), (0, 0, 1.05)
    c.mats = hu.base_mats(
        skin=dict(c="a8745a", c2="764a3a", kind="hide", rough=0.55, hi=0.5, bump=0.6, cav=0.8),
        apron=dict(c="4e2e1a", c2="2c180c", kind="hide", rough=0.55, bump=1.6, hi=0.7),
        fur=dict(c="7a624a", c2="3e3024", kind="fur", rough=0.92),
        shirt=dict(c="6a5a48", c2="443828", kind="cloth", rough=0.94, burn_hem=0.015),
        hair=dict(c="2a1a10", c2="4a2e1a", kind="fur", rough=0.75),
        scar=dict(c="8c5048", kind="hide", rough=0.5))
    c.apagados = ["elite"]
    g = hu.Gente(c, J)
    H, P = g.H, g.part
    g.torso("shirt", w=1.42, d=1.30, belly=1.25)
    o = g.o()
    g.caras((1.45, 1.25, 1.6))
    g.barbas()
    g.opcion("toca_a", lambda: g.pelo("rapado"))
    g.opcion("toca_b", lambda: g.pelo("cresta"))
    g.opcion("toca_c", lambda: g.cofia("apron"))
    g.arms("skin", r=(0.098, 0.080, 0.055), bracer="dleather", size=1.38, tris=260)
    g.legs("pants", "leather", r=(0.128, 0.084, 0.064), toe=1.15)
    # ---- trapecios, mandil de cuero, cinturón ancho con hebilla y caja del peaje
    tr = P("trapecios", "chest", 420, "skin", 0.008, 0.04, ((0.003, 22, 4),))
    for x in (-1, 1):
        tr.cap((x * 0.05, 0.06, 1.55), (x * 0.27, 0.04, 1.47), 0.085, 0.072)
    g.skirt("quita_ropa:mandil", [(1.10, 0.215, 0.20, 0.03), (0.86, 0.245, 0.215, 0.02), (0.55, 0.27, 0.235, 0.02)], "apron", folds=0.010,
            nfold=5, arc=(-1.05, 1.05), nu=18, nv=12, ragged=0.22, seed=4, follow=0.55)
    g.skirt("quita_ropa:faldon", [(1.08, 0.20, 0.18, 0.02), (0.84, 0.235, 0.205, 0.02), (0.68, 0.245, 0.215, 0.03)], "shirt", folds=0.010,
            arc=(1.0, 5.28), nu=34, nv=8, ragged=0.40, seed=9)
    g.belt("cinto", (0, 0.015, 1.06), 0.225, 0.20, 0.032, "hips", "dleather")
    hb = P("hebilla", "hips", 160, "iron", 0.0045, 0.003)
    hb.box((0, -0.205, 1.06), (0.065, 0.020, 0.055), round_=0.014)
    hb.box((0, -0.225, 1.06), (0.032, 0.020, 0.025), round_=0.006, sub=True, k=0.003, mat="dark")
    bx = P("caja_peaje", "hips", 320, "wood", 0.0055, 0.004, sharp=30)
    bx.box((0.265, -0.04, 0.92), (0.050, 0.085, 0.075), (0, 0, 14), round_=0.008)
    for dz in (-0.052, 0.052):
        bx.box((0.265, -0.04, 0.92 + dz), (0.056, 0.092, 0.012), (0, 0, 14), round_=0.004, mat="iron", k=0.002)
    bx.box((0.315, -0.053, 0.945), (0.008, 0.016, 0.006), (0, 0, 14), sub=True, k=0.001, mat="dark")
    # cadena cruzada al pecho
    for i, (a, b) in enumerate((((0.27, -0.10, 1.50), (0.06, -0.225, 1.27)), ((0.06, -0.225, 1.27), (-0.22, -0.16, 1.12)))):
        c.sheet(sdf.chain(f"cadena{i}", a, b, "chest", "iron", link=0.062, thick=0.010, sag=0.02))
    # manto de piel sobre el hombro izquierdo, con mechones
    sh = H["upperarm.l"]
    fu = P("manto", "chest", 520, "fur", 0.008, 0.03, ((0.012, 34, 5),))
    fu.ell((0.22, 0.06, 1.53), (0.17, 0.16, 0.10), (0, 22, 0))
    fu.cap((0.20, 0.13, 1.50), (0.05, 0.20, 1.18), 0.10, 0.045)
    rng = np.random.default_rng(6)
    locks = []
    for i in range(34):
        a = rng.uniform(-2.4, 2.4)
        base = np.array((0.22 + 0.15 * np.sin(a) * 0.9, 0.06 - 0.15 * np.cos(a), 1.53 + rng.uniform(-0.03, 0.04)))
        d = np.array((np.sin(a) * 0.5 + 0.2, -np.cos(a) * 0.5, -1.0))
        locks.append(sdf.shard(f"mechon{i}", base, base + d / np.linalg.norm(d) * rng.uniform(0.07, 0.14), 0.024, "chest", "fur", seg=3, seed=i))
    c.sheet(locks)
    for i, (a, b) in enumerate((((-0.28, -0.07, 1.33), (-0.34, -0.03, 1.22)), ((-0.30, -0.075, 1.31), (-0.355, -0.05, 1.25)))):
        g.tube(f"tajo{i}", [a, b], [0.006, 0.006], "upperarm.r", "scar", seg=4)
    g.tube("ceja_partida", [o + (-0.02, -0.098, 0.052), o + (-0.045, -0.092, -0.02)], 0.004, "head", "scar", seg=4)
    # ---- garrote: tronco que engorda, zunchos y clavos. En reposo apunta al frente; el puño lo levanta al hombro
    h = H["handslot.r"]

    def at(d, x=0.0, z=0.0):
        return h + (x, -d, z)
    cl = P("garrote", "hand.r", 800, "wood", 0.0065, 0.02, ((0.006, 26, 7),))
    cl.limb([at(-0.12), at(0.10), at(0.34), at(0.62), at(0.80)], [0.028, 0.030, 0.048, 0.090, 0.080])
    for d, r in ((0.52, 0.082), (0.74, 0.092)):
        cl.torus(tuple(at(d)), r, 0.012, (90, 0, 0), mat="iron", k=0.003)
    cl.ell(at(-0.13), (0.038, 0.034, 0.038), mat="iron")
    spikes = []
    for i in range(14):
        a, d = i * 2.4, 0.50 + 0.022 * i
        n = np.array((np.cos(a), 0, np.sin(a)))
        spikes.append(sdf.shard(f"clavo{i}", at(d) + n * 0.05, at(d) + n * 0.145, 0.014, "hand.r", "iron", seed=i))
    c.sheet(spikes)

    # ---- élite: olla de hierro con ranura, hombrera de púas y clavos de estacas
    pot = P("elite:olla", "head", 520, "iron", 0.0055, 0.006)
    pot.ell(o + (0, 0, 0.055), (0.118, 0.128, 0.105))
    pot.torus(tuple(o + (0, 0, 0.025)), 0.118, 0.014)
    pot.box(o + (0, -0.12, 0.022), (0.065, 0.05, 0.012), sub=True, k=0.002, mat="dark")
    pot.ell(o + (0, 0, -0.06), (0.108, 0.118, 0.09), sub=True, k=0.003, mat="dark")
    pa = P("elite:hombrera", "upperarm.r", 420, "iron", 0.0062, 0.008)
    shr = H["upperarm.r"]
    pa.ell(shr + (-0.035, 0, 0.035), (0.125, 0.13, 0.085), (0, -22, 0))
    pa.ell(shr + (0.0, 0, -0.055), (0.11, 0.13, 0.11), sub=True, k=0.008)
    el = []
    for i, dy in enumerate((-0.07, 0.0, 0.07)):
        a = shr + (-0.11, dy, 0.08)
        el.append(sdf.shard(f"elite:pua{i}", a, a + (-0.12, dy * 0.5, 0.13), 0.028, "upperarm.r", "iron", seed=i))
    for i in range(6):
        a_, d = i * 1.05, 0.56 + 0.045 * i
        n = np.array((np.cos(a_), 0, np.sin(a_)))
        el.append(sdf.shard(f"elite:estaca{i}", at(d) + n * 0.06, at(d) + n * 0.24, 0.022, "hand.r", "steel", seed=20 + i))
    c.sheet(el)
    hu.animar(c, STYLE, own)
    return c


STYLE = dict(
    hands=dict(l=(0.08, -0.06, 0.04), r=(-0.11, -0.14, 0.24)), aim=dict(r=(-2.05, 0.30, 0.0)),
    crouch=0.06, lean=0.08, twist=0.06, head=-0.06, lead=0.04, spread=0.01, weight=0.05, fall="front",
    rise=dict(r=(0.0, 0, 0)), drop=dict(r=(3.4, 0, 0)),
    walk=dict(amp=0.21, duty=0.68, lift=0.09, sink=0.085, bob=0.05, sway=0.085, hip=0.05, roll=0.13, lean=0.04, shoulder=0.05,
              swing=0.13, arm=dict(l=1.4, r=0.15)),
    run=dict(amp=0.36, duty=0.50, lift=0.17, sink=0.11, bob=0.07, sway=0.06, hip=0.08, roll=0.10, lean=0.30, shoulder=0.12,
             swing=0.20, arm=dict(l=1.5, r=0.2)),
    block=dict(r=(0.22, -0.20, 0.10), ar=(-1.5, 1.2, 0.0), l=(-0.14, -0.22, 0.30), lean=0.14, z=-0.06),
    atk=dict(
        attack_a=dict(w=dict(r=(-0.06, 0.20, 0.55), ar=(-2.6, -0.1, 0), l=(0.06, -0.28, 0.35), turn=-0.45, lean=-0.28, y=0.06, head=-0.1),
                      h=dict(r=(0.22, -0.34, 0.10), ar=(0.42, 0.25, 0), l=(0.12, 0.10, 0.0), turn=0.45, lean=0.42, y=-0.16, z=-0.14), step=0.24),
        attack_b=dict(w=dict(r=(-0.20, 0.14, 0.34), ar=(-0.3, -1.7, 0), l=(0.14, -0.14, 0.30), turn=-1.0, z=-0.08),
                      h=dict(r=(0.20, -0.30, 0.30), ar=(0.0, 0.9, 0), l=(0.12, 0.10, 0.10), turn=1.0, lean=0.14, z=-0.12), step=0.26, foot="r"),
        attack_c=dict(w=dict(r=(-0.10, 0.10, 0.12), ar=(-0.2, -0.6, 0), l=(0.10, 0.12, 0.10), lean=-0.12, y=0.14, z=-0.10, head=-0.2),
                      h=dict(r=(-0.12, 0.22, 0.16), ar=(0.1, -0.7, 0), l=(0.14, 0.22, 0.12), lean=0.62, y=-0.34, z=-0.18, head=0.15), step=0.40),
        cast=dict(w=dict(l=(0.02, 0.06, 0.55), turn=0.5, lean=-0.14), h=dict(l=(-0.12, -0.38, 0.42), turn=-0.45, lean=0.22, y=-0.10), step=0.18, foot="r"),
        cast_big=dict(w=dict(r=(0.04, 0.02, 0.72), ar=(-1.9, 0, 0), l=(0.04, 0.02, 0.70), lean=-0.30, head=-0.3),
                      h=dict(r=(0.02, -0.34, 0.26), ar=(0.20, 0.2, 0), l=(-0.10, -0.22, 0.15), lean=0.34, z=-0.14)),
        summon=dict(w=dict(l=(0.10, -0.06, 0.66), head=-0.35, lean=-0.2), h=dict(l=(0.02, -0.20, 0.55), head=-0.3, lean=-0.2))))


def own(name, t, x, P):
    s, TAU = np.sin, bp.TAU
    if name == "idle":  # golpea el garrote contra el hombro y respira con todo el cuerpo
        tap = max(0.0, s(TAU * 2 * t)) ** 6 * (t > 0.5)
        P.hand["r"] = P.hand["r"] + v(0, -0.02, 0.09) * tap
        P.spine = E(0.035 * s(TAU * t)) @ P.spine
    elif name == "taunt":  # se golpea el pecho y ruge
        k = arc(t, (0, 0), (0.15, 1), (0.85, 1), (1, 0))
        beat = max(0.0, s(TAU * 4 * t)) ** 2 * k
        P.hand["l"] = P.hand["l"] + v(0.06, -0.30, 0.44) * k * (1 - beat) + v(-0.14, -0.14, 0.40) * beat
        P.hand["r"] = P.hand["r"] + v(-0.22, -0.04, 0.22) * k
        P.aim["r"] = E(-2.05 + 1.0 * k, 0.30 - 0.9 * k, 0)
        P.head = E(-0.34 * k, 0, 0.1 * s(TAU * 5 * t) * k) @ P.head
        P.chest = E(-0.18 * k + 0.08 * beat) @ P.chest
        P.foot["l"] = P.foot["l"] + v(0.07 * k, 0, 0)
        P.foot["r"] = P.foot["r"] + v(-0.07 * k, 0, 0)
