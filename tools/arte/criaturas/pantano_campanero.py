"""Campanero ahogado: una campana de bronce verdín que camina sobre seis patas de cangrejo; el badajo es un brazo ahogado
que termina en una cabeza-maza. attack_a = mazazo con el badajo; attack_b = se hamaca y tañe (especial "anillos")."""
import math

import numpy as np

import pantano_util as U
import sdf
from anims import kf
from pantano_util import E, TAU, v

BONES = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0, 0.72), (0, 0, 0.90)),
    "chest": ("hips", (0, 0, 0.90), (0, 0, 1.78)),
    "badajo1": ("chest", (0, -0.02, 1.62), (0, -0.16, 1.02)),
    "badajo2": ("badajo1", (0, -0.16, 1.02), (0, -0.52, 0.70)),
    "head": ("badajo2", (0, -0.52, 0.70), (0, -0.70, 0.48)),
}
PATAS = {}
for S, x in (("l", 1), ("r", -1)):
    for i, (hy, ky, ay, ty) in enumerate(((-0.24, -0.46, -0.58, -0.66), (0.04, 0.06, 0.07, 0.08), (0.30, 0.54, 0.68, 0.76))):
        L = f"{i + 1}{S}"
        pts = [v(x * 0.34, hy, 0.78), v(x * 0.80, ky, 1.02), v(x * 0.98, ay, 0.40), v(x * 0.96, ty, 0.015)]
        PATAS[L] = pts
        BONES[f"coxa_{L}"] = ("hips", tuple(pts[0]), tuple(pts[1]))
        BONES[f"tibia_{L}"] = (f"coxa_{L}", tuple(pts[1]), tuple(pts[2]))
        BONES[f"tarso_{L}"] = (f"tibia_{L}", tuple(pts[2]), tuple(pts[3]))
PERFIL = [(0.03, 1.93), (0.20, 1.90), (0.33, 1.82), (0.40, 1.68), (0.42, 1.45), (0.445, 1.22), (0.50, 1.02), (0.58, 0.87),
          (0.68, 0.77), (0.70, 0.72), (0.66, 0.69)]                     # por fuera, de arriba abajo
PERFIL += [(0.57, 0.74), (0.45, 0.92), (0.39, 1.14), (0.36, 1.45), (0.34, 1.68), (0.27, 1.78), (0.14, 1.84), (0.03, 1.85)]


def torno(name, perfil, nu, bone, mat):
    """Sólido de revolución (pared con grosor) con las caras hacia afuera."""
    V, F = [], []
    for r, z in perfil:
        V += [(r * math.cos(TAU * k / nu), r * math.sin(TAU * k / nu), z) for k in range(nu)]
    for i in range(len(perfil) - 1):
        for k in range(nu):
            j = (k + 1) % nu
            F.append((i * nu + k, (i + 1) * nu + k, (i + 1) * nu + j, i * nu + j))
    return sdf.Sheet(name, V, F, [{bone: 1.0}] * len(V), mat)


def radio(z):
    pts = sorted(PERFIL[:11], key=lambda p: p[1])
    return float(np.interp(z, [p[1] for p in pts], [p[0] for p in pts]))


def build(cid="campanero_ahogado"):
    c = U.nueva(cid, emis=4.5)
    c.bones = BONES
    c.hands = ("badajo2", "head")
    c.mouth, c.centre = (0, -0.5, 1.2), (0, 0, 1.15)
    c.mats.update(
        bronce=dict(c="8a6a2e", c2="3f8a70", c2s=5.0, kind="metal", rough=0.42, metal=0.8, rust="2f7a62", rusty=0.75, hi=1.0),
        filete=dict(c="b08a3c", c2="6a5020", c2s=9.0, kind="metal", rough=0.3, metal=0.85, rust="3c8a6c", rusty=0.4, hi=1.0),
        coraza=dict(c="7a3a46", c2="3a1c2a", c2s=11.0, kind="hide", rough=0.3, bump=1.6, hi=1.0),
        ahogado=dict(c="93a890", c2="556b62", c2s=8.0, kind="hide", rough=0.35, bump=1.4, hi=0.8),
        soga=dict(c="8a744a", c2="4a3c22", c2s=30.0, kind="cloth", rough=0.95),
        luz=dict(c="c8fff4", glow=("40ffd0", 1.2)))
    rng = np.random.default_rng(51)

    c.sheet(torno("campana", PERFIL, 36, "chest", "bronce"))
    ring = lambda z, r: [(r * math.cos(a), r * math.sin(a), z) for a in np.linspace(0, TAU, 33)[:-1]]
    for i, (z, gr) in enumerate(((0.73, 0.030), (0.87, 0.014), (1.04, 0.012), (1.56, 0.012), (1.64, 0.018))):
        c.sheet(sdf.tube(f"filete{i}", ring(z, radio(z) + 0.004), gr, "chest", "filete", seg=6, closed=True))
    asa = U.part(c, "asa", "chest", 450, "filete", 0.0075, 0.02)
    asa.ell((0, 0, 1.91), (0.17, 0.17, 0.05))
    for a in (0, 90):
        asa.torus((0, 0, 2.00), 0.095, 0.028, (90, 0, a))
    # grieta frontal con ojos adentro y remaches
    for i, (dx, z, sx, sz) in enumerate(((-0.17, 1.38, 0.070, 0.040), (0.17, 1.38, 0.070, 0.040))):
        y = -math.sqrt(max(0.0, radio(z) ** 2 - dx ** 2))
        U.part(c, f"hueco{i}", "chest", 90, "oscuro", 0.0055, 0.004, ()).ell((dx, y, z), (sx * 1.35, 0.022, sz * 1.55), (0, 0, math.degrees(math.atan2(dx, -y))))
        U.part(c, f"ojo{i}", "chest", 60, "luz", 0.0045, 0.002, ()).ell((dx, y - 0.018, z), (sx * 0.8, 0.014, sz * 0.7), (0, 0, math.degrees(math.atan2(dx, -y))))
    grieta = [(x_, -radio(z_) - 0.006, z_) for x_, z_ in ((0.04, 1.80), (-0.03, 1.66), (0.05, 1.52), (-0.02, 1.34), (0.06, 1.18), (0.0, 1.02), (0.07, 0.86))]
    c.sheet(sdf.tube("grieta", grieta, [0.004, 0.012, 0.018, 0.022, 0.018, 0.012, 0.005], "chest", "luz", seg=4))
    rem = []
    for i in range(14):
        a = TAU * i / 14
        r = radio(0.96)
        rem.append(U.diente(f"remache{i}", (r * math.cos(a), r * math.sin(a), 0.96), ((r + 0.045) * math.cos(a), (r + 0.045) * math.sin(a), 0.955), 0.028, "chest", i, "filete"))
    c.sheet(rem)

    # ---- badajo: brazo ahogado que termina en una cabeza con casco de bronce
    br = U.soft(c, "badajo", 900, "ahogado", bone="badajo1", voxel=0.0075, k=0.03, blend=0.045)
    br.limb([(0, -0.02, 1.64), (0.05, -0.09, 1.34), (0, -0.16, 1.02), (-0.03, -0.36, 0.84), (0, -0.52, 0.70)],
            [0.075, 0.060, 0.092, 0.055, 0.072], ["badajo1"] * 2 + ["badajo2"] * 2)
    hd = U.part(c, "maza", "head", 1000, "ahogado", 0.0065, 0.025)
    hd.ell((0, -0.62, 0.58), (0.145, 0.150, 0.155), (40, 0, 0))
    for x in (-1, 1):
        hd.ell((x * 0.055, -0.755, 0.60), (0.036, 0.040, 0.030), sub=True, k=0.008, mat="oscuro")
        U.part(c, f"ojocab{x}", "head", 40, "luz", 0.0045, 0.001, ()).ell((x * 0.055, -0.733, 0.60), (0.022, 0.014, 0.018))
    hd.ell((0, -0.73, 0.495), (0.060, 0.065, 0.048), sub=True, k=0.008, mat="oscuro")
    yelmo = U.part(c, "casquete", "head", 600, "filete", 0.0065, 0.008)
    yelmo.ell((0, -0.60, 0.62), (0.168, 0.170, 0.160), (40, 0, 0))
    yelmo.box((0, -0.80, 0.50), (0.30, 0.20, 0.17), (40, 0, 0), round_=0.02, sub=True, k=0.004)
    yelmo.torus((0, -0.60, 0.62), 0.165, 0.018, (40, 0, 0))
    c.sheet([U.diente(f"dient{i}", (-0.045 + 0.018 * i, -0.748, 0.533), (-0.047 + 0.019 * i, -0.770, 0.500), 0.009, "head", i) for i in range(6)])
    c.sheet(sdf.tube("atadura", [v(0, -0.14, 1.06) + (0.10 * math.cos(a), 0.085 * math.sin(a), 0.05 * math.sin(a)) for a in np.linspace(0, TAU, 14)[:-1]],
                     0.022, "badajo1", "soga", seg=5, closed=True))

    # ---- patas de cangrejo
    base = U.part(c, "vientre", "hips", 800, "coraza", 0.009, 0.04)
    for x in (-1, 1):
        base.limb([(x * 0.32, -0.26, 0.78), (x * 0.36, 0.04, 0.80), (x * 0.32, 0.32, 0.78)], [0.075, 0.095, 0.075])
    base.cap((-0.34, 0.30, 0.78), (0.34, 0.30, 0.78), 0.065)
    for L, p in PATAS.items():
        a = U.part(c, f"muslo{L}", f"coxa_{L}", 360, "coraza", 0.0075, 0.022)
        a.limb([p[0], p[0] + (p[1] - p[0]) * 0.55, p[1]], [0.070, 0.092, 0.050])
        b = U.part(c, f"canilla{L}", f"tibia_{L}", 300, "coraza", 0.0065, 0.018)
        b.limb([p[1], p[1] + (p[2] - p[1]) * 0.4, p[2]], [0.052, 0.068, 0.034])
        d = U.part(c, f"una{L}", f"tarso_{L}", 220, "coraza", 0.0055, 0.01)
        d.limb([p[2], (p[2] + p[3]) / 2 + (p[0][0] * 0.14, 0, 0), p[3]], [0.040, 0.030, 0.008])
        c.sheet([U.diente(f"pincho{L}{i}", p[0] + (p[1] - p[0]) * u, p[0] + (p[1] - p[0]) * u + (0, 0, 0.17), 0.028, f"coxa_{L}", i) for i, u in enumerate((0.45, 0.75))])

    hang = []
    for i in range(20):
        a = TAU * i / 20 + rng.uniform(-0.1, 0.1)
        if abs(math.sin(a) + 1) < 0.12:
            continue
        hang.append(U.cuelga(f"alga{i}", (0.68 * math.cos(a), 0.68 * math.sin(a), 0.73), float(rng.uniform(0.14, 0.42)), "chest", "alga", 0.028, 0.035, i, n=4))
    hang.append(U.raiz("cuerda", [(0, 0.02, 2.02), (0.22, 0.36, 1.82), (0.10, 0.52, 1.30), (0.20, 0.68, 0.86), (0.14, 0.74, 0.46)], 0.028, 0.022, "chest", "soga", 6, 0.008, 4))
    c.sheet(hang)

    el = []
    for i in range(9):
        a = TAU * i / 9 + 0.35
        z = 1.66 - 0.10 * (i % 2)
        r = radio(z)
        d = v(math.cos(a), math.sin(a), 0)
        el.append(U.diente(f"elite:percebe{i}", d * r + (0, 0, z), d * (r + 0.20) + (0, 0, z + 0.20), 0.070, "chest", i, "hueso"))
    c.sheet(el)
    U.ajustar(c, 11000)
    c.clips = lambda rig: U.clips(rig, pose, c.ground)
    return c


def pose(name, t, x):
    P = U.Pose()
    s = math.sin
    ph = TAU * t
    tgt = {L: v(0, 0, 0) for L in PATAS}
    cab, rol, yaw = 0.0, 0.0, 0.0        # campana: cabeceo, rolido, giro
    sube, avanza, encoge = 0.0, 0.0, 0.0
    bad = [0.0, 0.0, 0.0]                # badajo: <0 hacia adelante y arriba
    bal = 0.0                            # badajo de costado

    if name == "idle":
        sube = 0.022 * s(ph)
        rol = 0.035 * s(ph)
        bad = [0.10 * s(ph - 1), 0.12 * s(ph - 1.8), 0.14 * s(ph - 2.5)]
        bal = 0.10 * s(ph + 1)
    elif name in ("walk", "run"):
        fast = name == "run"
        amp, lift, duty = (0.24, 0.20, 0.50) if fast else (0.16, 0.13, 0.60)
        for L in PATAS:
            i, side = int(L[0]), L[1]
            off = 0.0 if (i % 2 == 1) == (side == "l") else 0.5
            dy, dz = U.bp.step(t + off + 0.03 * i, duty, amp, lift)
            tgt[L] = v(0, dy, dz)
        sube = -0.02 + 0.035 * abs(s(ph))
        rol = (0.14 if fast else 0.09) * s(ph)
        cab = 0.12 if fast else 0.05
        bad = [0.45 if fast else 0.25, 0.20 + 0.15 * s(ph * 2), 0.15 * s(ph * 2 - 1)]
        bal = -2.0 * rol
    elif name in ("attack_a", "attack_c"):      # alza el badajo y lo descarga
        a, g = U.golpe(x)
        bad = [-1.20 * a - 0.55 * g, -0.95 * a + 0.05 * g, -0.50 * a + 0.35 * g]
        cab = -0.24 * a + 0.20 * g
        avanza = 0.10 * a - 0.26 * g
        sube = 0.10 * a - 0.14 * g
        for L in ("1l", "1r"):
            tgt[L] = v(0, -0.06, 0.20 * a)
    elif name in ("attack_b", "cast"):          # "anillos": tres tañidos y el golpe de campana contra el piso
        a, g = U.golpe(x)
        k = float(kf(x, (0, 0), (0.25, 1), (0.82, 1), (0.95, 0), (1.45, 0)))
        swing = s(x * 15.0) * k
        rol = 0.30 * swing
        bal = -0.80 * swing
        bad = [-0.15 * k, -0.20 * k, 0.0]
        sube = 0.22 * a - 0.34 * g
        cab = 0.06 * g
        encoge = -0.10 * g
        if g:
            bad = [-0.2 * g, -0.3 * g, 0]
    elif name in ("cast_big", "summon", "taunt"):
        k = U.campana(t, 0.22, 0.8)
        yaw = 0.35 * s(ph * 2) * k
        rol = 0.24 * s(ph * 4) * k
        bal = -0.7 * s(ph * 4) * k
        bad = [-0.9 * k, -0.6 * k, -0.3 * k]
        sube = 0.14 * k
    elif name == "hit":
        k = U.pulso(t)
        cab, rol, avanza = -0.22 * k, 0.16 * k, 0.14 * k
        bad = [0.6 * k, 0.4 * k, 0.3 * k]
    elif name == "stagger":
        k = float(kf(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        rol = 0.34 * k * s(t * 9)
        cab = 0.20 * k * s(t * 6)
        sube = -0.16 * k
        bal = -1.0 * k * s(t * 9 - 1)
        bad = [0.2 * k, 0.3 * k, 0.3 * k]
    elif name == "block":                        # se sienta: la campana tapa todo
        k = min(1.0, t * 2.4)
        sube = -0.46 * k
        encoge = 0.30 * k
        bad = [0.30 * k, 0.55 * k, 0.6 * k]
    elif name == "dodge":
        k = U.pulso(t, 0.45)
        P.m("root", 0.34 * k, 0.12 * k, 0.12 * k)
        for L in PATAS:
            tgt[L] = v(0.34 * k, 0.12 * k, 0.22 * k)
        rol = -0.2 * k
    elif name == "death":                        # se vuelca de costado y el badajo queda colgando
        k = float(kf(x, (0, 0), (0.45, 0.12), (1.15, 1), (1.3, 0.94), (1.45, 1), (1.7, 1)))
        j = float(kf(x, (0, 0), (0.3, 1), (0.7, 0), (1.7, 0)))
        P.apoya = min(1.0, k)
        rol = -0.20 * j + 1.55 * k
        sube = 0.10 * j - 0.30 * k
        bad = [-0.5 * j - 0.5 * k, -0.3 * k, -0.2 * k]
        for L in PATAS:
            sx = 1 if L[1] == "l" else -1
            tgt[L] = v(-sx * 0.30 * k, 0, (0.75 if sx > 0 else 0.0) * k)
    elif name == "spawn":                        # emerge tañendo
        k = float(kf(x, (0, 0), (1.1, 1.0), (1.7, 1)))
        g = float(kf(x, (0, 0), (0.9, 0), (1.3, 1), (1.7, 0)))
        base = pose("idle", 0.0, 0.0)
        P.rot, P.off = base.rot, base.off
        sube = -2.2 * (1 - k)
        for L in PATAS:
            tgt[L] = v(0, 0, -2.2 * (1 - k))
        rol = 0.22 * s(x * 13) * max(g, 1 - k)
        bal = -2.0 * rol
        bad = [-0.7 * g, -0.4 * g, -0.2 * g]

    P.m("hips", 0, avanza, sube)
    P.r("hips", cab * 0.5, yaw * 0.5, rol * 0.4)
    P.r("chest", cab * 0.5, yaw * 0.5, rol * 0.6)
    P.r("badajo1", bad[0] - cab, 0, bal * 0.5 - rol * 0.5)
    P.r("badajo2", bad[1], 0, bal * 0.3)
    P.r("head", bad[2], 0, bal * 0.2)
    for L, pts in PATAS.items():
        rest = pts[2].copy()
        rest[:2] -= (rest[:2] - pts[0][:2]) * encoge
        P.ik[f"coxa_{L}"] = (f"tibia_{L}", f"tarso_{L}", rest + tgt[L], np.eye(3))
    return P
