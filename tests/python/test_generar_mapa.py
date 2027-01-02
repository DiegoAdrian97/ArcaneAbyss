
import sys
import unittest

from pathlib import Path
from tempfile import TemporaryDirectory
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]

sys.path.insert(0, str(ROOT / "tools/mapa"))

from generar_mapa import (
    hash_archivo,
    png_valido,
    regiones_afectadas,
    base_cartografica_valida,
    detectar_cambios,
)


class TestGeneradorMapa(unittest.TestCase):

    def test_hash_identico(self):
        with TemporaryDirectory() as tmp:
            a = Path(tmp) / "a.txt"
            b = Path(tmp) / "b.txt"
            a.write_bytes(b"Arcane Abyss")
            b.write_bytes(b"Arcane Abyss")
            self.assertEqual(hash_archivo(a), hash_archivo(b))

    def test_hash_diferente(self):
        with TemporaryDirectory() as tmp:
            a = Path(tmp) / "a.txt"
            b = Path(tmp) / "b.txt"
            a.write_bytes(b"Mapa anterior")
            b.write_bytes(b"Mapa nuevo")
            self.assertNotEqual(hash_archivo(a), hash_archivo(b))

    def test_png_valido(self):
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / "tile.png"
            Image.new("RGB", (1024, 1024)).save(path)
            self.assertTrue(png_valido(path, (1024, 1024)))

    def test_png_resolucion_incorrecta(self):
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / "tile.png"
            Image.new("RGB", (512, 512)).save(path)
            self.assertFalse(png_valido(path, (1024, 1024)))

    def test_png_corrupto(self):
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / "tile.png"
            path.write_bytes(b"PNG corrupto")
            self.assertFalse(png_valido(path, (1024, 1024)))

    def test_png_inexistente(self):
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / "inexistente.png"
            self.assertFalse(png_valido(path, (1024, 1024)))

    def test_una_region_afectada(self):
        self.assertEqual(
            regiones_afectadas({(0, 0), (3, 3)}),
            {(0, 0)}
        )

    def test_varias_regiones_afectadas(self):
        self.assertEqual(
            regiones_afectadas({
                (0, 0),
                (4, 0),
                (15, 15)
            }),
            {(0, 0), (1, 0), (3, 3)}
        )

    def test_continente_completo(self):
        cambios = {
            (x, z)
            for z in range(16)
            for x in range(16)
        }
        self.assertEqual(
            len(regiones_afectadas(cambios)),
            16
        )

    def test_sin_cambios(self):
        self.assertEqual(regiones_afectadas(set()), set())

    def test_base_incompleta(self):
        with TemporaryDirectory() as tmp:
            self.assertFalse(
                base_cartografica_valida(Path(tmp))
            )

    def test_origen_incompleto(self):
        with TemporaryDirectory() as tmp:
            origen = Path(tmp) / "origen"
            salida = Path(tmp) / "salida"

            origen.mkdir()
            salida.mkdir()

            with self.assertRaises(ValueError):
                detectar_cambios(origen, salida)


if __name__ == "__main__":
    unittest.main()
