import sys
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools/mapa"))
from generar_mapa import perfil_union, recorte_union


class RevisionCartografica(unittest.TestCase):
    def test_luz_y_contraste_local(self):
        a = Image.new("L", (1, 1024), 100)
        b = Image.new("L", (1, 1024), 125)
        self.assertIn("iluminación global", perfil_union(a, b))
        self.assertIn("-25", perfil_union(b, a))
        b.paste(100, (0, 0, 1, 512))
        self.assertIn("localizado", perfil_union(a, b))

    def test_recortes_sin_interpolar_en_ambos_ejes(self):
        with TemporaryDirectory() as tmp:
            folder = Path(tmp)
            for dx, dz in [(1, 0), (0, 1)]:
                a = Image.new("RGB", (1024, 1024))
                a.putpixel((1023, 9) if dx else (9, 1023), (255, 0, 0))
                a.save(folder / "tile_00_00.png")
                b = Image.new("RGB", (1024, 1024))
                b.putpixel((0, 9) if dx else (9, 0), (0, 0, 255))
                b.save(folder / f"tile_{dx:02d}_{dz:02d}.png")
                out = folder / "union.png"
                recorte_union(folder, out, dx, dz, dx, dz)
                with Image.open(out) as im:
                    self.assertEqual(im.getpixel((9, 95)), (255, 0, 0))
                    self.assertEqual(im.getpixel((9, 96)), (0, 0, 255))
