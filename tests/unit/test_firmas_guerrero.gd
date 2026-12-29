extends "res://tests/test_case.gd"
## Las 30 firmas del Guerrero: huellas sin repetir, todos los ganchos y gestos sin magia en la mano.

const ROL := "Guerrero"

func _spec(i: int) -> SpellSpec:
	var c := GameSession.character
	c.hero_class = ROL
	c.level = 100
	var p := String(SpellFactory.Kit.key(ROL, i)).split(".")
	return SpellFactory.build(p[0], p[1], p[2], null, c)

func test_huellas_y_gestos() -> void:
	var vistas := {}
	var poses := {}
	for i in 30:
		var s := _spec(i)
		ok(Firma.tiene(s), "firma %d" % i)
		var script := load(Firma.CLASES[ROL]) as GDScript
		var h := String(script.call(&"huella", i))
		ok(not vistas.has(h), "huella repetida " + h)
		vistas[h] = true
		var g := Firma.gesto(s)
		ok(g.lado in ["r", "ambas", "pie", "escudo"], "nunca la izquierda suelta %d" % i)
		poses[str(g.golpe)] = true
		for charging in [false, true]:
			var clip := ViewmodelPoses.gesture(s, charging)
			ok(ViewmodelPoses.gestures.has(clip), "gesto registrado %d" % i)
	eq(poses.size(), 30, "una postura por técnica")

func test_todos_los_ganchos() -> void:
	var antes := tree.root.get_child_count()
	for i in 30:
		var s := _spec(i)
		var mundo := Node3D.new()
		tree.root.add_child(mundo)
		SpellVfx.root_override = mundo
		var ancla := Node3D.new()
		ancla.set_meta(&"largo", 0.7)
		mundo.add_child(ancla)
		var hechos: Array = [Firma.carga(s, ancla)]
		if s.form == &"escudo":
			hechos.append_array([Firma.salida(s, Vector3.UP, Vector3.FORWARD), Firma.escudo(s), Firma.golpe_escudo(s, Vector3.UP), Firma.rotura(s, Vector3.UP)])
		elif s.technique in ["slash", "stun"]:
			hechos.append_array([Firma.salida(s, Vector3.UP, Vector3.FORWARD), Firma.impacto(s, Vector3.UP, Vector3.BACK)])
		elif s.technique == "quake":
			hechos.append_array([Firma.pulso(s, Vector3.ZERO, s.radius), Firma.estallido(s, Vector3.ZERO, s.radius)])
		else:
			hechos.append(Firma.zona(s))
		for n: VfxNode in hechos:
			ok(n != null, "gancho %d" % i)
			if n == null:
				continue
			if not n.is_inside_tree():
				mundo.add_child(n)
			if n.has_meta(&"fuerza"):
				(n.get_meta(&"fuerza") as Callable).call(0.4)
			for paso in 6:
				if not n.is_queued_for_deletion():
					n.advance(0.09)
		SpellVfx.root_override = null
		mundo.free()
	eq(tree.root.get_child_count(), antes, "sin nodos perdidos")

func test_ancla_en_lo_que_pega() -> void:
	var c := GameSession.character
	c.hero_class = ROL
	var p := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	tree.root.add_child(p)
	_nodes.append(p)
	var derecha := p.viewmodel.ancla("r")
	eq(derecha, p.viewmodel.ancla("r"), "una sola por lado")
	for lado in ["r", "ambas", "pie", "escudo"]:
		ok(p.viewmodel.ancla(lado).global_transform.is_finite(), "ancla " + lado)
	ok(absf(p.viewmodel.ancla("pie").global_position.y - p.global_position.y) < 0.1, "el pisotón nace en el piso")
	p.body.technique(_spec(1))
	p.body.advance(0.1)
	eq(p.body._limb, "pie", "el cuerpo levanta la pierna")
