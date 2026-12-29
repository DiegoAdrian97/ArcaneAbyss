"""Piezas propias de la Cordillera de Cristal → assets/regions/cordillera/*.glb (con sus colisiones).

    /home/claude/bl/bin/python tools/arte/cordillera.py
Ejes Blender: Z arriba. Los materiales salen con nombre: el juego pone el suyo (MaterialLibrary)."""
import math
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import kit  # noqa: E402
from kit import bmesh, Vector  # noqa: E402

SALIDA = os.path.join(kit.RAIZ, "assets/regions/cordillera")
TAU = math.tau


def gema(p, rng, x, y, z, radio, alto, inclina=0.0, giro=0.0, mat="cristal_hielo", lados=6):
    """Prisma de cristal con punta, facetado."""
    bm = bmesh.new()
    anillos = []
    for h, r in ((0.0, radio * 0.8), (alto * 0.72, radio)):
        anillos.append([bm.verts.new((math.cos(TAU * i / lados) * r, math.sin(TAU * i / lados) * r, h)) for i in range(lados)])
    punta = bm.verts.new((rng.uniform(-.2, .2) * radio, rng.uniform(-.2, .2) * radio, alto))
    a, b = anillos
    bm.faces.new(a[::-1])
    for i in range(lados):
        bm.faces.new((a[i], a[(i + 1) % lados], b[(i + 1) % lados], b[i]))
        bm.faces.new((b[i], b[(i + 1) % lados], punta))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    p.add(bm, mat, kit.T(x, y, z) @ kit.R(giro) @ kit.R(inclina, "X"))


def racimo(p, rng, n, radio, alto, mat, z=0.0):
    for i in range(n):
        a = TAU * i / n + rng.uniform(-.3, .3)
        d = radio * rng.uniform(.45, 1.0)
        gema(p, rng, math.cos(a) * d, math.sin(a) * d, z - .1, .14 + rng.random() * .12, alto * rng.uniform(.3, .65),
             rng.uniform(.15, .55), a - math.pi / 2, mat)


def cristal_afinar(p, rng):
    p.torno([(0, 0), (1.25, 0), (1.15, .3), (.8, .42), (0, .42)], seg=10, mat="piedra_tallada")
    for i in range(6):
        a = TAU * i / 6
        p.roca((math.cos(a) * 1.45, math.sin(a) * 1.45, .08), .3, (1, 1, .7), mat="roca_helada")
    gema(p, rng, 0, 0, .35, .5, 3.4)
    racimo(p, rng, 6, .7, 2.2, "cristal_hielo", .4)
    p.col_caja((0, 0, 1.2), (1.5, 1.5, 2.4))


def cristal_cantor(p, rng):
    p.torno([(0, 0), (.6, 0), (.5, .22), (0, .25)], seg=8, mat="piedra_tallada")
    gema(p, rng, 0, 0, .2, .24, 1.5)
    racimo(p, rng, 4, .34, .9, "cristal_hielo", .18)
    p.col_caja((0, 0, .8), (.6, .6, 1.6))


def lago_hielo(p, rng):
    """Lámina del Lago Espejo: porciones apenas desparejas, con las juntas como grietas."""
    n = 18
    borde = [29.0 + rng.uniform(-1.6, 1.0) for _ in range(n)]
    medio = [13.0 + rng.uniform(-3.5, 3.5) for _ in range(n)]
    pt = lambda r, i: (math.cos(TAU * i / n) * r[i % n], math.sin(TAU * i / n) * r[i % n])
    for i in range(n):
        for poli in ([(0, 0), pt(medio, i), pt(medio, i + 1)], [pt(medio, i), pt(borde, i), pt(borde, i + 1), pt(medio, i + 1)]):
            cx, cy = (sum(c[k] for c in poli) / len(poli) for k in (0, 1))
            junto = [(cx + (x - cx) * .992, cy + (y - cy) * .992) for x, y in poli]
            p.prisma(junto, -.2, .03 + rng.uniform(0, .025), bisel=0, mat="hielo", eje="z", rot_uv=False)
    for i in range(n * 2):
        a, r = TAU * i / (n * 2) + rng.uniform(-.05, .05), 29.6 + rng.uniform(-.8, .8)
        p.roca((math.cos(a) * r, math.sin(a) * r, 0), rng.uniform(.35, .9), (1.2, 1, .55), mat="nieve")


def plataforma(p, rng):
    """Roca flotante: tapa plana y nevada (se pisa), panza en punta."""
    n = 11
    tapa = [(math.cos(TAU * i / n) * rng.uniform(2.1, 2.7), math.sin(TAU * i / n) * rng.uniform(2.1, 2.7)) for i in range(n)]
    p.prisma(tapa, -.18, 0, bisel=.05, mat="nieve", eje="z")
    p.prisma([(x * .97, y * .97) for x, y in tapa], -.8, -.18, bisel=.08, mat="roca_helada", eje="z", jit=.12)
    for k, (z, r) in enumerate(((-1.3, 1.5), (-2.0, .9), (-2.6, .4))):
        p.roca((rng.uniform(-.3, .3), rng.uniform(-.3, .3), z), r, (1, 1, .8), mat="roca_helada")
    for i in range(5):
        a = rng.random() * TAU
        gema(p, rng, math.cos(a) * 1.1, math.sin(a) * 1.1, -1.2, .16, rng.uniform(.8, 1.5), math.pi + rng.uniform(-.4, .4), a)
    p.col_caja((0, 0, -.4), (4.0, 4.0, .8))


def barrera(p, rng):
    """Muro de hielo y nieve que tapa un paso: 18 m de ancho, 9 de alto."""
    for i in range(17):
        x = -8.6 + i * 1.08
        gema(p, rng, x, rng.uniform(-.5, .5), -.3, rng.uniform(.7, 1.05), rng.uniform(5.5, 9.0), rng.uniform(-.12, .12), rng.random(), "hielo")
        if i % 3 == 1:
            gema(p, rng, x + .4, -.9, -.2, .3, rng.uniform(1.6, 3.0), rng.uniform(.2, .5), 0, "cristal_hielo")
    for i in range(14):
        p.roca((-8.6 + i * 1.32, rng.uniform(-.9, .9), .35), rng.uniform(.8, 1.5), (1.1, 1, .7), mat="nieve", sub=2, ruido=.14)
    p.col_caja((0, 0, 6.0), (18.0, 1.6, 12.0))


def nieve(p, rng):
    """Montículo de nieve acumulada (sin colisión: se pisa)."""
    for x, y, r in ((0, 0, 1.7), (1.4, .4, 1.1), (-1.2, -.5, 1.0), (.2, 1.0, .8)):
        p.roca((x, y, -r * .12), r, (1.25, 1, .34), mat="nieve", sub=3, ruido=.06)


def arco_hielo(p, rng):
    for i in range(15):
        a = math.pi * i / 14
        r = 4.3
        p.roca((math.cos(a) * r, rng.uniform(-.15, .15), math.sin(a) * r * 1.05), rng.uniform(.62, .9), (1, .8, 1), mat="hielo")
        if 2 < i < 12 and i % 2:
            gema(p, rng, math.cos(a) * r, 0, math.sin(a) * r * 1.05 - .5, .14, rng.uniform(.8, 1.6), math.pi, 0, "hielo")
    for s in (-4.3, 4.3):
        p.col_caja((s, 0, 1.2), (1.4, 1.2, 2.4))


PIEZAS = [cristal_afinar, cristal_cantor, lago_hielo, plataforma, barrera, nieve, arco_hielo]

if __name__ == "__main__":
    for fn in PIEZAS:
        kit.reset()
        p = kit.Pieza(fn.__name__, seed=7)
        fn(p, random.Random(fn.__name__))
        obj = p.listo(suelo=None, musgo=0.0, ao_dist=0.5)
        kit.exportar(obj, SALIDA)
        print(fn.__name__, p.tris(), "tris")
