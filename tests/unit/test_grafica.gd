extends "res://tests/test_case.gd"
## Parte 1 (gráfica): orden del supervisor, adaptación bajo techo y materiales de llama y vidrio.

func _quality(preset: String) -> Node:
	var q: Node = (load("res://src/gfx/gfx_quality.gd") as GDScript).new()
	tree.root.add_child(q)
	_nodes.append(q)
	q.set_process(false)
	q.call(&"apply", preset)
	return q

func test_supervisor_order_and_recovery() -> void:
	var q := _quality("alto")
	var limit := 16.0
	var order: Array[String] = []
	var res_at := -1
	for i in 80:
		var before: Dictionary = (q.get(&"_values") as Dictionary).duplicate()
		var scale: float = q.get(&"scale")
		q.call(&"_judge", 20.0, limit)
		for key: String in before:
			if before[key] != q.call(&"get_value", key):
				order.append(key)
		if res_at < 0 and float(q.get(&"scale")) < scale:
			res_at = order.size()
	eq(",".join(order.slice(0, 5)), "particulas,sombra_tam,sombra_dist,vol_tam,lod", "orden pedido")
	eq(order.back(), "volumetrica", "la luz volumétrica es lo último que se apaga")
	eq(res_at, 5, "la resolución recién después")
	eq(snappedf(q.get(&"scale"), 0.01), 0.6, "llega al mínimo")
	ok(order.size() > 6, "sigue con la lista vieja")
	var back: Array[String] = []
	var res_back := -1
	for i in 400:
		var before: Dictionary = (q.get(&"_values") as Dictionary).duplicate()
		var scale: float = q.get(&"scale")
		q.call(&"_judge", 8.0, limit)
		for key: String in before:
			if before[key] != q.call(&"get_value", key):
				back.append(key)
		if res_back < 0 and float(q.get(&"scale")) > scale:
			res_back = back.size()
	order.reverse()
	eq(",".join(back), ",".join(order), "recupera en orden inverso")
	eq(res_back, order.size() - 5, "la resolución vuelve antes que lo primero sacado")
	eq(float(q.call(&"get_value", "sombra_dist")), 70.0, "vuelve al valor real")

func test_eye_adapts_slower_leaving() -> void:
	var a := Atmosphere.adapt_step(0.0, 1.0, 0.5)
	eq(snappedf(a, 0.01), 0.6, "entrando se abre rápido")
	eq(snappedf(Atmosphere.adapt_step(1.0, 0.0, 0.5), 0.01), 0.83, "saliendo tarda: deslumbre")

func test_flame_and_glass_materials() -> void:
	for n: StringName in [&"llama", &"vela", &"emisivo_fuego"]:
		var m := MaterialLibrary.get_material(n) as ShaderMaterial
		ok(m != null and m.shader.resource_path.ends_with("llama.gdshader"), "llama " + n)
		ok(not m.shader.get_shader_uniform_list().is_empty(), "compila " + n)
	var glass := MaterialLibrary.get_material(&"cristal") as ShaderMaterial
	eq(float(glass.get_shader_parameter(&"energia")), 1.6, "vidrio a la mitad")

func test_region_identity() -> void:
	for id: String in ["valle", "ciudad", "marjal", "cordillera", "abismo"]:
		var r := load("res://data/region_ambiente/%s.tres" % id) as RegionAmbience
		ok(r.contraste >= 1.0 and r.contraste <= 1.04, "contraste " + id)
		ok(r.saturacion >= 0.95 and r.saturacion <= 1.02, "saturación " + id)
