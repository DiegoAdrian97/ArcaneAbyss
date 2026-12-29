"""Acechador: depredador bajo y largo. Omóplatos altos, patas delanteras más largas, columna partida con luz adentro y
cabeza sin ojos que se abre en cuatro. Variantes pantano (hongos, raíces, barro), hielo (agujas y placas), vacío
(partes que faltan y flotan), Colmillo (el viejo: sables, melena de púas) y piezas de élite."""
import math

import numpy as np

import core
import quad
import sdf
from anims import kf

EMBER = "ff5a0c"
HINGE_Y = -0.74
BONES = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.45, 0.66), (0, 0.60, 0.68)),
    "spine1": ("hips", (0, 0.22, 0.74), (0, 0.00, 0.82)),
    "chest": ("spine1", (0, -0.10, 0.86), (0, -0.40, 0.90)),
    "neck": ("chest", (0, -0.44, 0.86), (0, -0.66, 0.80)),
    "head": ("neck", (0, -0.66, 0.80), (0, -1.14, 0.78)),
    "jaw": ("head", (0, HINGE_Y, 0.73), (0, -1.12, 0.70)),        # pétalo de abajo
    "petal_u": ("head", (0, HINGE_Y, 0.86), (0, -1.12, 0.88)),
    "petal_l": ("head", (0.075, HINGE_Y, 0.79), (0.08, -1.12, 0.79)),
    "petal_r": ("head", (-0.075, HINGE_Y, 0.79), (-0.08, -1.12, 0.79)),
    "tail1": ("hips", (0, 0.62, 0.68), (0, 0.90, 0.62)),
    "tail2": ("tail1", (0, 0.90, 0.62), (0, 1.20, 0.52)),
    "tail3": ("tail2", (0, 1.20, 0.52), (0, 1.55, 0.44)),
}
for S, x in (("l", 1), ("r", -1)):
    BONES.update({
        f"scap_f{S}": ("chest", (x * 0.13, -0.18, 1.04), (x * 0.23, -0.36, 0.76)),
        f"upper_f{S}": (f"scap_f{S}", (x * 0.23, -0.36, 0.76), (x * 0.29, -0.14, 0.45)),
        f"lower_f{S}": (f"upper_f{S}", (x * 0.29, -0.14, 0.45), (x * 0.29, -0.42, 0.11)),
        f"paw_f{S}": (f"lower_f{S}", (x * 0.29, -0.42, 0.11), (x * 0.29, -0.60, 0.035)),
        f"upper_h{S}": ("hips", (x * 0.17, 0.46, 0.65), (x * 0.25, 0.27, 0.42)),
        f"lower_h{S}": (f"upper_h{S}", (x * 0.25, 0.27, 0.42), (x * 0.23, 0.63, 0.23)),
        f"hock_h{S}": (f"lower_h{S}", (x * 0.23, 0.63, 0.23), (x * 0.23, 0.52, 0.07)),
        f"paw_h{S}": (f"hock_h{S}", (x * 0.23, 0.52, 0.07), (x * 0.23, 0.38, 0.035)),
    })


def build(cid="acechador_depredador"):
    c = core.Creature(cid, tex=1024, emis=5.0)
    c.propio, c.outward = True, True
    c.bones = BONES
    c.hands = ("paw_fr", "paw_fl")
    c.mouth, c.centre = (0, -1.16, 0.79), (0, -0.1, 0.75)
    H = lambda n: np.array(BONES[n][1], float)

    def mats(hide, hide2, bone, glow):
        return dict(
            hide=dict(c=hide, c2=hide2, kind="hide", rough=0.88, bump=1.8, crack_glow=(glow, 3.6, 0.045, -0.22), hi=0.8),
            bone=dict(c=bone, c2="6e6152", kind="bone", rough=0.6, bump=1.3, hi=0.8),
            blade=dict(c="8b7c68", c2="262120", c2s=11.0, kind="bone", rough=0.45, hi=1.0, bump=1.4),
            claw=dict(c="1e1a19", kind="bone", rough=0.35, hi=0.9),
            ember=dict(c=glow, glow=(glow, 1.0)),
            core=dict(c="ffc24a", glow=("ffb030", 1.2)),
            flesh=dict(c="3a1512", c2="6a1f12", kind="hide", rough=0.45, bump=1.5, crack_glow=(glow, 9.0, 0.11, 0.3)))
    c.mats = mats("332d2c", "6a5d55", "b3a488", EMBER)
    c.mats.update(
        fungus=dict(c="b9a23a", c2="6b7a1e", c2s=14.0, rough=0.55, hi=0.9, bump=1.5, patch=[]),
        gill=dict(c="b8ff5a", glow=("a8f040", 0.85)),
        root=dict(c="3a2c1e", c2="4b5433", kind="bone", rough=0.95, bump=2.0),
        mud=dict(c="241d12", c2="3c3a1c", kind="hide", rough=0.18, hi=0.6))
    c.mats.update(
        ice=dict(c="bfe6f2", c2="5d9cc4", c2s=9.0, rough=0.16, hi=1.0, cav=0.5, bump=0.6, crack_glow=("7fe8ff", 7.0, 0.05, 0.0)),
        void=dict(c="2a1248", c2="140824", c2s=10.0, rough=0.25, hi=1.0, crack_glow=("b45cff", 9.0, 0.09, 0.3)),
        vglow=dict(c="c070ff", glow=("b050ff", 1.0)),
        ivory=dict(c="d8cbab", c2="8a7657", c2s=12.0, kind="bone", rough=0.4, hi=0.9, bump=1.2),
        scar=dict(c="8a5a50", c2="5a2e28", kind="hide", rough=0.5, bump=1.4))
    c.variantes = dict(
        pantano=dict(mats=mats("2f3a26", "5c6436", "97905e", "9cff3a"), muestra=["pantano"]),
        hielo=dict(mats=mats("5a6b80", "9fb4c6", "d4e2e8", "39d8ff"), muestra=["hielo"], tex=704),
        vacio=dict(mats=mats("211733", "45336a", "8a80a8", "c050ff"), muestra=["vacio"], oculta=["quita_hoja", "quita_espinas"], tex=704),
        colmillo=dict(mats=mats("1b1718", "4a3532", "8d7a62", "ff2a10"), muestra=["colmillo"], tex=704))
    c.apagados = ["pantano", "hielo", "vacio", "colmillo", "elite"]

    # ---- cuerpo: quilla profunda adelante, cintura de avispa, grupa baja
    b = c.body("torso", 0.0095, 4200, "hide", bone="chest", k=0.05, blend=0.035, noise=((0.006, 22, 1), (0.014, 7, 2)))
    b.ell((0, -0.20, 0.83), (0.22, 0.30, 0.235), (8, 0, 0), bone="chest")
    b.ell((0, -0.30, 0.95), (0.19, 0.19, 0.12), bone="chest")
    b.cap((0, -0.04, 0.86), (0, 0.34, 0.72), 0.12, 0.085, bone="spine1", squash=(1, 1, 0.9))
    b.ell((0, 0.46, 0.66), (0.16, 0.19, 0.145), (-10, 0, 0), bone="hips")
    b.cap((0, -0.40, 0.89), (0, -0.70, 0.81), 0.125, 0.088, bone="neck", squash=(0.85, 1, 1))
    b.cap((0, -0.46, 0.76), (0, -0.70, 0.74), 0.07, 0.045, bone="neck")
    for x in (-1, 1):
        b.cap((x * 0.13, 0.36, 0.79), (x * 0.18, 0.55, 0.69), 0.055, 0.032, bone="hips", k=0.035)
        for y in (-0.22, -0.11, 0.0):                                    # costillas marcadas
            b.limb([(x * 0.09, y, 1.00), (x * 0.22, y + 0.03, 0.84), (x * 0.13, y + 0.07, 0.66)], [0.016, 0.022, 0.008],
                   ["chest" if y < -0.05 else "spine1"], k=0.012)
    # la columna partida: una zanja de la nuca a la cadera, con carne viva adentro
    for a, z_a, b_, z_b, r in ((-0.46, 1.04, -0.20, 1.10, 0.05), (-0.20, 1.10, 0.12, 0.96, 0.062), (0.12, 0.96, 0.50, 0.82, 0.05)):
        b.cap((0, a, z_a), (0, b_, z_b), r, r, sub=True, k=0.02, mat="flesh")
    core_line = c.body("medula", 0.007, 420, "ember", bone="chest", k=0.02, blend=0.05, noise=((0.010, 20, 8),))
    core_line.limb([(0, -0.44, 0.975), (0, -0.20, 1.02), (0, 0.10, 0.895), (0, 0.46, 0.775)], [0.022, 0.036, 0.030, 0.016],
                   ["chest", "spine1", "hips"])
    # ---- patas: delanteras largas y nervudas, traseras recogidas
    for S, x in (("l", 1), ("r", -1)):
        sc, up, lo, pw = H(f"scap_f{S}"), H(f"upper_f{S}"), H(f"lower_f{S}"), H(f"paw_f{S}")
        toe = np.array(BONES[f"paw_f{S}"][2])
        b.cap(sc, up, 0.095, 0.09, bone=f"scap_f{S}", squash=(0.7, 1, 1), k=0.05)
        b.cap(up, lo, 0.092, 0.040, bone=f"upper_f{S}", k=0.03)
        b.ell((up + lo) / 2 + (x * 0.02, 0.01, 0.03), (0.055, 0.09, 0.07), bone=f"upper_f{S}", k=0.025)
        b.ell(lo + (0, 0.02, 0), (0.048, 0.065, 0.055), bone=f"lower_f{S}", k=0.015)
        b.cap(lo, pw, 0.046, 0.032, bone=f"lower_f{S}", k=0.015)
        b.cap(pw, toe, 0.058, 0.048, bone=f"paw_f{S}", squash=(1.35, 1, 0.7), k=0.02)
        hp, kn, hk, hw = H(f"upper_h{S}"), H(f"lower_h{S}"), H(f"hock_h{S}"), H(f"paw_h{S}")
        htoe = np.array(BONES[f"paw_h{S}"][2])
        b.cap(hp, kn, 0.115, 0.052, bone=f"upper_h{S}", squash=(0.68, 1, 1), k=0.05)
        b.ell(kn, (0.045, 0.06, 0.055), bone=f"lower_h{S}", k=0.02)
        b.cap(kn, hk, 0.052, 0.030, bone=f"lower_h{S}", k=0.015)
        b.cap(hk, hw, 0.033, 0.028, bone=f"hock_h{S}", k=0.015)
        b.cap(hw, htoe, 0.048, 0.040, bone=f"paw_h{S}", squash=(1.3, 1, 0.72), k=0.02)
    b.limb([H("tail1"), H("tail2"), H("tail3"), np.array(BONES["tail3"][2])], [0.066, 0.040, 0.024, 0.006],
           ["tail1", "tail2", "tail3"], k=0.02)

    # ---- cabeza: cuatro gajos que cierran en punta, sin ojos; garganta encendida
    hd = c.body("nuca", 0.0065, 650, "hide", bone="head", rigid="head", k=0.02, noise=((0.004, 28, 5),))
    hd.ell((0, -0.71, 0.795), (0.115, 0.085, 0.105))
    hd.ell((0, -0.79, 0.795), (0.062, 0.075, 0.056), sub=True, k=0.012, mat="flesh")
    th = c.body("garganta", 0.006, 220, "core", bone="head", rigid="head", k=0.01, noise=((0.008, 26, 9),))
    th.ell((0, -0.775, 0.795), (0.045, 0.05, 0.042))
    tip = np.array((0, -1.16, 0.79))
    teeth, k_tooth = [], 0
    for bone, a, sq, out in (("petal_u", (0, -0.755, 0.865), (1.25, 1, 0.55), (0, 0, 1)),
                             ("jaw", (0, -0.755, 0.722), (1.2, 1, 0.55), (0, 0, -1)),
                             ("petal_l", (0.085, -0.755, 0.793), (0.55, 1, 1.15), (1, 0, 0)),
                             ("petal_r", (-0.085, -0.755, 0.793), (0.55, 1, 1.15), (-1, 0, 0))):
        o = np.array(out, float)
        a = np.array(a, float)
        mid = (a + tip) / 2 + o * 0.052
        g = c.body(f"gajo_{bone}", 0.0055, 520, "hide", bone=bone, rigid=bone, k=0.012, noise=((0.0025, 40, 6),))
        g.limb([a, mid, tip + o * 0.012], [0.062, 0.048, 0.008], squash=sq)
        g.limb([a + o * 0.030, mid + o * 0.028, tip + o * 0.02], [0.020, 0.018, 0.004], mat="bone", k=0.006)  # quilla ósea
        g.limb([a - o * 0.05, mid - o * 0.050, tip - o * 0.012], [0.052, 0.040, 0.006], squash=sq, sub=True, k=0.006, mat="flesh")
        side = np.cross(o, (0, -1, 0))
        for i in range(4):
            u = 0.22 + i * 0.2
            p = a + (tip - a) * u + o * (0.028 * (1 - u))
            for s_ in (-1, 1):
                q = p + side * s_ * 0.036 * (1 - u * 0.75)
                teeth.append(sdf.shard(f"d{k_tooth}", q, q - o * (0.050 - u * 0.02) + (0, -0.012, 0), 0.009, bone, "bone", seed=k_tooth))
                k_tooth += 1

    # ---- columna partida: vértebras abiertas a los dos lados de la zanja
    plates = []
    for i, (y, z, h, bone) in enumerate(((-0.42, 1.04, 0.09, "neck"), (-0.30, 1.07, 0.15, "chest"), (-0.17, 1.09, 0.17, "chest"),
                                         (-0.04, 1.04, 0.14, "spine1"), (0.10, 0.96, 0.12, "spine1"), (0.24, 0.90, 0.11, "spine1"),
                                         (0.39, 0.84, 0.10, "hips"), (0.53, 0.79, 0.08, "hips"), (0.74, 0.70, 0.07, "tail1"),
                                         (1.02, 0.62, 0.06, "tail2"))):
        for x in (-1, 1):
            plates.append(sdf.shard(("quita_espinas:" if x > 0 and i in (2, 3, 4) else "") + f"v{i}{x}", (x * 0.055, y, z - 0.06), (x * (0.10 + h * 0.3), y + h * 0.55, z + h), 0.033, bone, "bone", seed=2 * i + (x > 0)))
    c.sheet(plates, teeth)
    # omóplatos altos: dos hojas que sobresalen por encima del lomo
    for S, x in (("l", 1), ("r", -1)):
        bl = c.body("quita_hoja:omoplato_r" if x < 0 else "omoplato_l", 0.0065, 520, "blade", bone=f"scap_f{S}", rigid=f"scap_f{S}", k=0.012, sharp=35,
                    noise=((0.004, 25, 4),))
        bl.cap((x * 0.15, -0.24, 0.98), (x * 0.23, -0.13, 1.28), 0.095, 0.052, squash=(0.34, 1, 1))
        bl.cap((x * 0.23, -0.13, 1.28), (x * 0.27, 0.10, 1.45), 0.052, 0.003, squash=(0.34, 1, 1))
        bl.cap((x * 0.17, -0.28, 1.04), (x * 0.25, -0.34, 1.19), 0.032, 0.002, squash=(0.5, 1, 1))
    claws = []
    for S, x in (("l", 1), ("r", -1)):
        for leg, ln in (("f", 0.12), ("h", 0.085)):
            toe = np.array(BONES[f"paw_{leg}{S}"][2])
            for k in (-1, 0, 1):
                a = toe + (k * 0.042, 0.02, 0.008)
                claws.append(sdf.shard(f"u{leg}{S}{k}", a, a + (k * 0.016, -ln, -0.04), 0.019, f"paw_{leg}{S}", "claw", seed=k + 2))
    c.sheet(claws)

    # ---- pantano: hongos sobre el lomo, raíces que aprietan las patas, barro que chorrea
    rng = np.random.default_rng(3)
    for i, (x, y, z, r, bone) in enumerate(((0.17, -0.27, 1.12, 0.095, "chest"), (-0.19, -0.12, 1.09, 0.12, "chest"),
                                             (0.13, -0.02, 1.05, 0.070, "spine1"), (-0.12, 0.20, 0.93, 0.085, "spine1"),
                                             (0.15, 0.42, 0.83, 0.10, "hips"), (-0.09, 0.56, 0.80, 0.06, "hips"),
                                             (0.27, -0.19, 1.25, 0.055, "scap_fl"))):
        stem = c.body(f"pantano:tallo{i}", 0.008, 80, "root", bone=bone, rigid=bone, k=0.01)
        stem.cap((x * 0.7, y, z - 0.10), (x * 1.2, y, z + 0.04), r * 0.34, r * 0.22)
        cap = c.body(f"pantano:sombrero{i}", 0.0065, 190, "fungus", bone=bone, rigid=bone, k=0.008, noise=((0.006, 30, 3),))
        cap.ell((x * 1.2, y, z + 0.06), (r, r * 1.05, r * 0.5), (rng.uniform(-18, 18), x * 80, 0))
        cap.ell((x * 1.2, y, z + 0.025), (r * 0.8, r * 0.85, r * 0.34), (0, x * 80, 0), sub=True, k=0.004, mat="gill")
    roots, drips = [], []
    for j, (S, x) in enumerate((("l", 1), ("r", -1))):
        for bone, a, b_ in ((f"upper_f{S}", H(f"upper_f{S}"), H(f"lower_f{S}")), (f"lower_f{S}", H(f"lower_f{S}"), H(f"paw_f{S}")),
                            (f"upper_h{S}", H(f"upper_h{S}"), H(f"lower_h{S}"))):
            d = (b_ - a) / np.linalg.norm(b_ - a)
            u = np.cross(d, (1, 0.1, 0.2))
            u /= np.linalg.norm(u)
            w = np.cross(d, u)
            r = 0.085 if "upper" in bone else 0.052
            pts = [a + (b_ - a) * t + (u * np.cos(t * 13 + j) + w * np.sin(t * 13 + j)) * r * (1.15 - t * 0.3) for t in np.linspace(0.05, 0.95, 16)]
            roots.append(sdf.tube(f"pantano:raiz{len(roots)}", pts, list(np.linspace(0.016, 0.006, 16)), bone, "root", seg=5))
    for i in range(34):
        y = rng.uniform(-0.45, 0.55)
        bone = "chest" if y < -0.02 else "spine1" if y < 0.32 else "hips"
        x = rng.choice((-1, 1)) * rng.uniform(0.09, 0.21)
        z = np.interp(y, (-0.45, -0.2, 0.1, 0.55), (0.84, 0.74, 0.74, 0.62))
        L = rng.uniform(0.09, 0.26)
        drips.append(sdf.tube(f"pantano:barro{i}", [(x * 0.8, y, z + 0.09), (x * 1.08, y + 0.02, z), (x * 1.08, y + 0.03, z - L * 0.6), (x * 1.08, y + 0.035, z - L)],
                              [0.022, 0.017, 0.006, 0.012], bone, "mud", seg=4))
    c.sheet(roots, drips)

    # ---- élite: segundo par de omóplatos más altos, maza de cuchillas en la cola, colmillos curvos
    for S, x in (("l", 1), ("r", -1)):
        bl = c.body(f"elite:hoja_{S}", 0.0065, 300, "blade", bone=f"scap_f{S}", rigid=f"scap_f{S}", k=0.01, sharp=35)
        bl.cap((x * 0.24, -0.12, 1.20), (x * 0.42, 0.02, 1.52), 0.075, 0.035, squash=(0.3, 1, 1))
        bl.cap((x * 0.42, 0.02, 1.52), (x * 0.50, 0.30, 1.66), 0.036, 0.002, squash=(0.3, 1, 1))
        hb = c.body(f"elite:cadera_{S}", 0.0065, 220, "blade", bone="hips", rigid="hips", k=0.01, sharp=35)
        hb.cap((x * 0.14, 0.48, 0.77), (x * 0.33, 0.72, 1.02), 0.055, 0.003, squash=(0.35, 1, 1))
        fang = c.body(f"elite:colmillo_{S}", 0.005, 200, "bone", bone=f"petal_{S}", rigid=f"petal_{S}", k=0.006)
        fang.limb([(x * 0.10, -0.86, 0.79), (x * 0.20, -1.04, 0.77), (x * 0.14, -1.24, 0.79)], [0.028, 0.018, 0.002])
    tail = []
    for i in range(7):
        a = i * 0.9
        base = np.array((0, 1.46, 0.465))
        d = np.array((np.cos(a) * 0.8, 0.55, np.sin(a) * 0.8))
        tail.append(sdf.shard(f"elite:maza{i}", base, base + d / np.linalg.norm(d) * 0.22, 0.036, "tail3", "blade", seg=4, seed=i))
    c.sheet(tail)
    # ---- hielo: agujas que crecen del lomo, las paletas y la cola, placas de escarcha y barba de carámbanos
    rng = np.random.default_rng(11)
    ice = []

    def spikes(bone, base, direction, n, length, r, spread):
        for _ in range(n):
            d = np.array(direction, float) + rng.uniform(-0.35, 0.35, 3)
            a = np.array(base, float) + rng.uniform(-spread, spread, 3) * (1, 1, 0.3)
            ice.append(sdf.shard(f"hielo:p{len(ice)}", a - d * 0.03, a + d / np.linalg.norm(d) * length * rng.uniform(0.55, 1.15),
                                 r * rng.uniform(0.7, 1.2), bone, "ice", seg=5, seed=len(ice)))
    spikes("chest", (0, -0.24, 1.08), (0, 0.45, 1), 7, 0.34, 0.055, 0.09)
    spikes("spine1", (0, 0.08, 0.97), (0, 0.6, 1), 6, 0.27, 0.045, 0.08)
    spikes("hips", (0, 0.44, 0.83), (0, 0.6, 1), 5, 0.22, 0.040, 0.08)
    for S, x in (("l", 1), ("r", -1)):
        spikes(f"scap_f{S}", (x * 0.20, -0.20, 1.10), (x * 0.8, 0.4, 1), 4, 0.25, 0.042, 0.04)
        spikes(f"lower_f{S}", (x * 0.33, -0.22, 0.38), (x, 0.5, 0.2), 3, 0.14, 0.030, 0.03)
        spikes("jaw", (x * 0.035, -0.90, 0.69), (0, -0.1, -1), 3, 0.11, 0.016, 0.03)
    spikes("tail2", (0, 1.05, 0.60), (0, 0.5, 1), 4, 0.17, 0.028, 0.06)
    spikes("tail3", (0, 1.45, 0.47), (0, 1, 0.3), 5, 0.20, 0.032, 0.04)
    c.sheet(ice)
    for S, x in (("l", 1), ("r", -1)):
        pl = c.body(f"hielo:placa_{S}", 0.0065, 220, "ice", bone=f"scap_f{S}", rigid=f"scap_f{S}", k=0.008, noise=((0.008, 18, 2),))
        pl.box((x * 0.25, -0.26, 0.97), (0.028, 0.14, 0.11), (18, x * 30, 0), round_=0.012, chisel=10, seed=3 + x)

    # ---- vacío: la paleta derecha y media espina faltan; los pedazos flotan corridos alrededor de un pozo
    frag = c.body("vacio:paleta", 0.0065, 420, "blade", bone="scap_fr", rigid="scap_fr", k=0.008, sharp=35)
    for i, (p_, h_) in enumerate((((-0.25, -0.20, 1.14), (0.022, 0.07, 0.055)), ((-0.36, -0.06, 1.28), (0.018, 0.055, 0.07)),
                                  ((-0.40, 0.11, 1.38), (0.012, 0.045, 0.04)))):
        frag.box(p_, h_, (25 + i * 14, -25 - i * 10, i * 20), round_=0.008, chisel=8, seed=i)
    vd = []
    for i, (y, z) in enumerate(((-0.19, 1.25), (-0.05, 1.20), (0.11, 1.11))):
        vd.append(sdf.shard(f"vacio:vert{i}", (0.14 + 0.04 * i, y, z), (0.20 + 0.07 * i, y + 0.09, z + 0.12), 0.034, "chest" if y < 0 else "spine1", "bone", seed=i))
    for i in range(16):
        bone, ctr = (("chest", (-0.20, -0.10, 1.18)), ("spine1", (0.14, 0.08, 1.10)), ("tail2", (0, 1.12, 0.78)), ("hips", (-0.12, 0.50, 0.95)))[i % 4]
        a = np.array(ctr) + rng.uniform(-0.14, 0.14, 3)
        d = rng.uniform(-1, 1, 3) + (0, 0, 1.2)
        vd.append(sdf.shard(f"vacio:esq{i}", a, a + d / np.linalg.norm(d) * rng.uniform(0.06, 0.13), 0.022, bone, "void", seed=i))
    ring = [(-0.21 + 0.10 * np.cos(a), -0.17 + 0.05 * np.sin(a), 1.10 + 0.10 * np.sin(a)) for a in np.linspace(0, math.tau, 17)[:-1]]
    vd.append(sdf.tube("vacio:aro", ring, 0.010, "chest", "vglow", seg=4, closed=True))
    c.sheet(vd)

    # ---- Colmillo: dos sables que bajan de los gajos, melena de púas, cicatrices y una pica clavada
    for S, x in (("l", 1), ("r", -1)):
        sab = c.body(f"colmillo:sable_{S}", 0.005, 300, "ivory", bone="head", rigid="head", k=0.006)
        sab.limb([(x * 0.11, -0.74, 0.85), (x * 0.22, -0.92, 0.72), (x * 0.20, -1.10, 0.52), (x * 0.14, -1.14, 0.40)],
                 [0.044, 0.034, 0.018, 0.002])
    mane = []
    for i in range(26):
        u = i / 25
        x = (-1) ** i * rng.uniform(0.03, 0.14)
        y = -0.66 + 0.44 * u
        z = float(np.interp(y, (-0.66, -0.40, -0.22), (0.86, 1.00, 1.05)))
        L = 0.30 - 0.10 * abs(u - 0.4)
        mane.append(sdf.shard(f"colmillo:pua{i}", (x, y, z - 0.04), (x * 2.2, y + L * 0.75, z + L), 0.020, "neck" if y < -0.45 else "chest",
                              "blade" if i % 3 else "ivory", seg=4, seed=i))
    for bone, a, b_ in (("chest", (0.20, -0.36, 0.94), (0.235, -0.12, 0.72)), ("chest", (0.23, -0.30, 0.99), (0.25, -0.06, 0.80)),
                        ("neck", (-0.11, -0.52, 0.95), (-0.14, -0.62, 0.72)), ("hips", (-0.17, 0.36, 0.76), (-0.175, 0.56, 0.60))):
        a, b_ = np.array(a), np.array(b_)
        mane.append(sdf.tube(f"colmillo:tajo{len(mane)}", [a, (a + b_) / 2 + (np.sign(a[0]) * 0.02, 0, 0), b_], [0.003, 0.014, 0.003], bone, "scar", seg=4))
    mane.append(sdf.tube("colmillo:asta", [(-0.14, 0.02, 0.86), (-0.30, 0.16, 1.22), (-0.38, 0.23, 1.38)], 0.016, "spine1", "root", seg=5))
    mane.append(sdf.shard("colmillo:plumas", (-0.37, 0.22, 1.36), (-0.46, 0.32, 1.48), 0.05, "spine1", "scar", seg=3, seed=2))
    c.sheet(mane)

    c.clips = lambda rig: clips(rig, c.ground)
    return c


def overlay(P, name, t):
    """Sobre el cuadrúpedo común: pasos más cortos y agazapados, y los cuatro gajos de la cabeza."""
    TAU = quad.TAU
    s = np.sin
    for k, f in P.feet.items():
        P.feet[k] = (f[0] * 0.82, f[1] * 0.8, f[2] * (0.35 if name == "walk" else 1.0), *f[3:])
    P.off = P.off * np.array((1.0, 1.0, 0.75))
    x = t * quad.LEN[name]
    open_ = 0.06 + 0.05 * max(0.0, float(s(TAU * t * 2)))
    if name == "idle":  # olfatea: la cabeza barre baja y los gajos tiemblan
        sniff = float(kf(t, (0, 0), (0.45, 0), (0.55, 1), (0.8, 1), (0.9, 0), (1, 0)))
        P.off[2] -= 0.05
        P.neck, P.head = 0.28 - 0.35 * sniff, -0.12 - 0.1 * sniff
        open_ = 0.05 + 0.30 * sniff + 0.06 * sniff * float(s(t * 90))
        P.scap = 0.06 * float(s(TAU * t))
    elif name == "walk":  # acecho: pecho al ras, omóplatos que suben y bajan de a uno
        P.off[2] -= 0.09
        P.neck, P.head, open_ = 0.42, -0.30, 0.07
        P.scap_k = -0.75
    elif name == "run":
        open_ = 0.22 + 0.08 * float(s(TAU * 2 * t))
    elif name == "attack_a":  # zarpazo: se abre entero al descargar
        open_ = float(kf(x, (0, 0.05), (0.75, 0.15), (0.98, 1.05), (1.2, 0.7), (1.45, 0.05)))
    elif name == "attack_b":  # salto: cae con la flor abierta por delante
        open_ = float(kf(x, (0, 0.05), (0.95, 0.12), (1.2, 1.0), (1.65, 1.1), (1.8, 0.1), (2.0, 0.05)))
    elif name in ("attack_c", "cast"):
        open_ = float(kf(x, (0, 0.05), (0.75, 0.9), (0.98, 1.2), (1.1, 1.2 if name == "cast" else 0.02), (1.45, 0.05)))
    elif name == "cast_big":
        open_ = float(kf(x, (0, 0.05), (0.75, 1.15), (1.0, 0.8), (1.45, 0.05)))
    elif name in ("taunt", "summon"):  # aúlla mostrando los cuatro gajos y pisa dos veces
        up = float(kf(t, (0, 0), (0.25, 1), (0.8, 1), (1, 0)))
        open_ = 0.05 + 1.15 * up + 0.10 * float(s(t * 55)) * up
        stomp = max(0.0, float(s(TAU * 2 * (t - 0.3)))) if 0.3 < t < 0.8 else 0.0
        P.feet["fl"] = (-0.05 * up, 0.17 * stomp, 0.8 * stomp)
    elif name == "hit":
        open_ = 0.5 * float(kf(t, (0, 0), (0.3, 1), (1, 0)))
    elif name == "stagger":
        open_ = 0.4 * (1 - t) + 0.05
    elif name == "death":
        open_ = float(kf(x, (0, 0.05), (0.3, 1.0), (0.9, 0.7), (1.5, 0.45)))
    elif name == "spawn":
        open_ = float(kf(x, (0, 0.6), (1.0, 1.0), (1.5, 0.05)))
    P.jaw = open_ * 0.45                                        # el gajo de abajo abre menos: el piso
    P.local = dict(petal_u=quad.Rx(-open_ * 0.8), petal_l=quad.Rz(open_ * 0.8), petal_r=quad.Rz(-open_ * 0.8))


def clips(rig, ground):
    out = quad.clips(rig, overlay)
    # apoyar en el piso: se sube la cadera cuadro a cuadro con la malla real (aparecer sale de abajo)
    hips = rig.ix["hips"]
    for name, cl in out.items():
        if name == "spawn":
            continue
        for k in range(cl["n"]):
            for _ in range(2):
                D, pos = core.pose_of(rig, cl, k)
                z = ground(D, pos)
                if name != "death" and z > -0.025:
                    break
                cl["tracks"]["hips"]["p"][k] -= rig.R[hips].T @ np.array((0, 0, z))
    return out
