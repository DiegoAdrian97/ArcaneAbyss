@tool
class_name KitPiece
extends Node3D
## Una pieza del kit colocada en una sala. En el editor se ve; en juego RoomTemplate la fusiona.

@export var piece: StringName
## Índice de socket del que depende (-1 = siempre).
@export var socket: int = -1
## Con socket: true = solo si queda cerrado; false = solo si hay puerta.
@export var closed: bool = false

func _ready() -> void:
	if Engine.is_editor_hint() and not (socket >= 0 and closed):
		add_child(KitLib.visual(piece), false, Node.INTERNAL_MODE_BACK)
