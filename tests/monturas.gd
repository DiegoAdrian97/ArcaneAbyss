extends SceneTree
## T=400 tools/gd run --fixed-fps 60 -s res://tests/monturas.gd
func _initialize() -> void:
	await process_frame
	root.add_child((load("res://tests/monturas_pasos.gd") as GDScript).new() as Node)
