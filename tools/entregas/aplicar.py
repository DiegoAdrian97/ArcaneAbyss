"""Aplica las entregas de tools/entregas/*.zip sobre el proyecto. Lo llama Actualizar_instalador.bat antes de compilar.

Cada zip trae manifiesto.json: {"version", "archivos": {ruta: huella de la versión anterior, o null si es nuevo}}.
Si un archivo cambió por otro lado (Codex, a mano), no toca NADA y avisa cuáles son. Guarda copia de lo que reemplaza.
"""
from hashlib import sha256
import json
from pathlib import Path
import re
import sys
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parents[2]
BINARIOS = {".png", ".wav", ".ogg", ".glb", ".res", ".scn", ".ttf", ".bmp"}


def parejo(ruta, datos):
    """Los textos se comparan sin importar el fin de línea."""
    return datos if Path(ruta).suffix.lower() in BINARIOS else datos.replace(b"\r\n", b"\n")


def huella(ruta, datos):
    datos = parejo(ruta, datos)
    if ruta in ("project.godot", "export_presets.cfg"):  # el número de versión sube solo: no cuenta como cambio
        datos = re.sub(rb'"\d+\.\d+\.\d+(\.\d+)?"', b'""', datos)
    return sha256(datos).hexdigest()


def sin_sello(ruta, datos):
    """El puente agrega a los PNG un sello de origen (bloque caBX): no es un cambio tuyo."""
    if not ruta.endswith(".png") or datos[:8] != b"\x89PNG\r\n\x1a\n":
        return datos
    limpio, i = bytearray(datos[:8]), 8
    while i + 8 <= len(datos):
        fin = i + 12 + int.from_bytes(datos[i:i + 4], "big")
        if datos[i + 4:i + 8] != b"caBX":
            limpio += datos[i:fin]
        i = fin
    return bytes(limpio)


def version(root, nueva):
    proyecto, exportar = root / "project.godot", root / "export_presets.cfg"
    texto = proyecto.read_bytes()
    vieja = re.search(rb'^config/version="([\d.]+)"', texto, re.M)
    final = max(vieja[1].decode(), nueva, key=lambda v: [int(n) for n in v.split(".")])
    proyecto.write_bytes(texto.replace(vieja[0], f'config/version="{final}"'.encode(), 1))
    # el proyecto puede venir ya subido por la entrega: export_presets se iguala siempre
    exportar.write_bytes(re.sub(rb'(application/(?:file|product)_version=)"[\d.]+"',
                                rb'\g<1>"' + final.encode() + b'.0"', exportar.read_bytes()))


def aplicar(zip_path, root=ROOT):
    hechas = root / "build" / "entregas"
    marca = hechas / (zip_path.stem + ".ok")
    if marca.is_file():
        return
    with ZipFile(zip_path) as paquete:
        manifiesto = json.loads(paquete.read("manifiesto.json"))
        nuevos, choques, viejos = {}, [], {}
        for ruta, antes in manifiesto["archivos"].items():
            destino = (root / ruta).resolve()
            if not destino.is_relative_to(root.resolve()):
                raise ValueError(f"Ruta fuera del proyecto: {ruta}")
            datos = paquete.read("archivos/" + ruta)
            actual = destino.read_bytes() if destino.is_file() else None
            if actual is not None:
                if antes is None and ruta.endswith((".uid", ".import")):
                    continue  # los genera Godot: vale el de esta PC
                ahora = huella(ruta, actual)
                limpio = huella(ruta, sin_sello(ruta, actual))
                if limpio == huella(ruta, sin_sello(ruta, datos)):
                    continue
                if antes not in (ahora, limpio) and not ruta.endswith((".uid", ".import")):  # esos los reescribe Godot
                    choques.append(ruta)
                    continue
                viejos[ruta] = actual
                if parejo(ruta, actual) != actual:  # conserva el fin de línea que tenía
                    datos = parejo(ruta, datos).replace(b"\n", b"\r\n")
            elif antes is not None:
                choques.append(ruta + " (falta)")
                continue
            nuevos[destino] = datos
    if choques:
        raise RuntimeError("Estos archivos cambiaron por otro lado y no los piso. No se aplicó nada; pasale la lista a Claude:\n  "
                           + "\n  ".join(choques))
    hechas.mkdir(parents=True, exist_ok=True)
    with ZipFile(hechas / f"respaldo_{zip_path.stem}.zip", "w", ZIP_DEFLATED) as copia:
        for ruta, datos in viejos.items():
            copia.writestr(ruta, datos)
    for destino, datos in nuevos.items():
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_bytes(datos)
    version(root, manifiesto["version"])
    marca.write_text(f"{len(nuevos)} archivos\n", encoding="utf-8")
    print(f"Entrega {manifiesto['version']}: {len(nuevos)} archivos al día.", flush=True)


def todas(root=ROOT):
    def orden(p):
        return [int(n) for n in p.stem.split("_")[-1].split(".")]
    for paquete in sorted((root / "tools" / "entregas").glob("entrega_*.zip"), key=orden):
        aplicar(paquete, root)


if __name__ == "__main__":
    try:
        todas()
    except Exception as error:
        sys.exit(f"ERROR: {error}")
