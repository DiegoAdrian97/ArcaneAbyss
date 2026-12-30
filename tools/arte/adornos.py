"""Adornos de fachada generados por procedimiento → assets/models/env/adornos/adorno_<modelo>_<variante>.glb

    python tools/arte/adornos.py [modelos...]

Mide cada edificio con rayos (planos de pared, voladizos, alero, techo) y le arma cornisas, fajas, balcones, toldos,
estandartes y chimeneas distintas por variante. Todo sale de una sola textura: la trim sheet «molduras».
Ejes Blender: Z arriba, frente +Y."""
import glob
import math
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import kit  # noqa: E402
import nat  # noqa: E402
from kit import bpy, np, Vector, BVHTree  # noqa: E402

ENV = os.path.join(kit.RAIZ, "assets/models/env")
SALIDA = os.path.join(ENV, "adornos")
MODELOS = {"ciudad": ["edificio_a", "edificio_b", "edificio_c", "edificio_d", "edificio_e", "tienda_a", "tienda_b", "tienda_c"],
           "aldea": ["casa_a", "casa_b", "casa_c", "taberna"]}
VARIANTES = 4
CORNISA, GRECA, VIGA, TABLON, FLEJE, RUNAS, PANO, LADRILLO = range(8)
LADOS = [Vector((0, 1, 0)), Vector((1, 0, 0)), Vector((0, -1, 0)), Vector((-1, 0, 0))]  # frente, este, fondo, oeste
UP = Vector((0, 0, 1))


class Adorno:
    def __init__(self, nombre):
        self.M = nat.Malla(nombre)

    def cara(self, pts, fila, u0, u1, v0=0.0, v1=1.0, ao=1.0):
        """Cuadrilátero (abajo izq, abajo der, arriba der, arriba izq) sobre la tira `fila`; u en metros."""
        ini = len(self.M.v)
        for p in pts:
            self.M.vert(p, (ao, 0, 0, 0))
        y = lambda v: 1 - (fila + .03 + .94 * (1 - v)) / 8
        self.M.cara(range(ini, ini + 4), [(u0 / 2, y(v0)), (u1 / 2, y(v0)), (u1 / 2, y(v1)), (u0 / 2, y(v1))], "molduras", False)

    def caja(self, c, ex, ey, ez, fila, sin=()):
        """Caja de centro c y semiejes ex, ey, ez (vectores)."""
        c, ex, ey, ez = Vector(c), Vector(ex), Vector(ey), Vector(ez)
        for n, a, b in ((ey, -ex, ez), (-ey, ex, ez), (ex, ey, ez), (-ex, -ey, ez), (ez, ex, ey), (-ez, -ex, ey)):
            o = c + n
            alto = 2 * b.length
            filas = max(1, round(alto / .34)) if fila == LADRILLO else 1
            for k in range(filas):
                lo, hi = -1 + 2 * k / filas, -1 + 2 * (k + 1) / filas
                q = [o - a + b * lo, o + a + b * lo, o + a + b * hi, o - a + b * hi]
                if (q[1] - q[0]).cross(q[3] - q[0]).dot(n) < 0:
                    q = [q[1], q[0], q[3], q[2]]
                self.cara(q, fila, 0, 2 * a.length)

    def faja(self, a, b, n, z, alto, vuelo, fila):
        """Moldura corrida pegada a la pared de `a` a `b` (puntos de la pared), con vuelo hacia n y tapas."""
        a, b = Vector((a.x, a.y, 0)), Vector((b.x, b.y, 0))
        if (b - a).cross(UP).dot(n) < 0:
            a, b = b, a
        L = (b - a).length
        den = -n * .06
        P = [(den, z), (n * vuelo * .75, z), (n * vuelo, z + alto), (den, z + alto + .05)]
        q = lambda base, k: base + P[k][0] + UP * P[k][1]
        u = (a.x + a.y) % 2
        self.cara([q(a, 1), q(b, 1), q(b, 2), q(a, 2)], fila, u, u + L)
        self.cara([q(a, 0), q(b, 0), q(b, 1), q(a, 1)], fila, u, u + L, .0, .1, .6)
        self.cara([q(a, 2), q(b, 2), q(b, 3), q(a, 3)], fila, u, u + L, .9, 1.0)
        self.cara([q(a, 0), q(a, 1), q(a, 2), q(a, 3)], fila, 0, vuelo, 0, .3)
        self.cara([q(b, 1), q(b, 0), q(b, 3), q(b, 2)], fila, 0, vuelo, 0, .3)


class Casa:
    """Lo que se sabe de un edificio tirándole rayos."""

    def __init__(self, ruta):
        kit.reset()
        bpy.ops.import_scene.gltf(filepath=ruta)
        verts, caras = [], []
        for o in bpy.data.objects:
            if o.type == "MESH" and "col" not in o.name:
                k = len(verts)
                verts += [o.matrix_world @ v.co for v in o.data.vertices]
                caras += [[k + i for i in p.vertices] for p in o.data.polygons]
        self.bvh = BVHTree.FromPolygons(verts, caras)
        V = np.array(verts)
        self.lo, self.hi = V.min(0), V.max(0)

    def pared(self, n, s, z):
        """Distancia al eje de la pared que mira a n, en la columna s y altura z (None si no hay pared a plomo)."""
        t = Vector((-n.y, n.x, 0))
        hit = self.bvh.ray_cast(n * 30 + t * s + UP * z, -n)
        if hit[0] is None or abs(hit[1].z) > .6:
            return None
        return hit[0].dot(n)

    def ancho(self, n):
        t = Vector((-n.y, n.x, 0))
        e = [Vector((x, y, 0)).dot(t) for x in (self.lo[0], self.hi[0]) for y in (self.lo[1], self.hi[1])]
        return min(e), max(e)

    def fila(self, n, z, paso=.2):
        a, b = self.ancho(n)
        return [(s, self.pared(n, s, z)) for s in np.arange(a + .05, b, paso)]

    def tramos(self, n, z, plano, tol=.13, minimo=.7):
        """Partes corridas de la pared a la altura z que están en el plano."""
        out, ini, fin = [], None, None
        for s, d in self.fila(n, z, .1) + [(1e9, None)]:
            if d is not None and abs(d - plano) < tol:
                ini = s if ini is None else ini
                fin = s
            elif ini is not None:
                if fin - ini >= minimo:
                    out.append((ini, fin))
                ini = None
        return out

    def pisos(self, n):
        """[(z0, z1, plano)] de paredes a plomo; un voladizo abre un piso nuevo."""
        out = []
        for z in np.arange(2.7, self.hi[2], .15):
            d = [x for _, x in self.fila(n, z, .25) if x is not None]
            if len(d) < 8:
                continue
            p = float(np.median(d))
            if sum(abs(x - p) < .15 for x in d) < len(d) * .45:
                continue
            if out and abs(out[-1][2] - p) < .16 and z - out[-1][1] < .5:
                out[-1][1] = float(z)
            else:
                out.append([float(z), float(z), p])
        return [q for q in out if q[1] - q[0] > .9]

    def lisa(self, n, s, z, medio, alto, plano):
        return all((d := self.pared(n, s + ds, z + dz)) is not None and abs(d - plano) < .4
                   for ds in np.linspace(-medio, medio, 6) for dz in np.linspace(0, alto, 5))


def balcon(A, n, base, medio, z):
    t = Vector((-n.y, n.x, 0))
    c = base + n * .42 + UP * z
    A.caja(c, t * medio, n * .46, UP * .07, VIGA)
    for s in (-1, 1):  # ménsulas
        A.caja(base + n * .2 + t * s * (medio - .2) + UP * (z - .22), t * .06, n * .24, UP * .16, VIGA)
    for a, b in ((c + n * .42 - t * (medio - .04), c + n * .42 + t * (medio - .04)),
                 (c - n * .4 - t * (medio - .04), c + n * .42 - t * (medio - .04)),
                 (c - n * .4 + t * (medio - .04), c + n * .42 + t * (medio - .04))):
        L = (b - a).length
        d = (b - a).normalized()
        w = d.cross(UP)
        A.caja((a + b) / 2 + UP * .98, d * L / 2, w * .035, UP * .03, FLEJE)
        for k in range(max(2, round(L / .24)) + 1):
            A.caja(a + d * L * k / max(2, round(L / .24)) + UP * .52, d * .014, w * .014, UP * .45, FLEJE)


def toldo(A, n, base, medio, z):
    t = Vector((-n.y, n.x, 0))
    a, b = base - t * medio, base + t * medio
    if (b - a).cross(UP).dot(n) < 0:
        a, b = b, a
    fuera, baja = n * 1.05, UP * (z - .42)
    q = [a + fuera + baja, b + fuera + baja, b + UP * z, a + UP * z]
    A.cara(q, PANO, 0, medio * 2, .3, .92)
    A.cara([q[1] - UP * .015, q[0] - UP * .015, q[3] - UP * .015, q[2] - UP * .015], PANO, 0, medio * 2, .3, .92, .55)
    f = [a + fuera + baja - UP * .22, b + fuera + baja - UP * .22, q[1], q[0]]
    A.cara(f, PANO, 0, medio * 2, 0, .5)
    A.cara([f[1], f[0], f[3], f[2]], PANO, 0, medio * 2, 0, .5, .6)
    for p in (a, b):
        A.caja(p + n * .52 + UP * (z - .33), n * .52, t * .015, UP * .015, FLEJE)


def estandarte(A, n, base, z, largo):
    t = Vector((-n.y, n.x, 0))
    A.caja(base + n * .3 + UP * z, n * .34, t * .02, UP * .02, FLEJE)
    for cara in (1, -1):
        x = t * .012 * cara
        p = [base + n * .08 + UP * (z - largo) + x, base + n * .58 + UP * (z - largo) + x, base + n * .58 + UP * z + x, base + n * .08 + UP * z + x]
        q = [p[0], p[3], p[2], p[1]]
        if (q[1] - q[0]).cross(q[3] - q[0]).dot(t * cara) < 0:
            q = [q[3], q[2], q[1], q[0]]
        A.cara(q, PANO, 0, largo, .0, .95)


def chimenea(A, casa, rng):
    for _ in range(30):
        x = rng.uniform(casa.lo[0] * .5, casa.hi[0] * .5)
        y = rng.uniform(casa.lo[1] * .5, casa.hi[1] * .5)
        hit = casa.bvh.ray_cast(Vector((x, y, 60)), -UP)
        if hit[0] is None or hit[0].z < casa.hi[2] * .6 or not .25 < hit[1].z < .97:
            continue
        z, h, r = hit[0].z, rng.uniform(1.1, 2.0), rng.uniform(.24, .34)
        A.caja((x, y, z + h / 2 - .45), (r, 0, 0), (0, r, 0), UP * (h / 2 + .45), LADRILLO)
        A.caja((x, y, z + h + .05), (r + .09, 0, 0), (0, r + .09, 0), UP * .1, CORNISA)
        for s in (-1, 1):
            A.caja((x + s * r * .45, y, z + h + .3), (.09, 0, 0), (0, .09, 0), UP * .17, LADRILLO)
        return True
    return False


def adornar(casa, nombre, v):
    rng = random.Random(f"{nombre}:{v}")
    A = Adorno(f"adorno_{nombre}_{v}")
    rustica = nombre.startswith(("casa", "taberna"))
    alta = (VIGA, TABLON) if rustica else (CORNISA, GRECA)
    faja = (TABLON, VIGA, FLEJE) if rustica else (GRECA, RUNAS, FLEJE, VIGA)
    remate, media = alta[v % 2], faja[(v + rng.randrange(2)) % len(faja)]
    hecho = {"faja": 0, "balcon": 0, "toldo": 0, "estandarte": 0, "chimenea": 0}
    for k, n in enumerate(LADOS):
        t = Vector((-n.y, n.x, 0))
        pisos = casa.pisos(n)
        for i, (z0, z1, plano) in enumerate(pisos):
            ultimo = i == len(pisos) - 1
            sitios = [(z1 - .3, .34, .16, remate)] if ultimo else []
            if z0 > 3 or i == 0:
                sitios.append((max(z0 + .1, 3.0 if i == 0 else 0), .22, .07, media))
            if z1 - z0 > 5.5:
                sitios.append(((z0 + z1) / 2 + (v - 1.5) * .3, .2, .06, media))
            for z, alto, vuelo, fila in sitios:
                for a, b in casa.tramos(n, z + alto / 2, plano):
                    A.faja(n * plano + t * a, n * plano + t * b, n, z, alto, vuelo, fila)
                    hecho["faja"] += 1
        if k or not pisos:
            continue
        a, b = casa.ancho(n)
        if v % 2 == 1 or rng.random() < .4:  # balcón en un piso alto
            for _ in range(60):
                z0, z1, plano = rng.choice(pisos)
                z, s, m = rng.uniform(max(z0, 3.5), max(z1 - 2.2, 3.6)), rng.uniform(a + 1.1, b - 1.1), rng.uniform(.7, 1.0)
                if z + 2.1 < z1 and casa.lisa(n, s, z, m, 2.0, plano):
                    balcon(A, n, n * plano + t * s, m, z)
                    hecho["balcon"] += 1
                    break
        z0, z1, plano = pisos[0]
        if v in (0, 3):
            for _ in range(40):
                s, m = rng.uniform(a + 1.2, b - 1.2), rng.uniform(.8, 1.15)
                if casa.lisa(n, s, 2.75, m, .25, plano):
                    toldo(A, n, n * plano + t * s, m, 2.95)
                    hecho["toldo"] += 1
                    break
        if v in (1, 2) and not rustica:
            for _ in range(40):
                z0, z1, plano = pisos[-1]
                s, z = rng.uniform(a + .6, b - .6), rng.uniform(5.0, max(5.2, z1 - .8))
                if z < z1 and casa.lisa(n, s, z - 2.0, .15, 2.0, plano):
                    estandarte(A, n, n * plano + t * s, z, 1.9)
                    hecho["estandarte"] += 1
                    break
    if v != 1 and chimenea(A, casa, rng):
        hecho["chimenea"] += 1
    return A, hecho


if __name__ == "__main__":
    solo = sys.argv[1:]
    for carpeta, lista in MODELOS.items():
        for modelo in lista:
            if solo and modelo not in solo:
                continue
            casa = Casa(os.path.join(ENV, carpeta, modelo + ".glb"))
            if not solo or len(solo) == 1:
                print(modelo, "pisos", [[round(x, 2) for x in p] for p in casa.pisos(LADOS[0])], flush=True)
            for v in range(VARIANTES):
                A, hecho = adornar(casa, modelo, v)
                kit.reset()
                ob = A.M.objeto(None)
                nat.exportar(ob.name, [ob], SALIDA)
                print("  ", ob.name, sum(len(f) - 2 for f in A.M.f), "tris", hecho, flush=True)
