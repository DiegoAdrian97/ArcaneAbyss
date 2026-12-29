#!/usr/bin/env python
"""Cosas partidas en fragmentos (Voronoi) -> assets/models/rotos/rotos.glb.

    /home/claude/bl/bin/python tools/arte/roturas.py

Nodos "<clase>_<i>": cada trozo tiene su origen en su centro y el nodo dice dónde estaba en la pieza.
Superficies "exterior" e "interior" (la cara partida).
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import org  # noqa: E402
from org import V, TAU  # noqa: E402
import bmesh  # noqa: E402

SALIDA = os.path.join(org.RAIZ, "assets/models/rotos/rotos.glb")


def voronoi(s, semillas):
    """Parte una pieza cerrada: a cada celda se le recortan los planos medios con las demás."""
    trozos = []
    for i, a in enumerate(semillas):
        bm = org.a_bm(s)
        dentro = bm.faces.layers.int.new("dentro")
        for j, b in enumerate(semillas):
            if i == j or not bm.faces:
                continue
            n = (b - a).normalized()
            geo = bm.verts[:] + bm.edges[:] + bm.faces[:]
            r = bmesh.ops.bisect_plane(bm, geom=geo, plane_co=(a + b) / 2, plane_no=n, clear_outer=True)
            borde = [e for e in r["geom_cut"] if isinstance(e, bmesh.types.BMEdge) and e.is_valid and e.is_boundary]
            if borde:
                tapa = bmesh.ops.triangle_fill(bm, edges=borde, use_beauty=True, normal=n)
                for f in tapa["geom"]:
                    if isinstance(f, bmesh.types.BMFace):
                        f[dentro] = 1
                        f.normal_update()
                        if f.normal.dot(n) < 0:
                            f.normal_flip()
        if len(bm.faces) < 4:
            bm.free()
            continue
        t = org.Malla()
        bm.verts.index_update()
        t.v = [v.co.copy() for v in bm.verts]
        for f in bm.faces:
            t.cara([v.index for v in f.verts], "interior" if f[dentro] else "exterior")
        bm.free()
        trozos.append(t)
    return trozos


def sembrar(s, n, semilla):
    """n semillas repartidas dentro de la caja de la pieza, lo más separadas posible."""
    rng = random.Random(semilla)
    mn, mx = s.caja()
    elegidas = []
    for _ in range(n):
        cand = [V(*[rng.uniform(mn[i] + (mx[i] - mn[i]) * .08, mx[i] - (mx[i] - mn[i]) * .08) for i in range(3)]) for _ in range(30)]
        elegidas.append(max(cand, key=lambda c: min((((c - e).length) for e in elegidas), default=0)))
    return elegidas


def fuentes():
    def chapa():
        return org.casco([(-.55, 0, -.1), (.5, .05, -.12), (.62, .72, -.08), (.3, 1.3, -.06), (-.35, 1.22, -.09), (-.6, .65, -.12),
                          (-.45, .1, .12), (.42, .14, .1), (.5, .7, .17), (.24, 1.2, .08), (-.28, 1.12, .1), (-.5, .62, .12), (0, .68, .2)],
                         bisel=.03, semilla=1, ruido=.02)

    def pilar():
        rng = random.Random(3)
        pts = []
        for y, r in ((0, .95), (.5, .8), (1.3, .72), (2.1, .66), (2.7, .45)):
            for i in range(9):
                a = TAU * i / 9 + y
                k = r * rng.uniform(.84, 1.1)
                pts.append((math.cos(a) * k, y + rng.uniform(-.08, .08) * (y > 0), math.sin(a) * k))
        pts.append((.2, 3.05, .1))
        return org.casco(pts, bisel=.05, semilla=3)

    def cristal():
        pts = [(.05, 2.0, 0), (-.08, 0, .04)]
        for i in range(6):
            a = TAU * i / 6
            pts += [(math.cos(a) * .44, .62, math.sin(a) * .4), (math.cos(a + .3) * .38, 1.42, math.sin(a + .3) * .36)]
        return org.casco(pts, bisel=.025, semilla=5, ruido=.03)

    return {
        "placa": (chapa(), 9), "pilar": (pilar(), 13), "cristal": (cristal(), 8),
        "hielo": (org.bulto(.75, 1, .2, 21, (1, 1.25, 1)), 10),
        "piedra": (org.bulto(1.0, 1, .25, 8, (1.1, .85, .95)), 8),
        "hueso": (org.tubo([V(0, -1, 0), V(.12, -.3, 0), V(-.08, .35, .06), V(0, 1, 0)],
                           lambda t: .2 + .22 * (math.exp(-((t - .06) / .09) ** 2) + math.exp(-((t - .94) / .09) ** 2)),
                           lados=8, tramos=10, punta=False, semilla=2), 8),
        "planta": (org.tubo([V(-.2, -1, 0), V(.25, -.35, .1), V(-.15, .3, -.12), V(.1, 1, 0)], lambda t: .46 - .24 * t,
                            lados=7, tramos=9, nudos=.2, punta=False, semilla=4), 7),
    }


def main():
    org.reset()
    todas = {}
    for clase, (s, n) in fuentes().items():
        org.orientar(s)
        trozos = voronoi(s, sembrar(s, n, n * 31 + len(clase)))
        assert 6 <= len(trozos) <= 14, f"{clase}: {len(trozos)} trozos"
        for i, t in enumerate(trozos):
            mn, mx = t.caja()
            c = (mn + mx) / 2
            t.v = [p - c for p in t.v]
            nombre = f"{clase}_{i}"
            todas[nombre] = t
            org.objeto(nombre, t, pos=c, liso=35, color=True)
        print(clase, len(trozos), "trozos", sum(t.tris() for t in trozos), "triángulos")
    org.informe("rotos", todas)
    org.exportar(SALIDA)


if __name__ == "__main__":
    main()
