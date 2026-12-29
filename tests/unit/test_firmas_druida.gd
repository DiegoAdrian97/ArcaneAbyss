extends "res://tests/test_case.gd"
## Las 30 firmas del Druida: todos sus ganchos devuelven nodo, se animan y se van; huellas sin repetir.

const Druida := preload("res://src/magic/vfx/tecnicas/druida.gd")

func _spec(i: int) -> SpellSpec:
	var r: Array = SpellFactory.Kit.row("Druida", i)
	var s := SpellSpec.new()
	s.role = "Druida"
	s.key = SpellFactory.Kit.key("Druida", i)
	s.form = StringName(r[0])
	s.element = &"arcano"
	s.radius = 4.0
	return s

func _correr(n: VfxNode, i: int, gancho: String) -> void:
	ok(n != null, "%d %s devuelve nodo" % [i, gancho])
	if n == null:
		return
	for k in 40:
		n.advance(0.05)
	for mi: Node in n.find_children("*", "MeshInstance3D", true, false):
		var t := (mi as MeshInstance3D).transform
		ok(t.origin.is_finite() and t.basis.x.is_finite(), "%d %s sin NaN" % [i, gancho])

func test_treinta_firmas() -> void:
	VfxLib.manual = true
	var root := Node3D.new()
	tree.root.add_child(root)
	_nodes.append(root)
	SpellVfx.root_override = root
	for i in 30:
		var s := _spec(i)
		ok(Firma.tiene(s), "%d con firma" % i)
		var g := Firma.gesto(s)
		ok(g.has("carga") and g.has("golpe"), "%d gesto" % i)
		var ancla := Node3D.new()
		root.add_child(ancla)
		var c := Firma.carga(s, ancla)
		c.set_meta(&"carga", 1.0)
		_correr(c, i, "carga")
		ok(c.find_children("*", "MeshInstance3D", true, false).size() > 0, "%d la carga dibuja" % i)
		_correr(Firma.salida(s, Vector3(0, 1.6, 0), Vector3.FORWARD), i, "salida")
		_correr(Firma.impacto(s, Vector3(0, 1, -3), Vector3.BACK), i, "impacto")
		var sueltos: Array[VfxNode] = []
		match i % 5:
			0:
				sueltos.append(Firma.proyectil(s))
			2:
				sueltos.append(Firma.escudo(s))
				_correr(Firma.golpe_escudo(s, Vector3(0, 1, -1)), i, "golpe")
				_correr(Firma.rotura(s, Vector3(0, 1, 0)), i, "rotura")
			3:
				sueltos.append(Firma.zona(s))
				_correr(Firma.pulso(s, Vector3.ZERO, 4.0), i, "pulso")
			4:
				_correr(Firma.estallido(s, Vector3.ZERO, 4.0), i, "estallido")
				_correr(Firma.pulso(s, Vector3.ZERO, 4.0), i, "pulso")
		for n in sueltos:
			ok(n != null and n.get_parent() == null, "%d persistente sin padre" % i)
			root.add_child(n)
			_correr(n, i, "persistente")
			if n.has_meta(&"fuerza"):
				(n.get_meta(&"fuerza") as Callable).call(0.3)
			ok(n.find_children("*", "MeshInstance3D", true, false).size() > 0, "%d dibuja" % i)
	SpellVfx.root_override = null
	VfxLib.manual = false

func test_huellas_sin_repetir() -> void:
	var cuerpos := {}
	for i in 30:
		var h := Druida.huella(i).split("|")
		var par := h[0] + "|" + h[1]
		ok(not cuerpos.has(par), "%d repite %s" % [i, par])
		cuerpos[par] = true
	var gestos := {}
	for g: Array in Druida.GESTOS:
		gestos[str(g.slice(1, 5))] = true
	eq(gestos.size(), 30, "un gesto por técnica")
	ok(Druida.materiales().size() == 3, "tres materiales compartidos")
