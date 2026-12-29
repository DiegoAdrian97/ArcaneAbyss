extends "res://tests/test_case.gd"
## Las 30 firmas del Asesino: cada gancho que la técnica toca devuelve su nodo y no quedan huérfanos.

const ROL := "Asesino"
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
		var oculta: bool = ClassKit.SKILLS[ROL][i][4] in ["rush", "escape"]
		var salio := Firma.salida(s, Vector3(0, 1.6, 0), Vector3.FORWARD)
		ok(salio != null and salio.find_children("*", "MeshInstance3D", true, false).size() > 0, "salida %d" % i)
		if oculta:
			ok(Firma.pulso(s, Vector3.ZERO, 2.5) != null, "pulso %d" % i)
		else:
			ok(Firma.impacto(s, Vector3(0, 1, -2), Vector3.BACK) != null, "impacto %d" % i)
		if patron in [1, 3] :
			var p := Firma.proyectil(s)
			ok(p != null and p.find_children("*", "MeshInstance3D", true, false).size() > 0, "proyectil %d" % i)
			if p:
				raiz.add_child(p)
		if patron == 3:
			var z := Firma.zona(s)
			ok(z != null, "zona %d" % i)
			if z:
				raiz.add_child(z)
		_avanzar(raiz)
		ok(raiz.get_child_count() <= 2, "nodos que no se liberan en %d: %d" % [i, raiz.get_child_count()])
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
