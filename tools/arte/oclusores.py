"""Oclusores de los modelos que tapan la vista → data/oclusores.json

    python tools/arte/oclusores.py        (necesita trimesh, embreex y scipy)

Parte de las formas de choque del GLB, las achica y comprueba con rayos desde 120 direcciones que la malla visible tape
todo lo que taparía el oclusor. Lo que deja pasar la vista se achica más o se descarta: un oclusor de más hace
desaparecer cosas que se ven. Volver a correrlo si cambia un modelo grande.
"""
import glob
import json
import math
import os
import sys

import numpy as np
import trimesh
from trimesh.ray.ray_pyembree import RayMeshIntersector

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MODELOS = os.path.join(RAIZ, "assets/models")
AREA = 5.0  # m² de la cara más grande; menos no vale la pena
ALTO = 1.8  # una losa no tapa nada
FLOTAN = ("isla_roca_", "roca_flotante")  # el resto apoya en el terreno, que tapa por debajo
FALLA = 0.002  # rayos que pueden pasar (bordes)
ACHICA = (.97, .93, .88, .82, .75, .67, .58)
CALADOS = ("llama", "telarana", "emisivo", "agua", "hojas", "enredadera")
HUECOS = ("capilla", "casa_jugador", "casa_ysra", "taberna", "herreria", "establo", "galpon", "torre", "tienda", "sede_",
          "aguja_c", "puerta_", "puente", "portal", "pozo", "santuario", "fractura")  # la cámara puede estar adentro
SIN_CHOQUE = ("isla_roca_",)  # sin forma propia: se prueba con la envolvente

rng = np.random.default_rng(7)
DIRS = [np.array((math.cos(e) * math.cos(a), math.sin(e), math.cos(e) * math.sin(a)))
        for e in (-.6, -.15, 0, .3, .8) for a in np.linspace(0, math.tau, 24, endpoint=False)]


def leer(ruta):
    """(malla visible sin puertas ni calados, [puntos de cada forma de choque])"""
    esc = trimesh.load(ruta, process=False)
    vis, cols = [], []
    for nodo in esc.graph.nodes_geometry:
        m, geo = esc.graph[nodo]
        g = esc.geometry[geo].copy()
        g.apply_transform(m)
        if "colonly" in nodo:
            if not nodo.startswith("col_p"):
                cols.append(g.vertices)
        elif not nodo.startswith("puerta"):
            mat = getattr(getattr(g.visual, "material", None), "name", "") or ""
            if not mat.startswith(CALADOS):
                vis.append(trimesh.Trimesh(g.vertices, g.faces, process=False))
    return trimesh.util.concatenate(vis), cols


class Probador:
    def __init__(self, vis):
        n = vis.face_normals
        self.por_dir = []
        for d in DIRS:  # el motor no dibuja las caras de espalda
            caras = vis.faces[(n @ d) < -1e-4]
            self.por_dir.append(RayMeshIntersector(trimesh.Trimesh(vis.vertices, caras, process=False)) if len(caras) else None)

    def tapa(self, casco, hueco):
        """Fracción de rayos que atraviesan el casco sin chocar antes con la malla visible. En los
        huecos se mira también de cerca: la cámara puede estar adentro."""
        peor = self._tapa(casco, 200.0)
        if peor <= FALLA and hueco:
            peor = max(peor, self._tapa(casco, .6))
        return peor

    def _tapa(self, casco, lejos):
        pasan = total = 0
        ray = RayMeshIntersector(casco)
        p, _ = trimesh.sample.sample_surface(casco, 260, seed=3)
        for d, vis in zip(DIRS, self.por_dir):
            dd = np.tile(d, (len(p), 1))
            entra, r, _ = ray.intersects_location(p - dd * 200, dd, multiple_hits=False)
            o = p - dd * 200
            o[r] = entra - dd[r] * lejos
            sale, r, _ = ray.intersects_location(p + dd * 200, -dd, multiple_hits=False)  # cara de atrás
            fin = np.einsum("ij,ij->i", sale - o[r], dd[r])
            total += len(r)
            if vis is None:
                pasan += len(r)
                continue
            choque = np.full(len(p), np.inf)
            donde, q, _ = vis.intersects_location(o, dd, multiple_hits=False)
            choque[q] = np.einsum("ij,ij->i", donde - o[q], dd[q])
            pasan += int((choque[r] > fin + .05).sum())
        return pasan / max(total, 1)


def area(casco):
    s = np.sort(casco.extents)
    return s[1] * s[2]


def main():
    out = {}
    rutas = sorted(glob.glob(MODELOS + "/env/*/*.glb") + glob.glob(MODELOS + "/nat/acantilado_*.glb") + glob.glob(MODELOS + "/nat/roca_*.glb"))
    for ruta in rutas:
        nombre = os.path.relpath(ruta, MODELOS)[:-4]
        try:
            vis, cols = leer(ruta)
        except Exception as e:  # noqa: BLE001
            print("NO SE LEE", nombre, e)
            continue
        if os.path.basename(nombre).startswith(SIN_CHOQUE):
            cols = [vis.vertices]
        elif nombre.startswith("nat/"):
            cols = cols + [vis.vertices]
        elif os.path.basename(nombre).startswith("pieza_pared") and "puerta" not in nombre:
            cols = [trimesh.creation.box((2.0, 3.0, .1)).apply_translation((0, 1.5, 0)).vertices]
        if not isinstance(vis, trimesh.Trimesh) or not len(vis.faces) or np.sort(vis.extents)[1] < 1.9:
            continue
        if not os.path.basename(nombre).startswith(FLOTAN):
            suelo = trimesh.Trimesh([(-99, .05, -99), (99, .05, -99), (99, .05, 99), (-99, .05, 99)], [(0, 1, 2), (0, 2, 3)], process=False)
            vis = trimesh.util.concatenate([vis, suelo])  # caras hacia abajo: frena lo que entra por el piso
        prueba, buenos = None, []
        for pts in cols:
            pts = np.asarray(pts)
            try:
                base = trimesh.convex.convex_hull(pts)
            except Exception:  # noqa: BLE001
                continue
            if area(base) < AREA or base.extents[1] < ALTO:
                continue
            prueba = prueba or Probador(vis)
            c = (base.vertices.min(0) + base.vertices.max(0)) / 2
            for k in ACHICA:
                casco = trimesh.Trimesh(c + (base.vertices - c) * k, base.faces, process=False)
                if area(casco) < AREA or casco.extents[1] < ALTO:
                    break
                f = prueba.tapa(casco, os.path.basename(nombre).startswith(HUECOS))
                if f <= FALLA:
                    buenos.append((casco, k, f))
                    break
        if buenos:
            out[nombre] = [{"v": [round(float(x), 3) for x in b.vertices.ravel()], "i": [int(x) for x in b.faces.ravel()]} for b, _, _ in buenos]
        print(f"{nombre:32s} formas {len(cols):3d} sirven {len(buenos)}", [(round(k, 2), [round(float(x), 1) for x in b.extents]) for b, k, _ in buenos][:6], flush=True)
    with open(os.path.join(RAIZ, "data/oclusores.json"), "w") as f:
        json.dump(out, f, separators=(",", ":"))
    print(len(out), "modelos", sum(len(p["i"]) // 3 for v in out.values() for p in v), "triángulos")


if __name__ == "__main__":
    main()
