"""Ninguna cara mira para adentro: lo que se ve desde afuera se ve de los dos lados.

El juego no dibuja el reverso de una cara (cull_back). Una pieza armada con las caras al revés desaparece de un lado y
deja ver lo que tiene detrás. Acá, por cada parche de caras unidas, se tiran rayos para los dos lados:
- el lado con aire es el de afuera: si la cara mira para el otro, se da vuelta (con su normal);
- si hay aire de los dos lados (una lona, una tabla fina, una lápida sin espalda) se le agrega el reverso.

Uso: python tools/arte/lib/caras_afuera.py <glb>...   (kit.exportar lo llama solo)
"""
import json
import struct
import sys

import numpy as np
import bpy  # noqa: F401  (trae mathutils)
from mathutils import Vector
from mathutils.bvhtree import BVHTree

LEJOS = 1.6  # metros: más aire que esto es estar afuera
MUESTRAS = 14  # caras por parche
SOLTAS = ("follaje", "hojas", "emisivo", "agua", "pasto")


def _rayos():
    out = []
    for i in range(22):  # esfera de Fibonacci, media de cada lado de la cara
        z = 1 - (i + 0.5) / 22
        a = i * 2.399963
        r = (1 - z * z) ** 0.5
        out.append((r * np.cos(a), r * np.sin(a), z))
    return np.array(out)


RAYOS = _rayos()


def _leer(ruta):
    b = open(ruta, "rb").read()
    n = struct.unpack("<I", b[12:16])[0]
    return json.loads(b[20:20 + n]), bytearray(b[28 + n:])


TIPOS = {5121: "u1", 5123: "<u2", 5125: "<u4", 5126: "<f4"}
ANCHO = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def _dato(j, bin_, i):
    a = j["accessors"][i]
    v = j["bufferViews"][a["bufferView"]]
    k = ANCHO[a["type"]]
    t = np.dtype(TIPOS[a["componentType"]])
    ini = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    paso = v.get("byteStride", t.itemsize * k)
    if paso == t.itemsize * k:
        return np.frombuffer(bin_, t, a["count"] * k, ini).reshape(-1, k).copy()
    return np.stack([np.frombuffer(bin_, t, k, ini + paso * r) for r in range(a["count"])])


def _parches(P, T):
    """Grupo de cada triángulo: unidos por aristas de a dos y con el mismo sentido. Y si el grupo es cerrado."""
    _, w = np.unique(np.round(P / 2e-4).astype(np.int64), axis=0, return_inverse=True)
    W = w.reshape(-1)[T]
    padre = list(range(len(T)))

    def raiz(x):
        while padre[x] != x:
            padre[x] = padre[padre[x]]
            x = padre[x]
        return x
    aristas = {}
    for t, (a, b, c) in enumerate(W):
        for u, v in ((a, b), (b, c), (c, a)):
            aristas.setdefault((min(u, v), max(u, v)), []).append((t, u < v))
    rota = set()
    for e in aristas.values():
        if len(e) == 2 and e[0][1] != e[1][1]:
            padre[raiz(e[0][0])] = raiz(e[1][0])
    for e in aristas.values():
        if len(e) != 2 or e[0][1] == e[1][1]:
            for t, _ in e:
                rota.add(raiz(t))
    g = np.array([raiz(t) for t in range(len(T))])
    return g, rota


def arreglar(ruta, verboso=False):
    j, bin_ = _leer(ruta)
    assert not j.get("images"), "las texturas van aparte"
    mats = [m.get("name", "") for m in j.get("materials", [])]
    tareas, V, F, desde = [], [], [], 0
    for nodo in j["nodes"]:  # todo el modelo junto: lo que tapa a una cara puede ser de otro material
        if "mesh" not in nodo:
            continue
        for p in j["meshes"][nodo["mesh"]]["primitives"]:
            if "TEXCOORD_0" not in p["attributes"]:
                continue  # colisiones
            P = _dato(j, bin_, p["attributes"]["POSITION"]).astype(float)
            T = _dato(j, bin_, p["indices"]).reshape(-1, 3).astype(int)
            mover = np.array(nodo.get("translation", (0, 0, 0)), float) if len(j["nodes"]) > 1 else 0.0
            V.append(P + mover)
            F.append(T + desde)
            desde += len(P)
            tareas.append((p, P + mover, T, mats[p["material"]] if "material" in p else ""))
    if not tareas:
        return 0, 0
    arbol = BVHTree.FromPolygons(np.concatenate(V).tolist(), np.concatenate(F).tolist())
    rng = np.random.default_rng(5)
    nuevo_bin, vistas = bytearray(), []
    giradas = dobles = 0

    def aire(c, n):
        """Metros libres de ese lado de la cara (media de los rayos, con techo LEJOS)."""
        u = np.cross(n, (0.31, 0.83, 0.47))
        u /= np.linalg.norm(u) + 1e-9
        w = np.cross(n, u)
        o = Vector(c + n * 0.002)
        s = 0.0
        for r in RAYOS:
            d = arbol.ray_cast(o, Vector(u * r[0] + w * r[1] + n * r[2]), LEJOS)[3]
            s += LEJOS if d is None else d
        return s / len(RAYOS)

    hechos = {}
    for p, P, T, mat in tareas:
        A = p["attributes"]
        if id(p) in hechos or any(s in mat for s in SOLTAS):
            continue
        N = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
        area = np.linalg.norm(N, axis=1)
        N = N / (area[:, None] + 1e-12)
        cen = P[T].mean(1)
        grupo, rota = _parches(P, T)
        NV = _dato(j, bin_, A["NORMAL"])
        girar, doble = np.zeros(len(T), bool), np.zeros(len(T), bool)
        for g in np.unique(grupo):
            ids = np.nonzero(grupo == g)[0]
            if area[ids].sum() < 1e-9:
                continue
            if g not in rota:  # cerrado: el volumen dice
                q = P[T[ids]] - cen[ids].mean(0)
                if np.einsum("ij,ij->i", q[:, 0], np.cross(q[:, 1], q[:, 2])).sum() < 0:
                    girar[ids] = True
                m = -1.0 if girar[ids[0]] else 1.0
                el = ids if len(ids) <= 6 else rng.choice(ids, 6, replace=False, p=area[ids] / area[ids].sum())
                fr, at = np.array([(aire(cen[t], N[t] * m), aire(cen[t], -N[t] * m)) for t in el]).T
                if at.mean() > 0.12 and at.mean() > fr.mean() * 2.0:  # cerrado pero cruzado consigo mismo: los dos lados
                    doble[ids] = True
                continue
            el = ids if len(ids) <= MUESTRAS else rng.choice(ids, MUESTRAS, replace=False, p=area[ids] / area[ids].sum())
            fr, at = np.array([(aire(cen[t], N[t]), aire(cen[t], -N[t])) for t in el]).T
            w = area[el] / area[el].sum()
            f, a = float((fr * w).sum()), float((at * w).sum())
            if a > f * 1.15 and a > 0.03 and (f < 0.35 * a or f < 0.12):  # con aire de los dos lados no se sabe: va el reverso
                girar[ids] = True
                f, a = a, f
            grande = area[ids].sum() * 0.5 > 1.2 and len(ids) < 400  # el entablado del techo asoma entre las tejas
            if grande or (min(a, f) > 0.22 * max(a, f) and min(a, f) > 0.12):
                doble[ids] = True
            # lo que asoma suelto: una cara sola con aire atrás
            if not doble[ids[0]]:
                m = -1.0 if girar[ids[0]] else 1.0
                for t in ids:
                    if area[t] > 6e-4 and not doble[t]:
                        b = aire(cen[t], -N[t] * m)
                        doble[t] = b > 0.16
        S = np.where(girar[:, None], T[:, ::-1], T)
        # la normal acompaña a la cara
        gn = np.where(girar[:, None], -N, N)
        contra = np.einsum("ij,ij->i", gn, NV[T].mean(1)) < -0.05
        if not girar.any() and not doble.any() and not contra.any():
            continue
        giradas += int(girar.sum())
        dobles += int(doble.sum())
        n0 = len(P)
        # copia de los vértices con la normal dada vuelta, para lo girado y para los reversos
        S = np.where(contra[:, None], S + n0, S)
        R = S[doble][:, ::-1]
        S = np.concatenate([S, np.where(R >= n0, R - n0, R + n0)])
        usa, S = np.unique(S, return_inverse=True)
        S = S.reshape(-1, 3)
        hechos[id(p)] = (usa, S, n0)

    if hechos:
        # se reescribe el binario entero: accesores de lo tocado, los demás igual
        for nodo_m in j["meshes"]:
            for p in nodo_m["primitives"]:
                if id(p) not in hechos:
                    continue
                usa, S, n0 = hechos[id(p)]
                for nombre, i in list(p["attributes"].items()):
                    D = _dato(j, bin_, i)
                    D = np.concatenate([D, -D if nombre == "NORMAL" else D])[usa]
                    a = dict(j["accessors"][i], count=len(D))
                    if nombre == "POSITION":
                        a["min"], a["max"] = D.min(0).tolist(), D.max(0).tolist()
                    p["attributes"][nombre] = _suma(j, bin_, a, D, 34962)
                t = "<u2" if len(usa) < 65535 else "<u4"
                a = dict(type="SCALAR", componentType=5123 if t == "<u2" else 5125, count=S.size)
                p["indices"] = _suma(j, bin_, a, S.reshape(-1).astype(t), 34963)
        _compacta(j, bin_)
        _escribe(ruta, j, bin_)
    if verboso:
        print("%-22s giradas %5d  reversos %5d" % (ruta.split("/")[-1], giradas, dobles))
    return giradas, dobles


def _suma(j, bin_, acc, D, destino):
    while len(bin_) % 4:
        bin_.append(0)
    crudo = np.ascontiguousarray(D).tobytes()
    acc.pop("byteOffset", None)
    acc["bufferView"] = len(j["bufferViews"])
    j["bufferViews"].append(dict(buffer=0, byteOffset=len(bin_), byteLength=len(crudo), target=destino))
    bin_.extend(crudo)
    j["accessors"].append(acc)
    return len(j["accessors"]) - 1


def _compacta(j, bin_):
    """Fuera los accesores que nadie usa."""
    usados = []
    for m in j["meshes"]:
        for p in m["primitives"]:
            usados += [*p["attributes"].values(), p["indices"]]
    usados = sorted(set(usados))
    viejo = bytes(bin_)
    bin_.clear()
    acc, vistas, mapa = [], [], {}
    for i in usados:
        a = j["accessors"][i]
        v = j["bufferViews"][a["bufferView"]]
        while len(bin_) % 4:
            bin_.append(0)
        nv = dict(v, byteOffset=len(bin_))
        bin_.extend(viejo[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]])
        mapa[i] = len(acc)
        acc.append(dict(a, bufferView=len(vistas)))
        vistas.append(nv)
    for m in j["meshes"]:
        for p in m["primitives"]:
            p["attributes"] = {k: mapa[i] for k, i in p["attributes"].items()}
            p["indices"] = mapa[p["indices"]]
    j["accessors"], j["bufferViews"] = acc, vistas


def _escribe(ruta, j, bin_):
    while len(bin_) % 4:
        bin_.append(0)
    j["buffers"] = [dict(byteLength=len(bin_))]
    t = json.dumps(j, separators=(",", ":")).encode()
    t += b" " * (-len(t) % 4)
    with open(ruta, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 28 + len(t) + len(bin_)))
        f.write(struct.pack("<I4s", len(t), b"JSON") + t + struct.pack("<I4s", len(bin_), b"BIN\0") + bytes(bin_))


if __name__ == "__main__":
    for r in sys.argv[1:]:
        arreglar(r, True)
