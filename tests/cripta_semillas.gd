extends SceneTree
## T=900 tools/gd run --fixed-fps 60 -s res://tests/cripta_semillas.gd
func _initialize() -> void:
	await process_frame
	root.add_child((load("res://tests/cripta_semillas_pasos.gd") as GDScript).new() as Node)
