"""Uso: flock /tmp/pesado.lock nice -n 5 python tools/arte/criaturas/build.py <id>... [--no-preview] [--rapido]
Después: tools/gd import && tools/gd run -s res://tools/arte/criaturas/godot_build.gd -- <id>..."""
import importlib
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.append(os.path.join(sys.path[0], "../personajes"))

import bpy

import core

MODULES = dict(toro_cimarron="cuerpo_cimarron",
               fiera_montaraz="cuerpo_montaraz",
               guardia_muralla="cuerpo_muralla", vanguardia_laton="cuerpo_vanguardia", bobinador_carrete="cuerpo_carrete",
               saboteador_mecha="cuerpo_mecha",
               arquera_camino="cuerpo_arquera", bruto_peaje="cuerpo_bruto",
               salteador_camino="cuerpo_salteador",
               espectro_velado="cuerpo_espectro", guardian_coloso="cuerpo_guardian", acechador_depredador="cuerpo_acechador",
               esbirro_rearmado="cuerpo_esbirro",
               adepto_anillo="cuerpo_adepto",
               viuda_tejedora="cuerpo_viuda",
               invocador_altar="cuerpo_invocador",
               hechicero_lampara="cuerpo_hechicero",
               acechador="acechador", guardian="guardian", esbirro_oseo="esbirro", hechicero="hechicero",
               espectro="espectro", invocador="invocador", custodio="custodio",
               madre_ecos="madre", dragon="dragon",
               coloso_lunar="cuerpo_vigia", archimaga_selene="cuerpo_selene", primer_arcanista="cuerpo_arcanista",
               caballo="monturas", buey="monturas", pantera="monturas", grifo="grifo",
               potro="salvajes", toro="salvajes", fiera="salvajes", ciervo="salvajes", cierva="salvajes")

if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    os.makedirs(core.TMP, exist_ok=True)
    for cid in args:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        if cid in MODULES:
            mod = importlib.import_module(MODULES[cid])
        else:
            mod = importlib.import_module("variants")
        c = mod.build(cid)
        if "--rapido" in sys.argv:
            c.tex = 512
        ob, arm, maps, tris = core.build(c)
        rig = core.Rig(arm)
        if c.propio:
            c.rig_of["rig"] = rig
        clips = c.clips(rig)
        if "--no-preview" not in sys.argv:
            core.preview(c, ob, arm, maps, clips, getattr(mod, "POSES", None) or mod.module(cid)[2].POSES)
        core.export(c, ob, arm, maps, clips, tris)
