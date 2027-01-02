"""Compara los mapas publicados con sus sectores y recorta los hitos sin dibujar iconos."""
import argparse
import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageStat

from generar_mapa import FILTRO, ROOT, actualizacion_pendiente


def comprobar(actual, esperado, nombre):
    if actual.size != esperado.size:
        raise ValueError(f"{nombre}: tamaño incorrecto {actual.size}")
    diferencia = ImageChops.difference(actual, esperado)
    # Admitir redondeos entre versiones de Pillow, nunca cambios de posición o contenido.
    if max(ImageStat.Stat(diferencia).mean) > 0.1 or max(v for _, v in diferencia.getextrema()) > 3:
        raise ValueError(f"{nombre}: la imagen no coincide con los sectores. Revisar la publicación.")


def hitos():
    nombres = json.loads((ROOT / "data/hitos_mapa.json").read_text(encoding="utf-8"))["lugares"]
    fuente = (ROOT / "src/world/mundo/mundo.gd").read_text(encoding="utf-8")
    puntos = {}
    for linea in fuente.split("const FIJOS:", 1)[1].split("\n]", 1)[0].splitlines():
        if not any(f'"t": "{nombre}"' in linea for nombre in nombres):
            continue
        lugar, _ = json.JSONDecoder().raw_decode(linea.strip())
        nombre = lugar["t"]
        x, z = lugar["x"] + 4096, lugar["z"] + 3328
        if nombre in puntos or not (0 <= x < 8192 and 0 <= z < 8192):
            raise ValueError(f"Hito duplicado o fuera del mapa: {nombre}")
        puntos[nombre] = (x, z)
    if puntos.keys() != nombres.keys():
        raise ValueError(f"Hitos ausentes: {nombres.keys() - puntos.keys()}")
    return puntos


def verificar(base, destino):
    if actualizacion_pendiente(base):
        raise ValueError("Hay una publicación interrumpida")
    puntos = hitos()
    hoja = Image.new("RGB", (3 * 256, len(puntos) * 286 + 24), "#17151c")
    texto = ImageDraw.Draw(hoja)
    for i, titulo in enumerate(("Continente", "Región", "Sector")):
        texto.text((256*i+6, 4), titulo)
    with Image.open(base / "continente/mapa.png") as img:
        if img.size != (4096, 4096):
            raise ValueError("Continente de tamaño incorrecto")
        mapa = img.convert("RGB")
    for rz in range(4):
        for rx in range(4):
            detalle = Image.new("RGB", (4096, 4096))
            for dz in range(4):
                for dx in range(4):
                    nombre = f"tile_{rx*4+dx:02d}_{rz*4+dz:02d}.png"
                    with Image.open(base / "sectores" / nombre) as tile:
                        if tile.size != (1024, 1024):
                            raise ValueError(f"{nombre}: tamaño incorrecto")
                        detalle.paste(tile, (dx*1024, dz*1024))
            nombre = f"region_{rx:02d}_{rz:02d}.png"
            with Image.open(base / "regiones" / nombre) as img:
                region = img.convert("RGB")
            comprobar(region, detalle.resize((2048, 2048), FILTRO), nombre)
            continente = mapa.crop((rx*1024, rz*1024, (rx+1)*1024, (rz+1)*1024))
            comprobar(continente, detalle.resize((1024, 1024), FILTRO), f"continente {rx},{rz}")
            for fila, (nombre, (x, z)) in enumerate(puntos.items()):
                if abs(x - (rx*2048 + 1024)) >= 1088 or abs(z - (rz*2048 + 1024)) >= 1088:
                    continue
                y = 24 + fila*286
                texto.text((6, y+4), f"{nombre}    X {x-4096}    Z {z-3328}")
                # La misma ventana de 128 m en las tres escalas.
                for col, imagen in enumerate((continente, region, detalle)):
                    lado = 64 << col
                    a = round((x - rx*2048 - 64) * lado / 128)
                    b = round((z - rz*2048 - 64) * lado / 128)
                    # Un mismo recorte puede abarcar varias regiones (El Contrafuerte).
                    izq, arriba = max(0, a), max(0, b)
                    vista = imagen.crop((izq, arriba, min(imagen.width, a+lado), min(imagen.height, b+lado)))
                    factor = 256 // lado
                    tam = (vista.width*factor, vista.height*factor)
                    pos = (256*col + (izq-a)*factor, y+23 + (arriba-b)*factor)
                    hoja.paste(vista.resize(tam, Image.Resampling.NEAREST), pos)
    destino.parent.mkdir(parents=True, exist_ok=True)
    hoja.save(destino)
    print(f"256 sectores, 16 regiones y continente coherentes. {len(puntos)} hitos en {destino}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--base", type=Path, default=ROOT / "assets/maps")
    parser.add_argument("--salida", type=Path, default=ROOT / "build/revision-mapa/hitos.png")
    args = parser.parse_args()
    verificar(args.base, args.salida)
