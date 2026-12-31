"""Dibuja mapa-rework.png: contorno rojo y nombre de cada zona de zonas.json sobre mapa-base.png.
Uso: python3 dibujar.py mapa-base.png mapa-rework.png"""
import json, os, sys
from PIL import Image, ImageDraw, ImageFont
base, out_paths = sys.argv[1], sys.argv[2:]
zonas = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "zonas.json"), encoding="utf-8"))
im = Image.open(base).convert("RGB")
W = 4
big = im.resize((im.width * W, im.height * W), Image.LANCZOS)
d = ImageDraw.Draw(big)
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 17 * W)
for z in zonas:
    if not z.get("dibujar", True):
        continue
    pts = [(x * W, y * W) for x, y in z["poligono_px"]]
    d.line(pts + [pts[0], pts[1]], fill=(230, 20, 20), width=int(3.5 * W), joint="curve")
    lx, ly = z["etiqueta_px"]
    d.text((lx * W, ly * W), z["nombre"], font=font, fill=(235, 25, 25), stroke_width=2 * W, stroke_fill=(10, 10, 10), anchor="lm")
im = big.resize(im.size, Image.LANCZOS)
for p in out_paths:
    im.save(p, optimize=True)
