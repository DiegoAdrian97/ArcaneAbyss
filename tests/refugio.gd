extends SceneTree
func _initialize() -> void:
	root.add_child.call_deferred((load("res://tests/refugio_pasos.gd") as GDScript).new())
