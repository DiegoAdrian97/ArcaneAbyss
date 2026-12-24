extends SceneTree
func _initialize() -> void:
	await process_frame
	root.add_child((load("res://tests/paredes_pasos.gd") as GDScript).new() as Node)
