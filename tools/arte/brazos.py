"""Brazos en primera persona: antebrazo + mano MakeHuman (CC0), guante, brazal, manga, rig y poses.

  flock /tmp/pesado.lock nice -n 5 python tools/arte/brazos.py [--tex 2048] [--vistas fps,cerca,poses] [--sin-glb]
Espacio de trabajo (Blender): codo en el origen, +Y hacia la mano, +Z pulgar, +X dorso (brazo derecho).
El izquierdo es el espejo: comparten atlas.
"""
import argparse
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector
from mathutils.bvhtree import BVHTree
from scipy.optimize import least_squares
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(AQUI, "lib"), os.path.join(AQUI, "personajes")]
import arma  # noqa: E402
import mh  # noqa: E402

RAIZ = arma.RAIZ
SALIDA = os.path.join(RAIZ, "assets/models/fp/brazos.glb")
PREV = "/home/claude/prev/armas"
# marco del agarre respecto de la muñeca, en ejes de Godot (contrato con viewmodel.gd)
AGARRE_G = np.array((-0.022, 0.006, -0.076))
R_MANGO = 0.0172
DEDOS = ["pulgar", "indice", "medio", "anular", "menique"]
NUM = {d: i + 1 for i, d in enumerate(DEDOS)}
HUESOS = ["antebrazo", "mano"] + [f"{d}_{i}" for d in DEDOS for i in (1, 2, 3)]
C_GB = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))  # Godot -> Blender


def nz(v):
    return v / (np.linalg.norm(v) + 1e-12)


# ================================================================ malla base
def cargar_mh():
    original = mh._target

    def seguro(nombre):  # algunos .target de MH vienen vacíos
        try:
            i, d = original(nombre)
        except Exception:
            return np.zeros(0, int), np.zeros((0, 3))
        return (i, d) if d.size else (np.zeros(0, int), np.zeros((0, 3)))
    mh._target = seguro
    V = mh.morph(False, muscle=0.55, weight=-0.05)
    _, VT, grupos = mh.base()
    cabezas, colas = mh.joints(V)
    W = mh.mh_weights()
    n = len(V)
    mapa = {"antebrazo": ["lowerarm01.R", "lowerarm02.R"],
            "mano": ["wrist.R"] + [f"metacarpal{i}.R" for i in range(1, 5)]}
    for d in DEDOS:
        for i in (1, 2, 3):
            mapa[f"{d}_{i}"] = [f"finger{NUM[d]}-{i}.R"]
    PW = np.zeros((n, len(HUESOS)))
    for j, h in enumerate(HUESOS):
        for k in mapa[h]:
            if k in W:
                PW[:, j] += W[k]
    total = PW.sum(1)
    caras = [f for f in grupos["body"] if all(total[i] > 0.4 for i, _ in f)]
    return V, VT, caras, PW / np.maximum(total[:, None], 1e-9), cabezas, colas


class Brazo:
    """Geometría y marcos del brazo derecho en el espacio de trabajo."""

    def __init__(self):
        V, VT, caras, PW, cab, col = cargar_mh()
        ids = sorted({i for f in caras for i, _ in f})
        re = {v: k for k, v in enumerate(ids)}
        P = V[ids]
        self.W = PW[ids]
        self.F = [[re[i] for i, _ in f] for f in caras]
        muneca = cab["wrist.R"]
        u = nz(cab["finger2-1.R"] - cab["finger5-1.R"])
        f = cab["finger3-1.R"] - muneca
        f = nz(f - u * (f @ u))
        M = np.stack([np.cross(f, u), f, u])

        def a_marco(p):
            return (p - muneca) @ M.T
        P = a_marco(P)
        J = {h: a_marco(cab[f"finger{NUM[d]}-{i}.R"]) for d in DEDOS for i in (1, 2, 3)
             for h in [f"{d}_{i}"]}
        J.update({f"{d}_fin": a_marco(col[f"finger{NUM[d]}-3.R"]) for d in DEDOS})
        codo = a_marco(cab["lowerarm01.R"])
        # antebrazo alineado con +Y (se dobla solo la muñeca, con los pesos)
        d = nz(codo)
        giro = np.array(Vector(d).rotation_difference(Vector((0, -1, 0))).to_matrix())
        wa = self.W[:, 0:1]
        P = P + wa * (P @ giro.T - P)
        largo = float(np.linalg.norm(codo))
        # el agarre manda: la muñeca del rig se ubica para que coincida con el contrato
        mcp = np.mean([J[f"{d}_1"] for d in DEDOS[1:]], 0)
        G = mcp + np.array((-0.027, -0.016, -0.002))
        off = np.array((AGARRE_G[0], -AGARRE_G[2], AGARRE_G[1]))
        hueso_mano = G - off
        origen = np.array((hueso_mano[0], -largo, hueso_mano[2]))
        self.centro_muneca = np.array((0.0, 0.0)) - origen[[0, 2]]
        P = P - origen
        self.J = {k: v - origen for k, v in J.items()}
        self.muneca = hueso_mano - origen
        self.G = G - origen
        self.L = largo
        self.P = P
        self.uv = self._uvs(VT, caras)
        self._guante()
        self._perfil()

    def _uvs(self, VT, caras):
        a3 = a2 = 0.0
        for f, c in zip(self.F, caras):
            p = self.P[f]
            t = VT[[j for _, j in c]]
            for j in range(1, len(f) - 1):
                a3 += np.linalg.norm(np.cross(p[j] - p[0], p[j + 1] - p[0]))
                e1, e2 = t[j] - t[0], t[j + 1] - t[0]
                a2 += abs(e1[0] * e2[1] - e1[1] * e2[0])
        k = math.sqrt(a3 / a2)
        return [[tuple(VT[j] * k) for _, j in c] for c in caras]

    def _normales(self, P):
        N = np.zeros_like(P)
        for f in self.F:
            p = P[f]
            n = np.cross(p[2] - p[0], p[3 % len(f)] - p[1])
            N[f] += n
        return N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-12)

    def _guante(self):
        P = self.P
        vecinos = [set() for _ in P]
        for f in self.F:
            for i in range(len(f)):
                a, b = f[i], f[(i + 1) % len(f)]
                vecinos[a].add(b)
                vecinos[b].add(a)
        vecinos = [list(v) for v in vecinos]
        # sin uñas ni pliegues de piel: el cuero redondea
        peso = np.full(len(P), 0.18)
        for d in DEDOS:
            cerca = np.linalg.norm(P - self.J[f"{d}_fin"], axis=1) < 0.02
            peso[cerca] = 0.55
        abierto = {}
        for f in self.F:
            for i in range(len(f)):
                e = frozenset((f[i], f[(i + 1) % len(f)]))
                abierto[e] = abierto.get(e, 0) + 1
        for e, n in abierto.items():
            if n == 1:
                peso[list(e)] = 0
        for it in range(6):
            media = np.array([P[v].mean(0) for v in vecinos])
            paso = peso[:, None] * (1 if it % 2 == 0 else -0.55)  # Taubin: no encoge
            P = P + paso * (media - P)
        N = self._normales(P)
        yemas = np.zeros(len(P))
        for d in DEDOS:
            yemas = np.maximum(yemas, np.clip(1 - np.linalg.norm(P - self.J[f"{d}_fin"], axis=1) / 0.03, 0, 1))
        dedos = self.W[:, 2:].sum(1)
        infl = 0.0015 + 0.0004 * yemas - 0.0006 * np.clip(dedos - yemas, 0, 1) + 0.0012 * self.W[:, 0]
        self.P = P + N * infl[:, None]
        self.N = N

    # ---------------------------------------------------- perfil del antebrazo
    def _perfil(self):
        bvh = BVHTree.FromPolygons([tuple(p) for p in self.P], self.F)
        self.bvh = bvh
        ts = np.linspace(0.05, self.L + 0.004, 24)
        ths = np.linspace(0, math.tau, 36, endpoint=False)
        r = np.zeros((len(ts), len(ths)))
        for i, t in enumerate(ts):
            c = self.eje(t)
            for j, th in enumerate(ths):
                d = Vector((math.cos(th), 0, math.sin(th)))
                hit = bvh.ray_cast(Vector(c), d, 0.12)
                r[i, j] = hit[3] if hit[0] is not None else 0.03
        for _ in range(3):
            r = (r + np.roll(r, 1, 1) + np.roll(r, -1, 1)) / 3
            r[1:-1] = (r[:-2] + 2 * r[1:-1] + r[2:]) / 4
        self.ts, self.ths, self.r = ts, ths, r

    def eje(self, t):
        k = arma.suave(0.3, 1.0, t / self.L)
        return np.array((self.centro_muneca[0] * k + (self.muneca[0]) * 0, t, self.centro_muneca[1] * k))

    def radio(self, t, th):
        th = th % math.tau
        col = np.array([np.interp(t, self.ts, self.r[:, j]) for j in range(len(self.ths))])
        return float(np.interp(th, np.append(self.ths, math.tau), np.append(col, col[0])))

    def sup(self, t, th, off):
        return self.eje(t) + np.array((math.cos(th), 0, math.sin(th))) * (self.radio(t, th) + off)


# ================================================================ piezas
def armar(b):
    m = arma.Malla()
    w_ante = {"antebrazo": 1.0}

    # guante (se corta bajo la manga)
    caras = [(f, uv) for f, uv in zip(b.F, b.uv) if max(b.P[i][1] for i in f) > 0.052]
    ids = sorted({i for f, _ in caras for i in f})
    re = {v: k for k, v in enumerate(ids)}
    pesos = [{HUESOS[j]: float(x) for j, x in enumerate(b.W[i]) if x > 0.01} for i in ids]
    ou = 30.0
    m.agregar(b.P[ids], [[re[i] for i in f] for f, _ in caras], "guante",
              [[(u + ou, v) for u, v in uv] for _, uv in caras], pesos=pesos)
    kd = cKDTree(b.P)

    def pesos_de(p):
        i = kd.query(p)[1]
        return {HUESOS[j]: float(x) for j, x in enumerate(b.W[i]) if x > 0.01}

    L = b.L

    def correa(t, ancho, grosor, off, kind="correa", pes=None):
        perfil = [(-.5, 0), (-.42, 1), (0, .85), (.42, 1), (.5, 0)]

        def fn(u, v):
            k = min(int(v * 4), 3)
            f = v * 4 - k
            a, c = perfil[k], perfil[k + 1]
            x = a[0] + (c[0] - a[0]) * f
            y = a[1] + (c[1] - a[1]) * f
            return b.sup(t + x * ancho, u * math.tau, off + y * grosor)
        m.rejilla(fn, 24, 4, kind, cerrado_u=True, pesos=pes or w_ante, voltear=True)

    def hebilla(t, th, ancho, alto, off, pes):
        c = b.sup(t, th, off)
        fuera = nz(c - b.eje(t))
        lado = np.cross(fuera, (0, 1, 0))
        pts = []
        for i in range(14):
            a = i / 14 * math.tau
            x, y = math.cos(a), math.sin(a)
            x, y = math.copysign(abs(x) ** .55, x), math.copysign(abs(y) ** .55, y)
            pts.append(c + lado * x * alto / 2 + np.array((0, 1, 0)) * y * ancho / 2)
        m.tubo(pts, 0.0022, "laton", seg=6, cerrado=True, pesos=pes)
        m.tubo([c - lado * alto * .5 + fuera * .002, c + fuera * .0042, c + lado * alto * .58 + fuera * .002],
               [0.0014, 0.0017, 0.0009], "laton", seg=5, pesos=pes)

    # ---------- puño del guante: campana de cuero que monta sobre la muñeca
    def puno(u, v, capa):
        th = u * math.tau
        pico = 0.013 * max(0.0, math.cos(th - math.radians(30))) ** 3
        t = L - 0.030 + (0.026 + pico) * v - 0.030 * (1 - v)
        o = 0.0012 + 0.0062 * v ** 2.2 + capa * 0.0024
        return b.sup(t, th, o)
    m.placa(puno, 24, 4, 0.0024, "puno", pesos=lambda p: {"antebrazo": .75, "mano": .25}
            if p[1] > L - 0.035 else {"antebrazo": 1.0})

    # ---------- brazal: tres láminas superpuestas
    def lamina(t0, t1, a0, a1, off, pico0, pico1, nu=16, nv=7):
        am = (a0 + a1) / 2

        def fn(u, v, capa):
            th = math.radians(a0 + (a1 - a0) * u)
            s = 2 * u - 1
            centro = max(0.0, 1 - abs(math.degrees(th) - 62) / 75)
            ini = t0 + pico0 * (1 - centro ** 1.3)
            fin = t1 + pico1 * centro ** 2.2 - 0.006 * s * s
            t = ini + (fin - ini) * v
            borde = max(arma.suave(.8, 1.0, abs(s)), arma.suave(.74, 1.0, abs(2 * v - 1)))
            cresta = math.exp(-((math.degrees(th) - 62) / 26) ** 2) * 0.0026
            o = off + cresta + borde * 0.0016 + capa * 0.0032
            if capa and borde > .99:
                o -= 0.0007
            return b.sup(t, th, o)
        m.placa(fn, nu, nv, 0.0032, "hierro", pesos=w_ante)
        return fn

    k = L / 0.265
    a_ = lamina(0.100 * k, 0.144 * k, -70, 182, 0.0046, 0.004, 0.006, nu=18, nv=5)
    c_ = lamina(0.190 * k, 0.224 * k, -48, 164, 0.0042, -0.002, 0.014, nu=14, nv=5)
    p_ = lamina(0.134 * k, 0.198 * k, -82, 192, 0.0080, 0.006, 0.013, nu=18, nv=7)
    # remaches
    for fn, puntos in ((a_, ((.08, .5), (.92, .5), (.34, .18), (.66, .18))),
                       (p_, ((.07, .2), (.07, .78), (.93, .2), (.93, .78))),
                       (c_, ((.09, .5), (.91, .5)))):
        for u, v in puntos:
            p = fn(u, v, 1)
            t = p[1]
            m.domo(p, nz(p - b.eje(t)), 0.0036, 0.0028, "laton", seg=7, pesos=w_ante)
    # canal rúnico sobre la cresta, entre dos rieles
    th_c, medio = math.radians(62), math.radians(7.0)
    t0, t1 = 0.141 * k, 0.203 * k

    def sobre(u, v, extra):
        t = t0 + (t1 - t0) * v
        th = th_c + medio * (2 * u - 1) * (1 - .55 * abs(2 * v - 1) ** 4)
        return b.sup(t, th, 0.0080 + 0.0026 + 0.0032 + extra)
    m.rejilla(lambda u, v: sobre(u, v, 0.0004), 4, 10, "canal", pesos=w_ante,
              medidas=(0.009, t1 - t0), voltear=True)
    glifos = [  # (u en [-1,1], v en [0,1]) por glifo
        [((0, 0), (0, 1)), ((0, 1), (.8, .7)), ((.8, .7), (0, .45))],
        [((-.8, 0), (.8, 1)), ((.8, 0), (-.8, 1))],
        [((0, 0), (0, 1)), ((-.8, .75), (0, .45)), ((.8, .75), (0, .45))],
        [((0, 0), (.8, .5)), ((.8, .5), (0, 1)), ((0, 1), (-.8, .5)), ((-.8, .5), (0, 0))],
    ]
    for i, g in enumerate(glifos):
        for p0, p1 in g:
            ps = [sobre(.5 + .36 * (p0[0] + (p1[0] - p0[0]) * f), .09 + i * .215 + .17 * (p0[1] + (p1[1] - p0[1]) * f), 0.0010)
                  for f in (0, .5, 1)]
            m.tubo(ps, [0.0003, 0.00062, 0.0003], "runa", seg=4, pesos=w_ante)
    for u in (0.0, 1.0):
        m.tubo([sobre(u, v, 0.0014) for v in np.linspace(0, 1, 9)], 0.0019, "laton", seg=5, pesos=w_ante)
    for v, s in ((0.0, -1), (1.0, 1)):
        p = sobre(.5, v, 0.0012)
        m.domo(p, nz(p - b.eje(p[1])), 0.0046, 0.0034, "laton", seg=8, pesos=w_ante)

    # ---------- correas y hebillas
    for t in (0.120 * k, 0.176 * k):
        correa(t, 0.015, 0.0030, 0.0010)
        hebilla(t, math.radians(214), 0.019, 0.022, 0.0050, w_ante)
    w_m = pesos_de(b.sup(L - 0.012, math.radians(90), 0))
    w_m = {"antebrazo": .55, "mano": .45}
    correa(L - 0.012, 0.015, 0.0030, 0.0050, pes=w_m)
    hebilla(L - 0.012, math.radians(100), 0.019, 0.019, 0.0090, w_m)

    # ---------- manga de lana arremangada
    def manga(u, v):
        th = u * math.tau
        t = -0.11 + v * 0.195
        base = b.radio(max(t, 0.06), th)
        pl = 0.0032 * math.sin(t * 150 + 1.8 * math.sin(th * 2 + 1)) + 0.0022 * math.sin(th * 3 + t * 55)
        r = base + 0.0105 + pl + 0.006 * arma.suave(0.02, -0.08, t) - 0.004 * arma.suave(0.06, 0.085, t)
        e = b.eje(t)
        return e + np.array((math.cos(th), 0, math.sin(th))) * r

    m.rejilla(manga, 26, 16, "manga", cerrado_u=True, pesos=w_ante, voltear=True)
    for t, off, rc, fase in ((0.062, 0.0145, 0.0098, 0.0), (0.081, 0.0120, 0.0084, 2.4)):
        def rollo(u, v, t=t, off=off, rc=rc, fase=fase):
            th = u * math.tau
            a = v * math.tau
            tt = t + 0.0045 * math.sin(th * 2 + fase) + 0.002 * math.sin(th * 5 + fase * 2)
            rr = rc * (1 + .22 * math.sin(th * 3 + fase))
            return b.sup(tt + math.cos(a) * rr * 1.15, th, off + math.sin(a) * rr)
        m.rejilla(rollo, 26, 7, "rollo", cerrado_u=True, pesos=w_ante)

    # ---------- tachas en los nudillos
    for d in DEDOS[1:]:
        a = b.J[f"{d}_1"]
        o = Vector(a + np.array((0, -0.004, 0)))
        hit = b.bvh.ray_cast(o, Vector((1, 0, 0)), 0.05)
        if hit[0] is None:
            continue
        p = np.array(hit[0])
        m.domo(p - np.array((0.0008, 0, 0)), (1, 0.05, 0), 0.0050, 0.0032, "hierro_tacha", seg=7,
               pesos=pesos_de(p))
    return m


# ================================================================ pintura
def pintores(b):
    J = b.J
    lin = arma.hexc

    huesos = []  # (dedo, idx, a, b, dorso, acumulado)
    for n, d in enumerate(DEDOS):
        acum = 0.0
        for i in (1, 2, 3):
            a = J[f"{d}_{i}"]
            fin = J[f"{d}_{i + 1}"] if i < 3 else J[f"{d}_fin"]
            ax = nz(fin - a)
            dorso = np.array((0.55, -0.1, 0.83)) if d == "pulgar" else np.array((1.0, 0, 0))
            dorso = nz(dorso - ax * (dorso @ ax))
            huesos.append((n, i, a, fin, ax, dorso, acum))
            acum += float(np.linalg.norm(fin - a))

    def guante(c):
        P, N = c["P"], c["N"]
        n = len(P)
        # hueso de dedo más cercano
        mejor = np.full(n, 9.0)
        cual = np.zeros(n, int)
        for k, (_, _, a, fin, *_) in enumerate(huesos):
            d, _s = arma.dist_segmentos(P, [(a, fin)])
            m = d < mejor
            mejor[m], cual[m] = d[m], k
        dedo = np.array([h[0] for h in huesos])[cual]
        seg = np.array([h[1] for h in huesos])[cual]
        A = np.array([h[2] for h in huesos])[cual]
        AX = np.array([h[4] for h in huesos])[cual]
        DO = np.array([h[5] for h in huesos])[cual]
        LEN = np.array([np.linalg.norm(h[3] - h[2]) for h in huesos])[cual]
        S0 = np.array([h[6] for h in huesos])[cual]
        t = ((P - A) * AX).sum(1)
        s = ((P - A) * DO).sum(1)                  # >0 lado dorsal
        s_ax = S0 + t                              # longitud recorrida desde el nudillo
        libre = np.where(dedo == 0, seg >= 2, (seg >= 2) | (t > 0.014))
        en_dedo = (libre & (mejor < 0.016)).astype(np.float32)

        macro = arma.fbm(P, 0.022, 3, 1)
        fino = arma.fbm(P, 0.004, 2, 7)
        borde_c, _ = arma.celdas(P, 0.0016, 3)
        arruga, _ = arma.celdas(P + (arma.ruido(P, .006, 9) * .004)[:, None], 0.0045, 5)

        base = lin("493429")
        col = arma.mix(base, lin("624736"), arma.suave(.45, .75, macro))
        col = arma.mix(col, lin("2f221d"), arma.suave(.55, .25, macro))
        rug = np.full(n, 0.60, np.float32)
        h = 0.00016 * np.minimum(borde_c * 2.4, 1) + 0.00022 * np.minimum(arruga * 3, 1) * arma.ruido(P, .014, 4)
        col = col * (0.90 + 0.20 * fino)[:, None]
        col = col * (0.86 + 0.14 * np.minimum(borde_c * 3, 1))[:, None]

        yz = P.copy()
        yz[:, 0] = 0
        dorsal = arma.suave(.25, .6, N[:, 0])
        palmar = arma.suave(.25, .6, -N[:, 0])
        en_mano = arma.suave(b.L - 0.012, b.L + 0.012, P[:, 1])

        def plano(p):
            return np.array((0, p[1], p[2]))

        hilo = np.zeros(n, np.float32)
        surco = np.zeros(n, np.float32)

        # parche de palma
        pc = b.G + np.array((0, -0.004, -0.004))
        q = (np.abs((P[:, 1] - pc[1]) / 0.040) ** 3.2 + np.abs((P[:, 2] - pc[2] + (P[:, 1] - pc[1]) * .25) / 0.040) ** 2.4) ** .4
        q = q + (arma.ruido(P, .02, 17) - .5) * .10
        parche = arma.suave(1.04, .96, q) * palmar * (1 - en_dedo)
        col = arma.mix(col, lin("6e5540") * (0.8 + .4 * macro)[:, None], parche)
        brillo = parche * arma.suave(.9, .2, q) * arma.suave(.35, .65, macro)
        col = arma.mix(col, lin("8c7257"), brillo * .45)
        rug -= brillo * .18
        h += parche * 0.0007
        dq = np.abs(q - .86) * 0.040
        hilo = np.maximum(hilo, np.clip(1 - (dq / .0008) ** 2, 0, 1) * palmar * (1 - en_dedo)
                          * (np.sin(np.arctan2(P[:, 2] - pc[2], P[:, 1] - pc[1]) * 52) > -.3))

        # refuerzo de nudillos
        nud = [J[f"{d}_1"] + np.array((0, -0.004, 0)) for d in DEDOS[1:]]
        d_n, _s = arma.dist_segmentos(yz, [(plano(nud[0] + (0, 0, .006)), plano(nud[0]))] +
                                      [(plano(x), plano(y)) for x, y in zip(nud, nud[1:])])
        refuerzo = arma.suave(.0142, .0128, d_n) * arma.suave(.15, .45, N[:, 0])
        col = arma.mix(col, lin("241b19") * (0.8 + .5 * macro)[:, None], refuerzo)
        h += refuerzo * 0.0013 + arma.suave(.0135, .006, d_n) * dorsal * 0.0006
        for r in (.0114, .0158):
            m = np.clip(1 - ((d_n - r) / .00085) ** 2, 0, 1) * arma.suave(.15, .45, N[:, 0])
            ang = P[:, 2] + P[:, 1] * .7
            hilo = np.maximum(hilo, m * (((ang / .0042) % 1) < .66))
        surco = np.maximum(surco, np.clip(1 - ((d_n - .0136) / .001) ** 2, 0, 1) * dorsal)

        # los tres nervios del dorso
        for d1, d2 in zip(DEDOS[1:], DEDOS[2:]):
            a = (J[f"{d1}_1"] + J[f"{d2}_1"]) / 2 + np.array((0, -0.018, 0))
            z_fin = b.muneca[2] + (a[2] - b.muneca[2]) * .42
            fin = np.array((0, b.muneca[1] + 0.022, z_fin))
            d_l, s_l = arma.dist_segmentos(yz, [(plano(a), plano(fin))])
            vale = dorsal * (1 - en_dedo)
            cresta = np.exp(-(d_l / .0017) ** 2) * vale
            h += cresta * 0.0010
            col = arma.mix(col, lin("82593b"), cresta * .5)
            surco = np.maximum(surco, np.clip(1 - ((d_l - .0026) / .0009) ** 2, 0, 1) * vale)
            hilo = np.maximum(hilo, np.clip(1 - ((d_l - .0034) / .0008) ** 2, 0, 1) * vale
                              * (((s_l / .0045) % 1) < .66))

        # costuras laterales de los dedos (fuelle)
        lat = en_dedo * arma.suave(.0005, .004, mejor - np.abs(s))
        surco = np.maximum(surco, np.clip(1 - (s / .0009) ** 2, 0, 1) * lat)
        h += np.exp(-((np.abs(s) - .0015) / .0009) ** 2) * lat * 0.00055
        hilo = np.maximum(hilo, np.clip(1 - ((np.abs(s + .0001) - .0021) / .00075) ** 2, 0, 1) * lat
                          * (((s_ax / .0036) % 1) < .64))
        # parches sobre la primera falange y capuchones en las yemas
        banda = en_dedo * (seg == 1) * (dedo != 0) * dorsal * arma.suave(.010, .0125, t) * arma.suave(.004, .0065, LEN - t)
        col = arma.mix(col, lin("2b201d") * (0.8 + .5 * macro)[:, None], banda)
        h += banda * 0.0008
        capu = (seg == 3) * (mejor < .016) * arma.suave(.0005, .0025, t + (s * .35))
        col = arma.mix(col, lin("2e221e") * (0.8 + .5 * macro)[:, None], capu)
        h += capu * 0.0005
        anillo = (seg == 3) * (mejor < .016) * np.exp(-((t + s * .35 - .0036) / .0008) ** 2)
        hilo = np.maximum(hilo, anillo * ((((P[:, 2] + P[:, 0]) / .0034) % 1) < .62))
        # costura del pulgar
        tb = J["pulgar_1"] + np.array((-0.008, 0.012, -0.004))
        dt = np.abs(np.linalg.norm(P - tb, axis=1) - 0.031)
        zona = (dedo != 0) | (seg == 1)
        vale = zona * (1 - en_dedo) * en_mano
        surco = np.maximum(surco, np.clip(1 - (dt / .0011) ** 2, 0, 1) * vale)
        hilo = np.maximum(hilo, np.clip(1 - ((dt - .0026) / .0008) ** 2, 0, 1) * vale
                          * ((((P[:, 2] * 1.3 + P[:, 1] + P[:, 0]) / .0042) % 1) < .64))

        # pliegues en las articulaciones
        pl = np.zeros(n, np.float32)
        ond = (arma.ruido(P, .007, 11) - .5) * .0022
        for centro, val, amp in ((0.0, seg >= 2, 1.0), (LEN, seg < 3, 1.0)):
            x = t - centro + ond
            for dx, a in ((-.0042, .7), (0.0, 1.0), (.0040, .6)):
                pl += a * np.exp(-((x - dx) / .00095) ** 2) * val * amp
        pl *= en_dedo * np.where(s > 0, .85, 1.0) * arma.suave(.015, .007, mejor - .002)
        h -= pl * 0.00065
        h += np.exp(-((t + ond) / .008) ** 2) * (seg >= 2) * dorsal * en_dedo * 0.0004
        col = col * (1 - .30 * np.clip(pl, 0, 1))[:, None]
        # pliegues de la muñeca
        w = P[:, 1] - b.L + (arma.ruido(P, .012, 13) - .5) * .008
        mu = sum(a * np.exp(-((w - d) / .0014) ** 2) for d, a in ((-.002, .8), (.008, 1.0), (.017, .6)))
        mu *= arma.suave(.35, .65, arma.ruido(P, .02, 14))
        h -= mu * 0.0007
        col = col * (1 - .25 * np.clip(mu, 0, 1))[:, None]
        # guantelete: cuero más oscuro y grueso en el antebrazo
        ante = arma.suave(b.L - .022, b.L - .030, P[:, 1])
        col = arma.mix(col, lin("3d2a1f") * (0.75 + .55 * macro)[:, None], ante)

        # desgaste: puntas y nudillos
        punta = np.full(n, 9.0)
        for d in DEDOS:
            punta = np.minimum(punta, np.linalg.norm(P - J[f"{d}_fin"], axis=1))
        roce = arma.fbm(P, 0.0035, 3, 21)
        gas = arma.suave(.026, .008, punta) * arma.suave(.42, .62, roce)
        gas = np.maximum(gas, np.exp(-(t / .007) ** 2) * (seg >= 2) * dorsal * en_dedo * arma.suave(.45, .7, roce))
        gas = np.maximum(gas, refuerzo * arma.suave(.55, .75, roce) * arma.suave(.009, .002, d_n))
        col = arma.mix(col, lin("a17c55"), gas * .8)
        rug += gas * .14
        col = col * (1 - .18 * arma.suave(.03, .012, punta) * (1 - gas))[:, None]

        col = col * (1 - .55 * surco)[:, None]
        h -= surco * 0.0006
        col = arma.mix(col, lin("b49a70") * (0.8 + .4 * fino)[:, None], np.clip(hilo * 1.3, 0, 1) * .95)
        h += hilo * 0.00070
        rug = rug + hilo * .15
        col *= (0.46 + 0.54 * c["ao"] ** 1.3)[:, None]
        col *= (1.0 + 0.10 * N[:, 2] + 0.05 * N[:, 0])[:, None]
        return dict(c=col, r=np.clip(rug, .3, .9), m=0.0, h=h)

    def cuero(tono, borde_col):
        def f(c):
            P = c["P"]
            macro = arma.fbm(P, 0.018, 3, 31)
            g, _ = arma.celdas(P, 0.0019, 8)
            col = arma.mix(lin(tono) * .75, lin(tono) * 1.35, arma.suave(.3, .72, macro))
            col = col * (0.85 + .15 * np.minimum(g * 3, 1))[:, None]
            e = arma.suave(.0026, .0006, c["borde"]) * arma.suave(.35, .65, arma.fbm(P, .005, 2, 33))
            col = arma.mix(col, lin(borde_col), e * .85)
            h = 0.00018 * np.minimum(g * 2.5, 1)
            # pespunte junto a cada canto
            st = np.clip(1 - ((c["borde"] - .0032) / .0007) ** 2, 0, 1)
            st *= ((((P[:, 0] + P[:, 2]) * 1.4 / .0040) % 1) < .62)
            col = arma.mix(col, lin("a98e62"), st * .85)
            h = h + st * .00045 - arma.suave(.0009, 0, np.abs(c["borde"] - .0032)) * .0002
            col *= (0.45 + 0.55 * c["ao"])[:, None]
            return dict(c=col, r=0.62 - .12 * e, m=0.0, h=h)
        return f

    def metal(base, claro, oscuro, filo, martillado=1.0, grabado=False):
        def f(c):
            P, N = c["P"], c["N"]
            n = len(P)
            macro = arma.fbm(P, 0.020, 3, 41)
            col = arma.mix(lin(base), lin(claro), arma.suave(.55, .85, macro) * .8)
            col = arma.mix(col, lin(oscuro), arma.suave(.45, .2, macro) * .8)
            rug = 0.46 + .18 * (arma.fbm(P, .006, 2, 43) - .5)
            abol, cid = arma.celdas(P, 0.0085, 12)
            h = martillado * 0.00026 * np.minimum(abol * 1.4, 1)
            col = col * (0.90 + .2 * cid * martillado + (1 - martillado) * .1)[:, None]
            # rayones finos en dos direcciones
            ray = np.zeros(n, np.float32)
            for sem, eje in ((51, (1.0, .35, .2)), (52, (-.3, .5, 1.0))):
                e = nz(np.array(eje))
                e2 = nz(np.cross(e, (0.3, 1, 0.1)))
                e3 = np.cross(e, e2)
                q = np.stack([P @ e, P @ e2, P @ e3], 1)
                v = arma.ruido(q, (0.016, 0.0009, 0.0009), sem)
                ray = np.maximum(ray, arma.suave(.80, .93, v) * arma.suave(.45, .6, arma.ruido(P, .012, sem + 5)))
            col = arma.mix(col, lin(filo), ray * .45)
            h = h - ray * 0.00012
            rug = rug - ray * .1
            # grabado: doble filete paralelo al canto
            if grabado:
                g = np.exp(-((c["borde"] - .0056) / .00075) ** 2)
                col = col * (1 - .6 * g)[:, None]
                h = h - g * 0.0006
                col = arma.mix(col, lin(filo), np.exp(-((c["borde"] - .0068) / .0006) ** 2) * .35)
            ch = arma.fbm(P, 0.0045, 3, 55)
            canto = arma.suave(.0046, .0012, c["borde"] + (ch - .5) * .006)
            col = arma.mix(col, lin(filo) * (0.85 + .3 * ch)[:, None], canto)
            rug = rug - canto * .14
            h = h - arma.suave(.62, .75, ch) * arma.suave(.0035, .001, c["borde"]) * 0.0006
            mugre = np.clip(arma.suave(.011, .001, c["hueco"]) + arma.suave(.85, .4, c["ao"]), 0, 1) \
                * arma.suave(.3, .7, arma.fbm(P, .008, 2, 57))
            col = arma.mix(col, lin("2b1f18"), mugre * .75)
            rug = rug + mugre * .35
            met = 0.85 - mugre * .45
            col *= (0.55 + 0.45 * c["ao"])[:, None]
            col *= (1.0 + 0.08 * N[:, 2])[:, None]
            return dict(c=col, r=np.clip(rug, .22, .85), m=met, h=h)
        return f

    def lana(rollo):
        def f(c):
            P = c["P"]
            th = c["A"][:, 0] * math.tau
            macro = arma.fbm(P, 0.028, 3, 61)
            base = lin("3a4a4f" if not rollo else "46575a")
            col = arma.mix(base * .72, base * 1.25, arma.suave(.3, .72, macro))
            u = th * 0.047
            y = P[:, 1]
            trama = np.sin((u + y) * math.tau / .0024) * np.sin((u - y) * math.tau / .0024)
            trama2 = arma.ruido(np.stack([u, y, u * 0], 1), (.0011, .0046, 1), 63)
            col = col * (0.90 + .10 * trama + .18 * (trama2 - .5))[:, None]
            pelusa = arma.fbm(P, .0022, 2, 65)
            col = arma.mix(col, lin("77898a"), arma.suave(.66, .82, pelusa) * .35)
            h = 0.00028 * trama + 0.00018 * pelusa
            if rollo:
                a = c["A"][:, 1]
                d = np.abs(a - .28) * .055
                st = np.clip(1 - (d / .0011) ** 2, 0, 1) * (((u / .0065) % 1) < .55)
                col = arma.mix(col, lin("9c8a66"), st)
                h += st * .0006 - np.exp(-(np.abs(a - .72) * .055 / .0012) ** 2) * .0008
            col *= (0.35 + 0.65 * c["ao"] ** 1.2)[:, None]
            col *= (1.0 + 0.10 * c["N"][:, 2])[:, None]
            return dict(c=col, r=0.93, m=0.0, h=h)
        return f

    def canal(c):
        P = c["P"]
        col = lin("20141a") * (0.7 + .7 * arma.fbm(P, .005, 2, 71))[:, None]
        col *= (0.5 + 0.5 * c["ao"])[:, None]
        return dict(c=col, r=0.55, m=0.3, h=0.0003 * arma.fbm(P, .004, 2, 72))

    def runa(c):
        e = arma.mix(lin("ff2fb3"), lin("ffb0e2"), arma.suave(.4, .8, arma.fbm(c["P"], .006, 2, 73)))
        return dict(c=e, r=0.3, m=0.0, e=e)

    return {"guante": guante, "correa": cuero("40291b", "8a6844"), "puno": cuero("36241c", "9a7650"),
            "hierro": metal("6b727e", "89909b", "474b55", "c6cad0", 1.0, True),
            "hierro_tacha": metal("666c76", "7f858e", "3e424a", "bcc0c6", .4),
            "laton": metal("94713f", "b08c52", "5a4228", "ecca86", .3),
            "manga": lana(False), "rollo": lana(True), "canal": canal, "runa": runa}


# ================================================================ rig y poses
def ejes_reposo(b, lado):
    """Cabeza, cola y base (x, y, z) de cada hueso en reposo, en Blender, para lado 'r'/'l'."""
    sg = 1 if lado == "r" else -1
    off = np.array((0.2 * sg, 0, 0))

    def M(p):
        return np.array((p[0] * sg, p[1], p[2])) + off
    codo = np.zeros(3)
    out = {"antebrazo": (M(codo), M(b.muneca), M(b.muneca) - M(codo), np.array((sg, 0, 0.0)))}
    palma = np.array((-sg, 0, 0.0))
    y_mano = np.array((0, 1.0, 0))
    out["mano"] = (M(b.muneca), M(b.muneca + (0, 0.085, 0)), y_mano, None)
    for d in DEDOS:
        for i in (1, 2, 3):
            a = M(b.J[f"{d}_{i}"])
            c = M(b.J[f"{d}_{i + 1}"] if i < 3 else b.J[f"{d}_fin"])
            y = nz(c - a)
            p = nz(np.array((-sg * 0.45, 0.15, -0.9))) if d == "pulgar" else palma
            x = nz(np.cross(y, p))  # +giro en X flexiona hacia la palma
            out[f"{d}_{i}"] = (a, c, y, np.cross(x, y))
    return out


def crear_rig(b):
    arm = bpy.data.armatures.new("esqueleto")
    ob = bpy.data.objects.new("esqueleto", arm)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    for lado in "rl":
        ej = ejes_reposo(b, lado)
        for h in HUESOS:
            a, c, y, z = ej[h]
            e = arm.edit_bones.new(f"{h}.{lado}")
            e.head, e.tail = Vector(a), Vector(c)
            if h == "mano":  # X = lado del pulgar (contrato con viewmodel.gd)
                sg = 1 if lado == "r" else -1
                e.align_roll(Vector((-sg, 0, 0)))
            else:
                e.align_roll(Vector(z))
            if h == "mano":
                e.parent = arm.edit_bones[f"antebrazo.{lado}"]
            elif h != "antebrazo":
                d, i = h.split("_")
                e.parent = arm.edit_bones[f"mano.{lado}" if i == "1" else f"{d}_{int(i) - 1}.{lado}"]
    bpy.ops.object.mode_set(mode="OBJECT")
    return ob


def pesar(ob, m, rig, lado):
    grupos = {}
    for i, w in enumerate(m.w):
        top = sorted(w.items(), key=lambda x: -x[1])[:4]
        s = sum(x for _, x in top) or 1
        for h, x in top:
            nombre = f"{h}.{lado}"
            g = grupos.get(nombre) or grupos.setdefault(nombre, ob.vertex_groups.new(name=nombre))
            g.add([i], x / s, "REPLACE")
    ob.parent = rig
    ob.modifiers.new("arm", "ARMATURE").object = rig


class Manos:
    """FK de los dedos del brazo derecho y ajuste de la mano a un mango."""

    def __init__(self, b):
        self.b = b
        ej = ejes_reposo(b, "r")
        self.h = {d: [b.J[f"{d}_{i}"] for i in (1, 2, 3)] + [b.J[f"{d}_fin"]] for d in DEDOS}
        self.x = {}
        for d in DEDOS:
            for i in (1, 2, 3):
                _, _, y, z = ej[f"{d}_{i}"]
                self.x[d, i] = nz(np.cross(y, z))
        self.palma = np.array((-1.0, 0, 0))

    def giros(self, d, q):
        """q = [(flex, abrir, torsión) x3] en grados -> rotaciones relativas al reposo (matrices)."""
        out = []
        for i in range(3):
            flex, abrir, tor = q[i]
            y = nz(self.h[d][i + 1] - self.h[d][i])
            R = Rotation.from_rotvec(self.palma * math.radians(abrir)) * \
                Rotation.from_rotvec(self.x[d, i + 1] * math.radians(flex)) * \
                Rotation.from_rotvec(y * math.radians(tor))
            out.append(R.as_matrix())
        return out

    def fk(self, d, q):
        g = self.giros(d, q)
        h = self.h[d]
        pts, R = [h[0]], np.eye(3)
        for i in range(3):
            R = R @ g[i]
            pts.append(pts[-1] + R @ (h[i + 1] - h[i]))
        return pts

    def agarrar(self, radio, centro=None, eje=(0, 0, 1.0), dedos=DEDOS[1:], maximos=(88, 100, 72), abrir=None):
        """Cierra cada dedo hasta tocar un cilindro (centro, eje, radio)."""
        c = self.b.G if centro is None else centro
        e = nz(np.asarray(eje, float))
        grosor = (0.0098, 0.0092, 0.0084)

        def dist(p):
            v = p - c
            return np.linalg.norm(v - e * (v @ e))
        res = {}
        for d in dedos:
            q = [[0, 0, 0], [0, 0, 0], [0, 0, 0]]
            if abrir:
                q[0][1] = abrir.get(d, 0)
            for j in range(3):
                for ang in range(0, maximos[j] + 1, 2):
                    q[j][0] = ang
                    if j < 2:  # lo que sigue se deja semiflexionado
                        q[j + 1][0] = ang * .35
                    pts = self.fk(d, q)
                    muestras = [pts[j] + (pts[j + 1] - pts[j]) * s for s in (.55, .8, 1.0)]
                    if min(dist(p) for p in muestras) <= radio + grosor[j]:
                        break
            res[d] = q
        return res

    def pulgar(self, objetivo_punta, objetivo_medio, reg=1.0, centro=None, radio=None, eje=(0, 0, 1.0)):
        c = self.b.G if centro is None else centro
        e = nz(np.asarray(eje, float))

        def q_de(x):
            return [[x[0], x[1], x[2]], [x[3], 0, 0], [x[4], 0, 0]]

        def res(x):
            pts = self.fk("pulgar", q_de(x))
            r = list((pts[3] - objetivo_punta) * 100) + list((pts[2] - objetivo_medio) * 60)
            r += list(x * np.array((.006, .012, .02, .012, .012)) * reg)
            if radio is not None:
                for p in (pts[2], (pts[2] + pts[3]) / 2, pts[3], (pts[1] + pts[2]) / 2):
                    v = p - c
                    r.append(max(0, radio + 0.0095 - np.linalg.norm(v - e * (v @ e))) * 500)
            return np.array(r)
        sol = least_squares(res, np.array((10, 0, 0, 15, 15.0)),
                            bounds=([-35, -55, -45, -10, -10], [70, 55, 45, 70, 80]))
        return q_de(sol.x)


def definir_poses(b):
    mn = Manos(b)
    G = b.G

    def fl(*f, abrir=0, tor=0):
        return [[f[0], abrir, tor], [f[1], 0, 0], [f[2], 0, 0]]
    z_i = mn.fk("indice", mn.agarrar(R_MANGO)["indice"])[2][2]

    def cerrar(radio, **kw):
        q = mn.agarrar(radio, **kw)
        q["pulgar"] = mn.pulgar(np.array((G[0] - radio - .006, G[1] + radio * .55, z_i - .004)),
                                np.array((G[0] - radio - .012, G[1] - radio * .7, z_i + .010)),
                                radio=radio)
        return q
    poses = {}
    poses["agarre"] = cerrar(R_MANGO)
    poses["escudo"] = cerrar(0.0145)
    punio = mn.agarrar(0.004, centro=G + np.array((0.002, 0, 0)), maximos=(84, 104, 70))
    punio["pulgar"] = mn.pulgar(np.array((G[0] - .016, G[1] + .022, punio and mn.fk("indice", punio["indice"])[2][2] - .006)),
                                np.array((G[0] - .022, G[1] - .004, b.J["indice_1"][2] + .008)))
    poses["punio"] = punio
    poses["relajada"] = {"indice": fl(14, 22, 12, abrir=-1), "medio": fl(24, 34, 18), "anular": fl(32, 42, 22, abrir=1),
                         "menique": fl(36, 48, 28, abrir=3), "pulgar": [[8, 4, 0], [12, 0, 0], [18, 0, 0]]}
    poses["abierta"] = {"indice": fl(-4, 3, 2, abrir=-7), "medio": fl(0, 4, 3, abrir=-1), "anular": fl(3, 7, 4, abrir=5),
                        "menique": fl(4, 10, 6, abrir=12), "pulgar": [[-12, -14, 0], [-4, 0, 0], [-4, 0, 0]]}
    poses["conjuro"] = {"indice": fl(0, 22, 18, abrir=-8), "medio": fl(22, 46, 32, abrir=-1),
                        "anular": fl(46, 62, 40, abrir=4), "menique": fl(16, 30, 24, abrir=13),
                        "pulgar": [[-8, -18, 0], [20, 0, 0], [22, 0, 0]]}
    cuerda = {"indice": fl(4, 74, 62, abrir=-2), "medio": fl(8, 80, 66), "anular": fl(14, 84, 64),
              "menique": fl(58, 80, 54)}
    cuerda["pulgar"] = [[24, 6, 0], [34, 0, 0], [30, 0, 0]]
    poses["cuerda"] = cuerda
    v = mn.agarrar(0.008, dedos=["indice"], maximos=(30, 46, 30))
    v.update(mn.agarrar(0.0085, dedos=["medio"]))
    v.update({"anular": fl(62, 86, 54), "menique": fl(68, 90, 56)})
    pi = mn.fk("indice", v["indice"])
    v["pulgar"] = mn.pulgar(np.array((G[0] - .013, G[1] + .010, pi[2][2] + .002)),
                            np.array((G[0] - .021, G[1] - .016, pi[2][2] + .012)), radio=0.008)
    poses["varita"] = v
    return mn, poses


def rotaciones_locales(rig, mn, pose, lado):
    """{hueso: Quaternion} local para aplicar la pose definida en el brazo derecho."""
    out = {}
    S = np.diag((-1.0, 1, 1))
    for d, q in pose.items():
        for i, R in enumerate(mn.giros(d, q), 1):
            if lado == "l":
                R = S @ R @ S
            B = np.array(rig.data.bones[f"{d}_{i}.{lado}"].matrix_local.to_3x3())
            out[f"{d}_{i}.{lado}"] = Matrix((B.T @ R @ B).tolist()).to_quaternion()
    return out


def aplicar(rig, mn, pose):
    for lado in "rl":
        for h, q in rotaciones_locales(rig, mn, pose, lado).items():
            pb = rig.pose.bones[h]
            pb.rotation_mode = "QUATERNION"
            pb.rotation_quaternion = q


def animar(rig, mn, poses):
    ad = rig.animation_data_create()
    for nombre, pose in poses.items():
        ac = bpy.data.actions.new(nombre)
        ad.action = ac
        aplicar(rig, mn, pose)
        for h in [f"{d}_{i}.{s}" for s in "rl" for d in DEDOS for i in (1, 2, 3)]:
            rig.pose.bones[h].keyframe_insert("rotation_quaternion", frame=1)
        ranura = ad.action_slot
        ad.action = None
        pista = ad.nla_tracks.new()
        pista.name = nombre
        tira = pista.strips.new(nombre, 1, ac)
        tira.action_slot = ranura
        pista.mute = True
    for pb in rig.pose.bones:
        pb.rotation_quaternion = (1, 0, 0, 0)


# ================================================================ vistas (misma matemática que viewmodel.gd)
def mano_godot(lado, pos, rot_deg):
    R = Matrix.Rotation(math.radians(rot_deg[1]), 3, "Y") @ Matrix.Rotation(math.radians(rot_deg[0]), 3, "X") \
        @ Matrix.Rotation(math.radians(rot_deg[2]), 3, "Z")
    return R, Vector(pos)


def colocar(rig, lado, pos, rot_deg):
    """Ubica antebrazo y mano como Viewmodel._drive_bones; devuelve (base, origen) del agarre en Blender."""
    sg = 1 if lado == "r" else -1
    R, p = mano_godot(lado, pos, rot_deg)
    muneca = p + R @ Vector((0.022 * sg, -0.006, 0.076))
    codo = Vector((0.40 * sg, -0.55, -0.12)).lerp(muneca + Vector((0.12 * sg, -0.22, 0.25)), 0.35)
    y = (muneca - codo).normalized()
    z = R.col[0] * sg
    z = (z - y * z.dot(y)).normalized()
    largo = (rig.data.bones[f"mano.{lado}"].head_local - rig.data.bones[f"antebrazo.{lado}"].head_local).length

    def matriz(x, yy, zz, o):
        M = Matrix((C_GB @ x, C_GB @ yy, C_GB @ zz)).transposed().to_4x4()
        M.translation = C_GB @ o
        return M
    rig.pose.bones[f"antebrazo.{lado}"].matrix = matriz(y.cross(z), y, z, muneca - y * largo)
    bpy.context.view_layer.update()
    rig.pose.bones[f"mano.{lado}"].matrix = matriz(R.col[1], -R.col[2], -R.col[0], muneca)
    bpy.context.view_layer.update()
    Mb = (C_GB @ R @ C_GB.transposed()).to_4x4()
    Mb.translation = C_GB @ p
    return Mb


def escena_luces(mundo="2a2c36"):
    sc = bpy.context.scene
    w = sc.world or bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (*[x ** 2.2 for x in arma.hexc(mundo)], 1)
    bg.inputs[1].default_value = 1.0
    for d, color, e in (((-0.5, -0.6, 1.0), (1.0, .78, .55), 3.2), ((1.0, 0.3, 0.3), (.35, .5, 1.0), 2.4),
                        ((-0.2, -1.0, 0.1), (.7, .7, .8), .8)):
        l = bpy.data.lights.new("s", "SUN")
        l.color, l.energy, l.angle = color, e, math.radians(12)
        o = bpy.data.objects.new("s", l)
        sc.collection.objects.link(o)
        o.rotation_euler = Vector(d).normalized().to_track_quat("Z", "Y").to_euler()
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 4
    sc.view_settings.view_transform = "AgX"


def camara(pos, mira, fov_v, res):
    sc = bpy.context.scene
    cam = bpy.data.cameras.new("c")
    cam.sensor_fit = "VERTICAL"
    cam.angle_y = math.radians(fov_v)
    cam.clip_start = 0.02
    o = bpy.data.objects.new("c", cam)
    sc.collection.objects.link(o)
    o.location = pos
    o.rotation_euler = (Vector(mira) - Vector(pos)).to_track_quat("-Z", "Y").to_euler()
    sc.camera = o
    sc.render.resolution_x, sc.render.resolution_y = res


def render(ruta, muestras=48):
    bpy.context.scene.cycles.samples = muestras
    bpy.context.scene.render.filepath = ruta
    bpy.ops.render.render(write_still=True)


def traer_arma(nombre, M):
    ruta = os.path.join(RAIZ, f"assets/models/armas/{nombre}.glb")
    if not os.path.exists(ruta):
        return []
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=ruta)
    nuevos = [o for o in bpy.data.objects if o not in antes]
    for o in nuevos:
        if o.parent is None:
            o.matrix_world = M @ o.matrix_world
    return nuevos


def vistas(rig, mn, poses, cuales):
    os.makedirs(PREV, exist_ok=True)
    escena_luces()
    base = {"r": ((0.24, -0.21, -0.48), (-34, 8, 16)), "l": ((-0.25, -0.27, -0.46), (10, -20, -20))}
    if "fps" in cuales:
        for nombre, der, izq, arma_id in (
                ("fps_espada", ("agarre", base["r"]), ("relajada", base["l"]), "espada_hierro"),
                ("fps_conjuro", ("agarre", base["r"]),
                 ("conjuro", ((-0.17, -0.15, -0.47), (55, 55, -10))), "espada_hierro")):
            quitar = []
            aplicar(rig, mn, poses[der[0]])
            for h, q in rotaciones_locales(rig, mn, poses[izq[0]], "l").items():
                rig.pose.bones[h].rotation_quaternion = q
            M = colocar(rig, "r", *der[1])
            colocar(rig, "l", *izq[1])
            quitar = traer_arma(arma_id, M)
            camara((0, 0, 0), (0, 1, 0), 75, (1000, 562))
            render(f"{PREV}/{nombre}.png")
            for o in quitar:
                bpy.data.objects.remove(o)
    if "cerca" in cuales:
        for pb in rig.pose.bones:
            pb.matrix_basis = Matrix()
        aplicar(rig, mn, poses["relajada"])
        bpy.data.objects["brazo_l"].hide_render = True
        for nombre, pos, mira in (("cerca_dorso", (0.78, 0.0, 0.22), (0.2, 0.22, 0.02)),
                                  ("cerca_palma", (-0.30, 0.55, 0.16), (0.2, 0.26, 0.01))):
            camara(pos, mira, 38, (900, 620))
            render(f"{PREV}/{nombre}.png", 40)
        bpy.data.objects["brazo_l"].hide_render = False
    if "poses" in cuales:
        bpy.data.objects["brazo_l"].hide_render = True
        rutas = []
        sc = bpy.context.scene
        for nombre, pose in poses.items():
            for pb in rig.pose.bones:
                pb.matrix_basis = Matrix()
            aplicar(rig, mn, pose)
            for j, (pos, mira) in enumerate((((-0.12, 0.60, 0.30), (0.19, 0.33, 0.0)),
                                             ((0.60, 0.50, 0.20), (0.2, 0.33, 0.0)))):
                camara(pos, mira, 24, (330, 300))
                ruta = f"/tmp/pose_{nombre}_{j}.png"
                render(ruta, 16)
                rutas.append((nombre, ruta))
        from PIL import Image, ImageDraw
        hoja = Image.new("RGB", (330 * 4, 300 * 4))
        for i, (nombre, ruta) in enumerate(rutas):
            im = Image.open(ruta).convert("RGB")
            ImageDraw.Draw(im).text((6, 4), nombre, fill=(255, 255, 255))
            hoja.paste(im, ((i % 4) * 330, (i // 4) * 300))
        hoja.save(f"{PREV}/poses.png")
        bpy.data.objects["brazo_l"].hide_render = False


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tex", type=int, default=2048)
    ap.add_argument("--vistas", default="fps")
    ap.add_argument("--sin-glb", action="store_true")
    a = ap.parse_args(sys.argv[1:])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    b = Brazo()
    m = armar(b)
    print("tris por brazo:", m.tris(), "antebrazo m:", round(b.L, 3))
    der = m.objeto("brazo_r")
    arma.empaquetar(der, m)
    bpy.data.objects.remove(der)
    der = m.objeto("brazo_r", (0.2, 0, 0))
    mats = arma.pintar(der, m, pintores(b), a.tex, "fp_brazo", ao_size=min(1024, a.tex),
                       emisivos=(("runa", "runa_brazal", 3.0),))
    izq = m.objeto("brazo_l", (-0.2, 0, 0), espejo=True)
    for mt in mats:
        izq.data.materials.append(mt)
    for o in (izq,):
        idx = np.zeros(len(der.data.polygons), np.int32)
        der.data.polygons.foreach_get("material_index", idx)
        o.data.polygons.foreach_set("material_index", idx)
    rig = crear_rig(b)
    pesar(der, m, rig, "r")
    pesar(izq, m, rig, "l")
    for lado, sg in (("r", 1), ("l", -1)):
        e = arma.vacio(f"agarre.{lado}", (0, 0, 0))
        e.parent, e.parent_type, e.parent_bone = rig, "BONE", f"mano.{lado}"
        M = Matrix.Translation(Vector((b.G[0] * sg + 0.2 * sg, b.G[1], b.G[2])))
        bpy.context.view_layer.update()
        e.matrix_world = M
    mn, poses = definir_poses(b)
    animar(rig, mn, poses)
    if not a.sin_glb:
        arma.exportar([rig], SALIDA, animaciones=True, modo="NLA_TRACKS")
        print("GLB", SALIDA, os.path.getsize(SALIDA) // 1024, "KB")
    for p in rig.animation_data.nla_tracks:
        p.mute = True
    vistas(rig, mn, poses, a.vistas.split(","))


if __name__ == "__main__":
    main()
