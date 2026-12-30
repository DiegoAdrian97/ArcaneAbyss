extends "res://tests/test_case.gd"
## Draw call batching: bloques lejanos de terreno y de árboles, y piezas chicas fundidas.

const Fusion := preload("res://src/world/lod/fusion.gd")
const Batcher := preload("res://src/world/build/batcher.gd")
const REGIONS := ["valle", "ciudad", "marjal", "cordillera", "abismo"]


## A cualquier distancia, cada metro de suelo lo dibuja una sola malla.
func test_terreno_sin_huecos_ni_doble() -> void:
	for id: String in ["valle", "marjal"]:
		var region := (load("res://scenes/regions/%s.tscn" % id) as PackedScene).instantiate()
		var land := region.get_node(^"Terrain") as Terrain
		land.build()
		var parts := land.find_children("*", "MeshInstance3D", false, false)
		var half := (land.data.size - 1) * 0.5
		var most := 0
		for eye: Vector3 in [Vector3.ZERO, Vector3(-half, 20, -half), Vector3(137, 5, -61), Vector3(half * 0.6, 40, half)]:
			var shown := parts.filter(func(m: MeshInstance3D) -> bool: return _shown(m, eye))
			most = maxi(most, shown.size())
			var bad := 0
			for x in range(-half + 16, half, 32):
				for z in range(-half + 16, half, 32):
					var over := shown.filter(func(m: MeshInstance3D) -> bool:
						var b := m.transform * m.get_aabb()
						return x > b.position.x and x < b.end.x and z > b.position.z and z < b.end.z)
					bad += int(over.size() != 1)
			eq(bad, 0, "%s: suelo tapado una vez desde %s" % [id, eye])
		var chunks: int = ((land.data.size - 1) / Terrain.CHUNK) ** 2
		ok(most * 2 < chunks, "%s: %d dibujos de %d" % [id, most, chunks])
		region.free()


func _shown(g: GeometryInstance3D, eye: Vector3) -> bool:
	var d := eye.distance_to((g.transform * (g.custom_aabb if g.custom_aabb != AABB() else g.get_aabb())).get_center())
	if d < g.visibility_range_begin or g.visibility_range_end > 0.0 and d >= g.visibility_range_end:
		return false
	if g.visibility_parent.is_empty():
		return true
	var up := g.get_node(g.visibility_parent) as GeometryInstance3D
	return eye.distance_to((up.transform * (up.custom_aabb if up.custom_aabb != AABB() else up.get_aabb())).get_center()) < up.visibility_range_begin


## El bloque lejano tiene los mismos árboles, entra cuando sus celdas ya son siluetas y también se tala.
func test_bloque_de_arboles() -> void:
	var v := Vegetation.new()
	v.data = VegData.new()
	v.data.instances["arbol_bosque_a"] = PackedFloat32Array([2,0,3,0,1, 34,0,3,0,1, 50,0,3,0,1, 60,0,70,0,1])
	v.build()
	v._detail()
	eq(v._blocks.size(), 1, "un bloque")
	var block: MultiMeshInstance3D = v._blocks[0][0]
	eq(block.multimesh.instance_count, 4, "todos los árboles")
	for cell: MultiMeshInstance3D in v._blocks[0][1]:
		ok(cell.get_node(cell.visibility_parent) == block, "la celda cuelga del bloque")
		ok(block.visibility_range_begin >= cell.visibility_range_begin + float(v._blocks[0][2]) - 0.01, "no tapa árboles cercanos")
	for step in range(0, 380):
		var eye := Vector3(step, 0, step * 0.3)
		var seen := 0
		for d in v._distant:
			seen += d.multimesh.instance_count if _shown(d, eye) else 0
		ok(seen <= 4, "sin árboles dobles")
	for cell: Vector2i in v._trees:
		for t: Dictionary in v._trees[cell]:
			var hits := (t.slots as Array).filter(func(s: Array) -> bool: return s[0] == block.multimesh)
			eq(hits.size(), 1, "se tala también de lejos")
			ok(((hits[0][2] as Transform3D).origin + block.position).is_equal_approx(t.xf.origin), "en su lugar")
			var row: int = int(hits[0][1]) * 12 # sin placa el MultiMesh no devuelve lo que guarda
			var sent: PackedFloat32Array = block.get_meta(&"datos")[1]
			ok(Vector3(sent[row + 3], sent[row + 7], sent[row + 11]).is_equal_approx(hits[0][2].origin), "su índice")
	v.free()


## Si esto falla cambió una escena: correr tools/mundo/fundir.gd.
func test_fusion_al_dia() -> void:
	for id: String in REGIONS:
		var region := (load("res://scenes/regions/%s.tscn" % id) as PackedScene).instantiate() as Region
		tree.root.add_child(region)
		await tree.process_frame
		await tree.process_frame
		load("res://src/world/build/interiores.gd").furnish(region)
		for poi: Node in region.get_children():
			if not poi is Node3D or not ResourceLoader.exists(Fusion.path(region.region_id, poi)):
				continue
			var cells: Array = (load(Fusion.path(region.region_id, poi)) as FusionData).celdas
			var pieces := 0
			for c: Dictionary in cells:
				pieces += c.piezas.size()
			var before := _box(poi, cells)
			var bodies := poi.find_children("*", "CollisionObject3D", true, false).size()
			eq(Fusion.put(region.region_id, poi), pieces, "%s/%s al día" % [id, poi.name])
			eq(poi.find_children("*", "CollisionObject3D", true, false).size(), bodies, "conserva colisiones")
			var after := AABB()
			var ones := poi.find_children("Fundido*", "MeshInstance3D", false, false)
			for k in ones.size():
				var own: AABB = ones[k].transform * ones[k].get_aabb()
				after = own if k == 0 else after.merge(own)
			ok(before.grow(0.05).encloses(after) and after.grow(0.05).encloses(before), "%s: ocupa lo mismo" % poi.name)
			eq(Fusion.put(region.region_id, poi), 0, "una sola vez")
		region.free()


func _box(poi: Node3D, cells: Array) -> AABB:
	var out := AABB()
	var first := true
	for c: Dictionary in cells:
		for i: int in c.piezas.size():
			var mesh := (poi.get_node(c.piezas[i]) as MeshInstance3D).mesh
			for s in mesh.get_surface_count():
				for v: Vector3 in (c.poses[i] as Transform3D) * (mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
					out = AABB(v, Vector3.ZERO) if first else out.expand(v)
					first = false
	return out


## Una pieza movida o cambiada deja su celda como estaba.
func test_fusion_vieja_no_se_usa() -> void:
	var poi := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.name = "Tabla"
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, BoxMesh.new().get_mesh_arrays())
	mi.mesh = mesh
	poi.add_child(mi)
	var cell := {"malla": mesh, "en": Vector3.ZERO, "alcance": 0.0, "piezas": [NodePath("Tabla")], "vertices": [24],
		"poses": [Transform3D(Basis(), Vector3.RIGHT)], "materiales": [["atlas"]]}
	eq(Fusion._put_cell(poi, cell), 0, "corrida")
	ok(mi.mesh == mesh, "se sigue dibujando")
	cell.poses = [Transform3D()]
	eq(Fusion._put_cell(poi, cell), 1, "en su lugar")
	ok(mi.mesh == null and poi.get_child_count() == 2, "la dibuja la fundida")
	poi.free()


func test_telas_de_colores_un_material() -> void:
	var a := StandardMaterial3D.new()
	a.albedo_color = Color.RED
	var b := a.duplicate() as StandardMaterial3D
	b.albedo_color = Color.BLUE
	ok(Fusion.tinted(a) == Fusion.tinted(b), "mismo material")
	b.roughness = 0.2
	ok(Fusion.tinted(a) != Fusion.tinted(b), "otra rugosidad, otro material")
