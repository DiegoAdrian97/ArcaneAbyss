"""hoja.py <salida> <id>... : junta las miniaturas de build.py --preview en una sola imagen."""
import sys

from preview import PREV, sheet

sheet([f"/tmp/personajes/pv/{c}_mini.png" for c in sys.argv[2:]], f"{PREV}/{sys.argv[1]}.png")
