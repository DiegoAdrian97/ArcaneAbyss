class_name DetailGroup
extends Node3D
## Escenas chicas al costado del camino: dejan de dibujarse a lo lejos, sus luces antes.

@export var far := 125.0


func _ready() -> void:
	for n: Node in find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if g.visibility_range_end == 0.0:
			g.visibility_range_end = far
			g.visibility_range_end_margin = 6.0
