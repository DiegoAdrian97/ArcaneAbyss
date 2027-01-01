"""Genera las tres escalas del mapa satelital de Arcane Abyss con Pillow."""
import argparse
import os
from pathlib import Path
from tempfile import TemporaryDirectory

from PIL import Image, ImageChops, ImageDraw, ImageStat

ROOT = Path(__file__).resolve().parents[2]
FILTRO = Image.Resampling.LANCZOS


def validar(origen: Path) -> None:
    """Inspección no destructiva. Las alertas visuales requieren revisión humana."""
    if not origen.is_dir():
        raise ValueError(f"No existe la carpeta {origen}")
    informe = origen.parent / "revision"
    informe.mkdir(exist_ok=True)
    vista = Image.new("RGB", (2048, 2048), "magenta")
    bordes = {}
    alertas, errores, lineas = [], [], []
    for z in range(16):
        for x in range(16):
            nombre = f"tile_{x:02d}_{z:02d}.png"
            try:
                with Image.open(origen / nombre) as img:
                    if img.format != "PNG" or img.size != (1024, 1024):
                        raise ValueError("Se esperaba PNG de 1024 x 1024")
                    img.verify()
                with Image.open(origen / nombre) as img:
                    rgb = img.convert("RGB")
            except (OSError, ValueError, SyntaxError, Image.DecompressionBombError) as exc:
                errores.append(f"{nombre} - {exc}")
                continue
            mini = rgb.resize((128, 128), FILTRO)
            vista.paste(mini, (128*x, 128*z))
            if max(ImageStat.Stat(mini).stddev) < 1:
                alertas.append(f"{nombre} - casi uniforme, revisar si está vacío")
            # Comparar el salto de cada unión con dos saltos internos paralelos.
            for dx, dz in ((1, 0), (0, 1)):
                def borde(i):
                    box = (i, 0, i+1, 1024) if dx else (0, i, 1024, i+1)
                    return rgb.crop(box)
                anterior = bordes.pop((x-dx, z-dz, dx), None)
                bordes[x, z, dx] = (borde(1022), borde(1023))
                if anterior is None:
                    continue
                def salto(a, b):
                    return sum(ImageStat.Stat(ImageChops.difference(a, b)).mean) / 3
                a, b = anterior
                c, d = borde(0), borde(1)
                cambio = salto(b, c)
                local = (salto(a, b) + salto(c, d)) / 2
                lineas.append(f"{x-dx},{z-dz} -> {x},{z}  salto {cambio:.1f}  entorno {local:.1f}")
                if cambio > local * 1.8 + 6:
                    alertas.append(lineas[-1])
                    ImageDraw.Draw(vista).line((128*x, 128*z, 128*(x+dz), 128*(z+dx)), "red", 3)
    resumen = f"{256-len(errores)}/256 PNG válidos, {len(lineas)}/480 uniones, {len(alertas)} alertas"
    vista.save(informe / "revision.png")
    (informe / "informe.txt").write_text("\n".join([
        resumen, "Errores (magenta)", *errores, "Revisar (uniones rojas o sectores planos)",
        *alertas, "Todas las uniones en coordenadas X,Z", *lineas]), encoding="utf-8")
    print(resumen)
    print(informe)
    if errores:
        raise ValueError("Escaneo incompleto. Revisá informe.txt y reanudá el Map Baker.")


def generar(origen: Path, salida: Path) -> None:
    if not origen.is_dir():
        raise ValueError(f"No existe la carpeta {origen}")
    if origen.resolve() == (salida / "sectores").resolve():
        raise ValueError("Usá una carpeta de origen distinta de la salida.")

    salida.parent.mkdir(parents=True, exist_ok=True)
    # Preparar todo fuera de assets/maps para no publicar datos incompletos
    # cuando falta un sector o hay una captura dañada.
    with TemporaryDirectory(dir=salida.parent) as tmp:
        base = Path(tmp)
        for carpeta in ("continente", "regiones", "sectores"):
            (base / carpeta).mkdir()
        mapa = Image.new("RGB", (4096, 4096))
        for rz in range(4):
            for rx in range(4):
                # Una región cartográfica cubre 4 por 4 capturas.
                region = Image.new("RGB", (4096, 4096))
                for dz in range(4):
                    for dx in range(4):
                        x, z = rx * 4 + dx, rz * 4 + dz
                        nombre = f"tile_{x:02d}_{z:02d}.png"
                        copia = base / "sectores" / nombre
                        copia.write_bytes((origen / nombre).read_bytes())
                        try:
                            with Image.open(copia) as img:
                                if img.format != "PNG" or img.size != (1024, 1024):
                                    raise ValueError(f"{img.format} {img.size}, se esperaba PNG 1024x1024")
                                img.verify()
                            with Image.open(copia) as img:
                                region.paste(img.convert("RGB"), (dx * 1024, dz * 1024))
                        except Exception as error:
                            raise ValueError(f"Revisá {nombre} ({error})") from error
                region.resize((2048, 2048), FILTRO).save(
                    base / "regiones" / f"region_{rx:02d}_{rz:02d}.png"
                )
                mapa.paste(region.resize((1024, 1024), FILTRO), (rx * 1024, rz * 1024))
                print(f"Regiones procesadas {rz * 4 + rx + 1}/16", flush=True)
        mapa.save(base / "continente" / "mapa.png")
        for carpeta in ("sectores", "regiones", "continente"):
            destino = salida / carpeta
            destino.mkdir(parents=True, exist_ok=True)
            for png in (base / carpeta).glob("*.png"):
                png.replace(destino / png.name)
    print("Listo. 256 sectores, 16 regiones y 1 continente.")
    print(salida / "continente" / "mapa.png")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--origen", type=Path, help="Carpeta con los 256 PNG del Map Baker")
    parser.add_argument("--validar", action="store_true", help="Revisar PNG y uniones sin publicar mapas")
    args = parser.parse_args()
    if args.origen is None:
        if not os.getenv("APPDATA"):
            parser.error("Indicá la carpeta de capturas con --origen.")
        args.origen = Path(os.environ["APPDATA"]) / "ArcaneAbyss/map_baker/uniforme_v1/sectores"
    try:
        if args.validar:
            validar(args.origen)
        else:
            generar(args.origen, ROOT / "assets/maps")
    except (OSError, ValueError) as error:
        raise SystemExit(f"Error al generar el mapa. {error}")
