"""Sauce devorador: sauce podrido que camina sobre cuatro raíces. Boca de astillas en el tronco, núcleo de savia verde en
el pecho, brazos de rama con cortinas de hojas. attack_a = barrida de ramaje; cast = hunde los brazos en el barro;
attack_b = se yergue y absorbe savia."""
import math

import numpy as np

import pantano_util as U
import sdf
from anims import kf
from pantano_util import E, TAU, v

NUCLEO = v(0, -0.27, 1.62)
BONES = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.05, 0.78), (0, 0.05, 1.04)),
    "spine": ("hips", (0, 0.05, 1.04), (0, 0.04, 1.40)),
    "chest": ("spine", (0, 0.04, 1.40), (0, 0.03, 1.96)),
    "head": ("chest", (0, 0.03, 1.96), (0, 0.04, 2.36)),
    "jaw": ("spine", (0, -0.10, 1.13), (0, -0.40, 1.02)),
}
BRAZO, PATAS = {}, {}
for S, x in (("l", 1), ("r", -1)):
    pts = [v(x * 0.27, 0.03, 1.82), v(x * 0.70, 0.05, 1.66), v(x * 0.92, -0.14, 1.16), v(x * 0.99, -0.28, 0.80)]
    BRAZO[S] = pts
    BONES[f"brazo_{S}"] = ("chest", tuple(pts[0]), tuple(pts[1]))
    BONES[f"ante_{S}"] = (f"brazo_{S}", tuple(pts[1]), tuple(pts[2]))
    BONES[f"mano_{S}"] = (f"ante_{S}", tuple(pts[2]), tuple(pts[3]))
    BONES[f"cortina_{S}1"] = (f"brazo_{S}", tuple(pts[1]), tuple(pts[1] - (0, 0, 0.5)))
    BONES[f"cortina_{S}2"] = (f"ante_{S}", tuple(pts[2]), tuple(pts[2] - (0, 0, 0.4)))
    for leg, p in (("f", [(0.17, -0.08, 0.80), (0.48, -0.30, 0.66), (0.56, -0.44, 0.15), (0.66, -0.68, 0.025)]),
                   ("b", [(0.17, 0.17, 0.78), (0.45, 0.42, 0.62), (0.52, 0.58, 0.15), (0.60, 0.84, 0.025)])):
        L = leg + S
        q = [v(x * a, b, c_) for a, b, c_ in p]
        PATAS[L] = q
        BONES[f"muslo_{L}"] = ("hips", tuple(q[0]), tuple(q[1]))
        BONES[f"pierna_{L}"] = (f"muslo_{L}", tuple(q[1]), tuple(q[2]))
        BONES[f"pie_{L}"] = (f"pierna_{L}", tuple(q[2]), tuple(q[3]))


def build(cid="sauce_devorador"):
    c = U.nueva(cid, emis=4.5)
    c.bones = BONES
    c.hands = ("mano_r", "mano_l")
    c.mouth, c.centre = (0, -0.45, 1.20), (0, 0, 1.35)
    c.core, c.core_bone, c.light = tuple(NUCLEO), "chest", "9cff3a"
    c.mats.update(
        corteza=dict(c="4e3b29", c2="2a1f14", c2s=9.0, kind="bone", rough=0.92, bump=3.4, hi=0.9, moss=0.55, moss_c="4a5c20"),
        hoja=dict(c="7a8a2a", c2="3a4c18", c2s=13.0, kind="hide", rough=0.7, bump=1.0),
        seca=dict(c="a48a36", c2="6a4a20", c2s=13.0, kind="hide", rough=0.8),
        albura=dict(c="b89a5e", c2="7a5630", c2s=14.0, kind="bone", rough=0.7, bump=2.0),
        nucleo=dict(c="d8ff70", glow=("a8ff30", 1.2)))
    rng = np.random.default_rng(31)
    N = ((0.014, 13, 3), (0.007, 34, 4))

    def raiz_part(name, bone, tris, mat="corteza", voxel=0.009, k=0.025):
        return U.part(c, name, bone, tris, mat, voxel, k, N)

    # ---- tronco: retorcido, con la boca abajo y el pecho ahuecado donde late la savia
    t = U.soft(c, "tronco", 3600, "corteza", bone="chest", voxel=0.0105, k=0.06, blend=0.05, noise=((0.016, 11, 3), (0.008, 30, 4)))
    t.cap((0, 0.06, 0.74), (0, 0.04, 1.05), 0.24, 0.29, bone="hips")
    t.cap((0, 0.05, 1.05), (0, 0.04, 1.42), 0.29, 0.28, bone="spine")
    t.cap((0, 0.05, 1.45), (0, 0.05, 1.92), 0.30, 0.22, bone="chest", squash=(1.12, 0.95, 1))
    t.cap((0, 0.06, 1.90), (0, 0.06, 2.20), 0.21, 0.13, bone="head")
    for i in range(9):                                            # costillas de madera que suben torcidas
        a = TAU * i / 9 + 0.35
        r = 0.27
        if abs(math.sin(a)) < 0.55 and math.cos(a) > 0:
            continue
        p0 = v(r * math.sin(a), 0.05 - r * math.cos(a), 0.80)
        p1 = v(r * 1.06 * math.sin(a + 0.35), 0.05 - r * 1.06 * math.cos(a + 0.35), 1.35)
        p2 = v(r * 0.92 * math.sin(a + 0.55), 0.05 - r * 0.92 * math.cos(a + 0.55), 1.90)
        t.cap(p0, p1, 0.050, 0.045, bone="spine", k=0.025)
        t.cap(p1, p2, 0.045, 0.025, bone="chest", k=0.025)
    for x in (-1, 1):
        t.cap((x * 0.18, 0.04, 1.72), (x * 0.36, 0.03, 1.83), 0.14, 0.10, bone="chest")           # hombros
        t.ell((x * 0.105, -0.205, 1.955), (0.062, 0.070, 0.033), (0, x * 18, 0), sub=True, k=0.015, mat="oscuro", bone="chest")
        t.cap((x * 0.02, -0.215, 1.995), (x * 0.19, -0.165, 2.055), 0.036, 0.028, bone="chest", k=0.02)   # ceño
    t.ell((0, -0.27, 1.20), (0.215, 0.20, 0.135), sub=True, k=0.025, mat="oscuro", bone="spine")     # boca
    t.ell((0, -0.26, 1.62), (0.145, 0.19, 0.175), sub=True, k=0.025, mat="albura", bone="chest")     # hueco del núcleo
    lip = [(0.235 * math.sin(a), -0.235 - 0.02 * math.cos(a), 1.215 + 0.135 * math.cos(a)) for a in np.linspace(-1.75, 1.75, 9)]
    for i in range(8):
        t.cap(lip[i], lip[i + 1], 0.045, 0.045, bone="spine", mat="corteza", k=0.02)
    core = U.part(c, "nucleo", "chest", 420, "nucleo", 0.0085, 0.02, ((0.016, 16, 9),))
    core.ell(NUCLEO + (0, 0.10, 0), (0.095, 0.075, 0.125))
    core.ell(NUCLEO + (0, 0.04, 0.02), (0.055, 0.045, 0.07))
    veins = []
    for i, (a, b) in enumerate((((-0.13, -0.22, 1.74), (0.02, -0.29, 1.52)), ((0.13, -0.23, 1.70), (0.05, -0.27, 1.46)),
                                ((-0.12, -0.24, 1.53), (-0.03, -0.26, 1.46)), ((0.02, -0.21, 1.79), (0.10, -0.24, 1.66)))):
        a, b = v(*a), v(*b)
        veins.append(U.raiz(f"vena{i}", [a, (a + b) / 2 + (0, -0.02, 0), b], 0.022, 0.012, "chest", "albura", 4, 0.008, 3, i))
    for i, p in enumerate((((0.0, -0.31, 1.45), (0.03, -0.34, 1.33)), ((-0.20, -0.25, 1.62), (-0.29, -0.22, 1.42)), ((0.17, -0.23, 1.79), (0.26, -0.18, 1.90)))):
        veins.append(U.raiz(f"savia{i}", [p[0], p[1]], 0.010, 0.006, "chest", "acido", 4, 0.006, 4, i))
    c.sheet(veins)
    for x in (-1, 1):
        U.part(c, f"ojo{x}", "chest", 90, "acido", 0.006, 0.002, ()).ell((x * 0.102, -0.185, 1.953), (0.040, 0.028, 0.016), (0, x * 18, 0))
    U.part(c, "gaznate", "spine", 120, "acido", 0.008, 0.008, ((0.012, 18, 2),)).ell((0, -0.11, 1.20), (0.085, 0.045, 0.040))
    jw = raiz_part("quijada", "jaw", 800, voxel=0.008)
    path = [(-0.23, -0.14, 1.17), (-0.17, -0.31, 1.07), (0, -0.38, 1.035), (0.17, -0.31, 1.07), (0.23, -0.14, 1.17)]
    jw.limb(path, [0.055, 0.060, 0.068, 0.060, 0.055])
    jw.ell((0, -0.22, 1.055), (0.17, 0.13, 0.045), mat="albura")
    jw.cap((0.03, -0.38, 1.02), (0.07, -0.43, 0.90), 0.035, 0.004)
    teeth = []
    for i in range(9):
        a = -1.45 + 2.9 * i / 8
        top = v(0.205 * math.sin(a), -0.27 - 0.018 * math.cos(a), 1.215 + 0.125 * math.cos(a))
        L = (0.11 if i in (2, 6) else 0.065) * rng.uniform(0.8, 1.15)
        teeth.append(U.diente(f"ds{i}", top + (0, 0.02, 0.012), top + (-0.02 * math.sin(a), -0.045, -L), 0.024, "spine", i, "albura"))
        u = (i + 0.5) / 9.5
        k = min(int(u * 4), 3)
        low = v(*path[k]) + (v(*path[k + 1]) - v(*path[k])) * (u * 4 - k) + (0, -0.02, 0.040)
        teeth.append(U.diente(f"di{i}", low - (0, 0, 0.012), low + (0, -0.02, (0.12 if i in (1, 7) else 0.065) * rng.uniform(0.8, 1.1)), 0.022, "jaw", i + 9, "albura"))
    c.sheet(teeth)

    # ---- copa: ramas que nacen del tope y sueltan los cortinados
    ramas, hojas = [], []
    COPA = [[(0.05, 0.08, 2.14), (0.30, 0.10, 2.38), (0.54, 0.02, 2.36)], [(-0.05, 0.08, 2.14), (-0.28, 0.14, 2.42), (-0.55, 0.10, 2.34)],
            [(0.02, 0.12, 2.10), (0.16, 0.36, 2.34), (0.30, 0.52, 2.22)], [(-0.02, 0.12, 2.10), (-0.18, 0.38, 2.40), (-0.26, 0.58, 2.24)],
            [(0.0, 0.06, 2.18), (0.05, 0.10, 2.50), (-0.08, 0.20, 2.62)], [(0.06, 0.02, 2.14), (0.20, -0.16, 2.34), (0.38, -0.24, 2.30)],
            [(-0.05, 0.02, 2.16), (-0.20, -0.14, 2.40), (-0.34, -0.26, 2.32)]]

    def cortina(top, length, bone, width=0.030):
        """Vara de sauce con hojas angostas a los dos lados."""
        top = np.array(top, float)
        ph = rng.uniform(0, TAU)
        pts = [top + (0.030 * math.sin(ph + i * 1.3) * (i > 0), 0.030 * math.cos(ph + i * 0.9) * (i > 0), -length * i / 4) for i in range(5)]
        hojas.append(sdf.tube(f"vara{len(hojas)}", pts, list(np.linspace(0.008, 0.003, 5)), bone, "madera", seg=3))
        n = max(4, int(length / 0.085))
        mat = "seca" if rng.random() < 0.22 else "hoja"
        V, F, edge = [], [], []
        for j in range(n):
            u = (j + 0.6) / n * 0.999
            i = min(int(u * 4), 3)
            p = pts[i] + (pts[i + 1] - pts[i]) * (u * 4 - i)
            a = ph + j * 2.4
            side = v(math.cos(a), math.sin(a), 0)
            perp = v(-side[1], side[0], 0)
            tip = p + side * width * 1.5 - (0, 0, 0.11 * rng.uniform(0.7, 1.25))
            mid = (p + tip) / 2 + side * 0.008
            k = len(V)
            V += [p, mid + perp * width * 0.5, tip, mid - perp * width * 0.5]
            F.append((k, k + 1, k + 2, k + 3))
            edge += [0.2] * 4
        hojas.append(sdf.Sheet(f"hojas{len(hojas)}", V, F, [{bone: 1.0}] * len(V), mat, smooth_=False, edge=edge))

    for i, path in enumerate(COPA):
        ramas.append(U.raiz(f"copa{i}", path, 0.085, 0.018, "head", "madera", 6, 0.018, 4, i))
        P_ = [v(*p) for p in path]
        front = i >= 5
        for j in range(5):
            u = 0.35 + 0.16 * j
            k = min(int(u * 2), 1)
            p = P_[k] + (P_[k + 1] - P_[k]) * min(1, u * 2 - k)
            p = p + (rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05), 0)
            L = rng.uniform(0.18, 0.34) if front else rng.uniform(0.45, 0.95)
            if i != 4:
                cortina(p, L, "head")
            elif j > 1:
                cortina(p, 0.30, "head")

    # ---- brazos de rama, con su cortinado propio (hueso aparte para que cuelgue siempre)
    for S, x in (("l", 1), ("r", -1)):
        a, e, w, h = BRAZO[S]
        br = raiz_part(f"rama_{S}", f"brazo_{S}", 720)
        br.limb([a - (x * 0.04, 0, 0), (a + e) / 2 + (0, 0.03, 0.05), e], [0.105, 0.072, 0.078])
        br.cap((a + e) / 2 + (0, 0.02, 0.06), (a + e) / 2 + (x * 0.08, 0.10, 0.26), 0.038, 0.006)
        br.ell(e, (0.085, 0.085, 0.085), mat="albura", k=0.02)
        an = raiz_part(f"antebrazo_{S}", f"ante_{S}", 620, voxel=0.0085)
        an.limb([e, (e + w) / 2 + (x * 0.05, 0.02, 0), w], [0.072, 0.058, 0.072])
        an.cap((e + w) / 2 + (x * 0.04, 0, 0), (e + w) / 2 + (x * 0.22, 0.05, 0.08), 0.028, 0.004)
        mn = raiz_part(f"mano_{S}", f"mano_{S}", 560, voxel=0.0075, k=0.015)
        mn.ell(w, (0.085, 0.078, 0.078))
        claws = []
        for i, (dx, dy) in enumerate(((-0.10, -0.06), (-0.03, -0.13), (0.07, -0.11), (0.12, 0.00), (-0.07, 0.07))):
            d = v(x * dx, dy, -0.20)
            mn.limb([w, w + d * 0.55 + (x * dx * 0.4, dy * 0.4, 0.02), h + (x * dx * 1.5, dy * 1.3, -0.03)], [0.040, 0.026, 0.006])
        for i in range(9):
            u = 0.10 + 0.10 * i
            p = a + (e - a) * u + (0, rng.uniform(-0.06, 0.08), -0.02)
            cortina(p, rng.uniform(0.34, 0.66), f"cortina_{S}1" if u > 0.45 else f"brazo_{S}")
        for i in range(5):
            u = 0.05 + 0.2 * i
            p = e + (w - e) * u + (x * 0.02, 0.05, -0.01)
            cortina(p, rng.uniform(0.24, 0.45), f"cortina_{S}2" if u < 0.3 else f"ante_{S}")
    c.sheet(ramas, hojas)

    # ---- cuatro patas de raíz, con raicillas
    fine = []
    for L, (hp, kn, an, tip) in PATAS.items():
        x = 1 if L[1] == "l" else -1
        mu = raiz_part(f"muslo_{L}", f"muslo_{L}", 420)
        mu.limb([hp, (hp + kn) / 2 + (x * 0.02, 0, 0.05), kn], [0.14, 0.095, 0.082])
        pi = raiz_part(f"pierna_{L}", f"pierna_{L}", 420)
        pi.ell(kn, (0.095, 0.095, 0.095))
        pi.limb([kn, (kn + an) / 2 + (x * 0.04, 0, 0), an], [0.082, 0.060, 0.058])
        pi.cap(kn, kn + (x * 0.10, 0, 0.12), 0.035, 0.004)
        pie = raiz_part(f"pie_{L}", f"pie_{L}", 340, voxel=0.008)
        pie.ell(an, (0.065, 0.065, 0.065))
        fwd = tip - an
        fwd[2] = 0
        side = v(-fwd[1], fwd[0], 0) / np.linalg.norm(fwd)
        for k in (-1, 0, 1):
            e = tip + side * k * 0.14 + (0, 0, 0.005) - fwd * 0.12 * abs(k)
            pie.limb([an, (an + e) / 2 + (0, 0, 0.045), e], [0.055, 0.034, 0.010])
        for i in range(3):
            p = kn + (an - kn) * (0.25 + 0.25 * i)
            fine.append(U.raiz(f"raicilla{L}{i}", [p, p + (x * 0.06, rng.uniform(-0.05, 0.05), -0.06), p + (x * 0.07, rng.uniform(-0.08, 0.08), -0.17)],
                               0.016, 0.003, f"pierna_{L}", "madera", 3, 0.01, 3, i))
    c.sheet(fine)
    for i, (x, y, z, r, bone) in enumerate(((0.33, 0.06, 1.33, 0.10, "spine"), (0.34, 0.14, 1.19, 0.070, "spine"), (-0.31, 0.16, 1.58, 0.085, "chest"))):
        U.hongo(c, f"hongo{i}", bone, (x * 0.72, y, z - 0.05), (x * 1.08, y, z + 0.02), r, "ocre", 160, (0, x * 30, 0))

    # ---- élite: corona de astillas y colmillos de tocón en los hombros
    el = []
    for i in range(7):
        a = -1.4 + 2.8 * i / 6
        base = v(0.16 * math.sin(a), 0.02 - 0.06 * math.cos(a), 2.17)
        el.append(U.diente(f"elite:astilla{i}", base, base + (0.30 * math.sin(a), -0.06, 0.40 + 0.10 * math.cos(a * 3)), 0.055, "head", i, "albura"))
    for x in (-1, 1):
        for i in range(3):
            a = v(x * (0.34 + 0.12 * i), 0.02, 1.86 - 0.05 * i)
            el.append(U.diente(f"elite:tocon{x}{i}", a, a + (x * 0.10, -0.08 + 0.10 * i, 0.36 - 0.05 * i), 0.065, "chest" if i == 0 else f"brazo_{'l' if x > 0 else 'r'}", i, "albura"))
    c.sheet(el)
    U.ajustar(c, 12600)
    c.clips = lambda rig: U.clips(rig, pose, c.ground)
    return c


def pose(name, t, x):
    P = U.Pose()
    s = math.sin
    ph = TAU * t
    tgt = {L: v(0, 0, 0) for L in PATAS}
    arm = {S: [0.0, 0.0, 0.0, 0.0] for S in "lr"}    # sube, frente, codo (cierra hacia adelante), mano
    lean, giro, boca, cabeza, cabeza_y = 0.0, 0.0, 0.05, 0.0, 0.0
    vaiven, vaiven_r = 0.0, 0.0                       # cortinados
    hunde = 0.0                                       # brazos al barro (IK)

    def both(sube=0.0, frente=0.0, codo=0.0, mano=0.0):
        for S in "lr":
            a = arm[S]
            a[0] += sube
            a[1] += frente
            a[2] += codo
            a[3] += mano

    if name == "idle":
        b = s(ph)
        P.m("hips", 0.02 * s(ph + 1), 0, 0.018 * b)
        lean = 0.025 * b
        giro = 0.05 * s(ph + 2)
        boca = 0.08 + 0.06 * b
        cabeza_y = 0.06 * s(ph - 1)
        arm["l"][0] += 0.06 * s(ph - 0.8)
        arm["r"][0] += 0.06 * s(ph - 2.2)
        arm["l"][1] += 0.05 * s(ph)
        arm["r"][1] += -0.04 * s(ph + 1)
        vaiven, vaiven_r = 0.07 * s(ph - 1.5), 0.04 * s(ph * 2)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp, lift, duty = (0.27, 0.22, 0.58) if fast else (0.20, 0.17, 0.70)
        for L, off in (("fl", 0.0), ("br", 0.25 if not fast else 0.05), ("fr", 0.5), ("bl", 0.75 if not fast else 0.55)):
            dy, dz = U.bp.step(t + off, duty, amp, lift)
            tgt[L] = v(0, dy, dz)
        P.m("hips", 0.07 * s(ph), 0, -0.03 + 0.04 * abs(s(ph)))
        P.r("hips", 0, 0.08 * s(ph), 0.07 * s(ph))
        lean = 0.20 if fast else 0.09
        giro = -0.12 * s(ph)
        boca = 0.20 if fast else 0.10
        for S, off in (("l", 0.0), ("r", math.pi)):
            arm[S][1] += (0.30 if fast else 0.20) * s(ph + off)
            arm[S][0] += 0.20 if fast else 0.05
        vaiven = (0.34 if fast else 0.20) + 0.10 * s(ph * 2)
        vaiven_r = 0.10 * s(ph)
    elif name == "attack_a":  # barrida: carga el brazo derecho atrás y barre todo el frente
        a, g = U.golpe(x)
        giro = float(kf(x, (0, 0), (0.6, -0.75), (0.86, -0.92), (1.05, 0.78), (1.2, 0.82), (1.45, 0)))
        arm["r"] = [0.62 * a + 0.20 * g, -0.45 * a + 1.20 * g, 0.55 * g, 0.3 * g]
        arm["l"] = [0.25 * a + 0.15 * g, 0.45 * a - 0.70 * g, 0.2 * a, 0.0]
        lean = -0.12 * a + 0.30 * g
        P.m("hips", 0, 0.08 * a - 0.14 * g, -0.03 * a - 0.10 * g)
        boca = 0.1 + 0.6 * a + 0.3 * g
        cabeza_y = -giro * 0.3
        vaiven = -0.25 * a + 0.3 * g
        vaiven_r = float(kf(x, (0, 0), (0.8, 0.25), (1.05, -0.45), (1.45, 0)))
    elif name in ("cast", "cast_big"):  # se agacha y hunde las raíces de los brazos en el barro
        a, g = U.golpe(x)
        hunde = float(kf(x, (0, 0), (0.86, 0), (1.02, 1), (1.22, 1), (1.45, 0)))
        big = 1.0 if name == "cast_big" else 0.8
        both(sube=0.95 * a * big, frente=0.35 * a, codo=-0.3 * a)
        lean = -0.24 * a + 0.55 * hunde
        P.m("hips", 0, 0.05 * a - 0.10 * hunde, 0.05 * a - 0.20 * hunde)
        boca = 0.1 + 0.5 * a + 0.5 * hunde
        cabeza = -0.2 * a + 0.15 * hunde
        vaiven = 0.2 * a - 0.2 * hunde
    elif name == "attack_b":  # se yergue entero, alza las ramas y chupa savia
        k = float(kf(x, (0, 0), (0.8, 1), (1.0, 1.12), (1.2, 1.0), (1.45, 0)))
        temblor = s(x * 40) * float(kf(x, (0, 0), (0.9, 0), (1.05, 1), (1.3, 0), (1.45, 0)))
        P.m("hips", 0, 0.03 * k, 0.11 * k)
        lean = -0.22 * k
        both(sube=1.05 * k, frente=0.25 * k, codo=0.35 * k, mano=0.4 * k)
        cabeza = -0.28 * k
        boca = 0.1 + 0.75 * k + 0.1 * temblor
        giro = 0.03 * temblor
        vaiven = 0.12 * temblor
        for L in PATAS:
            sx, fy = (1 if L[1] == "l" else -1), (-1 if L[0] == "f" else 1)
            tgt[L] = v(-sx * 0.05 * min(1, k), -fy * 0.06 * min(1, k), 0)
    elif name == "attack_c":  # doble latigazo de arriba hacia abajo
        a, g = U.golpe(x)
        both(sube=1.15 * a - 0.15 * g, frente=0.2 * a + 1.05 * g, codo=0.4 * g)
        lean = -0.2 * a + 0.34 * g
        P.m("hips", 0, 0.06 * a - 0.14 * g, -0.10 * g)
        boca = 0.1 + 0.5 * a
        vaiven = -0.2 * g
    elif name in ("summon", "taunt"):
        k = U.campana(t, 0.25, 0.8)
        both(sube=0.75 * k, frente=0.35 * k, codo=0.3 * k)
        for S, off in (("l", 0.0), ("r", math.pi)):
            arm[S][0] += 0.18 * k * s(ph * 3 + off)
        lean = -0.16 * k
        giro = 0.16 * k * s(ph * 3)
        boca = 0.1 + (0.85 + 0.1 * s(t * 60)) * k
        cabeza = -0.2 * k
        vaiven_r = 0.3 * k * s(ph * 4)
    elif name == "hit":
        k = U.pulso(t)
        P.m("hips", 0, 0.09 * k, -0.03 * k)
        lean = -0.18 * k
        giro = 0.20 * k
        both(sube=0.35 * k, frente=-0.2 * k)
        cabeza, boca = -0.15 * k, 0.1 + 0.5 * k
        vaiven = -0.35 * k
    elif name == "stagger":
        k = float(kf(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        P.m("hips", 0.10 * k * s(t * 7), 0.10 * k, -0.18 * k)
        P.r("hips", 0, 0.1 * k * s(t * 5), 0.14 * k * s(t * 8))
        lean = 0.22 * k
        both(sube=-0.15 * k, frente=0.25 * k)
        cabeza, boca = 0.2 * k, 0.1 + 0.4 * k
        vaiven_r = 0.35 * k * s(t * 9)
    elif name == "block":  # cierra las ramas delante del núcleo
        k = min(1.0, t * 1.9)
        arm["l"] = [0.10 * k, 0.95 * k, 1.30 * k, 0.2 * k]
        arm["r"] = [0.30 * k, 1.05 * k, 1.25 * k, 0.2 * k]
        lean = 0.10 * k
        P.m("hips", 0, 0.02 * k, -0.12 * k)
        cabeza = 0.15 * k
        vaiven = 0.0
    elif name == "dodge":
        k = U.pulso(t, 0.45)
        P.m("hips", 0.12 * k, 0.18 * k, 0.06 * k)
        lean = -0.2 * k
        both(sube=0.3 * k, frente=0.2 * k)
        for L in PATAS:
            tgt[L] = v(0.06 * k, 0.10 * k, 0.10 * k)
        vaiven = -0.3 * k
    elif name == "death":  # las raíces ceden y el tronco cae de boca
        k = float(kf(x, (0, 0), (0.6, 1), (1.7, 1)))
        f = float(kf(x, (0, 0), (0.5, 0), (1.3, 1), (1.42, 0.95), (1.55, 1), (1.7, 1)))
        P.m("hips", 0.05 * f, -0.25 * f, -0.30 * k - 0.20 * f)
        P.r("hips", 0.55 * f, 0.1 * f, 0.12 * f)
        lean = -0.15 * k * (1 - f) + 0.80 * f
        both(sube=0.3 * k + 0.45 * f, frente=0.9 * f, codo=0.3 * f)
        cabeza = -0.3 * k + 0.55 * f
        boca = 0.1 + 0.8 * k
        vaiven = 0.4 * f
        for L in PATAS:
            sx, fy = (1 if L[1] == "l" else -1), (-1 if L[0] == "f" else 1)
            P.r(f"muslo_{L}", -0.55 * f if fy > 0 else -0.3 * f, 0, -sx * 0.45 * k)
            P.r(f"pierna_{L}", 0.2 * f * fy, 0, sx * 0.25 * f)
    elif name == "spawn":  # crece desde el barro: primero la copa, después se abre
        k = float(kf(x, (0, 0), (0.5, 0.30), (0.75, 0.36), (1.35, 1.03), (1.7, 1)))
        g = float(kf(x, (0, 0), (1.0, 0), (1.35, 1), (1.7, 0)))
        h = 1 - float(kf(x, (0, 0), (0.7, 0), (1.45, 1), (1.7, 1)))
        base = pose("idle", 0.0, 0.0)
        P.rot, P.off = base.rot, base.off
        P.m("root", 0.02 * s(x * 25) * (1 - min(1, k)), 0, -2.6 * (1 - k))
        both(sube=0.9 * h + 0.45 * g, frente=0.5 * h, codo=0.4 * h)
        boca = 0.08 + 0.85 * g
        cabeza = -0.2 * g
        lean = 0.15 * h - 0.1 * g
        vaiven = -0.3 * h * min(1, k)
        for L in PATAS:
            tgt[L] = v(0, 0, -2.6 * max(0, 1 - k))

    P.r("spine", lean * 0.55, giro * 0.45)
    P.r("chest", lean * 0.45, giro * 0.55)
    P.r("head", cabeza, cabeza_y)
    P.r("jaw", boca * 0.6)
    for S, sx in (("l", 1), ("r", -1)):
        sube, frente, codo, mano = arm[S]
        br = U.Rz(-sx * frente) @ U.Ry(-sx * sube)
        an = U.Rz(-sx * codo)
        P.rot[f"brazo_{S}"] = br
        P.rot[f"ante_{S}"] = an
        P.r(f"mano_{S}", mano * 0.5, -sx * mano * 0.3)
        sway = E(vaiven, 0, vaiven_r * sx)
        # el cortinado compensa el giro de la rama: cuelga siempre hacia abajo
        P.rot[f"cortina_{S}1"] = br.T @ sway
        P.rot[f"cortina_{S}2"] = (br @ an).T @ sway
        if hunde > 0:
            rest = BRAZO[S][2]
            goal = v(sx * 0.62, -0.92, 0.20)
            P.ik[f"brazo_{S}"] = (f"ante_{S}", f"mano_{S}", rest + (goal - rest) * hunde, E(-0.5 * hunde))
            P.rot[f"cortina_{S}1"] = sway
            P.rot[f"cortina_{S}2"] = sway
    if name != "death":
        for L, pts in PATAS.items():
            P.ik[f"muslo_{L}"] = (f"pierna_{L}", f"pie_{L}", pts[2] + tgt[L], np.eye(3))
    return P
