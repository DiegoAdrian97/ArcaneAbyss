extends SceneTree
## tools/gd manos [-- consumibles | talar | todo]: qué recorrido hacen las manos (sin nada = tutorial).
func _initialize() -> void:
	await process_frame
	var which := "manos"
	for a in OS.get_cmdline_user_args():
		if ResourceLoader.exists("res://tests/%s_pasos.gd" % a):
			which = a
	root.add_child((load("res://tests/%s_pasos.gd" % which) as GDScript).new() as Node)
