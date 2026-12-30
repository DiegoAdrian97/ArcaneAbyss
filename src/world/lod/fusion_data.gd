class_name FusionData
extends Resource
## Piezas chicas de un lugar ya fundidas por celda. Lo escribe tools/mundo/fundir.gd; lo lee fusion.gd.

## {malla, en, alcance, piezas: [NodePath], vertices: [int], poses: [Transform3D], materiales: [["atlas"] | ["color", pieza, superficie] | ["", pieza, superficie]]}
@export var celdas: Array[Dictionary] = []
