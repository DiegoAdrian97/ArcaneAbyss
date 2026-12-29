extends SceneTree
## Costuras de la navegación: ninguna arista puede ser de más de dos polígonos, o el motor deja a alguno sin unir.
## Uso: tools/gd run -s res://tests/costuras.gd

func _initialize() -> void:
	var bad := 0
	for region: String in ["valle", "ciudad", "marjal", "cordillera"]:
		var uses := {}
		var tile := 0
		while ResourceLoader.exists("res://assets/regions/%s/navmesh_%d.res" % [region, tile]):
			var nav := load("res://assets/regions/%s/navmesh_%d.res" % [region, tile]) as NavigationMesh
			var v := nav.get_vertices()
			for p in nav.get_polygon_count():
				var poly := nav.get_polygon(p)
				for j in poly.size():
					var a := v[poly[j]].snappedf(0.01)
					var b := v[poly[(j + 1) % poly.size()]].snappedf(0.01)
					var key: Array[Vector3] = [a, b]
					if b < a:
						key = [b, a]
					uses[key] = int(uses.get(key, 0)) + 1
			tile += 1
		var over := 0
		for key: Array[Vector3] in uses:
			if int(uses[key]) > 2 and key[0].distance_to(key[1]) > 1.0:
				over += 1
				if over <= 5:
					print("FALLA ", region, " ", key, " la usan ", uses[key])
		bad += over
		print(region, ": ", tile, " mosaicos, ", over, " aristas repetidas")
	print("costuras: %d fallas" % bad)
	quit(1 if bad else 0)
