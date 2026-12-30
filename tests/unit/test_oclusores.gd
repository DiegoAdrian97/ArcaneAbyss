extends "res://tests/test_case.gd"
## Occlusion culling: las casas tapan lo de atrás, y las tapas nunca se salen del modelo.

func test_tabla() -> void:
	for modelo: String in ["env/aldea/casa_a", "env/aldea/casa_b", "env/aldea/casa_c", "env/aldea/pieza_pared_piedra", "env/objetos/isla_roca_20"]:
		var ruta := "res://assets/models/%s.glb" % modelo
		var lista := Oclusores.formas(ruta)
		ok(not lista.is_empty(), modelo + " tapa")
		var nodo := (load(ruta) as PackedScene).instantiate() as Node3D
		tree.root.add_child(nodo)
		_nodes.append(nodo)
		var caja := AABB()
		for mi: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false) + ([nodo] if nodo is MeshInstance3D else []):
			var b := mi.global_transform * mi.get_aabb()
			caja = b if caja.size == Vector3.ZERO else caja.merge(b)
		for f: Array in lista:
			for v: Vector3 in f[0]:
				ok(caja.grow(0.01).has_point(v), "%s: la tapa queda adentro" % modelo)
	ok(Oclusores.formas("res://assets/models/env/aldea/barril.glb").is_empty(), "un barril no tapa")


func test_vestir_un_lugar() -> void:
	var poi := (load("res://scenes/poi/rescoldo.tscn") as PackedScene).instantiate() as Node3D
	tree.root.add_child(poi)
	_nodes.append(poi)
	var n := Oclusores.vestir(poi)
	ok(n >= 6, "casas de Rescoldo que tapan: %d" % n)
	ok(poi.get_node(Oclusores.NOMBRE) is OccluderInstance3D, "un solo oclusor para todo el lugar")
	eq(Oclusores.vestir(poi), 0, "no se repite")


func test_ciudad_queda_como_esta() -> void:
	var poi := (load("res://scenes/poi/murallas_agujas.tscn") as PackedScene).instantiate() as Node3D
	tree.root.add_child(poi)
	_nodes.append(poi)
	eq(Oclusores.vestir(poi), 0, "ya trae sus tapas")


func test_casa_del_jugador() -> void:
	var def := load("res://data/piece/pared_piedra.tres") as BuildPieceDefinition
	var casa := Node3D.new()
	tree.root.add_child(casa)
	_nodes.append(casa)
	var pared := PlayerHouse.visual(def)
	pared.position.x = 4.0
	casa.add_child(pared)
	eq(Oclusores.vestir(casa), 1, "la pared tapa")
	var o := (casa.get_node(Oclusores.NOMBRE) as OccluderInstance3D).occluder as ArrayOccluder3D
	ok(absf(o.vertices[0].x - 4.0) < 1.01, "en su lugar")
