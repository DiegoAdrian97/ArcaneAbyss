#!/bin/bash
# Arcane: Abyss @V@ para Mac con Apple Silicon.
#   bash instalar_mac.sh             une las partes, las comprueba, instala y abre el juego
#   bash instalar_mac.sh medir       mide los FPS y deja rendimiento_mac.txt en tu carpeta de usuario
#   bash instalar_mac.sh compatible  abre el juego con Vulkan en vez de Metal, si algo se ve mal
set -e
mal() { printf '\nERROR: %s\n' "$1"; exit 1; }
APP="/Applications/Arcane Abyss.app"; [ -d "$APP" ] || [ -w /Applications ] || APP="$HOME/Applications/Arcane Abyss.app"
case "$1" in
  medir) [ -d "$APP" ] || mal "primero instala el juego."
    echo "Midiendo: no toques nada, tarda unos 4 minutos y se cierra solo."
    open -W -n "$APP" --args -- "--medir=$HOME/rendimiento_mac.txt"
    open -R "$HOME/rendimiento_mac.txt"; exit 0 ;;
  compatible) [ -d "$APP" ] || mal "primero instala el juego."; open -n "$APP" --args --rendering-driver vulkan; exit 0 ;;
esac
[ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ] || mal "este instalador es para Mac con Apple Silicon (M1 o mas nuevo)."
[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 13 ] || mal "hace falta macOS 13 o mas nuevo."
cd "$(dirname "$0")"
HAY=$(ls ArcaneAbyss_mac_@V@.part?? 2>/dev/null | wc -l | tr -d ' ')
[ "$HAY" = "@N@" ] || mal "hay $HAY de @N@ partes en esta carpeta."
! pgrep -f "$APP/Contents/MacOS" >/dev/null || mal "cerra el juego y volve a probar."
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
echo "Uniendo y comprobando..."
cat ArcaneAbyss_mac_@V@.part?? > "$TMP/juego.zip"
[ "$(shasum -a 256 "$TMP/juego.zip" | cut -d' ' -f1)" = "@H@" ] || mal "alguna parte bajo mal. Volve a descargarlas."
echo "Instalando..."
ditto -x -k "$TMP/juego.zip" "$TMP/app"
mkdir -p "$(dirname "$APP")"; rm -rf "$APP"; mv "$TMP/app/"*.app "$APP"
# Apple Silicon no abre nada sin firma: la que trae alcanza, y si no se refirma aca mismo.
codesign --verify "$APP" 2>/dev/null || codesign --force --deep --sign - "$APP" 2>/dev/null || true
echo "Listo: esta en Aplicaciones como Arcane Abyss. Las partes ya se pueden borrar."
open "$APP"
