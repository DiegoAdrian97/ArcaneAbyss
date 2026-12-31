"""Senderos a pie: une la red de caminos, las zonas hechas y los lugares sueltos que valen la pena, y redibuja los dos mapas.
Lee el relieve y el agua de mundo.res, los lugares de mundo.json y FIJOS, y las huellas; no toca el terreno: deja solo
data/senderos.json, que sector.gd pinta encima al armar cada sector. Mismo resultado siempre, menos de un minuto.
Uso (con numpy, scipy, Pillow y zstandard): python3 tools/mundo/senderos.py"""
import json, os, re, struct, subprocess, sys
import numpy as np
import zstandard
from scipy import ndimage, sparse
from scipy.sparse.csgraph import dijkstra
from scipy.spatial import Delaunay, cKDTree

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))
X0, Z0, N, G, C = -4096.0, -3328.0, 2048, 1024, 8.0  # la búsqueda va en celdas de 8 m
MANO = [(0, 0, 384), (0, 928, 544), (-800, 928, 256), (800, 928, 256)]
SEPARA = 620  # metros entre un hito y otro
VECINO = 1500  # hasta dónde se unen dos vecinos
BORDE = 300  # contra el fin del mapa no hay a dónde ir
HONDO = 0.9  # más hondo no se cruza (la corriente arrastra desde 1,7)
# Con qué se marca el sendero en cada región: la capa de terreno que más se distingue del suelo de ahí.
CAPA = {"valle": 2, "ciudad": 2, "marjal": 2, "archipielago": 2, "sumergido": 2, "pantano_almas": 6, "cordillera": 6,
        "cumbres_eternas": 6, "calcinadas": 6, "desierto_cristal": 15, "dimension_vacio": 14}
HITOS = ["torre", "santuario", "ruina", "columnata", "cupula", "fortin", "posta", "obelisco", "forja", "granja", "oasis", "refugio", "aguja",
         "campana", "altar_nieve", "arco_cielo", "naufragio", "mirada", "lenadores", "gruta", "menhires", "hongal", "arboleda"]


def mundo():
    """Los arreglos de mundo.res (recurso binario de Godot comprimido con zstd por bloques)."""
    b = open(os.path.join(RAIZ, "assets/mundo/mundo.res"), "rb").read()
    assert b[:4] == b"RSCC", "mundo.res cambió de formato"
    _, bloque, total = struct.unpack("<III", b[4:16])
    n = total // bloque + 1
    en, dz, partes = 16 + 4 * n, zstandard.ZstdDecompressor(), []
    for s in struct.unpack(f"<{n}I", b[16:en]):
        partes.append(dz.decompress(b[en:en + s], max_output_size=bloque))
        en += s
    crudo, en, out = b"".join(partes)[:total], 0, {}
    for nombre, tam in (("alto", N * N * 2), ("suelo", N * N), ("mezcla", N * N), ("pasto", N * N), ("bosque", N * N), ("zona", G * G), ("agua", (G + 1) ** 2 * 2)):
        en = crudo.index(struct.pack("<I", tam), en) + 4
        out[nombre] = np.frombuffer(crudo, "<u2" if nombre in ("alto", "agua") else "u1", tam // (2 if nombre in ("alto", "agua") else 1), en)
        en += tam
    metros = lambda a, lado: a.reshape(lado, lado) * 0.01 - 40.0
    return metros(out["alto"], N), metros(out["agua"], G + 1), out["zona"].reshape(G, G), out


def fijos():
    """Los lugares puestos a mano en mundo.gd."""
    txt = open(os.path.join(RAIZ, "src/world/mundo/mundo.gd"), encoding="utf-8").read()
    txt = txt[txt.index("const FIJOS"):]
    txt = txt[:txt.index("\n]")]
    out = [{"t": m[0], "x": float(m[1]), "z": float(m[2]), "r": float(m[3])}
           for m in re.findall(r'\{"t": "(\w+)", "x": ([-\d.]+), "z": ([-\d.]+),[^}]*?"r": ([\d.]+)', txt)]
    assert len(out) == txt.count('{"t":'), "hay un lugar de FIJOS que no se pudo leer"
    return out


def dentro(p, poli):
    x, z = p
    return sum((a[1] > z) != (b[1] > z) and x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0] for a, b in zip(poli, poli[1:] + poli[:1])) % 2 == 1


def libre_de_mano(p):
    return all(max(abs(p["x"] - cx), abs(p["z"] - cz)) > m + 6 for cx, cz, m in MANO)


def huella(zid):
    ruta = os.path.join(RAIZ, "docs/rework-mapa/huellas", zid + ".json")
    return json.load(open(ruta, encoding="utf-8")) if os.path.exists(ruta) else {}


alto, agua, zona, _ = mundo()
info = json.load(open(os.path.join(RAIZ, "data/mundo.json"), encoding="utf-8"))
ZONAS = json.load(open(os.path.join(RAIZ, "docs/rework-mapa/zonas.json"), encoding="utf-8"))
FIJOS = fijos()
sueltos = [p for p in info["lugares"] if not any(np.hypot(f["x"] - p["x"], f["z"] - p["z"]) < f["r"] + p["r"] for f in FIJOS)]
lugares = FIJOS + sueltos

# ---------------------------------------------------------------- por dónde se puede
eje = (np.arange(G) + 0.5) * C
X, Z = np.meshgrid(X0 + eje, Z0 + eje)
h = alto.reshape(G, 2, G, 2).mean((1, 3))
gz, gx = np.gradient(alto, 4.0)
pend = np.hypot(gx, gz).reshape(G, 2, G, 2).max((1, 3))
secas = open(os.path.join(RAIZ, "src/world/mundo/mundo_data.gd"), encoding="utf-8").read().split("const SECAS", 1)[1].split("\n", 1)[0]
aX, aZ = np.meshgrid(X0 + 8 * np.arange(G + 1), Z0 + 8 * np.arange(G + 1))
for x, z, r in re.findall(r"Vector3\(([-\d.]+), ([-\d.]+), ([-\d.]+)\)", secas):  # lagunas que el juego seca
    agua = np.where(np.hypot(aX - float(x), aZ - float(z)) < float(r), -40.0, agua)
nivel = np.maximum.reduce([agua[:-1, :-1], agua[1:, :-1], agua[:-1, 1:], agua[1:, 1:]])
hondo = np.where(nivel > -39.9, nivel - alto.reshape(G, 2, G, 2).min((1, 3)), 0).clip(0)
libre = (hondo < HONDO) & (pend < 0.8) & (np.abs(X) < 4096 - BORDE) & (np.abs(Z - 768) < 4096 - BORDE)
for cx, cz, m in MANO:
    libre &= (np.abs(X - cx) > m + 6) | (np.abs(Z - cz) > m + 6)
azar = np.random.default_rng(7)  # claros y espesuras inventados: con ellos el sendero serpentea en vez de ir derecho
ondas = sum(k * np.clip(ndimage.zoom(azar.random((G // e + 1, G // e + 1)), e, order=3)[:G, :G], 0, 1) for e, k in ((8, 1.6), (24, 1.6)))
vaiven = [ndimage.zoom(azar.uniform(-14, 14, (G // 12 + 2, G // 12 + 2)), 12, order=3)[:G, :G] for _ in "xz"]
peso = 0.8 + (pend / 0.45) ** 2 + np.where(hondo > 0.05, 4 + hondo * 8, 0) + ondas
peso += (1 - np.clip((4096 - BORDE - np.maximum(np.abs(X), np.abs(Z - 768))) / 250, 0, 1)) * 4  # lejos del borde del mapa
duenio = np.full((G, G), -1, np.int32)  # qué lugar ocupa cada celda
for i, p in enumerate(lugares):
    r = p["r"] + 5
    a, b = int((p["z"] - r - Z0) // C), int((p["x"] - r - X0) // C)
    v = (slice(max(a, 0), a + int(2 * r // C) + 3), slice(max(b, 0), b + int(2 * r // C) + 3))
    d = np.hypot(X[v] - p["x"], Z[v] - p["z"])
    duenio[v] = np.where(d < r, i, duenio[v])

celda = lambda x, z: (int((z - Z0) // C), int((x - X0) // C))
red = np.zeros((G, G), bool)  # celdas que ya tienen camino
puntos_red = []


def anotar(pts):
    pts = np.asarray(pts, float)
    largo = np.r_[0, np.cumsum(np.hypot(*np.diff(pts, axis=0).T))]
    s = np.arange(0, largo[-1] + 1, 2.0)
    fino = np.c_[np.interp(s, largo, pts[:, 0]), np.interp(s, largo, pts[:, 1])]
    red[((fino[:, 1] - Z0) // C).astype(int), ((fino[:, 0] - X0) // C).astype(int)] = True
    puntos_red.extend(fino.tolist())


for _, pts in info["caminos"]:
    anotar(pts)

VECINAS = [(0, 1), (1, 0), (1, 1), (1, -1)]


def ruta(de, a, margen, propios):
    """El camino más cómodo entre dos puntos (o hasta la red si `a` es None). Reusar lo que ya hay cuesta un tercio."""
    f0, c0 = celda(*de)
    f1, c1 = celda(*a) if a is not None else (f0, c0)
    m = int(margen // C)
    fa, fb, ca, cb = max(min(f0, f1) - m, 0), min(max(f0, f1) + m, G - 1), max(min(c0, c1) - m, 0), min(max(c0, c1) + m, G - 1)
    v = (slice(fa, fb + 1), slice(ca, cb + 1))
    ok = (libre[v] & (duenio[v] < 0) | red[v]) | np.isin(duenio[v], propios)
    ok[f0 - fa, c0 - ca] = ok[f1 - fa, c1 - ca] = True
    w, hh = np.where(red[v], 0.35, peso[v]), h[v]
    F, K = ok.shape
    ids = np.arange(F * K).reshape(F, K)
    filas, cols, vals = [], [], []
    for dz, dx in VECINAS:
        A = (slice(0, F - dz), slice(max(0, -dx), K - max(0, dx)))
        B = (slice(dz, F), slice(max(0, dx), K - max(0, -dx)))
        paso = C * np.hypot(dz, dx)
        sube = np.abs(hh[B] - hh[A]) / paso
        bien = ok[A] & ok[B] & ((sube < 0.6) | red[v][A] & red[v][B])
        costo = paso * ((w[A] + w[B]) / 2 + (sube / 0.2) ** 2)
        filas.append(ids[A][bien]); cols.append(ids[B][bien]); vals.append(costo[bien])
    g = sparse.csr_matrix((np.concatenate(vals), (np.concatenate(filas), np.concatenate(cols))), (F * K, F * K))
    dist, ant = dijkstra(g, directed=False, indices=ids[f0 - fa, c0 - ca], return_predecessors=True)
    if a is not None:
        fin = ids[f1 - fa, c1 - ca]
    else:
        en_red = np.where(red[v].ravel(), dist, np.inf)
        fin = int(np.argmin(en_red))
        if not np.isfinite(en_red[fin]):
            return None
    if not np.isfinite(dist[fin]):
        return None
    out = [fin]
    while ant[out[-1]] >= 0:
        out.append(ant[out[-1]])
    f, c = np.divmod(np.array(out[::-1]), K)
    return np.c_[f + fa, c + ca]


def suave(p, veces):
    for _ in range(veces):
        p = np.r_[p[:1], (p[:-2] + 2 * p[1:-1] + p[2:]) / 4, p[-1:]]
    return p


def ondear(p):
    """Corre cada punto unos metros según dónde está, para que no queden rectas; las puntas no se mueven."""
    f, c = (p[:, 1] - Z0) / C, (p[:, 0] - X0) / C
    k = np.minimum(np.arange(len(p)), np.arange(len(p))[::-1]).clip(0, 6)[:, None] / 6
    return p + k * np.c_[ndimage.map_coordinates(vaiven[0], [f, c], order=1), ndimage.map_coordinates(vaiven[1], [f, c], order=1)]


def al4(x, z, m):
    return ndimage.map_coordinates(m, [(np.asarray(z) - Z0 - 0.5) / 4, (np.asarray(x) - X0 - 0.5) / 4], order=1, mode="nearest")


def pasable(p, propios):
    """Que la curva suavizada siga pasando por donde se puede."""
    d = np.hypot(*np.diff(p, axis=0).T)
    s = np.r_[0, np.cumsum(d)]
    q = np.arange(0, s[-1], 2.0)
    x, z = np.interp(q, s, p[:, 0]), np.interp(q, s, p[:, 1])
    f, c = ((z - Z0) // C).astype(int), ((x - X0) // C).astype(int)
    y = al4(x, z, alto)
    return bool(((libre[f, c] | red[f, c]) & ((duenio[f, c] < 0) | np.isin(duenio[f, c], propios) | red[f, c])).all()) and (len(y) < 3 or np.abs(y[2:] - y[:-2]).max() < 3.4)


senderos = []


def trazar(de, a, margen, propios=(), corte=()):
    """Traza un tramo y anota solo lo nuevo. `corte`: círculos (x, z, r) de los que el sendero sale recién en el borde."""
    cs = ruta(de, a, margen, list(propios))
    if cs is None:
        return False
    xz = np.c_[X0 + (cs[:, 1] + 0.5) * C, Z0 + (cs[:, 0] + 0.5) * C]
    xz[0] = de
    if a is not None:
        xz[-1] = a
    vieja = ndimage.binary_dilation(red)[cs[:, 0], cs[:, 1]]
    vieja[[0, -1]] = red[cs[[0, -1], 0], cs[[0, -1], 1]]
    arbol = cKDTree(puntos_red)
    i, hubo = 0, False
    while i < len(cs):  # tramos seguidos fuera de la red, enganchados a ella en las dos puntas
        if vieja[i]:
            i += 1
            continue
        j = i
        while j < len(cs) and not vieja[j]:
            j += 1
        p = xz[i:j]
        if i > 0:
            p = np.r_[[puntos_red[arbol.query(p[0])[1]]], p]
        if j < len(cs):
            p = np.r_[p, [puntos_red[arbol.query(p[-1])[1]]]]
        i = j
        for q in (ondear(suave(p, 14)), suave(p, 14), suave(p, 5), suave(p, 1), p):
            if pasable(q, propios):
                break
        for x, z, r in corte:
            fuera = np.hypot(q[:, 0] - x, q[:, 1] - z) > r
            if fuera.any() and not fuera[0]:
                k = int(np.argmax(fuera))
                q = q[max(k - 1, 0):]
                t = r / max(np.hypot(q[0, 0] - x, q[0, 1] - z), 1e-3)
                if t > 1.05:
                    q[0] = (q[0] - (x, z)) * t + (x, z)
            fuera = np.hypot(q[:, 0] - x, q[:, 1] - z) > r
            if fuera.any() and not fuera[-1]:
                q = q[:len(q) - int(np.argmax(fuera[::-1]))]
        if len(q) >= 2 and np.hypot(*np.diff(q, axis=0).T).sum() > 6:
            nuevos.append(q)
            hubo = True
    for q in nuevos:
        senderos.append(q)
        anotar(q)
    nuevos.clear()
    return True


nuevos = []
# ---------------------------------------------------------------- 1. cada zona, a la red
nodos, sin_llegar = [], []  # nodo: x, z, propios, corte
for z in ZONAS:
    suyos = [i for i, f in enumerate(FIJOS) if dentro((f["x"], f["z"]), z["poligono_mundo"])]
    if not suyos:
        print("sin lugares en FIJOS:", z["id"])
        continue
    hu = huella(z["id"])
    # El principal es el más grande; uno que cae sobre una zona hecha a mano no recibe senderos (ahí el suelo es otro).
    afuera = [i for i in suyos if libre_de_mano(FIJOS[i])]
    jefe = max(afuera or suyos, key=lambda i: (FIJOS[i]["r"], -i))
    f = FIJOS[jefe]
    puertas = [tuple(e) for e in hu.get("entradas", [])]
    z["_"] = {"suyos": suyos, "jefe": jefe, "puertas": puertas}
    corte = [] if puertas else [(f["x"], f["z"], f["r"])]
    nodos.append({"id": z["id"], "x": puertas[0][0] if puertas else f["x"], "z": puertas[0][1] if puertas else f["z"], "propios": [jefe], "corte": corte, "zona": True})
cerca = cKDTree(puntos_red)
for n in sorted(nodos, key=lambda n: cerca.query((n["x"], n["z"]))[0]):
    n["llega"] = any(trazar((n["x"], n["z"]), None, m, n["propios"], n["corte"]) for m in (900, 2600))
    if not n["llega"]:
        sin_llegar.append(n["id"])
# ---------------------------------------------------------------- 2. adentro de cada zona, de parada en parada
for z in ZONAS:
    if "_" not in z:
        continue
    q = z["_"]
    for i in sorted(q["suyos"], key=lambda i: np.hypot(FIJOS[i]["x"] - FIJOS[q["jefe"]]["x"], FIJOS[i]["z"] - FIJOS[q["jefe"]]["z"])):
        f = FIJOS[i]
        if i != q["jefe"] and libre_de_mano(f) and not trazar((f["x"], f["z"]), None, 260, [i], [(f["x"], f["z"], f["r"])]):
            print("parada sin sendero:", z["id"], f["t"])
    for e in q["puertas"][1:]:
        trazar(e, None, 260, [q["jefe"]])
# ---------------------------------------------------------------- 3. el campo abierto: hitos que vale la pena visitar
hitos = []
for t in HITOS:
    for i, p in enumerate(lugares):
        if p["t"] == t and i >= len(FIJOS) and all(np.hypot(n["x"] - p["x"], n["z"] - p["z"]) > SEPARA for n in nodos + hitos):
            hitos.append({"id": t, "x": p["x"], "z": p["z"], "propios": [i], "corte": [(p["x"], p["z"], p["r"])]})
cerca = cKDTree(puntos_red)
for n in sorted(hitos, key=lambda n: cerca.query((n["x"], n["z"]))[0]):
    n["llega"] = trazar((n["x"], n["z"]), None, 700, n["propios"], n["corte"])
nodos = [n for n in nodos + hitos if n["llega"]]
# ---------------------------------------------------------------- 4. entre vecinos, para no volver siempre por el mismo lado
xz = np.array([(n["x"], n["z"]) for n in nodos])
pares = {tuple(sorted((t[i], t[j]))) for t in Delaunay(xz).simplices.tolist() for i, j in ((0, 1), (1, 2), (0, 2))}
for a, b in sorted(pares, key=lambda q: np.hypot(*(xz[q[0]] - xz[q[1]]))):
    largo = np.hypot(*(xz[a] - xz[b]))
    medio = (xz[a] + xz[b]) / 2
    if largo < VECINO and np.hypot(*(xz - medio).T).min() >= largo / 2 - 1:  # Gabriel: nadie más en el medio
        trazar(tuple(xz[a]), tuple(xz[b]), 300, nodos[a]["propios"] + nodos[b]["propios"], nodos[a]["corte"] + nodos[b]["corte"])

# ---------------------------------------------------------------- salida


def adelgazar(p, tol=0.6):
    """Douglas-Peucker."""
    if len(p) < 3:
        return p
    d = p[-1] - p[0]
    e = np.abs(d[0] * (p[:, 1] - p[0, 1]) - d[1] * (p[:, 0] - p[0, 0])) / max(np.hypot(*d), 1e-6) if np.hypot(*d) > 1e-6 else np.hypot(*(p - p[0]).T)
    k = int(np.argmax(e))
    return np.r_[adelgazar(p[:k + 1], tol)[:-1], adelgazar(p[k:], tol)] if e[k] > tol else p[[0, -1]]


out = []
for p in senderos:
    capas = [CAPA[info["zonas"][zona[celda(x, z)]]] for x, z in p]
    i = 0
    while i < len(p) - 1:  # un tramo por capa; el corte cae en el punto donde cambia la región
        j = i + 1
        while j < len(p) - 1 and capas[j] == capas[i]:
            j += 1
        out.append([capas[i], [round(float(v), 1) for v in adelgazar(p[i:j + 1]).ravel()]])
        i = j
json.dump(out, open(os.path.join(RAIZ, "data/senderos.json"), "w"), separators=(",", ":"))
km = sum(np.hypot(*np.diff(p, axis=0).T).sum() for p in senderos) / 1000
print(f"{len(out)} tramos, {km:.1f} km; {sum(n.get('zona', False) for n in nodos)} zonas y {len(nodos) - sum(n.get('zona', False) for n in nodos)} hitos unidos; sin llegar: {sin_llegar or 'ninguna'}")
subprocess.run([sys.executable, os.path.join(RAIZ, "docs/rework-mapa/dibujar.py")], check=True)
