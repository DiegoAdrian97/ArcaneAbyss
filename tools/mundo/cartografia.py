import json
import math
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
HUELLAS = ROOT / "docs/rework-mapa/huellas"


def dibujar_construcciones(
    imagen,
    x0=-4096,
    z0=-3328,
    lado=8192
):
    imagen = imagen.convert("RGB")
    draw = ImageDraw.Draw(imagen)

    sx = imagen.width / lado
    sz = imagen.height / lado

    def px(x, z):
        return (
            (x - x0) * sx,
            (z - z0) * sz
        )

    def rectangulo(x, z, ancho, fondo, giro):
        puntos = []

        for dx, dz in [
            (-ancho / 2, -fondo / 2),
            (ancho / 2, -fondo / 2),
            (ancho / 2, fondo / 2),
            (-ancho / 2, fondo / 2)
        ]:
            rx = dx * math.cos(giro) + dz * math.sin(giro)
            rz = -dx * math.sin(giro) + dz * math.cos(giro)

            puntos.append(px(x + rx, z + rz))

        return puntos

    for archivo in sorted(HUELLAS.glob("*.json")):
        datos = json.loads(
            archivo.read_text(encoding="utf-8")
        )

        # Calles y caminos internos.
        for calle in datos.get("calles", []):
            draw.line(
                [px(x, z) for x, z in calle],
                fill="#aaa18e",
                width=max(1, round(4 * sx))
            )

        # Edificios y tejados.
        for x, z, ancho, fondo, giro in datos.get("casas", []):
            puntos = rectangulo(
                x, z, ancho, fondo, giro
            )

            sombra = [
                (a + 2 * sx, b + 2 * sz)
                for a, b in puntos
            ]

            draw.polygon(
                sombra,
                fill="#454740"
            )

            draw.polygon(
                puntos,
                fill="#8b8e89",
                outline="#b4b6ae"
            )

        # Murallas.
        for muro in datos.get("muros", []):
            puntos = [px(x, z) for x, z in muro]

            draw.line(
                puntos,
                fill="#51534f",
                width=max(1, round(4 * sx))
            )

            draw.line(
                puntos,
                fill="#a1a39c",
                width=max(1, round(2 * sx))
            )

        # Torres.
        for x, z, radio in datos.get("torres", []):
            a, b = px(x - radio, z - radio)
            c, d = px(x + radio, z + radio)

            draw.ellipse(
                (a, b, c, d),
                fill="#797e7b",
                outline="#bfc1b9"
            )

    return imagen