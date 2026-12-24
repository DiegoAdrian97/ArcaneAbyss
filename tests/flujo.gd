extends SceneTree
## Lanza tests/flujo_pasos.gd cuando los autoloads ya existen.
func _initialize() -> void:
	await process_frame
	root.add_child((load("res://tests/flujo_pasos.gd") as GDScript).new())
