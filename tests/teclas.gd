extends SceneTree
## Botín, misiones y diálogos con teclas reales sobre las escenas reales (sin PlayerCommand a mano):
##   T=1200 tools/gd run --fixed-fps 60 -s res://tests/teclas.gd
## Los pasos están en teclas_pasos.gd (se carga cuando los autoloads ya existen).

func _initialize() -> void:
	await process_frame
	var bot := (load("res://tests/teclas_pasos.gd") as GDScript).new() as Node
	root.add_child(bot)
