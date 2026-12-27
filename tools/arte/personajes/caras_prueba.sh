#!/bin/bash
# Hoja de prueba de las caras dentro de Godot. caras_prueba.sh salida.png cuerpo:cara:pelo:barba:color[:canas][:sin] ...
cd "$(dirname "$0")/../../.." || exit 1
o=${1:-/home/claude/prev/caras/prueba.png}; shift
mkdir -p "$(dirname "$o")"
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json
flock /tmp/pesado.lock nice -n 5 flock -s /tmp/godot_abyss.lock flock /tmp/shot_abyss.lock timeout 1500 \
  xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-method forward_plus --audio-driver Dummy \
  --resolution 380x440 -s res://tools/arte/personajes/caras_prueba.gd -- "$o" "$@" 2>&1 | grep -vE '^Godot Engine|^Vulkan|^\s*$'
