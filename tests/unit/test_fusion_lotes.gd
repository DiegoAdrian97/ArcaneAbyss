extends "res://tests/test_case.gd"

const LOTES := "res://assets/regions/fusion/lotes.res"


func test_lotes_sin_materiales_residuales() -> void:
	ok(ResourceLoader.exists(LOTES), "Existe el archivo de lotes")

	var data := ResourceLoader.load(
		LOTES, "", ResourceLoader.CACHE_MODE_IGNORE
	)

	ok(data != null, "Los lotes se pueden cargar")

	if data == null:
		return

	var celdas: Array = data.get("celdas")
	ok(not celdas.is_empty(), "Existen lotes precalculados")

	var meshes := 0
	var surfaces := 0
	var residual: Array[String] = []

	for entry in celdas:
		var mesh := entry.get("malla") as Mesh

		if mesh == null:
			continue

		meshes += 1

		for s in mesh.get_surface_count():
			surfaces += 1

			if mesh.surface_get_material(s) != null:
				residual.append(
					"%s: superficie %d" % [
						entry.get("id", "?"), s
					]
				)

	ok(meshes > 0, "Existen mallas precalculadas")
	ok(surfaces > 0, "Las mallas conservan sus superficies")
	eq(residual.size(), 0, "Sin materiales residuales")

	for item in residual:
		print("Material residual: ", item)

	print("Lotes comprobados: ", celdas.size())
	print("Mallas comprobadas: ", meshes)
	print("Superficies comprobadas: ", surfaces)