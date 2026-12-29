"""Invocador: doblado bajo el altar que carga en la espalda (losa, dos pilares, frontón, nicho con calavera y velas),
máscara larga de madera y cuerdas con huesos que se hamacan. Variantes hielo, pantano y vacío, y élite."""
import math

import numpy as np

import bipedo as bp
import core
import garb
import sdf
from bipedo import E, arc, v
from fam_util import hand, hang, ring, sleeve

J = dict(root=(0, 0, 0), hips=(0, 0.04, 0.90), spine=(0, 0.01, 1.03), chest=(0, -0.09, 1.17), head=(0, -0.37, 1.27))
J.update({"upperarm.l": (0.23, -0.16, 1.24), "lowerarm.l": (0.36, -0.14, 0.93), "hand.l": (0.37, -0.29, 0.66),
          "handslot.l": (0.37, -0.32, 0.59),
          "upperarm.r": (-0.23, -0.16, 1.24), "lowerarm.r": (-0.36, -0.14, 0.93), "hand.r": (-0.37, -0.29, 0.66),
          "handslot.r": (-0.37, -0.32, 0.59)})
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperleg.{s}": (x * 0.13, 0.04, 0.86), f"lowerleg.{s}": (x * 0.18, -0.14, 0.50),
              f"foot.{s}": (x * 0.20, 0.05, 0.09), f"toes.{s}": (x * 0.21, -0.11, 0.028)})
# cuerdas: (nombre, punto de enganche, largo)
W = 1.18   # ancho del altar
ROPES = [("c0", (0.47, 0.10, 1.47), 0.62), ("c1", (-0.47, 0.12, 1.47), 0.46), ("c2", (0.43, 0.20, 2.02), 0.50),
         ("c3", (-0.43, 0.22, 2.02), 0.72)]
ROPES = [(n, (p[0] * W, p[1], p[2]), ln) for n, p, ln in ROPES]
EXTRA = {"altar": ("chest", (0, 0.13, 1.36), (0, 0.17, 1.60))}
for n, top, ln in ROPES:
    EXTRA[n] = ("altar", top, (top[0], top[1], top[2] - ln))


def build(cid="invocador_altar"):
    c = core.Creature(cid, tex=1024, emis=4.5)
    c.propio, c.outward, c.ligero = True, True, True
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -0.62, 1.30), (0, -0.05, 1.10)
    c.core, c.core_bone, c.light = (0, 0.02, 1.70), "altar", "ffa030"

    def mats(robe, robe2, wood, wood2, bone, flame, frost=0.0, moss=0.0):
        return dict(
            robe=dict(c=robe, c2=robe2, c2s=6.0, kind="cloth", rough=0.95, burn_hem=0.03, cav=0.6, frost=frost * 0.5, moss=moss * 0.5),
            sash=dict(c="6a2a22", c2="3c1612", kind="cloth", rough=0.9, trim="9a7a38", burn_hem=0.02, frost=frost * 0.4),
            wood=dict(c=wood, c2=wood2, c2s=22.0, kind="hide", rough=0.78, bump=1.6, hi=0.7, frost=frost, moss=moss),
            stone=dict(c="6c665c", c2="48443e", kind="stone", rough=0.86, bump=1.3, frost=frost, moss=moss * 1.1),
            bone=dict(c=bone, c2="9a845c", kind="bone", rough=0.64, cav=0.7, hi=0.75, frost=frost * 0.5, moss=moss * 0.4),
            iron=dict(c="4e4a46", kind="metal", rough=0.45, metal=0.85, rusty=0.7, rust="5a3018", frost=frost * 0.7),
            gold=dict(c="b08a3c", kind="metal", rough=0.35, metal=0.9, rust="3a3420", frost=frost * 0.4),
            rope=dict(c="8a7450", c2="5a4830", kind="cloth", rough=0.95, moss=moss * 0.6, frost=frost * 0.5),
            skin=dict(c="94806c", c2="62503f", kind="hide", rough=0.6, moss=moss * 0.3, frost=frost * 0.3),
            wax=dict(c="ddcca4", c2="b09a70", rough=0.45, frost=frost * 0.4),
            dark=dict(c="120d0a", rough=1.0),
            flame=dict(c=flame, glow=(flame, 1.0)))
    c.mats = mats("40503c", "28332a", "6a4a30", "38261a", "ddcda4", "ffa030")
    c.mats.update(
        ice=dict(c="c8eaf6", c2="5f9fc8", c2s=9.0, rough=0.14, hi=1.0, cav=0.4, crack_glow=("7fe8ff", 8.0, 0.05, 0.05)),
        cap=dict(c="8a4a30", c2="c09050", c2s=30.0, rough=0.5, hi=0.6),
        rootm=dict(c="3a3018", c2="5a5424", kind="hide", rough=0.75, moss=0.8),
        mud=dict(c="2c2c12", c2="4a4a18", rough=0.18, hi=0.9),
        void=dict(c="2a1248", c2="140824", c2s=10.0, rough=0.2, hi=1.0, crack_glow=("b45cff", 9.0, 0.09, 0.3)),
        vglow=dict(c="c070ff", glow=("b050ff", 1.0)))
    c.variantes = dict(
        hielo=dict(mats=mats("647c90", "384c62", "78808a", "4a5560", "dce8ee", "60d8ff", frost=0.85), muestra=["hielo"], luz="6fe0ff"),
        pantano=dict(mats=mats("4c4a1c", "2c2a0e", "3e3a1c", "20200e", "bcae74", "b8e83a", moss=0.8), muestra=["pantano"],
                     luz="b0e040"),
        vacio=dict(mats=mats("2a1c48", "140e28", "3a2a58", "1c1230", "9c92b4", "c060ff"), muestra=["vacio"], oculta=["quita"],
                   luz="b060ff"))
    c.apagados = ["hielo", "pantano", "vacio", "elite"]
    H = {k: np.array(x, float) for k, x in J.items()}

    def part(name, bone, tris, mat, voxel=0.0065, k=0.01, noise=((0.002, 40, 1),), **kw):
        return c.body(name, voxel, int(tris * 0.85), mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)

    # ---- cuerpo: joroba de carga y cuello estirado hacia adelante
    t = part("torso", "chest", 420, "dark", 0.01, 0.05)
    t.cap((0, 0.0, 1.08), (0, -0.12, 1.20), 0.11, 0.12)
    t.cap((-0.17, -0.16, 1.22), (0.17, -0.16, 1.22), 0.065)
    nk = part("cuello", "head", 160, "skin", 0.0055)
    nk.cap((0, -0.28, 1.24), (0, -0.40, 1.29), 0.045, 0.038)
    # ---- máscara larga de madera con cresta, ranuras encendidas y dientes clavados
    mk = part("mascara", "head", 700, "wood", 0.0048, 0.008, sharp=38)
    mk.box((0, -0.475, 1.285), (0.088, 0.030, 0.165), (-14, 0, 0), round_=0.022, taper=0.45)
    mk.box((0, -0.49, 1.36), (0.100, 0.022, 0.018), (-14, 0, 0), round_=0.008, mat="gold")
    mk.cap((0, -0.505, 1.34), (0, -0.52, 1.23), 0.010, 0.014)
    mk.cap((0, -0.46, 1.43), (0, -0.46, 1.60), 0.022, 0.003)
    for x in (-1, 1):
        mk.cap((x * 0.06, -0.455, 1.42), (x * 0.14, -0.43, 1.55), 0.018, 0.003)
        mk.box((x * 0.038, -0.51, 1.315), (0.022, 0.05, 0.007), (-14, x * 14, 0), round_=0.003, sub=True, k=0.003, mat="dark")
    hd = part("cabeza", "head", 280, "robe", 0.008, 0.02)
    hd.ell((0, -0.40, 1.31), (0.095, 0.085, 0.11))
    for x in (-1, 1):
        ey = part(f"ojo{x}", "head", 40, "flame", 0.0035, 0.001, ())
        ey.ell((x * 0.038, -0.480, 1.313), (0.017, 0.006, 0.006))
    # ---- altar: losa, dos pilares torcidos, frontón en punta y nicho con calavera
    slab = part("losa", "altar", 650, "stone", 0.0075, 0.006, ((0.004, 18, 3),), sharp=35)
    slab.box((0, 0.14, 1.485), (0.47 * W, 0.17, 0.045), (4, -2, 0), round_=0.012, chisel=8, seed=1)
    slab.box((0, 0.13, 1.425), (0.36 * W, 0.12, 0.030), (4, -2, 0), round_=0.010, mat="wood")
    for x, pre, h in ((1, "", 2.04), (-1, "quita:", 1.98)):
        p = part(f"{pre}pilar{x}", "altar", 320, "wood", 0.007, 0.006, ((0.003, 26, 2),), sharp=35)
        p.box((x * 0.37 * W, 0.18, (1.50 + h) / 2), (0.040, 0.045, (h - 1.50) / 2), (0, x * 3, 0), round_=0.012, chisel=4, seed=x + 3)
        for z in (1.56, h - 0.07):
            p.torus((x * 0.37 * W, 0.18, z), 0.052, 0.012, mat="iron")
        p.cap((x * 0.38 * W, 0.18, h), (x * 0.40 * W, 0.18, h + 0.15), 0.024, 0.003, mat="gold")
    beam = part("quita:dintel", "altar", 520, "wood", 0.0065, 0.006, ((0.003, 26, 4),), sharp=35)
    beam.box((0, 0.19, 2.02), (0.46 * W, 0.040, 0.035), (0, -2, 0), round_=0.010, chisel=5, seed=9)
    beam.limb([(-0.36 * W, 0.19, 2.06), (0, 0.19, 2.27), (0.36 * W, 0.19, 2.08)], [0.030, 0.034, 0.030])
    beam.cap((0, 0.19, 2.27), (0.015, 0.19, 2.43), 0.022, 0.002, mat="gold")
    beam.torus((0, 0.17, 2.13), 0.055, 0.012, (90, 0, 0), mat="gold")
    back = part("tablas", "altar", 420, "wood", 0.0075, 0.004, sharp=35)
    for i, (x, h) in enumerate(((-0.28, 1.90), (-0.095, 1.99), (0.095, 1.93), (0.28, 1.82))):
        back.box((x, 0.22, (1.50 + h) / 2), (0.080, 0.018, (h - 1.50) / 2), (0, (i - 1.5) * 1.6, 0), round_=0.006, chisel=3, seed=i)
    sk = part("calavera", "altar", 420, "bone", 0.0048, 0.01)
    sk.ell((0, 0.13, 1.76), (0.078, 0.078, 0.072))
    sk.ell((0, 0.10, 1.70), (0.050, 0.048, 0.035))
    for x in (-1, 1):
        sk.ell((x * 0.030, 0.052, 1.755), (0.023, 0.035, 0.021), sub=True, k=0.004, mat="dark")
    sk.cap((0, 0.055, 1.73), (0, 0.055, 1.705), 0.003, 0.009, sub=True, k=0.002, mat="dark")
    wax = part("velas", "altar", 520, "wax", 0.0048, 0.008, ((0.0018, 45, 5),))
    flames = []
    rng = np.random.default_rng(4)
    for i, (x, y, h) in enumerate(((-0.40, 0.07, 0.13), (-0.29, 0.03, 0.21), (-0.16, 0.06, 0.09), (0.20, 0.04, 0.16),
                                   (0.33, 0.08, 0.08), (0.42, 0.03, 0.11))):
        z = 1.525 - x * 0.035
        wax.cap((x, y, z), (x, y, z + h), 0.026, 0.020)
        wax.ell((x, y, z), (0.042, 0.040, 0.016))
        for _ in range(2):
            a = rng.uniform(0, 6.28)
            d = np.array((math.cos(a), math.sin(a), 0)) * 0.021
            wax.cap(np.array((x, y, z + h)) + d, np.array((x, y, z + h - rng.uniform(0.03, 0.08))) + d * 1.2, 0.008, 0.006)
        flames.append(sdf.shard(f"llama{i}", (x, y, z + h + 0.008), (x + 0.006, y, z + h + 0.085), 0.021, "altar", "flame", seg=5, seed=i))
    c.sheet(flames)
    # cuerdas de amarre del altar al cuerpo
    for x in (-1, 1):
        c.sheet(sdf.tube(f"amarre{x}", [(x * 0.30, 0.10, 1.44), (x * 0.24, -0.13, 1.36), (x * 0.17, -0.26, 1.18), (x * 0.13, -0.16, 1.02),
                                        (x * 0.14, 0.05, 1.00)], [0.018] * 5, ["altar", "chest", "chest", "spine", "spine"], "rope",
                         seg=5))
    # ---- cuerdas colgantes con huesos, costillares y campanillas
    for k, (n, top, ln) in enumerate(ROPES):
        pre = "quita:" if k == 3 else ""
        top = np.array(top)
        c.sheet(sdf.tube(f"{pre}soga{n}", [top + (0, 0, 0.02), top - (0, 0, ln * 0.5), top - (0, 0, ln)], [0.009, 0.008, 0.008], n, "rope",
                         seg=5))
        for j in range(2 + k % 2):
            z = top - (0, 0, ln * (0.45 + 0.28 * j))
            d = np.array((0.055, 0.025 * (j - 1), 0.012 * (-1) ** j))
            c.sheet(sdf.tube(f"{pre}hueso{n}_{j}", [z - d, z - d * 0.5, z, z + d * 0.5, z + d], [0.019, 0.009, 0.008, 0.009, 0.017], n,
                             "bone", seg=5))
        end = top - (0, 0, ln)
        c.sheet(sdf.tube(f"{pre}campana{n}", [end + (0, 0, 0.01), end - (0, 0, 0.02), end - (0, 0, 0.075)], [0.010, 0.026, 0.042], n,
                         "gold" if k % 2 else "iron", seg=7))
    # ---- ropa: esclavina, túnica cargada y estola
    c.sheet(garb.robe("esclavina", J, [(1.37, 0.12, 0.11, -0.17), (1.27, 0.30, 0.18, -0.13), (1.06, 0.29, 0.21, -0.08)], "sash",
                      folds=0.016, nfold=11, nu=56, nv=9, ragged=0.35, seed=4))
    c.sheet(garb.robe("tunica", J, [(1.26, 0.19, 0.15, -0.11), (1.03, 0.17, 0.145, -0.01), (0.88, 0.21, 0.18, 0.03),
                                    (0.50, 0.265, 0.235, -0.02), (0.13, 0.32, 0.28, 0.02)], "robe", folds=0.032, nfold=8, nu=72,
                      nv=24, ragged=0.22, seed=2, follow=0.65))
    c.sheet(garb.robe("estola", J, [(1.24, 0.15, 0.20, -0.12), (1.0, 0.15, 0.17, -0.01), (0.34, 0.19, 0.30, -0.02)], "sash",
                      folds=0.004, arc=(-0.36, 0.36), nu=10, nv=20, ragged=0.3, seed=7, follow=0.55))
    c.sheet(sdf.tube("cinto", ring((0, 0.02, 0.98), 0.20, 0.175, 36, 0.012), 0.022, "spine", "rope", seg=6, closed=True))
    for i, a in enumerate((0.75, 1.15, 5.2)):
        hang(c, f"colgajo{i}", (0.20 * math.sin(a), 0.02 - 0.19 * math.cos(a), 0.97), 0.20 + 0.04 * i, "hips", "rope", r=0.009,
             drop=0.05, drop_mat="bone", seed=i)
    # ---- brazos largos, manos grandes y pies
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        sleeve(c, f"manga_{s}", [a + (-x * 0.03, 0, 0.01), e, e + (h - e) * 0.62], [0.082, 0.062, 0.092],
               [f"upperarm.{s}", f"lowerarm.{s}"], "robe", ragged=0.12, seed=3 + x)
        fa = part(f"antebrazo_{s}", f"lowerarm.{s}", 170, "skin", 0.0055)
        fa.cap(e + (h - e) * 0.35, h, 0.032, 0.024)
        c.sheet(sdf.tube(f"muñeca_{s}", ring(h + (0, 0.008, 0.035), 0.032, 0.032, 14), 0.008, f"lowerarm.{s}", "rope", seg=4,
                         closed=True))
        hand(c, f"mano_{s}", f"hand.{s}", h, down=(0, -0.5, -1), side=(0, -1, 0), tris=320, size=1.3, claw=0.028)
        ft = part(f"pie_{s}", f"foot.{s}", 180, "skin", 0.007, 0.02)
        ft.cap((x * 0.20, 0.06, 0.055), (x * 0.21, -0.11, 0.042), 0.052, 0.036)
        c.sheet(sdf.tube(f"venda_{s}", ring((x * 0.20, 0.05, 0.11), 0.055, 0.055, 14, 0.008), 0.012, f"foot.{s}", "rope", seg=4,
                         closed=True))
    # incensario colgando de la mano izquierda
    h = H["hand.l"]
    c.sheet(sdf.chain("cadena_inc", h + (0.02, -0.04, -0.07), h + (0.03, -0.05, -0.28), "hand.l", "iron", link=0.035, thick=0.006))
    ic = part("incensario", "hand.l", 260, "iron", 0.0045, 0.006)
    ic.ell(h + (0.03, -0.05, -0.34), (0.052, 0.052, 0.046))
    ic.ell(h + (0.03, -0.05, -0.31), (0.032, 0.032, 0.022), sub=True, k=0.004, mat="flame")
    ic.cap(h + (0.03, -0.05, -0.38), h + (0.03, -0.05, -0.42), 0.022, 0.004, mat="gold")

    # ---- hielo: carámbanos en losa y dintel, cristales creciendo sobre el altar
    ice = []
    rng = np.random.default_rng(3)
    for i in range(11):
        x = -0.44 + 0.088 * i
        ice.append(sdf.shard(f"hielo:ca{i}", (x, 0.02, 1.45), (x, 0.01, 1.45 - rng.uniform(0.09, 0.26)), 0.022, "altar", "ice", seed=i))
    for i, x in enumerate((-0.40, -0.22, 0.05, 0.26, 0.41)):
        p = np.array((x, 0.22, 1.98 + 0.20 * (1 - abs(x) / 0.42)))
        ice.append(sdf.shard(f"hielo:cr{i}", p, p + (x * 0.5, 0.05, 0.18 + 0.07 * (i % 3)), 0.045, "altar", "ice", seg=5, seed=i + 20))
        ice.append(sdf.shard(f"hielo:cd{i}", p - (0, 0, 0.02), p - (0, 0, 0.14 + 0.05 * (i % 2)), 0.018, "altar", "ice", seed=i + 30))
    for x in (-1, 1):
        for i in range(3):
            p = np.array((x * (0.20 + 0.04 * i), -0.15, 1.28))
            ice.append(sdf.shard(f"hielo:ho{x}{i}", p, p + (x * (0.08 + 0.05 * i), -0.02 * i, 0.10 - 0.02 * i), 0.030, "chest", "ice",
                                 seg=5, seed=i + 40))
    c.sheet(ice)
    # ---- pantano: raíces que estrangulan el altar, hongos y barro que chorrea
    for i, (pts, bone) in enumerate(((((0.30, 0.02, 1.48), (0.43, 0.14, 1.70), (0.30, 0.25, 1.86), (0.40, 0.17, 2.05)), "altar"),
                                     (((-0.45, 0.20, 1.50), (-0.34, 0.11, 1.75), (-0.12, 0.17, 2.14), (0.14, 0.23, 2.24)), "altar"),
                                     (((-0.20, 0.0, 1.48), (-0.05, 0.11, 1.62), (0.10, 0.05, 1.53), (0.22, -0.01, 1.47)), "altar"))):
        c.sheet(sdf.tube(f"pantano:raiz{i}", pts, [0.030, 0.022, 0.017, 0.006], bone, "rootm", seg=6))
    for i, (p, r) in enumerate((((-0.42, 0.14, 1.58), 0.085), ((-0.33, 0.22, 1.66), 0.048), ((0.43, 0.20, 1.57), 0.060),
                                ((0.37, 0.15, 1.92), 0.052), ((-0.18, 0.19, 2.18), 0.065))):
        p = np.array(p)
        m = part(f"pantano:hongo{i}", "altar", 190, "cap", 0.006, 0.006)
        m.ell(p, (r, r, r * 0.45))
        m.ell(p + (0, 0, -r * 0.32), (r * 0.82, r * 0.82, r * 0.28), sub=True, k=0.004, mat="wax")
        m.cap(p + (0, 0, -r * 1.1), p, r * 0.22, r * 0.2, mat="wax")
    for i, x in enumerate((-0.43, -0.31, -0.20, 0.10, 0.27, 0.38, 0.45)):
        hang(c, f"pantano:baba{i}", (x, 0.0, 1.45), 0.11 + 0.06 * (i % 3), "altar", "mud", r=0.013, drop=0.038, seed=i)
    for i, x in enumerate((-0.25, 0.14, 0.30)):
        hang(c, f"pantano:barba{i}", (x, 0.19, 2.00), 0.18 + 0.05 * i, "altar", "rootm", r=0.012, drop=0.03, drop_mat="mud", seed=i + 8)
    # ---- vacío: falta medio retablo (pilar derecho, dintel, una soga); las piezas flotan arriba, rotas
    for i, (a, b) in enumerate((((-0.47, 0.20, 1.72), (-0.50, 0.21, 1.92)), ((-0.46, 0.20, 2.02), (-0.50, 0.20, 2.14)),
                                ((-0.33, 0.19, 2.20), (-0.10, 0.19, 2.37)), ((0.06, 0.19, 2.40), (0.28, 0.19, 2.27)))):
        p = part(f"vacio:resto{i}", "altar", 180, "wood", 0.007, 0.006, sharp=35)
        p.cap(a, b, 0.038, 0.030)
    pz = part("vacio:pozo", "altar", 220, "vglow", 0.005)
    pz.ell((-0.30, 0.17, 1.82), (0.055, 0.055, 0.075))
    sh = []
    rng = np.random.default_rng(6)
    for i in range(16):
        p = np.array((-0.34, 0.18, 1.90)) + rng.uniform((-0.24, -0.12, -0.22), (0.26, 0.10, 0.45))
        d = rng.uniform(-1, 1, 3) + (0, 0, 1.3)
        sh.append(sdf.shard(f"vacio:es{i}", p, p + d / np.linalg.norm(d) * rng.uniform(0.06, 0.16), 0.028, "altar", "void", seed=i))
    c.sheet(sh)
    # ---- élite: segundo cuerpo del altar (torre con campana), dos picas con calaveras y halo de clavos
    top = part("elite:torre", "altar", 420, "wood", 0.0065, 0.006, sharp=35)
    for x in (-1, 1):
        top.box((x * 0.13, 0.25, 2.36), (0.022, 0.025, 0.24), (0, x * 4, 0), round_=0.008)
    top.limb([(-0.17, 0.25, 2.55), (0, 0.25, 2.74), (0.17, 0.25, 2.55)], [0.024, 0.028, 0.024])
    top.cap((0, 0.25, 2.74), (0, 0.25, 2.88), 0.016, 0.002, mat="gold")
    top.ell((0, 0.25, 2.55), (0.065, 0.065, 0.075), mat="gold")
    el = []
    for x in (-1, 1):
        el.append(sdf.tube(f"elite:pica{x}", [(x * 0.42, 0.24, 1.50), (x * 0.55, 0.26, 2.00), (x * 0.66, 0.27, 2.45)], [0.022, 0.018, 0.014],
                           "altar", "wood", seg=6))
        s2 = part(f"elite:craneo{x}", "altar", 260, "bone", 0.0048, 0.01)
        s2.ell((x * 0.67, 0.27, 2.49), (0.055, 0.058, 0.058))
        for y in (-1, 1):
            s2.ell((x * 0.67 + y * 0.022, 0.215, 2.49), (0.016, 0.028, 0.016), sub=True, k=0.003, mat="dark")
        s2.cap((x * 0.67, 0.27, 2.52), (x * 0.74, 0.27, 2.63), 0.016, 0.002)
    for i in range(9):
        a = -2.0 + 0.5 * i
        p = np.array((0.30 * math.sin(a), 0.26, 2.08 + 0.30 * math.cos(a)))
        el.append(sdf.shard(f"elite:clavo{i}", p, p + np.array((math.sin(a), 0, math.cos(a))) * 0.17, 0.022, "altar", "iron", seed=i))
    c.sheet(el)

    c.clips = lambda rig: bp.clips(rig, pose, ground=lambda D, pos: c.ground(D, pos) - 0.015)   # el muestreo saltea puntas
    return c


def pose(name, t, x):
    """Lento y vencido por la carga: arrastra los pies, el altar se hamaca tarde y las sogas todavía más tarde."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    P.hand["l"], P.hand["r"] = v(0.01, -0.02, 0.02), v(-0.01, -0.02, 0.02)
    tilt, roll = 0.0, 0.0                      # altar
    sway, fore = [0.0] * 4, [0.0] * 4          # sogas

    def ropes(amp, phase, push=0.0):
        for i in range(4):
            sway[i] = amp * s(phase - 0.9 * i)
            fore[i] = push + amp * 0.6 * s(phase * 1.0 - 1.7 * i + 1.0)

    def arms(out, fwd, up):
        P.hand["l"] = v(0.01 + out, -0.02 - fwd, 0.02 + up)
        P.hand["r"] = v(-0.01 - out, -0.02 - fwd, 0.02 + up)

    if name == "idle":
        b = s(TAU * t)
        P.off = v(0.02 * s(TAU * t), 0, -0.015 + 0.012 * s(2 * TAU * t))
        P.chest = E(0.025 * b)
        P.head = E(0.04 * s(TAU * t + 1), 0.22 * s(TAU * t + 2) * abs(b), 0)
        arms(0.0, 0.02 * b, 0.025 * b)
        tilt, roll = 0.02 * s(TAU * t - 1), 0.03 * s(TAU * t - 0.8)
        ropes(0.09, TAU * t)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp = 0.26 if fast else 0.15
        ly, lz = bp.step(t, 0.52 if fast else 0.70, amp, 0.10 if fast else 0.04)
        ry, rz = bp.step(t + 0.5, 0.52 if fast else 0.70, amp, 0.10 if fast else 0.04)
        P.foot["l"], P.foot["r"] = v(0, ly, lz), v(0, ry, rz)
        w = s(TAU * t)
        P.off = v(0.075 * w, 0, -0.06 + 0.045 * abs(w))
        P.hips = E(0, 0.07 * w, 0.06 * w)
        P.spine = E(0.16 if fast else 0.05, 0, 0.05 * w)
        P.chest = E(0.05, -0.08 * w, 0.03 * w)
        P.head = E(-0.10 if fast else 0.0, -0.06 * w, -0.08 * w)
        P.hand["l"] = v(0.06, -0.02 - 0.12 * w, 0.04)
        P.hand["r"] = v(-0.06, -0.02 + 0.12 * w, 0.04)
        roll = -0.09 * s(TAU * t - 1.1)
        tilt = 0.035 * s(2 * TAU * t - 1.0)
        ropes(0.30 if fast else 0.20, TAU * t - 1.4, -0.15 if fast else 0.0)
    elif name == "attack_a":  # revolea el incensario desde atrás y lo estrella adelante
        g = arc(x, (0, 0), (0.70, 1), (0.88, 1.05), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.01, 1), (1.20, 1), (1.45, 0))
        P.hand["l"] = v(0.01, -0.02, 0.02) + g * v(0.20, 0.32, 0.50) + go * v(-0.02, -0.34, 0.34)
        P.hand["r"] = v(-0.01, -0.02, 0.02) + g * v(-0.10, -0.22, 0.20)
        P.wrist["l"] = E(-1.0 * g + 0.5 * go)
        P.spine = E(-0.08 * g + 0.16 * go)
        P.chest = E(-0.06 * g + 0.10 * go, 0.45 * g - 0.35 * go, 0)
        P.off = v(0, 0.07 * g - 0.11 * go, -0.07 * go)
        P.foot["r"] = v(0, -0.14 * go, 0.07 * s(np.pi * min(1, max(0, (x - 0.82) / 0.22))))
        roll, tilt = 0.10 * g - 0.08 * go, -0.08 * g + 0.10 * go
        ropes(0.30 * (g + go), 4 * x, -0.3 * g + 0.4 * go)
    elif name in ("attack_b", "attack_c"):  # embiste con el altar / manotazo doble contra el piso
        g = arc(x, (0, 0), (0.70, 1), (0.88, 1), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.02, 1), (1.22, 1), (1.45, 0))
        if name == "attack_b":
            arms(0.14 * g, 0.20 * go - 0.14 * g, 0.20 * g)
            P.spine = E(-0.18 * g + 0.30 * go)
            P.chest = E(-0.10 * g + 0.18 * go)
            P.head = E(0.10 * g - 0.26 * go)
            P.off = v(0, 0.12 * g - 0.20 * go, -0.08 * g - 0.08 * go)
            P.foot["l"] = v(0, -0.22 * go, 0.09 * s(np.pi * min(1, max(0, (x - 0.82) / 0.22))))
            tilt = -0.12 * g + 0.20 * go
        else:
            arms(0.16 * g - 0.04 * go, -0.04 * g + 0.20 * go, 0.62 * g - 0.04 * go)
            P.spine = E(-0.14 * g + 0.18 * go)
            P.chest = E(-0.10 * g + 0.10 * go)
            P.head = E(-0.18 * g)
            P.off = v(0, -0.06 * go, -0.10 * go)
            tilt = -0.08 * g + 0.08 * go
        ropes(0.34 * (g + go), 4 * x, -0.3 * g + 0.5 * go)
    elif name in ("cast", "cast_big", "summon"):  # alza los brazos; al invocar clava las manos y el altar arde
        k = arc(x, (0, 0), (0.75, 1), (0.9, 1), (1.5, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.03, 1), (1.25, 0.9), (1.5, 0))
        if name == "summon":
            a = arc(x, (0, 0), (0.55, 1), (0.8, 1), (1.05, 0), (1.5, 0))
            b = arc(x, (0, 0), (0.8, 0), (1.05, 1), (1.3, 1), (1.5, 0))
            arms(0.24 * a + 0.10 * b, 0.02 * a + 0.16 * b, 0.62 * a - 0.02 * b)
            P.spine = E(-0.20 * a + 0.16 * b)
            P.head = E(-0.40 * a + 0.20 * b)
            P.off = v(0, 0, 0.03 * a - 0.12 * b)
            tilt = -0.07 * a + 0.05 * b
            roll = 0.035 * s(x * 38) * b
            ropes(0.45 * (a + b), 9 * x)
        elif name == "cast":  # ofrece el incensario y sopla el orbe
            P.hand["l"] = v(0.01, -0.02, 0.02) + k * v(-0.14, -0.10, 0.45) + go * v(0, -0.20, -0.04)
            P.hand["r"] = v(-0.01, -0.02, 0.02) + k * v(0.10, -0.14, 0.34) + go * v(-0.06, -0.20, 0.04)
            P.spine = E(-0.10 * k + 0.14 * go)
            P.head = E(-0.18 * k + 0.24 * go)
            P.off = v(0, 0.04 * k - 0.07 * go, -0.04 * go)
            tilt = -0.04 * k + 0.05 * go
            ropes(0.22 * k, 6 * x)
        else:  # nova: se enrosca y estalla abriendo los brazos
            arms(-0.14 * k + 0.52 * go, 0.18 * k - 0.10 * go, 0.20 * k + 0.26 * go)
            P.spine = E(0.20 * k - 0.34 * go)
            P.chest = E(0.12 * k - 0.20 * go)
            P.head = E(0.26 * k - 0.46 * go)
            P.off = v(0, 0, -0.09 * k + 0.04 * go)
            tilt = 0.08 * k - 0.11 * go
            ropes(0.25 * k + 0.55 * go, 7 * x, -0.2 * go)
    elif name == "taunt":  # sacude el altar: tintinean las sogas y levanta la máscara
        up = arc(t, (0, 0), (0.16, 1), (0.82, 1), (1, 0))
        q = s(TAU * 4 * t) * up
        P.spine = E(-0.12 * up)
        P.chest = E(-0.08 * up, 0.14 * q, 0.06 * q)
        P.head = E(-0.45 * up, 0.30 * s(TAU * 2 * t) * up, 0)
        arms(0.34 * up, 0.04 * up, 0.30 * up + 0.05 * q)
        roll, tilt = 0.14 * q, -0.06 * up
        ropes(0.60 * up, TAU * 4 * t)
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        P.spine, P.chest = E(-0.16 * k), E(-0.10 * k, 0.2 * k, -0.08 * k)
        P.head = E(-0.36 * k, 0.3 * k, 0.2 * k)
        P.off = v(0, 0.08 * k, -0.04 * k)
        arms(0.12 * k, -0.04 * k, 0.12 * k)
        roll, tilt = 0.10 * k, -0.10 * k
        ropes(0.4 * k, 9 * t, 0.3 * k)
    elif name == "stagger":
        k = arc(t, (0, 0), (0.2, 1), (0.7, 0.85), (1, 0))
        P.spine = E(0.10 * k, 0, 0.16 * k * s(t * 7))
        P.chest = E(0.08 * k, 0.2 * k * s(t * 6), 0)
        P.head = E(0.30 * k, 0.45 * k * s(t * 11), 0.2 * k)
        P.off = v(0.08 * k * s(t * 7), 0.06 * k, -0.08 * k)
        arms(0.16 * k, 0.0, 0.06 * k)
        P.foot["r"] = v(0, 0.16 * k, 0)
        roll, tilt = 0.16 * k * s(t * 9), 0.06 * k
        ropes(0.5 * k, 10 * t)
    elif name == "block":  # se agacha detrás de la máscara y cruza los brazos
        k = min(1.0, t * 2.2)
        arms(-0.20 * k, 0.12 * k, 0.40 * k)
        P.head = E(0.22 * k)
        P.spine = E(0.08 * k)
        P.off = v(0, 0.04 * k, -0.16 * k)
        tilt = 0.05 * k
    elif name == "dodge":
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        P.off = v(0, 0.16 * k, -0.10 * k)
        P.spine = E(-0.10 * k)
        P.foot["l"], P.foot["r"] = v(0, 0.12 * k, 0.08 * k), v(0, 0.18 * k, 0.05 * k)
        roll, tilt = 0.05 * k, -0.10 * k
        ropes(0.35 * k, 7 * t, 0.4 * k)
    elif name == "death":  # la carga lo vence: cae de rodillas y el altar lo aplasta de costado
        k = arc(x, (0, 0), (0.6, 1), (1.7, 1))
        f = arc(x, (0, 0), (0.55, 0), (1.15, 1), (1.27, 0.93), (1.4, 1), (1.7, 1))
        P.off = v(0.06 * f, -0.10 * f, -0.36 * k - 0.12 * f)
        P.hips = E(0.15 * f, 0, 0.35 * f)
        P.spine = E(0.18 * k + 0.25 * f, 0, 0.30 * f)
        P.chest = E(0.12 * k + 0.20 * f, 0.2 * f, 0.20 * f)
        P.head = E(0.35 * k, 0.5 * f, 0.4 * f)
        arms(0.20 * f, 0.14 * f, -0.04 * f)
        P.foot["l"] = v(0.08 * f, 0.16 * k, 0)
        P.foot["r"] = v(-0.04 * f, 0.24 * k, 0)
        roll, tilt = 0.22 * f, 0.10 * f
        ropes(0.2 * (k - f), 8 * x)
    elif name == "spawn":  # el altar asoma primero y él se va levantando debajo del peso
        k = arc(x, (0, 0), (0.5, 0.35), (0.85, 0.45), (1.25, 1), (1.7, 1))
        g = arc(x, (0, 0), (1.0, 0), (1.55, 1), (1.7, 1))
        P.root_off = v(0.012 * s(x * 40) * (1 - k), 0, -2.3 * (1 - k))
        P.spine = E(0.30 * (1 - g))
        P.chest = E(0.18 * (1 - g))
        P.head = E(0.45 * (1 - g))
        arms(0.14 * (1 - g), 0.16 * (1 - g), 0.04 * (1 - g))
        roll = 0.08 * s(x * 11) * (1 - g)
        ropes(0.3 * (1 - g), 8 * x)
    P.local["altar"] = E(tilt, 0, roll)
    for i, (n, _, _) in enumerate(ROPES):
        P.local[n] = E(fore[i], 0, sway[i])
    return P
