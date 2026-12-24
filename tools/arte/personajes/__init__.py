"""Pipeline de personajes (MakeHuman CC0 + animaciones KayKit CC0). Uso:
  tools/arte/personajes/todo.sh <id>... [--preview]
  = build.py (glb + texturas + meta; genera /tmp/personajes/anim.json con anim.py si falta) -> tools/gd import
    -> tools/arte/criaturas/godot_build.gd (.tscn + <id>_anims.res con los pies ajustados a cada cuerpo).
Personaje nuevo = función en npcs.py (o módulo propio registrado en CHARS): recibe geo.Ctx y agrega piezas.
  ctx.body/shell/loft/tube/plate/hair… crean geometría pesada sobre el cuerpo en T; ctx.st(kind, color…) define la pintura.
  Clips extra/alias: campo `anims` del personaje {lógico: clip}; clips compuestos en anim.py (compose()).
Firmas estables (las usan otros generadores): rig.build/armature, anim.library/mapping, tex.vertex_ao/bake,
build.make/export. Se les pueden agregar argumentos con default, no renombrar ni quitar.
Ejes en el pipeline: Blender Z arriba, frente -Y, izquierda +X (como KayKit); build.py gira 180° al exportar (Godot frente -Z).
"""
