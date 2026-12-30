extends SceneTree
## Funde las piezas chicas de cada lugar (assets/regions/fusion/*.res). Correr después de cambiar scenes/poi o scenes/regions:
##   godot --headless --path . -s tools/mundo/fundir.gd

const SOURCES := "res://assets/regions/horneado.json" ## con qué escenas se horneó: lo compara test_asiento
const REGIONS := ["valle", "ciudad", "marjal", "cordillera", "abismo"]


func _initialize() -> void:
	await process_frame
	var fusion := load("res://src/world/lod/fusion.gd")
	var hlod := load("res://src/world/lod/hlod.gd")
	load("res://src/world/region.gd").fresh = true
	var dir := ProjectSettings.globalize_path("res://assets/regions/fusion/")
	DirAccess.make_dir_recursive_absolute(dir)
	var lejos := ProjectSettings.globalize_path("res://assets/regions/lejanos/")
	DirAccess.make_dir_recursive_absolute(lejos)
	var lotes := ProjectSettings.globalize_path("res://assets/regions/lotes/")
	DirAccess.make_dir_recursive_absolute(lotes)
	for d: String in [dir, lejos, lotes]:
		for f in DirAccess.get_files_at(d):
			DirAccess.remove_absolute(d + f)
	var batcher := load("res://src/world/build/batcher.gd")
	batcher.recording = true
	var props := load("res://src/world/interact/props.gd") # lo que ponen los sectores del mundo abierto
	for folder: String in _folders("res://assets/models/env/") + ["res://assets/models/nat/"]:
		for f in ResourceLoader.list_directory(folder):
			if f.ends_with(".glb"):
				props.model(folder + f, Vector3.ONE, Color.WHITE).free()
	for id: String in REGIONS:
		var region := (load("res://scenes/regions/%s.tscn" % id) as PackedScene).instantiate() as Node3D
		root.add_child(region)
		await process_frame
		await process_frame
		load("res://src/world/build/asiento.gd").bake(region)
		load("res://src/world/build/interiores.gd").furnish(region)
		var total := 0
		var copias := 0
		for poi in region.get_children():
			if poi is Node3D and poi.scene_file_path.begins_with("res://scenes/poi/"):
				var data: Resource = fusion.bake(poi)
				if not data.celdas.is_empty():
					ResourceSaver.save(data, fusion.path(region.region_id, poi), ResourceSaver.FLAG_COMPRESS)
					for c: Dictionary in data.celdas:
						total += c.piezas.size()
				# Igual que al jugar (Continent._bring): recién después de juntar en lotes se sabe qué se ve de lejos.
				load("res://src/world/lod/oclusores.gd").vestir(poi)
				fusion.put(region.region_id, poi)
				batcher.batch(poi)
				var lejanas: Resource = hlod.bake(poi)
				if not lejanas.celdas.is_empty():
					ResourceSaver.save(lejanas, hlod.path(region.region_id, poi), ResourceSaver.FLAG_COMPRESS)
					copias += lejanas.celdas.size()
		print("%s: %d piezas fundidas, %d copias lejanas" % [id, total, copias])
		region.free()
	FileAccess.open(ProjectSettings.globalize_path(SOURCES), FileAccess.WRITE).store_string(JSON.stringify(sources(), "\t") + "\n")
	print("%d mallas unidas" % DirAccess.get_files_at(lotes).size())
	quit()


static func sources() -> Dictionary:
	var out := {}
	for folder: String in ["res://scenes/poi/", "res://scenes/regions/"]:
		for f in DirAccess.get_files_at(folder):
			if f.ends_with(".tscn"):
				out[folder + f] = FileAccess.get_md5(folder + f)
	return out


func _folders(from: String) -> Array[String]:
	var out: Array[String] = [from]
	for d in DirAccess.get_directories_at(from):
		out.append_array(_folders(from + d + "/"))
	return out
