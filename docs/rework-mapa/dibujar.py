
"""Dibuja mapa-rework.png: contorno rojo y nombre de cada zona de zonas.json sobre mapa-base.png.
Uso: python3 dibujar.py mapa-base.png mapa-rework.png"""

import json
import os
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

base, out_paths = sys.argv[1], sys.argv[2:]

zonas = json.load(open(
    os.path.join(
        os.path.dirname(os.path.abspath(__file__)),
        "zonas.json"
    ),
    encoding="utf-8"
))

im = Image.open(base).convert("RGB")

# Resolución original de las coordenadas de zonas.json.
BASE_WIDTH = 1092
BASE_HEIGHT = 1092

# Multiplicador de renderizado.
W = 1

# Adaptación automática a la resolución del mapa.
SX = im.width / BASE_WIDTH
SY = im.height / BASE_HEIGHT
S = min(SX, SY) * W

big = im.resize(
    (im.width * W, im.height * W),
    Image.LANCZOS
)

d = ImageDraw.Draw(big)
font = None
font_size = max(1, round(17 * S))

for font_path in [
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "C:/Windows/Fonts/arialbd.ttf",
    "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
]:
    try:
        font = ImageFont.truetype(font_path, font_size)
        break
    except OSError:
        continue

if font is None:
    font = ImageFont.load_default(size=font_size)

# Dibujar contornos y nombres de las zonas.
for z in zonas:
    if not z.get("dibujar", True):
        continue

    pts = [
        (x * SX * W, y * SY * W)
        for x, y in z["poligono_px"]
    ]

    d.line(
        pts + [pts[0], pts[1]],
        fill=(230, 20, 20),
        width=max(1, round(3.5 * S)),
        joint="curve"
    )

    lx, ly = z["etiqueta_px"]

    d.text(
        (lx * SX * W, ly * SY * W),
        z["nombre"],
        font=font,
        fill=(235, 25, 25),
        stroke_width=max(1, round(2 * S)),
        stroke_fill=(10, 10, 10),
        anchor="lm"
    )

# Dibujar los símbolos de ciudades y fortalezas.
root = Path(__file__).resolve().parents[2]

hitos = json.loads(
    (root / "data/hitos_mapa.json").read_text(
        encoding="utf-8"
    )
)

fuente = (
    root / "src/world/mundo/mundo.gd"
).read_text(encoding="utf-8")

pendientes = set(hitos["lugares"])

for linea in fuente.split("const FIJOS:", 1)[1].split("\n]", 1)[0].splitlines():

    if not any(f'"t": "{nombre}"' in linea for nombre in pendientes):
        continue

    lugar = json.JSONDecoder().raw_decode(linea.strip())[0]
    tipo = hitos["lugares"][lugar["t"]]

    pendientes.remove(lugar["t"])

    x = (lugar["x"] + 4096) * im.width * W / 8192
    y = (lugar["z"] + 3328) * im.height * W / 8192

    colores = {
        "#": "#17151c",
        "w": "#fff6da",
        "g": "#ffab38" if tipo == "ciudad" else "#90bcd4"
    }

    pixel = max(1, round(2 * S))

    for fila, celdas in enumerate(hitos[tipo]):
        for col, celda in enumerate(celdas):
            if celda != ".":
                a = round(x + (col - 7.5) * pixel)
                b = round(y + (fila - 7.5) * pixel)

                d.rectangle(
                    (a, b, a + pixel - 1, b + pixel - 1),
                    fill=colores[celda]
                )

if pendientes:
    raise ValueError(f"Faltan ubicaciones de hitos: {pendientes}")

# Guardar el mapa en su resolución original.
im = big.resize(im.size, Image.LANCZOS)

for p in out_paths:
    im.save(p, optimize=True)
