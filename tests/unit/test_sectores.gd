extends "res://tests/test_case.gd"
## Lo lejano sale de la memoria y lo que viene se pide antes de llegar.

const Purga := preload("res://src/world/lod/purga.gd")
const Hlod := preload("res://src/world/lod/hlod.gd")
const Batcher := preload("res://src/world/build/batcher.gd")
const Atlas := preload("res://src/world/lod/atlas.gd")


func test_terreno_por_sectores() -> void:
	var land := Terrain.new()
	land.data = load("res://assets/regions/marjal/altura.res")
	land.set_process(false)
	tree.root.add_child(land)
	var n := (land.data.size - 1) / Terrain.CHUNK
	eq(land.data.meshes.size(), n * n, "una sola malla por sector en el archivo")
	eq(land._fine.size(), 0, "nada de cerca antes de empezar")
	var settle := func(at: Vector3, next: Vector3) -> void:
		for i in 60:
			land.refine(at, next)
			if land._task < 0:
				break
			land._serve()
	settle.call(Vector3.ZERO, Vector3.ZERO)
	var near := land._fine.size()
	ok(near > 20 and near < n * n * 0.6, "solo el anillo: %d de %d" % [near, n * n])
	for i in land._coarse.size():
		var centre: float = land._centre(i).length()
		ok(land._fine.has(i) or centre >= Terrain.FINE_IN, "sin huecos cerca")
		eq(land._coarse[i].visibility_range_begin, Terrain.NEAR if land._fine.has(i) else 0.0, "el de media distancia cubre lo que falta")
	settle.call(Vector3(200, 0, 200), Vector3(200, 0, 200))
	ok(not land._fine.has(0) and land._fine.size() < near + 10, "lo de atrás se suelta")
	var before := land._fine.size()
	settle.call(Vector3(200, 0, 200), Vector3(40, 0, 200))
	ok(land._fine.size() > before, "volando se arma el camino")
	land.free()


func test_purga() -> void:
	var gone := BoxMesh.new()
	var kept := BoxMesh.new()
	var a := ArrayMesh.new()
	var b := ArrayMesh.new()
	Hlod._simple[[gone, ["x"]]] = [1, 2, 3]
	Hlod._simple[[kept, ["x"]]] = [4, 5, 6]
	Batcher._baked[[kept, null]] = a
	Batcher._baked[[gone, null]] = b
	Atlas._made[gone] = gone
	Atlas._made[kept] = b
	TreeImpostor._done["prueba_a"] = ArrayMesh.new()
	TreeImpostor._done["prueba_b"] = b
	TreeImpostor._done["prueba_c"] = null
	var weak: WeakRef = weakref(gone)
	gone = null
	ok(Purga.run() >= 4, "suelta lo que nadie usa")
	ok(weak.get_ref() == null, "y se libera")
	eq(Hlod._simple.get([kept, ["x"]]), [4, 5, 6], "lo que se usa queda igual")
	eq(Batcher._baked.get([kept, null]), a, "lote")
	eq(Atlas._made.get(kept), b, "atlas")
	eq(TreeImpostor._done.get("prueba_b"), b, "cartel en uso")
	ok(not TreeImpostor._done.has("prueba_a") and TreeImpostor._done.has("prueba_c"), "cartel suelto se va; el que no salió se recuerda")
	for s: String in ["prueba_b", "prueba_c"]:
		TreeImpostor._done.erase(s)
	Hlod._simple.erase([kept, ["x"]])
	Batcher._baked.erase([kept, null])
	Atlas._made.erase(kept)


func test_adelantarse_en_vuelo() -> void:
	var defs := Continent.built()
	var valle := Database.get_def(&"region", &"valle") as RegionDefinition
	var ciudad := Database.get_def(&"region", &"ciudad") as RegionDefinition
	var way := (ciudad.origin - valle.origin).normalized()
	var at := valle.origin - way * 150.0
	eq(Continent.plan(defs, [&"valle"], &"valle", at, 240.0)[0], &"", "a pie, todavía no")
	eq(Continent.plan(defs, [&"valle"], &"valle", at, 240.0, at + way * 260.0)[0], &"ciudad", "volando hacia allá, sí")
	var body := CharacterBody3D.new()
	tree.root.add_child(body)
	body.velocity = Vector3(30, -9, 0)
	ok(Continent.ahead(body).is_equal_approx(Vector3(30, 0, 0) * Continent.LOOK_AHEAD), "sin contar la caída")
	body.free()
