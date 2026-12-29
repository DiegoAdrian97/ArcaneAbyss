"""Espectro: sin piernas, flota. Torso que se deshilacha en jirones, brazos larguísimos, rostro velado y una corona de
manos. Variantes hielo, pantano, vacío (le falta un brazo), Vigilia lunar (medialuna) y El Campanero (campanas) y
piezas de élite (un segundo par de brazos)."""
import math

import numpy as np

import bipedo as bp
import core
import sdf
from bipedo import E, arc, v

J = dict(root=(0, 0, 0), hips=(0, 0.03, 1.00), spine=(0, 0.04, 1.15), chest=(0, 0.02, 1.35), head=(0, -0.08, 1.66))
for s, x in (("l", 1), ("r", -1)):
    J.update({f"upperarm.{s}": (x * 0.22, 0.01, 1.56), f"lowerarm.{s}": (x * 0.78, 0.08, 1.85), f"hand.{s}": (x * 1.16, -0.06, 1.13),
              f"handslot.{s}": (x * 1.21, -0.09, 1.04),
              # piernas sin malla: el esqueleto las necesita, el espectro no las tiene
              f"upperleg.{s}": (x * 0.09, 0.02, 0.95), f"lowerleg.{s}": (x * 0.10, -0.03, 0.52),
              f"foot.{s}": (x * 0.10, 0.02, 0.10), f"toes.{s}": (x * 0.10, -0.12, 0.03)})
CHAINS = dict(jf=((0, -0.10, 0.94), (0, -0.11, 0.58), (0, -0.08, 0.22)), jb=((0, 0.13, 0.94), (0, 0.24, 0.60), (0, 0.40, 0.30)),
              jl=((0.14, 0.02, 0.92), (0.19, 0.06, 0.58), (0.17, 0.14, 0.26)), jr=((-0.14, 0.02, 0.92), (-0.19, 0.06, 0.58), (-0.17, 0.14, 0.26)))
CROWN = np.array((0, 0.05, 1.95))
EXTRA = {"corona": ("head", tuple(CROWN), (0, 0.05, 2.11))}
for n, (a, b, c_) in CHAINS.items():
    EXTRA[n + "1"] = ("hips", a, b)
    EXTRA[n + "2"] = (n + "1", b, c_)
for s, x in (("l", 1), ("r", -1)):
    EXTRA[f"sobra_{s}1"] = ("chest", (x * 0.09, 0.12, 1.52), (x * 0.42, 0.30, 1.86))
    EXTRA[f"sobra_{s}2"] = (f"sobra_{s}1", (x * 0.42, 0.30, 1.86), (x * 0.56, 0.12, 2.16))


def build(cid="espectro_velado"):
    c = core.Creature(cid, tex=1024, emis=3.2)
    c.propio, c.outward = True, True
    c.normal_tex = 512
    c.veil = 0.76
    c.bones = bp.bones(J, EXTRA)
    c.mouth, c.centre = (0, -0.34, 1.62), (0, 0, 1.3)
    H = {k: np.array(x, float) for k, x in J.items()}

    def mats(cloth, cloth2, flesh, flesh2, glow):
        return dict(
            veil=dict(c=cloth, c2=cloth2, kind="cloth", rough=0.92, cav=0.55, hi=0.8, burn_hem=0.035, hem_glow=glow),
            hood=dict(c=cloth, c2=cloth2, kind="cloth", rough=0.9, cav=0.6, hi=0.85),
            flesh=dict(c=flesh, c2=flesh2, kind="hide", rough=0.62, hi=0.8, bump=1.4),
            dark=dict(c="0c1016", c2="16202c", kind="stone", rough=0.9, crack_glow=(glow, 8, 0.06, 0.1)),
            core=dict(c=glow, glow=(glow, 1.0)))
    c.mats = mats("7c8f9c", "3c4b5e", "9aa6a8", "4e5b64", "63d8e8")
    c.mats.update(
        claw=dict(c="1a1f26", kind="bone", rough=0.35, hi=0.9),
        silver=dict(c="8b949c", kind="metal", rough=0.35, metal=0.9, rust="2a3a40"),
        ice=dict(c="bfe6f2", c2="5d9cc4", c2s=9.0, rough=0.16, hi=1.0, cav=0.5, bump=0.6, crack_glow=("7fe8ff", 7.0, 0.05, 0.0)),
        fungus=dict(c="b9a23a", c2="6b7a1e", c2s=14.0, rough=0.55, hi=0.9, bump=1.5),
        gill=dict(c="b8ff5a", glow=("a8f040", 0.85)),
        root=dict(c="3a2c1e", c2="4b5433", kind="bone", rough=0.95, bump=2.0),
        mud=dict(c="241d12", c2="3c3a1c", kind="hide", rough=0.18, hi=0.6),
        void=dict(c="2a1248", c2="140824", c2s=10.0, rough=0.25, hi=1.0, crack_glow=("b45cff", 9.0, 0.09, 0.3)),
        vglow=dict(c="c070ff", glow=("b050ff", 1.0)),
        moon=dict(c="e8ecff", glow=("b8c4ff", 1.0)),
        bronze=dict(c="9a7238", kind="metal", rough=0.4, metal=0.92, rust="2f4a3a", hi=1.0),
        rope=dict(c="5a4a34", c2="2e261a", kind="cloth", rough=0.95))
    c.variantes = dict(
        hielo=dict(mats=mats("b4d0de", "5a7c9c", "c8dce4", "6f8ca4", "7fe8ff"), muestra=["hielo"], tex=704),
        pantano=dict(mats=mats("6a7440", "2e3420", "8a9066", "454a30", "b8ff3a"), muestra=["pantano"], tex=704),
        vacio=dict(mats=mats("40305e", "1a1230", "7a6c9c", "362a52", "c050ff"), muestra=["vacio"], oculta=["quita_brazo"], tex=704),
        nocturno=dict(mats=mats("2a3264", "10142e", "aab2d8", "545c8c", "8a9cff"), muestra=["nocturno"], oculta=["quita_corona"], tex=704),
        campanero=dict(mats=mats("5c4638", "241a18", "a89c8a", "5a4e44", "ffb050"), muestra=["campanero"], oculta=["quita_corona"], tex=704))
    c.apagados = ["hielo", "pantano", "vacio", "nocturno", "campanero", "elite"]
    rng = np.random.default_rng(21)

    def part(name, bone, tris, mat="flesh", voxel=0.006, k=0.012, noise=((0.002, 45, 1),), rigid=True, **kw):
        return c.body(name, voxel, tris, mat, bone=bone, rigid=bone if rigid else None, k=k, noise=noise, **kw)

    # ---- torso: caja hueca y consumida que se afina en un cabo de columna
    t = part("torso", "chest", 1500, k=0.025, voxel=0.0075, rigid=False, noise=((0.004, 22, 3),))
    t.ell((0, 0.02, 1.45), (0.17, 0.115, 0.18))
    t.cap((-0.19, 0.01, 1.55), (0.19, 0.01, 1.55), 0.06)
    t.ell((0, -0.09, 1.40), (0.085, 0.09, 0.13), sub=True, k=0.02, mat="dark")
    t.limb([(0, 0.02, 1.36), (0, 0.04, 1.17), (0, 0.06, 0.99), (0, 0.10, 0.83), (0, 0.17, 0.70)],
           [0.082, 0.052, 0.042, 0.022, 0.004], ["spine", "spine", "hips", "hips"])
    for x in (-1, 1):
        for z, w in ((1.48, 0.125), (1.40, 0.12), (1.32, 0.095)):
            t.limb([(x * w, -0.03, z + 0.02), (x * w * 0.6, -0.12, z), (x * 0.014, -0.13, z - 0.015)], [0.015, 0.012, 0.007], ["chest"])
    heart = part("brasa", "chest", 140, "core", 0.005, 0.004, ((0.008, 30, 4),))
    heart.ell((0, -0.045, 1.40), (0.036, 0.034, 0.055))
    heart.cap((0, -0.045, 1.40), (0, 0.06, 1.44), 0.010, 0.006)

    # ---- cabeza velada: óvalo liso, tres huecos, dos brasas
    hd = part("cabeza", "head", 600, "hood", 0.006, 0.025)
    hd.ell((0, -0.10, 1.79), (0.095, 0.11, 0.14), (8, 0, 0))
    hd.cap((0, -0.02, 1.60), (0, -0.08, 1.72), 0.045, 0.06)
    for x in (-1, 1):
        hd.ell((x * 0.040, -0.21, 1.815), (0.028, 0.040, 0.017), (0, -x * 20, 0), sub=True, k=0.012, mat="dark")
    hd.ell((0, -0.20, 1.715), (0.018, 0.045, 0.048), sub=True, k=0.012, mat="dark")
    ey = part("ojos", "head", 80, "core", 0.003, 0.001, ())
    for x in (-1, 1):
        ey.ell((x * 0.040, -0.190, 1.813), (0.015, 0.009, 0.008))

    # ---- brazos larguísimos y manos de cuatro dedos
    def hand(p, h, d, size=1.0, spread=0.030):
        d = d / np.linalg.norm(d)
        side = np.cross(d, (0, 0, 1.0))
        side /= np.linalg.norm(side)
        down = np.cross(d, side)
        p.ell(h + d * 0.025 * size, (0.033 * size, 0.030 * size, 0.030 * size))
        for i, q in enumerate((-1.5, -0.5, 0.5, 1.5)):
            L = 0.24 * size * (1 - 0.09 * abs(q))
            base = h + d * 0.04 * size + side * q * spread * 0.6 * size
            mid = h + d * (0.04 * size + L * 0.5) + side * q * spread * 1.3 * size
            tip = mid + d * L * 0.45 + down * 0.05 * size
            p.limb([h, base, mid, tip], [0.017 * size, 0.014 * size, 0.011 * size, 0.008 * size], k=0.005)
            p.cap(tip, tip + d * 0.045 * size + down * 0.045 * size, 0.009 * size, 0.001, mat="claw", k=0.003)
        p.limb([h, h + d * 0.06 * size - side * 0.06 * size, h + d * 0.14 * size - side * 0.075 * size + down * 0.03],
               [0.018 * size, 0.012 * size, 0.004], k=0.005)

    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        up = part(f"brazo_{s}", f"upperarm.{s}", 340, voxel=0.006, k=0.015, rigid=False, blend=0.025)
        up.cap(a, e, 0.052, 0.030, bone=f"upperarm.{s}")
        up.ell(e, (0.036, 0.036, 0.036), bone=f"upperarm.{s}")
        pre = "quita_brazo:" if x > 0 else ""          # al del vacío le falta el izquierdo
        fa = part(f"{pre}antebrazo_{s}", f"lowerarm.{s}", 280, voxel=0.005)
        d = (h - e) / np.linalg.norm(h - e)
        fa.cap(e + d * 0.02, h, 0.031, 0.020)
        fa.cap(e + d * 0.03 + (0, 0.02, 0), h - d * 0.03 + (0, 0.012, 0), 0.016, 0.010)
        fa.ell(h, (0.026, 0.024, 0.024))
        mano = part(f"{pre}mano_{s}", f"hand.{s}", 680, voxel=0.0045, k=0.006)
        hand(mano, h, H[f"handslot.{s}"] - h + (0, 0, -0.03))

    # ---- mortaja: velo sobre la cabeza, esclavina en los hombros y jirones
    def ring_sheet(name, rings, weights, mat, nu, nv, arc_=(0, math.tau), ragged=0.3, seed=0, holes=0.0, folds=0.0, veil=True):
        z = np.array([r[0] for r in rings])
        prm = np.array([r[1:] for r in rings])

        def fn(u, k):
            i = k * (len(rings) - 1)
            a = min(int(i), len(rings) - 2)
            f = i - a
            zz = z[a] + (z[a + 1] - z[a]) * f
            rx, ry, cy = prm[a] + (prm[a + 1] - prm[a]) * f
            th = arc_[0] + (arc_[1] - arc_[0]) * u
            w = folds * min(1, k * 1.6) * (math.sin(th * 7 + seed) + 0.5 * math.sin(th * 15 + 2.3))
            return (math.sin(th) * (rx + w), cy - math.cos(th) * (ry + w), zz)
        c.sheet(sdf.cloth(name, fn, nu, nv, weights, mat, ragged=ragged, seed=seed, veil=veil, holes=holes))

    def upper_w(p, u, k):
        h = float(np.clip((p[2] - 1.50) / 0.18, 0, 1))
        return {"head": h, "chest": 1 - h} if 0 < h < 1 else {"head" if h else "chest": 1.0}
    ring_sheet("velo", [(1.945, 0.01, 0.01, -0.07), (1.92, 0.085, 0.095, -0.085), (1.82, 0.125, 0.14, -0.09),
                        (1.68, 0.14, 0.15, -0.07), (1.56, 0.19, 0.17, -0.04), (1.40, 0.14, 0.20, -0.02)],
               upper_w, "veil", 36, 14, ragged=0.35, seed=4, folds=0.008)
    ring_sheet("esclavina", [(1.66, 0.07, 0.07, -0.01), (1.61, 0.25, 0.14, 0.02), (1.50, 0.33, 0.19, 0.03), (1.26, 0.27, 0.22, 0.07)],
               lambda p, u, k: {"chest": 1.0}, "veil", 40, 8, arc_=(0.55, math.tau - 0.55), ragged=0.55, seed=7, holes=0.12, folds=0.02)

    def tatter_w(p, chain):
        z = p[2]
        if z > 1.14:
            return {"chest": 1.0}
        if z > 0.98:
            f = float((z - 0.98) / 0.16)
            return {"chest": f, "spine": 1 - f} if f > 0.5 else {"spine": max(f, 0.05), "hips": 1 - max(f, 0.05)}
        a = float(np.clip((0.94 - z) / 0.28, 0, 1))
        b = float(np.clip((0.62 - z) / 0.26, 0, 1))
        w = {"hips": 1 - a, chain + "1": a * (1 - b), chain + "2": a * b}
        return {n: x for n, x in w.items() if x > 0.001} or {"hips": 1.0}

    def chain_of(th):
        cos = math.cos(th)
        return "jf" if cos > 0.6 else "jb" if cos < -0.6 else "jl" if math.sin(th) > 0 else "jr"

    def strip(name, th, top, bottom, width, mat="veil", r0=0.13, veil=True, seed=0):
        def fn(u, k):
            z = top + (bottom - top) * k
            r = float(np.interp(z, (0.1, 0.45, 0.8, 1.05, 1.45), (0.012, 0.045, 0.12, r0, r0 + 0.02)))
            trail = max(0.0, 0.95 - z) ** 2 * 0.55
            a = th + (u - 0.5) * width * (1 - 0.85 * k) / max(r, 0.07) + 0.22 * math.sin(k * 5 + seed) * k
            return (math.sin(a) * r, 0.03 + trail - math.cos(a) * r * 0.85, z)
        c.sheet(sdf.cloth(name, fn, 4, 12, lambda p, u, k: tatter_w(p, chain_of(th)), mat, ragged=0.45, seed=seed, veil=veil, holes=0.08))

    for i in range(16):
        th = math.tau * (i + 0.5) / 16
        back = -math.cos(th)
        strip(f"jiron{i}", th, 1.20 + 0.18 * max(0, back), max(0.10, 0.52 - 0.30 * back - 0.2 * rng.random()), 0.14, seed=i)
    for i in range(7):                                   # capa interior corta: tapa el hueco del vientre
        th = math.tau * i / 7 + 0.2
        strip(f"interior{i}", th, 1.10, 0.66 - 0.12 * rng.random(), 0.15, "hood", 0.095, False, 40 + i)
    cords = []
    for i, (chain, x) in enumerate((("jf", 0.03), ("jb", -0.02), ("jb", 0.07), ("jl", 0.10), ("jr", -0.10))):
        pts = [np.array(CHAINS[chain][j]) * (1 - 0.3 * j, 1, 1) + (x * (1 - j * 0.4), 0, (0.10, 0, -0.10 - 0.02 * i)[j]) for j in range(3)]
        cords.append(sdf.tube(f"cabo{i}", pts, [0.030, 0.018, 0.002], [chain + "1", chain + "1", chain + "2"], "hood", seg=5))
    c.sheet(cords)
    for s, x in (("l", 1), ("r", -1)):                     # jirones que cuelgan de los antebrazos
        a, e, h = H[f"upperarm.{s}"], H[f"lowerarm.{s}"], H[f"hand.{s}"]
        for tag, p0, p1, bone, drop in (("h", a, e, f"upperarm.{s}", 0.24), ("a", e, h, f"lowerarm.{s}", 0.46)):
            c.sheet(sdf.cloth(f"manga_{tag}{s}", lambda u, k, p0=p0, p1=p1, drop=drop: p0 + (p1 - p0) * (u * 0.9 + 0.02) +
                              np.array((0, 0.02 + 0.07 * k, -0.02 - drop * k * (0.35 + 0.65 * u) + 0.012 * math.sin(u * 19) * k)),
                              10, 8, lambda p, u, k, bone=bone: {bone: 1.0}, "veil", ragged=0.65, seed=len(tag) + x + 3, veil=True, holes=0.12))

    # ---- corona de manos que flota detrás de la cabeza
    crown = part("quita_corona:manos", "corona", 1350, voxel=0.0045, k=0.004)
    wrists = []
    for i, a in enumerate(np.linspace(-1.85, 1.85, 7)):
        d = np.array((math.sin(a), 0, math.cos(a)))
        base = CROWN + d * 0.41
        hand(crown, base, d + (0, -0.25, 0), 0.68 if i % 2 else 0.82)
        wrists.append(base)
        crown.cap(base, base - d * 0.06, 0.018, 0.004)
    c.sheet(sdf.tube("quita_corona:hilo", [CROWN + (0.41 * math.sin(a), 0, 0.41 * math.cos(a)) for a in np.linspace(-1.95, 1.95, 24)],
                     0.005, "corona", "silver", seg=4))

    # ---- hielo: agujas en hombros, espalda y brazos; carámbanos colgando
    ice = []

    def spikes(tag, bone, base, direction, n, length, r, spread, mat="ice"):
        for _ in range(n):
            d = np.array(direction, float) + rng.uniform(-0.3, 0.3, 3)
            a = np.array(base, float) + rng.uniform(-spread, spread, 3)
            ice.append(sdf.shard(f"{tag}{len(ice)}", a - d * 0.02, a + d / np.linalg.norm(d) * length * rng.uniform(0.55, 1.15),
                                 r * rng.uniform(0.7, 1.2), bone, mat, seg=5, seed=len(ice)))
    for x, s in ((1, "l"), (-1, "r")):
        spikes("hielo:p", "chest", (x * 0.24, 0.03, 1.60), (x * 0.7, 0.3, 1), 7, 0.30, 0.042, 0.05)
        spikes("hielo:p", f"lowerarm.{s}", H[f"lowerarm.{s}"] * 0.6 + H[f"hand.{s}"] * 0.4 + (0, 0.04, -0.03), (0, 0.4, -1), 5, 0.20, 0.024, 0.07)
        spikes("hielo:p", f"hand.{s}", H[f"hand.{s}"], (x * 0.4, -0.3, -1), 3, 0.14, 0.016, 0.03)
    spikes("hielo:p", "chest", (0, 0.20, 1.45), (0, 1, 0.5), 6, 0.26, 0.040, 0.07)
    for n, ch in CHAINS.items():
        spikes("hielo:p", n + "2", ch[1], (0, 0.1, -1), 3, 0.24, 0.026, 0.05)
    c.sheet(ice)

    # ---- pantano: hongos en los hombros y la cabeza, raíces y barro que cuelgan
    for i, (x, y, z, r, bone) in enumerate(((0.26, 0.04, 1.64, 0.10, "chest"), (-0.20, 0.10, 1.66, 0.075, "chest"),
                                            (-0.33, 0.04, 1.55, 0.055, "chest"), (0.09, -0.02, 1.93, 0.062, "head"),
                                            (0.06, 0.22, 1.42, 0.070, "chest"), (-0.62, 0.07, 1.37, 0.045, "lowerarm.r"))):
        cap = part(f"pantano:sombrero{i}", bone, 180, "fungus", 0.0055, 0.008, ((0.005, 34, 3),))
        cap.cap((x * 0.9, y, z - 0.07), (x, y, z + 0.02), r * 0.3, r * 0.22, mat="root")
        cap.ell((x, y, z + 0.035), (r, r * 1.05, r * 0.45), (rng.uniform(-18, 18), x * 60, 0))
        cap.ell((x, y, z + 0.008), (r * 0.8, r * 0.85, r * 0.3), (0, x * 60, 0), sub=True, k=0.004, mat="gill")
    wet = []

    def hang(tag, bone, at, L, mat, r=0.016):
        x, y, z = at
        return sdf.tube(tag, [(x, y, z), (x * 1.05, y, z - L * 0.4), (x * 1.02, y + 0.03, z - L * 0.75), (x * 1.04, y + 0.02, z - L)],
                        [r, r * 0.55, r * 0.35, r * 0.75], bone, mat, seg=4)
    for i, (x, y, z) in enumerate(((0.30, -0.04, 1.54), (-0.28, -0.08, 1.52), (0.18, 0.20, 1.46), (-0.14, 0.22, 1.42),
                                   (0.10, -0.19, 1.62), (-0.11, -0.18, 1.66))):
        wet.append(hang(f"pantano:raiz{i}", "head" if i > 3 else "chest", (x, y, z), 0.30 + 0.25 * rng.random(), "root", 0.013))
    for s in ("l", "r"):
        e, h = H[f"lowerarm.{s}"], H[f"hand.{s}"]
        for i, u in enumerate((0.15, 0.45, 0.75, 1.0)):
            wet.append(hang(f"pantano:barro{s}{i}", f"hand.{s}" if u == 1.0 else f"lowerarm.{s}", e + (h - e) * u, 0.16 + 0.22 * rng.random(), "mud", 0.020))
    for i, (n, ch) in enumerate(CHAINS.items()):
        wet.append(hang(f"pantano:cola{i}", n + "1", np.array(ch[0]) * (1.3, 1.3, 1), 0.60, "root", 0.018))
    c.sheet(wet)

    # ---- vacío: el antebrazo izquierdo flota en pedazos; agujero en el pecho con aro y esquirlas
    e, h = H["lowerarm.l"], H["hand.l"]
    d = (h - e) / np.linalg.norm(h - e)
    fr = part("vacio:ante", "lowerarm.l", 360, voxel=0.005)
    for a, b, off in ((0.10, 0.34, (0.02, -0.03, 0.08)), (0.46, 0.70, (0.06, 0.02, 0.11)), (0.80, 0.96, (0.02, -0.01, 0.04))):
        fr.cap(e + (h - e) * a + off, e + (h - e) * b + off, 0.030, 0.019)
    fm = part("vacio:dedos", "hand.l", 420, voxel=0.0045, k=0.005)
    for k in range(5):
        base = h + d * (0.03 + 0.05 * k) + (rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05), rng.uniform(-0.07, 0.03))
        fm.limb([base, base + d * 0.05, base + d * 0.08 + (0, 0, -0.04)], [0.015, 0.010, 0.002])
    vd = []
    for i in range(18):
        bone, ctr = (("lowerarm.l", e + (h - e) * 0.5 + (0.05, 0, 0.1)), ("chest", (0, -0.17, 1.40)), ("head", (0.04, 0.05, 2.02)))[i % 3]
        a = np.array(ctr) + rng.uniform(-0.15, 0.15, 3)
        q = rng.uniform(-1, 1, 3) + (0, 0, 1.0)
        vd.append(sdf.shard(f"vacio:esq{i}", a, a + q / np.linalg.norm(q) * rng.uniform(0.05, 0.12), 0.020, bone, "void", seed=i))
    vd.append(sdf.tube("vacio:aro", [(0.11 * math.cos(a), -0.155, 1.40 + 0.14 * math.sin(a)) for a in np.linspace(0, math.tau, 19)[:-1]],
                       0.012, "chest", "vglow", seg=4, closed=True))
    c.sheet(vd)

    # ---- Vigilia lunar: medialuna con las puntas arriba, lunas chicas que la siguen
    angs = np.linspace(0.62, math.tau - 0.62, 34)
    moonpts = [CROWN + (0.47 * math.sin(a), 0.04, 0.04 + 0.47 * math.cos(a)) for a in angs]
    moonr = [0.004 + 0.052 * math.sin(math.pi * i / 33) ** 1.3 for i in range(34)]
    c.sheet(sdf.tube("nocturno:luna", moonpts, moonr, "corona", "moon", seg=8))
    for i, (p_, r) in enumerate(((CROWN + (0, 0, 0.50), 0.055), (CROWN + (0.62, 0, 0.12), 0.032), (CROWN + (-0.62, 0, 0.12), 0.032))):
        m = part(f"nocturno:disco{i}", "corona", 110, "moon", 0.005, 0.004, ((0.003, 30, i),))
        m.ell(p_, (r, r * 0.4, r))
    c.sheet(sdf.tube("nocturno:collar", [(0.16 * math.sin(a), -0.02 - 0.16 * math.cos(a), 1.54 - 0.09 * math.cos(a)) for a in np.linspace(0, math.tau, 25)[:-1]],
                     0.009, "chest", "silver", seg=4, closed=True))

    # ---- El Campanero: aro de campanas, la campana grande sin badajo en la mano y la soga al cuello
    def bell(p, top, size):
        x, y, z = top
        p.cap((x, y, z - 0.25 * size), (x, y, z - 0.72 * size), 0.26 * size, 0.40 * size)
        p.ell((x, y, z - 0.28 * size), (0.29 * size, 0.29 * size, 0.24 * size))
        p.torus((x, y, z - 0.90 * size), 0.42 * size, 0.07 * size, k=0.008)
        p.ell((x, y, z - 0.90 * size), (0.33 * size, 0.33 * size, 0.55 * size), sub=True, k=0.006, mat="dark")
        p.torus((x, y, z), 0.10 * size, 0.035 * size, (90, 0, 0), k=0.004)
    cords = [sdf.tube("campanero:aro", [CROWN + (0.45 * math.sin(a), 0, 0.45 * math.cos(a)) for a in np.linspace(-1.95, 1.95, 26)],
                      0.012, "corona", "bronze", seg=5)]
    bells = part("campanero:campanas", "corona", 1500, "bronze", 0.005, 0.006, ((0.001, 40, 2),))
    for i, a in enumerate(np.linspace(-1.85, 1.85, 7)):
        top = CROWN + (0.45 * math.sin(a), 0, 0.45 * math.cos(a) - 0.035)
        cords.append(sdf.tube(f"campanero:cuerda{i}", [top + (0, 0, 0.035), top], 0.006, "corona", "rope", seg=4))
        bell(bells, top, 0.115 if i % 2 else 0.14)
    h = H["hand.r"]
    big = part("campanero:campana", "hand.r", 800, "bronze", 0.006, 0.01, ((0.002, 25, 3),))
    bell(big, h + (-0.04, -0.06, -0.05), 0.30)
    cords.append(sdf.tube("campanero:asa", [h + (-0.01, -0.01, 0.02), h + (-0.04, -0.06, -0.05)], 0.014, "hand.r", "rope", seg=5))
    cords.append(sdf.tube("campanero:soga", [(0.10, -0.02, 1.66), (0.02, -0.19, 1.52), (-0.03, -0.20, 1.30), (0.00, -0.17, 1.12), (0.02, -0.19, 0.92)],
                          [0.016, 0.016, 0.015, 0.014, 0.022], ["chest", "chest", "chest", "spine", "hips"], "rope", seg=5))
    c.sheet(cords)

    # ---- élite: segundo par de brazos que sale de la espalda, y cuernos de velo
    for s, x in (("l", 1), ("r", -1)):
        a, b = np.array(EXTRA[f"sobra_{s}1"][1]), np.array(EXTRA[f"sobra_{s}1"][2])
        tip = np.array(EXTRA[f"sobra_{s}2"][2])
        u = part(f"elite:brazo_{s}", f"sobra_{s}1", 260, voxel=0.005)
        u.cap(a, b, 0.036, 0.022)
        u.ell(b, (0.028, 0.028, 0.028))
        f = part(f"elite:mano_{s}", f"sobra_{s}2", 600, voxel=0.0045, k=0.006)
        f.cap(b, tip, 0.022, 0.016)
        hand(f, tip, tip - b, 0.85)
    horns = part("elite:astas", "head", 300, "claw", 0.0045, 0.008)
    for x in (-1, 1):
        horns.limb([(x * 0.07, -0.08, 1.90), (x * 0.16, -0.05, 2.04), (x * 0.14, -0.10, 2.22)], [0.026, 0.015, 0.002])
        horns.limb([(x * 0.16, -0.05, 2.04), (x * 0.27, -0.03, 2.10)], [0.012, 0.002])

    c.clips = lambda rig: bp.clips(rig, pose, ground=c.ground)
    return c


def pose(name, t, x):
    """Flota: no camina, se desliza inclinado; los jirones quedan atrás y los brazos van a destiempo."""
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    lift, fwd, side, lean = 0.08, 0.0, 0.0, 0.05          # altura, avance (-Y), costado, inclinación
    hands = dict(l=v(0, -0.02, 0), r=v(0, -0.02, 0))
    head = v(-0.02, 0, 0.0)
    chest_yaw = 0.0
    trail, flare, wave = 0.0, 0.0, 0.07                   # jirones: atrás, abiertos, ondeo
    crown, extra, ph = 0.0, 0.0, TAU * t

    def both(dx, dy, dz):
        hands["l"] = hands["l"] + v(dx, dy, dz)
        hands["r"] = hands["r"] + v(-dx, dy, dz)
    if name == "idle":
        lift = 0.08 + 0.045 * s(TAU * t)
        side = 0.02 * s(TAU * t + 1.3)
        hands["l"] = v(0.02 * s(TAU * t), -0.03, 0.05 * s(TAU * t - 0.9))
        hands["r"] = v(-0.02 * s(TAU * t), -0.03, 0.05 * s(TAU * t - 2.1))
        head = v(0.02, 0.10 * s(TAU * t - 0.5), 0.14 * s(TAU * t))
        crown = 0.11 * s(TAU * t + 2)
        extra = 0.2 * s(TAU * t - 1.5)
    elif name in ("walk", "run"):
        fast = name == "run"
        lean = 0.46 if fast else 0.20
        trail = 0.75 if fast else 0.34
        wave = 0.20 if fast else 0.12
        lift = (0.14 if fast else 0.09) + 0.03 * s(TAU * t)
        side = 0.035 * s(TAU * t)
        for k, sx, off in (("l", 1, 0.0), ("r", -1, math.pi)):
            hands[k] = v(sx * (-0.10 if fast else 0.0), (0.28 if fast else 0.06) + 0.10 * s(TAU * t + off), (-0.12 if fast else 0.02) + 0.05 * s(TAU * t + off + 1))
        head = v(-lean * 0.75, 0.05 * s(TAU * t), 0.08 * s(TAU * t))
        crown = 0.08 * s(TAU * t)
        chest_yaw = 0.08 * s(TAU * t)
        extra = 0.3 * s(TAU * t)
    elif name == "attack_a":  # garra: estira el brazo derecho muy atrás y barre de lado a lado
        back = arc(x, (0, 0), (0.55, 0.8), (0.82, 1), (0.9, 1), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.9, 0), (1.0, 1), (1.18, 1.05), (1.45, 0))
        hands["r"] = hands["r"] + back * v(-0.02, 0.45, 0.80) + go * v(1.00, -0.50, 0.12)
        hands["l"] = hands["l"] + back * v(0.0, -0.35, 0.25) + go * v(0.05, 0.30, -0.05)
        chest_yaw = -0.60 * back + 0.55 * go
        lean = 0.05 - 0.20 * back + 0.38 * go
        fwd = -0.10 * back + 0.30 * go
        head = v(-0.05 - 0.15 * go, 0.25 * back - 0.25 * go, 0.25 * back)
        trail, flare, crown, extra = 0.4 * go, 0.3 * back, -0.5 * back + 0.5 * go, back
    elif name in ("attack_b", "attack_c"):  # embate: se enrosca y sale disparado con los dos brazos / doble zarpazo de arriba
        back = arc(x, (0, 0), (0.6, 1), (0.85, 1.05), (1.0, 0), (1.45, 0))
        go = arc(x, (0, 0), (0.86, 0), (1.01, 1), (1.2, 1), (1.45, 0))
        if name == "attack_b":
            both(-0.48 * back - 0.62 * go, -0.18 * back - 0.55 * go, 0.20 * back + 0.42 * go)
            lean = 0.05 - 0.30 * back + 0.55 * go
            fwd = -0.28 * back + 0.55 * go
            lift = 0.08 + 0.12 * back
        else:
            both(-0.18 * back - 0.55 * go, 0.20 * back - 0.45 * go, 0.85 * back - 0.05 * go)
            lean = 0.05 - 0.28 * back + 0.50 * go
            fwd = 0.25 * go
            lift = 0.08 + 0.26 * back - 0.02 * go
        head = v(-0.12 * go + 0.18 * back, 0, 0.0)
        trail, flare, crown, extra = 0.7 * go - 0.2 * back, 0.45 * back, 0.6 * go, back - go
    elif name == "cast":  # junta algo entre las manos sobre el pecho y lo empuja
        k = arc(x, (0, 0), (0.75, 1), (0.9, 1), (1.45, 0))
        go = arc(x, (0, 0), (0.9, 0), (1.01, 1), (1.2, 0.9), (1.45, 0))
        both(-0.92 * k + 0.14 * go, -0.30 * k - 0.30 * go, 0.34 * k + 0.05 * go)
        lean = 0.05 - 0.14 * k + 0.30 * go
        fwd = 0.14 * go
        head = v(0.20 * k - 0.30 * go, 0, 0)
        flare, crown, extra = 0.35 * k, 1.2 * k, k
    elif name == "cast_big":  # lamento: se arquea, abre todo, y suelta el grito
        k = arc(x, (0, 0), (0.75, 1), (0.9, 1), (1.45, 0))
        go = arc(x, (0, 0), (0.88, 0), (1.01, 1), (1.22, 1), (1.45, 0))
        shake = s(x * 55) * go
        both(0.10 * k + 0.06 * go, 0.12 * k - 0.10 * go, 0.72 * k - 0.30 * go)
        lean = 0.05 - 0.38 * k + 0.30 * go
        lift = 0.08 + 0.30 * k - 0.06 * go
        head = v(-0.55 * k + 0.45 * go, 0, 0.08 * shake)
        flare = 0.75 * k + 0.2 * go
        wave = 0.07 + 0.16 * go
        crown, extra = 0.5 * s(x * 9) * k, k
    elif name == "summon":  # alza las manos y la corona gira
        k = arc(t, (0, 0), (0.3, 1), (0.75, 1), (1, 0))
        both(-0.20 * k, -0.10 * k, (0.90 + 0.10 * s(TAU * 3 * t)) * k)
        lean = 0.05 - 0.16 * k
        lift = 0.08 + 0.18 * k
        head = v(-0.35 * k, 0, 0)
        flare, crown, extra = 0.4 * k, 1.8 * k * s(TAU * 1.5 * t), k
    elif name == "taunt":  # ladea la cabeza hasta lo imposible y abre los brazos despacio
        k = arc(t, (0, 0), (0.25, 1), (0.8, 1), (1, 0))
        tw = arc(t, (0, 0), (0.35, 0), (0.45, 1), (0.7, 1), (1, 0))
        both(0.14 * k, -0.12 * k, 0.42 * k)
        head = v(0.05 * k, 0.2 * tw, 1.25 * tw + 0.1 * s(t * 50) * tw)
        lift = 0.08 + 0.16 * k
        lean = 0.05 + 0.10 * k
        flare, crown, extra = 0.5 * k, 1.6 * tw, k * s(t * 20)
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        fwd = -0.14 * k
        lean = 0.05 - 0.36 * k
        chest_yaw = 0.3 * k
        both(0.06 * k, 0.16 * k, 0.20 * k)
        head = v(-0.4 * k, -0.3 * k, 0.3 * k)
        trail, flare, crown, extra = -0.4 * k, 0.4 * k, -0.6 * k, k
    elif name == "stagger":  # se deshace un instante: cabecea, los brazos cuelgan
        k = arc(t, (0, 0), (0.2, 1), (0.7, 0.85), (1, 0))
        lean = 0.05 + 0.30 * k * s(t * 8)
        side = 0.10 * k * s(t * 7)
        lift = 0.08 - 0.10 * k
        both(-0.30 * k, -0.05 * k, -0.30 * k)
        head = v(0.45 * k, 0.4 * k * s(t * 13), 0.45 * k * s(t * 9))
        flare, wave, crown, extra = 0.3 * k, 0.07 + 0.2 * k, k * s(t * 11), -k
    elif name == "block":  # se envuelve en los brazos
        k = min(1.0, t * 2.2)
        hands["l"] = hands["l"] + k * v(-1.14, -0.34, 0.40)
        hands["r"] = hands["r"] + k * v(1.14, -0.26, 0.24)
        lean = 0.05 + 0.22 * k
        head = v(0.3 * k, 0, 0)
        flare, extra = -0.2 * k, -k
    elif name == "dodge":
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        side = 0.35 * k
        fwd = -0.18 * k
        both(-0.25 * k, 0.12 * k, -0.05 * k)
        lean = 0.05 - 0.2 * k
        trail, chest_yaw = -0.3 * k, 0.5 * k
    elif name == "death":  # un espasmo hacia arriba y se derrumba en un montón de trapo
        up = arc(x, (0, 0), (0.35, 1), (0.6, 0), (1.7, 0))
        f = arc(x, (0, 0), (0.45, 0), (1.25, 1), (1.7, 1))
        lift = 0.08 + 0.22 * up - 0.66 * f
        lean = 0.05 - 0.3 * up + 0.95 * f
        both(0.10 * up - 0.12 * f, -0.25 * f, 0.50 * up - 0.20 * f)
        head = v(-0.6 * up + 0.5 * f, 0.5 * f, 0.6 * f)
        flare, trail, wave, crown, extra = 1.25 * f, 0.2 * f, 0.07 * (1 - f), 1.4 * f, -f
    elif name == "spawn":  # sube del suelo enroscado y se despliega
        k = arc(x, (0, 0), (0.95, 1), (1.7, 1))
        g = arc(x, (0, 0), (0.75, 0), (1.45, 1), (1.7, 1))
        lift = 0.08 - 2.15 * (1 - k)
        side = 0.04 * s(x * 30) * (1 - k)
        both(-0.80 * (1 - g), -0.28 * (1 - g), 0.30 * (1 - g))
        lean = 0.05 + 0.55 * (1 - g)
        chest_yaw = 1.2 * (1 - g) ** 2
        head = v(0.6 * (1 - g) - 0.3 * arc(x, (0, 0), (1.3, 0), (1.5, 1), (1.7, 0)), 0, 0)
        flare = 0.8 * arc(x, (0, 0), (0.9, 0), (1.3, 1), (1.7, 0))
        crown, extra = 2.0 * (1 - g), -(1 - g)
    P.root_off = v(side, -fwd, lift)
    P.spine = E(lean * 0.55, chest_yaw * 0.3)
    P.chest = E(lean * 0.45, chest_yaw * 0.7)
    P.head = E(head[0], head[1], head[2])
    P.hand.update(hands)
    for k in ("l", "r"):
        P.foot[k] = v(side * 0.0, 0.0, 0.0)
    loc = {}
    for n, off, sx, sy in (("jf", 0.0, 1, 0), ("jb", 1.7, -1, 0), ("jl", 3.4, 0, 1), ("jr", 4.9, 0, -1)):
        for i, amp in ((1, 0.6), (2, 1.0)):
            w = wave * amp * s(ph * (2 if name in ("run", "walk") else 1) + off - i * 1.1)
            # pitch>0 manda la punta hacia atrás; roll abre hacia afuera
            loc[f"{n}{i}"] = E(trail * (0.6 if i == 1 else 0.45) - flare * 0.55 * sx + w, 0, -flare * 0.55 * sy + w * 0.5)
    loc["corona"] = E(0, 0, crown * 0.45)
    for k, sx in (("l", 1), ("r", -1)):
        loc[f"sobra_{k}1"] = E(0.12 * extra, 0, -sx * 0.22 * extra)
        loc[f"sobra_{k}2"] = E(-0.45 * extra, 0, -sx * 0.20 * extra)
    P.local = loc
    return P
