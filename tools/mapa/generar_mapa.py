"""Genera las tres escalas del mapa satelital de Arcane Abyss con Pillow."""
import argparse
import os
from pathlib import Path
from tempfile import TemporaryDirectory
import hashlib
from PIL import Image, ImageChops, ImageDraw, ImageStat

ROOT = Path(__file__).resolve().parents[2]
FILTRO = Image.Resampling.LANCZOS


def perfil_union(a: Image.Image, b: Image.Image) -> str:
    """Diferencia firmada de luminancia en 16 tramos, en la dirección del recorrido."""
    izq = a.convert("L").tobytes()
    der = b.convert("L").tobytes()
    if len(izq) != 1024 or len(der) != 1024:
        raise ValueError("El borde debe medir 1024 píxeles")
    perfil = [(sum(der[i:i+64]) - sum(izq[i:i+64])) / 64 for i in range(0, 1024, 64)]
    uniforme = min(perfil) > 6 or max(perfil) < -6
    tipo = "revisar iluminación global" if uniforme else "contraste localizado o mixto"
    return tipo + " | delta Y " + " ".join(f"{d:+.0f}" for d in perfil)


def recorte_union(origen: Path, destino: Path, x: int, z: int, dx: int, dz: int) -> None:
    """Dos franjas reales, sin líneas sobre los píxeles que se deben inspeccionar."""
    corte = Image.new("RGB", (1024, 192))
    for i, (cx, cz) in enumerate(((x-dx, z-dz), (x, z))):
        with Image.open(origen / f"tile_{cx:02d}_{cz:02d}.png") as img:
            inicio = 928 if i == 0 else 0
            if dx:
                franja = img.crop((inicio, 0, inicio+96, 1024)).transpose(Image.Transpose.TRANSPOSE)
            else:
                franja = img.crop((0, inicio, 1024, inicio+96))
            corte.paste(franja, (0, 96*i))
    corte.save(destino)


def validar(origen: Path, informe: Path | None = None) -> None:
    """Inspección no destructiva. Las alertas visuales requieren revisión humana."""
    if not origen.is_dir():
        raise ValueError(f"No existe la carpeta {origen}")
    informe = informe or origen.parent / "revision"
    informe.mkdir(parents=True, exist_ok=True)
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
                    archivo = f"union_{x-dx:02d}_{z-dz:02d}_{x:02d}_{z:02d}.png"
                    recorte_union(origen, informe / archivo, x, z, dx, dz)
                    alertas.append(f"{lineas[-1]} | {perfil_union(b, c)} | {archivo}")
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


MARCADOR_PENDIENTE = ".actualizacion_pendiente.tmp"


def actualizacion_pendiente(salida: Path) -> bool:
    return (salida / MARCADOR_PENDIENTE).exists()


def publicar_mapas(base: Path, salida: Path) -> None:
    """Publica las imagenes y conserva un marcador si falla."""
    salida.mkdir(parents=True, exist_ok=True)

    marcador = salida / MARCADOR_PENDIENTE

    with marcador.open("w", encoding="utf-8") as archivo:
        archivo.write("Actualizacion cartografica pendiente\n")
        archivo.flush()
        os.fsync(archivo.fileno())

    for carpeta in ("sectores", "regiones", "continente"):
        destino = salida / carpeta
        destino.mkdir(parents=True, exist_ok=True)

        for png in sorted((base / carpeta).glob("*.png")):
            png.replace(destino / png.name)

    marcador.unlink()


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
        publicar_mapas(base, salida)
    print("Listo. 256 sectores, 16 regiones y 1 continente.")
    print(salida / "continente" / "mapa.png")


def hash_archivo(path: Path) -> str:
    """Calcula SHA-256 sin cargar el archivo completo en memoria."""
    sha = hashlib.sha256()

    with path.open("rb") as archivo:
        for bloque in iter(lambda: archivo.read(1024 * 1024), b""):
            sha.update(bloque)

    return sha.hexdigest()


def png_valido(path: Path, size: tuple) -> bool:
    """Comprueba formato, dimensiones e integridad."""
    try:
        with Image.open(path) as img:
            if img.format != "PNG" or img.size != size:
                return False

            img.verify()

        return True

    except (OSError, ValueError, SyntaxError):
        return False


def detectar_cambios(origen: Path, salida: Path) -> set:
    """Identifica los mosaicos nuevos o modificados."""
    cambios = set()

    for z in range(16):
        for x in range(16):
            nombre = f"tile_{x:02d}_{z:02d}.png"

            fuente = origen / nombre
            destino = salida / "sectores" / nombre

            if not png_valido(fuente, (1024, 1024)):
                raise ValueError(
                    f"Mosaico de origen invalido: {nombre}"
                )

            if not destino.is_file():
                cambios.add((x, z))
                continue

            if hash_archivo(fuente) != hash_archivo(destino):
                cambios.add((x, z))

    return cambios


def regiones_afectadas(cambios: set) -> set:
    """Convierte coordenadas de sectores en regiones."""
    return {
        (x // 4, z // 4)
        for x, z in cambios
    }


def base_cartografica_valida(salida: Path) -> bool:
    """Comprueba que exista una base para actualizar."""
    if not png_valido(
        salida / "continente" / "mapa.png",
        (4096, 4096)
    ):
        return False

    for rz in range(4):
        for rx in range(4):
            path = (
                salida / "regiones"
                / f"region_{rx:02d}_{rz:02d}.png"
            )

            if not png_valido(path, (2048, 2048)):
                return False

    return True


def generar_incremental(origen: Path, salida: Path) -> None:
    """Actualiza exclusivamente los sectores y regiones afectados."""

    if not origen.is_dir():
        raise ValueError(f"No existe la carpeta {origen}")

    if origen.resolve() == (salida / "sectores").resolve():
        raise ValueError(
            "El origen debe ser distinto de la salida."
        )

    if actualizacion_pendiente(salida):
        print("Actualizacion interrumpida. Reconstruyendo mapa completo.")
        generar(origen, salida)
        return

    if not base_cartografica_valida(salida):
        print("Base incompleta. Ejecutando generacion completa.")
        generar(origen, salida)
        return

    cambios = detectar_cambios(origen, salida)

    if not cambios:
        print("No se detectaron cambios cartograficos.")
        return

    regiones = regiones_afectadas(cambios)

    print(f"Sectores modificados: {len(cambios)}/256")
    print(f"Regiones afectadas: {len(regiones)}/16")

    with TemporaryDirectory(dir=salida.parent) as tmp:
        base = Path(tmp)

        for carpeta in ("continente", "regiones", "sectores"):
            (base / carpeta).mkdir()

        with Image.open(
            salida / "continente" / "mapa.png"
        ) as original:
            mapa = original.convert("RGB")

        # Preparar los sectores modificados.
        for x, z in sorted(cambios):
            nombre = f"tile_{x:02d}_{z:02d}.png"

            (base / "sectores" / nombre).write_bytes(
                (origen / nombre).read_bytes()
            )

        # Reconstruir exclusivamente las regiones afectadas.
        for rx, rz in sorted(regiones):
            region = Image.new("RGB", (4096, 4096))

            for dz in range(4):
                for dx in range(4):
                    x = rx * 4 + dx
                    z = rz * 4 + dz

                    nombre = f"tile_{x:02d}_{z:02d}.png"

                    with Image.open(origen / nombre) as img:
                        region.paste(
                            img.convert("RGB"),
                            (dx * 1024, dz * 1024)
                        )

            region.resize(
                (2048, 2048),
                FILTRO
            ).save(
                base / "regiones"
                / f"region_{rx:02d}_{rz:02d}.png"
            )

            # Actualizar la porcion correspondiente del continente.
            mapa.paste(
                region.resize((1024, 1024), FILTRO),
                (rx * 1024, rz * 1024)
            )

            print(f"Region actualizada: {rx}, {rz}")

        mapa.save(base / "continente" / "mapa.png")

        # Publicar solo despues de preparar todas las imagenes.
        publicar_mapas(base, salida)

    print("ACTUALIZACION INCREMENTAL FINALIZADA")
    print(f"Sectores actualizados: {len(cambios)}")
    print(f"Regiones actualizadas: {len(regiones)}")
    print("Continente actualizado.")



if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)

    parser.add_argument(
        "--origen",
        type=Path,
        help="Carpeta con los 256 PNG del Map Baker"
    )

    modos = parser.add_mutually_exclusive_group()

    modos.add_argument(
        "--validar",
        action="store_true",
        help="Revisar PNG y uniones sin publicar mapas"
    )

    modos.add_argument(
        "--incremental",
        action="store_true",
        help="Actualizar solo los mosaicos modificados"
    )

    parser.add_argument("--informe", type=Path, help="Directorio para diagnósticos de --validar")
    args = parser.parse_args()
    if args.informe and not args.validar:
        parser.error("--informe requiere --validar")

    if args.origen is None:
        if not os.getenv("APPDATA"):
            parser.error(
                "Indica la carpeta de capturas con --origen."
            )

        args.origen = (
            Path(os.environ["APPDATA"])
            / "ArcaneAbyss/map_baker/uniforme_v1/sectores"
        )

    try:
        if args.validar:
            validar(args.origen, args.informe)

        elif args.incremental:
            generar_incremental(
                args.origen,
                ROOT / "assets/maps"
            )

        else:
            generar(
                args.origen,
                ROOT / "assets/maps"
            )

    except (OSError, ValueError) as error:
        raise SystemExit(
            f"Error al generar el mapa. {error}"
        )

