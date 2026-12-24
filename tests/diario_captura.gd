extends SceneTree
## Capturas del diario con el valle cargado: xvfb-run godot … -s res://tests/diario_captura.gd -- <carpeta>
func _initialize() -> void:
	await process_frame
	root.add_child((load("res://tests/diario_captura_pasos.gd") as GDScript).new())
