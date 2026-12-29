extends PoiBase
## Los lugares del Marjal de los Ecos (docs/arq/05_mundo.md): palafitos, Árbol Madre, piedras de eco, capilla,
## alambique, osario y lo que hay entre medio. Coordenadas del mundo = las de tools/mundo/marjal.py.

const Spot := preload("res://src/world/build/poi_marjal_spot.gd")
const Gas := preload("res://src/world/build/poi_marjal_gas.gd")
const Negra := preload("res://src/world/build/poi_marjal_negra.gd")
const Fatuo := preload("res://src/world/build/poi_marjal_fatuo.gd")
const Jefe := preload("res://src/world/build/poi_marjal_jefe.gd")
const Paso := preload("res://src/world/build/poi_marjal_paso.gd")

const WATER := 8.0
const DECK := 8.55 ## lo de arriba de las tablas
const CYAN := Color(0.25, 0.95, 0.9)

const MODELS := "res://assets/regions/marjal/models/%s.glb"

var info: Dictionary


func lugares() -> Array[Node3D]:
	var out: Array[Node3D] = [palafitos(), arbol_madre(), eco(1, -150, 40), eco(2, 60, -20), eco(3, 150, -120), capilla(),
		alambique(), osario(), barcas(), hongal(), campanario(), raiz_hueca(), pescadores(), lloronas(), faro_fatuo(),
		paso(), caminos(), aguas(), patrullas()]
	return out


# ------------------------------------------------------------------ piezas

func _poi(name: String, x: float, z: float) -> Node3D:
	var p := Node3D.new()
	p.name = name
	p.position = Vector3(x, kit.y(x, z), z)
	return p


## A una altura fija del mundo (tablas, balsas), no sobre el suelo.
func _at(p: Node3D, node: Node3D, x: float, y: float, z: float, name: String = "", yaw: float = 0.0) -> Node3D:
	return kit.add(p, node, x, z, yaw, y - kit.y(x, z), name)


## Pieza de tools/arte/marjal.py en una posición del mundo. El nombre "puente_" evita que la corran de las calzadas.
func _mdl(p: Node3D, model: String, x: float, y: float, z: float, yaw: float = 0.0, size := Vector3.ONE) -> Node3D:
	var n := (load(MODELS % model) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D
	n.scale = size
	return _at(p, n, x, y, z, "puente_" + model, yaw)


func _pile(p: Node3D, x: float, z: float, top: float) -> void:
	var h := top - kit.y(x, z) + 0.3
	if h > 0.35:
		_mdl(p, "pilote", x, top - h, z, kit.rng.randf() * TAU, Vector3(1, h, 1))


## Tramo de tablas con su caja a medida (`top` = lo de arriba).
func _span(p: Node3D, a: Vector3, b: Vector3, width: float, model: String, depth: float) -> void:
	var along := b - a
	var n := Node3D.new()
	var ex := along.normalized()
	var ez := ex.cross(Vector3.UP).normalized()
	n.basis = Basis(ex, ez.cross(ex), ez)
	n.position = (a + b) * 0.5 - p.position
	n.name = "puente_tramo"
	n.add_child(kit.solid(Vector3(along.length(), 0.22, width), Vector3(0, -0.22, 0)), true)
	var long := along.length()
	var count := maxi(roundi(long / 4.0), 1)
	for i in count:
		var v := (load(MODELS % model) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D
		v.scale = Vector3(long / count / 4.0, 1, width / depth)
		v.position.x = -long * 0.5 + (i + 0.5) * long / count
		n.add_child(v, true)
	p.add_child(n, true)


## Plataforma sobre pilotes.
func _deck(p: Node3D, x: float, z: float, w: float, d: float) -> void:
	var rows := maxi(roundi(d / 4.0), 1)
	for i in rows:
		var zz := z - d * 0.5 + (i + 0.5) * d / rows
		_span(p, Vector3(x - w * 0.5, DECK, zz), Vector3(x + w * 0.5, DECK, zz), d / rows, "tablado", 4.0)
	for sx: float in [-0.45, 0.45]:
		for sz: float in [-0.45, 0.45]:
			_pile(p, x + sx * w, z + sz * d, DECK - 0.2)


func _ramp(p: Node3D, a: Vector3, b: Vector3, width: float) -> void:
	_span(p, a, b, width, "pasarela", 2.4)


## Pasarela pareja entre dos puntos, con pilotes.
func _walk(p: Node3D, a: Vector2, b: Vector2, width: float = 2.4) -> void:
	_ramp(p, Vector3(a.x, DECK, a.y), Vector3(b.x, DECK, b.y), width)
	var steps := maxi(int(a.distance_to(b) / 4.0), 1)
	for i in steps + 1:
		var q := a.lerp(b, float(i) / steps)
		_pile(p, q.x, q.y, DECK - 0.2)


## Bajada de las tablas al suelo (o al fondo de la poza): se entra y se sale caminando.
func _down(p: Node3D, from: Vector2, to: Vector2, width: float = 2.2) -> void:
	_ramp(p, Vector3(from.x, DECK, from.y), Vector3(to.x, kit.y(to.x, to.y) - 0.05, to.y), width)


## Raíz gigante entre dos puntos del suelo (raiz_alta o raiz_baja, a escala pareja para no deformar su colisión).
func _root(p: Node3D, model: String, from: Vector2, to: Vector2) -> void:
	var mid := (from + to) * 0.5
	var along := to - from
	_mdl(p, model, mid.x, minf(kit.y(from.x, from.y), kit.y(to.x, to.y)), mid.y, atan2(-along.y, along.x), Vector3.ONE * along.length() / 10.0)


## Hongos que alumbran: matas repetidas (el juego las junta en un dibujo por celda).
func _glow_shrooms(p: Node3D, x: float, z: float, n: int, r: float, lit: bool = true) -> void:
	for i in maxi(n / 6, 2):
		var at := Vector2(x, z) + Vector2.from_angle(i * 2.4) * r * sqrt((i + 0.5) / maxi(n / 6, 2))
		var node := _mdl(p, "hongos", at.x, maxf(kit.y(at.x, at.y), WATER - 0.1), at.y, i * 1.7, Vector3.ONE * (0.7 + kit.rng.randf() * 0.9))
		node.name = "Hongos"
	if lit:
		kit.light(p, CYAN, 1.3, r + 5.0, x, z, 1.4)


func _spot_at(name: String, x: float, y: float, z: float, tx: float, tz: float) -> void:
	var m := Marker3D.new()
	_at(spots, m, x, y + 0.05, z, name, RegionKit.face(x, z, tx, tz))
	m.add_to_group(&"spots", true)


## kit.add pone posiciones respecto del lugar: en un grupo aparte dentro de él hay que descontarlo.
func _shift(group: Node3D, p: Node3D) -> void:
	for c: Node3D in group.get_children():
		c.position -= p.position


## Objetivo de misión con su cartel.
func _quest(p: Node3D, uid: String, target: String, look: String, label: String, x: float, y: float, z: float, echo: String = "") -> void:
	var q := Spot.new()
	q.look = look
	q.quest_id = StringName(target)
	q.label = label
	q.echo = echo
	kit.interact(p, q, uid, x, z, 0.0, y - kit.y(x, z))


func _gas(p: Node3D, x: float, z: float, side: float) -> void:
	var g := Gas.new()
	g.kind = "gas"
	g.size = Vector3(side, 1.6, side)
	_at(p, g, x, maxf(kit.y(x, z), WATER), z, "Gas")


func _fatuo(p: Node3D, name: String, points: Array, falso: bool, reveals: String = "") -> void:
	var f := Fatuo.new()
	var path := PackedVector3Array()
	for q: Vector2 in points:
		path.append(Vector3(q.x, maxf(kit.y(q.x, q.y), WATER) + 1.3, q.y) - p.position)
	f.path = path
	f.falso = falso
	if reveals != "":
		f.reveals = NodePath("../" + reveals)
	f.name = name
	f.position = path[0]
	p.add_child(f, true)


## Menhires caídos en ronda: la silueta de las piedras y de los altares.
func _ring(p: Node3D, model: String, x: float, z: float, r: float, n: int, scale: float = 1.0) -> void:
	for i in n:
		var a := TAU * i / n + 0.3
		var at := Vector2(x, z) + Vector2.from_angle(a) * r
		kit.piece(p, [model], at.x, at.y, RegionKit.face(at.x, at.y, x, z), Callable(), scale, -0.15)


func _on_deck_house(p: Node3D, model: String, x: float, z: float, tx: float, tz: float) -> void:
	var yaw := RegionKit.face(x, z, tx, tz)
	var node := kit.piece(p, [model], x, z, yaw, _house.bind(5.0, 4.5, 2.6), 0.62)
	node.position.y = DECK - p.position.y
	var back := Vector2(sin(yaw), cos(yaw))
	lantern_at(p, x - back.x * 3.4 + back.y * 2.0, z - back.y * 3.4 - back.x * 2.0)


func lantern_at(p: Node3D, x: float, z: float) -> void:
	var l := Lantern.new()
	_at(p, l, x, maxf(kit.y(x, z), DECK), z, "Farol")


# ------------------------------------------------------------------ Palafitos

func palafitos() -> Node3D:
	var p := _poi("MarjalPalafitos", 120, 150)
	clear(120, 150, 34.0)
	_deck(p, 120, 146, 16, 12) # muelle y plaza
	_deck(p, 103, 154, 12, 12) # cocina
	_deck(p, 137, 156, 12, 12) # hamacas
	_deck(p, 118, 170, 12, 12) # secadero
	_deck(p, 141, 137, 8, 8) # el bote de Ciro
	_walk(p, Vector2(122, 125), Vector2(121, 140), 3.0)
	_walk(p, Vector2(108, 150), Vector2(113, 148))
	_walk(p, Vector2(127, 151), Vector2(133, 154))
	_walk(p, Vector2(119, 152), Vector2(118, 165))
	_walk(p, Vector2(127, 141), Vector2(138, 137))
	_walk(p, Vector2(88, 150), Vector2(99, 152))
	_down(p, Vector2(122, 125), Vector2(122.3, 120), 3.0) # desde la calzada
	_down(p, Vector2(88, 150), Vector2(83, 150))
	_down(p, Vector2(112, 141), Vector2(106, 139))
	_down(p, Vector2(123.5, 173), Vector2(128, 176))
	_down(p, Vector2(137, 161.5), Vector2(137, 166.5))
	_on_deck_house(p, "casa_a", 101, 157, 113, 150)
	_on_deck_house(p, "casa_b", 140, 159, 126, 150)
	_on_deck_house(p, "casa_c", 116, 173, 120, 150)
	# El bote, el secadero de redes y el fuego de la cocina.
	_boat(p, 145, 134, 0.7)
	_mdl(p, "secadero", 122.6, DECK, 173.5)
	for q: Array in [["barril", 114, 141], ["caja", 126, 140.5], ["olla", 105, 151], ["mesa", 106.5, 155], ["cama", 140, 153], ["lena", 101, 150]]:
		var node := kit.piece(p, [q[0]], q[1], q[2], kit.rng.randf() * TAU)
		if node != null:
			node.position.y = DECK - p.position.y
			node.name = "puente_" + String(q[0])
	_spot_at("palafitos_muelle", 124, DECK, 143, 124, 130)
	_spot_at("palafitos_cocina", 106, DECK, 152, 101, 157)
	_spot_at("palafitos_hamaca", 134, DECK, 156, 118, 150)
	_spot_at("palafitos_barca", 141, DECK, 137, 145, 134)
	_spot_at("palafitos_secadero", 119, DECK, 169, 122, 173)
	for q: Array in [["ona", 124, 143], ["ciro", 141, 137.5], ["mara", 119, 169], ["beno", 116, 143], ["rufina", 121, 167]]:
		npc(p, q[0], q[1], q[2])
		(p.get_node("Npc_" + String(q[0])) as Node3D).position.y = DECK + 0.1 - p.position.y
	var n := Note.new()
	n.dialogue_id = &"nota_11"
	kit.interact(p, n, "nota_11", 114, 139.8, 0.0, DECK - kit.y(114, 139.8))
	_quest(p, "voz_ahogada_1", "voz_ahogada", "luz", "Encerrar la voz", 127.3, DECK, 146, "«Cerrá la puerta que entra agua. Cerrá, mamá.»")
	_quest(p, "voz_ahogada_2", "voz_ahogada", "luz", "Encerrar la voz", 93, DECK, 151, "«¿Trajiste la sal? Me prometiste la sal.»")
	_quest(p, "voz_ahogada_3", "voz_ahogada", "luz", "Encerrar la voz", 104, maxf(kit.y(104, 172), WATER - 0.4), 172, "«No estoy abajo. Estoy al lado tuyo.»")
	kit.shrine(p, "palafitos", "Santuario de Palafitos", 98, 142)
	kit.trigger(p, "palafitos", 120, 150, Vector3(64, 12, 60), "Palafitos")
	kit.chest(p, "palafitos_bajo", 137.5, 156, 0.6, "oculto", 16) # secreto: debajo de las tablas
	for q: Array in [["hierba", 90, 166], ["hierba", 150, 170], ["esencia", 108, 184]]:
		kit.resource(p, q[0], q[1], q[2])
	_glow_shrooms(p, 92, 132, 24, 5.0)
	_glow_shrooms(p, 150, 178, 24, 6.0)
	return p


func _boat(p: Node3D, x: float, z: float, yaw: float, sunk: float = 0.0) -> void:
	_mdl(p, "bote", x, WATER - 0.12 - sunk, z, yaw).rotation.z = sunk * 0.3


# ------------------------------------------------------------------ Árbol Madre

func arbol_madre() -> Node3D:
	var p := _poi("MarjalArbolMadre", 0, -130)
	clear(0, -130, 24.0)
	var foot := kit.y(0, -154)
	_mdl(p, "arbol_madre", 0, foot, -154)
	kit.light(p, CYAN, 3.0, 22.0, 0, -146, 6.0)
	for i in 8: # raíces que bajan del tronco
		var dir := Vector2.from_angle(-0.4 + PI * i / 7.0 + PI)
		_root(p, "raiz_alta", Vector2(dir.x * 5.0, -154 + dir.y * 5.0), Vector2(dir.x * 24.0, -150 + dir.y * 22.0))
	for i in 12: # el cerco de la arena, abierto al sur y a los costados
		var a := TAU * i / 12.0
		if i in [0, 3, 6, 9]:
			continue
		var from := Vector2(0, -130) + Vector2.from_angle(a - 0.22) * 24.0
		var to := Vector2(0, -130) + Vector2.from_angle(a + 0.22) * 24.0
		_root(p, "raiz_baja" if i % 2 == 0 else "raiz_alta", from, to)
	for q: Vector2 in [Vector2(-34, -150), Vector2(32, -156), Vector2(-26, -108), Vector2(36, -116)]:
		kit.scatter("arbol_pantano_a", q.x, q.y, 2.6)
		_glow_shrooms(p, q.x * 0.86, q.y + 3.0, 30, 6.0)
	kit.beam(p, Color(0.3, 0.95, 0.8), 0, -154, 24.0, 60.0, 4.0)
	var boss := Jefe.new()
	boss.spawner_id = &"marjal/madre"
	boss.enemy_ids.assign([&"madre_ecos"])
	boss.count = 1
	boss.level_min = 16
	boss.level_max = 16
	boss.radius = 1.0
	boss.elite_chance = 0.0
	boss.only_quest = &"m7_ecos"
	kit.add(p, boss, 0, -132, 0.0, 0.0, "Jefe_madre")
	kit.shrine(p, "arbol_madre", "Santuario de las Raíces", 4, -94)
	kit.trigger(p, "arbol_madre", 0, -130, Vector3(48, 14, 48), "Árbol Madre")
	kit.chest(p, "madre_cofre", -8, -147, 0.3, "raro", 18)
	return p


# ------------------------------------------------------------------ las tres piedras

func eco(i: int, x: float, z: float) -> Node3D:
	var p := _poi("MarjalEco%d" % i, x, z)
	clear(x, z, 9.0)
	_ring(p, "menhir", x, z, 6.5, 5, 0.8)
	var lines: Array = ["«…abajo del árbol… lo guarda con sus hijos…»", "«…no es tu voz la que vuelve…»", "«…el fragmento canta donde las raíces…»"]
	_quest(p, "piedra_eco_%d" % i, "piedra_eco", "inscripcion", "Escuchar la piedra de eco", x, kit.y(x, z), z, lines[i - 1])
	kit.beam(p, Color(0.3, 0.8, 1.0), x, z, 3.0, 34.0, 1.2)
	_glow_shrooms(p, x + 4.0, z - 4.0, 18, 3.5)
	var out: Vector2 = [Vector2(12, 4), Vector2(0, -12), Vector2(-12, -2)][i - 1]
	kit.spawner(p, "eco_%d" % i, x + out.x, z + out.y, ["espectro_pantano", "acechador_pantano"], 3, 13 + i, 15 + i, 5.0)
	kit.trigger(p, "piedra_eco_zona_%d" % i, x, z, Vector3(20, 8, 20), "Piedra de Eco")
	if i == 1:
		kit.shrine(p, "poniente", "Santuario del Poniente", -138, 46)
	if i == 3:
		kit.shrine(p, "levante", "Santuario del Levante", 138, -108)
		kit.chest(p, "eco_cofre", x + 8.0, z - 7.0, 2.0, "comun", 17)
	return p


# ------------------------------------------------------------------ Capilla Hundida

func capilla() -> Node3D:
	var c := Vector2(-120, -150)
	var p := _poi("MarjalCapilla", c.x, c.y)
	clear(c.x, c.y, 17.0)
	var hall := kit.piece(p, ["capilla"], c.x - 2.0, c.y - 6.0, PI + 0.2, _house.bind(8.0, 10.0, 5.0), 1.0, -1.3)
	hall.rotation.z = 0.07
	var tower := kit.piece(p, ["torre"], c.x + 11.0, c.y - 9.0, 0.0, func() -> Node3D: return kit.block(Vector3(3, 9, 3), "piedra_rustica"), 0.7, -2.4)
	tower.rotation.z = -0.12
	for i in 6:
		kit.piece(p, ["tumba_a" if i % 2 == 0 else "tumba_b"], c.x - 13.0 + i * 3.4, c.y + 5.0 + (i % 2) * 2.0, 0.2 * i, Callable(), 1.0, -0.35)
	_walk(p, Vector2(-120, -137), Vector2(-120, -148), 2.6)
	_down(p, Vector2(-120, -137), Vector2(-120, -132), 2.6)
	var n := Note.new()
	n.dialogue_id = &"nota_12"
	kit.interact(p, n, "nota_12", -118.9, -146, 0.0, DECK - kit.y(-118.9, -146))
	var g := PuzzleGlyphs.new()
	g.uid = &"marjal/capilla_glifos"
	g.order.assign([1, 2, 0])
	g.symbols.assign(["☼", "≈", "✝"])
	g.reveals.assign([NodePath("../capilla_cofre")])
	kit.add(p, g, -112, -146, PI, 0.0, "GlifosCapilla")
	kit.chest(p, "capilla_cofre", -110, -149, 2.4, "oculto", 18, 0.0, true)
	var inscr := Inscription.new()
	inscr.title = "Lápida del cura"
	inscr.text = "Primero cae el agua, después se reza, al final sale el sol. Así se abre lo que guardé."
	kit.interact(p, inscr, "capilla_lapida", -127, -143, 0.4)
	kit.shrine(p, "capilla", "Santuario de la Capilla", -106, -134)
	kit.trigger(p, "capilla_hundida", c.x, c.y, Vector3(38, 12, 38), "Capilla Hundida")
	kit.spawner(p, "capilla", c.x - 6.0, c.y + 8.0, ["espectro_pantano", "espectro_pantano", "hechicero_pantano"], 4, 16, 18, 8.0)
	kit.light(p, Color(0.5, 0.7, 1.0), 2.0, 16.0, c.x - 2.0, c.y - 4.0, 4.0)
	_glow_shrooms(p, -134, -156, 26, 6.0)
	return p


# ------------------------------------------------------------------ Alambique

func alambique() -> Node3D:
	var c := Vector2(-60, 120)
	var p := _poi("MarjalAlambique", c.x, c.y)
	clear(c.x, c.y, 12.0)
	_mdl(p, "alambique", c.x - 2.5, kit.y(c.x - 2.5, c.y - 2.0), c.y - 2.0)
	for q: Array in [["galpon", 7, 1], ["barril", -6, 3], ["barril", -5.4, 4.2], ["mesa_alquimia", 2, 5], ["lena", -6, -5]]:
		var node := kit.piece(p, [q[0]], c.x + q[1], c.y + q[2], RegionKit.face(q[1], q[2], 0, 0), Callable(), 0.8 if q[0] == "galpon" else 1.0)
		if node != null:
			clear(c.x + q[1], c.y + q[2], 2.0)
	campfire(p, c.x - 2.5, c.y + 1.2)
	_quest(p, "reparar_alambique", "reparar_alambique", "torno", "Colocar el serpentín", c.x + 0.5, kit.y(c.x + 0.5, c.y - 2.0), c.y - 2.0)
	var smoke_at := kit.group(p, "Humo")
	kit.smoke(smoke_at, c.x - 2.5, c.y - 2.0, 4.0, 20, 1.2)
	_shift(smoke_at, p)
	var sw := FlagSwitch.new()
	sw.flag = &"alambique_humea"
	sw.shown_when_true.assign([NodePath("../Humo")])
	sw.name = "Switch_alambique"
	p.add_child(sw, true)
	var n := Note.new()
	n.dialogue_id = &"nota_13"
	kit.interact(p, n, "nota_13", c.x + 3.6, c.y + 3.0)
	_spot_at("alambique_marjal", c.x + 1.0, kit.y(c.x + 1.0, c.y + 2.0), c.y + 2.0, c.x - 2.5, c.y - 2.0)
	kit.shrine(p, "alambique", "Santuario del Alambique", -48, 106)
	kit.trigger(p, "alambique_marjal", c.x, c.y, Vector3(26, 10, 26), "Alambique de Mara")
	kit.quest_spawner(p, "s7_alambique", "alambique", c.x - 3.0, c.y - 8.0, ["espectro_pantano"], 2, 15, 4.0)
	return p


# ------------------------------------------------------------------ Osario Flotante

func osario() -> Node3D:
	var p := _poi("MarjalOsario", 182, 46)
	_deck(p, 182, 46, 12, 12)
	_deck(p, 194, 52, 8, 8)
	_walk(p, Vector2(186, 34), Vector2(184, 42))
	_walk(p, Vector2(186, 49), Vector2(192, 51))
	_down(p, Vector2(186, 34), Vector2(186, 29))
	_down(p, Vector2(176, 46), Vector2(169, 46))
	for q: Array in [["huesos", 178, 43], ["calaveras", 179, 50], ["huesos", 186, 50], ["sarcofago", 178.5, 47], ["urna", 186, 42], ["calaveras", 195, 54]]:
		var node := kit.piece(p, [q[0]], q[1], q[2], kit.rng.randf() * TAU)
		if node != null:
			node.position.y = DECK - p.position.y
			node.name = "puente_" + String(q[0])
	for i in 12: # costillas que salen del agua
		var a := TAU * i / 12.0
		var at := Vector2(182, 46) + Vector2.from_angle(a) * 12.5
		if at.y < 38.0 or at.x < 172.0:
			continue
		_mdl(p, "costilla", at.x, WATER - 0.4, at.y, PI - a) # curvada hacia el centro
	_quest(p, "serpentin_osario", "serpentin_osario", "carga", "Recuperar el serpentín", 181, DECK, 49)
	kit.chest(p, "osario_cofre", 195.5, 51.5, -1.0, "raro", 17, DECK - kit.y(195.5, 51.5))
	kit.light(p, Color(0.55, 1.0, 0.55), 2.0, 16.0, 182, 46, 4.0)
	kit.trigger(p, "osario_flotante", 182, 46, Vector3(30, 10, 30), "Osario Flotante")
	kit.spawner(p, "osario", 168, 60, ["esbirro_oseo_pantano", "esbirro_oseo_pantano", "espectro_pantano"], 4, 14, 16, 5.0)
	return p


# ------------------------------------------------------------------ entre medio

func barcas() -> Node3D:
	var p := _poi("MarjalBarcas", -40, 30)
	clear(-40, 30, 8.0)
	for q: Array in [[-48, 24, 0.4, 0.3], [-33, 22, 2.0, 0.0], [-46, 38, 1.1, 0.5], [-30, 37, 2.7, 0.15], [-52, 31, 0.0, 0.7]]:
		_boat(p, q[0], q[1], q[2], q[3])
	kit.piece(p, ["cartel"], -36, 27, 0.6)
	var inscr := Inscription.new()
	inscr.title = "Tabla de los barqueros"
	inscr.text = "Los fuegos que van despacio y esperan, llevan a algo. El amarillo que corre no espera a nadie: se ríe."
	kit.interact(p, inscr, "barcas_tabla", -37, 28, 0.6)
	kit.shrine(p, "cruce_marjal", "Santuario de las Tres Calzadas", 26, 4)
	kit.chest(p, "barca_hundida", -52.5, 29, 1.0, "oculto", 15) # secreto: en la barca que más se hundió
	kit.resource(p, "hierba", -28, 44)
	kit.resource(p, "mineral", -56, 20)
	kit.trigger(p, "barcas_varadas", -40, 30, Vector3(30, 8, 30), "Barcas Varadas")
	lantern(p, -37, 33)
	return p


func hongal() -> Node3D:
	var p := _poi("MarjalHongal", -170, -62)
	for i in 7:
		var at := Vector2(-170, -62) + Vector2.from_angle(i * 0.9 + 0.5) * (8.0 + (i % 3) * 6.0)
		_glow_shrooms(p, at.x, at.y, 36, 5.0, i % 2 == 0)
		var h := 3.0 + (i % 4) * 1.8
		_mdl(p, "hongo_coloso", at.x + 1.5, kit.y(at.x + 1.5, at.y - 1.0), at.y - 1.0, i * 1.3, Vector3.ONE * (0.7 + (i % 4) * 0.2))
	# El árbol hueco: la corteza es mentira.
	var wall := SecretWall.new()
	wall.size = Vector3(2.0, 2.4, 0.3)
	wall.reveals.assign([NodePath("../hongal_cofre")])
	kit.interact(p, wall, "hongal_hueco", -182, -68, 0.0)
	_mdl(p, "tronco_hueco", -182, kit.y(-182, -69.4), -69.4)
	kit.chest(p, "hongal_cofre", -182, -69.6, PI, "oculto", 19, 0.0, true)
	kit.shrine(p, "hongal", "Santuario del Hongal", -158, -58)
	_gas(p, -178, -48, 9.0)
	_gas(p, -158, -76, 8.0)
	kit.spawner(p, "hongal", -176, -56, ["invocador_pantano", "acechador_pantano", "acechador_pantano"], 4, 17, 19, 8.0)
	for q: Array in [["esencia", -188, -56], ["hierba", -160, -46], ["hierba", -170, -82]]:
		kit.resource(p, q[0], q[1], q[2])
	kit.trigger(p, "gran_hongal", -170, -62, Vector3(44, 10, 44), "Gran Hongal")
	return p


func campanario() -> Node3D:
	var p := _poi("MarjalCampanario", 44, 84)
	var tower := kit.piece(p, ["torre_vigia"], 40, 82, 0.4, func() -> Node3D: return kit.block(Vector3(3, 9, 3), "madera_viga"), 1.2, -1.6)
	tower.rotation.z = 0.16
	_walk(p, Vector2(52, 84), Vector2(44, 88), 2.6)
	_down(p, Vector2(52, 84), Vector2(56, 84), 2.6)
	_deck(p, 42, 90, 8, 8)
	kit.chest(p, "campanario_cofre", 40, 91, 2.6, "comun", 16, DECK - kit.y(40, 91))
	kit.light(p, Color(1.0, 0.7, 0.35), 2.2, 16.0, 41, 83, 9.0)
	var inscr := Inscription.new()
	inscr.title = "Campana partida"
	inscr.text = "La última vez que sonó, el agua contestó con la misma campanada. Desde entonces nadie la toca."
	kit.interact(p, inscr, "campana", 44, 90, 0.0, DECK - kit.y(44, 90))
	kit.trigger(p, "campanario_ahogado", 44, 86, Vector3(24, 10, 20), "Campanario Ahogado")
	kit.spawner(p, "campanario", 62, 96, ["acechador_pantano"], 4, 13, 15, 5.0)
	return p


func raiz_hueca() -> Node3D:
	var p := _poi("MarjalRaizHueca", -112, 152)
	clear(-112, 152, 10.0)
	for i in 4:
		_root(p, "raiz_alta", Vector2(-120 + i, 146 + i * 3.4), Vector2(-104 - i * 0.5, 146 + i * 3.4))
	var wall := SecretWall.new()
	wall.size = Vector3(3.2, 2.6, 0.3)
	wall.reveals.assign([NodePath("../raiz_cofre")])
	kit.interact(p, wall, "raiz_pared", -112, 157.5, 0.0)
	kit.chest(p, "raiz_cofre", -112, 160, 0.0, "oculto", 17, 0.0, true)
	_glow_shrooms(p, -112, 154, 30, 4.0)
	kit.note(p, "pista_pared", -108, 148)
	kit.trigger(p, "raiz_hueca", -112, 152, Vector3(24, 10, 24), "Raíz Hueca")
	kit.spawner(p, "raiz", -100, 164, ["guardian_pantano"], 1, 17, 18, 3.0)
	kit.resource(p, "esencia", -122, 164)
	return p


func pescadores() -> Node3D:
	var p := _poi("MarjalPescadores", 82, -80)
	clear(82, -80, 11.0)
	kit.piece(p, ["tienda"], 78, -84, 0.7)
	kit.piece(p, ["tienda"], 88, -83, -0.6)
	campfire(p, 82, -78)
	for q: Array in [["barril", 85, -75], ["caja", 77, -76], ["costal", 76, -79], ["carro", 90, -76]]:
		prop(p, q[0], q[1], q[2])
	_boat(p, 70, -88, 1.9, 0.3)
	kit.chest(p, "pescadores_cofre", 78, -86, 0.7, "comun", 15)
	var inscr := Inscription.new()
	inscr.title = "Cuaderno mojado"
	inscr.text = "Día nueve. Ramiro siguió la luz amarilla. Lo llamamos y contestó desde dos lados a la vez."
	inscr.book = true
	kit.interact(p, inscr, "cuaderno_pescador", 84, -81)
	kit.spawner(p, "pescadores", 82, -82, ["hechicero_pantano", "acechador_pantano", "espectro_pantano"], 4, 15, 17, 7.0)
	kit.trigger(p, "pescadores", 82, -80, Vector3(26, 8, 26), "Campamento de los Pescadores")
	return p


func lloronas() -> Node3D:
	var p := _poi("MarjalLloronas", -40, -62)
	clear(-40, -62, 10.0)
	_ring(p, "estatua_llorona", -40, -62, 7.5, 6)
	var g := PuzzleGlyphs.new()
	g.uid = &"marjal/lloronas_glifos"
	g.order.assign([2, 0, 1])
	g.symbols.assign(["☾", "✦", "▲"])
	g.reveals.assign([NodePath("../lloronas_cofre")])
	kit.add(p, g, -40, -62, 0.0, 0.0, "GlifosLloronas")
	kit.chest(p, "lloronas_cofre", -40, -66, PI, "oculto", 18, 0.0, true)
	var inscr := Inscription.new()
	inscr.title = "Pedestal de las lloronas"
	inscr.text = "Lloraron primero al monte, después a la luna, por último a la estrella."
	kit.interact(p, inscr, "lloronas_pedestal", -35, -58, 0.0)
	kit.light(p, Color(0.6, 0.85, 1.0), 1.6, 12.0, -40, -62, 3.0)
	kit.trigger(p, "lloronas", -40, -62, Vector3(22, 8, 22), "Ronda de las Lloronas")
	return p


func faro_fatuo() -> Node3D:
	var p := _poi("MarjalFaroFatuo", 120, -186)
	clear(120, -186, 9.0)
	_ring(p, "columna_a", 120, -186, 6.0, 4)
	brazier(p, 120, -186, 0.0, Color(0.3, 1.0, 0.75), 3.5)
	kit.beam(p, Color(0.3, 1.0, 0.75), 120, -186, 3.0, 40.0, 1.6)
	kit.chest(p, "fatuo_cofre", 124, -188, -0.8, "oculto", 20, 0.0, true)
	_fatuo(p, "FuegoVerdadero", [Vector2(142, -112), Vector2(136, -136), Vector2(128, -160), Vector2(122, -182)], false, "fatuo_cofre")
	kit.trigger(p, "faro_fatuo", 120, -186, Vector3(20, 8, 20), "Faro de los Fatuos")
	kit.spawner(p, "faro", 132, -176, ["espectro_pantano", "invocador_pantano"], 3, 18, 20, 5.0)
	kit.resource(p, "esencia", 110, -190)
	return p


# ------------------------------------------------------------------ entrada, caminos, aguas, fieras

func paso() -> Node3D:
	var p := Paso.new()
	p.name = "MarjalPaso"
	p.position = Vector3(232, kit.y(232, 14), 14)
	clear(232, 14, 8.0)
	for side: float in [-1.0, 1.0]:
		brazier(p, 230, 14 + side * 4.6, 0.0, Color(0.4, 1.0, 0.75), 2.4)
	_mdl(p, "portico", 236, kit.y(236, 14), 14, PI * 0.5)
	# Mientras la Ciudad no tenga su desfiladero: empalizada y portal de vuelta.
	var closed := kit.group(p, "Barricada_vuelta")
	for i in 6:
		var z := 4.0 + i * 4.0
		_mdl(closed, "empalizada", 238, kit.y(238, z), z, PI * 0.5)
	var gate := Portal.new()
	gate.target = &"ciudad"
	gate.target_entry = &"marjal"
	kit.interact(closed, gate, "paso_ciudad", 236.2, 14, PI * 0.5)
	# Sin permiso de la Orden no se cruza, tampoco a pie.
	var bars := kit.group(p, "Barricada_orden")
	for i in 4:
		var z := 8.0 + i * 4.0
		_mdl(bars, "reja_paso", 250, kit.y(250, z), z, PI * 0.5)
	_shift(closed, p)
	_shift(bars, p)
	var sw := FlagSwitch.new()
	sw.flag = &"puerta_oeste"
	sw.hidden_when_true.assign([NodePath("../Barricada_orden")])
	sw.name = "Switch_orden"
	p.add_child(sw, true)
	kit.shrine(p, "entrada_marjal", "Santuario del Desfiladero", 184, 4)
	kit.piece(p, ["cartel"], 180, 21, RegionKit.face(180, 21, 190, 14))
	kit.trigger(p, "paso_marjal", 214, 14, Vector3(30, 10, 24), "Paso del Marjal")
	return p


## Faroles y los fuegos fatuos que engañan, a lo largo de las calzadas.
func caminos() -> Node3D:
	var p := Node3D.new()
	p.name = "MarjalCaminos"
	for q: Vector2 in [Vector2(160, 21), Vector2(104, 9), Vector2(62, -15), Vector2(27, -4), Vector2(-40, 34), Vector2(-92, 46),
			Vector2(143, 62), Vector2(130, 106), Vector2(5, -76), Vector2(-118, -30), Vector2(96, -88), Vector2(-52, 66)]:
		lantern(p, q.x, q.y)
	for q: Array in [[Vector2(96, 2), Vector2(88, 18), Vector2(91, 32), Vector2(90, 40)],
			[Vector2(-70, 36), Vector2(-76, 8), Vector2(-84, -18), Vector2(-86, -40)],
			[Vector2(-126, -92), Vector2(-146, -100), Vector2(-160, -118)]]:
		_fatuo(p, "FuegoRisueno", q, true)
	_gas(p, 90, 42, 10.0)
	_gas(p, -86, -40, 12.0)
	_gas(p, -163, -122, 9.0)
	_gas(p, 34, -100, 9.0)
	_gas(p, -20, 80, 11.0)
	_gas(p, 40, 140, 9.0)
	for q: Array in [["hierba", -20, 46], ["hierba", 36, -62], ["esencia", 90, 52], ["mineral", 110, -40], ["hierba", -90, -100],
			["mineral", -130, 70], ["hierba", 160, 90], ["esencia", -86, -52], ["hierba", 60, 120], ["mineral", -30, -190]]:
		kit.resource(p, q[0], q[1], q[2])
	for q: Vector2 in [Vector2(70, 6), Vector2(-10, 44), Vector2(-100, -60), Vector2(130, 40), Vector2(40, 130), Vector2(-60, 90)]:
		_glow_shrooms(p, q.x, q.y, 22, 4.5)
	return p


func aguas() -> Node3D:
	var p := Node3D.new()
	p.name = "MarjalAguas"
	for pool: Array in info.get("pools", []):
		var a := Negra.new()
		a.radius = float(pool[2])
		_at(p, a, float(pool[0]), WATER - 1.0, float(pool[1]), "AguaNegra")
	return p


func patrullas() -> Node3D:
	var p := Node3D.new()
	p.name = "PatrullasMarjal"
	var i := 0
	for q: Array in [[150, -20, ["acechador_pantano"], 4, 12], [104, 46, ["espectro_pantano", "acechador_pantano"], 3, 13],
			[32, 62, ["espectro_pantano", "espectro_pantano", "invocador_pantano"], 4, 14], [-4, 96, ["acechador_pantano"], 4, 14],
			[-96, 70, ["esbirro_oseo_pantano", "espectro_pantano"], 4, 15], [-150, 100, ["guardian_pantano", "acechador_pantano"], 3, 16],
			[-176, 4, ["espectro_pantano", "hechicero_pantano"], 3, 17], [-80, -96, ["invocador_pantano", "esbirro_oseo_pantano"], 4, 17],
			[-70, -186, ["espectro_pantano"], 4, 19], [50, -188, ["acechador_pantano", "hechicero_pantano"], 4, 19],
			[180, -150, ["guardian_pantano", "espectro_pantano"], 3, 19], [186, -60, ["espectro_pantano", "acechador_pantano"], 4, 16],
			[170, 110, ["acechador_pantano"], 4, 13], [60, 186, ["espectro_pantano", "invocador_pantano"], 3, 15],
			[-44, 190, ["esbirro_oseo_pantano"], 4, 16], [44, -44, ["espectro_pantano"], 3, 14]]:
		kit.spawner(p, "patrulla_%d" % i, q[0], q[1], q[2], q[3], q[4], int(q[4]) + 2, 7.0)
		i += 1
	return p
