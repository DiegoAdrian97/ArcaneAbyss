"""Dibuja los dos mapas a partir de los datos: caminos (data/mundo.json), senderos (data/senderos.json) y construcciones de
cada zona (huellas/*.json). Deja la capa transparente que el juego pone sobre su mapa (assets/regions/continente/trazos.png)
y mapa-rework.png, que además lleva el contorno rojo y el nombre de cada zona de zonas.json.
Uso: python3 docs/rework-mapa/dibujar.py [copia-del-mapa-del-juego.png]
Los senderos los calcula tools/mundo/senderos.py, que al terminar llama a este."""
import glob, json, math, os, sys
from PIL import Image, ImageDraw, ImageFont

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.join(AQUI, "../..")
leer = lambda *p: json.load(open(os.path.join(*p), encoding="utf-8"))
W = 4  # se dibuja grande y se achica, para que los bordes salgan suaves
# El mismo estilo con el que está dibujada la Ciudad de las Agujas.
BORDE, MURO, CASA, TORRE, CALLE = (18, 15, 18), (188, 172, 150), (150, 128, 122), (172, 138, 178), (168, 140, 96)
MAPAS = os.path.join(RAIZ, "assets/regions/continente")
base = Image.open(os.path.join(MAPAS, "mapa.png")).convert("RGB")
big = Image.new("RGBA", (base.width * W, base.height * W))
d = ImageDraw.Draw(big)
E = big.width / 8192.0  # píxeles por metro
px = lambda x, z: ((x + 4096) * E, (z + 3328) * E)


def linea(pts, ancho, color, borde=0.0):
    pts = [px(*p) for p in pts]
    for w, c in ((ancho + borde * 2, BORDE), (ancho, color)) if borde else ((ancho, color),):
        d.line(pts, fill=c, width=max(round(w * W), 1), joint="curve")


def esquinas(x, z, a, f, rumbo, mas=0.0):
    """Un edificio, con un mínimo de 2,6 píxeles de lado para que se note a esta escala."""
    a, f = max(a / 2, 2.6 * W / E / 2) + mas, max(f / 2, 2.6 * W / E / 2) + mas
    c, s = math.cos(rumbo), math.sin(rumbo)
    return [px(x + lx * c + lz * s, z - lx * s + lz * c) for lx, lz in ((-a, -f), (a, -f), (a, f), (-a, f))]


pares = lambda v: list(zip(v[::2], v[1::2]))
senderos = leer(RAIZ, "data/senderos.json")
caminos = [c[1] for c in leer(RAIZ, "data/mundo.json")["caminos"]]
# Primero todos los bordes y después todos los rellenos: así los cruces quedan abiertos.
for w, color in ((3.6, BORDE), (2.0, (226, 194, 134))):
    for _, v in senderos:
        linea(pares(v), w, color)
for w, color in ((4.8, BORDE), (3.0, (248, 214, 140))):
    for pts in caminos:
        linea(pts, w, color)
for ruta in sorted(glob.glob(os.path.join(AQUI, "huellas/*.json"))):
    h = leer(ruta)
    for pts in h.get("calles", []):
        linea(pts, 1.3, CALLE)
    for pts in h.get("muros", []):
        linea(pts, 1.1, MURO, 0.5)
    pixel = W / E
    for c in h.get("casas", []):
        d.polygon(esquinas(*c, mas=0.6 * pixel), fill=BORDE)
    for c in h.get("casas", []):
        d.polygon(esquinas(*c), fill=CASA)
    for x, z, r in h.get("torres", []):
        (a, b), r = px(x, z), max(r * E, 1.4 * W)
        d.ellipse((a - r - 0.6 * W, b - r - 0.6 * W, a + r + 0.6 * W, b + r + 0.6 * W), fill=BORDE)
        d.ellipse((a - r, b - r, a + r, b + r), fill=TORRE)
trazos = big.resize(base.size, Image.BOX)
trazos.save(os.path.join(MAPAS, "trazos.png"), optimize=True)
base.paste(trazos, (0, 0), trazos)
for copia in sys.argv[1:2]:
    if "mapa-base" not in copia:  # así se lo llamaba antes
        base.save(copia, optimize=True)

# El mapa con contornos: poligono_px y etiqueta_px están pensados sobre 1092 píxeles.
K = big.width / 1092.0
big = Image.new("RGBA", big.size)
d = ImageDraw.Draw(big)
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", round(16 * K))
for z in leer(AQUI, "zonas.json"):
    if not z.get("dibujar", True):
        continue
    pts = [(x * K, y * K) for x, y in z["poligono_px"]]
    d.line(pts + [pts[0], pts[1]], fill=(230, 20, 20), width=round(2.4 * K), joint="curve")
    lx, ly = z["etiqueta_px"]
    d.text((lx * K, ly * K), z["nombre"], font=font, fill=(235, 25, 25), stroke_width=round(1.8 * K), stroke_fill=(10, 10, 10), anchor="lm")
rojo = big.resize(base.size, Image.BOX)
base.paste(rojo, (0, 0), rojo)
base.quantize(256, dither=Image.Dither.FLOYDSTEINBERG).save(os.path.join(AQUI, "mapa-rework.png"), optimize=True)
