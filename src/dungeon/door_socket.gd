class_name DoorSocket
extends Marker3D
## Boca de una sala. dir: 0 N(-Z) 1 E 2 S 3 O. level en pasos de 2 m.

@export var index: int = 0
@export var cell: Vector2i
@export_enum("N", "E", "S", "O") var dir: int = 0
@export var level: int = 0
@export_enum("puerta", "arco") var type: String = "puerta"
