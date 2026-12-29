extends "res://tests/test_case.gd"
## Casas en las que se entra, lotes de piezas repetidas y comparación de mediciones.

const Interiores := preload("res://src/world/build/interiores.gd")
const Batcher := preload("res://src/world/build/batcher.gd")


func _region(id: String) -> Node3D:
	var r := (load("res://scenes/regions/%s.tscn" % id) as PackedScene).instantiate() as Node3D
	_nodes.append(r)
	return r


func _meshes(n: Node) -> int:
	return n.find_children("*", "MeshInstance3D", true, false).size()


func _shapes(n: Node) -> int:
	return n.find_children("*", "CollisionShape3D", true, false).size()


func test_hay_doce_casas_para_entrar_con_puerta_que_anda() -> void:
	var valle := _region("valle")
	var made := Interiores.furnish(valle)
	ok(made >= 12, "casas del valle: %d" % made)
	var doors := valle.find_children("Puerta", "Area3D", true, false)
	ok(doors.size() >= made - 1, "puertas: %d de %d" % [doors.size(), made])
	eq(Interiores.furnish(valle), 0, "no amuebla dos veces")
	var house := doors[0].get_parent() as Node3D
	tree.root.add_child(valle)
	var door := doors[0] as Interactable
	var leaf := door.get(&"leaf") as Node3D
	var shut := leaf.rotation.y
	ok(not door.call(&"is_open") and door.prompt == "Abrir puerta", "arranca cerrada")
	door.interact(null)
	ok(door.call(&"is_open") and door.prompt == "Cerrar puerta", "se abre")
	ok(GameSession.world.opened.get(door.uid, false) == true, "queda guardada abierta")
	door.interact(null)
	ok(not door.call(&"is_open"), "se cierra")
	ok(is_equal_approx(shut, door.get(&"closed")), "vuelve a su marco")
	ok(house.has_meta(&"interior"), "amueblada")


func test_los_muebles_no_tapan_la_entrada() -> void:
	var valle := _region("valle")
	Interiores.furnish(valle)
	for root: Node in valle.find_children("Interior", "Node3D", true, false):
		var house := root.get_parent() as Node3D
		var leaf := house.find_child("puerta", true, false) as MeshInstance3D
		var at := Transform3D.IDENTITY
		var n: Node3D = leaf
		while n != house:
			at = n.transform * at
			n = n.get_parent() as Node3D
		var mouth := at * leaf.mesh.get_aabb().get_center()
		var way := Rect2(mouth.x - 0.4, mouth.z + 0.2, 0.8, 1.6)
		for item: Node in root.get_children():
			for m: MeshInstance3D in item.find_children("*", "MeshInstance3D", true, false):
				if m.find_children("*", "CollisionShape3D", true, false).is_empty():
					continue
				var xf := Transform3D.IDENTITY
				var u: Node3D = m
				while u != root:
					xf = u.transform * xf
					u = u.get_parent() as Node3D
				var box := xf * m.mesh.get_aabb()
				ok(not way.intersects(Rect2(box.position.x, box.position.z, box.size.x, box.size.z)),
					"%s tapa la puerta de %s" % [item.name, house.name])


func test_las_piezas_repetidas_van_en_lotes() -> void:
	for id: String in ["valle", "ciudad"]:
		var region := _region(id)
		Interiores.furnish(region)
		var before := _meshes(region)
		var shapes := _shapes(region)
		var hidden := region.find_children("*", "OccluderInstance3D", true, false).size()
		var moved := 0
		for poi: Node3D in Continent._places(region):
			moved += Batcher.batch(poi)
		var after := _meshes(region)
		var batches := region.find_children("*", "MultiMeshInstance3D", true, false)
		var copies := 0
		for b: MultiMeshInstance3D in batches:
			copies += b.multimesh.instance_count
		print("    %s: MeshInstance3D %d -> %d, lotes %d" % [id, before, after, batches.size()])
		eq(before - after, moved, id + ": ningún nodo de más")
		eq(copies, moved, id + ": ninguna copia perdida")
		ok(after < before * 0.7, "%s: %d -> %d" % [id, before, after])
		eq(_shapes(region), shapes, id + ": colisiones")
		eq(region.find_children("*", "OccluderInstance3D", true, false).size(), hidden, id + ": oclusión")


func _informe(version: String, fps: float, vram: int, ram: String) -> String:
	return "Arcane: Abyss %s · Godot 4.8\n\n== alto (sin tope)\nplaza              %5.1f fps · peor 1%%   40.0 · GPU 10.0 ms · VRAM %d MB%s · mínimo 30.0 fps\nFIN\n" % [version, fps, vram, ram]


func test_la_medicion_compara_contra_la_version_anterior() -> void:
	var dir := "user://test/medir"
	DirAccess.make_dir_recursive_absolute(dir)
	for old in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(old))
	for v: String in ["0.9.0", "0.10.2", "0.11.0"]:
		var f := FileAccess.open(dir.path_join("r_%s.txt" % v), FileAccess.WRITE)
		f.store_string(_informe(v, 60.0, 2000, ""))
		f.close()
	eq(Medidor.anterior(dir, "0.11.0").get_file(), "r_0.10.2.txt", "la versión anterior, no la propia ni una más vieja")
	eq(Medidor.anterior(dir, "0.9.0"), "", "sin anterior")
	var table := Medidor.comparar(_informe("0.10.2", 60.0, 2000, ""), _informe("0.11.0", 50.0, 2040, " · RAM usada 5000 MB"))
	eq(table.size(), 2, "una fila")
	ok("alto / plaza" in table[1] and "60 → 50 BAJÓ" in table[1] and "40 → 40 igual" in table[1], table[1])
	ok("2000 → 2040 igual" in table[1] and "- → 5000 s/d" in table[1], table[1])
	eq(Medidor.marca(100.0, 106.0), "SUBIÓ", "umbral")
	eq(Medidor.marca(100.0, 104.0), "igual", "bajo el umbral")
	ok(Medidor.leer("\n".join(table)).is_empty(), "la tabla no se lee como filas")


func test_las_zonas_medidas_son_de_regiones_que_existen() -> void:
	for id: String in Medidor.ZONAS:
		ok(Database.get_def(&"region", StringName(id)) != null, id)
