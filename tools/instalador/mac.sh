#!/bin/bash
# Exporta el juego para Mac (Apple Silicon) y deja las partes e instalar_mac.sh. Uso: tools/instalador/mac.sh <carpeta de salida> [versión]
# Trabaja en una copia: en Mac las texturas van también en ETC2/ASTC y no hay que meterlas en el paquete de Windows.
# shortcut: Godot suma siempre las s3tc al paquete de Mac (~160 MB de más); se quitan solo refirmando la app.
set -e; cd "$(dirname "$0")/../.."; D=$1; V=${2:-$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)}; W=${COPIA:-../abyss_mac}
mkdir -p "$W" && rsync -a --delete --exclude /build --exclude /.git --exclude /tests --exclude /docs --exclude /.godot --exclude '*.import' ./ "$W/"
rsync -a --ignore-existing --include '*/' --include '*.import' --exclude '*' ./assets "$W/"
[ -d "$W/.godot" ] || cp -r .godot "$W/"
sed "s/@V@/$V/g" tools/instalador/mac_preset.cfg > "$W/export_presets.cfg"
sed -i "s/^config\/version=.*/config\/version=\"$V\"/; s/^\[rendering\]$/[rendering]\n\ntextures\/vram_compression\/import_etc2_astc=true/" "$W/project.godot"
cd "$W"; mkdir -p build/mac && rm -f build/mac/*
flock /tmp/godot_abyss.lock godot --headless --path . --import 2>&1 | grep -iE '^(ERROR|SCRIPT)' || true
flock /tmp/godot_abyss.lock godot --headless --path . --export-release macOS build/mac/ArcaneAbyss.zip 2>&1 | grep -iE 'error|warning' || true
test -s build/mac/ArcaneAbyss.zip; ls -la build/mac
[ -n "$D" ] || exit 0
rm -f "$D"/ArcaneAbyss_mac_*.part??; split -b 95M -d -a 2 build/mac/ArcaneAbyss.zip "$D/ArcaneAbyss_mac_$V.part"
N=$(ls "$D"/ArcaneAbyss_mac_$V.part?? | wc -l); H=$(sha256sum build/mac/ArcaneAbyss.zip | cut -d' ' -f1)
sed -e "s/@V@/$V/g; s/@N@/$N/g; s/@H@/$H/g" tools/instalador/instalar_mac.sh > "$D/instalar_mac.sh"
cat "$D"/ArcaneAbyss_mac_$V.part?? | sha256sum -c <(echo "$H  -")
