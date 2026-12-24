#!/usr/bin/env python3
"""Regenerates every texture:  python3 tools/arte/texturas/gen.py [name ...]"""
import sys
import time
import lib
import piedra
import madera
import varios
import terreno
import vfx

SETS = {**piedra.SETS, **madera.SETS, **varios.SETS, **terreno.SETS, **vfx.SETS}

if __name__ == '__main__':
	for name in sys.argv[1:] or SETS:
		t0 = time.time()
		fn, n, size = SETS[name]
		fn(lib.Tex(name, n, size))
		print(name, '%.0fs' % (time.time() - t0), flush=True)
