"""Dibuja mapa-rework.png: contorno rojo y nombre de cada zona de zonas.json sobre mapa-base.png.
Uso: python3 dibujar.py mapa-base.png mapa-rework.png"""
import json, os, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]

sys.path.insert(
    0,
    str(ROOT / "tools/mundo")
)

from cartografia import dibujar_construcciones
from PIL import Image, ImageDraw, ImageFont
base, out_paths = sys.argv[1], sys.argv[2:]
zonas = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "zonas.json"), encoding="utf-8"))
im = Image.open(base).convert("RGB")

W = 4

big = im.resize(
    (im.width * W, im.height * W),
    Image.LANCZOS
)

big = dibujar_construcciones(
    big,
    x0=-4096,
    z0=-3328,
    lado=8192
)

d = ImageDraw.Draw(big)
font = None

for font_path in [
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "C:/Windows/Fonts/arialbd.ttf",
    "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
]:
    try:
        font = ImageFont.truetype(font_path, 17 * W)
        break
    except OSError:
        continue

if font is None:
    font = ImageFont.load_default(size=17 * W)

for z in zonas:
    if not z.get("dibujar", True):
        continue
    pts = [(x * W, y * W) for x, y in z["poligono_px"]]
    d.line(pts + [pts[0], pts[1]], fill=(230, 20, 20), width=int(3.5 * W), joint="curve")
    lx, ly = z["etiqueta_px"]
    d.text((lx * W, ly * W), z["nombre"], font=font, fill=(235, 25, 25), stroke_width=2 * W, stroke_fill=(10, 10, 10), anchor="lm")

# Los hitos usan los mismos símbolos y las mismas posiciones que el mapa del juego.
root = Path(__file__).resolve().parents[2]
hitos = json.loads((root / "data/hitos_mapa.json").read_text(encoding="utf-8"))
fuente = (root / "src/world/mundo/mundo.gd").read_text(encoding="utf-8")
pendientes = set(hitos["lugares"])
for linea in fuente.split("const FIJOS:", 1)[1].split("\n]", 1)[0].splitlines():
    if not any(f'"t": "{nombre}"' in linea for nombre in pendientes):
        continue
    lugar = json.JSONDecoder().raw_decode(linea.strip())[0]
    tipo = hitos["lugares"][lugar["t"]]
    pendientes.remove(lugar["t"])
    x = (lugar["x"] + 4096) * im.width * W / 8192
    y = (lugar["z"] + 3328) * im.height * W / 8192
    colores = {"#": "#17151c", "w": "#fff6da", "g": "#ffab38" if tipo == "ciudad" else "#90bcd4"}
    for fila, celdas in enumerate(hitos[tipo]):
        for col, celda in enumerate(celdas):
            if celda != ".":
                a = round(x + (col - 7.5) * 2 * W)
                b = round(y + (fila - 7.5) * 2 * W)
                d.rectangle((a, b, a + 2 * W - 1, b + 2 * W - 1), fill=colores[celda])
if pendientes:
    raise ValueError(f"Faltan ubicaciones de hitos: {pendientes}")

im = big.resize(im.size, Image.LANCZOS)
for p in out_paths:
    im.save(p, optimize=True)
