extends SceneTree
## Cerrar el juego con la región vecina en camino no lo deja colgado: timeout 60 tools/gd run --fixed-fps 60 -s res://tests/cerrar.gd
func _initialize() -> void:
	await process_frame
	root.add_child((load("res://tests/cerrar_pasos.gd") as GDScript).new() as Node)
