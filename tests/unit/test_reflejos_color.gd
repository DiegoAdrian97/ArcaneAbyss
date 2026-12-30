extends "res://tests/test_case.gd"
## Reflejo plano, reflejos en pantalla, etalonaje, resplandor y sol.


func test_camara_espejada() -> void:
	var xf := Transform3D(Basis.from_euler(Vector3(-0.4, 1.1, 0.05)), Vector3(3, 7, -2))
	var m := ReflejoPlano.mirrored(xf, 2.0)
	ok(absf(m.basis.determinant() - 1.0) < 0.0001, "sigue siendo un giro: no da vuelta las caras")
	eq(m.origin, Vector3(3, -3, -2), "bajo la superficie, a la misma distancia")
	# Un punto del agua cae en la misma columna y en la fila opuesta: (u, 1 - v).
	for p: Vector3 in [Vector3(10, 2, -12), Vector3(-4, 2, -9), Vector3(3, 2, 5)]:
		var a := xf.affine_inverse() * p
		var b := m.affine_inverse() * p
		ok(a.is_equal_approx(Vector3(b.x, -b.y, b.z)), "%s se lee en su lugar" % p)
	# La copa de un árbol en la orilla se ve donde la vería un rayo reflejado.
	var top := Vector3(8, 9, -14)
	var seen := m.affine_inverse() * top
	var ghost := xf.affine_inverse() * Vector3(top.x, 2.0 * 2.0 - top.y, top.z)
	ok(ghost.is_equal_approx(Vector3(seen.x, -seen.y, seen.z)), "imagen reflejada")


func test_agua_fuera_del_espejo() -> void:
	for scene: String in ["valle", "marjal", "cordillera"]:
		var region := (load("res://scenes/regions/%s.tscn" % scene) as PackedScene).instantiate()
		var group := region.get_node(^"Agua")
		MaterialLibrary.apply(group)
		var waters := group.find_children("*", "MeshInstance3D", true, false).filter(func(n: Node) -> bool: return n.is_in_group(ReflejoPlano.GROUP))
		ok(not waters.is_empty(), scene + " tiene agua que refleja")
		ok(waters.all(func(w: MeshInstance3D) -> bool: return w.layers == ReflejoPlano.SIN_REFLEJO), "el espejo no se dibuja a sí mismo")
		region.free()


func test_calidades() -> void:
	for id: String in ["medio", "alto", "ultra"]:
		var p: Dictionary = GfxQuality.PRESETS[id]
		ok(p.ssr and p.reflejo > 0.0 and p.glow, id + " con todos los reflejos")
	for p: Dictionary in GfxQuality.PRESETS.values():
		ok(p.has("reflejo") and int(p.reflejo_cada) >= 1 and p.has("sol_blando"), "completa")


func test_etalonaje() -> void:
	for f in DirAccess.get_files_at("res://data/region_ambiente"):
		var id := StringName(f.get_basename())
		ok(Gradacion.LOOKS.has(id), String(id) + " tiene su color")
		for noche: float in [0.0, 1.0]:
			ok(Gradacion.color(Color.BLACK, id, noche).get_luminance() == 0.0, "el negro queda negro")
			ok(Gradacion.color(Color.WHITE, id, noche).is_equal_approx(Color.WHITE), "el blanco queda blanco")
			var last := -1.0
			for i in 33:
				var out := Gradacion.color(Color.WHITE * (i / 32.0), id, noche)
				ok(out.get_luminance() >= last, "%s: más luz nunca sale más oscura" % id)
				ok(absf(out.get_luminance() - i / 32.0) < 0.07, "no aclara ni oscurece la escena")
				last = out.get_luminance()
	var lut := Gradacion.tabla(&"valle", 0.0)
	ok(lut is ImageTexture3D and lut == Gradacion.tabla(&"valle", 0.05), "se arma una vez por escalón")
	ok(lut != Gradacion.tabla(&"valle", 1.0) and Gradacion.tabla(&"otra", 0.0) == null, "la noche es otra tabla")
