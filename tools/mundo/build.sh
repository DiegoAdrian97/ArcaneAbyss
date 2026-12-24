#!/bin/bash
# One command: terrain bake (only if its sources changed or --terreno) + import + region assembly.
cd "$(dirname "$0")/../.." || exit 1
o=tools/mundo/out/valle/altura.bin
if [[ ! -f $o || $1 == --terreno || tools/mundo/valle.py -nt $o || tools/mundo/terreno.py -nt $o || tools/mundo/erosion.c -nt $o ]]; then
	flock /tmp/pesado.lock nice -n 5 python3 tools/mundo/terreno.py valle || exit 1
fi
tools/gd import >/dev/null
tools/gd run -s res://src/world/build/region_builder.gd -- valle
