"""Mandíbula de turba: cocodrilo-salamandra bajo y ancho. Quijadas enormes, patas abiertas a los costados, branquias
rojas, lomo de turba con raíces y hongos, cola gruesa que barre. Muerde (attack_a) y escupe un abanico (cast)."""
import math

import numpy as np

import pantano_util as U
import sdf
from anims import kf
from pantano_util import E, TAU, v

BONES = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.34, 0.43), (0, 0.12, 0.46)),
    "spine1": ("hips", (0, 0.12, 0.46), (0, -0.10, 0.47)),
    "chest": ("spine1", (0, -0.10, 0.47), (0, -0.36, 0.47)),
    "neck": ("chest", (0, -0.36, 0.47), (0, -0.48, 0.49)),
    "head": ("neck", (0, -0.48, 0.49), (0, -1.14, 0.49)),
    "jaw": ("head", (0, -0.49, 0.40), (0, -1.10, 0.26)),
    "tail1": ("hips", (0, 0.50, 0.42), (0, 0.80, 0.34)),
    "tail2": ("tail1", (0, 0.80, 0.34), (0, 1.08, 0.25)),
    "tail3": ("tail2", (0, 1.08, 0.25), (0, 1.34, 0.17)),
    "tail4": ("tail3", (0, 1.34, 0.17), (0, 1.62, 0.11)),
}
PATAS = {}
for S, x in (("l", 1), ("r", -1)):
    for leg, par, a, b, c_ in (("f", "chest", (0.24, -0.20, 0.42), (0.52, -0.09, 0.37), (0.55, -0.27, 0.085)),
                               ("h", "hips", (0.22, 0.34, 0.40), (0.52, 0.24, 0.39), (0.55, 0.41, 0.085))):
        L = leg + S
        a, b, c_ = (x * a[0], *a[1:]), (x * b[0], *b[1:]), (x * c_[0], *c_[1:])
        BONES[f"upper_{L}"] = (par, a, b)
        BONES[f"lower_{L}"] = (f"upper_{L}", b, c_)
        BONES[f"paw_{L}"] = (f"lower_{L}", c_, (c_[0], c_[1] - 0.14, 0.035))
        PATAS[L] = v(*c_)


def build(cid="mandibula_turba"):
    c = U.nueva(cid, emis=4.5)
    c.bones = BONES
    c.hands = ("paw_fr", "paw_fl")
    c.mouth, c.centre = (0, -1.12, 0.40), (0, -0.05, 0.45)
    H = lambda n: np.array(BONES[n][1], float)
    rng = np.random.default_rng(4)

    b = U.soft(c, "torso", 3100, "piel", voxel=0.008, k=0.05, noise=((0.005, 24, 1), (0.012, 8, 2)))
    b.ell((0, -0.14, 0.46), (0.31, 0.30, 0.20), bone="chest")
    b.ell((0, 0.10, 0.45), (0.33, 0.28, 0.19), bone="spine1")
    b.ell((0, 0.35, 0.43), (0.27, 0.25, 0.18), bone="hips")
    b.cap((0, -0.30, 0.47), (0, -0.50, 0.48), 0.19, 0.17, bone="neck", squash=(1.3, 1, 0.85))
    b.cap((0, -0.30, 0.34), (0, 0.35, 0.32), 0.14, 0.12, bone="spine1", squash=(1.5, 1, 0.7), mat="vientre")
    b.ell((0, -0.42, 0.35), (0.17, 0.14, 0.09), bone="neck", mat="vientre")
    tail = [H("tail1"), H("tail2"), H("tail3"), H("tail4"), np.array(BONES["tail4"][2])]
    b.limb([(0, 0.42, 0.43)] + tail[1:], [0.17, 0.125, 0.092, 0.062, 0.015], ["tail1", "tail2", "tail3", "tail4"],
           squash=(0.85, 1, 1.15), k=0.04)
    for S, x in (("l", 1), ("r", -1)):
        for leg in "fh":
            L = leg + S
            a, m, e = H(f"upper_{L}"), H(f"lower_{L}"), H(f"paw_{L}")
            up = U.part(c, f"brazo_{L}", f"upper_{L}", 260, "piel", 0.007, 0.03, ((0.004, 28, 3),))
            up.cap(a, m, 0.115 if leg == "h" else 0.10, 0.072)
            lo = U.part(c, f"cana_{L}", f"lower_{L}", 220, "piel", 0.0065, 0.02)
            lo.cap(m, e, 0.078, 0.048)
            lo.ell(m, (0.082, 0.082, 0.078))
            pw = U.part(c, f"garra_{L}", f"paw_{L}", 360, "barro", 0.0065, 0.022)
            pw.ell(e + (0, -0.02, -0.035), (0.082, 0.085, 0.046))
            claws = []
            for k in (-1.5, -0.5, 0.5, 1.5):
                q = e + (k * 0.058 + x * 0.015, -0.14 + abs(k) * 0.025, -0.05)
                pw.cap(e + (0, -0.02, -0.035), q, 0.034, 0.022)
                claws.append(U.diente(f"una{L}{k}", q + (0, 0.01, 0.006), q + (k * 0.012, -0.075, -0.028), 0.017, f"paw_{L}", int(k * 2) + 4))
            c.sheet(claws)

    # ---- cabeza: paladar plano y ancho arriba, quijada honda abajo, encías rojas y garganta que brilla
    hd = U.part(c, "craneo", "head", 1500, "piel", 0.0065, 0.035, ((0.004, 30, 4),))
    hd.ell((0, -0.57, 0.52), (0.245, 0.17, 0.125))
    hd.cap((0, -0.62, 0.52), (0, -1.06, 0.49), 0.16, 0.10, squash=(1.35, 1, 0.55))
    hd.ell((0, -1.08, 0.50), (0.125, 0.09, 0.062))
    for x in (-1, 1):
        hd.ell((x * 0.155, -0.61, 0.625), (0.072, 0.082, 0.062))          # órbitas saltonas
        hd.ell((x * 0.158, -0.675, 0.632), (0.040, 0.030, 0.034), sub=True, k=0.008, mat="oscuro")
        hd.ell((x * 0.050, -1.13, 0.548), (0.032, 0.036, 0.022))
        hd.ell((x * 0.050, -1.165, 0.552), (0.012, 0.016, 0.010), sub=True, k=0.003, mat="oscuro")
        hd.cap((x * 0.12, -0.70, 0.595), (x * 0.045, -1.00, 0.548), 0.030, 0.018, mat="barro")
    hd.box((0, -0.86, 0.385), (0.30, 0.38, 0.062), (-3, 0, 0), round_=0.02, sub=True, k=0.012, mat="carne")
    for x in (-1, 1):
        ey = U.part(c, f"ojo_{x}", "head", 80, "acido", 0.0045, 0.002, ())
        ey.ell((x * 0.156, -0.665, 0.632), (0.030, 0.022, 0.026))
        U.part(c, f"pupila_{x}", "head", 40, "oscuro", 0.0035, 0.001, ()).ell((x * 0.158, -0.688, 0.632), (0.007, 0.006, 0.024))
    jw = U.part(c, "quijada", "jaw", 1100, "vientre", 0.0065, 0.03, ((0.004, 30, 5),))
    jw.ell((0, -0.54, 0.375), (0.215, 0.12, 0.085))
    jw.cap((0, -0.58, 0.365), (0, -1.07, 0.285), 0.135, 0.085, squash=(1.38, 1, 0.52))
    jw.ell((0, -1.09, 0.285), (0.105, 0.075, 0.048))
    jw.box((0, -0.86, 0.40), (0.30, 0.36, 0.055), (10, 0, 0), round_=0.02, sub=True, k=0.012, mat="carne")
    tongue = U.part(c, "lengua", "jaw", 220, "carne", 0.0065, 0.02)
    tongue.cap((0, -0.56, 0.385), (0, -0.93, 0.325), 0.075, 0.035, squash=(1.4, 1, 0.4))
    glow = U.part(c, "garganta", "head", 110, "acido", 0.006, 0.01, ((0.01, 22, 9),))
    glow.ell((0, -0.53, 0.425), (0.10, 0.05, 0.035))

    teeth = []
    for x in (-1, 1):
        for i in range(9):
            u = i / 8
            y = -0.66 - 0.48 * u
            w = 0.205 - 0.095 * u
            big = 1.6 if i in (1, 6) else 1.0
            L = (0.075 - 0.02 * u) * big * rng.uniform(0.8, 1.1)
            zs = 0.475 - 0.012 * u
            teeth.append(U.diente(f"ds{x}{i}", (x * w, y, zs + 0.012), (x * w * 1.07, y - 0.008, zs - L), 0.017 * big ** 0.6, "head", i))
            zi = 0.385 - 0.075 * u
            L *= 0.85
            teeth.append(U.diente(f"di{x}{i}", (x * w * 0.9, y - 0.028, zi - 0.012), (x * w * 0.98, y - 0.032, zi + L), 0.015 * big ** 0.6, "jaw", i + 9))
    for i, x in enumerate((-0.07, -0.024, 0.024, 0.07)):
        teeth.append(U.diente(f"df{i}", (x, -1.155, 0.482), (x * 1.1, -1.17, 0.42), 0.015, "head", i + 20))
        teeth.append(U.diente(f"dg{i}", (x * 0.85, -1.135, 0.295), (x * 0.9, -1.15, 0.35), 0.013, "jaw", i + 30))
    c.sheet(teeth)

    # ---- branquias de salamandra: tres penachos rojos a cada lado del cuello
    gills = []
    for x in (-1, 1):
        for i, (y, z, dz) in enumerate(((-0.45, 0.58, 0.20), (-0.40, 0.51, 0.08), (-0.36, 0.43, -0.03))):
            a = v(x * 0.21, y, z)
            tip = a + (x * 0.20, 0.16, dz)
            gills.append(U.raiz(f"branquia{x}{i}", [a - (x * 0.05, 0.02, 0), a + (x * 0.10, 0.05, dz * 0.6), tip], 0.028, 0.006, "neck", "carne", wob=0.006, seed=i))
            for k in range(5):
                p = a + (tip - a) * (0.3 + 0.16 * k)
                gills.append(U.cuelga(f"fleco{x}{i}{k}", p, 0.085 - 0.008 * k, "neck", "carne", 0.016, 0.01, i * 7 + k, n=3))
    c.sheet(gills)

    # ---- lomo de turba: montículo de barro y musgo, raíces que lo cosen, hongos y algas
    peat = U.soft(c, "turba", 900, "barro", voxel=0.008, k=0.05, noise=((0.016, 12, 6), (0.006, 34, 7)))
    for y, z, rx, ry, rz, bone in ((-0.16, 0.63, 0.20, 0.17, 0.085, "chest"), (0.10, 0.635, 0.23, 0.17, 0.10, "spine1"),
                                   (0.34, 0.585, 0.18, 0.16, 0.085, "hips")):
        peat.ell((0, y, z), (rx, ry, rz), bone=bone)
    for x, y, z, r, bone in ((0.09, -0.19, 0.70, 0.085, "chest"), (-0.10, 0.06, 0.725, 0.11, "spine1"), (0.11, 0.18, 0.70, 0.08, "spine1"),
                             (-0.04, 0.36, 0.66, 0.085, "hips")):
        peat.ell((x, y, z), (r, r * 1.1, r * 0.5), bone=bone, mat="musgo", k=0.02)
    for y, z, bone in ((0.62, 0.52, "tail1"), (0.90, 0.43, "tail2")):
        peat.ell((0, y, z - 0.03), (0.075, 0.10, 0.055), bone=bone, mat="musgo")
    roots = []
    for i, (bone, pts, r) in enumerate((
            ("chest", [(-0.29, -0.20, 0.50), (-0.20, -0.14, 0.70), (0.02, -0.10, 0.76), (0.22, -0.20, 0.66), (0.33, -0.16, 0.46)], 0.032),
            ("spine1", [(0.31, 0.02, 0.45), (0.22, 0.10, 0.72), (0.0, 0.14, 0.77), (-0.22, 0.04, 0.68), (-0.34, 0.10, 0.42)], 0.036),
            ("hips", [(-0.26, 0.30, 0.42), (-0.14, 0.36, 0.66), (0.08, 0.40, 0.68), (0.27, 0.32, 0.46)], 0.030),
            ("chest", [(-0.06, -0.24, 0.66), (-0.14, -0.20, 0.88), (-0.24, -0.08, 0.97), (-0.22, 0.04, 0.93)], 0.034),
            ("spine1", [(0.08, 0.06, 0.70), (0.17, 0.12, 0.90), (0.14, 0.24, 1.00), (0.20, 0.34, 0.98)], 0.030),
            ("hips", [(-0.02, 0.34, 0.66), (-0.08, 0.46, 0.82), (-0.02, 0.58, 0.83)], 0.026))):
        roots.append(U.raiz(f"raiz{i}", pts, r, r * 0.35, bone, seed=i))
        if i > 2:
            p = np.array(pts[1], float)
            roots.append(U.raiz(f"rama{i}", [p, p + (0.08, 0.04, 0.09), p + (0.10, 0.09, 0.11)], r * 0.45, 0.004, bone, seed=i + 9))
    c.sheet(roots)
    for i, (x, y, z, r, bone) in enumerate(((0.20, -0.04, 0.70, 0.062, "spine1"), (0.25, 0.07, 0.66, 0.042, "spine1"),
                                            (-0.17, 0.27, 0.66, 0.055, "hips"), (-0.20, -0.18, 0.66, 0.040, "chest"))):
        U.hongo(c, f"hongo{i}", bone, (x * 0.8, y, z - 0.08), (x, y, z + 0.04), r, "ocre", 130)
    weeds = []
    for i in range(26):
        y = rng.uniform(-0.30, 0.46)
        bone = "chest" if y < -0.05 else "spine1" if y < 0.26 else "hips"
        x = rng.choice((-1, 1)) * rng.uniform(0.24, 0.31)
        weeds.append(U.cuelga(f"alga{i}", (x * 0.95, y, rng.uniform(0.52, 0.58)), rng.uniform(0.12, 0.27), bone, "alga", 0.026, seed=i))
    for i, x in enumerate((-0.14, -0.07, 0.05, 0.13)):
        weeds.append(U.cuelga(f"babaq{i}", (x, -0.90 - 0.04 * i, 0.285), 0.11 + 0.02 * (i % 2), "jaw", "baba", 0.009, 0.006, i))
    c.sheet(weeds)
    # pústulas de savia ácida en los flancos y la cola
    for i, (x, y, z, r, bone) in enumerate(((0.30, -0.08, 0.54, 0.030, "chest"), (0.315, 0.14, 0.52, 0.022, "spine1"),
                                            (-0.31, 0.02, 0.53, 0.032, "spine1"), (-0.26, 0.30, 0.52, 0.024, "hips"),
                                            (0.10, 0.70, 0.45, 0.022, "tail1"), (-0.08, 0.95, 0.36, 0.020, "tail2"))):
        U.part(c, f"pustula{i}", bone, 50, "acido", 0.0055, 0.004, ()).ell((x, y, z), (r, r, r * 0.8))
    crest = []
    for i, (y, z, bone) in enumerate(((0.62, 0.53, "tail1"), (0.76, 0.48, "tail1"), (0.92, 0.41, "tail2"), (1.06, 0.36, "tail2"),
                                      (1.20, 0.29, "tail3"), (1.36, 0.23, "tail4"), (1.50, 0.18, "tail4"))):
        crest.append(U.diente(f"cresta{i}", (0, y - 0.02, z - 0.06), (0, y + 0.08, z + 0.08 - 0.006 * i), 0.030, bone, i, "madera"))
    c.sheet(crest)

    # ---- élite: cuernos de quijada vieja y costillas que asoman del lomo
    el = []
    for x in (-1, 1):
        el.append(U.raiz(f"elite:cuerno{x}", [(x * 0.19, -0.55, 0.60), (x * 0.37, -0.45, 0.78), (x * 0.42, -0.55, 0.98)], 0.050, 0.004, "head", "hueso", 6, 0.006, seed=x + 2))
        for i, (y, bone) in enumerate(((-0.18, "chest"), (0.10, "spine1"), (0.34, "hips"))):
            el.append(U.raiz(f"elite:costilla{x}{i}", [(x * 0.20, y, 0.62), (x * 0.36, y + 0.03, 0.86), (x * 0.30, y + 0.12, 1.10 - 0.05 * i)], 0.040, 0.004, bone, "hueso", 5, 0.008, seed=i))
    c.sheet(el)
    U.ajustar(c, 10200)
    c.clips = lambda rig: U.clips(rig, pose, c.ground)
    return c


def _idle(P, t):
    b = math.sin(TAU * t)
    P.m("hips", 0, 0, 0.010 * b)
    P.r("chest", 0.02 * b)
    P.r("neck", 0, 0.06 * math.sin(TAU * t + 1))
    P.r("head", -0.02 * b, 0.10 * math.sin(TAU * t))
    P.r("jaw", 0.05 + 0.08 * b)
    for i, n in enumerate(("tail1", "tail2", "tail3", "tail4")):
        P.r(n, 0, 0.12 * math.sin(TAU * t - 0.8 * i))


def _patas(P, deltas=None, yaws=None):
    for L, rest in PATAS.items():
        d = (deltas or {}).get(L, (0, 0, 0))
        P.ik[f"upper_{L}"] = (f"lower_{L}", f"paw_{L}", rest + v(*d), E((yaws or {}).get(L, 0.0)))


def pose(name, t, x):
    P = U.Pose()
    s = math.sin
    d = {L: v(0, 0, 0) for L in PATAS}
    tails = ("tail1", "tail2", "tail3", "tail4")

    def cola(p=0.0, y=0.0):
        for i, n in enumerate(tails):
            P.r(n, p, y * (1 + 0.15 * i))

    if name == "idle":
        _idle(P, t)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp, lift, duty = (0.22, 0.15, 0.45) if fast else (0.15, 0.10, 0.66)
        for L, ph in (("fl", 0.0), ("hr", 0.05), ("fr", 0.5), ("hl", 0.55)):
            dy, dz = U.bp.step(t + ph, duty, amp, lift)
            d[L] = v(0, dy, dz)
        w = s(TAU * t)
        P.m("hips", 0.035 * w, 0, -0.02 + 0.015 * abs(w) + (0.02 * s(2 * TAU * t) if fast else 0))
        P.r("hips", 0, 0.14 * w)                      # el andar culebrea
        P.r("spine1", 0, -0.14 * w)
        P.r("chest", 0, -0.12 * w)
        P.r("neck", 0, 0.05 * w)
        P.r("head", 0.02, 0.06 * w)
        P.r("jaw", 0.12 + (0.15 if fast else 0))
        for i, n in enumerate(tails):
            P.r(n, 0.04 if fast else 0, (0.30 if fast else 0.22) * s(TAU * t - 0.9 * i - 0.6))
    elif name == "attack_a":  # mordida: echa la cabeza atrás con las fauces abiertas, se lanza y cierra
        a, g = U.golpe(x)
        P.m("hips", 0, 0.13 * a - 0.26 * g, -0.03 * a - 0.02 * g)
        P.r("chest", -0.12 * a + 0.05 * g)
        P.r("neck", -0.22 * a + 0.08 * g, 0.10 * a)
        abre = float(kf(x, (0, 0), (0.55, 0.55), (0.82, 0.68), (0.93, 0.72), (1.0, -0.20), (1.18, -0.20), (1.45, 0)))
        P.r("head", -0.38 * a + 0.06 * g)
        P.r("jaw", abre + max(0, abre) * 0.45)
        P.r("head", 0, 0, 0.16 * s(x * 30) * (1.02 < x < 1.25))
        cola(0.08 * a, 0.14 * a - 0.10 * g)
        d["fr"], d["fl"] = v(0, -0.14 * g, 0.10 * s(math.pi * min(1, max(0, (x - 0.82) / 0.2)))), v(0, -0.08 * g, 0)
    elif name == "cast":  # se hincha, alza la cabeza y escupe en abanico barriendo de lado a lado
        a, g = U.golpe(x)
        P.m("hips", 0, 0.10 * a - 0.10 * g, 0.01 * a - 0.03 * g)
        P.r("hips", 0.02 * a)
        P.r("chest", -0.20 * a + 0.06 * g)
        P.r("neck", -0.18 * a, 0)
        fan = float(kf(x, (0, 0), (0.9, -0.34), (1.0, -0.12), (1.14, 0.34), (1.45, 0)))
        P.r("head", -0.26 * a - 0.06 * g, fan)
        P.r("jaw", float(kf(x, (0, 0.05), (0.5, 0.12), (0.8, 0.35), (0.98, 1.15), (1.18, 1.10), (1.45, 0.05))))
        P.r("neck", 0, fan * 0.4)
        cola(0.10 * a, 0.10 * s(x * 9) * a)
    elif name == "cast_big":  # se para en las patas traseras y descarga el pecho contra el barro
        a, g = U.golpe(x)
        P.m("hips", 0, 0.04 * a - 0.06 * g, 0.04 * a - 0.07 * g)
        P.r("hips", -0.42 * a + 0.05 * g)
        P.r("neck", -0.15 * a)
        P.r("head", -0.20 * a + 0.10 * g)
        P.r("jaw", 0.9 * a + 0.3 * g)
        cola(0.20 * a, 0.0)
        for L, sx in (("fl", 1), ("fr", -1)):
            d[L] = v(sx * 0.04, -0.06 * a - 0.10 * g, 0.42 * a)
    elif name == "attack_b":  # coletazo: el cuerpo se enrosca y la cola barre todo un costado
        a, g = U.golpe(x)
        yaw = float(kf(x, (0, 0), (0.8, 0.55), (0.9, 0.55), (1.06, -1.05), (1.2, -1.0), (1.45, 0)))
        P.r("hips", 0, -yaw * 0.6)
        P.r("chest", 0, yaw * 0.6)
        P.r("head", 0, yaw * 0.25)
        cola(-0.02, yaw * 0.55)
        P.m("hips", 0.06 * a - 0.08 * g, 0, -0.03 * a)
        P.r("jaw", 0.3 * a + 0.4 * g)
    elif name == "attack_c":  # cabezazo de costado
        a, g = U.golpe(x)
        P.m("hips", 0.05 * a - 0.06 * g, 0.06 * a - 0.20 * g, -0.02 * a)
        P.r("neck", -0.10 * a, -0.45 * a + 0.45 * g)
        P.r("head", -0.12 * a, -0.45 * a + 0.55 * g, 0.5 * g)
        P.r("jaw", 0.75 * a + 0.1 * g)
        cola(0, 0.2 * a - 0.2 * g)
    elif name in ("summon", "taunt"):  # alza la cabeza, ruge y golpea el piso con la cola
        k = U.campana(t, 0.25, 0.78)
        P.r("chest", -0.22 * k)
        P.r("neck", -0.24 * k)
        P.r("head", -0.30 * k, 0.16 * s(TAU * 3 * t) * k)
        P.r("jaw", (0.95 + 0.08 * s(t * 70)) * k)
        P.m("hips", 0, 0.05 * k, -0.02 * k)
        cola(0.18 * k * abs(s(TAU * 2 * t)), 0.12 * s(TAU * 2 * t) * k)
    elif name == "hit":
        k = U.pulso(t)
        P.m("hips", 0.03 * k, 0.10 * k, -0.04 * k)
        P.r("chest", -0.08 * k, 0.15 * k)
        P.r("head", -0.25 * k, 0.35 * k, 0.2 * k)
        P.r("jaw", 0.5 * k)
        cola(0.1 * k, -0.2 * k)
    elif name == "stagger":
        k = float(kf(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        P.m("hips", 0.08 * k * s(t * 8), 0.10 * k, -0.11 * k)
        P.r("hips", 0, 0.2 * k * s(t * 6), 0.16 * k * s(t * 9))
        P.r("neck", 0.16 * k, 0.3 * k * s(t * 10))
        P.r("head", 0.15 * k, 0, 0.3 * k * s(t * 13))
        P.r("jaw", 0.45 * k)
        cola(0, 0.3 * k * s(t * 7))
    elif name == "block":  # se aplasta contra el barro y muestra el lomo
        k = min(1.0, t * 2.5)
        P.m("hips", 0, 0.05 * k, -0.17 * k)
        P.r("neck", 0.10 * k)
        P.r("head", 0.04 * k)
        P.r("jaw", -0.20 * k)
        cola(0.02 * k, 0.55 * k)
    elif name == "dodge":
        k = U.pulso(t, 0.45)
        P.m("hips", 0.22 * k, 0.12 * k, 0.12 * k)
        P.r("hips", 0, 0.25 * k, -0.2 * k)
        cola(0.1 * k, -0.4 * k)
        for L in PATAS:
            d[L] = v(0.16 * k, 0.08 * k, 0.14 * k)
    elif name == "death":  # se revuelca panza arriba
        k = float(kf(x, (0, 0), (0.35, 0.15), (1.05, 1), (1.7, 1)))
        j = float(kf(x, (0, 0), (0.3, 1), (0.8, 0), (1.7, 0)))
        P.m("hips", 0.20 * k, 0, 0.12 * j)
        P.r("hips", 0, 0, 2.95 * k)
        P.r("neck", -0.25 * j, 0.25 * k)
        P.r("head", -0.35 * j + 0.1 * k, 0.3 * k)
        P.r("jaw", 0.9 * j + 0.55 * k)
        cola(-0.10 * k, 0.35 * k)
        for L in PATAS:
            sx = 1 if L[1] == "l" else -1
            P.r(f"upper_{L}", 0.2 * k, 0, -sx * 0.55 * k * (1 if L[0] == "f" else 0.7))
            P.r(f"lower_{L}", -0.4 * k if L[0] == "f" else 0.4 * k, 0, -sx * 0.4 * k)
        return P
    elif name == "spawn":  # emerge del barro: primero los ojos, después el envión
        k = float(kf(x, (0, 0), (0.55, 0.35), (0.8, 0.40), (1.3, 1.04), (1.7, 1)))
        g = float(kf(x, (0, 0), (0.9, 0), (1.3, 1), (1.7, 0)))
        _idle(P, 0.0)
        P.m("hips", 0.03 * s(x * 28) * (1 - min(1, k)), 0, -0.95 * (1 - k))
        P.r("chest", -0.28 * (1 - min(1, k)) - 0.10 * g)
        P.r("head", -0.2 * g)
        P.r("jaw", 0.9 * g)
        for L in PATAS:
            d[L] = v(0, 0, -0.95 * max(0, 1 - k * 1.1))
    _patas(P, d)
    return P
