extends "res://tests/test_case.gd"
## Cuerpos nuevos (tools/arte/criaturas): el juego los carga, no los vuelve a vestir y la élite suma sus piezas.

const PILOTO: Array[StringName] = [&"fiera_monte", &"toro_ceniza", &"bandolero", &"bandolera", &"bruto_camino", &"guardia_orden", &"alabardero_laton", &"bobinador", &"saboteador_faro", &"guardian", &"guardian_hielo", &"acechador", &"acechador_pantano", &"esbirro_oseo", &"esbirro_oseo_vacio", &"hechicero", &"hechicero_hielo", &"hechicero_pantano", &"hechicero_vacio", &"invocador", &"invocador_hielo", &"invocador_pantano", &"invocador_vacio", &"acechador_hielo", &"acechador_vacio", &"acechador_colmillo", &"esbirro_oseo_hielo", &"esbirro_oseo_pantano", &"guardian_pantano", &"guardian_vacio", &"guardian_musgo", &"guardian_primero", &"espectro", &"espectro_hielo", &"espectro_pantano", &"espectro_vacio", &"espectro_nocturno", &"espectro_campanero", &"adepto_circulo"]
const Regalia := preload("res://src/enemies/regalia.gd")

func _shown(model: Node3D) -> Array[String]:
	var out: Array[String] = []
	for m in EnemyFx.meshes(model):
		if m.visible:
			out.append(String(m.name))
	out.sort()
	return out

func test_cuerpo_y_elite() -> void:
	for id in PILOTO:
		var d := Database.get_def(&"enemy", id) as EnemyDefinition
		var model := EnemyFactory._model(d, 1.85)
		ok(model.has_meta(&"cuerpo_nuevo"), id + " usa el cuerpo nuevo")
		ok(not model.find_child("Insignias", true, false), id + " sin adornos viejos")
		var player := model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		for clip: StringName in [&"idle", &"walk", &"run", &"attack_a", &"attack_b", &"hit", &"death", &"spawn", &"taunt"]:
			ok(player.has_animation(clip), "%s anima %s" % [id, clip])
		var sk := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		ok(sk.find_bone("hips") >= 0 and sk.find_bone("head") >= 0, id + " huesos principales")
		for marker in ["centro", "boca_conjuro", "mano_der", "mano_izq"]:
			ok(model.find_child(marker, true, false) != null, "%s tiene %s" % [id, marker])
		var plain := _shown(model)
		ok("elite" not in plain, id + " común sin piezas de élite")
		var size := model.scale.x
		Regalia.promote(model, d)
		Regalia.promote(model, d)
		ok("elite" in _shown(model), id + " élite con piezas propias")
		eq(model.scale.x, size * Regalia.ELITE_SCALE, id + " élite más grande, una sola vez")
		model.free()

func test_variante_cambia_forma() -> void:
	for pair: Array in [[&"guardian", &"guardian_hielo", "hielo"], [&"acechador", &"acechador_pantano", "pantano"], [&"esbirro_oseo", &"esbirro_oseo_vacio", "vacio"], [&"hechicero", &"hechicero_vacio", "vacio"], [&"hechicero", &"hechicero_hielo", "hielo"], [&"invocador", &"invocador_vacio", "vacio"], [&"invocador", &"invocador_pantano", "pantano"], [&"acechador", &"acechador_hielo", "hielo"], [&"acechador", &"acechador_vacio", "vacio"], [&"acechador", &"acechador_colmillo", "colmillo"], [&"esbirro_oseo", &"esbirro_oseo_hielo", "hielo"], [&"esbirro_oseo", &"esbirro_oseo_pantano", "pantano"], [&"guardian", &"guardian_pantano", "pantano"], [&"guardian", &"guardian_vacio", "vacio"], [&"guardian", &"guardian_musgo", "musgo"], [&"guardian", &"guardian_primero", "primero"], [&"espectro", &"espectro_hielo", "hielo"], [&"espectro", &"espectro_pantano", "pantano"], [&"espectro", &"espectro_vacio", "vacio"], [&"espectro", &"espectro_nocturno", "nocturno"], [&"espectro", &"espectro_campanero", "campanero"]]:
		var base := EnemyFactory._model(Database.get_def(&"enemy", pair[0]) as EnemyDefinition, 1.85)
		var variant := EnemyFactory._model(Database.get_def(&"enemy", pair[1]) as EnemyDefinition, 1.85)
		ok(pair[2] not in _shown(base) and pair[2] in _shown(variant), "%s suma piezas" % pair[1])
		if pair[2] == "vacio":
			var quita := func(n: String) -> bool: return n.begins_with("quita")
			ok(_shown(base).filter(quita).size() > _shown(variant).filter(quita).size(), "al del vacío le faltan partes")
		base.free()
		variant.free()

func test_la_viuda_tiene_cuerpo_propio() -> void:
	var d := Database.get_def(&"enemy", &"invocador_viuda") as EnemyDefinition
	var model := EnemyFactory._model(d, 2.0)
	ok(model.has_meta(&"cuerpo_nuevo") and not model.find_child("Insignias", true, false), "la Viuda usa su cuerpo, sin adornos")
	var sk := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	ok(sk.find_bone("pata4r") >= 0 or sk.find_bone("pata4r".replace(".", "_")) >= 0, "tiene las patas de araña")
	model.free()

func test_personas_variadas_y_fijas() -> void:
	var variedad := preload("res://src/enemies/variedad.gd")
	for id: StringName in [&"bandolero", &"bandolera", &"bruto_camino", &"guardia_orden", &"saboteador_faro"]:
		var d := Database.get_def(&"enemy", id) as EnemyDefinition
		var vistos := {}
		for n in 12:
			var model := EnemyFactory._model(d, 1.85)
			variedad.vestir(model, StringName("p%d" % n))
			var shown := _shown(model)
			for g in ["cara_", "toca_"]:
				eq(shown.filter(func(s: String) -> bool: return s.begins_with(g)).size(), 1, "%s un solo %s" % [id, g])
			vistos[",".join(shown)] = true
			var otro := EnemyFactory._model(d, 1.85)
			variedad.vestir(otro, StringName("p%d" % n))
			eq(_shown(otro), shown, "%s fijo por uid" % id)
			model.free()
			otro.free()
		ok(vistos.size() >= 5, "%s varía" % id)
