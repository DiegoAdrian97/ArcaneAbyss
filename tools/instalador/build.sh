#!/bin/bash
# Exporta el juego para Windows y arma el instalador. Uso: tools/instalador/build.sh [versión]
set -e; cd "$(dirname "$0")/../.."; V=${1:-$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)}
mkdir -p build/win && rm -f build/win/*
sed -i "s/^application\/\(file\|product\)_version=.*/application\/\1_version=\"$V.0\"/" export_presets.cfg
flock /tmp/godot_abyss.lock godot --headless --path . --export-release Windows build/win/ArcaneAbyss.exe 2>&1 | grep -iE 'error|warning' || true
test -s build/win/ArcaneAbyss.exe && test -s build/win/ArcaneAbyss.pck; rm -f build/win/*console*
cd tools/instalador && makensis -V2 -DVERSION=$V -DSRC=../../build/win -DOUT=../../build/ArcaneAbyss_Setup.exe setup.nsi
ls -la ../../build/win ../../build/ArcaneAbyss_Setup.exe
