extends SceneTree
func _initialize() -> void:
	root.add_child.call_deferred((load("res://tests/galope_pasos.gd") as GDScript).new())
