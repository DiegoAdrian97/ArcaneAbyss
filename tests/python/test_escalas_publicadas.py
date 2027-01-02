import sys
import unittest
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools/mapa"))
from verificar_escalas import comprobar, hitos


class EscalasPublicadas(unittest.TestCase):
    def test_hitos_especiales(self):
        puntos = hitos()
        self.assertIn("pu_palacio", puntos)
        self.assertIn("rp_indiviso", puntos)
        self.assertGreaterEqual(len(puntos), 7)

    def test_detectar_desfase_y_resolucion(self):
        base = Image.new("RGB", (100, 100), "black")
        copia = base.copy()
        copia.putpixel((44, 12), (1, 1, 1))
        comprobar(copia, base, "redondeo")
        copia.putpixel((44, 12), (255, 0, 0))
        with self.assertRaisesRegex(ValueError, "desfase"):
            comprobar(copia, base, "desfase")
        with self.assertRaisesRegex(ValueError, "tamaño"):
            comprobar(copia.resize((50, 50)), base, "resolución")
