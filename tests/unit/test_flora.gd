extends "res://tests/test_case.gd"
## Variedad de árboles y rocas (VegVariar) y presupuesto de los modelos.

const REGIONS := ["valle", "ciudad", "marjal", "cordillera"]


func test_ninguna_especie_domina() -> void:
	for id: String in REGIONS:
		var d := load("res://assets/regions/%s/dispersion.res" % id) as VegData
		ok(d.variada, id + " pasó por VegVariar")
		var trees := {}
		var total := 0
		for species: String in d.instances:
			ok(ResourceLoader.exists(Vegetation.DIR + species + ".glb") or species == "acantilado", species + " tiene modelo")
			if Vegetation.SPECIES.get(species, ["medio"])[0] == "arbol":
				trees[species] = d.instances[species].size() / 5
				total += trees[species]
		ok(trees.size() >= (15 if id in ["valle", "ciudad"] else 5), "%s: %d especies" % [id, trees.size()])
		ok(trees.values().max() < total * 0.36, "%s: la más común es %.0f%%" % [id, 100.0 * trees.values().max() / total])


func test_no_mueve_nada() -> void:
	var d := VegData.new()
	for species: String in ["arbol_bosque_a", "roca_a", "helecho"]:
		var list := PackedFloat32Array()
		for i in 200:
			list.append_array([i * 7 % 400 - 200, 1.5, i * 13 % 400 - 200, 0.5, 1.0])
		d.instances[species] = list
	var places := func() -> Array:
		var out: Array = []
		for s: String in d.instances:
			for i in range(0, d.instances[s].size(), 5):
				out.append([d.instances[s][i], d.instances[s][i + 1], d.instances[s][i + 2], d.instances[s][i + 3]])
		out.sort()
		return out
	var before: Array = places.call()
	VegVariar.apply(d, "valle")
	eq(places.call(), before, "mismos lugares")
	eq(d.instances["helecho"].size(), 1000, "lo que no tiene reemplazo queda")
	ok(d.instances.size() > 6, "aparecen especies nuevas")
	var once := d.instances.duplicate()
	VegVariar.apply(d, "valle")
	eq(d.instances, once, "aplicar dos veces no cambia nada")


func test_modelos_livianos() -> void:
	for species: String in Vegetation.SPECIES:
		var m := Vegetation.model(species)
		ok(not m.is_empty(), species + " carga")
		if m.is_empty() or m["class"] != "arbol":
			continue
		var tris := func(mesh: Mesh) -> int: return mesh.get_faces().size() / 3
		ok(tris.call(m.lods[0]) < 7000 and tris.call(m.lods[1]) < 1500, "%s: %d / %d triángulos" % [species, tris.call(m.lods[0]), tris.call(m.lods[1])])
		ok(m.lods[2] != null and tris.call(m.lods[2]) == 4, species + " tiene silueta lejana")
		ok(not (m.shapes as Array).is_empty(), species + " choca")
		for mesh: Mesh in [m.lods[0], m.lods[1]]:
			for i in mesh.get_surface_count():
				ok(mesh.surface_get_material(i) is ShaderMaterial, "%s: material del juego en %s" % [species, mesh.surface_get_material(i).resource_name])
