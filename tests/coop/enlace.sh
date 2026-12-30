#!/bin/bash
# Salas, contraseña, camino directo y largo, reconexión. Uso: WS_DIR=<carpeta con node_modules/ws> tests/coop/enlace.sh [casos]
cd "$(dirname "$0")/../.."
export ARCANE_COOP=ws://127.0.0.1:18084/mqtt ARCANE_COOP_LAN=127.0.0.1
node tests/coop/buzon.mjs 18084 & B=$!
sleep 0.5
bad=0
for c in ${@:-normal clave sacar corte lejos}; do
  code=$(tr -dc 'A-HJ-NP-Z2-9' </dev/urandom | head -c 12)
  [ $c = lejos ] && export ARCANE_COOP_LEJOS=1 || unset ARCANE_COOP_LEJOS
  godot --headless --max-fps 60 --path . -s res://tests/coop/enlace.gd -- anfitrion $c $code > /tmp/enl_h.log 2>&1 & H=$!
  timeout 100 godot --headless --max-fps 60 --path . -s res://tests/coop/enlace.gd -- invitado $c $code > /tmp/enl_g.log 2>&1
  [ $c = sacar ] && kill $H; wait $H 2>/dev/null
  echo "== $c"; grep -hE "^(OK|FALLA)|SCRIPT ERROR|^ERROR" -A1 /tmp/enl_h.log /tmp/enl_g.log | grep -vE "^--|^   at: ~|leak"
  grep -qE "^FALLA|SCRIPT ERROR" /tmp/enl_h.log /tmp/enl_g.log && bad=1
done
kill $B; wait $B; exit $bad
