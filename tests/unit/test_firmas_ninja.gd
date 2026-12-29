extends "res://tests/test_case.gd"
## Las 30 firmas del Ninja: cada gancho que la técnica toca devuelve su nodo y no quedan huérfanos.

const ROL := "Ninja"
const ClassKit := preload("res://src/magic/class_kit.gd")

func test_huellas_sin_repetir() -> void:
	var vistas := {}
	for otro: String in Firma.CLASES:
		var c := load(Firma.CLASES[otro]) as GDScript
		for i in 30:
			var h := String(c.call(&"huella", i))
			if otro == ROL:
				ok(h.split("|").size() == 3, "huella %d incompleta: %s" % [i, h])
			if h != "":
				ok(not vistas.has(h), "huella repetida: %s" % h)
				vistas[h] = true

func test_gestos_y_cargas_distintos() -> void:
	var gestos := {}
	var mano := Node3D.new()
	tree.root.add_child(mano)
	for i in 30:
		var s := _spec(i)
		var g := Firma.gesto(s)
		ok(not g.is_empty(), "sin gesto %d" % i)
		var firma := str(g.get("golpe", []))
		ok(not gestos.has(firma), "gesto repetido %d" % i)
		gestos[firma] = true
		var c := Firma.carga(s, mano)
		ok(c != null and c.find_children("*", "MeshInstance3D", true, false).size() > 0, "carga vacía %d" % i)
		if c:
			c.set_meta(&"carga", 0.7)
			c.advance(0.2)
			c.free()
	mano.free()

func test_las_30_en_todos_sus_ganchos() -> void:
	VfxLib.manual = true
	var raiz := Node3D.new()
	tree.root.add_child(raiz)
	SpellVfx.root_override = raiz
	for i in 30:
		var s := _spec(i)
		s.mastery = 3
		var patron: int = ClassKit.SKILLS[ROL][i][1]
		var oculta: bool = ClassKit.SKILLS[ROL][i][4] == "hide"
		var con_malla := func(x: Node) -> bool: return x != null and x.find_children("*", "MeshInstance3D", true, false).size() > 0
		ok(Firma.salida(s, Vector3(0, 1.6, 0), Vector3.FORWARD) != null, "salida %d" % i)
		if oculta:
			ok(con_malla.call(Firma.pulso(s, Vector3.ZERO, 2.5)), "pulso %d" % i)
		elif patron == 1: # barrera
			var e := Firma.escudo(s)
			ok(con_malla.call(e) and e.has_meta(&"fuerza"), "escudo %d" % i)
			if e:
				raiz.add_child(e)
				SpellVfx.shield_strength(e, 0.3)
			ok(con_malla.call(Firma.golpe_escudo(s, Vector3(0, 1, -1))), "golpe %d" % i)
			ok(con_malla.call(Firma.rotura(s, Vector3(0, 1, 0))), "rotura %d" % i)
		if patron in [0, 2, 3] and not oculta:
			ok(Firma.impacto(s, Vector3(0, 1, -2), Vector3.BACK) != null, "impacto %d" % i)
		if patron in [0, 2]:
			var p := Firma.proyectil(s)
			ok(con_malla.call(p), "proyectil %d" % i)
			if p:
				raiz.add_child(p)
		if patron == 4:
			var z := Firma.zona(s)
			ok(con_malla.call(z), "zona %d" % i)
			if z:
				raiz.add_child(z)
		if patron in [2, 4]:
			ok(con_malla.call(Firma.estallido(s, Vector3(0, 1, -3), s.radius)), "estallido %d" % i)
		_avanzar(raiz)
		ok(raiz.get_child_count() <= 3, "nodos que no se liberan en %d: %d" % [i, raiz.get_child_count()])
		for h in raiz.get_children():
			h.free()
	SpellVfx.root_override = null
	VfxLib.manual = false
	raiz.free()

## Corre 3 s de efecto; lo que tiene vida propia se encola para borrarse.
func _avanzar(raiz: Node) -> void:
	for h: Node in raiz.get_children():
		if not h is VfxNode:
			continue
		for k in 30:
			(h as VfxNode).advance(0.1)
		if h.is_queued_for_deletion():
			h.free()

func _spec(i: int) -> SpellSpec:
	var fila := ClassKit.row(ROL, i)
	var s := SpellSpec.new()
	s.role = ROL
	s.key = ClassKit.key(ROL, i)
	s.form = StringName(fila[0])
	s.technique = fila[6]
	s.range = fila[3]
	s.radius = 3.0
	s.path = "x"
	s.mine = true
	return s
