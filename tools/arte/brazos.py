"""Brazos en primera persona por piezas (piel, mangas y guantes por familia de armadura), rig y poses.

  flock /tmp/pesado.lock nice -n 5 python tools/arte/brazos.py [--tex 512] [--esc .5] [--vistas piezas,mezclas,anillos] [--solo cuero]
Sale assets/models/fp/brazos.glb, anillos.glb (anillos.py) y fp_<atlas>_{albedo,normal,orm,mascara}.png.
Espacio de trabajo (Blender): codo en el origen, +Y hacia la mano, +Z pulgar, +X dorso (brazo derecho).
El izquierdo es el espejo: comparten atlas.
"""
import argparse
import math
import os
import sys

import bpy
import cv2
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from mathutils import Matrix, Quaternion, Vector
from mathutils.bvhtree import BVHTree
from scipy.optimize import least_squares
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(AQUI, "lib"), os.path.join(AQUI, "personajes")]
import anillos  # noqa: E402
import arma  # noqa: E402
import build  # noqa: E402
import mh  # noqa: E402

RAIZ = arma.RAIZ
SALIDA = os.path.join(RAIZ, "assets/models/fp/brazos.glb")
FP = os.path.dirname(SALIDA)
PREV = "/home/claude/prev/brazos"
D_ANILLO = 0.022  # el anillo va a esta distancia de la cabeza de anular_1
RADIOS = {}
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
        self.N = self._normales(P)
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
# Capas (metros sobre el brazo desnudo): guante en la mano 1-7 mm, manga ajustada 2-4 mm y termina en L-.015,
# puños y brazales 5.5-14 mm, manga acampanada >= 17 mm donde hay brazal. Cualquier manga va con cualquier guante.
ATLAS = {"piel": ["piel_mano", "piel_antebrazo", "manga_base"]}
ATLAS.update({f: [f"manga_{f}_0", f"manga_{f}_1", f"guantes_{f}_0", f"guantes_{f}_1"] for f in ("tunica", "cuero", "placas")})
W_ANTE = {"antebrazo": 1.0}


class Superficie:
    """Mano desnuda subdividida y decimada: base de la piel y de los guantes."""

    def __init__(self, b, tris):
        caras = [(f, uv) for f, uv in zip(b.F, b.uv) if max(b.P[i][1] for i in f) > b.L - 0.06]
        ids = sorted({i for f, _ in caras for i in f})
        re = {v: k for k, v in enumerate(ids)}
        me = bpy.data.meshes.new("s")
        me.from_pydata([tuple(b.P[i]) for i in ids], [], [[re[i] for i in f] for f, _ in caras])
        me.uv_layers.new(name="UVMap").data.foreach_set("uv", [float(c) for _, uv in caras for p in uv for c in p])
        ob = bpy.data.objects.new("s", me)
        bpy.context.scene.collection.objects.link(ob)
        grupos = [ob.vertex_groups.new(name=h) for h in HUESOS]
        for k, i in enumerate(ids):
            for j, x in enumerate(b.W[i]):
                if x > 0.01:
                    grupos[j].add([k], float(x), "REPLACE")
        bpy.context.view_layer.objects.active = ob
        sub = ob.modifiers.new("s", "SUBSURF")
        sub.levels = 1
        bpy.ops.object.modifier_apply(modifier=sub.name)
        n = sum(len(p.vertices) - 2 for p in ob.data.polygons)
        ob.modifiers.new("t", "TRIANGULATE")
        dec = ob.modifiers.new("d", "DECIMATE")
        dec.ratio = min(1.0, tris / n)
        for mod in list(ob.modifiers):
            bpy.ops.object.modifier_apply(modifier=mod.name)
        me = ob.data
        me.update()
        self.V = np.array([v.co for v in me.vertices], float)
        self.N = np.array([v.normal for v in me.vertices], float)
        self.F = [list(p.vertices) for p in me.polygons]
        uvl = me.uv_layers[0].data
        self.uv = [[tuple(uvl[i].uv) for i in p.loop_indices] for p in me.polygons]
        nombres = [g.name for g in ob.vertex_groups]
        self.w = [{nombres[g.group]: g.weight for g in v.groups if g.weight > 0.01} for v in me.vertices]
        bpy.data.objects.remove(ob)


class Taller:
    def __init__(self, b):
        self.b = b
        self.piel = Superficie(b, 4400)
        self.base = Superficie(b, 2950)
        self.kd = cKDTree(b.P)
        J = b.J
        self.dedos = []  # (n, seg, a, fin, eje, dorso, lateral, acumulado, largo)
        for n, d in enumerate(DEDOS):
            acum = 0.0
            for i in (1, 2, 3):
                a = J[f"{d}_{i}"]
                fin = J[f"{d}_{i + 1}"] if i < 3 else J[f"{d}_fin"]
                ax = nz(fin - a)
                dorso = np.array((0.55, -0.1, 0.83)) if d == "pulgar" else np.array((1.0, 0, 0))
                dorso = nz(dorso - ax * (dorso @ ax))
                largo = float(np.linalg.norm(fin - a))
                self.dedos.append((n, i, a, fin, ax, dorso, np.cross(ax, dorso), acum, largo))
                acum += largo
        self.bvh = BVHTree.FromPolygons([tuple(p) for p in self.piel.V], self.piel.F)

    def pesos(self, p):
        i = self.kd.query(p)[1]
        return {HUESOS[j]: float(x) for j, x in enumerate(self.b.W[i]) if x > 0.01}

    def punto(self, t, th, off):
        return self.b.sup(t, th, off)

    def radio(self, t, th):
        return self.b.radio(max(t, 0.06), th)

    def mano(self, m, sup, off, kind):
        """Cáscara de la mano: off(V) devuelve metros a lo largo de la normal."""
        V = sup.V + sup.N * np.broadcast_to(off(sup.V), len(sup.V))[:, None]
        m.agregar(V, sup.F, kind, [[(u + 30, v) for u, v in f] for f in sup.uv], pesos=sup.w)

    def manga(self, m, perfil, kind, nu=24, deforma=None, pesos=None, arco=(0.0, math.tau), dr=None):
        """Revolución sobre el brazo: perfil [(t, off)]; deforma(t, th) suma radio, dr(t, th) corre t."""
        T = np.array([p[0] for p in perfil])
        O = [p[1] for p in perfil]
        cerrado = arco[1] - arco[0] > math.tau - 1e-6
        n = len(perfil) - 1

        def fn(u, v):
            k = min(int(v * n + 1e-6), n - 1)
            f = v * n - k
            th = arco[0] + (arco[1] - arco[0]) * u
            t = T[k] + (T[k + 1] - T[k]) * f
            a = O[k](th) if callable(O[k]) else O[k]
            c = O[k + 1](th) if callable(O[k + 1]) else O[k + 1]
            off = a + (c - a) * f
            if deforma:
                off += deforma(t, th)
            if dr:
                t += dr(t, th)
            r = self.b.radio(max(t, 0.06), th) + off
            return self.b.eje(t) + np.array((math.cos(th), 0, math.sin(th))) * r
        if pesos is None:
            def pesos(p):
                return self.pesos(p) if p[1] > 0.15 else W_ANTE
        lu = (arco[1] - arco[0]) * 0.036
        lv = float(sum(math.hypot(T[k + 1] - T[k], (O[k + 1](0) if callable(O[k + 1]) else O[k + 1])
                                  - (O[k](0) if callable(O[k]) else O[k])) for k in range(n)))
        m.rejilla(fn, nu, n, kind, cerrado_u=cerrado, pesos=pesos, voltear=True, medidas=(lu, max(lv, 1e-3)))

    def cordon(self, m, t, off, radio, kind, nu=24, seg=6, onda=0.0, fase=0.0, arco=(0.0, math.tau)):
        """Cordón alrededor del brazo (rebordes, ribetes, rollos)."""
        cerrado = arco[1] - arco[0] > math.tau - 1e-6
        n = nu if cerrado else nu + 1
        ths = np.linspace(arco[0], arco[1], n, endpoint=not cerrado)
        pts = [self.punto(t + onda * math.sin(th * 2 + fase), th, off) for th in ths]
        m.tubo(pts, radio, kind, seg=seg, cerrado=cerrado, pesos=self.pesos(pts[0]) if t > 0.2 else W_ANTE,
               normal=lambda i: nz(pts[i % len(pts)] - self.b.eje(pts[i % len(pts)][1])))

    def hebilla(self, m, t, th, off, ancho=0.017, alto=0.018, kind="oro"):
        b = self.b
        c = b.sup(t, th, off)
        fuera = nz(c - b.eje(t))
        lado = np.cross(fuera, (0, 1, 0))
        pts = []
        for i in range(12):
            a = i / 12 * math.tau
            x, y = math.cos(a), math.sin(a)
            x, y = math.copysign(abs(x) ** .55, x), math.copysign(abs(y) ** .55, y)
            pts.append(c + lado * x * alto / 2 + np.array((0, 1, 0)) * y * ancho / 2)
        w = self.pesos(c)
        m.tubo(pts, 0.0017, kind, seg=5, cerrado=True, pesos=w)
        m.tubo([c - lado * alto * .5 + fuera * .001, c + fuera * .003, c + lado * alto * .56 + fuera * .001],
               [0.0012, 0.0014, 0.0008], kind, seg=4, pesos=w)

    def correa(self, m, t, ancho, off, kind="correa", th_hebilla=215, grosor=0.0022):
        h = ancho / 2
        self.manga(m, [(t - h, off - .002), (t - h * .8, off + grosor * .8), (t, off + grosor * .6),
                       (t + h * .8, off + grosor), (t + h, off - .002)], kind, nu=22)
        self.hebilla(m, t, math.radians(th_hebilla), off + grosor + .0012, ancho=ancho + .003)

    def remache(self, m, t, th, off, r=0.0030, kind="oro"):
        p = self.punto(t, th, off)
        m.domo(p, nz(p - self.b.eje(t)), r, r * .75, kind, seg=6, pesos=self.pesos(p))

    def gema_dorso(self, m, y, z, off, r, kind="gema", engarce="oro"):
        hit = self.bvh.ray_cast(Vector((0.08, y, z)), Vector((-1, 0, 0)), 0.12)
        p = np.array((hit[0][0] + off, y, z))
        w = self.pesos(p)
        m.domo(p, (1, 0, 0), r * 1.45, r * .35, engarce, seg=10, pesos=w)
        m.domo(p + (r * .25, 0, 0), (1, 0, 0), r, r * .75, kind, seg=7, pesos=w)

    def rayo_dedo(self, k, t, a):
        """Radio de la piel en el dedo k a t metros de la articulación, ángulo a desde el dorso."""
        _, _, p, _, ax, dorso, lat, _, _ = self.dedos[k]
        o = p + ax * t
        d = dorso * math.cos(a) + lat * math.sin(a)
        hit = self.bvh.ray_cast(Vector(o), Vector(d), 0.03)
        return o, d, min(hit[3], 0.0125) if hit[0] is not None else 0.0095

    def lama(self, m, k, t0, t1, off, kind, arco=118, nu=6, borde=0.0022):
        """Lámina de guantelete sobre una falange, rígida con su hueso."""
        d, i = self.dedos[k][0], self.dedos[k][1]
        filas = [(t0, off - .0022), (t0 + .0009, off + borde * .35), (t1 - .0012, off + borde), (t1, off - .001)]

        def fn(u, v):
            j = min(int(v * 3), 2)
            f = v * 3 - j
            t = filas[j][0] + (filas[j + 1][0] - filas[j][0]) * f
            o = filas[j][1] + (filas[j + 1][1] - filas[j][1]) * f
            a = math.radians(arco) * (2 * u - 1)
            c, dire, r = self.rayo_dedo(k, t, a)
            return c + dire * (r + o - 0.0006 * abs(2 * u - 1) ** 4)
        m.rejilla(fn, nu, 3, kind, pesos={f"{DEDOS[d]}_{i}": 1.0})

    def placa_dorso(self, m, y0, y1, z0, z1, off, kind, nu=10, nv=4):
        """Lámina sobre el dorso de la mano (z0..z1 pueden variar con v)."""
        def fn(u, v):
            y = y0 + (y1 - y0) * v
            a = z0(v) if callable(z0) else z0
            c = z1(v) if callable(z1) else z1
            z = a + (c - a) * u
            hit = None
            for k in range(8):
                hit = self.bvh.ray_cast(Vector((0.08, y + 0.004 * (1 - abs(2 * u - 1)), z * (1 - k * .08))), Vector((-1, 0, 0)), 0.12)
                if hit[0] is not None:
                    break
            borde = max(arma.suave(.8, 1.0, abs(2 * u - 1)), arma.suave(.6, 1.0, abs(2 * v - 1)))
            o = off * (1 - .7 * borde) + 0.001 + 0.0012 * (v > .72) * (1 - borde)
            x = hit[0][0] if hit[0] is not None else 0.0
            return np.array((x + o, y + 0.004 * (1 - abs(2 * u - 1)), z))
        m.rejilla(fn, nu, nv, kind, pesos=self.pesos, voltear=True)


def p_antebrazo(tl, m):
    L = tl.b.L
    tl.manga(m, [(t, -0.0005) for t in np.linspace(0.02, L - 0.022, 16)] + [(L - 0.012, -0.0018)], "piel", nu=26)


def p_mano(tl, m):
    tl.mano(m, tl.piel, lambda V: 0.0006, "piel")


def pliegues(amp, t):
    def f(t_, th):
        junta = math.exp(-((t_ - 0.02) / 0.05) ** 2)
        return (amp * (0.5 * math.sin(t_ * 190 + 2.2 * math.sin(th * 2 + t)) + 0.35 * math.sin(th * 3 + t_ * 70))
                * (0.25 + 1.6 * junta))
    return f


def ajustada(tl, m, kind, off=0.003, amp=0.0008, sem=0.0, holgura=0.007, dobladillo=True, nv=26):
    """Manga ceñida de -0.11 a L-0.015 (2-4 mm desde t=0.09)."""
    fin = tl.b.L - 0.015
    ts = np.concatenate([np.linspace(-0.11, 0.09, nv // 2), np.linspace(0.102, fin - 0.010, nv // 2 - 3)])
    perfil = [(float(t), off + holgura * float(arma.suave(0.095, -0.02, t))) for t in ts]
    perfil += ([(fin - 0.009, off + .0006), (fin - 0.007, off + .001), (fin - 0.001, off + .0009), (fin, 0.0008)]
               if dobladillo else [(fin, off)])

    def deforma(t, th):
        return float(np.clip(pliegues(amp, sem)(t, th), -0.001 if t > .09 else -.004, 0.001 if t > .09 else .005))
    tl.manga(m, perfil, kind, nu=26, deforma=deforma)


def p_manga_base(tl, m):
    def deforma(t, th):
        pl = 0.0032 * math.sin(t * 150 + 1.8 * math.sin(th * 2 + 1)) + 0.0022 * math.sin(th * 3 + t * 55)
        return pl + 0.006 * float(arma.suave(0.02, -0.08, t)) - 0.004 * float(arma.suave(0.05, 0.075, t))
    tl.manga(m, [(float(t), 0.0105) for t in np.linspace(-0.11, 0.07, 14)] + [(0.074, 0.004)], "lino", nu=26,
             deforma=deforma, pesos=W_ANTE)
    for t, off, rc, fase in ((0.054, 0.0135, 0.0092, 0.0), (0.072, 0.0108, 0.0078, 2.4)):
        def fn(u, v, t=t, off=off, rc=rc, fase=fase):
            th, a = u * math.tau, v * math.tau
            tt = t + 0.004 * math.sin(th * 2 + fase) + 0.0018 * math.sin(th * 5 + fase * 2)
            rr = rc * (1 + .22 * math.sin(th * 3 + fase))
            return tl.punto(tt + math.cos(a) * rr * 1.1, th, off + math.sin(a) * rr)
        m.rejilla(fn, 26, 7, "rollo", cerrado_u=True, pesos=W_ANTE)


def p_manga_tunica_0(tl, m):
    ajustada(tl, m, "lana", off=0.0031, amp=0.0012, sem=1.0, holgura=0.010)


def p_manga_tunica_1(tl, m):
    fin = tl.b.L - 0.020
    ajustada(tl, m, "forro", off=0.0025, amp=0.0003, holgura=0.0015, nv=14)

    def cae(o, k):  # la boca cuelga hacia el lado del meñique y la palma
        return lambda th: o + k * max(0.0, math.cos(th - math.radians(232))) ** 2

    def pl(t, th):
        k = float(arma.suave(0.05, fin, t))
        return 0.0045 * k * math.sin(th * 7 + 1.0) + pliegues(0.0012, 2.0)(t, th) * (1 - k)
    ext = [(-0.11, 0.015), (-0.06, 0.015), (-0.01, 0.014), (0.03, 0.015), (0.065, 0.018), (0.095, 0.0245),
           (0.125, cae(.0255, .001)), (0.155, cae(.027, .004)), (0.180, cae(.030, .008)), (0.205, cae(.034, .012)),
           (0.228, cae(.039, .017)), (fin, cae(.046, .020))]
    dentro = [(fin + .001, cae(.044, .019)), (fin - .001, cae(.042, .018)), (0.205, cae(.030, .011)),
              (0.155, cae(.0230, .004)), (0.095, 0.0195), (0.065, 0.0125), (0.05, 0.0100), (-0.02, 0.0085)]
    tl.manga(m, ext + dentro, "campana", nu=30, deforma=pl, pesos=W_ANTE)


def p_manga_cuero_0(tl, m):
    ajustada(tl, m, "tela", off=0.0029, amp=0.0008, sem=3.0)


def p_manga_cuero_1(tl, m):
    ajustada(tl, m, "tela_fina", off=0.0028, amp=0.0008, sem=4.0, holgura=0.009)
    for t, fase in ((0.012, 0.0), (0.038, 1.9), (0.066, 3.7)):  # fruncidos sobre el codo
        tl.cordon(m, t, 0.0048 + 0.005 * float(arma.suave(0.09, 0.0, t)), 0.0026, "tela_fina", nu=24, onda=0.005, fase=fase)


def p_manga_placas_0(tl, m):
    fin = tl.b.L - 0.015

    def acolchado(t, th):
        u = th * 0.036
        a, b_ = math.sin((u + t) * math.pi / 0.030), math.sin((u - t) * math.pi / 0.030)
        x = min(abs(a), abs(b_)) ** 0.5
        return (0.0010 if t > .09 else 0.003) * (x - 0.55)
    perfil = [(float(t), 0.0031 + 0.008 * float(arma.suave(0.09, -0.03, t))) for t in np.linspace(-0.11, fin - .008, 32)]
    perfil += [(fin - .007, 0.0038), (fin - .001, 0.0036), (fin, 0.001)]
    tl.manga(m, perfil, "acolchado", nu=32, deforma=acolchado)
    tl.cordon(m, fin - .0075, 0.0028, 0.0012, "tela", nu=28, seg=4)


def p_manga_placas_1(tl, m):
    ajustada(tl, m, "tela", off=0.0028, amp=0.0008, sem=6.0, nv=18)
    # láminas sobre el codo, cada una monta sobre la siguiente
    for i, (t0, t1, off) in enumerate(((0.030, 0.064, 0.0118), (0.056, 0.089, 0.0094))):
        arco = (math.radians(-95), math.radians(145))
        tl.manga(m, [(t0, off - .004), (t0 + .002, off), (t1 - .006, off + .0005), (t1 - .002, off + .0018), (t1, off - .002)],
                 "acero", nu=18, arco=arco, pesos=W_ANTE)
        tl.cordon(m, t1 - .002, off + .0014, 0.0015, "oro", nu=18, seg=5, arco=arco)
        for th in (-80, 130):
            tl.remache(m, t0 + .012, math.radians(th), off)

    def domo(u, v):  # codal (rejilla cuadrada llevada a disco: sin polo que ensucie la normal)
        x, y = 2 * u - 1, 2 * v - 1
        x, y = x * math.sqrt(1 - y * y / 2), y * math.sqrt(1 - x * x / 2)
        r = min(1.0, math.hypot(x, y))
        return tl.punto(0.004 + 0.034 * x, math.radians(10) + 1.15 * y,
                        0.0100 + 0.010 * (1 - r ** 2) + 0.0018 * (.7 < r < .95))
    m.rejilla(domo, 12, 12, "acero", pesos=W_ANTE)
    for k in range(6):
        a = k / 6 * math.tau
        tl.remache(m, 0.004 + 0.029 * math.cos(a), math.radians(10) + 0.98 * math.sin(a), 0.0135)


def cubre(tl, grosor, bajo=0.001):
    """Cáscara de guante: fina bajo la manga (t < L-0.02), `grosor` en la mano."""
    L = tl.b.L

    def off(V):
        return bajo + (grosor - bajo) * arma.suave(L - 0.022, L + 0.006, V[:, 1])
    return off


def p_guantes_tunica_0(tl, m):
    L = tl.b.L
    tl.mano(m, tl.base, cubre(tl, 0.0015), "g_venda")
    # vendas enrolladas en la muñeca: vueltas que montan una sobre otra
    for i, t in enumerate(np.linspace(L - 0.070, L - 0.008, 5)):
        o = 0.0068 + 0.0007 * (i % 2)
        inc = lambda t_, th, i=i: 0.006 * math.sin(th + i * 1.9)
        tl.manga(m, [(t - .0105, o - .0016), (t - .008, o), (t + .008, o + .0012), (t + .0105, o - .0014)],
                 "venda", nu=24, dr=inc)
        if i in (1, 3):
            tl.manga(m, [(t - .003, o + .0006), (t - .002, o + .0022), (t + .002, o + .0022), (t + .003, o + .0006)],
                     "tela", nu=24, dr=inc)
    # nudo y cabo suelto
    p = tl.punto(L - 0.040, math.radians(35), 0.0085)
    w = tl.pesos(p)
    m.domo(p, nz(p - tl.b.eje(p[1])), 0.0062, 0.0048, "venda", seg=8, pesos=w)
    for th, largo in ((48, 0.030), (20, 0.022)):
        m.tubo([p + (0.001, 0, 0), tl.punto(L - 0.040 - largo * .5, math.radians(th + 6), 0.0115),
                tl.punto(L - 0.040 - largo, math.radians(th + 14), 0.0105)], [0.0038, 0.0035, 0.0028], "venda",
               seg=6, aplana=0.35, normal=lambda i: (0, 0, 1), pesos=w)


def p_guantes_tunica_1(tl, m):
    L = tl.b.L
    tl.mano(m, tl.base, cubre(tl, 0.0013), "g_tela")
    t0 = L - 0.090
    tl.manga(m, [(t0, 0.0035), (t0 + .002, 0.0064), (t0 + .02, 0.0062), (L - .045, 0.0065), (L - .02, 0.0075),
                 (L - .004, 0.0085), (L + .006, 0.0100), (L + .012, 0.0118), (L + .011, 0.0095), (L - .004, 0.0052)],
             "puno_bordado", nu=30)
    for t, o in ((t0 + .003, 0.0066), (L - .040, 0.0071), (L + .012, 0.0112)):
        tl.cordon(m, t, o, 0.0017, "ribete", nu=28, seg=6)
    tl.gema_dorso(m, L + 0.040, 0.010, 0.0022, 0.0072)


def p_guantes_cuero_0(tl, m):
    L = tl.b.L
    tl.mano(m, tl.base, cubre(tl, 0.0022), "g_cuero0")
    t0 = L - 0.068
    tl.manga(m, [(t0, 0.0035), (t0 + .0015, 0.0072), (t0 + .010, 0.0066), (L - .02, 0.0062), (L - .006, 0.0066),
                 (L + .004, 0.0070), (L + .006, 0.0040)], "puno_cuero", nu=28)
    tl.cordon(m, t0 + .002, 0.0064, 0.0016, "correa", nu=26)
    tl.correa(m, L - 0.016, 0.013, 0.0072, th_hebilla=100)


def brazal(tl, m, t0, t1, off0, off1, kind, nv=10, nu=30):
    ts = np.linspace(t0 + .003, t1 - .003, nv)
    perfil = [(t0, 0.0035)] + [(float(t), off0 + (off1 - off0) * float(arma.suave(t0, t1, t))) for t in ts] + [(t1, 0.0042)]
    tl.manga(m, perfil, kind, nu=nu)


def p_guantes_cuero_1(tl, m):
    L = tl.b.L
    tl.mano(m, tl.base, cubre(tl, 0.0028), "g_cuero1")
    t0, t1 = 0.102, L + 0.002
    brazal(tl, m, t0, t1, 0.0085, 0.0062, "brazal_cuero")
    for t, o in ((t0 + .004, 0.0092), (t1 - .004, 0.0072)):
        tl.cordon(m, t, o, 0.0026, "borde_g", nu=30, seg=6)
    for t, o in ((0.138, 0.0092), (0.186, 0.0085), (0.232, 0.0078)):
        tl.correa(m, t, 0.0135, o, th_hebilla=95)
    for th in (-12, 40):
        tl.manga(m, [(t0 + .012, 0.0062), (t0 + .014, 0.0106), (t1 - .016, 0.0092), (t1 - .014, 0.0052)], "borde_g",
                 nu=2, arco=(math.radians(th), math.radians(th + 5)))
        for t in (0.118, 0.162, 0.210):
            tl.remache(m, t, math.radians(th + (13 if th > 0 else -8)), 0.0086)
    # placa de acero sobre los nudillos
    for d in DEDOS[1:]:
        k = 3 * (NUM[d] - 1)
        _, _, a, _, _, _, _, _, _ = tl.dedos[k]
        tl.gema_dorso(m, a[1] - 0.006, a[2], 0.0034, 0.0042, kind="acero", engarce="acero")


def p_guantes_placas_0(tl, m):
    L = tl.b.L
    tl.mano(m, tl.base, cubre(tl, 0.0028), "g_malla")
    guantelete(tl, m, 0.0040, articulado=False)
    # puño campana hacia el codo
    t0 = 0.125
    tl.manga(m, [(t0, 0.0100), (t0 + .001, 0.0137), (t0 + .008, 0.0128), (0.165, 0.0100), (0.205, 0.0072),
                 (L - .03, 0.0064), (L - .006, 0.0068), (L + .004, 0.0072), (L + .006, 0.0040)], "acero", nu=30)
    tl.cordon(m, t0 + .004, 0.0128, 0.0024, "acero", nu=28)
    tl.cordon(m, L - 0.014, 0.0072, 0.0030, "oro", nu=28)
    for th in range(0, 360, 45):
        tl.remache(m, t0 + .018, math.radians(th + 10), 0.0118, 0.0028, "acero")
    tl.correa(m, 0.185, 0.011, 0.0082, th_hebilla=205)


def p_guantes_placas_1(tl, m):
    L = tl.b.L
    tl.mano(m, tl.base, cubre(tl, 0.0030), "g_malla")
    guantelete(tl, m, 0.0046, articulado=True)
    t0 = 0.101
    # brazal: dos valvas y láminas de muñeca
    brazal(tl, m, t0, L - .030, 0.0112, 0.0080, "acero_grabado", nv=10)
    tl.cordon(m, t0 + .004, 0.0112, 0.0030, "borde_g", nu=30)
    tl.cordon(m, L - .032, 0.0080, 0.0030, "oro", nu=28)
    for i, t in enumerate((L - .022, L - .007, L + .005)):
        o = 0.0072 - i * 0.0004
        tl.manga(m, [(t - .009, o - .002), (t - .007, o + .0006), (t + .006, o + .0016), (t + .008, o - .0016)], "acero", nu=26)
    # cresta central con filetes dorados
    tl.manga(m, [(t0 + .014, 0.0090), (t0 + .020, 0.0138), (L - .048, 0.0106), (L - .042, 0.0070)], "acero",
             nu=4, arco=(math.radians(-13), math.radians(13)))
    for th in (-17, 17):
        pts = [tl.punto(float(t), math.radians(th), 0.0122 - 0.0028 * float(arma.suave(t0, L - .04, t)))
               for t in np.linspace(t0 + .012, L - .044, 7)]
        m.tubo(pts, 0.0016, "borde_g", seg=5, pesos=W_ANTE)
    for th in (-55, 55, 180):
        for t in (t0 + .020, L - .055):
            tl.remache(m, t, math.radians(th), 0.0100, 0.0030)


def guantelete(tl, m, off, articulado):
    b, J = tl.b, tl.b.J
    L = b.L
    for d in DEDOS:
        k = 3 * (NUM[d] - 1)
        lar = [tl.dedos[k + j][8] for j in range(3)]
        if d == "pulgar":
            tl.lama(m, k + 1, 0.001, lar[1] + .002, off - .0006, "acero", arco=105)
            tl.lama(m, k + 2, -0.001, lar[2] * .80, off - .001, "acero", arco=105)
            tl.lama(m, k, lar[0] * .45, lar[0] + .002, off - .0004, "acero", arco=100)
        else:
            ini = lar[0] * 0.40
            if articulado:
                med = (ini + lar[0]) / 2
                tl.lama(m, k, ini, med + .002, off, "acero")
                tl.lama(m, k, med, lar[0] + .0015, off + .0004, "acero")
            else:
                tl.lama(m, k, ini, lar[0] + .0015, off, "acero")
            tl.lama(m, k + 1, 0.0, lar[1] + .0015, off - .0006, "acero")
            tl.lama(m, k + 2, -0.001, lar[2] * .80, off - .001, "acero")
        # capuchón de la yema
        o, di, r = tl.rayo_dedo(k + 2, lar[2] * .80, 0)
        m.domo(o + di * (r + off - .0026), di, 0.0044, 0.0022, "acero", seg=6, pesos={f"{d}_3": 1.0})
    y_n = float(np.mean([J[f"{d}_1"][1] for d in DEDOS[1:]]))
    # guarda de nudillos y dos láminas sobre el dorso
    tl.placa_dorso(m, y_n - 0.018, y_n + 0.004, -0.034, 0.053, off + .0022, "acero", nu=14, nv=4)
    if articulado:
        tl.placa_dorso(m, L + 0.030, y_n - 0.012, -0.030, 0.042, off + .0006, "acero", nu=10, nv=4)
        tl.placa_dorso(m, L + 0.008, L + 0.038, -0.022, 0.033, off + .0016, "acero", nu=10, nv=3)
    else:
        tl.placa_dorso(m, L + 0.010, y_n - 0.012, -0.026, 0.038, off + .001, "acero", nu=10, nv=5)
    for d in DEDOS[1:]:
        a = J[f"{d}_1"]
        tl.gema_dorso(m, a[1] - 0.007, a[2], off + .0024, 0.0040, kind="acero", engarce="oro" if articulado else "acero")
    if articulado:
        tl.gema_dorso(m, L + 0.045, 0.008, off + .0020, 0.0068)


HACER = dict(piel_mano=p_mano, piel_antebrazo=p_antebrazo)
HACER.update({k[2:]: v for k, v in list(globals().items()) if k.startswith(("p_manga_", "p_guantes_"))})


# ================================================================ pintura
# Máscara de armadura.gdshader: R tela, G ribete/bordado/gemas (ambas en gris, luminancia lineal 0.25), B metal y cuero.
def pintores(tl):
    b = tl.b
    lin = arma.hexc
    J = b.J
    mix, suave = arma.mix, arma.suave

    def cil(P):
        t = P[:, 1]
        k = suave(0.3, 1.0, t / b.L)
        th = np.arctan2(P[:, 2] - b.centro_muneca[1] * k, P[:, 0] - b.centro_muneca[0] * k)
        return t, th, th * 0.036

    def campo(P):
        """Coordenadas del dedo más cercano a cada punto."""
        n = len(P)
        mejor, cual = np.full(n, 9.0), np.zeros(n, int)
        for k, h in enumerate(tl.dedos):
            d, _ = arma.dist_segmentos(P, [(h[2], h[3])])
            m = d < mejor
            mejor[m], cual[m] = d[m], k
        col = lambda i: np.array([h[i] for h in tl.dedos])[cual]
        A, AX = col(2), col(4)
        t = ((P - A) * AX).sum(1)
        s = ((P - A) * col(5)).sum(1)
        w = ((P - A) * col(6)).sum(1)
        dedo, seg, largo = col(0), col(1), col(8)
        libre = np.where(dedo == 0, seg >= 2, (seg >= 2) | (t > 0.014))
        en = (libre & (mejor < 0.017)).astype(np.float32)
        return dict(d=mejor, t=t, s=s, w=w, sax=col(7) + t, dedo=dedo, seg=seg, largo=largo, en=en)

    def final(c, col, r, m, h, g=None, ao=0.55):
        col = col * (1 - ao + ao * c["ao"] ** 1.3)[:, None] * (1.0 + 0.08 * c["N"][:, 2])[:, None]
        out = dict(c=col, r=np.clip(r, .2, .95), m=m, h=h)
        if g is not None:
            out["g"] = g
        return out

    def puntada(d, s, paso=.0038, ancho=.00065):
        return np.clip(1 - (d / ancho) ** 2, 0, 1) * (((s / paso) % 1) < .62)

    # ---------------- piel
    def piel(c):
        P, N = c["P"], c["N"]
        n = len(P)
        f = campo(P)
        t_, th, u = cil(P)
        macro, medio, fino = arma.fbm(P, 0.02, 3, 101), arma.fbm(P, 0.006, 2, 102), arma.fbm(P, 0.0016, 2, 103)
        col = np.tile(lin("a87862"), (n, 1)) * (0.93 + .14 * macro)[:, None]
        col = mix(col, lin("a4665a"), suave(.48, .72, medio) * .35)
        col = mix(col, lin("b98e6c"), suave(.5, .75, arma.fbm(P, .011, 2, 104)) * .30)
        col = col * (0.955 + .09 * fino)[:, None]
        palma = suave(.15, .6, -N[:, 0]) * suave(b.L - .005, b.L + .025, P[:, 1])
        col = mix(col, lin("bd8673") * (0.92 + .16 * medio)[:, None], palma * .75)
        dorsal = suave(.1, .55, N[:, 0])
        grano, _ = arma.celdas(P, 0.0014, 105)
        h = 0.00007 * np.minimum(grano * 2.5, 1) + 0.00006 * fino
        rug = 0.58 + .08 * (medio - .5) - .06 * palma
        # venas del dorso y del antebrazo
        warp = P + (arma.ruido(P, .025, 106) - .5)[:, None] * .016
        vena = suave(.09, 0.0, np.abs(arma.ruido(warp, (.016, .05, .016), 107) - .5)) \
            * np.maximum(dorsal * (P[:, 1] < 0.362), suave(.0, .5, -N[:, 0]) * (P[:, 1] < b.L)) * (1 - f["en"])
        col = mix(col, lin("8b7268"), vena * .32)
        h += vena * 0.00018
        # tendones
        for d in DEDOS[1:]:
            a = J[f"{d}_1"] + np.array((0.008, -0.006, 0))
            dt, _ = arma.dist_segmentos(P, [(a, b.muneca + (0.02, 0.012, (a[2]) * .35))])
            h += np.exp(-(dt / .0024) ** 2) * dorsal * 0.00022 * (1 - f["en"])
        # nudillos y articulaciones: rojizos y con pliegues
        ond = (arma.ruido(P, .006, 108) - .5) * .0016
        pl, nud = np.zeros(n, np.float32), np.zeros(n, np.float32)
        lado_dorso = suave(-.001, .0045, f["s"])
        cerca = suave(.0155, .010, f["d"])
        for x, val in ((f["t"], f["seg"] >= 2), (f["t"] - f["largo"], (f["seg"] < 3))):
            v = val * cerca
            nud = np.maximum(nud, np.exp(-(x / .0065) ** 2) * v)
            for dx, a in ((-.0028, .6), (0.0, 1.0), (.0027, .55)):
                pl += a * np.exp(-((x + ond - dx) / .00055) ** 2) * v * lado_dorso * (f["en"] + .25)
            pl += 1.3 * np.exp(-((x + ond) / .0009) ** 2) * v * (1 - lado_dorso) * f["en"]
            pl += .9 * np.exp(-((x + ond - .0026) / .0007) ** 2) * v * (1 - lado_dorso) * f["en"]
        col = mix(col, lin("a35a4e"), nud * lado_dorso * .42)
        col = col * (1 - .11 * np.clip(pl, 0, 1))[:, None]
        h -= np.clip(pl, 0, 1.4) * 0.00024
        h += nud * lado_dorso * 0.0002
        # pliegues de la palma y de la muñeca
        for a, m_, z in ((( .352, .045), (.362, -.012), .0), ((.342, .043), (.342, -.028), .0), ((.343, .040), (.285, .004), .0)):
            p0, p1 = np.array((-.01, a[0], a[1])), np.array((-.01, m_[0], m_[1]))
            q = P.copy()
            q[:, 0] = -.01
            dl, _ = arma.dist_segmentos(q + np.array((0, 1, 0)) * ((arma.ruido(P, .02, 109) - .5) * .008)[:, None], [(p0, p1)])
            linea = np.exp(-(dl / .0009) ** 2) * palma * (1 - f["en"])
            col = col * (1 - .07 * linea)[:, None]
            h -= linea * 0.00018
        w = P[:, 1] - b.L + (arma.ruido(P, .012, 110) - .5) * .006
        mu = (np.exp(-((w - .004) / .0008) ** 2) + .7 * np.exp(-((w + .006) / .0007) ** 2)) * suave(.1, .5, -N[:, 0])
        col = col * (1 - .13 * mu)[:, None]
        h -= mu * 0.0002
        # yemas rosadas
        punta = np.full(n, 9.0)
        for d in DEDOS:
            punta = np.minimum(punta, np.linalg.norm(P - J[f"{d}_fin"], axis=1))
        col = mix(col, lin("b96e60"), suave(.022, .006, punta) * .4)
        # vello fino del antebrazo y lunares
        vello = suave(.80, .9, arma.ruido(P, (.0005, .0022, .0005), 111)) * dorsal * suave(b.L - .02, b.L - .06, P[:, 1])
        col = col * (1 - .16 * vello)[:, None]
        lunar = suave(.0017, .0010, np.linalg.norm(P - tl.punto(0.19, 0.6, 0), axis=1))
        col = mix(col, lin("5e3d2e"), lunar * .8)
        # uñas
        frac = f["t"] / f["largo"]
        ancho = np.where(f["dedo"] == 0, .0072, np.where(f["dedo"] == 4, .0048, .0058))
        q = np.sqrt((f["w"] / ancho) ** 2 + (np.abs(frac - .68) / .34) ** 4)
        base_u = (f["seg"] == 3) * suave(.0012, .0030, f["s"]) * (f["d"] < .015)
        una = suave(1.06, .94, q) * base_u
        curva = np.clip(1 - (f["w"] / ancho) ** 2, 0, 1)
        cu = mix(lin("b26a64"), lin("c98d84"), curva) * (0.96 + .08 * medio + .03 * np.sin(f["w"] * 7000))[:, None]
        cu = mix(cu, lin("dbbfae"), suave(.52, .40, frac) * suave(.7, .3, np.abs(f["w"]) / ancho) * .65)   # lúnula
        cu = mix(cu, lin("e6d9c4"), suave(.86, .92, frac - .06 * (f["w"] / ancho) ** 2))              # borde libre
        col = mix(col, cu, una)
        surco = np.exp(-((q - 1.08) / .09) ** 2) * base_u
        col = mix(col, lin("70443a"), surco * .8)
        h = h * (1 - una) + una * (0.00045 + 0.00025 * curva) - surco * 0.00028
        rug = rug * (1 - una) + .22 * una
        return final(c, col, rug, 0.0, h, ao=0.30)

    # ---------------- telas
    def tejido(base, paso, contraste=.11, borde=True, extra=None, kind="tela"):
        def f(c):
            P = c["P"]
            t, th, u = cil(P)
            macro = arma.fbm(P, 0.028, 3, 61)
            col = np.tile(lin(base), (len(P), 1)) * (0.86 + .28 * macro)[:, None]
            trama = np.sin((u + t) * math.tau / paso) * np.sin((u - t) * math.tau / paso)
            hilo = arma.ruido(np.stack([u, t, u * 0], 1), (paso * .45, paso * 2.6, 1), 63)
            hilo2 = arma.ruido(np.stack([u, t, u * 0], 1), (paso * 2.6, paso * .45, 1), 64)
            col = col * (1 + contraste * (trama * .7 + (hilo - .5) * .9 + (hilo2 - .5) * .9))[:, None]
            pelusa = arma.fbm(P, .0022, 2, 65)
            col = mix(col, col * 1.45 + .03, suave(.66, .82, pelusa) * .3)
            h = paso * (0.11 * trama + .07 * (hilo - .5)) + 0.00012 * pelusa
            g = None
            if borde:  # costura a lo largo y pespunte antes del dobladillo
                d = np.abs(np.angle(np.exp(1j * (th - math.radians(250))))) * .033
                sur = np.exp(-(d / .0009) ** 2)
                pt = np.maximum(puntada(np.abs(d - .0026), t), puntada(np.abs(t - (b.L - .027)), u))
                col = col * (1 - .35 * sur)[:, None]
                col = mix(col, col * 1.5 + .05, pt * .8)
                h = h - sur * .0006 + pt * .0004
            if extra:
                col, h, g = extra(c, col, h)
            return final(c, col, 0.93, 0.0, h, g)
        return f

    def acolchado(c, col, h):
        t, th, u = cil(c["P"])
        k = 0.030
        d = np.minimum(np.abs(((u + t) / k + .5) % 1 - .5), np.abs(((u - t) / k + .5) % 1 - .5)) * k / math.sqrt(2)
        sur = np.exp(-(d / .0011) ** 2)
        pt = puntada(np.abs(d - .0001), np.where(np.abs(((u + t) / k + .5) % 1 - .5) < np.abs(((u - t) / k + .5) % 1 - .5), u - t, u + t), .004, .0006)
        col = col * (1 - .42 * sur + .10 * suave(.002, .009, d))[:, None]
        col = mix(col, col * 1.7 + .06, pt * .8)
        return col, h - sur * .0005 + pt * .0003, None

    def campana(c, col, h):
        P = c["P"]
        t, th, u = cil(P)
        fin = b.L - .020
        g = np.zeros(len(P))
        for t0, t1, rombo in ((fin - .030, fin - .004, .020), (fin - .048, fin - .039, .009)):
            m = suave(t0 - .0008, t0 + .0008, t) * suave(t1 + .0008, t1 - .0008, t)
            v = (t - t0) / (t1 - t0) - .5
            uu = ((th * .055 / rombo) % 1) - .5
            q = np.abs(uu) + np.abs(v) * .8
            motivo = suave(.40, .34, q) * suave(.14, .20, q) + suave(.08, .04, q)
            filo = suave(.34, .40, np.abs(v))
            tono = lin("7d7d7d") * (1 + .75 * motivo + .55 * filo - .35 * suave(.028, 0, np.abs(np.abs(v) - .33)))[:, None]
            tono = tono * (1 + .16 * np.sin(t * 5200) * np.sin(u * 5200))[:, None]
            col = mix(col, tono, m)
            h = h * (1 - m) + m * (0.0008 + 0.0005 * np.clip(motivo + filo, 0, 1) + .00012 * np.sin(u * 6000))
            g = np.maximum(g, m)
        return col, h, g

    def venda(c):
        P = c["P"]
        t, th, u = cil(P)
        macro, fino = arma.fbm(P, 0.016, 3, 121), arma.fbm(P, .0018, 2, 122)
        col = mix(lin("8f8068"), lin("b9aa8c"), suave(.3, .75, macro))
        v = t + u * .18
        hil = np.sin(v * math.tau / .0016) * np.sin(u * math.tau / .0016)
        col = col * (1 + .10 * hil + .20 * (fino - .5))[:, None]
        col = mix(col, lin("5a4a38"), suave(.55, .75, arma.fbm(P, .009, 3, 123)) * .5)
        h = .00018 * hil + .0001 * fino
        hebra = suave(.83, .92, arma.ruido(P, (.0007, .006, .0007), 124))
        col = mix(col, lin("cfc3a8"), hebra * .5)
        return final(c, col, 0.9, 0.0, h)

    def g_venda(c):
        P = c["P"]
        t, th, u = cil(P)
        f = campo(P)
        o = venda(c)
        col, h = o["c"], o["h"]
        # vueltas diagonales: en los dedos siguen el eje, en la mano cruzan
        s = np.where(f["en"] > 0, f["sax"] + f["w"] * .55, P[:, 1] + np.where(P[:, 0] > -.01, 1, -1) * P[:, 2] * .8)
        paso = np.where(f["en"] > 0, .0105, .0165)
        x = (s / paso + (arma.ruido(P, .02, 125) - .5) * .35) % 1
        borde = np.exp(-((x - .06) / .07) ** 2)
        col = col * (1 - .34 * borde + .14 * suave(.5, .95, x))[:, None]
        h = h + 0.0007 * x - 0.0006 * borde
        yema = (f["seg"] == 3) * (f["d"] < .016) * suave(.55, .85, f["t"] / f["largo"])
        col = mix(col, col * np.array((.62, .55, .48), np.float32), yema * .8)
        return dict(c=col, r=0.9, m=0.0, h=h)

    def guante(tono, grano=1.0, cuero=True, refuerzo_t=None):
        def fn(c):
            P, N = c["P"], c["N"]
            n = len(P)
            f = campo(P)
            t_, th, u = cil(P)
            t, s, d = f["t"], f["s"], f["d"]
            macro, fino = arma.fbm(P, 0.022, 3, 1), arma.fbm(P, 0.004, 2, 7)
            col = np.tile(lin(tono), (n, 1))
            col = mix(col * .76, col * 1.25, suave(.3, .72, macro))
            col = col * (0.90 + 0.20 * fino)[:, None]
            h = np.zeros(n, np.float32)
            rug = np.full(n, 0.60 if cuero else .9, np.float32)
            if cuero:
                poro, _ = arma.celdas(P, 0.0016, 3)
                arr, _ = arma.celdas(P + (arma.ruido(P, .006, 9) * .004)[:, None], 0.0045, 5)
                h += 0.00016 * np.minimum(poro * 2.4, 1) + 0.0002 * np.minimum(arr * 3, 1) * arma.ruido(P, .014, 4)
                col = col * (0.86 + 0.14 * np.minimum(poro * 3, 1))[:, None]
            else:
                tr = np.sin((u + P[:, 1]) * math.tau / .0015) * np.sin((u - P[:, 1]) * math.tau / .0015)
                col = col * (1 + .09 * tr)[:, None]
                h += .00012 * tr
            en = f["en"]
            dorsal, palmar = suave(.25, .6, N[:, 0]), suave(.25, .6, -N[:, 0])
            en_mano = suave(b.L - 0.012, b.L + 0.012, P[:, 1])
            yz = P.copy()
            yz[:, 0] = 0
            plano = lambda p: np.array((0, p[1], p[2]))
            hilo = np.zeros(n, np.float32)
            surco = np.zeros(n, np.float32)
            gris = None
            # parche de palma
            pc = b.G + np.array((0, -0.004, -0.004))
            q = (np.abs((P[:, 1] - pc[1]) / 0.040) ** 3.2 + np.abs((P[:, 2] - pc[2] + (P[:, 1] - pc[1]) * .25) / 0.040) ** 2.4) ** .4
            q = q + (arma.ruido(P, .02, 17) - .5) * .10
            parche = suave(1.04, .96, q) * palmar * (1 - en)
            col = mix(col, lin(tono) * 1.15, parche)
            h += parche * 0.0006
            rug -= parche * suave(.9, .2, q) * .12
            hilo = np.maximum(hilo, .5 * puntada(np.abs(q - .92) * .04, np.arctan2(P[:, 2] - pc[2], P[:, 1] - pc[1]) * .035) * palmar * (1 - en))
            # refuerzo de nudillos
            nud = [J[f"{x}_1"] + np.array((0, -0.004, 0)) for x in DEDOS[1:]]
            d_n, _ = arma.dist_segmentos(yz, [(plano(nud[0] + (0, 0, .006)), plano(nud[0]))] +
                                         [(plano(x), plano(y)) for x, y in zip(nud, nud[1:])])
            ref = suave(.0142, .0128, d_n) * suave(.15, .45, N[:, 0])
            col = mix(col, col * .62, ref)
            h += ref * 0.0011
            hilo = np.maximum(hilo, puntada(np.abs(d_n - .0114), P[:, 2] + P[:, 1] * .7) * suave(.15, .45, N[:, 0]))
            surco = np.maximum(surco, np.clip(1 - ((d_n - .0139) / .001) ** 2, 0, 1) * dorsal)
            # nervios del dorso
            for d1, d2 in zip(DEDOS[1:], DEDOS[2:]):
                a = (J[f"{d1}_1"] + J[f"{d2}_1"]) / 2 + np.array((0, -0.018, 0))
                fin = np.array((0, b.muneca[1] + 0.022, b.muneca[2] + (a[2] - b.muneca[2]) * .42))
                d_l, s_l = arma.dist_segmentos(yz, [(plano(a), plano(fin))])
                vale = dorsal * (1 - en)
                cresta = np.exp(-(d_l / .0017) ** 2) * vale
                h += cresta * 0.0009
                col = mix(col, col * 1.3, cresta)
                hilo = np.maximum(hilo, puntada(np.abs(d_l - .0031), s_l, .0045) * vale)
                surco = np.maximum(surco, np.clip(1 - ((d_l - .0024) / .0009) ** 2, 0, 1) * vale)
            # costuras de los dedos y del pulgar
            lat = en * suave(.0005, .004, d - np.abs(s))
            surco = np.maximum(surco, np.clip(1 - (s / .0009) ** 2, 0, 1) * lat)
            h += np.exp(-((np.abs(s) - .0015) / .0009) ** 2) * lat * 0.00055
            hilo = np.maximum(hilo, puntada(np.abs(np.abs(s) - .0022), f["sax"], .0036) * lat)
            tb = J["pulgar_1"] + np.array((-0.008, 0.012, -0.004))
            dt = np.abs(np.linalg.norm(P - tb, axis=1) - 0.031)
            vale = ((f["dedo"] != 0) | (f["seg"] == 1)) * (1 - en) * en_mano * suave(.55, .2, N[:, 0])
            surco = np.maximum(surco, np.clip(1 - (dt / .0011) ** 2, 0, 1) * vale)
            hilo = np.maximum(hilo, puntada(np.abs(dt - .0026), P[:, 2] * 1.3 + P[:, 1] + P[:, 0], .0042) * vale)
            # capuchones de las yemas
            capu = (f["seg"] == 3) * (d < .016) * suave(.0005, .0025, t + s * .35)
            if cuero:
                col = mix(col, col * .7, capu)
                h += capu * 0.0005
            anillo = (f["seg"] == 3) * (d < .016) * np.exp(-((t + s * .35 - .0036) / .0008) ** 2)
            hilo = np.maximum(hilo, anillo * ((((P[:, 2] + P[:, 0]) / .0034) % 1) < .62))
            # pliegues en las articulaciones
            pl = np.zeros(n, np.float32)
            ond = (arma.ruido(P, .007, 11) - .5) * .0022
            for x0, val in ((0.0, f["seg"] >= 2), (f["largo"], f["seg"] < 3)):
                x = t - x0 + ond
                for dx, a in ((-.0042, .7), (0.0, 1.0), (.0040, .6)):
                    pl += a * np.exp(-((x - dx) / .00095) ** 2) * val
            pl *= en * np.where(s > 0, .85, 1.0) * suave(.015, .007, d - .002)
            h -= pl * 0.00060
            col = col * (1 - .28 * np.clip(pl, 0, 1))[:, None]
            # desgaste
            punta = np.full(n, 9.0)
            for x in DEDOS:
                punta = np.minimum(punta, np.linalg.norm(P - J[f"{x}_fin"], axis=1))
            roce = arma.fbm(P, 0.0035, 3, 21)
            gas = suave(.026, .008, punta) * suave(.42, .62, roce)
            gas = np.maximum(gas, np.exp(-(t / .007) ** 2) * (f["seg"] >= 2) * dorsal * en * suave(.45, .7, roce))
            gas = np.maximum(gas, ref * suave(.55, .75, roce) * suave(.009, .002, d_n))
            col = mix(col, col * 1.7 + .08, gas * (.75 if cuero else .3))
            rug += gas * .14
            col = col * (1 - .55 * surco)[:, None]
            h -= surco * 0.0006
            col = mix(col, (lin("b49a70") if cuero else col * 1.55 + .08) * (0.8 + .4 * fino)[:, None],
                      np.clip(hilo * 1.3, 0, 1) * .9)
            h += hilo * 0.00060
            return final(c, col, rug + hilo * .15, 0.0, h, gris)
        return fn

    def g_malla(c):  # guante de cuero negro con malla bajo las láminas
        P = c["P"]
        t_, th, u = cil(P)
        o = guante("2e2823")(c)
        an, _ = arma.celdas(P, .0026, 131)
        dorso = suave(-.1, .3, c["N"][:, 0])
        brillo = suave(.25, .75, an) * dorso
        col = mix(o["c"], lin("70747c") * (0.45 + .55 * c["ao"])[:, None], brillo * .8)
        return dict(c=col, r=o["r"] - .18 * brillo, m=brillo * .8, h=o["h"] + dorso * .0004 * np.minimum(an * 2, 1))

    def cuero(tono, costura=True, tachuelas=False):
        def f(c):
            P = c["P"]
            t, th, u = cil(P)
            macro = arma.fbm(P, 0.018, 3, 31)
            g, _ = arma.celdas(P, 0.0019, 8)
            col = mix(lin(tono) * .72, lin(tono) * 1.32, suave(.3, .72, macro))
            col = col * (0.83 + .17 * np.minimum(g * 3, 1))[:, None]
            roz = suave(.55, .78, arma.fbm(P, .006, 3, 33))
            e = suave(.004, .001, c["borde"]) * suave(.3, .65, arma.fbm(P, .005, 2, 34))
            col = mix(col, col * 1.8 + .07, np.clip(e * .8 + roz * .28, 0, 1))
            h = 0.00018 * np.minimum(g * 2.5, 1)
            ray = suave(.82, .93, arma.ruido(P, (.0006, .012, .0006), 35)) * suave(.5, .7, arma.fbm(P, .015, 2, 36))
            col = mix(col, col * 1.6 + .05, ray * .5)
            h -= ray * .0001
            if costura:  # pespunte junto a los bordes del brazal y costura de cierre
                d = np.abs(np.angle(np.exp(1j * (th - math.radians(195))))) * .036
                sur = np.exp(-(d / .001) ** 2)
                col = col * (1 - .4 * sur)[:, None]
                cruz = np.clip(1 - ((np.abs(((t / .011) % 1) - .5) * .011 - np.abs(d - .003)) / .0009) ** 2, 0, 1) * (d < .0058)
                col = mix(col, lin("b0946a"), cruz * .85)
                h += cruz * .0004 - sur * .0007
                for t0 in (b.L - .078, b.L - .004, .112, .252):
                    pt = puntada(np.abs(t - t0), u, .0042)
                    col = mix(col, lin("a98e62"), pt * .8)
                    h += pt * .00035
            col = col * (0.5 + 0.5 * c["ao"])[:, None]
            return final(c, col, 0.62 - .14 * roz - .1 * e, 0.0, h)
        return f

    def metal(base, claro, oscuro, filo, martillado=1.0, grabado=False):
        def f(c):
            P, N = c["P"], c["N"]
            n = len(P)
            macro = arma.fbm(P, 0.020, 3, 41)
            col = mix(lin(base), lin(claro), suave(.55, .85, macro) * .8)
            col = mix(col, lin(oscuro), suave(.45, .2, macro) * .8)
            rug = 0.42 + .18 * (arma.fbm(P, .006, 2, 43) - .5)
            abol, cid = arma.celdas(P, 0.0085, 12)
            h = martillado * 0.00020 * np.minimum(abol * 1.4, 1)
            col = col * (0.93 + .14 * cid * martillado + (1 - martillado) * .07)[:, None]
            ray = np.zeros(n, np.float32)
            for sem, eje in ((51, (1.0, .35, .2)), (52, (-.3, .5, 1.0))):
                e = nz(np.array(eje))
                e2 = nz(np.cross(e, (0.3, 1, 0.1)))
                e3 = np.cross(e, e2)
                q = np.stack([P @ e, P @ e2, P @ e3], 1)
                v = arma.ruido(q, (0.016, 0.0007, 0.0007), sem)
                ray = np.maximum(ray, suave(.80, .93, v) * suave(.45, .6, arma.ruido(P, .012, sem + 5)))
            col = mix(col, lin(filo), ray * .45)
            h = h - ray * 0.0001
            rug = rug - ray * .1
            if grabado:  # filetes y zarcillo grabados
                t, th, u = cil(P)
                g = np.zeros(n)
                for t0 in (.118, b.L - .050):
                    g = np.maximum(g, np.exp(-((t - t0) / .0007) ** 2) + np.exp(-((t - t0 - .004) / .0006) ** 2))
                onda = .006 * np.sin(t * 190)
                for th0 in (math.radians(62), math.radians(-62)):
                    d = np.abs(np.angle(np.exp(1j * (th - th0)))) * .036
                    g = np.maximum(g, np.exp(-((d - np.abs(onda)) / .0008) ** 2) * suave(.125, .135, t) * suave(b.L - .055, b.L - .065, t))
                col = col * (1 - .5 * g)[:, None]
                col = mix(col, lin(filo), np.exp(-((g - .35) / .15) ** 2) * .4)
                h = h - g * 0.0005
            ch = arma.fbm(P, 0.0045, 3, 55)
            canto = suave(.0036, .001, c["borde"] + (ch - .5) * .005)
            col = mix(col, lin(filo) * (0.85 + .3 * ch)[:, None], canto)
            rug = rug - canto * .12
            mugre = np.clip(suave(.008, .001, c["hueco"]) + suave(.85, .4, c["ao"]), 0, 1) * suave(.25, .65, arma.fbm(P, .008, 2, 57))
            col = mix(col, lin("2b1f18"), mugre * .75)
            rug = rug + mugre * .35
            return final(c, col, rug, 0.85 - mugre * .45, h)
        return f

    def gema(c):
        P = c["P"]
        col = np.tile(lin("8c8c8c"), (len(P), 1)) * (1 + .7 * (arma.ruido(P, .0025, 141) - .5) + .5 * (arma.ruido(P, .001, 142) - .5))[:, None]
        return dict(c=col, r=0.2, m=0.0, h=0.0, g=np.ones(len(P)))

    def ribete(c):
        P = c["P"]
        t, th, u = cil(P)
        tor = np.sin((u * 1.0 + t * 1.6) * math.tau / .0036)
        col = np.tile(lin("858585"), (len(P), 1)) * (1 + .28 * tor + .25 * (arma.fbm(P, .003, 2, 143) - .5))[:, None]
        return dict(c=col * (0.55 + .45 * c["ao"])[:, None], r=0.7, m=0.0, h=.0003 * tor, g=np.ones(len(P)))

    def borde_g(c):  # reborde de cuero o metal teñible
        o = cuero("858585", costura=False)(c)
        t, th, u = cil(c["P"])
        o["h"] = o["h"] + .00025 * np.sin(u * math.tau / .006)
        o["r"] = 0.5
        o["g"] = np.ones(len(c["P"]))
        return o

    def bordado(c, col, h):
        P = c["P"]
        t, th, u = cil(P)
        g = np.zeros(len(P))
        for t0, t1 in ((b.L - .032, b.L + .012), (b.L - .087, b.L - .072)):
            m = suave(t0 - .0008, t0 + .0008, t) * suave(t1 + .0008, t1 - .0008, t)
            v = (t - t0) / (t1 - t0) - .5
            rombo = .022 if t1 - t0 > .03 else .011
            uu = ((u / rombo) % 1) - .5
            q = np.abs(uu) + np.abs(v) * .75
            motivo = suave(.40, .34, q) * suave(.16, .22, q) + suave(.09, .05, q)
            filo = suave(.32, .38, np.abs(v))
            tono = lin("7a7a7a") * (1 + .8 * motivo + .5 * filo)[:, None] * (1 + .15 * np.sin(u * 5200) * np.sin(t * 5200))[:, None]
            col = mix(col, tono, m)
            h = h * (1 - m) + m * (.0006 + .0006 * np.clip(motivo + filo, 0, 1))
            g = np.maximum(g, m)
        return col, h, g

    return {"piel": piel,
            "lino": tejido("9a8e76", .0026, borde=False), "rollo": tejido("a3977e", .0026, borde=False),
            "lana": tejido("868686", .0032, .16), "tela": tejido("8a8a8a", .0019, .11),
            "tela_fina": tejido("8a8a8a", .0016, .09),
            "forro": tejido("6c6c6c", .0019, .08), "campana": tejido("8a8a8a", .0026, .10, extra=campana),
            "acolchado": tejido("8a8a8a", .0018, .10, borde=False, extra=acolchado),
            "venda": venda, "g_venda": g_venda,
            "g_tela": guante("8a8a8a", cuero=False), "puno_bordado": tejido("8a8a8a", .0018, .10, borde=False, extra=bordado),
            "g_cuero0": guante("5e402c"), "g_cuero1": guante("3a271d"), "g_malla": g_malla,
            "puno_cuero": cuero("54382a"), "brazal_cuero": cuero("4a2f20"), "correa": cuero("2e1f18", costura=False),
            "acero": metal("7c828c", "959ca8", "50545e", "ccd0d6", 1.0),
            "acero_grabado": metal("767c87", "8e95a2", "4b4f59", "ccd0d6", .7, True),
            "oro": metal("94713f", "b08c52", "5a4228", "ecca86", .3),
            "gema": gema, "ribete": ribete, "borde_g": borde_g}


# canal de la máscara de cada material: 0 tela (R), 1 ribete (G), 2 metal/cuero (B); piel no lleva máscara
CANAL = dict.fromkeys(("lana", "tela", "tela_fina", "forro", "campana", "acolchado", "g_tela", "puno_bordado"), 0)
CANAL.update(dict.fromkeys(("gema", "ribete", "borde_g"), 1))


# ================================================================ atlas
def guardar(nombre, img, normal=False):
    """img float [0,1] con la fila 0 en v=0."""
    ruta = os.path.join(FP, nombre + ".png")
    Image.fromarray((np.clip(img[::-1], 0, 1) * 255 + 0.5).astype(np.uint8)).save(ruta)
    build.write_import(ruta, normal)


def combinar(mallas, nombre):
    total = arma.Malla()
    for m in mallas:
        base = len(total.v)
        for k in ("v", "uv", "kind", "attr", "w", "liso", "g"):
            getattr(total, k).extend(getattr(m, k))
        total.f.extend([[base + i for i in f] for f in m.f])
    ob = total.objeto(nombre)
    arma.empaquetar(ob, total, margen=.003)
    i = 0
    for m in mallas:
        m.uv = total.uv[i:i + len(m.f)]
        i += len(m.f)
    bpy.data.objects.remove(ob)


def pintar(atlas, mallas, pts, size):
    """Hornea y pinta cada pieza por separado (las variantes se superponen en el espacio) sobre su atlas."""
    lienzo = {k: np.zeros((size, size, 3), np.float32) for k in ("albedo", "normal", "orm", "mascara")}
    lleno = np.zeros((size, size), bool)
    canal = np.full((size, size), -1, np.int8)
    fg = np.zeros((size, size), np.float32)
    for o in bpy.data.objects:
        o.hide_render = True
    for m in mallas:
        ob = m.objeto("tmp")
        ob.hide_render = False
        tx = arma.Texeles(ob, m, size)
        ao_img = arma.hornear_ao([ob], min(size, 1024) if size > 512 else size, muestras=20, dist=.03)[0]
        ao_img = ndimage.zoom(ndimage.gaussian_filter(ao_img, .8), size // ao_img.shape[0], order=1)
        ao = ao_img[tx.ys, tx.xs]
        borde, hueco = arma.dist_aristas(ob, tx.P)
        n = len(tx.P)
        C = np.zeros((n, 3), np.float32)
        R, M, H, G, K = (np.zeros(n, np.float32) for _ in range(5))
        for kind in tx.kinds:
            sel = tx.kind == kind
            if not sel.any():
                continue
            o = pts[kind](dict(P=tx.P[sel], N=tx.N[sel], A=tx.A[sel], ao=ao[sel], borde=borde[sel], hueco=hueco[sel]))
            k = int(sel.sum())
            C[sel] = o["c"]
            R[sel] = np.broadcast_to(o["r"], k)
            M[sel] = np.broadcast_to(o["m"], k)
            H[sel] = np.broadcast_to(o["h"], k)
            K[sel] = CANAL.get(kind, 2)
            G[sel] = o.get("g", 1.0 if CANAL.get(kind) == 1 else 0.0)
        nor = tx.normal_de_altura(H) * .5 + .5
        ys, xs = tx.ys, tx.xs
        lienzo["albedo"][ys, xs] = np.clip(C, 0, 1)
        lienzo["normal"][ys, xs] = nor
        lienzo["orm"][ys, xs] = np.stack([ao, R, M], 1)
        canal[ys, xs] = K
        fg[ys, xs] = G
        lleno[ys, xs] = True
        bpy.data.objects.remove(ob)
    for o in bpy.data.objects:
        o.hide_render = False
    if atlas != "piel":
        mk = lienzo["mascara"]
        mk[..., 1] = np.where(lleno, fg, 0)
        mk[..., 0] = np.where(canal == 0, 1 - fg, 0)
        mk[..., 2] = np.where(canal == 2, 1 - fg, 0)
        # zonas teñibles: gris neutro con luminancia lineal media 0.25
        alb = lienzo["albedo"]
        for c in (0, 1):
            sel = mk[..., c] > .5
            if not sel.any():
                continue
            lin_ = ((alb[sel] + .055) / 1.055) ** 2.4
            lum = lin_ @ np.array((.2126, .7152, .0722), np.float32)
            k = 1.0
            for _ in range(4):  # el recorte en 1 baja la media: se compensa
                k *= 0.25 / np.minimum(lum * k, 1).mean()
            g = np.minimum(lum * k, 1)
            alb[sel] = (1.055 * g ** (1 / 2.4) - .055)[:, None]
    ind = ndimage.distance_transform_edt(~lleno, return_distances=False, return_indices=True)
    for k in lienzo:
        lienzo[k] = lienzo[k][ind[0], ind[1]]
    chico = lambda im: cv2.resize(im, (size // 2, size // 2), interpolation=cv2.INTER_AREA)
    piel = atlas == "piel"
    guardar(f"fp_{atlas}_albedo", lienzo["albedo"])
    guardar(f"fp_{atlas}_normal", lienzo["normal"], True)
    guardar(f"fp_{atlas}_orm", lienzo["orm"] if piel else chico(lienzo["orm"]))
    if not piel:
        guardar(f"fp_{atlas}_mascara", chico(lienzo["mascara"]))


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


# vista previa: mismos colores que SetColors.COMUN aplicados como armadura.gdshader
COLORES = {"tunica": ["5c5348", "3c4660", "7c6c50", "9c7c3a"], "cuero": ["4c4434", "2f443a", "6c5434", "8e6a36"],
           "placas": ["504a44", "602c28", "78705c", "987638"]}


def material_vista(atlas, v):
    """Material de Blender con el atlas teñido para la variante v."""
    nombre = f"vista_{atlas}_{v}"
    if nombre in bpy.data.materials:
        return bpy.data.materials[nombre]
    ruta = lambda k: os.path.join(FP, f"fp_{atlas}_{k}.png")
    alb = np.asarray(Image.open(ruta("albedo")).convert("RGB"), np.float32) / 255
    if atlas != "piel":
        mk = np.asarray(Image.open(ruta("mascara")).convert("RGB").resize(alb.shape[1::-1]), np.float32) / 255
        lin = lambda c: ((np.asarray(c) + .055) / 1.055) ** 2.4
        a = lin(alb)
        lum = (a @ np.array((.2126, .7152, .0722), np.float32) / .25)[..., None]
        for c, tono in ((0, COLORES[atlas][v]), (1, COLORES[atlas][2 + v])):
            m = mk[..., c:c + 1]
            a = a * (1 - m) + lin(arma.hexc(tono)) * lum * m
        alb = np.clip(1.055 * a ** (1 / 2.4) - .055, 0, 1)
    tmp = f"/tmp/{nombre}.png"
    Image.fromarray((alb * 255 + .5).astype(np.uint8)).save(tmp)
    imgs = {"albedo": bpy.data.images.load(tmp, check_existing=False)}
    for k in ("normal", "orm"):
        imgs[k] = bpy.data.images.load(ruta(k), check_existing=False)
        imgs[k].colorspace_settings.name = "Non-Color"
    return arma.material(nombre, imgs)


def vestir(objs, manga, guantes):
    """Muestra una combinación. manga: 'base' | 'tunica_0'...; guantes: 'piel' | 'tunica_0'..."""
    ver = {"manga_" + manga, "piel_mano" if guantes == "piel" else "guantes_" + guantes}
    if manga == "base":
        ver.add("piel_antebrazo")
    for (pieza, lado), ob in objs.items():
        ob.hide_render = pieza not in ver
    for pieza in ver:
        fam = pieza.split("_")[1] if pieza.split("_")[1] in COLORES else "piel"
        v = int(pieza[-1]) if fam != "piel" else 0
        for lado in "rl":
            ob = objs[pieza, lado]
            ob.data.materials.clear()
            ob.data.materials.append(material_vista(fam, v))


def hoja(rutas, cols, ruta):
    """rutas: [(rótulo, png)]"""
    ims = [Image.open(r).convert("RGB") for _, r in rutas]
    w, h = ims[0].size
    out = Image.new("RGB", (w * cols, h * math.ceil(len(ims) / cols)))
    for i, ((rot, _), im) in enumerate(zip(rutas, ims)):
        ImageDraw.Draw(im).text((8, 6), rot, fill=(255, 255, 255))
        out.paste(im, ((i % cols) * w, (i // cols) * h))
    out.save(ruta)


DORSO = ((0.76, 0.20, 0.20), (0.2, 0.27, 0.005))
PALMA = ((-0.30, 0.50, 0.16), (0.2, 0.27, 0.005))


def reposo(rig, mn, pose):
    for pb in rig.pose.bones:
        pb.matrix_basis = Matrix()
    aplicar(rig, mn, pose)


def vistas(rig, objs, mn, poses, cuales, esc):
    os.makedirs(PREV, exist_ok=True)
    escena_luces("3a3d48")

    def foto(nombre, pos, mira, fov, res, muestras=24):
        camara(pos, mira, fov, (int(res[0] * esc), int(res[1] * esc)))
        r = f"/tmp/v_{nombre}.png"
        render(r, muestras)
        return r
    if "piezas" in cuales or "cerca" in cuales:
        reposo(rig, mn, poses["relajada"])
        combos = [(f"{f}_{v}", f"{f}_{v}") for f in ("tunica", "cuero", "placas") for v in (0, 1)] + [("base", "piel")]
        fd, fp = [], []
        for manga, g in combos:
            vestir(objs, manga, g)
            for k, ob in objs.items():
                if k[1] == "l":
                    ob.hide_render = True
            fd.append((f"{manga} + {g} (dorso)", foto(f"d_{g}", *DORSO, 36, (760, 480))))
            fp.append((f"{manga} + {g} (palma)", foto(f"p_{g}", *PALMA, 36, (760, 480))))
        hoja([x for par in zip(fd, fp) for x in par], 2, f"{PREV}/piezas.png")
    base = {"r": ((0.24, -0.21, -0.48), (-34, 8, 16)), "l": ((-0.25, -0.27, -0.46), (10, -20, -20))}
    if "mezclas" in cuales:
        rutas = []
        for manga, g, pose_i, izq in (("tunica_1", "cuero_1", "conjuro", ((-0.17, -0.15, -0.47), (55, 55, -10))),
                                      ("tunica_1", "placas_1", "relajada", base["l"]),
                                      ("placas_0", "tunica_0", "conjuro", ((-0.17, -0.15, -0.47), (55, 55, -10))),
                                      ("cuero_1", "piel", "abierta", ((-0.19, -0.17, -0.45), (30, 25, -20)))):
            vestir(objs, manga, g)
            reposo(rig, mn, poses["agarre"])
            for h, q in rotaciones_locales(rig, mn, poses[pose_i], "l").items():
                rig.pose.bones[h].rotation_quaternion = q
            M = colocar(rig, "r", *base["r"])
            colocar(rig, "l", *izq)
            g_ = bpy.data.node_groups.get("glTF Material Output")
            if g_:  # el importador espera su propio grupo completo
                g_.name = "_oclusion"
            arm_ = traer_arma("espada_hierro", M)
            rutas.append((f"manga {manga} + guantes {g}", foto(f"m_{manga}_{g}", (0, 0, 0), (0, 1, 0), 75, (960, 540))))
            for o in arm_:
                bpy.data.objects.remove(o)
            reposo(rig, mn, poses["relajada"])
            for k, ob in objs.items():
                if k[1] == "l":
                    ob.hide_render = True
            rutas.append((f"{manga} + {g} (cerca)", foto(f"mc_{manga}_{g}", *DORSO, 36, (960, 540))))
        hoja(rutas, 2, f"{PREV}/mezclas.png")
    if "anillos" in cuales:
        if "aro" not in bpy.data.objects:
            for o in anillos.crear():
                o.hide_render = True
        reposo(rig, mn, poses["abierta"])
        rutas = []
        for g in ("piel", "placas_1"):
            vestir(objs, "base" if g == "piel" else "placas_1", g)
            for k, ob in objs.items():
                if k[1] == "l":
                    ob.hide_render = True
            rutas += anillos.probar(rig, g, RADIOS["piel" if g == "piel" else "placas"], foto)
        hoja(rutas, 7, f"{PREV}/anillos.png")


# ================================================================ principal
def radio_anular(tl, m):
    """Radio de la superficie alrededor del anular, a D_ANILLO de la cabeza de anular_1."""
    bvh = BVHTree.FromPolygons([tuple(p) for p in m.v], m.f)
    _, _, a, _, ax, dorso, lat, _, _ = tl.dedos[9]
    o = a + ax * D_ANILLO
    rs = []
    for k in range(32):
        ang = k / 32 * math.tau
        d = Vector(dorso * math.cos(ang) + lat * math.sin(ang))
        lejos, desde = 0.0, Vector(o)
        while True:  # la capa más externa dentro de 16 mm
            hit = bvh.ray_cast(desde, d, 0.016)
            if hit[0] is None or (hit[0] - Vector(o)).length > 0.016:
                break
            lejos = (hit[0] - Vector(o)).length
            desde = hit[0] + d * 1e-5
        if lejos:
            rs.append(lejos)
    return float(np.percentile(rs, 65))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tex", type=int, default=2048)
    ap.add_argument("--vistas", default="piezas,mezclas,anillos")
    ap.add_argument("--esc", type=float, default=1.0)
    ap.add_argument("--solo", default="", help="atlas a repintar (piel,tunica,cuero,placas); vacío = todos")
    ap.add_argument("--sin-glb", action="store_true")
    a = ap.parse_args(sys.argv[1:])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    b = Brazo()
    tl = Taller(b)
    mallas = {}
    for piezas in ATLAS.values():
        for p in piezas:
            mallas[p] = arma.Malla()
            HACER[p](tl, mallas[p])
    # en la muñeca el peso depende solo de t: así las capas (piel, guante, manga) doblan juntas y no se atraviesan
    for m in mallas.values():
        for i, p in enumerate(m.v):
            f = float(arma.suave(b.L + 0.035, b.L + 0.008, p[1]))
            if f <= 0:
                continue
            k = float(arma.suave(b.L - 0.035, b.L + 0.030, p[1]))
            nuevo = {"antebrazo": 1 - k, "mano": k}
            f *= max(0.0, 1 - sum(x for h, x in m.w[i].items() if h not in nuevo) / 0.6)
            m.w[i] = {h: m.w[i].get(h, 0) * (1 - f) + nuevo.get(h, 0) * f for h in set(m.w[i]) | set(nuevo)}
    for p, m in mallas.items():
        print(f"tris {p}: {m.tris()}", flush=True)
    d_piel = radio_anular(tl, mallas["piel_mano"])
    RADIOS["piel"] = d_piel
    for f in ("tunica", "cuero", "placas"):
        RADIOS[f] = max(radio_anular(tl, mallas[f"guantes_{f}_{v}"]) for v in (0, 1))
    print("radio anular mm:", {k: round(v * 1000, 2) for k, v in RADIOS.items()}, "a", D_ANILLO * 1000, "mm de anular_1")
    pts = pintores(tl)
    for atlas, piezas in ATLAS.items():
        ms = [mallas[p] for p in piezas]
        combinar(ms, "atlas_" + atlas)
        if not a.solo or atlas in a.solo.split(","):
            pintar(atlas, ms, pts, min(a.tex, 1024) if atlas == "piel" else a.tex)
            print("pintado", atlas, flush=True)
    planos = {k: bpy.data.materials.new(f"fp_{k}") for k in ATLAS}
    rig = crear_rig(b)
    objs = {}
    for atlas, piezas in ATLAS.items():
        for p in piezas:
            for lado, sg in (("r", 1), ("l", -1)):
                ob = mallas[p].objeto(f"{p}_{lado}", (0.2 * sg, 0, 0), espejo=sg < 0, sharp=55)
                ob.data.name = ob.name
                ob.data.materials.append(planos[atlas])
                pesar(ob, mallas[p], rig, lado)
                objs[p, lado] = ob
    for lado, sg in (("r", 1), ("l", -1)):
        e = arma.vacio(f"agarre.{lado}", (0, 0, 0))
        e.parent, e.parent_type, e.parent_bone = rig, "BONE", f"mano.{lado}"
        M = Matrix.Translation(Vector((b.G[0] * sg + 0.2 * sg, b.G[1], b.G[2])))
        bpy.context.view_layer.update()
        e.matrix_world = M
    mn, poses = definir_poses(b)
    animar(rig, mn, poses)
    if not a.sin_glb:
        arma.exportar([rig], SALIDA, animaciones=True, modo="NLA_TRACKS", imagenes="NONE")
        print("GLB", SALIDA, os.path.getsize(SALIDA) // 1024, "KB")
        anillos.exportar()
    for p in rig.animation_data.nla_tracks:
        p.mute = True
    if a.vistas:
        vistas(rig, objs, mn, poses, a.vistas.split(","), a.esc)


if __name__ == "__main__":
    main()
