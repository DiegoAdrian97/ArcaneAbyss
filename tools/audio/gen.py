"""Regenera todo el audio: python3 tools/audio/gen.py [sfx|amb|musica] [filtro de nombres...]"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
OUT = os.path.join(ROOT, "assets", "audio")


def main(argv):
    what = [argv[0]] if argv else ["sfx", "amb", "musica"]
    only = argv[1:]
    for part in what:
        mod = __import__(part)
        mod.render(os.path.join(OUT, part), only)
        print(part, "ok", flush=True)


if __name__ == "__main__":
    main(sys.argv[1:])
