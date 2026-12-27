class_name Ware
extends Node3D
## Mercadería a la vista en un mostrador. Se arma al entrar: los materiales de una pieza suelta no se guardan en la escena.

@export var item: String ## modelo de botín
@export var cloth: String = "cuero" ## de qué está hecha la pieza de ropa
@export var color := Color.TRANSPARENT ## solo frascos

func _ready() -> void:
	var n := LootLook._flask(color, 1.0) if item == "frasco" else LootLook.kit(item, cloth)
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		mi.visibility_range_end = 40.0
	add_child(n)
