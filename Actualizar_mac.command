#!/bin/bash
# Doble clic en una Mac con Apple Silicon: baja lo último de main, arma Arcane: Abyss y lo instala en Aplicaciones.
# La primera vez baja Godot (unos 180 MB) y convierte todas las texturas: tarda. Después solo lo que cambió.
# Todo se arma en una copia aparte; esta carpeta y las partidas no se tocan.
set -e -o pipefail

GODOT_URL="https://github.com/godotengine/godot/releases/download/4.8-stable"
EDITOR_SUM="dfeed8673bc0795672fd895cec7ec0b0a7fe11185b1bff75cfe9883af6f1868a"
PLANTILLA_SUM="f96640cbbf5c126cd32f021459a08635e184aa04a7d98aabf10cbaec97946197"
CACHE="$HOME/Library/Caches/ArcaneAbyss"
COPIA="$CACHE/proyecto"
GODOT="$CACHE/Godot.app/Contents/MacOS/Godot"
PLANTILLA="$CACHE/macos.zip"
REGISTRO="$CACHE/registro.txt"

mal() { printf '\nERROR: %s\nNo se tocó el juego instalado.\n' "$1"; exit 1; }
suma() { [ "$(shasum -a 256 "$1" | cut -d' ' -f1)" = "$2" ]; }

bajar_godot() {
	if [ ! -x "$GODOT" ]; then
		echo "Bajando Godot 4.8..."
		curl -fL --retry 3 -o "$CACHE/editor.zip" "$GODOT_URL/Godot_v4.8-stable_macos.arm64.zip" || mal "no se pudo bajar Godot."
		suma "$CACHE/editor.zip" "$EDITOR_SUM" || mal "Godot bajó dañado. Probá de nuevo."
		rm -rf "$CACHE/Godot.app"
		ditto -x -k "$CACHE/editor.zip" "$CACHE"
		rm "$CACHE/editor.zip"
	fi
	if [ ! -f "$PLANTILLA" ]; then
		# El paquete de plantillas pesa 1,3 GB: se pide solo el pedazo de Mac y se le ponen cabecera y cierre de gzip.
		echo "Bajando la plantilla de Mac..."
		curl -fL --retry 3 -r 848789161-967003618 -o "$CACHE/pedazo" "$GODOT_URL/Godot_v4.8-stable_export_templates.tpz" || mal "no se pudo bajar la plantilla."
		{ printf '\037\213\010\000\000\000\000\000\000\000'; cat "$CACHE/pedazo"; printf '\274\265\117\360\312\035\021\007'; } | gzip -dc > "$CACHE/macos.tmp" || mal "la plantilla bajó dañada. Probá de nuevo."
		suma "$CACHE/macos.tmp" "$PLANTILLA_SUM" || mal "la plantilla bajó dañada. Probá de nuevo."
		mv "$CACHE/macos.tmp" "$PLANTILLA"
		rm "$CACHE/pedazo"
	fi
}

copiar() {
	mkdir -p "$COPIA"
	rsync -a --delete --exclude /build --exclude /.git --exclude /tests --exclude /docs --exclude /.godot --exclude '*.import' ./ "$COPIA/"
	# Godot reescribe los .import de la copia para Mac: solo se pisan si en el repo cambiaron después.
	rsync -a -u --include '*/' --include '*.import' --exclude '*' ./assets "$COPIA/"
	sed -e "s/@V@/$V/g" -e "s|^custom_template/release=.*|custom_template/release=\"$PLANTILLA\"|" tools/instalador/mac_preset.cfg > "$COPIA/export_presets.cfg"
	awk '{ print } $0 == "[rendering]" { print "\ntextures/vram_compression/import_etc2_astc=true" }' project.godot > "$COPIA/project.godot"
	grep -q import_etc2_astc "$COPIA/project.godot" || mal "project.godot no tiene la sección [rendering]."
}

armar() {
	cd "$COPIA"
	mkdir -p build/mac
	rm -rf build/mac/*
	echo "Preparando texturas y modelos (la primera vez tarda bastante; no cierres esta ventana)..."
	"$GODOT" --headless --path . --import > "$REGISTRO" 2>&1 || mal "falló la importación. Mandame $REGISTRO"
	echo "Armando el juego..."
	"$GODOT" --headless --path . --export-release macOS build/mac/ArcaneAbyss.zip >> "$REGISTRO" 2>&1 || mal "falló el armado. Mandame $REGISTRO"
	[ -s build/mac/ArcaneAbyss.zip ] || mal "no salió el juego. Mandame $REGISTRO"
	ditto -x -k build/mac/ArcaneAbyss.zip build/mac/app
	NUEVA=$(ls -d build/mac/app/*.app) || mal "el paquete no trae el juego. Mandame $REGISTRO"
	# Apple Silicon no abre nada sin firma: la que trae alcanza, y si no se refirma acá mismo.
	codesign --verify "$NUEVA" 2>/dev/null || codesign --force --deep --sign - "$NUEVA" || mal "no se pudo firmar el juego."
}

instalar() {
	APP="/Applications/Arcane Abyss.app"
	[ -w /Applications ] || APP="$HOME/Applications/Arcane Abyss.app"
	while pgrep -f "$APP/Contents/MacOS" > /dev/null; do
		read -r -p "Cerrá el juego y apretá Enter para instalar. "
	done
	mkdir -p "$(dirname "$APP")"
	rm -rf "$APP.nueva"
	mv "$NUEVA" "$APP.nueva"
	rm -rf "$APP"
	mv "$APP.nueva" "$APP"
	rm -rf build/mac
}

main() {
	cd "$(dirname "$0")"
	[ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ] || mal "hace falta una Mac con Apple Silicon (M1 o más nuevo)."
	[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 13 ] || mal "hace falta macOS 13 o más nuevo."
	xcode-select -p > /dev/null 2>&1 || { xcode-select --install || true; mal "faltan las herramientas de Apple (git). Instalalas en la ventana que se abrió y volvé a probar."; }
	if [ "$1" != --sin-bajar ]; then
		echo "Bajando lo último de main..."
		[ "$(git rev-parse --abbrev-ref HEAD)" = main ] || mal "esta carpeta no está en la rama main (git checkout main)."
		git pull --ff-only || mal "git no pudo actualizar. Mirá el mensaje de arriba: falta iniciar sesión en GitHub, no hay internet, o hay cambios tuyos en esta carpeta."
		exec bash "./$(basename "$0")" --sin-bajar # este mismo archivo pudo cambiar
	fi
	mkdir -p "$CACHE"
	if [ ! -d "$COPIA" ] && [ "$(df -g "$CACHE" | awk 'NR == 2 { print $4 }')" -lt 12 ]; then
		mal "hacen falta unos 12 GB libres en el disco."
	fi
	V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)
	bajar_godot
	copiar
	armar
	instalar
	printf '\nListo: Arcane: Abyss %s está en Aplicaciones. Tus partidas siguen igual.\n' "$V"
	open "$APP"
}

main "$@"; exit
