class_name PoiCordillera
extends PoiValle
## Los lugares de la Cordillera de Cristal. Lo nuevo sale de tools/arte/cordillera.py; lo demás, de los kits que ya hay.

const ARTE := "res://assets/regions/cordillera/"
const NAT := "res://assets/models/nat/"
const Muro := preload("res://src/world/build/poi_cordillera_muro.gd")
const Cristal := preload("res://src/world/build/poi_cordillera_cristal.gd")
const Coro := preload("res://src/world/build/poi_cordillera_coro.gd")
const Suelo := preload("res://src/world/build/poi_cordillera_suelo.gd")


func todo() -> Array[Node3D]:
	var out: Array[Node3D] = [paso(), refugio(), lago(), grave(), medio(), agudo(), ingravido(), expedicion(), corona(),
		mirador(), cuencos(), gruta(), caravana(), afinadores(), campanas(), cairns(), arco()]
	out.append_array([patrullas(), nieve(), fauna()])
	return out


func _lugar(nombre: String, x: float, z: float) -> Node3D:
	return _poi("Cordillera" + nombre, x, z)


func _nivel(x: float, z: float) -> int:
	return clampi(21 + int((kit.y(x, z) - 20.0) / 10.0), 21, 31)


func _modelo(p: Node3D, ruta: String, x: float, z: float, yaw: float = 0.0, escala: float = 1.0, dy: float = 0.0) -> Node3D:
	var n := (load(ruta) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D
	n.scale = Vector3.ONE * escala
	return kit.add(p, n, x, z, yaw, dy, ruta.get_file().get_basename())


func _suelo(p: Node3D, x: float, z: float, radio: float, gravedad: float, patina: bool) -> void:
	var s := Suelo.new()
	s.radio = radio
	s.gravedad = gravedad
	s.patina = patina
	kit.add(p, s, x, z, 0.0, 0.0, "Suelo")


func _oculto(p: Node3D, uid: String, x: float, z: float, dy: float = 0.0) -> void:
	kit.chest(p, "secreto_" + uid, x, z, kit.rng.randf() * TAU, "oculto", _nivel(x, z), dy, true)


func _recursos(p: Node3D, kind: String, x: float, z: float, n: int, r: float) -> void:
	for i in n:
		var q := Vector2(x, z) + Vector2.from_angle(TAU * i / n + 0.7) * r
		kit.resource(p, kind, q.x, q.y)


func _campamento(p: Node3D, id: String, x: float, z: float, quienes: Array, cuantos: int) -> void:
	kit.spawner(p, id, x, z, quienes, cuantos, _nivel(x, z), _nivel(x, z) + 1, 6.0)


func paso() -> Node3D:
	var p := _lugar("Paso", -224, -14)
	var muro := Muro.new()
	muro.flag = &"puerta_este"
	muro.aviso = "La nieve cerró el paso de la Cordillera."
	kit.add(p, muro, -247, -14, PI * 0.5, -0.3, "Muro")
	kit.piece(p, ["cartel"], -228, -6, RegionKit.face(-228, -6, -250, -14))
	lantern(p, -228, -22)
	lantern(p, -212, -6)
	_modelo(p, ARTE + "arco_hielo.glb", -214, -10, PI * 0.5 + 0.35, 1.15, -0.4)
	kit.shrine(p, "paso", "Santuario del Paso", -220, -4)
	kit.trigger(p, "paso_cordillera", -224, -14, Vector3(34, 14, 26), "Paso de la Escarcha")
	return p


func refugio() -> Node3D:
	var p := _lugar("Refugio", -40, 170)
	clear(-40, 170, 20.0)
	building(p, ["casa_a"], -48, 182, -40, 170, Vector3(7, 3.0, 6), 0.9)
	building(p, ["casa_b"], -28, 182, -38, 168, Vector3(6, 3.0, 6), 0.8)
	campfire(p, -38, 172)
	npc(p, "tadeo", -41, 171)
	spot("refugio_escarcha_hogar", -40.0, 173.0, -38, 172)
	spot("refugio_escarcha_puerta", -44.0, 174.0, -40, 150)
	spot("refugio_escarcha_catre", -46.0, 177.0, -38, 172)
	for q: Array in [["lena", -50, 172], ["lena", -51, 174], ["barril", -32, 176], ["caja", -30, 175], ["mesa", -34, 170], ["silla", -33, 171]]:
		kit.piece(p, [q[0]], q[1], q[2], kit.rng.randf() * TAU)
	# cristal_cantor_N → orden (grave a agudo): puestos para que haya que mirar el tamaño.
	for q: Array in [[1, 1, -54.0, 162.0], [2, 0, -50.0, 158.0], [3, 2, -45.0, 156.0]]:
		var c := Coro.new()
		c.orden = q[1]
		c.quest_id = &"cristal_cantor"
		kit.interact(p, c, "cristal_cantor_%d" % q[0], q[2], q[3])
	kit.note(p, "nota_14", -44, 178.5)
	lantern(p, -33, 162)
	lantern(p, -50, 168)
	kit.shrine(p, "refugio", "Santuario del Refugio", -58, 182)
	kit.beam(p, Color(1.0, 0.6, 0.25), -38, 172, 3.0, 30.0, 0.8)
	kit.trigger(p, "refugio_escarcha", -40, 170, Vector3(40, 14, 36), "Refugio de Escarcha")
	return p


func lago() -> Node3D:
	var p := _lugar("LagoEspejo", 90, 60)
	clear(90, 60, 30.0)
	_modelo(p, ARTE + "lago_hielo.glb", 90, 60)
	_suelo(p, 90, 60, 29.0, 1.0, true)
	for i in 7:
		var a := TAU * i / 7.0 + 0.4
		_modelo(p, NAT + "roca_%s.glb" % ["a", "b", "f"][i % 3], 90 + cos(a) * 32.5, 60 + sin(a) * 32.5, a, 0.9, -0.3)
	_modelo(p, NAT + "cristal_gigante.glb", 90, 60, 0.6, 0.8, -0.3)
	_oculto(p, "lago", 71, 41)
	_recursos(p, "esencia", 90, 60, 4, 34.0)
	kit.shrine(p, "lago", "Santuario del Lago Espejo", 104, 94)
	kit.trigger(p, "lago_espejo", 90, 60, Vector3(62, 14, 62), "Lago Espejo")
	_campamento(p, "lago", 122, 44, ["acechador_hielo", "acechador_hielo", "espectro_hielo"], 4)
	return p


func _grande(p: Node3D, n: int, x: float, z: float, tono: int, color: Color) -> void:
	var c := Cristal.new()
	c.target_tone = tono
	c.quest_id = &"cristal_afinar"
	clear(x, z, 4.0)
	kit.interact(p, c, "cristal_%d" % n, x, z)
	kit.beam(p, color, x, z, 4.0, 45.0, 1.4)
	for i in 3:
		var a := TAU * i / 3.0 + 0.9
		_modelo(p, NAT + "cristal_gigante.glb", x + cos(a) * 8.0, z + sin(a) * 8.0, a, 0.45 + 0.08 * i, -0.4)


func grave() -> Node3D:
	var p := _lugar("CristalGrave", -150, 40)
	_grande(p, 1, -150, 40, 1, Color(0.3, 0.85, 1.0))
	kit.note(p, "nota_16", -145, 44)
	kit.shrine(p, "grave", "Santuario del Cristal Grave", -140, 52)
	kit.trigger(p, "cristal_grave", -150, 40, Vector3(24, 14, 24), "El Cristal Grave")
	_campamento(p, "grave", -158, 34, ["guardian_hielo", "acechador_hielo"], 3)
	return p


func medio() -> Node3D:
	var p := _lugar("CristalMedio", 30, -40)
	_grande(p, 2, 30, -44, 3, Color(0.65, 0.45, 1.0))
	kit.shrine(p, "medio", "Santuario del Cristal Medio", 44, -30)
	kit.trigger(p, "cristal_medio", 30, -42, Vector3(24, 14, 24), "El Cristal Medio")
	_campamento(p, "medio", 22, -48, ["hechicero_hielo", "guardian_hielo"], 3)
	_recursos(p, "mineral", 30, -42, 3, 11.0)
	return p


func agudo() -> Node3D:
	var p := _lugar("CristalAgudo", 160, -70)
	_grande(p, 3, 162, -72, 4, Color(0.3, 0.85, 1.0))
	kit.shrine(p, "agudo", "Santuario del Cristal Agudo", 140, -66)
	kit.trigger(p, "cristal_agudo", 160, -70, Vector3(24, 14, 24), "El Cristal Agudo")
	_campamento(p, "agudo", 168, -64, ["espectro_hielo", "hechicero_hielo", "guardian_hielo"], 4)
	return p


func ingravido() -> Node3D:
	var p := _lugar("Ingravido", -120, -110)
	clear(-120, -110, 22.0)
	_suelo(p, -120, -110, 30.0, 0.35, false)
	# Tres roquedales cada vez más altos: con un tercio de gravedad el salto llega a casi 6 m.
	var base := kit.y(-124, -112)
	for q: Array in [[-116.0, -106.0, 3.6], [-124.0, -112.0, 7.8], [-118.0, -121.0, 12.0]]:
		_modelo(p, ARTE + "plataforma.glb", q[0], q[1], kit.rng.randf() * TAU, 1.0, base + float(q[2]) - kit.y(q[0], q[1]))
	kit.chest(p, "ingravido_cofre", -118, -121, 0.4, "raro", 28, base + 12.0 - kit.y(-118, -121))
	for q: Array in [[-138, -100, 9.0, 1.6], [-102, -124, 14.0, 2.2], [-134, -128, 18.0, 1.2], [-106, -96, 11.0, 1.0], [-124, -90, 16.0, 1.4], [-144, -116, 24.0, 2.6]]:
		_modelo(p, NAT + "roca_flotante_%s.glb" % ["a", "b"][int(q[2]) % 2], q[0], q[1], kit.rng.randf() * TAU, q[3], q[2])
	kit.light(p, Color(0.6, 0.5, 1.0), 2.2, 30.0, -120, -110, 8.0)
	kit.trigger(p, "campo_ingravido", -120, -110, Vector3(56, 30, 56), "Campo Ingrávido")
	_campamento(p, "ingravido", -132, -108, ["espectro_hielo", "espectro_hielo", "hechicero_hielo"], 4)
	_recursos(p, "esencia", -120, -110, 4, 17.0)
	return p


func expedicion() -> Node3D:
	var p := _lugar("Expedicion", 170, 120)
	clear(170, 120, 16.0)
	for t: Array in [[-7, -5, 0.7], [6, -7, -0.4], [9, 5, -1.7]]:
		kit.piece(p, ["tienda"], 170 + t[0], 120 + t[1], t[2])
	kit.piece(p, ["fogata"], 170, 120)
	for q: Array in [["carro", -4, 8], ["caja", 3, 6], ["caja", 4, 7], ["barril", -8, 4], ["mesa", 2, -3], ["herramientas", -3, -8]]:
		kit.piece(p, [q[0]], 170 + q[1], 120 + q[2], kit.rng.randf() * TAU)
	for q: Array in [[-7, -5], [6, -7], [0, 1], [-5, 9], [10, 0]]:
		_modelo(p, ARTE + "nieve.glb", 170 + q[0], 120 + q[1], kit.rng.randf() * TAU, 0.8)
	kit.quest(p, "diario_nieve", "papeles", 172.5, 116.5)
	kit.note(p, "nota_15", 166, 124)
	lantern(p, 168, 112)
	kit.chest(p, "expedicion_cofre", 180, 126, -2.2, "comun", 26)
	kit.quest_spawner(p, "s9_expedicion", "acechadores", 162, 112, ["acechador_hielo"], 3, 26, 5.0)
	kit.shrine(p, "expedicion", "Santuario de la Expedición", 148, 108)
	kit.trigger(p, "expedicion_perdida", 170, 120, Vector3(36, 12, 36), "La Expedición Perdida")
	return p


func corona() -> Node3D:
	var p := _lugar("Corona", 0, -200)
	clear(0, -200, 26.0)
	var muro := Muro.new()
	muro.mision = &"m8_cristal"
	muro.paso = &"cristales"
	muro.aviso = "Afiná los tres cristales para abrir el camino a la cumbre."
	kit.add(p, muro, 0, -172, 0.0, -0.3, "Muro")
	for i in 16:
		var a := TAU * i / 16.0
		if absf(angle_difference(a, PI * 0.5)) < 0.4:
			continue
		_modelo(p, NAT + "cristal_gigante.glb", cos(a) * 29.0, -200 + sin(a) * 29.0, a, 0.55 + 0.25 * (i % 3), -0.5)
	kit.quest_spawner(p, "m8_cristal", "coloso", 0, -204, ["coloso_prismatico"], 1, 28, 1.0)
	kit.chest(p, "corona_cofre", 0, -220, PI, "raro", 30)
	kit.beam(p, Color(0.75, 0.55, 1.0), 0, -224, 4.0, 90.0, 4.0)
	kit.light(p, Color(0.55, 0.6, 1.0), 2.0, 36.0, 0, -200, 12.0)
	kit.shrine(p, "corona", "Santuario de la Corona", 8, -160)
	kit.trigger(p, "corona_prismatica", 0, -200, Vector3(44, 16, 44), "Corona Prismática")
	return p


func mirador() -> Node3D:
	var p := _lugar("Mirador", 150, -150)
	_menhir(p, 156, -154, 3.2)
	_menhir(p, 146, -157, 2.4)
	lantern(p, 148, -146)
	kit.piece(p, ["mesa"], 152, -151)
	_oculto(p, "mirador", 158, -158)
	kit.trigger(p, "mirador_aurora", 150, -150, Vector3(22, 12, 22), "Mirador de la Aurora")
	_campamento(p, "mirador", 140, -144, ["acechador_hielo"], 3)
	return p


func cuencos() -> Node3D:
	var p := _lugar("Cuencos", 70, 140)
	for i in 6: # seis cuencos limpios, uno por cada uno de los que subieron
		var a := TAU * i / 6.0
		_modelo(p, "res://assets/models/env/cripta/urna.glb", 70 + cos(a) * 3.4, 140 + sin(a) * 3.4, a, 0.7)
	_menhir(p, 70, 140, 2.8)
	_oculto(p, "cuencos", 76, 146)
	_recursos(p, "hierba", 70, 140, 3, 8.0)
	kit.trigger(p, "los_cuencos", 70, 140, Vector3(20, 10, 20), "Los Seis Cuencos")
	return p


func gruta() -> Node3D:
	var p := _lugar("Gruta", -186, -60)
	for i in 3:
		_modelo(p, ARTE + "arco_hielo.glb", -183.0 - i * 3.0, -58.0 - i * 2.0, 0.98, 1.25 - 0.1 * i, -0.5)
	kit.light(p, Color(0.3, 0.7, 1.0), 2.4, 16.0, -188, -62, 2.6)
	var cofre := kit.chest(p, "secreto_gruta", -195, -68, 1.0, "oculto", 27, 0.0, true)
	var pared := SecretWall.new()
	pared.reveals = [NodePath("../" + String(cofre.name))] as Array[NodePath]
	kit.interact(p, pared, "gruta_pared", -192.4, -65.4, -0.98)
	_recursos(p, "mineral", -186, -60, 4, 8.0)
	kit.trigger(p, "gruta_azul", -186, -60, Vector3(22, 10, 22), "La Gruta Azul")
	_campamento(p, "gruta", -176, -52, ["guardian_hielo", "espectro_hielo"], 3)
	return p


func caravana() -> Node3D:
	var p := _lugar("Caravana", -120, 60)
	for q: Array in [["carro", -122, 58], ["carro", -117, 63], ["caja", -119, 57], ["caja", -124, 62], ["barril", -116, 59], ["rueda", -121, 65], ["costal", -125, 57]]:
		kit.piece(p, [q[0]], q[1], q[2], kit.rng.randf() * TAU)
	for q: Array in [[-122, 58], [-117, 63], [-125, 64]]:
		_modelo(p, ARTE + "nieve.glb", q[0], q[1], kit.rng.randf() * TAU, 1.1)
	_oculto(p, "caravana", -126, 66)
	kit.trigger(p, "caravana_enterrada", -120, 60, Vector3(20, 10, 20), "Caravana Enterrada")
	_campamento(p, "caravana", -116, 52, ["acechador_hielo", "acechador_hielo", "espectro_hielo"], 3)
	return p


func afinadores() -> Node3D:
	var p := _lugar("Afinadores", 96, -112)
	for q: Array in [["columna_a", 92, -116], ["columna_b", 101, -116], ["columna_caida", 98, -106], ["altar_antiguo", 96, -112], ["arco", 96, -120]]:
		kit.piece(p, [q[0]], q[1], q[2], 0.2)
	var libro := Inscription.new()
	libro.title = "Regla de los afinadores"
	libro.text = "Un cristal por cada cosa que no queremos que caiga. El grave sostiene la nieve, el medio la roca, el agudo el cielo."
	kit.interact(p, libro, "regla_afinadores", 93, -109, 0.7)
	_oculto(p, "afinadores", 103, -119)
	kit.trigger(p, "casa_afinadores", 96, -112, Vector3(24, 12, 24), "Casa de los Afinadores")
	_campamento(p, "afinadores", 90, -104, ["hechicero_hielo", "guardian_hielo", "espectro_hielo"], 3)
	return p


func campanas() -> Node3D:
	var p := _lugar("Campanas", -70, 90)
	for i in 5:
		_modelo(p, ARTE + "cristal_cantor.glb", -78.0 + i * 1.7, 90.0 + sin(i * 1.4) * 2.0, i * 1.1, 0.7 + i * 0.2)
	_recursos(p, "esencia", -74, 90, 3, 7.0)
	kit.trigger(p, "campanas_viento", -72, 90, Vector3(18, 10, 18), "Campanas de Viento")
	return p


func cairns() -> Node3D:
	var p := _lugar("Cairns", 186, 20)
	for i in 7:
		var a := TAU * i / 7.0
		_menhir(p, 186 + cos(a) * 6.0, 20 + sin(a) * 6.0, 1.2 + (i % 3) * 0.7)
	_oculto(p, "cairns", 192, 14)
	kit.trigger(p, "cairns", 186, 20, Vector3(20, 10, 20), "Los Mojones")
	_campamento(p, "cairns", 182, 26, ["guardian_hielo", "guardian_hielo"], 3)
	return p


func arco() -> Node3D:
	var p := _lugar("ArcoHelado", -62, -38)
	_modelo(p, ARTE + "arco_hielo.glb", -62, -38, RegionKit.face(-62, -38, -66, -64), 1.3, -0.4)
	_oculto(p, "arco", -54, -32)
	kit.trigger(p, "arco_helado", -62, -38, Vector3(16, 12, 16), "Arco Helado")
	return p


## Manadas y bandas sueltas por los caminos, lejos de santuarios (region_assembler las corre si hace falta).
func patrullas() -> Node3D:
	var p := Node3D.new()
	p.name = "PatrullasCordillera"
	var i := 0
	for q: Array in [[-178, 46], [-120, 138], [20, 158], [60, 122], [110, 168], [128, 30], [66, -6], [104, -54], [-90, -30],
			[-138, -20], [-84, -78], [10, -76], [52, -124], [-20, -146], [-96, 82], [-2, 120], [40, 30], [-20, 20], [150, -110], [-190, 120]]:
		var quienes: Array = [["acechador_hielo", "acechador_hielo"], ["guardian_hielo", "acechador_hielo"], ["espectro_hielo", "hechicero_hielo"]][i % 3]
		kit.spawner(p, "ruta_%d" % i, q[0], q[1], quienes, 3, _nivel(q[0], q[1]), _nivel(q[0], q[1]) + 1, 8.0)
		i += 1
	return p


## Nieve acumulada contra los bordes de los caminos.
func nieve() -> Node3D:
	var p := Node3D.new()
	p.name = "CordilleraNieve"
	for nombre: String in roads:
		var pts: Array = roads[nombre]["points"]
		for k in range(4, pts.size(), 9):
			var a := Vector2(pts[k][0], pts[k][2])
			var lado := (a - Vector2(pts[k - 1][0], pts[k - 1][2])).orthogonal().normalized() * (float(roads[nombre]["half"]) + 2.6)
			var q := a + lado * (1.0 if k % 2 else -1.0)
			if absf(q.x) > 225.0 or q.distance_to(Vector2(0, -200)) < 34.0 or kit.data.normal_at(q.x, q.y).y < 0.85:
				continue
			var m := _modelo(p, ARTE + "nieve.glb", q.x, q.y, kit.rng.randf() * TAU, kit.rng.randf_range(0.6, 1.2), -0.15)
			for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
				mi.visibility_range_end = 90.0
	return p


func fauna() -> Node3D:
	var f := Fauna.new()
	f.name = "Fauna"
	f.herds = [{"at": Vector2(20, 110), "kind": "ciervo", "n": 4, "r": 12.0}, {"at": Vector2(-90, 20), "kind": "ciervo", "n": 3, "r": 12.0},
		{"at": Vector2(140, 90), "kind": "potro", "n": 3, "r": 12.0}, {"at": Vector2(-150, 160), "kind": "ciervo", "n": 4, "r": 14.0}] as Array[Dictionary]
	f.flocks = PackedVector2Array([Vector2(-40, 150), Vector2(90, 100), Vector2(0, -60)])
	return f
