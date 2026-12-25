#!/bin/bash
# One command: terrain bake (only if its sources changed or --terreno) + import + region assembly.
# usage: build.sh [region] [--terreno]
cd "$(dirname "$0")/../.." || exit 1
id=valle; bake=
for a in "$@"; do [[ $a == --terreno ]] && bake=1 || id=$a; done
o=tools/mundo/out/$id/altura.bin
if [[ -n $bake || ! -f $o || tools/mundo/$id.py -nt $o || tools/mundo/terreno.py -nt $o || tools/mundo/erosion.c -nt $o ]]; then
	flock /tmp/pesado.lock nice -n 5 python3 tools/mundo/terreno.py "$id" || exit 1
fi
tools/gd import >/dev/null
tools/gd run -s res://src/world/build/region_builder.gd -- "$id"
