extends PoiBase
## Los lugares del Umbral. Los grupos están en el origen de la región: posición local = posición en la región,
## y kit.y(x, z) ya da la altura de la plataforma.

const RULES := "res://src/world/build/poi_abismo_%s.gd"
const LEVEL := 40

var info: Dictionary


func _group(name: String) -> Node3D:
	var g := Node3D.new()
	g.name = "Abismo" + name
	return g


func _script_node(name: String) -> Variant:
	return (load(RULES % name) as GDScript).new()


func _at(v: Array) -> Vector3:
	return Vector3(v[0], v[1], v[2])


func _xz(id: String, dx: float = 0.0, dz: float = 0.0) -> Vector2:
	var p: Array = info.plazas.get(id, info.islotes.get(id, [0, 0]))
	return Vector2(float(p[0]) + dx, float(p[1]) + dz)


func todo(data: Dictionary) -> Array:
	info = data
	return [plataformas(), cielo(), umbral(), plazas(), secretos(), cruces(), patrullas()]


# ------------------------------------------------------------------ piso

## Triángulo que mira hacia `out`, sin importar el orden en que llegan los puntos.
static func tri(v: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, out: Vector3) -> void:
	if (c - a).cross(b - a).dot(out) < 0.0:
		v.append_array(PackedVector3Array([a, c, b]))
	else:
		v.append_array(PackedVector3Array([a, b, c]))


static func quad(v: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3) -> void:
	tri(v, a, b, c, out)
	tri(v, a, c, d, out)


func _mesh(parent: Node3D, faces: PackedVector3Array, mat: String, at: Vector3, name: String) -> void:
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = kit._commit(faces, mat)
	mi.position = at
	parent.add_child(mi, true)


## Modelo de tools/arte/abismo.py como instancia (la región le pone los materiales al cargar).
func _modelo(p: Node3D, id: String, name: String, at: Vector3, yaw: float = 0.0) -> Node3D:
	var n := (load(Props.OBJ % id) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D
	n.name = name
	n.position = at
	n.rotation.y = yaw
	p.add_child(n, true)
	return n


## Una losa redonda con borde que brilla (se ve dónde termina) y una montaña invertida colgando.
func _isla(p: Node3D, id: String, x: float, z: float, r: float, h: float) -> void:
	const N := 28
	const LIFT := 1.5 # el origen queda bajo el piso: la sombra pintada aclara lo de arriba
	var top := PackedVector3Array()
	var deck := Vector3(0, LIFT + 0.03, 0)
	for i in N:
		var a := Vector3(cos(TAU * i / N), 0, sin(TAU * i / N)) * (r + 0.15) + deck
		var b := Vector3(cos(TAU * (i + 1) / N), 0, sin(TAU * (i + 1) / N)) * (r + 0.15) + deck
		tri(top, deck, a, b, Vector3.UP)
	var at := Vector3(x, h - LIFT, z)
	_mesh(p, top, "losa", at, "Piso_" + id)
	_modelo(p, "isla_borde_%d" % roundi(r), "Borde_" + id, at)
	_modelo(p, "isla_roca_%d" % roundi(r), "Roca_" + id, at, absi(hash(id)) % 628 / 100.0)


## Canto, panza y filo de la pasarela: tramos de 2 m juntados en una malla con una superficie por material.
func _cantos(p: Node3D, pts: Array[Vector3], name: String) -> void:
	var tools := {}
	for i in pts.size() - 1:
		var d := pts[i + 1] - pts[i]
		var source := Props.mesh("pasarela_%s" % "abc"[(i + hash(name) % 3) % 3])
		var xf := Transform3D(Basis.looking_at(d.normalized(), Vector3.UP) * Basis.from_scale(Vector3(1, 1, d.length() / 2.0)),
			(pts[i] + pts[i + 1]) * 0.5 - Vector3(0, 0.01, 0))
		for s in source.get_surface_count():
			var mat := String(MaterialLibrary._surface_name(source, s))
			if not tools.has(mat):
				tools[mat] = SurfaceTool.new()
			(tools[mat] as SurfaceTool).append_from(source, s, xf)
	var mesh := ArrayMesh.new()
	for mat: String in tools:
		(tools[mat] as SurfaceTool).commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, kit.material(mat))
		mesh.surface_set_name(mesh.get_surface_count() - 1, mat)
	var mi := MeshInstance3D.new()
	mi.name = "Canto_" + name
	mi.mesh = mesh
	p.add_child(mi, true)


func _pasarela(p: Node3D, a: Vector3, b: Vector3, name: String) -> void:
	var half: float = info.ancho
	var flat := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
	var side := flat.cross(Vector3.UP) * half
	# La altura es la del relieve: plana en las plataformas y en rampa sobre el vacío.
	var pts: Array[Vector3] = []
	var length := Vector2(b.x - a.x, b.z - a.z).length()
	var steps := ceili(length / 2.0)
	for i in steps + 1:
		var q := a + flat * (length * i / steps)
		pts.append(Vector3(q.x, maxf(kit.y(q.x, q.z), minf(a.y, b.y)) + 0.015, q.z))
	var top := PackedVector3Array()
	for i in steps:
		quad(top, pts[i] - side, pts[i + 1] - side, pts[i + 1] + side, pts[i] + side, Vector3.UP)
	_mesh(p, top, "piedra_tallada", Vector3.ZERO, "Paso_" + name)
	_cantos(p, pts, name)


func plataformas() -> Node3D:
	var p := _group("Plataformas")
	for set_: Dictionary in [info.plazas, info.islotes]:
		for id: String in set_:
			var q: Array = set_[id]
			_isla(p, id, q[0], q[1], q[2], q[3])
	for q: Array in info.puentes:
		_pasarela(p, _at(q[0]), _at(q[1]), "%s_%s" % [q[2], q[3]])
	return p


# ------------------------------------------------------------------ lo que hay arriba y alrededor

func _hang(p: Node3D, path: String, at: Vector3, scale: float, flip: bool, far: float = 0.0) -> void:
	var n := (load(path) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D
	n.position = at
	n.rotation = Vector3(PI if flip else kit.rng.randf_range(-0.3, 0.3), kit.rng.randf() * TAU, 0)
	n.scale = Vector3.ONE * scale
	if far > 0.0:
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			mi.visibility_range_end = far
	p.add_child(n, true)


## El revés de las Agujas colgando y piedras sueltas que nadie terminó de tirar.
func cielo() -> Node3D:
	var p := _group("Cielo")
	var clusters: Array[Vector3] = [Vector3(-110, 168, -150), Vector3(120, 176, -100), Vector3(-160, 180, 70),
		Vector3(130, 170, 110), Vector3(0, 188, -210), Vector3(20, 196, 150)]
	for i in clusters.size():
		var c := clusters[i]
		var mass := kit.boulder(Vector3(80, 34, 80), "obsidiana", 40 + i, c)
		mass.name = "Techo%d" % i
		p.add_child(mass, true)
		for k in 3:
			var off := Vector3(cos(k * 2.2 + i) * 20.0, -8, sin(k * 2.2 + i) * 20.0)
			_hang(p, "res://assets/models/env/ciudad/aguja_%s.glb" % "abc"[(i + k) % 3], c + off, 0.55 + 0.12 * k, true)
	for i in 34:
		var a := i * 2.399
		var r := 70.0 + (i * 37) % 130
		var at := Vector3(cos(a) * r, 0, sin(a) * r)
		# Sobre el vacío y lejos del piso: ni tapan el paso ni se ven enterradas.
		var high := 4.0 + (i * 13) % 26 if kit.y(at.x, at.z) > 1.0 else 12.0 + (i * 29) % 75
		at.y = 4.0 + (i * 13) % 20 if kit.y(at.x, at.z) > 1.0 else high
		_hang(p, "res://assets/models/nat/roca_flotante_%s.glb" % "ab"[i % 2], at, 1.0 + (i % 5) * 0.8, false, 260.0)
	return p


# ------------------------------------------------------------------ el Umbral

func _inscripcion(p: Node3D, uid: String, x: float, z: float, title: String, text: String) -> void:
	var page := Inscription.new()
	page.title = title
	page.text = text
	kit.interact(p, page, uid, x, z, RegionKit.face(x, z, 0, 0))


## Piezas en ronda, mirando al centro; deja libres las bocas de las pasarelas.
func _ronda(p: Node3D, id: String, pieza: String, n: int, at: float, scale: float = 1.0) -> void:
	var c := _xz(id)
	var r: float = info.plazas[id][2]
	for i in n:
		var q := c + Vector2.from_angle(TAU * (i + 0.5) / n) * r * at
		if _boca(q):
			continue
		kit.piece(p, [pieza], q.x, q.y, RegionKit.face(q.x, q.y, c.x, c.y), Callable(), scale)


func _boca(q: Vector2) -> bool:
	for b: Array in info.puentes:
		var a := Vector2(b[0][0], b[0][2])
		var z := Vector2(b[1][0], b[1][2])
		if Geometry2D.get_closest_point_to_segment(q, a, z).distance_to(q) < 4.0:
			return true
	return false


func _cristales(id: String, n: int, at: float, scale: float) -> void:
	var c := _xz(id)
	var r: float = info.plazas.get(id, info.islotes.get(id))[2]
	for i in n:
		var q := c + Vector2.from_angle(i * 2.399 + r) * r * (at + 0.12 * ((i * 7) % 5) / 5.0)
		if not _boca(q):
			kit.scatter("cristal_%s" % "abc"[i % 3], q.x, q.y, scale * (0.7 + 0.15 * (i % 4)))


func umbral() -> Node3D:
	var p := _group("Umbral")
	var gate := ExpeditionGate.new()
	kit.interact(p, gate, "ascensor_portal", 0, -11)
	var back := Portal.new()
	back.kind = "region"
	back.target = &"ciudad"
	back.target_entry = &"pozo"
	kit.interact(p, back, "subir_ciudad", 0, 19, PI)
	p.add_child(Props.label("Subir a las Agujas", Color("cfe0ff"), Vector3(0, kit.y(0, 19) + 3.4, 19)), true)
	p.add_child(Props.label("Bajar a los estratos", Color("e7b6ff"), Vector3(0, kit.y(0, -11) + 3.6, -11)), true)
	kit.shrine(p, "umbral", "Santuario del Umbral", -11, -6)
	clear(-11, -6, 2.5)
	_ronda(p, "umbral", "columna_a", 14, 0.9)
	for q: Array in [[-5, -13], [5, -13], [-6, 17], [6, 17]]:
		brazier(p, q[0], q[1], 0.0, Color(0.7, 0.4, 1.0), 2.6)
	_inscripcion(p, "umbral_piedra", 10, -7, "La piedra del Umbral",
		"Acá no hay piso: hay palabras que todavía no terminaron de caer. Si te vas al vacío, la frase te devuelve.")
	sign_post(p, 8.0, 6.0, [["Archivo", -62, -8], ["Jardín", 62, -12], ["Mirador", 0, 60], ["La Frase", 0, -118]])
	kit.trigger(p, "umbral", 0, 0, Vector3(48, 14, 48), "El Umbral")
	spot("umbral_portal", 0, -6, 0, -11)
	return p


func plazas() -> Node3D:
	var p := _group("Lugares")
	var titles := {"mirador": "Mirador de las Agujas", "archivo": "Archivo Suspendido", "jardin": "Jardín de Vidrio",
		"bajadores": "Campamento de los Bajadores", "cantera": "Cantera del Vacío", "anfiteatro": "Anfiteatro del Eco",
		"nombres": "Cementerio de Nombres", "frase": "La Frase", "reloj": "El Reloj Detenido",
		"biblioteca": "Biblioteca Caída", "pozo": "Pozo sin Peso", "faro": "Faro del Umbral"}
	for id: String in titles:
		var c := _xz(id)
		var r: float = info.plazas[id][2]
		kit.trigger(p, "abismo_" + id, c.x, c.y, Vector3(r * 1.6, 14, r * 1.6), titles[id])
		var lamp := c + Vector2.from_angle(0.9) * r * 0.55
		kit.light(p, Color(0.72, 0.45, 1.0), 1.8, r + 4.0, lamp.x, lamp.y, 5.0)

	# Mirador: la vista de las agujas colgadas.
	var c := _xz("mirador")
	kit.piece(p, ["estatua_llorona"], c.x, c.y + 9, 0.0)
	_inscripcion(p, "mirador_placa", c.x - 5, c.y + 6, "Placa del mirador",
		"Arriba no es el cielo. Es la Ciudad vista de abajo, y las agujas crecen para los dos lados.")

	c = _xz("archivo")
	for q: Array in [[-10, -8], [-12, 0], [-9, 9], [0, -13]]:
		kit.piece(p, ["estante"], c.x + q[0], c.y + q[1], RegionKit.face(c.x + q[0], c.y + q[1], c.x, c.y))
	kit.piece(p, ["libros"], c.x - 6, c.y - 4)
	kit.piece(p, ["velas"], c.x - 6, c.y + 3)
	_inscripcion(p, "archivo_indice", c.x - 7, c.y - 1, "Índice del archivo",
		"Cinco estratos, cinco intentos de terminar la misma frase. El último todavía tiene voz.")

	_cristales("jardin", 46, 0.7, 1.4)
	c = _xz("jardin")
	for q: Array in [[9, -8], [11, 6]]:
		kit.resource(p, "esencia", c.x + q[0], c.y + q[1])
	kit.scatter("cristal_gigante", c.x + 12, c.y - 1, 1.1)

	c = _xz("bajadores")
	campfire(p, c.x - 4, c.y - 2)
	for q: Array in [["caja", -9, -4], ["costal", -8, 2], ["lena", -2, -9], ["barril", -10, 1], ["carro", 4, -10]]:
		prop(p, q[0], c.x + q[1], c.y + q[2])
	kit.resource(p, "hierba", c.x - 11, c.y + 6)
	_inscripcion(p, "bajadores_diario", c.x - 6, c.y - 6, "Cuaderno de los Bajadores",
		"Cuarta noche. Las pasarelas que no se ven aparecen si te acercás. No corran: miren primero.")

	c = _xz("cantera")
	for q: Array in [[10, -6], [12, 3], [6, -12], [-2, -12]]:
		kit.resource(p, "mineral", c.x + q[0], c.y + q[1])
	kit.shrine(p, "cantera", "Santuario de la Cantera", c.x - 6, c.y + 6)
	for i in 7:
		var q := c + Vector2.from_angle(-1.9 + i * 0.45) * 14.5
		if not _boca(q):
			kit.scatter("roca_c", q.x, q.y, 1.3)

	_ronda(p, "anfiteatro", "arco_4m", 9, 0.86)
	c = _xz("anfiteatro")
	kit.piece(p, ["circulo_piedra"], c.x, c.y)
	kit.shrine(p, "anfiteatro", "Santuario del Eco", c.x - 9, c.y - 4)
	_inscripcion(p, "anfiteatro_eco", c.x - 12, c.y + 4, "Grada del Eco",
		"Decí tu nombre. Si vuelve distinto, no lo contestes.")

	c = _xz("nombres")
	for row in 3:
		for i in 4:
			var q := c + Vector2(-4.0 + i * 4.0, -10.0 + row * 4.5)
			if not _boca(q):
				kit.piece(p, ["tumba_a" if (i + row) % 2 else "tumba_b"], q.x, q.y, kit.rng.randf_range(-0.2, 0.2))
	kit.piece(p, ["estatua_llorona"], c.x, c.y + 11, PI)

	c = _xz("frase")
	kit.piece(p, ["circulo_piedra"], c.x, c.y, 0.0, Callable(), 2.2)
	kit.piece(p, ["altar"], c.x, c.y - 9)
	var spell := _script_node("frase") as Node3D
	spell.name = "Frase"
	spell.position = Vector3(c.x, kit.y(c.x, c.y), c.y)
	p.add_child(spell, true)
	kit.shrine(p, "frase", "Santuario de la Frase", c.x - 13, c.y + 7)
	_ronda(p, "frase", "columna_b", 12, 0.88)
	_inscripcion(p, "frase_atril", c.x + 9, c.y + 6, "Atril de la Frase",
		"Novecientos años diciendo la misma oración. Abajo, en el Vacío, alguien todavía mueve la boca.")

	# El reloj: un aro de hierro parado a las doce menos una.
	c = _xz("reloj")
	var h := kit.y(c.x, c.y)
	for i in 24:
		var a := TAU * i / 24.0
		var tick := _modelo(p, "reloj_marca_larga" if i % 6 == 0 else "reloj_marca", "Marca%d" % i,
			Vector3(c.x + cos(a) * 7.0, h + 9.0 + sin(a) * 7.0, c.y - 9.0))
		tick.rotation.z = a - PI * 0.5
	for q: Array in [[0.0, "reloj_aguja_larga"], [0.52, "reloj_aguja_corta"]]:
		var hand := _modelo(p, q[1], String(q[1]), Vector3(c.x, h + 9.0, c.y - 9.0))
		hand.rotation.z = q[0]
	for i in 6:
		var q := c + Vector2.from_angle(i * 1.05) * 10.0
		if not _boca(q):
			kit.piece(p, ["pilar_roto"], q.x, q.y, kit.rng.randf() * TAU)

	c = _xz("biblioteca")
	for i in 7:
		var q := c + Vector2.from_angle(i * 0.9 - 2.0) * 9.5
		if _boca(q):
			continue
		var shelf := kit.piece(p, ["estante"], q.x, q.y, RegionKit.face(q.x, q.y, c.x, c.y))
		if shelf and i % 3 == 0:
			shelf.rotation.x = 0.35
	kit.piece(p, ["libros"], c.x + 3, c.y - 3)
	kit.chest(p, "cofre_biblioteca", c.x + 4, c.y - 8, 0.0, "raro", LEVEL)

	# Pozo sin peso: se salta altísimo y las piedras quedaron arriba.
	c = _xz("pozo")
	_gravedad(p, "PozoSinPeso", Vector3(c.x, kit.y(c.x, c.y) - 1.0, c.y), Vector3(24, 18, 24), 0.0)
	for i in 9:
		var q := c + Vector2.from_angle(i * 2.399) * (3.0 + i)
		_hang(p, "res://assets/models/nat/roca_flotante_%s.glb" % "ab"[i % 2],
			Vector3(q.x, kit.y(c.x, c.y) + 7.0 + (i % 4) * 2.0, q.y), 0.5 + (i % 3) * 0.3, false, 120.0)

	c = _xz("faro")
	kit.piece(p, ["torre"], c.x + 7, c.y + 6, RegionKit.face(c.x + 7, c.y + 6, c.x, c.y), Callable(), 0.8)
	kit.beam(p, Color(0.75, 0.55, 1.0), c.x + 7, c.y + 6, 8.0, 70.0, 3.0)
	kit.chest(p, "cofre_faro", c.x - 8, c.y + 6, PI, "raro", LEVEL)
	_cristales("faro", 8, 0.78, 0.9)
	return p


# ------------------------------------------------------------------ secretos

func _cofre_secreto(p: Node3D, id: String, title: String, text: String) -> void:
	var c := _xz(id)
	kit.chest(p, "cofre_" + id, c.x, c.y, RegionKit.face(c.x, c.y, 0, 0), "oculto", LEVEL)
	_inscripcion(p, "nota_" + id, c.x + 3, c.y + 1, title, text)
	_cristales(id, 6, 0.7, 0.8)
	kit.light(p, Color(1.0, 0.8, 0.45), 1.6, 10.0, c.x, c.y, 3.0)
	kit.trigger(p, "abismo_" + id, c.x, c.y, Vector3(10, 8, 10), "")


func secretos() -> Node3D:
	var p := _group("Secretos")
	for q: Array in [["s_hambre", "Primera sílaba", "La frase empezaba pidiendo pan. Nadie esperaba que alguien la escuchara."],
			["s_madre", "Segunda sílaba", "Después pidió que volvieran los que se habían ido. Ahí se rompió."],
			["s_reloj", "La hora", "El reloj no atrasa. Espera a que termine la oración."],
			["s_origen", "Margen", "Escrito con otra letra: si la terminás vos, que sea corta."],
			["s_salto", "El que saltó", "Acá abajo pesás menos. No es un regalo: es que te estás borrando."],
			["s_tomo", "Tomo que falta", "El tomo trece de la biblioteca solo tiene una palabra, tachada."],
			["s_pozo", "Arriba", "Desde acá se ven las cinco bajadas. Ninguna sube."],
			["s_faro", "El vigía", "Encendí el faro para que volvieran. Vino otra cosa."]]:
		_cofre_secreto(p, q[0], q[1], q[2])
	return p


# ------------------------------------------------------------------ formas de cruzar

## Zona donde se cae despacio y se salta el triple.
func _gravedad(p: Node3D, name: String, at: Vector3, size: Vector3, yaw: float) -> void:
	var a := Area3D.new()
	a.name = name
	a.collision_layer = 0
	a.collision_mask = 1 << 1
	a.monitorable = false
	a.gravity_space_override = Area3D.SPACE_OVERRIDE_REPLACE
	a.gravity = 4.8
	a.gravity_direction = Vector3.DOWN
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position.y = size.y * 0.5
	a.add_child(cs, true)
	a.position = at
	a.rotation.y = yaw
	p.add_child(a, true)


func cruces() -> Node3D:
	var p := _group("Cruces")
	for i in info.fantasmas.size():
		var q: Array = info.fantasmas[i]
		var walk := _script_node("puente") as Node3D
		walk.name = "Fantasma%d" % i
		walk.set(&"desde", _at(q[0]))
		walk.set(&"hasta", _at(q[1]))
		p.add_child(walk, true)
	for i in info.saltos.size():
		var q: Array = info.saltos[i]
		var a := _at(q[0])
		var b := _at(q[1])
		var mid := (a + b) * 0.5
		var length := Vector2(b.x - a.x, b.z - a.z).length() + 8.0
		_gravedad(p, "SaltoSinPeso%d" % i, Vector3(mid.x, minf(a.y, b.y) - 4.0, mid.z), Vector3(8, 18, length),
			RegionKit.face(a.x, a.z, b.x, b.z))
		for k in 3:
			var stone := a.lerp(b, (k + 1) / 4.0)
			_hang(p, "res://assets/models/nat/roca_flotante_a.glb", stone + Vector3(4.5 if k % 2 else -4.5, -1.0, 0), 0.5, false, 120.0)
	for i in info.silabas.size():
		var from: String = info.silabas[i][0]
		var to: String = info.silabas[i][1]
		var a := _xz(from).lerp(_xz(to), 0.34)
		var b := _xz(to, 0, -4.0)
		_silaba(p, "silaba_%s" % from, a, _xz(to, 0, 0), "Sílaba que levanta")
		_silaba(p, "silaba_%s_baja" % from, b, _xz(from).lerp(_xz(to), 0.2), "Sílaba que baja")
	return p


func _silaba(p: Node3D, uid: String, at: Vector2, to: Vector2, title: String) -> void:
	var lift := _script_node("salto") as Interactable
	lift.set(&"destino", Vector3(to.x, kit.y(to.x, to.y) + 0.2, to.y))
	lift.set(&"titulo", title)
	kit.interact(p, lift, uid, at.x, at.y)


# ------------------------------------------------------------------ enemigos

func patrullas() -> Node3D:
	var p := _group("Patrullas")
	for g: Array in [["archivo", ["espectro_vacio", "espectro_vacio", "hechicero_vacio"], 4, 36, 40],
			["jardin", ["guardian_vacio", "espectro_vacio"], 3, 36, 40],
			["bajadores", ["acechador_vacio"], 4, 38, 42], ["nombres", ["guardian_vacio", "guardian_vacio", "hechicero_vacio"], 3, 38, 42],
			["reloj", ["espectro_vacio", "acechador_vacio"], 3, 40, 44], ["biblioteca", ["hechicero_vacio", "espectro_vacio"], 3, 40, 44],
			["pozo", ["espectro_vacio"], 3, 36, 38], ["faro", ["acechador_vacio", "guardian_vacio"], 3, 36, 40]]:
		var c := _xz(g[0])
		var r: float = info.plazas[g[0]][2]
		var s := kit.spawner(p, "campo_" + g[0], c.x, c.y, g[1], g[2], g[3], g[4], r * 0.45)
		if g[0] == "biblioteca":
			s.elite_chance = 0.35
	return p
