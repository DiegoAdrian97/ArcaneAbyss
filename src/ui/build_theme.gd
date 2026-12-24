extends SceneTree
## Regenerates assets/ui/tema.tres from UiKit (tools/gd run -s res://src/ui/build_theme.gd).
func _initialize() -> void:
	await process_frame
	var kit: GDScript = load("res://src/ui/ui_kit.gd")
	var err := ResourceSaver.save(kit.call(&"theme"), "res://assets/ui/tema.tres")
	print("tema.tres: ", error_string(err))
	quit(err)
