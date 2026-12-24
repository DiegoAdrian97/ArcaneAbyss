#!/bin/bash
# Comprueba el instalador, lo corta en partes y escribe armar.ps1 + .bat. Uso: tools/instalador/partes.sh <versión> <carpeta>
set -e; cd "$(dirname "$0")/../.."; V=$1; D=$2; E=build/ArcaneAbyss_Setup.exe
python3 -I - "$E" <<'PY'
import struct, sys, zlib
d = open(sys.argv[1], 'rb').read()
i = d.find(b'\xef\xbe\xad\xdeNullsoftInst') - 4
size = struct.unpack('<I', d[i + 24:i + 28])[0]
end = i + size
assert end == len(d), 'instalador cortado: %d de %d' % (len(d), end)
assert zlib.crc32(d[512:end - 4]) == struct.unpack('<I', d[end - 4:end])[0], 'suma de control mala'
print('instalador sano:', len(d))
PY
rm -f "$D"/ArcaneAbyss_*.part?? "$D/ArcaneAbyss_Setup.exe"
split -b 95M -d -a 2 "$E" "$D/ArcaneAbyss_$V.part"
N=$(ls "$D"/ArcaneAbyss_$V.part?? | wc -l); H=$(sha256sum "$E" | cut -d' ' -f1)
sed -e "s/@V@/$V/g; s/@N@/$N/g; s/@H@/$H/g" tools/instalador/armar.ps1 | sed 's/$/\r/' > "$D/armar.ps1"
printf '@echo off\r\npowershell -NoProfile -ExecutionPolicy Bypass -File "%%~dp0armar.ps1"\r\npause\r\n' > "$D/Armar instalador.bat"
cat "$D"/ArcaneAbyss_$V.part?? | sha256sum -c <(echo "$H  -")
ls -la "$D"
