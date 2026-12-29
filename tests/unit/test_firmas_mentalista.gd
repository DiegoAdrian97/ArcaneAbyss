extends "res://tests/test_case.gd"

const ROLE := "Mentalista"

func _spec(i: int) -> SpellSpec:
	var parts := String(SpellFactory.Kit.key(ROLE, i)).split(".")
	var s := SpellFactory.build(parts[0], parts[1], parts[2], null)
	s.role = ROLE
	s.mine = true
	s.mastery = i % 4
	s.path = "Prueba" if i % 2 == 0 else ""
	return s

func test_huellas_sin_repetir() -> void:
	var seen := {}
	for role: String in Firma.CLASES:
		var script := load(Firma.CLASES[role]) as GDScript
		for i in 30:
			var h := String(script.call(&"huella", i))
			if h == "":
				continue
			ok(not seen.has(h), "huella repetida %s" % h)
			seen[h] = true
	for i in 30:
		ok(Firma.tiene(_spec(i)), "sin firma %d" % i)

func test_las_30_pasan_por_sus_ganchos() -> void:
	VfxLib.manual = true
	var hand := Node3D.new()
	tree.root.add_child(hand)
	var at := Vector3(0, 1, -4)
	for i in 30:
		var s := _spec(i)
		var nodes: Array = [Firma.carga(s, hand), Firma.salida(s, Vector3.UP, Vector3.FORWARD)]
		ok(not Firma.gesto(s).is_empty(), "gesto %d" % i)
		var channel := s.form == &"rayo" and s.modifier == &"persistencia"
		match s.form:
			&"proyectil":
				var p := Firma.proyectil(s)
				ok(p != null, "proyectil %d" % i)
				if p:
					tree.root.add_child(p)
					nodes.append(p)
				nodes.append(Firma.impacto(s, at, Vector3.UP))
				if s.modifier == &"explosion":
					nodes.append(Firma.estallido(s, at, 3.0))
			&"rayo":
				if channel:
					var h := Firma.haz(s)
					ok(h != null, "haz %d" % i)
					if h:
						tree.root.add_child(h)
						SpellVfx.beam_update(h, Vector3.UP, at)
						nodes.append(h)
				else:
					nodes.append(Firma.rayo(s, Vector3.UP, at))
				nodes.append(Firma.impacto(s, at, Vector3.BACK))
			&"escudo":
				var e := Firma.escudo(s)
				ok(e != null, "escudo %d" % i)
				if e:
					tree.root.add_child(e)
					SpellVfx.shield_strength(e, 0.4)
					nodes.append(e)
				nodes.append_array([Firma.golpe_escudo(s, at), Firma.rotura(s, at)])
			&"area":
				nodes.append_array([Firma.estallido(s, at, 4.0), Firma.pulso(s, at, 4.0)])
				if ROLE == "Mentalista":
					var z := Firma.zona(s)
					ok(z != null, "zona %d" % i)
					if z:
						tree.root.add_child(z)
						nodes.append(z)
		for n: Variant in nodes:
			ok(n != null, "gancho vacío en %d" % i)
			if n == null:
				continue
			for step in 12:
				(n as VfxNode).advance(0.07)
		for n: Variant in nodes:
			if is_instance_valid(n):
				(n as Node).free()
	eq(hand.get_child_count(), 0, "nada queda en la mano")
	hand.free()
	for m: Material in (load(Firma.CLASES[ROLE]) as GDScript).call(&"materiales"):
		ok((m as ShaderMaterial).shader != null, "shader")
	VfxLib.manual = false
