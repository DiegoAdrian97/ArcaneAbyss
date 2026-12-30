extends "res://tests/test_case.gd"

const Batcher := preload("res://src/world/build/batcher.gd")


func test_lote_editable() -> void:
	var house := Node3D.new()
	var hub := Node3D.new()
	house.add_child(hub)
	var pieces: Array[Node3D] = []
	var hidden: Array[MeshInstance3D] = []
	var mesh := BoxMesh.new()
	for i in 4:
		var piece := Node3D.new()
		house.add_child(piece)
		piece.position.x = i
		pieces.append(piece)
		piece.add_child(StaticBody3D.new())
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		if i == 3:
			mi.lod_bias = 2.0
		piece.add_child(mi)
	ok(Batcher.rebuild(hub, pieces, hidden) == 3, "separa LOD distintos")
	ok(hub.get_child_count() == 1 and hidden.size() == 3, "lote unico")
	ok(pieces[0].get_child(0) is StaticBody3D, "conserva fisica")
	pieces.pop_front()
	ok(Batcher.rebuild(hub, pieces, hidden) == 0, "desarma al editar")
	ok(hub.get_child_count() == 0 and pieces[0].get_child(1).visible, "restaura originales")
	house.free()


func test_anillos() -> void:
	var fx := AmbienteFx.new()
	tree.root.add_child(fx)
	for i in 8:
		fx.splash(Vector3(i, 0, 0))
	ok(fx._rings.multimesh.visible_instance_count == 6, "reutiliza seis anillos")
	fx._update_rings(0.5)
	fx.splash(Vector3.ZERO)
	fx._update_rings(0.2)
	ok(fx._rings.multimesh.visible_instance_count == 1, "respeta la edad del nuevo anillo")
	fx.free()


func test_mapas() -> void:
	for name in ["cristal", "lava", "bicho", "ave"]:
		var mat := MaterialLibrary.shader_material(name)
		for key in ["normal_tex", "orm_tex"]:
			ok(mat.get_shader_parameter(key) is Texture2D, name + " " + key)
	ok(MaterialLibrary.shader_material("pasto").get_shader_parameter("detalle_tex") is Texture2D, "pasto")
	for path in ["models/caras/pelo_atlas", "models/caras/pestanas_atlas", "textures/nat/pasto"]:
		var tex := load("res://assets/" + path + "_detalle.png") as Texture2D
		ok(tex != null and tex.get_width() > 0, path)


func test_barriles_del_kit() -> void:
	var house := Node3D.new()
	var hub := Node3D.new()
	house.add_child(hub)
	var pieces: Array[Node3D] = []
	var hidden: Array[MeshInstance3D] = []
	var scenes := {}
	for i in 3:
		var barrel := Props.model("barril", Vector3.ONE, Color.WHITE, scenes)
		house.add_child(barrel)
		barrel.position.x = i
		pieces.append(barrel)
	ok(Batcher.rebuild(hub, pieces, hidden) >= 3, "agrupa modelos GLB reales")
	for piece in pieces:
		ok(not piece.find_children("*", "CollisionShape3D", true, false).is_empty(), "conserva la colision importada")
	house.free()
