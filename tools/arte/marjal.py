"""Piezas del Marjal de los Ecos: tablas sobre pilotes, raíces gigantes, el Árbol Madre, hongos, botes, alambique.
  python3 tools/arte/marjal.py [nombres]  ->  assets/regions/marjal/models/*.glb
Las pasarelas van sin colisión: el juego las estira y les pone la caja a medida (poi_marjal.gd)."""
import math
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import kit  # noqa: E402
from kit import R, T, Pieza, Vector  # noqa: E402

SALIDA = os.path.join(kit.RAIZ, "assets/regions/marjal/models")
PI = math.pi


def tablado():
    p = Pieza("tablado", 1)
    for i in range(10):
        y = -1.8 + i * 0.4
        corte = p.rng.uniform(-0.9, 0.9)
        for a, b in ((-2.0, corte), (corte, 2.0)):
            p.viga((a, y, -0.05), (b - 0.02, y, -0.05), 0.37, 0.09, mat="madera_tabla")
    for x in (-1.75, 0.0, 1.75):
        p.viga((x, -2.0, -0.17), (x, 2.0, -0.17), 0.2, 0.15)
    return p, 0.35


def pasarela():
    p = Pieza("pasarela", 2)
    for i in range(10):
        x = -1.8 + i * 0.4
        largo = 1.2 + p.rng.uniform(-0.06, 0.1)
        p.viga((x, -largo, -0.05 + p.rng.uniform(-0.012, 0.004)), (x, largo, -0.05), 0.36, 0.08, mat="madera_tabla")
    for y in (-0.95, 0.95):
        p.viga((-2.0, y, -0.17), (2.0, y, -0.17), 0.16, 0.16)
    for x in (-1.9, 1.9):  # nudos de soga en los bordes
        for y in (-1.12, 1.12):
            p.torno([(0.09, -0.2), (0.11, -0.1), (0.09, 0.04)], seg=6, mat="paja", M=T(x, y, 0))
    return p, 0.35


def pilote():
    p = Pieza("pilote", 3)
    p.torno([(0.15, 0.0), (0.13, 0.35), (0.145, 0.7), (0.12, 1.0)], seg=7, mat="madera_viga", jit=0.014)
    return p, 0.8


def _raiz(nombre, semilla, alto, grosor):
    """Arco de raíz de 10 m entre apoyos; a otra escala (pareja) cubre otras luces."""
    p = Pieza(nombre, semilla)
    n = 12
    eje = [Vector((-5.0 + 10.0 * i / n, p.rng.uniform(-0.25, 0.25), -0.6 + math.sin(PI * i / n) * (alto + 0.6))) for i in range(n + 1)]
    radios = [grosor * (1.25 - 0.4 * math.sin(PI * i / n) + p.rng.uniform(-0.07, 0.07)) for i in range(n + 1)]
    p.tubo(eje, radios, seg=8, mat="corteza")
    for k in range(3):  # raicillas trenzadas
        f = k * 2.1
        p.tubo([q + Vector((0, math.cos(f + i * 0.9), math.sin(f + i * 0.9))) * radios[i] * 0.95 for i, q in enumerate(eje)],
               [r * 0.22 for r in radios], seg=5, mat="corteza_muerta")
    for i in (3, 6, 9):  # muñones colgando
        q = eje[i]
        p.tubo([q, q + Vector((0.2, 0.3, -0.6)), q + Vector((0.15, 0.55, -1.3))], [radios[i] * 0.35, radios[i] * 0.18, 0.02], seg=5, mat="corteza_muerta")
    for i in range(n):
        a, b = eje[i], eje[i + 1]
        if min(a.z, b.z) - grosor < 1.9:  # por arriba de la cabeza se pasa
            r = radios[i]
            p.col_convexa([q + Vector((0, sy * r, sz * r)) for q in (a, b) for sy in (-1, 1) for sz in (-1, 1)])
    return p, 0.9


def raiz_alta():
    return _raiz("raiz_alta", 4, 4.2, 0.62)


def raiz_baja():
    return _raiz("raiz_baja", 5, 1.3, 0.6)


def arbol_madre():
    p = Pieza("arbol_madre", 6)
    p.torno([(6.2, -1.0), (4.4, 1.6), (3.7, 6.0), (3.3, 13.0), (2.7, 19.0), (1.8, 26.0), (0.9, 31.0), (0.2, 34.0)],
            seg=22, mat="corteza", estrias=11, prof=0.28, jit=0.09)
    for i in range(10):  # contrafuertes; adelante (-Y) queda la cara
        a = PI * 0.5 + (i - 4.5) * 0.55
        d = Vector((math.cos(a), math.sin(a), 0))
        p.tubo([d * 2.6 + Vector((0, 0, 6.5 - (i % 3))), d * 4.6 + Vector((0, 0, 2.2)), d * 7.0 + Vector((0, 0, 0.3)), d * 9.5 + Vector((0, 0, -0.8))],
               [1.15, 1.0, 0.65, 0.2], seg=8, mat="corteza")
    for i in range(9):  # ramas, lianas y semillas que alumbran
        a = math.tau * i / 9.0
        d = Vector((math.cos(a), math.sin(a), 0))
        base = d * 1.6 + Vector((0, 0, 20.0 + (i % 3) * 3.5))
        medio = base + d * 7.0 + Vector((0, 0, 4.0 + (i % 2) * 2.0))
        punta = base + d * 15.0 + Vector((0, 0, 5.0 + (i % 2) * 4.0))
        p.tubo([base, medio, punta], [0.95, 0.55, 0.08], seg=7, mat="corteza_muerta")
        for k, (u, v) in enumerate(((base, medio), (medio, punta))):
            q = u.lerp(v, 0.7)
            largo = 3.0 + ((i + k) % 3) * 1.3
            fin = q + Vector((0.2, 0.1, -largo))
            p.tubo([q, q.lerp(fin, 0.5) + Vector((0.25, 0, 0)), fin], [0.05, 0.035, 0.02], seg=4, mat="corteza_muerta")
            p.roca(tuple(fin), 0.28, escala=(1, 1, 1.5), ruido=0.15, mat="hongo")
    # el hueco del que sale la voz
    p.roca((0, -3.25, 4.6), 1.35, escala=(0.85, 0.35, 1.7), ruido=0.12, sub=2, mat="ladrillo_oscuro")
    p.tubo([(1.25 * math.cos(math.tau * i / 14), -3.55, 4.6 + 2.45 * math.sin(math.tau * i / 14)) for i in range(14)],
           0.34, seg=7, mat="corteza_muerta", cerrado=True)
    for x, z in ((-0.4, 5.4), (0.4, 5.4)):
        p.roca((x, -3.75, z), 0.14, mat="hongo")
    p.col_caja((0, 0, 9.0), (7.6, 7.0, 20.0))
    return p, 1.0


def hongos():
    p = Pieza("hongos", 7)
    for i in range(9):
        a, r = i * 2.4, 0.28 * math.sqrt(i)
        alto = 0.2 + p.rng.random() * 0.5
        M = T(math.cos(a) * r, math.sin(a) * r, 0) @ R(p.rng.uniform(-0.15, 0.15), "X")
        p.torno([(0.05, -0.1), (0.03, alto * 0.6), (0.035, alto)], seg=5, mat="hueso", M=M, tapas=False)
        c = 0.1 + alto * 0.22
        p.torno([(0.02, alto - 0.04), (c, alto - 0.01), (c * 0.75, alto + c * 0.4), (0.015, alto + c * 0.6)], seg=8, mat="hongo", M=M)
    return p, 0.0


def hongo_coloso():
    p = Pieza("hongo_coloso", 8)
    p.torno([(0.75, -0.3), (0.45, 0.8), (0.34, 2.8), (0.42, 4.2)], seg=10, mat="hueso", jit=0.035)
    p.torno([(0.4, 3.75), (1.9, 4.05), (2.2, 4.2)], seg=18, mat="hongo", tapas=False)  # láminas que alumbran
    p.torno([(2.2, 4.2), (1.8, 4.75), (1.0, 5.2), (0.05, 5.4)], seg=18, mat="cuero", jit=0.05)
    for i in range(14):
        a, r = i * 2.4, 0.3 + 0.12 * i
        p.roca((r * math.cos(a), r * math.sin(a), 5.42 - r * r * 0.17), 0.09, escala=(1, 1, 0.45), mat="hongo")
    p.col_caja((0, 0, 2.2), (0.8, 0.8, 4.6))
    return p, 0.6


def bote():
    p = Pieza("bote", 9)
    xs = [-1.9, -1.45, -0.8, 0.0, 0.8, 1.45, 1.9]
    anchos = [0.08, 0.5, 0.72, 0.78, 0.72, 0.5, 0.08]
    for f in (0, 1, 2):  # tres tracas por banda
        for s in (-1, 1):
            for i in range(len(xs) - 1):
                def q(j, k):
                    t = k / 3.0
                    return (xs[j], s * anchos[j] * (0.5 + 0.5 * math.sin(t * PI * 0.5)), 0.5 * t * t + 0.14 * (abs(xs[j]) / 1.9) ** 3)
                a, b = Vector(q(i, f)), Vector(q(i + 1, f))
                c, d = Vector(q(i + 1, f + 1)), Vector(q(i, f + 1))
                p.tubo([(a + d) / 2, (b + c) / 2], [(d - a).length * 0.42, (c - b).length * 0.42], seg=4, mat="madera_tabla")
    for s in (-1, 1):
        p.tubo([(x, s * a, 0.52 + 0.14 * (abs(x) / 1.9) ** 3) for x, a in zip(xs, anchos)], 0.06, seg=6, mat="madera_viga")
    p.viga((-1.5, 0, 0.0), (1.5, 0, 0.0), 0.75, 0.07, mat="madera_tabla")
    for x in (-0.7, 0.8):
        p.viga((x, -0.66, 0.36), (x, 0.66, 0.36), 0.24, 0.06, mat="madera_tabla")
    p.col_caja((0, 0, 0.2), (3.6, 1.4, 0.45))
    return p, 0.8


def alambique():
    p = Pieza("alambique", 10)
    for i in range(14):  # hornalla de piedra, abierta adelante
        a = math.tau * i / 14
        if abs(a - PI * 1.5) < 0.5:
            continue
        for z in (0.14, 0.42):
            p.bloque((1.15 * math.cos(a), 1.15 * math.sin(a), z), (0.34, 0.5, 0.27), M=None, mat="piedra_rustica")
    p.torno([(0.3, 0.5), (1.15, 0.75), (1.3, 1.45), (1.05, 2.05), (0.45, 2.4)], seg=18, mat="bronce")
    for z in (0.95, 1.75):
        p.torno([(1.31, z), (1.34, z + 0.09), (1.29, z + 0.14)], seg=18, mat="hierro", tapas=False)
    p.torno([(0.45, 2.4), (0.55, 2.75), (0.35, 3.1), (0.12, 3.25)], seg=12, mat="bronce")
    p.tubo([(0, 0, 3.2), (0.3, 0, 3.55), (1.1, 0, 3.5), (1.9, 0, 2.9), (2.4, 0, 2.2)], [0.13, 0.11, 0.09, 0.08, 0.07], seg=8, mat="bronce")
    p.tubo([(2.4 + 0.45 * math.cos(i * 0.7), 0.45 * math.sin(i * 0.7), 2.15 - i * 0.035) for i in range(40)], 0.055, seg=6, mat="bronce")
    p.torno([(0.55, 0.0), (0.68, 0.4), (0.55, 0.85)], seg=12, mat="madera_tabla", M=T(2.4, -0.2, 0), tapas=False)
    p.col_caja((0, 0, 1.5), (2.6, 2.6, 3.0))
    p.col_caja((2.4, 0, 0.45), (1.2, 1.2, 0.9))
    return p, 0.7


def costilla():
    p = Pieza("costilla", 11)
    p.tubo([(0, 0, -0.6), (0.35, 0, 0.8), (1.0, 0, 2.2), (2.0, 0, 3.2), (3.0, 0, 3.5)], [0.34, 0.28, 0.2, 0.12, 0.02], seg=7, mat="hueso")
    p.torno([(0.42, -0.4), (0.5, 0.0), (0.3, 0.35)], seg=8, mat="hueso", jit=0.05)
    p.col_caja((0.15, 0, 0.7), (0.6, 0.6, 1.8))
    return p, 1.0


def secadero():
    p = Pieza("secadero", 12)
    for x in (-1.7, 0.0, 1.7):
        p.tubo([(x, 0, 0), (x + 0.04, 0, 1.1), (x, 0, 2.1)], [0.08, 0.065, 0.05], seg=6, mat="madera_viga")
    p.tubo([(-1.85, 0, 2.02), (0, 0, 1.96), (1.85, 0, 2.02)], 0.045, seg=6, mat="madera_viga")
    for i in range(15):  # la red, con su panza
        x = -1.6 + i * 0.23
        p.tubo([(x, 0, 1.98), (x + 0.11, 0.12, 1.45), (x, 0.05, 0.85)], 0.011, seg=3, mat="paja")
    for z in (1.02, 1.28, 1.54, 1.8):
        p.tubo([(-1.65 + i * 0.41, 0.1 if 0 < i < 8 else 0.0, z - 0.05 * math.sin(PI * i / 8)) for i in range(9)], 0.011, seg=3, mat="paja")
    p.col_caja((0, 0, 1.05), (3.6, 0.25, 2.1))
    return p, 0.3


def empalizada():
    p = Pieza("empalizada", 13)
    for i in range(10):
        x = -1.8 + i * 0.4
        h = 5.6 + p.rng.random() * 0.8
        p.torno([(0.19, -0.6), (0.18, h * 0.6), (0.17, h - 0.45), (0.02, h)], seg=7, mat="madera_viga", M=T(x, 0, 0), jit=0.02)
    for z in (1.1, 4.0):
        p.viga((-2.0, -0.2, z), (2.0, -0.2, z), 0.16, 0.24, mat="madera_tabla")
    p.col_caja((0, 0, 2.8), (4.0, 0.7, 6.4))
    return p, 0.8


def reja_paso():
    p = Pieza("reja_paso", 14)
    for i in range(13):
        x = -1.92 + i * 0.32
        p.torno([(0.05, -0.4), (0.05, 4.3), (0.09, 4.45), (0.005, 4.8)], seg=6, mat="hierro", M=T(x, 0, 0))
    for z in (0.5, 2.2, 3.9):
        p.viga((-2.05, 0, z), (2.05, 0, z), 0.09, 0.12, mat="hierro")
    for x in (-0.8, 0.8):  # el sello de la Orden
        p.tubo([(x + 0.45 * math.cos(math.tau * i / 16), -0.08, 2.2 + 0.45 * math.sin(math.tau * i / 16)) for i in range(16)],
               0.04, seg=5, mat="bronce", cerrado=True)
    p.col_caja((0, 0, 2.3), (4.1, 0.4, 5.0))
    return p, 0.4


def portico():
    p = Pieza("portico", 15)
    for x in (-5.0, 5.0):
        z = -0.3
        for h in (0.9, 0.8, 0.85, 0.75, 0.8, 0.7):
            p.bloque((x, 0, z + h / 2), (1.5, 1.5, h - 0.03), bisel=0.07, desorden=0.05)
            z += h
        p.torno([(1.05, 4.55), (1.1, 4.8), (0.5, 5.35), (0.05, 5.5)], seg=4, mat="piedra_tallada", M=T(x, 0, 0) @ R(PI / 4))
        p.col_caja((x, 0, 2.3), (1.5, 1.5, 5.2))
    p.viga((-5.9, 0, 4.75), (5.9, 0, 4.75), 0.55, 0.6, curva=0.0)
    for x in (-2.5, 0.0, 2.5):
        p.cadena((x, 0, 4.5), (x, 0, 3.8))
        p.roca((x, 0, 3.6), 0.2, mat="hongo")
    return p, 1.0


def tronco_hueco():
    p = Pieza("tronco_hueco", 16)
    for i in range(18):  # duelas de corteza; el frente (-Y) queda abierto
        a = math.tau * i / 18
        if abs(a - PI * 1.5) < 0.62:
            continue
        d = Vector((math.cos(a), math.sin(a), 0))
        alto = 3.4 + p.rng.random() * 1.6
        p.tubo([d * 2.15 + Vector((0, 0, -0.4)), d * 1.75 + Vector((0, 0, 1.4)), d * 1.65 + Vector((0, 0, alto))],
               [0.55, 0.36, 0.08], seg=7, mat="corteza")
        p.col_caja(tuple(d * 1.75 + Vector((0, 0, 1.6))), (0.55, 0.7, 3.4), M=None)
    return p, 1.0


def fatuo():
    p = Pieza("fatuo", 17)
    p.roca((0, 0, 0), 0.15, ruido=0.08, sub=2, mat="hongo")
    for i in range(3):
        a = i * 2.1
        p.tubo([(0, 0, 0), (0.14 * math.cos(a), 0.14 * math.sin(a), -0.18), (0.1 * math.cos(a + 1), 0.1 * math.sin(a + 1), -0.4)],
               [0.05, 0.025, 0.003], seg=4, mat="hongo")
    return p, 0.0


def fatuo_risueno():
    p = Pieza("fatuo_risueno", 18)
    p.roca((0, 0, 0), 0.15, ruido=0.2, sub=2, mat="vidrio_luz")
    for i in range(3):
        a = i * 2.1
        p.tubo([(0, 0, 0), (0.18 * math.cos(a), 0.18 * math.sin(a), 0.14), (0.26 * math.cos(a), 0.26 * math.sin(a), 0.05)],
               [0.05, 0.025, 0.003], seg=4, mat="vidrio_luz")
    return p, 0.0


PIEZAS = [tablado, pasarela, pilote, raiz_alta, raiz_baja, arbol_madre, hongos, hongo_coloso, bote, alambique, costilla,
          secadero, empalizada, reja_paso, portico, tronco_hueco, fatuo, fatuo_risueno]

if __name__ == "__main__":
    total = 0
    for f in PIEZAS:
        if sys.argv[1:] and f.__name__ not in sys.argv[1:]:
            continue
        kit.reset()
        pieza, musgo = f()
        tris = pieza.tris()
        total += tris
        kit.exportar(pieza.listo(musgo=musgo, suelo=None if f.__name__.startswith("fatuo") else 0.0), SALIDA)
        print("TRIS", f.__name__, tris, flush=True)
    print("TOTAL", total)
