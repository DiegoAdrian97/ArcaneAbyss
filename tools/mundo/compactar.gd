extends SceneTree
## Rehace los pedazos cercanos de terreno de cada región ya horneada: vértices cuantizados y sin las LOD que ya no se usan.
##   godot --headless --path . -s tools/mundo/compactar.gd

func _initialize() -> void:
	for id: String in ["valle", "ciudad", "marjal", "cordillera"]:
		var path := "res://assets/regions/%s/altura.res" % id
		var d := load(path) as TerrainData
		d.meshes.clear()
		var n := (d.size - 1) / TerrainBaker.CHUNK
		for cz in n:
			for cx in n:
				for lod in 2:
					d.meshes.append(TerrainBaker.block(d, cx * TerrainBaker.CHUNK, cz * TerrainBaker.CHUNK, TerrainBaker.CHUNK, 1 << lod))
		ResourceSaver.save(d, path, ResourceSaver.FLAG_COMPRESS)
		print(id, " ", FileAccess.get_file_as_bytes(path).size() / 1048576, " MB")
	quit()
