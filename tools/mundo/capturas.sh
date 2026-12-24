#!/bin/bash
cd "$(dirname "$0")/../.." || exit 1
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json
flock -s /tmp/godot_abyss.lock flock /tmp/shot_abyss.lock timeout ${T:-900} xvfb-run -a -s "-screen 0 ${R:-960x540}x24" godot --path . --rendering-method forward_plus --audio-driver Dummy --resolution ${R:-960x540} -s res://tools/mundo/capturas.gd -- "$@" 2>&1 | grep -vE '^Godot Engine|^Vulkan|^\s*$'
