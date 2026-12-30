#!/bin/bash
# Dos juegos completos sin ventana, cada uno con su carpeta de partidas. Uso: WS_DIR=... tests/coop/partida.sh
cd "$(dirname "$0")/../.."
export ARCANE_COOP=ws://127.0.0.1:18084/mqtt ARCANE_COOP_LAN=127.0.0.1
node tests/coop/buzon.mjs 18084 & B=$!
code=$(tr -dc 'A-HJ-NP-Z2-9' </dev/urandom | head -c 12); A=$(mktemp -d); C=$(mktemp -d)
XDG_DATA_HOME=$A timeout 420 godot --headless --max-fps 60 --path . -s res://tests/coop/partida.gd -- anfitrion $code > /tmp/par_h.log 2>&1 & H=$!
XDG_DATA_HOME=$C timeout 420 godot --headless --max-fps 60 --path . -s res://tests/coop/partida.gd -- invitado $code > /tmp/par_g.log 2>&1; g=$?
wait $H; h=$?; kill $B; rm -rf $A $C
for f in /tmp/par_h.log /tmp/par_g.log; do echo "== $f"; grep -E "^(OK|FALLA|      |anfitrion|invitado)|SCRIPT ERROR" -A1 $f | grep -v "^--"; done
grep -q "SCRIPT ERROR" /tmp/par_h.log /tmp/par_g.log && exit 1; exit $((g + h))
