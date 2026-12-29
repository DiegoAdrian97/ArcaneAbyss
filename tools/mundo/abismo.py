"""El Umbral (El Abismo): plataformas sobre el vacío. python3 tools/mundo/abismo.py
El "terreno" es solo lo que se pisa: la altura de cada plataforma y pasarela; el resto es vacío (0).
Sale a tools/mundo/out/abismo/ (lo lee build_abismo.gd) y assets/regions/abismo/mapa.png."""
import json
import math
import os

import numpy as np
from PIL import Image, ImageDraw

AQUI = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(AQUI, "out/abismo")
MAPA = os.path.join(AQUI, "../../assets/regions/abismo")
HALF = 192
ANCHO = 2.6  # medio ancho pisable de una pasarela
for d in (OUT, MAPA):
    os.makedirs(d, exist_ok=True)

# id: (x, z, radio, altura)
PLAZAS = {
    "umbral": (0, 0, 26, 40), "mirador": (0, 60, 14, 40), "archivo": (-62, -8, 18, 44), "jardin": (62, -12, 18, 38),
    "bajadores": (-70, -72, 16, 48), "cantera": (70, -76, 17, 44), "anfiteatro": (-125, -30, 20, 50),
    "nombres": (126, -36, 20, 40), "frase": (0, -118, 24, 52), "reloj": (-80, -130, 14, 54),
    "biblioteca": (82, -132, 14, 48), "pozo": (-60, 62, 14, 36), "faro": (66, 58, 14, 44),
}
# Secretos: islotes sin pasarela. Se llega por pasarela que aparece, salto en gravedad baja o sílaba que te levanta.
ISLOTES = {
    "s_hambre": (-160, -70, 7, 54), "s_madre": (162, 10, 7, 44), "s_reloj": (-116, -124, 7, 58),
    "s_origen": (30, -164, 7, 56), "s_salto": (0, 89, 7, 40), "s_tomo": (104, -150, 7, 50),
    "s_pozo": (-60, 90, 7, 62), "s_faro": (66, 88, 7, 72),
}
PUENTES = [("umbral", "mirador"), ("umbral", "archivo"), ("umbral", "jardin"), ("archivo", "bajadores"), ("jardin", "cantera"),
    ("archivo", "anfiteatro"), ("jardin", "nombres"), ("bajadores", "frase"), ("cantera", "frase"), ("bajadores", "reloj"),
    ("cantera", "biblioteca"), ("umbral", "pozo"), ("umbral", "faro"), ("anfiteatro", "bajadores"), ("nombres", "cantera"),
    ("mirador", "pozo"), ("mirador", "faro")]
FANTASMAS = [("anfiteatro", "s_hambre"), ("nombres", "s_madre"), ("reloj", "s_reloj"), ("frase", "s_origen")]
SALTOS = [("mirador", "s_salto"), ("biblioteca", "s_tomo")]  # zona de gravedad baja sobre el hueco
SILABAS = [("pozo", "s_pozo"), ("faro", "s_faro")]
TODO = {**PLAZAS, **ISLOTES}


def tramo(a, b, adentro):
    """Puntas de la pasarela, `adentro` metros dentro de cada plataforma, y su pendiente en el hueco."""
    (ax, az, ar, ah), (bx, bz, br, bh) = TODO[a], TODO[b]
    d = math.hypot(bx - ax, bz - az)
    ux, uz = (bx - ax) / d, (bz - az) / d
    hueco = d - ar - br
    p = [ax + ux * (ar - adentro), ah, az + uz * (ar - adentro)]
    q = [bx - ux * (br - adentro), bh, bz - uz * (br - adentro)]
    return p, q, hueco, abs(bh - ah) / max(hueco, 0.1)


def alturas():
    g = np.arange(-HALF, HALF + 1, dtype=np.float32)
    X, Z = np.meshgrid(g, g)
    h = np.zeros(X.shape, np.float32)
    for a, b in PUENTES:
        (ax, az, ar, ah), (bx, bz, br, bh) = TODO[a], TODO[b]
        d = math.hypot(bx - ax, bz - az)
        ux, uz = (bx - ax) / d, (bz - az) / d
        t = (X - ax) * ux + (Z - az) * uz
        lado = np.abs(-(X - ax) * uz + (Z - az) * ux)
        m = (lado <= ANCHO) & (t >= 0) & (t <= d)
        h[m] = (ah + (bh - ah) * np.clip((t - ar) / (d - ar - br), 0, 1))[m]
    for x, z, r, alto in TODO.values():
        h[np.hypot(X - x, Z - z) <= r] = alto
    return h


def revisar(h):
    for a, b in PUENTES:
        _, _, hueco, pend = tramo(a, b, 0)
        assert hueco > 4 and pend <= 0.24, f"{a}-{b}: hueco {hueco:.1f} pendiente {pend:.2f}"
    for i, (a, p) in enumerate(TODO.items()):
        assert max(abs(p[0]), abs(p[1])) + p[2] < HALF - 20, a
        for b, q in list(TODO.items())[i + 1:]:
            assert math.hypot(p[0] - q[0], p[1] - q[1]) > p[2] + q[2] + 6, f"{a} pisa {b}"
    assert h.max() <= 72


def mapa():
    S = 1024
    k = S / (HALF * 2)
    px = lambda x, z: ((x + HALF) * k, (z + HALF) * k)
    rng = np.random.default_rng(5)
    base = np.zeros((S, S, 3), np.uint8) + np.array([26, 12, 30], np.uint8)
    base = np.clip(base + rng.integers(-4, 5, (S, S, 1)), 0, 255).astype(np.uint8)
    img = Image.fromarray(base)
    d = ImageDraw.Draw(img)
    for a, b in PUENTES:
        p, q, _, _ = tramo(a, b, 2)
        d.line([px(p[0], p[2]), px(q[0], q[2])], fill=(128, 104, 120), width=int(ANCHO * 2 * k))
    for x, z, r, alto in PLAZAS.values():
        t = (alto - 36) * 3
        d.ellipse([px(x - r, z - r), px(x + r, z + r)], fill=(96 + t, 78 + t, 100 + t), outline=(190, 150, 200), width=3)
    x, z = PLAZAS["frase"][:2]
    for r in (9, 13, 17):
        d.ellipse([px(x - r, z - r), px(x + r, z + r)], outline=(235, 110, 215), width=2)
    img.save(os.path.join(MAPA, "mapa.png"))


if __name__ == "__main__":
    h = alturas()
    revisar(h)
    n = HALF * 2 + 1
    h.astype("<f4").tofile(os.path.join(OUT, "altura.bin"))
    for nombre, canales, valor in [("ao", 1, 255), ("pasto", 1, 0), ("superficie", 1, 1), ("tinte", 3, 64),
            ("control_a", 4, 0), ("control_b", 4, 0)]:
        np.full(n * n * canales, valor, np.uint8).tofile(os.path.join(OUT, nombre + ".bin"))
    info = {"plazas": PLAZAS, "islotes": ISLOTES, "ancho": ANCHO,
        "puentes": [tramo(a, b, 1.0)[:2] + (a, b) for a, b in PUENTES],
        "fantasmas": [tramo(a, b, 1.5)[:2] for a, b in FANTASMAS],
        "saltos": [tramo(a, b, 0)[:2] for a, b in SALTOS], "silabas": SILABAS,
        "pendiente_max": max(tramo(a, b, 0)[3] for a, b in PUENTES)}
    json.dump(info, open(os.path.join(OUT, "poi.json"), "w"))
    json.dump({}, open(os.path.join(OUT, "senderos.json"), "w"))
    json.dump({}, open(os.path.join(OUT, "dispersion.json"), "w"))
    mapa()
    print("pendiente máxima %.3f · plataformas %d · pasarelas %d" % (info["pendiente_max"], len(TODO), len(PUENTES)))
