extends "res://tests/test_case.gd"

func _woods() -> Vegetation:
	var v := Vegetation.new()
	v.data = VegData.new()
	v.data.instances["arbol_bosque_a"] = PackedFloat32Array([2,0,3,0,1, 5,0,3,1,1])
	v.build()
	tree.root.add_child(v)
	_nodes.append(v)
	return v

func test_sin_placa_queda_la_malla() -> void:
	var source: Mesh = Vegetation.model("arbol_bosque_a").lods[1]
	TreeImpostor.request("arbol_bosque_a", source)
	ok(not TreeImpostor.supported() and TreeImpostor.mesh_of("arbol_bosque_a") == null, "headless no hornea")
	var far: MultiMeshInstance3D = _woods()._forest[0][3]
	ok(far.multimesh.mesh == Vegetation.model("arbol_bosque_a").shadow and not far.has_meta(&"impostor"), "sigue la silueta de hoy")

func test_el_atlas_usa_la_textura_y_tinte_de_la_malla() -> void:
	var source: Mesh = Vegetation.model("arbol_bosque_a").lods[1]
	for i in source.get_surface_count():
		var near := source.surface_get_material(i) as ShaderMaterial
		var bake := TreeImpostor.bake_material(near)
		ok(bake.get_shader_parameter(&"tex") == near.get_shader_parameter(&"albedo_tex") and bake.get_shader_parameter(&"tex") != null, "misma textura")
	eq(TreeImpostor.key(source), TreeImpostor.key(source), "clave estable")
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.5, 0.25, 0.1, 1.0))
	var mean := TreeImpostor.mean_albedo(img)
	ok(absf(mean.r - Color(0.5, 0.25, 0.1).srgb_to_linear().r) < 0.01, "media en lineal")
	img.fill(Color(1, 1, 1, 0))
	eq(TreeImpostor.mean_albedo(img).a, 0.0, "atlas vacío se descarta")

func test_cambio_sin_huecos_y_tala() -> void:
	var source: Mesh = Vegetation.model("arbol_bosque_a").lods[1]
	var card := TreeImpostor.register("arbol_bosque_a", ImageTexture.create_from_image(Image.create_empty(8, 4, false, Image.FORMAT_RGBA8)), TreeImpostor.info(source))
	var v := _woods()
	var group: Array = v._forest[0]
	var far: MultiMeshInstance3D = group[3]
	ok(far.multimesh.mesh == card and far.multimesh != group[0][2].multimesh, "cartel puesto, sombra aparte")
	eq(far.multimesh.instance_count, 2, "misma población")
	var mid: MultiMeshInstance3D = group[0][1]
	ok(far.visibility_range_begin < 90.0, "entra antes: %.1f" % far.visibility_range_begin)
	ok(mid.visibility_range_end - mid.visibility_range_end_margin >= far.visibility_range_begin + far.visibility_range_begin_margin - 0.01
		and mid.visibility_range_begin < mid.visibility_range_end, "relevo solapado")
	var felled: Dictionary = v._trees.values()[0][0]
	ok(felled.slots.any(func(s: Array) -> bool: return s[0] == far.multimesh), "talar alcanza al cartel")
	v.use_impostors(false)
	ok(far.multimesh == group[0][2].multimesh, "medidor vuelve a la malla")
	TreeImpostor._done.erase("arbol_bosque_a")

func test_precarga_de_combate() -> void:
	var holder := Node3D.new()
	tree.root.add_child(holder)
	_nodes.append(holder)
	VfxLib.warmup_combat(holder)
	ok(holder.get_child_count() > 30, "dibuja de todo: %d" % holder.get_child_count())
	ok((VfxLib._cache[VfxLib.SFX] as Array).size() > 100, "sonidos retenidos")
