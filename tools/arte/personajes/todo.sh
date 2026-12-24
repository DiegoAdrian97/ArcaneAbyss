#!/bin/bash
# todo.sh <id>... : glb + texturas -> import -> .tscn (con sus animaciones en <id>_anims.res)
set -e
cd "$(dirname "$0")/../../.."
PY=${PY:-/home/claude/tools/bl/bin/python}
flock /tmp/pesado.lock nice -n 5 $PY tools/arte/personajes/build.py "$@"
tools/gd import >/dev/null
ids=(); for a in "$@"; do [[ $a == --* ]] || ids+=("$a"); done
tools/gd run -s res://tools/arte/criaturas/godot_build.gd -- "${ids[@]}"
