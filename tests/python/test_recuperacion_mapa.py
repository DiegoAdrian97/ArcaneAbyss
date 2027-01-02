import sys
import unittest

from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/mapa"))

import generar_mapa as gm


class TestRecuperacionMapa(unittest.TestCase):

    def setUp(self):
        self.tmp = TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)

        self.root = Path(self.tmp.name)
        self.base = self.root / "base"
        self.salida = self.root / "salida"
        self.origen = self.root / "origen"

        self.origen.mkdir()
        self.salida.mkdir()

        for carpeta in ("sectores", "regiones", "continente"):
            (self.base / carpeta).mkdir(parents=True, exist_ok=True)
            (self.base / carpeta / "prueba.png").write_bytes(
                b"contenido nuevo"
            )

    def test_sin_actualizacion_pendiente(self):
        self.assertFalse(
            gm.actualizacion_pendiente(self.salida)
        )

    def test_detectar_marcador(self):
        marcador = self.salida / gm.MARCADOR_PENDIENTE
        marcador.touch()

        self.assertTrue(
            gm.actualizacion_pendiente(self.salida)
        )

    def test_publicacion_correcta(self):
        gm.publicar_mapas(self.base, self.salida)

        for carpeta in ("sectores", "regiones", "continente"):
            archivo = self.salida / carpeta / "prueba.png"

            self.assertEqual(
                archivo.read_bytes(),
                b"contenido nuevo"
            )

        self.assertFalse(
            gm.actualizacion_pendiente(self.salida)
        )

    def test_interrupcion_conserva_marcador(self):
        original = Path.replace
        llamadas = []

        def interrumpir(path, destino):
            llamadas.append(path)

            if len(llamadas) == 2:
                raise OSError("Interrupcion simulada")

            return original(path, destino)

        with patch.object(Path, "replace", interrumpir):
            with self.assertRaises(OSError):
                gm.publicar_mapas(self.base, self.salida)

        self.assertTrue(
            gm.actualizacion_pendiente(self.salida)
        )

        self.assertTrue(
            (self.salida / "sectores" / "prueba.png").exists()
        )

        self.assertFalse(
            (self.salida / "continente" / "prueba.png").exists()
        )

    def test_recuperacion_fuerza_generacion_completa(self):
        marcador = self.salida / gm.MARCADOR_PENDIENTE
        marcador.touch()

        with patch.object(gm, "generar") as generar:
            with patch.object(gm, "detectar_cambios") as detectar:
                gm.generar_incremental(
                    self.origen,
                    self.salida
                )

                generar.assert_called_once_with(
                    self.origen,
                    self.salida
                )

                detectar.assert_not_called()

    def test_publicacion_elimina_marcador_anterior(self):
        marcador = self.salida / gm.MARCADOR_PENDIENTE
        marcador.touch()

        gm.publicar_mapas(self.base, self.salida)

        self.assertFalse(marcador.exists())


if __name__ == "__main__":
    unittest.main()