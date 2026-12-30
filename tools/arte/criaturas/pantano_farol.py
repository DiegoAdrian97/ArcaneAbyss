"""Farol de los ahogados: flota. Campana de medusa como capucha, cara de ahogado, torso que termina en anguila, seis
tentáculos con redes y ristras de huesos, y un farol encendido colgando de una antena de pez abisal. cast = balancea el
farol y suelta la luz; cast_big = remolino con los tentáculos."""
import math

import numpy as np

import pantano_util as U
import sdf
from anims import kf
from pantano_util import E, TAU, v

BONES = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.05, 1.08), (0, 0.03, 1.28)),
    "chest": ("hips", (0, 0.03, 1.28), (0, -0.01, 1.52)),
    "head": ("chest", (0, -0.03, 1.54), (0, -0.08, 1.82)),
    "jaw": ("head", (0, -0.10, 1.63), (0, -0.21, 1.53)),
    "antena1": ("head", (0, -0.09, 1.83), (0, -0.20, 2.14)),
    "antena2": ("antena1", (0, -0.20, 2.14), (0, -0.52, 2.16)),
    "farol": ("antena2", (0, -0.52, 2.16), (0, -0.55, 1.80)),
    "cola1": ("hips", (0, 0.07, 1.07), (0, 0.17, 0.84)),
    "cola2": ("cola1", (0, 0.17, 0.84), (0, 0.24, 0.62)),
    "cola3": ("cola2", (0, 0.24, 0.62), (0, 0.40, 0.46)),
    "cola4": ("cola3", (0, 0.40, 0.46), (0, 0.66, 0.44)),
}
# tentáculos: nombre -> (ángulo alrededor de la campana, 0 = al frente; puntos de arranque, codo y punta)
TENT = {}
for name, th, r0, r1, r2, z2 in (("fl", 0.70, 0.22, 0.42, 0.40, 0.66), ("fr", -0.70, 0.22, 0.42, 0.40, 0.66),
                                 ("ml", 1.75, 0.30, 0.44, 0.38, 0.52), ("mr", -1.75, 0.30, 0.44, 0.38, 0.52),
                                 ("bl", 2.65, 0.30, 0.42, 0.44, 0.46), ("br", -2.65, 0.30, 0.42, 0.44, 0.46)):
    d = v(math.sin(th), -math.cos(th), 0)
    pts = [d * r0 + (0, 0.05, 1.47), d * r1 + (0, 0.05, 1.08), d * r2 + (0, 0.05, z2)]
    if name[0] == "f":                                   # los de adelante hacen de brazos
        pts[2] = pts[2] + (0, -0.10, 0.06)
    TENT[name] = (th, pts)
    BONES[f"t_{name}1"] = ("chest", tuple(pts[0]), tuple(pts[1]))
    BONES[f"t_{name}2"] = (f"t_{name}1", tuple(pts[1]), tuple(pts[2]))
LUZ = v(0, -0.55, 1.79)
VUELO = 0.14                        # cuánto flota de más en los clips


def build(cid="farol_ahogados"):
    c = U.nueva(cid, emis=4.5)
    c.veil = 0.72
    c.bones = BONES
    c.hands = ("t_fr2", "t_fl2")
    c.mouth, c.centre = tuple(LUZ + (0, 0, VUELO)), (0, 0, 1.3 + VUELO)
    c.mats.update(
        ahogado=dict(c="93a890", c2="556b62", c2s=8.0, kind="hide", rough=0.35, bump=1.2, hi=0.8),
        anguila=dict(c="26332a", c2="4a4a26", c2s=7.0, kind="hide", rough=0.22, bump=1.4, hi=1.0),
        campana=dict(c="4f6a58", c2="7a6a3a", c2s=9.0, kind="cloth", rough=0.3, cav=0.5, hi=0.8, burn_hem=0.03, hem_glow=U.ACIDO),
        red=dict(c="6a5a38", c2="3a3420", kind="cloth", rough=0.95),
        hierro=dict(c="4c463c", kind="metal", rough=0.5, metal=0.85, rust="6a3a1c", rusty=0.8),
        luz=dict(c="eaffa0", glow=("c8ff50", 1.2)))
    rng = np.random.default_rng(9)

    # ---- torso de ahogado que se vuelve anguila
    t = U.soft(c, "torso", 1800, "ahogado", voxel=0.007, k=0.03, blend=0.045, noise=((0.004, 24, 1),))
    t.ell((0, 0.01, 1.42), (0.155, 0.10, 0.15), bone="chest")
    t.cap((-0.15, 0.02, 1.50), (0.15, 0.02, 1.50), 0.052, bone="chest")
    t.cap((0, 0.0, 1.50), (0, -0.05, 1.62), 0.058, 0.050, bone="chest")
    t.limb([(0, 0.02, 1.36), (0, 0.05, 1.18), (0, 0.07, 1.06)], [0.11, 0.095, 0.11], ["chest", "hips"], mat="anguila")
    for x in (-1, 1):
        for z, w in ((1.45, 0.115), (1.38, 0.105), (1.31, 0.085)):
            t.limb([(x * w, -0.02, z + 0.02), (x * w * 0.62, -0.10, z), (x * 0.012, -0.105, z - 0.018)], [0.016, 0.013, 0.008], ["chest"], k=0.008)
    t.ell((0, -0.10, 1.34), (0.045, 0.05, 0.075), sub=True, k=0.015, mat="oscuro")
    tail = U.soft(c, "cola", 1400, "anguila", bone="hips", voxel=0.007, k=0.03, blend=0.05)
    pts = [v(0, 0.06, 1.12)] + [v(*BONES[f"cola{i}"][2]) for i in range(1, 5)]
    tail.limb(pts, [0.115, 0.095, 0.072, 0.048, 0.008], ["cola1", "cola2", "cola3", "cola4"], squash=(0.8, 1, 1))
    tail.limb([p + (0, -0.055, 0) for p in pts[:4]], [0.055, 0.045, 0.032, 0.015], ["cola1", "cola2", "cola3"], mat="vientre", k=0.02)
    U.part(c, "brasa", "chest", 120, "acido", 0.0055, 0.006, ((0.008, 30, 4),)).ell((0, -0.055, 1.34), (0.030, 0.030, 0.048))
    fins = []
    for i in range(1, 5):
        a, b = v(*BONES[f"cola{i}"][1]), v(*BONES[f"cola{i}"][2])
        for j in range(4):
            p = a + (b - a) * (j / 4)
            q = a + (b - a) * ((j + 1) / 4)
            h = (0.16, 0.14, 0.11, 0.09)[i - 1]
            out = v(0, h * 0.8, h * 0.45)
            fins.append(sdf.Sheet(f"aleta{i}{j}", [p, q, q + out * (0.7 + 0.3 * rng.random()), p + out * (0.9 + 0.4 * rng.random())],
                                  [(0, 1, 2, 3)], [{f"cola{i}": 1.0}] * 4, "campana", veil=True, edge=[0.2, 0.2, 0.0, 0.0]))
    c.sheet(fins)

    # ---- cara de ahogado: cuencas hundidas, boca floja, pelo de algas
    hd = U.part(c, "cara", "head", 1100, "ahogado", 0.0055, 0.022)
    hd.ell((0, -0.085, 1.72), (0.100, 0.108, 0.128), (6, 0, 0))
    hd.cap((0, -0.02, 1.57), (0, -0.07, 1.68), 0.048, 0.062)
    hd.cap((-0.062, -0.168, 1.755), (0.062, -0.168, 1.755), 0.020, 0.020, k=0.014)       # arco de las cejas
    for x in (-1, 1):
        hd.ell((x * 0.042, -0.188, 1.722), (0.030, 0.036, 0.025), sub=True, k=0.010, mat="oscuro")
        hd.ell((x * 0.058, -0.150, 1.675), (0.030, 0.035, 0.022), k=0.016)               # pómulos
    hd.cap((0, -0.182, 1.725), (0, -0.202, 1.682), 0.010, 0.017, k=0.008)
    hd.ell((0, -0.175, 1.622), (0.040, 0.050, 0.034), sub=True, k=0.006, mat="oscuro")
    jw = U.part(c, "menton", "jaw", 260, "ahogado", 0.0048, 0.014)
    jw.limb([(-0.062, -0.10, 1.625), (-0.035, -0.165, 1.567), (0, -0.185, 1.558), (0.035, -0.165, 1.567), (0.062, -0.10, 1.625)],
            [0.020, 0.021, 0.024, 0.021, 0.020])
    for x in (-1, 1):
        U.part(c, f"ojo{x}", "head", 50, "acido", 0.0038, 0.001, ()).ell((x * 0.042, -0.170, 1.721), (0.017, 0.011, 0.014))
    teeth = [U.diente(f"dient{i}", (-0.03 + 0.012 * i, -0.188 + 0.004 * abs(i - 2.5), 1.652), (-0.031 + 0.012 * i, -0.190 + 0.004 * abs(i - 2.5), 1.630), 0.0055, "head", i) for i in range(6)]
    c.sheet(teeth)
    hair = []
    for i in range(30):
        a = rng.uniform(0.75, TAU - 0.75)
        rr = rng.uniform(0.07, 0.10)
        p = (rr * math.sin(a), -0.085 - rr * math.cos(a), rng.uniform(1.74, 1.83))
        hair.append(U.cuelga(f"pelo{i}", p, rng.uniform(0.18, 0.40), "head", "alga", 0.012, 0.025, i, n=4))
    c.sheet(hair)

    # ---- campana de medusa: la capucha, abierta al frente
    def bell(name, rings, arc_, nu, nv, ragged, seed, scallop):
        z = np.array([r[0] for r in rings])
        prm = np.array([r[1:] for r in rings])

        def fn(u, k):
            i = k * (len(rings) - 1)
            a = min(int(i), len(rings) - 2)
            f = i - a
            zz = z[a] + (z[a + 1] - z[a]) * f
            rx, ry, cy = prm[a] + (prm[a + 1] - prm[a]) * f
            th = arc_[0] + (arc_[1] - arc_[0]) * u
            w = scallop * k * abs(math.sin(th * 4.0))
            return (math.sin(th) * (rx + w), cy - math.cos(th) * (ry + w), zz - w * 1.2)

        def W(p, u, k):
            h = float(np.clip((p[2] - 1.55) / 0.25, 0, 1))
            return {"head": h, "chest": 1 - h} if 0 < h < 1 else {("head" if h else "chest"): 1.0}
        c.sheet(sdf.cloth(name, fn, nu, nv, W, "campana", ragged=ragged, seed=seed, veil=True, holes=0.05))
    bell("campana", [(2.02, 0.012, 0.012, 0.06), (1.98, 0.16, 0.14, 0.05), (1.86, 0.27, 0.23, 0.07), (1.68, 0.35, 0.29, 0.08),
                     (1.50, 0.40, 0.33, 0.08)], (0.95, TAU - 0.95), 30, 9, 0.18, 3, 0.04)
    bell("visera", [(2.02, 0.012, 0.012, 0.06), (1.98, 0.16, 0.14, 0.04), (1.88, 0.24, 0.22, 0.03)], (-0.95, 0.95), 10, 4, 0.12, 8, 0.0)
    ribs = []
    for i in range(8):
        th = 0.95 + (TAU - 1.9) * i / 7
        path = [(math.sin(th) * rx, cy - math.cos(th) * ry, z) for z, rx, ry, cy in
                ((2.02, 0.012, 0.012, 0.06), (1.98, 0.163, 0.143, 0.05), (1.86, 0.275, 0.235, 0.07), (1.68, 0.356, 0.296, 0.08), (1.50, 0.406, 0.336, 0.08))]
        ribs.append(sdf.tube(f"vena{i}", path, [0.012, 0.011, 0.009, 0.007, 0.004], ["head", "head", "head", "chest", "chest"], "carne", seg=4))
        if i % 2 == 0:
            p = v(*path[-1])
            U.part(c, f"perla{i}", "chest", 40, "acido", 0.005, 0.003, ()).ell(p + (0, 0, 0.012), (0.022, 0.022, 0.026))
    c.sheet(ribs)

    # ---- tentáculos, ristras de huesos y redes
    for name, (th, p) in TENT.items():
        front = name[0] == "f"
        r = (0.058, 0.040, 0.010) if front else (0.042, 0.028, 0.006)
        tn = U.soft(c, f"tent_{name}", 620 if front else 420, "anguila", bone=f"t_{name}1", voxel=0.0065, k=0.02, blend=0.04,
                    noise=((0.003, 40, 2),))
        mid1 = (p[0] + p[1]) / 2 + v(math.sin(th), -math.cos(th), 0) * 0.04
        mid2 = (p[1] + p[2]) / 2 - v(math.sin(th), -math.cos(th), 0) * 0.03
        tn.limb([p[0] - (p[0] - (0, 0.04, 1.47)) * 0.35, mid1, p[1], mid2, p[2]], [r[0], r[0] * 0.8, r[1], r[1] * 0.7, r[2]],
                [f"t_{name}1", f"t_{name}1", f"t_{name}2", f"t_{name}2"])
        if front:                                                # dedos blandos
            for k in (-1, 0, 1):
                e = p[2]
                c.sheet(U.raiz(f"dedo{name}{k}", [e + (0, 0, 0.03), e + (k * 0.045, -0.05, -0.04), e + (k * 0.075, -0.06, -0.13)], 0.014, 0.003,
                               f"t_{name}2", "anguila", 4, 0.004, 3, k + 2))
        suckers = []
        for j in range(5):
            u = 0.18 + j * 0.17
            q = mid1 + (p[1] - mid1) * u if j < 3 else p[1] + (p[2] - p[1]) * (u - 0.4)
            out = v(math.sin(th), -math.cos(th), 0)
            suckers.append(sdf.shard(f"ventosa{name}{j}", q + out * 0.02, q + out * (0.058 - j * 0.006), 0.013,
                                     f"t_{name}{1 if j < 3 else 2}", "carne", seg=4, seed=j))
        c.sheet(suckers)

    def hueso(tag, a, b, bone, r):
        d = b - a
        return sdf.tube(tag, [a, a + d * 0.18, a + d * 0.5, a + d * 0.82, b], [r * 0.7, r * 1.5, r * 0.65, r * 1.5, r * 0.7], bone, "hueso", seg=5)

    def ristra(tag, a, b, sag, n, ba, bb):
        out = []
        for i in range(n):
            u0, u1 = i / n, (i + 0.86) / n
            f = lambda u: a + (b - a) * u - (0, 0, 4 * sag * u * (1 - u))
            out.append(hueso(f"{tag}{i}", f(u0), f(u1), ba if u0 < 0.5 else bb, 0.014))
        return out
    chains = []
    for i, (na, nb, sag) in enumerate((("fl", "ml", 0.16), ("fr", "mr", 0.20), ("ml", "bl", 0.13), ("mr", "br", 0.12), ("bl", "br", 0.20))):
        chains += ristra(f"ristra{i}", TENT[na][1][1], TENT[nb][1][1], sag, 8, f"t_{na}2", f"t_{nb}2")
    for i, n in enumerate(("ml", "br", "fr")):                  # ristras sueltas con calavera
        a = TENT[n][1][2] + (0, 0, 0.04)
        b = a - (0, 0, 0.20 + 0.05 * i)
        chains += ristra(f"suelta{i}", a, b, 0.0, 3, f"t_{n}2", f"t_{n}2")
        sk = U.part(c, f"calaverita{i}", f"t_{n}2", 220, "hueso", 0.0048, 0.008)
        sk.ell(b - (0, 0, 0.035), (0.048, 0.052, 0.050))
        sk.cap(b - (0, 0.02, 0.07), b - (0, 0.035, 0.09), 0.024, 0.018)
        for x in (-1, 1):
            sk.ell(b + (x * 0.019, -0.050, -0.032), (0.014, 0.018, 0.015), sub=True, k=0.003, mat="oscuro")
    c.sheet(chains)

    def net(na, nb, tag, rows=5, cols=5):
        a0, a1 = TENT[na][1][0], TENT[na][1][2]
        b0, b1 = TENT[nb][1][0], TENT[nb][1][2]
        A, B = TENT[na][1][1], TENT[nb][1][1]

        def at(u, k):
            pa = a0 + (A - a0) * (k * 2) if k < 0.5 else A + (a1 - A) * (k * 2 - 1)
            pb = b0 + (B - b0) * (k * 2) if k < 0.5 else B + (b1 - B) * (k * 2 - 1)
            return pa + (pb - pa) * u - (0, 0, 0.09 * math.sin(math.pi * u) * k)

        def bone(u, k):
            return f"t_{na if u < 0.5 else nb}{1 if k <= 0.5 else 2}"
        out = []
        for j in range(1, rows + 1):
            k = 0.18 + 0.66 * j / rows
            out.append(sdf.tube(f"{tag}h{j}", [at(i / 6, k) for i in range(7)], 0.0045, [bone(i / 6, k) for i in range(7)], "red", seg=3))
        for i in range(cols):
            u0 = (i + 0.3) / cols
            ks = [0.22 + 0.62 * j / 5 for j in range(6)]
            path = [at(min(1, max(0, u0 + 0.07 * (-1) ** j)), k) for j, k in enumerate(ks)]
            out.append(sdf.tube(f"{tag}v{i}", path, 0.0045, [bone(u0, k) for k in ks], "red", seg=3))
        return out
    c.sheet(net("fl", "ml", "red_l"), net("mr", "br", "red_r"), net("bl", "br", "red_b", 4, 6))

    # ---- antena de pez abisal y farol
    a0, a1, a2, a3 = (v(*BONES[n][1]) for n in ("antena1", "antena2", "farol")), None, None, None
    a0, a1, a2 = list(a0)
    s1 = U.part(c, "antena_base", "antena1", 220, "anguila", 0.0055, 0.015)
    s1.limb([a0 - (0, -0.02, 0.05), a0 + (0, -0.02, 0.15), a1], [0.038, 0.024, 0.020])
    s2 = U.part(c, "antena_punta", "antena2", 220, "anguila", 0.0055, 0.015)
    s2.limb([a1, (a1 + a2) / 2 + (0, 0, 0.055), a2], [0.022, 0.016, 0.012])
    s2.ell(a2, (0.022, 0.022, 0.022), mat="carne")
    c.sheet(sdf.chain("cadena", a2, LUZ + (0, 0, 0.17), "farol", "hierro", link=0.05, thick=0.007))
    core = U.part(c, "llama", "farol", 260, "luz", 0.0055, 0.015, ((0.01, 25, 6),))
    core.ell(LUZ, (0.056, 0.056, 0.075))
    core.cap(LUZ, LUZ + (0, 0, 0.09), 0.025, 0.004)
    cap = U.part(c, "tapa", "farol", 400, "hierro", 0.0055, 0.008)
    cap.cap(LUZ + (0, 0, 0.105), LUZ + (0, 0, 0.17), 0.095, 0.018)
    cap.cap(LUZ - (0, 0, 0.105), LUZ - (0, 0, 0.12), 0.078, 0.070)
    cap.torus(LUZ + (0, 0, 0.19), 0.026, 0.008, (90, 0, 0))
    cage = []
    for i in range(6):
        a = TAU * i / 6 + 0.26
        d = v(math.cos(a), math.sin(a), 0)
        cage.append(sdf.tube(f"barrote{i}", [LUZ + d * 0.078 + (0, 0, -0.10), LUZ + d * 0.105 + (0, 0, 0.0), LUZ + d * 0.080 + (0, 0, 0.105)],
                             0.0085, "farol", "hierro", seg=4))
    cage.append(U.cuelga("baba_farol", LUZ - (0, 0, 0.115), 0.16, "farol", "baba", 0.012, 0.008, 3))
    c.sheet(cage)

    # ---- élite: espinas de pez abisal en los hombros y la nuca, y un segundo y tercer señuelo
    el = []
    for x in (-1, 1):
        for i in range(3):
            a = v(x * (0.12 + 0.02 * i), 0.10 + 0.03 * i, 1.50 - 0.09 * i)
            el.append(U.diente(f"elite:espina{x}{i}", a, a + (x * 0.40, 0.25, 0.42 - 0.10 * i), 0.035, "chest", i))
        el.append(U.raiz(f"elite:señuelo{x}", [(x * 0.06, -0.08, 1.82), (x * 0.30, -0.08, 2.12), (x * 0.48, -0.20, 2.02)], 0.022, 0.008, "head", "anguila", 5, 0.004, seed=x + 2))
    c.sheet(el)
    for x in (-1, 1):
        U.part(c, f"elite:bulbo{x}", "head", 120, "acido", 0.0065, 0.005, ()).ell((x * 0.49, -0.21, 1.99), (0.045, 0.045, 0.055))
    U.ajustar(c, 10400)
    c.clips = lambda rig: U.clips(rig, pose, c.ground)
    return c


def giro(eje, ang):
    """Matriz de giro alrededor de un eje cualquiera."""
    x, y, z = eje / np.linalg.norm(eje)
    K = np.array(((0, -z, y), (z, 0, -x), (-y, x, 0)))
    return np.eye(3) + math.sin(ang) * K + (1 - math.cos(ang)) * (K @ K)


def pose(name, t, x):
    P = U.Pose()
    s = math.sin
    ph = TAU * t
    alto = 0.02 * 0
    lean = 0.0
    abre = {n: 0.0 for n in TENT}      # tentáculo hacia afuera (+) o recogido (-)
    atras = 0.0                        # arrastre hacia atrás
    onda, veloc = 0.10, 1
    remo = 0.0                         # arrastre tangencial (remolino)
    ant = [0.0, 0.0]                   # antena: <0 atrás, >0 adelante
    faro, faro_r = 0.0, 0.0            # balanceo del farol
    boca, cabeza, ladeo = 0.08, 0.0, 0.0
    cola = 0.0
    brazo = 0.0                        # los de adelante se estiran hacia el frente

    if name == "idle":
        alto = 0.06 * s(ph)
        cabeza = 0.04 * s(ph - 1)
        ladeo = 0.09 * s(ph + 1)
        ant = [0.05 * s(ph - 0.6), 0.07 * s(ph - 1.3)]
        faro, faro_r = 0.14 * s(ph - 2.0), 0.08 * s(ph * 2)
        boca = 0.08 + 0.05 * s(ph * 2)
    elif name in ("walk", "run"):
        fast = name == "run"
        alto = 0.05 * s(ph)
        lean = 0.34 if fast else 0.17
        atras = 0.62 if fast else 0.34
        onda = 0.22 if fast else 0.15
        cabeza = -lean * 0.7
        ant = [-0.12 if fast else -0.05, 0.08 * s(ph * 2)]
        faro = (0.35 if fast else 0.18) - lean + 0.14 * s(ph)
        cola = 0.5 if fast else 0.3
    elif name in ("cast", "attack_c", "attack_a"):
        a, g = U.golpe(x)
        if name == "attack_a":                       # latigazo con los dos tentáculos de adelante
            brazo = -0.5 * a + 1.35 * g
            lean = -0.20 * a + 0.36 * g
            P.m("root", 0, 0.10 * a - 0.35 * g, 0.05 * a)
            boca = 0.1 + 0.6 * a
            ant = [-0.3 * a + 0.2 * g, 0]
            faro = 0.4 * a - 0.5 * g
        else:                                        # echa el farol atrás, lo revolea y suelta la luz
            ant = [-0.55 * a + 0.55 * g, -0.45 * a + 0.50 * g]
            faro = float(kf(x, (0, 0), (0.45, 0.6), (0.82, 0.75), (1.0, -1.25), (1.2, -0.9), (1.45, 0)))
            lean = -0.22 * a + 0.26 * g
            cabeza = -0.20 * a + 0.12 * g
            boca = 0.1 + 0.55 * a + 0.3 * g
            brazo = -0.3 * a + 0.6 * g
            P.m("root", 0, 0.08 * a - 0.20 * g, 0.08 * a)
            cola = -0.3 * a + 0.4 * g
    elif name == "cast_big":                         # remolino: gira entero con los tentáculos abiertos
        a, g = U.golpe(x)
        giro_ = float(kf(x, (0, 0), (0.55, -0.7), (0.8, -0.9), (1.05, 1.0 * TAU * 0.55), (1.3, TAU * 0.93), (1.45, TAU)))
        P.r("hips", 0, giro_)
        for n in TENT:
            abre[n] = -0.25 * a + 1.25 * g
        remo = 0.55 * a - 0.75 * g
        alto = -0.10 * a + 0.24 * g
        cabeza = 0.25 * a - 0.45 * g
        boca = 0.1 + 0.9 * g
        ant = [0.15 * a - 0.25 * g, -0.2 * g]
        faro = -0.3 * a
        faro_r = -1.1 * g
        cola = 0.8 * g
    elif name == "attack_b":                         # se arroja encima con la campana abierta
        a, g = U.golpe(x)
        P.m("root", 0, 0.22 * a - 0.60 * g, 0.18 * a - 0.16 * g)
        lean = -0.30 * a + 0.55 * g
        for n in TENT:
            abre[n] = 0.7 * a - 0.2 * g
        brazo = 1.1 * g
        atras = 0.4 * g
        boca = 0.1 + 0.8 * a
        ant = [-0.4 * a + 0.3 * g, 0]
        faro = 0.5 * a - 0.4 * g
    elif name in ("summon", "taunt"):
        k = U.campana(t, 0.28, 0.76)
        alto = 0.16 * k
        cabeza = -0.35 * k
        boca = 0.1 + (0.8 + 0.1 * s(t * 60)) * k
        for n in TENT:
            abre[n] = (0.55 + 0.25 * s(ph * 2 + TENT[n][0])) * k
        brazo = 0.8 * k
        ant = [-0.25 * k, 0.35 * k * s(ph * 2)]
        faro, faro_r = 0.5 * k * s(ph * 3), 0.5 * k * s(ph * 2)
        onda = 0.10 + 0.08 * k
    elif name == "hit":
        k = U.pulso(t)
        P.m("root", 0, 0.16 * k, 0.02 * k)
        lean = -0.34 * k
        cabeza, ladeo, boca = -0.3 * k, 0.4 * k, 0.1 + 0.6 * k
        faro, faro_r = -0.7 * k, 0.5 * k
        atras = -0.3 * k
    elif name == "stagger":
        k = float(kf(t, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)))
        alto = -0.22 * k
        lean = 0.24 * k * s(t * 8)
        ladeo = 0.55 * k * s(t * 10)
        cabeza = 0.35 * k
        onda = 0.10 + 0.2 * k
        ant = [0.35 * k, 0.3 * k]
        faro_r = 0.7 * k * s(t * 11)
        boca = 0.1 + 0.4 * k
    elif name == "block":                            # se cierra como una medusa
        k = min(1.0, t * 2.3)
        for n in TENT:
            abre[n] = -0.45 * k
        brazo = 0.55 * k
        cabeza = 0.35 * k
        lean = 0.15 * k
        alto = -0.08 * k
        ant = [0.35 * k, 0.45 * k]
        faro = -0.5 * k
    elif name == "dodge":
        k = U.pulso(t, 0.45)
        P.m("root", 0.42 * k, 0.12 * k, 0.10 * k)
        P.r("chest", 0, 0, -0.35 * k)
        atras = 0.3 * k
        faro_r = 0.8 * k
    elif name == "death":                            # la luz se cae, la campana se desinfla
        k = float(kf(x, (0, 0), (0.45, 0.15), (1.25, 1), (1.7, 1)))
        j = float(kf(x, (0, 0), (0.3, 1), (0.7, 0), (1.7, 0)))
        P.apoya = k
        P.m("root", 0, 0, 0.18 * j - 0.30 * k)
        lean = -0.3 * j + 1.25 * k
        cabeza = -0.4 * j + 0.35 * k
        ladeo = 0.6 * k
        boca = 0.1 + 0.8 * j + 0.5 * k
        for n in TENT:
            abre[n] = 0.5 * j + 1.20 * k
        onda = 0.10 * (1 - k)
        ant = [0.7 * k, 0.9 * k]
        faro, faro_r = -1.2 * k, 0.9 * k
        cola = 1.3 * k
    elif name == "spawn":                            # sube del agua enroscado y abre la campana
        k = float(kf(x, (0, 0), (1.0, 1.04), (1.3, 1), (1.7, 1)))
        g = float(kf(x, (0, 0), (0.8, 0), (1.2, 1), (1.7, 0)))
        base = pose("idle", 0.0, 0.0)
        P.rot, P.off = base.rot, base.off
        P.m("root", 0, 0, -2.3 * (1 - k))
        P.r("hips", 0, 1.6 * (1 - min(1, k)))
        for n in TENT:
            abre[n] = -0.45 * (1 - min(1, k)) + 0.8 * g
        cabeza = 0.5 * (1 - min(1, k)) - 0.3 * g
        boca = 0.08 + 0.7 * g
        faro = 0.6 * g

    P.m("root", 0, 0, alto + VUELO * (1 - (P.apoya if name == "death" else 0)))
    P.r("hips", lean * 0.55)
    P.r("chest", lean * 0.45)
    P.r("head", cabeza, 0, ladeo)
    P.r("jaw", boca)
    P.r("antena1", ant[0])
    P.r("antena2", ant[1])
    P.r("farol", faro - lean - cabeza - ant[0] - ant[1], 0, faro_r - ladeo)
    for i in range(1, 5):
        w = onda * (0.6 + 0.25 * i) * s(ph * veloc - i * 1.0)
        P.r(f"cola{i}", (0.18 if i < 3 else 0.28) * cola + w * 0.4 - (lean * 0.5 if i == 1 else 0), w)
    for j, (n, (th, _)) in enumerate(TENT.items()):
        out = v(math.sin(th), -math.cos(th), 0)
        down = v(0, 0, -1)
        tang = v(math.cos(th), math.sin(th), 0)
        for seg, k_ in ((1, 0.55), (2, 0.75)):
            w = onda * s(ph * veloc + j * 1.1 - seg * 1.2)
            m = giro(np.cross(down, out), abre[n] * k_ + w * (0.6 if seg == 1 else 1.0))
            m = giro(np.cross(down, tang), remo * (0.35 if seg == 1 else 0.8) + w * 0.4) @ m
            front = brazo * (0.95 if seg == 1 else 0.55) if n[0] == "f" else 0.0
            P.r(f"t_{n}{seg}")
            P.rot[f"t_{n}{seg}"] = E(atras * k_ - front) @ m
    return P
