extends "res://tests/test_case.gd"
## Trim sheet, fachadas por procedimiento, cuantización y reservas de nodos.

func test_adornos() -> void:
	var trims := MaterialLibrary.get_material(&"molduras")
	ok(trims is ShaderMaterial, "la trim sheet es un material del juego")
	for modelo in Fachadas.MODELOS:
		var shapes := {}
		for v in Fachadas.VARIANTES:
			var m := Fachadas.malla(modelo, v)
			eq(m.get_surface_count(), 1, "%s %d: un dibujo" % [modelo, v])
			ok(m.surface_get_material(0) == trims, "con la textura compartida")
			shapes[m.get_faces().size()] = true
		ok(shapes.size() >= 2, modelo + " tiene fachadas distintas")


func test_fachadas_puestas_y_fijas() -> void:
	var ids := []
	for pass_ in 2:
		var region := (load("res://scenes/regions/ciudad.tscn") as PackedScene).instantiate() as Region
		tree.root.add_child(region)
		await tree.process_frame
		var worn := region.find_children("Adorno", "MeshInstance3D", true, false)
		ok(worn.size() > 100, "%d edificios vestidos" % worn.size())
		eq(Fachadas.vestir(region), 0, "una sola vez")
		ids.append(worn.map(func(a: MeshInstance3D) -> String: return a.mesh.resource_name))
		region.free()
	eq(ids[0], ids[1], "la misma casa, siempre igual")


func test_mallas_cuantizadas() -> void:
	for id: String in ["valle", "ciudad", "marjal", "cordillera"]:
		var d := load("res://assets/regions/%s/altura.res" % id) as TerrainData
		eq(d.meshes.size(), int((d.size - 1) / 32) ** 2, "el LOD de media distancia por pedazo: el de cerca se arma al llegar")
		var flat := true
		for m in d.meshes:
			flat = flat and (m.surface_get_format(0) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES) != 0
		ok(flat, id + " cuantizado")
		# La cuantización no corre el suelo.
		var mesh: ArrayMesh = d.meshes[0]
		var worst := 0.0
		for v: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].slice(0, 17 * 17):
			var half := (d.size - 1) * 0.5
			worst = maxf(worst, absf(d.height_at(v.x + 16.0 - half, v.z + 16.0 - half) - v.y))
		ok(worst < 0.01, "%s: se corre %.4f m" % [id, worst])


func test_escombros_se_reusan() -> void:
	var holder := Node3D.new()
	tree.root.add_child(holder)
	var mesh := Rotos.trozos(&"piedra")[0][0] as Mesh
	var drop := func() -> void: Rotos.pedazo(holder, mesh, null, null, Vector3.ONE, Basis(), 0.1, 0.0, Vector3.UP)
	drop.call()
	var first := holder.get_child(0) as EnemyFx.Chunk
	first.life = 0.0
	first._process(0.1)
	ok(not first.visible and not first.is_in_group(&"escombros"), "guardado")
	drop.call()
	ok(holder.get_child_count() == 1 and first.visible and first.life > 2.0, "sale el mismo nodo")
	holder.free()
