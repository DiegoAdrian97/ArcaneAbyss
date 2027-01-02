"""Pruebas sin GPU ni capturas locales. Ejecutar desde la raíz del proyecto."""
import hashlib
import json
import subprocess
import sys
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/mapa"))
import generar_mapa as mapa

DOCS = ROOT / "docs/rework-mapa"


def hashes(base):
    return {p.relative_to(base): hashlib.sha256(p.read_bytes()).digest()
            for p in base.rglob("*.png")}


class Cartografia(unittest.TestCase):
    def test_zonas_y_dibujo(self):
        zonas = json.loads((DOCS / "zonas.json").read_text(encoding="utf-8"))
        self.assertTrue(zonas)
        self.assertEqual(len(zonas), len({z["id"] for z in zonas}))
        for z in zonas:
            if z.get("dibujar", True):
                with self.subTest(zona=z["id"]):
                    self.assertEqual(len(z["etiqueta_px"]), 2)
                    self.assertGreaterEqual(len(z["poligono_px"]), 3)
        with TemporaryDirectory() as tmp:
            base = Path(tmp) / "base.png"
            salida = Path(tmp) / "seguimiento.png"
            Image.new("RGB", (4096, 4096)).save(base)
            subprocess.run([sys.executable, DOCS / "dibujar.py", base, salida], check=True)
            with Image.open(salida) as img:
                self.assertEqual(img.size, (4096, 4096))
                self.assertIsNotNone(img.getbbox())

    def test_tres_escalas(self):
        with TemporaryDirectory() as tmp:
            origen = Path(tmp) / "capturas"
            salida = Path(tmp) / "mapas"
            origen.mkdir()
            for z in range(16):
                for x in range(16):
                    color = (x * 16, z * 16, 80)
                    Image.new("RGB", (1024, 1024), color).save(
                        origen / f"tile_{x:02d}_{z:02d}.png")
            mapa.validar(origen)
            informe = (origen.parent / "revision/informe.txt").read_text(encoding="utf-8")
            self.assertIn("480/480", informe)
            mapa.generar(origen, salida)
            antes = hashes(salida)
            self.assertEqual(len(antes), 273)
            for carpeta, prefijo, n, lado, paso in [
                ("sectores", "tile", 16, 1024, 1),
                ("regiones", "region", 4, 2048, 4),
                ("continente", "mapa", 1, 4096, 16),
            ]:
                for z in range(n):
                    for x in range(n):
                        nombre = f"{prefijo}_{x:02d}_{z:02d}.png" if n > 1 else "mapa.png"
                        with Image.open(salida / carpeta / nombre) as img:
                            self.assertEqual(img.size, (lado, lado))
                            for j in range(paso):
                                for i in range(paso):
                                    pixel = ((2*i+1)*lado//(2*paso), (2*j+1)*lado//(2*paso))
                                    self.assertEqual(img.getpixel(pixel)[:3],
                                                     ((x*paso+i)*16, (z*paso+j)*16, 80))
            if hasattr(mapa, "generar_incremental"):
                Image.new("RGB", (1024, 1024), "red").save(origen / "tile_08_05.png")
                mapa.generar_incremental(origen, salida)
                despues = hashes(salida)
                self.assertEqual(antes.keys(), despues.keys())
                self.assertEqual({str(p.as_posix()) for p in antes if antes[p] != despues},
                                 {"sectores/tile_08_05.png", "regiones/region_02_01.png",
                                  "continente/mapa.png"})
                mapa.generar_incremental(origen, salida)
                self.assertEqual(hashes(salida), despues)
                antes = despues
            (origen / "tile_00_00.png").write_bytes(b"PNG corrupto")
            with self.assertRaises(ValueError):
                mapa.generar(origen, salida)
            self.assertEqual(hashes(salida), antes)
