"""Uso: flock /tmp/pesado.lock nice -n 5 python tools/arte/criaturas/build.py <id>... [--no-preview] [--rapido]
Después: tools/gd import && tools/gd run -s res://tools/arte/criaturas/godot_build.gd -- <id>..."""
import importlib
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy

import core

MODULES = dict(acechador="acechador", guardian="guardian", esbirro_oseo="esbirro", hechicero="hechicero",
               espectro="espectro", invocador="invocador", custodio="custodio",
               madre_ecos="madre", coloso_prismatico="coloso", gran_inquisidor="inquisidor",
               primer_arcanista="arcanista", dragon="dragon")

if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    os.makedirs(core.TMP, exist_ok=True)
    for cid in args:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        mod = importlib.import_module(MODULES[cid])
        c = mod.build(cid)
        if "--rapido" in sys.argv:
            c.tex = 512
        ob, arm, maps, tris = core.build(c)
        clips = c.clips(core.Rig(arm))
        if "--no-preview" not in sys.argv:
            core.preview(c, ob, arm, maps, clips, mod.POSES)
        core.export(c, ob, arm, maps, clips, tris)
