extends "res://tests/test_case.gd"


func _datos() -> MundoData:
	var d := MundoData.new()
	d.zonas = PackedStringArray(["valle", "pantano_almas", "cumbres_eternas", "sumergido"])
	d.zona.resize(1024 * 1024)
	for i in 4:
		d.zona[(16 + (i >> 1) * 32) * 1024 + 16 + (i & 1) * 32] = i
	return d


func test_bordes_y_esquina() -> void:
	var d := _datos()
	for agua in [true, false]:
		var a := Sector._paleta_bioma(d, Mundo.centro(Vector2i.ZERO), agua)
		var b := Sector._paleta_bioma(d, Mundo.centro(Vector2i.RIGHT), agua)
		var c := Sector._paleta_bioma(d, Mundo.centro(Vector2i.DOWN), agua)
		var e := Sector._paleta_bioma(d, Mundo.centro(Vector2i.ONE), agua)
		for i in range(-128, 129, 8):
			eq(Sector._pesos_bioma(a, 128, i), Sector._pesos_bioma(b, -128, i), "Borde este")
			eq(Sector._pesos_bioma(a, i, 128), Sector._pesos_bioma(c, i, -128), "Borde sur")
		eq(Sector._pesos_bioma(a, 128, 128), Sector._pesos_bioma(e, -128, -128), "Diagonal")
		eq(Sector._pesos_bioma(a, 80, 80), a[4], "Interior intacto")
		if agua:
			eq(Sector._pesos_bioma(a, 128, 128), Color(0.25, 0.25, 0.25, 0.25), "Cuatro aguas")
			var peso := Sector._pesos_bioma(a, 104, 0).g
			ok(peso > 0 and peso < 0.5, "Transición gradual")


func test_capas_de_suelo() -> void:
	var t := TerrainData.new()
	var ids := PackedByteArray()
	var mix := PackedByteArray()
	mix.resize(16)
	for i in 16:
		ids.append(i << 4)
	Sector._controles(t, ids, mix, 4)
	eq(t.extra_controls.size(), 2, "Conservar las capas minoritarias")
	for i in 16:
		ok(i in t.layers or i in t.extra_layers, "Capa %d" % i)
	ids.fill(0)
	t = TerrainData.new()
	Sector._controles(t, ids, mix, 4)
	ok(t.extra_controls.is_empty(), "Sin coste extra en suelo uniforme")


func test_lamina() -> void:
	var d := _datos()
	d.agua.resize(1025 * 1025 * 2)
	d.agua.fill(20)
	var t := TerrainData.new()
	t.heights.resize(257 * 257)
	for blend in [true, false]:
		if not blend:
			d.zona.fill(0)
		var g := Sector._agua(d, t, Mundo.centro(Vector2i.ZERO), &"valle")
		var mesh := (g.get_node("Lamina") as MeshInstance3D).mesh as ArrayMesh
		eq(mesh.surface_get_name(0), "agua_biomas" if blend else "agua_rio", "Material de la lámina")
		if blend:
			var colors: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
			eq(colors.size(), 4096, "Un peso por vértice")
			ok(absf(colors[-1].g - 0.25) < 0.005, "Pesos de esquina cuantizados")
		g.free()


func test_arboles_en_celdas_parciales() -> void:
	var d := _datos()
	d.zona.fill(0)
	d.bosque.resize(2048 * 2048)
	d.bosque.fill(255)
	d.suelo.resize(d.bosque.size())
	d.mezcla.resize(d.bosque.size())
	var t := TerrainData.new()
	t.size = 257
	t.heights.resize(257 * 257)
	t.surface.resize(t.heights.size())
	t.grass.resize(t.heights.size())
	for suelo in [0, 32, 112]:
		d.suelo.fill(suelo)
		var veg := Sector._flora(d, t, Vector2i.ZERO, Mundo.centro(Vector2i.ZERO), RegionKit.new())
		var count := 0
		for species in Sector.FLORA[&"valle"].arbol:
			var trees: PackedFloat32Array = veg.instances.get(species, PackedFloat32Array())
			for i in range(0, trees.size(), 5):
				if trees[i] > 124 or trees[i + 2] > 124:
					count += 1
		eq(count > 0, suelo == 0, "Completar el bosque sin invadir caminos")
