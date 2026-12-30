extends SceneTree
## Funde las piezas chicas de cada lugar (assets/regions/fusion/*.res). Correr después de cambiar scenes/poi o scenes/regions:
##   godot --headless --path . -s tools/mundo/fundir.gd

const REGIONS := ["valle", "ciudad", "marjal", "cordillera", "abismo"]


func _initialize() -> void:
	await process_frame
	var fusion := load("res://src/world/lod/fusion.gd")
	var dir := ProjectSettings.globalize_path("res://assets/regions/fusion/")
	DirAccess.make_dir_recursive_absolute(dir)
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir + f)
	for id: String in REGIONS:
		var region := (load("res://scenes/regions/%s.tscn" % id) as PackedScene).instantiate() as Node3D
		root.add_child(region)
		await process_frame
		await process_frame
		load("res://src/world/build/interiores.gd").furnish(region)
		var total := 0
		for poi in region.get_children():
			if poi is Node3D and poi.scene_file_path.begins_with("res://scenes/poi/"):
				var data: Resource = fusion.bake(poi)
				if not data.celdas.is_empty():
					ResourceSaver.save(data, fusion.path(region.region_id, poi), ResourceSaver.FLAG_COMPRESS)
					for c: Dictionary in data.celdas:
						total += c.piezas.size()
		print("%s: %d piezas fundidas" % [id, total])
		region.free()
	quit()
