class_name PoiConfines
extends PoiDetalles
## The outer half of the Valle de Ceniza, past the old woods: the great fall of the Pardo, a hollow of giant
## mushrooms, the drowned temple, a farming hamlet, a battlefield, the bones of a colossus... And six more
## corners inside the valley everyone already knew.


func lugares() -> Array[Node3D]:
	return [salto(), altos(), nido_pardo(), hongal(), cuervos(), templo(), trigal(), batalla(), delta(), costillar(), carboneros(),
		mirador_sur(), cascada_alta(), arboleda(), acueducto(), claro_reinas(), hoguera()]


func _flat(name: String) -> Vector2:
	var q: Array = info["flats"][name]
	return Vector2(q[0], q[1])


## The Pardo throws itself eleven metres off the tableland. Behind the water there is a dry ledge.
func salto() -> Node3D:
	var c := _flat("salto")
	var p := _poi("SaltoDelPardo", c.x, c.y)
	clear(c.x, c.y, 13.0)
	building(p, ["casa_b"], c.x - 6.0, c.y - 13.0, c.x, c.y + 4.0, Vector3(7, 3.0, 6), 0.8)
	campfire(p, c.x - 3.0, c.y - 1.0)
	for q: Array in [["barril", 1.6, -5.4], ["costal", 9.0, -2.0], ["lena", 10.4, -4.0], ["mesa", -5.6, 1.6], ["silla", -5.0, 3.0], ["olla", -1.6, -2.2]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	# Clothes drying between two poles: Delfina washes for half the valley.
	for k in 2:
		_at = c + Vector2(-9.0, -4.0 + k * 5.0)
		_yaw = 0.4
		for s: float in [-2.2, 2.2]:
			_b(p, kit.block(Vector3(0.14, 2.1, 0.14), "madera_viga"), s, 0.0, 0.0, -0.1, "Poste")
		var line := Node3D.new()
		line.add_child(kit.box(Vector3(4.4, 0.02, 0.02), "cuero", Vector3(0, 1.85, 0)), true)
		for i in 4:
			line.add_child(kit.box(Vector3(0.75, 0.95 - (i % 2) * 0.3, 0.03), ["revoque", "tela", "cuero", "revoque"][(i + k) % 4], Vector3(-1.6 + i * 1.05, 0.88 + (i % 2) * 0.3, 0)), true)
		_b(p, line, 0, 0, 0.0, 0.0, "Soga")
	spot("salto_lavadero", c.x - 5.0, c.y + 3.6, -291, -118)
	npc(p, "delfina", c.x - 5.0, c.y + 3.6)
	kit.shrine(p, "salto", "Santuario del Salto", -240, -160)
	kit.trigger(p, "salto_pardo", c.x - 16.0, c.y + 18.0, Vector3(66, 30, 60), "Salto del Pardo")
	# The ledge: slabs along the foot of the cliff, from the north bank to behind the sheet.
	var f: Array = []
	for q: Array in info["falls"]:
		if Vector2(q[0], q[1]).distance_to(Vector2(-291, -118)) < 5.0:
			f = q
	var foot := Vector2(f[0], f[1])
	var ahead := Vector2(f[4], f[5])
	var side := ahead.orthogonal()
	var level_y := float(f[3])
	if side.y > 0.0: # the hamlet is on the north bank
		side = -side
	for i in 7:
		var q := foot + ahead * (0.7 + i * 0.12) + side * (i * 1.7 - 0.6)
		var slab := Node3D.new()
		slab.add_child(kit.boulder(Vector3(2.5, 0.8, 2.3), "roca", 40 + i), true)
		slab.add_child(kit.solid(Vector3(2.2, 0.7, 2.0), Vector3(0, -0.36, 0)), true)
		kit.add(p, slab, q.x, q.y, i * 0.7, level_y + 0.32 + i * 0.1 - kit.y(q.x, q.y), "Laja")
	kit.quest(p, "hueco_salto", "tumba", foot.x + ahead.x * 0.8 - side.x * 0.4, foot.y + ahead.y * 0.8 - side.y * 0.4, level_y + 0.62 - kit.y(foot.x + ahead.x * 0.8 - side.x * 0.4, foot.y + ahead.y * 0.8 - side.y * 0.4))
	var hide := foot + ahead * 0.9 + side * 2.0
	kit.chest(p, "secreto_salto", hide.x, hide.y, atan2(-ahead.x, -ahead.y), "raro", 9, level_y + 0.75 - kit.y(hide.x, hide.y))
	kit.light(p, Color(0.45, 0.85, 1.0), 1.6, 8.0, foot.x + ahead.x, foot.y + ahead.y, level_y + 2.0 - kit.y(foot.x + ahead.x, foot.y + ahead.y))
	kit.quest_spawner(p, "v20_salto", "salto_ahogados", c.x - 14.0, c.y + 12.0, ["espectro"], 3, 10, 6.0)
	return p


## Up on the tableland, before the river falls: an observatory of stones and the widest view of the valley.
func altos() -> Node3D:
	var c := _flat("altos")
	var p := _poi("Altos", c.x, c.y)
	clear(c.x, c.y, 14.0)
	for i in 12:
		var a := TAU * i / 12.0
		_menhir(p, c.x + cos(a) * 11.0, c.y + sin(a) * 11.0, 2.2 + (i * 5 % 4) * 0.7)
	kit.piece(p, ["piso_circular"], c.x, c.y, 0.0, Callable(), 1.0, -0.05)
	kit.quest(p, "vista_altos", "telescopio", c.x + 2.0, c.y + 1.0, 0.0, "", "vista_valle")
	kit.piece(p, ["altar_antiguo"], c.x, c.y - 5.0, 0.0)
	kit.chest(p, "altos_cofre", c.x - 6.0, c.y - 6.0, 0.8, "raro", 11)
	kit.note(p, "nota_v1", c.x + 5.0, c.y - 3.0)
	kit.trigger(p, "altos_pardo", c.x, c.y, Vector3(34, 14, 34), "Los Altos del Pardo")
	kit.spawner(p, "altos", c.x, c.y + 3.0, ["guardian_musgo", "espectro", "espectro"], 3, 10, 12, 7.0)
	return p


## The griffin came back to the highest corner of the valley. Whoever climbs up follows its feathers.
func nido_pardo() -> Node3D:
	var c := _flat("nido")
	var p := _poi("NidoPardo", c.x, c.y)
	clear(c.x, c.y, 12.0)
	for i in 3:
		var at: Array = [[-303, -207], [-340, -207], [-317, -221]][i]
		kit.quest(p, "pluma_grifo_%d" % (i + 1), "pluma", at[0], at[1], 0.0, "", "pluma_grifo")
		clear(at[0], at[1], 2.0)
	for q: Array in [[-10.0, 3.0, 5.0], [-9.0, -6.0, 4.2], [-3.0, -11.0, 4.6], [5.5, -10.5, 3.2]]: # a crescent of rock behind it
		_rock(p, Vector3(q[2], q[2] * 1.3, q[2]), c.x + q[0], c.y + q[1], q[2] * 0.25)
	kit.siege(p, "nido_grifo", "nido", c.x, c.y, [["bandolero", "bandolero"], ["bandolero", "bandolero", "hechicero"],
		["bruto_camino", "bandolero", "bandolero"]], 20, Vector3.ZERO, 9.0)
	kit.quest(p, "heraldo_nido", "grifo", c.x - 4.0, c.y + 4.5)
	kit.light(p, Color(1.0, 0.82, 0.5), 1.6, 14.0, c.x, c.y, 4.0)
	kit.trigger(p, "nido_alto", c.x, c.y, Vector3(26, 14, 26), "El Nido")
	return p


## A hollow where the mushrooms are taller than the houses, and hum.
func hongal() -> Node3D:
	var c := _flat("hongal")
	var p := _poi("Hongal", c.x, c.y)
	clear(c.x, c.y, 7.0)
	var i := 1
	for q: Array in [[-9.0, -4.0], [8.0, -9.0], [6.0, 10.0]]:
		var at := c + Vector2(q[0], q[1])
		clear(at.x, at.y, 3.5)
		kit.scatter("hongo_gigante", at.x, at.y - 2.2, 1.5)
		kit.quest(p, "hongo_cantor_%d" % i, "luz", at.x, at.y, 0.6, "", "hongo_cantor")
		kit.light(p, [Color(0.3, 0.95, 0.8), Color(0.55, 0.5, 1.0), Color(0.95, 0.5, 0.8)][i - 1], 2.0, 11.0, at.x, at.y, 2.4)
		i += 1
	kit.scatter("hongo_gigante", c.x, c.y - 4.5, 2.4)
	for k in 14:
		var a := TAU * k / 14.0
		kit.scatter(["hongo_a", "hongo_b", "hongo_c"][k % 3], c.x + cos(a) * 5.6, c.y + sin(a) * 5.6, 1.6)
	kit.light(p, Color(0.4, 0.95, 0.75), 2.4, 16.0, c.x, c.y, 3.5)
	kit.quest(p, "caja_musica", "altar", c.x, c.y)
	kit.note(p, "nota_v2", c.x + 3.4, c.y + 3.0)
	for q: Array in [[-13, 6], [12, 2], [2, 14], [-4, -13]]:
		kit.resource(p, "hierba", c.x + q[0], c.y + q[1])
	kit.resource(p, "esencia", c.x - 11.0, c.y - 9.0)
	kit.chest(p, "hongal_cofre", c.x - 2.0, c.y - 8.5, 0.3, "oculto", 10)
	kit.trigger(p, "hongal", c.x, c.y, Vector3(52, 14, 52), "El Hongal")
	kit.spawner(p, "hongal", c.x + 4.0, c.y + 4.0, ["guardian_musgo", "acechador", "acechador"], 3, 9, 11, 9.0)
	kit.quest_spawner(p, "v24_musica", "hongal_musica", c.x, c.y + 4.0, ["invocador", "espectro", "espectro"], 3, 11, 6.0, 0.5)
	return p


## The old rookery: a ruined tower nobody climbs because it is always looking.
func cuervos() -> Node3D:
	var c := _flat("cuervos")
	var p := _poi("TorreCuervos", c.x, c.y)
	clear(c.x, c.y, 13.0)
	kit.piece(p, ["torre"], c.x, c.y - 6.0, 0.2, Callable(), 0.55)
	for q: Array in [[-9, 3, 0.4], [9, 2, -0.5], [-6, 9, 1.2]]:
		kit.piece(p, [["muro_a", "muro_b"][int(q[0]) % 2]], c.x + q[0], c.y + q[1], q[2], Callable(), 1.0, -0.2)
	for i in 9: # crows along the walls
		var crow := Node3D.new()
		crow.add_child(kit.boulder(Vector3(0.22, 0.22, 0.42), "obsidiana", i), true)
		crow.add_child(kit.boulder(Vector3(0.16, 0.16, 0.16), "obsidiana", i + 7, Vector3(0, 0.14, -0.2)), true)
		var q: Vector2 = c + [Vector2(-9, 3), Vector2(9, 2), Vector2(-6, 9)][i % 3] + Vector2((i / 3 - 1) * 0.9, 0)
		kit.add(p, crow, q.x, q.y, i * 1.3, 2.7, "Cuervo")
	kit.scatter("arbol_muerto_a", c.x + 7.0, c.y + 8.0, 1.5)
	kit.scatter("arbol_muerto_b", c.x - 10.0, c.y - 4.0, 1.4)
	campfire(p, c.x + 1.0, c.y + 5.0)
	kit.piece(p, ["tienda"], c.x + 5.0, c.y + 1.0, -0.8)
	kit.quest(p, "vista_cuervos", "telescopio", c.x - 3.0, c.y + 1.5, 0.0, "", "vista_valle")
	kit.chest(p, "cuervos_cofre", c.x + 3.0, c.y - 9.5, PI, "raro", 11)
	kit.note(p, "nota_v3", c.x - 1.6, c.y + 6.6)
	kit.trigger(p, "torre_cuervos", c.x, c.y, Vector3(34, 16, 34), "Torre de los Cuervos")
	kit.spawner(p, "cuervos", c.x + 2.0, c.y + 4.0, ["bandolero", "bandolera", "bandolero"], 4, 10, 12, 6.0)
	return p


## White columns on the lip of the tableland, with the cold stream falling between them.
func templo() -> Node3D:
	var c := _flat("templo")
	var p := _poi("TemploFrio", c.x, c.y)
	clear(c.x, c.y, 15.0)
	for i in 5:
		for s: float in [-1.0, 1.0]:
			if (i == 3 and s < 0.0) or (i == 1 and s > 0.0):
				continue
			kit.piece(p, [["columna_a", "columna_b"][i % 2]], c.x - 10.0 + i * 4.4, c.y + s * 5.0, i * 0.7, Callable(), 1.15)
	kit.piece(p, ["columna_caida"], c.x + 3.0, c.y - 3.4, 0.5)
	kit.piece(p, ["columna_caida"], c.x - 5.0, c.y + 7.6, 1.9)
	kit.piece(p, ["piso_circular"], c.x + 9.0, c.y, 0.0, Callable(), 0.8, -0.05)
	kit.piece(p, ["altar_antiguo"], c.x + 10.0, c.y, -PI * 0.5)
	kit.piece(p, ["estatua_llorona"], c.x + 13.0, c.y - 4.0, -1.8)
	kit.piece(p, ["estatua_llorona"], c.x + 13.0, c.y + 4.0, -1.3)
	kit.piece(p, ["escalinata"], c.x - 13.5, c.y, PI * 0.5, Callable(), 0.6, -0.2)
	for s: float in [-1.0, 1.0]:
		brazier(p, c.x + 7.0, c.y + s * 2.6, 0.0, Color(0.4, 0.8, 1.0), 2.4)
		kit.scatter("cerezo", c.x - 9.0 + s * 3.0, c.y + s * 10.5, 1.2)
	kit.quest(p, "vista_templo", "telescopio", c.x - 12.0, c.y + 6.0, 0.0, "", "vista_valle")
	kit.chest(p, "templo_cofre", c.x + 12.0, c.y, PI * 0.5, "raro", 13)
	kit.note(p, "nota_v4", c.x + 6.0, c.y - 6.4)
	kit.trigger(p, "templo_frio", c.x, c.y, Vector3(42, 16, 36), "Templo del Arroyo Frío")
	kit.spawner(p, "templo", c.x + 3.0, c.y + 1.0, ["espectro", "espectro", "guardian", "hechicero"], 5, 12, 14, 8.0)
	return p


## Four houses, a barn and more sunflowers than people.
func trigal() -> Node3D:
	var c := _flat("trigal")
	var p := _poi("Trigal", c.x, c.y)
	clear(c.x, c.y, 20.0)
	for h: Array in [["casa_a", -14, 15, 0, 4], ["casa_c", 14, 8, 2, 2], ["casa_b", -10, -12, 0, -2]]:
		building(p, [h[0], "casa_b"], c.x + h[1], c.y + h[2], c.x + h[3], c.y + h[4], Vector3(7, 3.0, 6), 0.85)
		clear(c.x + h[1], c.y + h[2], 7.0)
	kit.piece(p, ["establo"], c.x + 15.0, c.y - 9.0, RegionKit.face(15, -9, 0, 0), Callable(), 0.9)
	clear(c.x + 15.0, c.y - 9.0, 8.0)
	kit.piece(p, ["pozo"], c.x + 1.0, c.y + 1.0)
	campfire(p, c.x - 5.0, c.y + 1.0)
	for q: Array in [["heno", 9, -5], ["heno", 10.4, -4], ["heno", 21, -5], ["carro", 5, 9], ["costal", 6.6, 7.6], ["costal", 7.4, 8.2], ["barril", -6, -8], ["mesa", -4, 5], ["silla", -2.8, 5.8], ["silla", -5.3, 5.6], ["herramientas", 8, -11], ["rueda", 19, 4]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	for l: Array in [[-6, -4], [6, 4], [0, -10]]:
		lantern(p, c.x + l[0], c.y + l[1])
	fence(p, [Vector2(c.x + 4, c.y - 21), Vector2(c.x + 42, c.y - 21)])
	fence(p, [Vector2(c.x + 20, c.y + 2), Vector2(c.x + 20, c.y + 16)])
	# The one the sunflowers look at.
	_at = Vector2(300, -96)
	_yaw = 0.3
	clear(300, -96, 2.4)
	_b(p, _scarecrow(), 0, 0, 0.0, -0.1, "Espantapajaros")
	kit.quest(p, "espantapajaros_trigal", "vela", 300, -94.6)
	kit.quest_spawner(p, "v21_girasoles", "trigal_noche", 296, -92, ["esbirro_oseo", "esbirro_oseo", "hechicero"], 5, 9, 7.0)
	var i := 1
	for q: Array in [[289.0, -99.0], [309.0, -90.0], [252.0, -97.0]]:
		clear(q[0], q[1], 1.2)
		kit.quest(p, "girasol_torcido_%d" % i, "huella", q[0], q[1], 0.0, "", "girasol_torcido")
		i += 1
	spot("trigal_era", c.x + 2.5, c.y - 4.0, 300, -96)
	spot("trigal_mesa", c.x - 2.6, c.y + 4.2, c.x - 4.0, c.y + 5.0)
	npc(p, "hilario", c.x + 2.5, c.y - 4.0)
	kit.shrine(p, "trigal", "Santuario del Trigal", 256, -28)
	kit.chest(p, "trigal_cofre", c.x + 18.0, c.y - 13.0, 2.6, "comun", 8)
	sign_post(p, c.x - 15.0, c.y + 1.0, [["Rescoldo", -20, 150], ["Atalaya", 135, -25], ["El campo", 262, 142]])
	kit.trigger(p, "trigal", c.x, c.y, Vector3(60, 14, 50), "El Trigal")
	return p


## Two armies fell here the same afternoon. Neither has been told who won.
func batalla() -> Node3D:
	var c := _flat("batalla")
	var p := _poi("CampoBatalla", c.x, c.y)
	clear(c.x, c.y, 10.0)
	for i in 26:
		var a := kit.rng.randf() * TAU
		var q := c + Vector2(cos(a), sin(a)) * kit.rng.randf_range(6.0, 27.0)
		if not room(q.x, q.y, 0.6, 0.5):
			continue
		match i % 5:
			0: # a spear with its rag
				var spear := Node3D.new()
				spear.add_child(kit.box(Vector3(0.07, 2.6, 0.07), "madera_viga"), true)
				spear.add_child(kit.box(Vector3(0.5, 0.7, 0.03), "tela" if i % 2 else "cuero", Vector3(0.27, 1.8, 0)), true)
				spear.rotation = Vector3(kit.rng.randf_range(-0.35, 0.35), a, kit.rng.randf_range(-0.3, 0.3))
				kit.add(p, spear, q.x, q.y, a, -0.2, "Lanza")
			1:
				kit.piece(p, ["huesos"], q.x, q.y, a)
			2: # a shield face down
				var shield := kit.cylinder(0.55, 0.5, 0.09, "madera_tabla", Vector3.ZERO, 14)
				shield.rotation.x = kit.rng.randf_range(0.05, 0.4)
				var hold := Node3D.new()
				hold.add_child(shield, true)
				hold.add_child(kit.boulder(Vector3(0.3, 0.16, 0.3), "hierro", 3, Vector3(0, 0.1, 0)), true)
				kit.add(p, hold, q.x, q.y, a, 0.08, "Escudo")
			3:
				kit.piece(p, ["tumba_b"], q.x, q.y, a * 0.2, Callable(), 0.8)
			4:
				kit.piece(p, ["calaveras"], q.x, q.y, a)
	for s: float in [-1.0, 1.0]: # one camp on each side
		var camp := c + Vector2(4.0 * s, 21.0 * s)
		clear(camp.x, camp.y, 6.0)
		kit.piece(p, ["tienda"], camp.x + 3.0, camp.y + s * 2.0, -s)
		kit.piece(p, ["fogata"], camp.x - 1.0, camp.y)
		prop(p, "caja", camp.x + 0.6, camp.y + s * 3.0)
		kit.quest(p, "bandera_batalla_%d" % (1 if s < 0.0 else 2), "estandarte", camp.x - 3.0, camp.y + s * 1.6, 0.0, "", "bandera_batalla")
		kit.spawner(p, "batalla_%d" % (1 if s < 0.0 else 2), camp.x - 2.0, camp.y - s * 2.0, ["esbirro_oseo", "esbirro_oseo", "guardian"] if s < 0.0 else ["esbirro_oseo", "espectro", "hechicero"], 5, 10, 12, 7.0)
	for i in 3: # a siege engine that never fired
		var beam := kit.block(Vector3(0.4, 0.4, 6.0), "madera_viga")
		beam.rotation.x = [0.0, 0.0, 0.5][i]
		kit.add(p, beam, c.x - 20.0 + [-1.3, 1.3, 0.0][i], c.y - 2.0, 0.3, [0.4, 0.4, 1.8][i], "Viga")
	kit.piece(p, ["rueda"], c.x - 22.0, c.y, 1.0)
	kit.piece(p, ["rueda"], c.x - 18.0, c.y - 4.0, 0.2)
	_rock(p, Vector3(4.6, 1.6, 4.0), c.x, c.y, 0.1, false)
	kit.siege(p, "dos_banderas", "altar", c.x, c.y + 3.0, [["esbirro_oseo", "esbirro_oseo", "esbirro_oseo", "esbirro_oseo"], ["esbirro_oseo", "esbirro_oseo", "guardian", "espectro"]], 12, Vector3.ZERO, 13.0)
	spot("batalla_loma", c.x - 4.0, c.y + 1.0, c.x, c.y + 20.0)
	npc(p, "sargento_montiel", c.x - 4.0, c.y + 1.0)
	kit.light(p, Color(0.5, 0.75, 1.0), 1.2, 8.0, c.x - 4.0, c.y + 1.0, 1.6)
	kit.note(p, "nota_v5", c.x + 9.0, c.y - 8.0)
	kit.chest(p, "batalla_cofre", c.x - 21.0, c.y + 3.0, 1.2, "raro", 12)
	kit.trigger(p, "campo_batalla", c.x, c.y, Vector3(62, 14, 62), "Campo de los Dos Bandos")
	return p


## Where the Pardo slows down: a landing, nets, and a fisherman's shack on stilts.
func delta() -> Node3D:
	var c := _flat("delta")
	var p := _poi("EmbarcaderoPardo", c.x, c.y)
	clear(c.x, c.y, 13.0)
	building(p, ["casa_c", "casa_b"], c.x + 8.0, c.y - 6.0, c.x, c.y + 4.0, Vector3(7, 3.0, 6), 0.8)
	var bank := Vector2(205, 302)
	var from := c + (bank - c).normalized() * 11.0
	for k in 7:
		var q := from.lerp(bank, k / 6.0)
		var plank := kit.block(Vector3(2.2, 0.16, 2.8), "madera_tabla")
		kit.add(p, plank, q.x, q.y, RegionKit.face(from.x, from.y, bank.x, bank.y), 0.0, "Tabla")
		plank.position.y = lerpf(kit.y(from.x, from.y), 4.35, minf(k / 2.0, 1.0)) - p.position.y
		if k % 2 == 0:
			for s: float in [-1.0, 1.0]:
				var post := kit.block(Vector3(0.2, 3.0, 0.2), "madera_viga")
				var w := q + (bank - from).normalized().orthogonal() * s * 1.1
				kit.add(p, post, w.x, w.y, 0.0, 0.0, "Pilote")
				post.position.y = 2.2 - p.position.y
	_boat(p, bank.x + 2.4, bank.y - 4.0, 3.75, 0.9)
	_boat(p, c.x - 8.0, c.y - 7.0, -1.0, 2.0)
	for q: Array in [["barril", 3, 2], ["barril", 4, 2.6], ["caja", -4, 3], ["costal", 5, -1], ["mesa", -1, -5], ["olla", 0.4, -4.4], ["lena", 11, -1]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	campfire(p, c.x + 1.0, c.y - 1.6)
	lantern(p, from.x + 1.6, from.y)
	lantern(p, c.x - 3.0, c.y - 4.0)
	kit.quest(p, "vista_delta", "telescopio", c.x - 6.0, c.y + 6.0, 0.0, "", "vista_valle")
	kit.shrine(p, "delta", "Santuario del Embarcadero", 222, 280)
	kit.chest(p, "delta_cofre", c.x + 11.5, c.y - 9.0, 0.8, "comun", 9)
	kit.note(p, "nota_v6", c.x - 4.0, c.y - 1.0)
	kit.trigger(p, "embarcadero_pardo", c.x, c.y, Vector3(44, 12, 40), "Embarcadero del Pardo")
	return p


## Rowing boat. `at_y` -1: resting on the ground.
func _boat(p: Node3D, x: float, z: float, at_y: float, yaw: float) -> void:
	var n := Node3D.new()
	for i in 5:
		var t := i / 4.0 * 2.0 - 1.0
		var w := 1.25 * (1.0 - t * t * 0.62)
		n.add_child(kit.box(Vector3(w * 0.7, 0.08, 0.82), "madera_tabla", Vector3(0, 0.04 + absf(t) * 0.12, t * 1.55)), true)
		for s: float in [-1.0, 1.0]:
			var board := kit.box(Vector3(0.07, 0.5, 0.88), "madera_viga", Vector3(s * w * 0.5, 0.1 + absf(t) * 0.14, t * 1.55))
			board.rotation = Vector3(0, -s * t * 0.3, -s * 0.25)
			n.add_child(board, true)
	for q: float in [-0.7, 0.6]:
		n.add_child(kit.box(Vector3(1.05, 0.06, 0.26), "madera_tabla", Vector3(0, 0.4, q)), true)
	var oar := kit.box(Vector3(0.06, 0.05, 2.3), "madera_viga", Vector3(0.25, 0.5, 0.1))
	oar.rotation.y = 0.35
	n.add_child(oar, true)
	n.add_child(kit.solid(Vector3(1.2, 0.55, 3.6)), true)
	kit.add(p, n, x, z, yaw, 0.0, "Bote")
	if at_y >= 0.0:
		n.position.y = at_y - 0.12 - p.position.y
	else:
		n.rotation.z = 0.35


## The colossus lay down here before there were roads. The road goes between its ribs.
func costillar() -> Node3D:
	var c := _flat("costillar")
	var p := _poi("Costillar", c.x, c.y)
	clear(c.x, c.y, 10.0)
	_at = c + Vector2(2.0, 4.0)
	_yaw = 0.7
	skeleton(p, 9, 9.5, true)
	for i in 3:
		var q: Vector2 = [_w(-9.0, 6.0), _w(9.5, -5.0), _w(-7.0, -13.0)][i]
		clear(q.x, q.y, 2.0)
		kit.quest(p, "diente_coloso_%d" % (i + 1), "muestra", q.x, q.y, 0.0, "", "diente_coloso")
	var camp := c + Vector2(-16.0, -10.0)
	clear(camp.x, camp.y, 5.0)
	kit.piece(p, ["tienda"], camp.x - 2.0, camp.y - 2.0, 0.6)
	campfire(p, camp.x + 1.6, camp.y + 1.0)
	for q: Array in [["mesa", 0.6, -2.6], ["estanteria", -4.6, 0.6], ["caja", 3.6, -1.6], ["baul", -3.4, 2.6]]:
		_put(p, q[0], camp.x + q[1], camp.y + q[2])
	spot("costillar_campo", camp.x + 0.8, camp.y - 1.0, c.x, c.y)
	npc(p, "amparo", camp.x + 0.8, camp.y - 1.0)
	kit.shrine(p, "costillar", "Santuario del Costillar", -236, 226)
	var skull := _w(0.0, 9.0)
	kit.chest(p, "costillar_cofre", _w(3.4, 14.0).x, _w(3.4, 14.0).y, 0.4, "raro", 12)
	kit.resource(p, "mineral", _w(6.0, 2.0).x, _w(6.0, 2.0).y)
	kit.resource(p, "mineral", _w(-6.0, -4.0).x, _w(-6.0, -4.0).y)
	kit.trigger(p, "costillar", c.x, c.y, Vector3(60, 18, 60), "Costillar del Coloso")
	kit.spawner(p, "costillar", skull.x, skull.y, ["fiera_monte", "fiera_monte", "toro_ceniza"], 4, 10, 12, 10.0)
	kit.quest_spawner(p, "v22_costillar", "costillar_guardian", c.x + 4.0, c.y - 2.0, ["guardian_musgo"], 1, 12, 4.0, 1.0)
	return p


## Smoking mounds, black hands, and people who were not burning charcoal when you arrived.
func carboneros() -> Node3D:
	var c := _flat("carboneros")
	var p := _poi("Carboneros", c.x, c.y)
	clear(c.x, c.y, 13.0)
	for q: Array in [[-7, -5, 2.6], [6, -7, 2.2], [-3, 7, 2.4]]:
		var pile := Node3D.new()
		pile.add_child(kit.boulder(Vector3(q[2] * 2.0, q[2] * 1.3, q[2] * 2.0), "corteza_muerta", int(q[2] * 10)), true)
		pile.add_child(kit.solid(Vector3(q[2] * 1.5, q[2] * 0.9, q[2] * 1.5), Vector3(0, -0.4, 0)), true)
		kit.add(p, pile, c.x + q[0], c.y + q[1], q[2], 0.3, "Carbonera")
		kit.smoke(p, c.x + q[0], c.y + q[1], 1.9, 14, 1.1)
	kit.piece(p, ["galpon"], c.x + 8.0, c.y + 4.0, RegionKit.face(8, 4, 0, 0), Callable(), 0.9)
	kit.piece(p, ["tienda"], c.x + 1.0, c.y - 9.0, 0.2)
	campfire(p, c.x + 1.0, c.y)
	for q: Array in [["lena", -9, 1], ["lena", -8.4, 2.4], ["carro", 3, 9], ["costal", 5, 7.6], ["barril", 10, -2], ["herramientas", -5, 1.4]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	for q: Array in [[-12, -9], [11, -10], [-11, 9], [12, 10]]:
		kit.scatter("tocon", c.x + q[0], c.y + q[1], 1.2)
	kit.chest(p, "carboneros_cofre", c.x + 10.5, c.y + 6.0, -2.0, "comun", 8)
	kit.trigger(p, "carboneros", c.x, c.y, Vector3(34, 10, 34), "Las Carboneras")
	kit.spawner(p, "carboneros", c.x, c.y + 2.0, ["bandolero", "bruto_camino", "bandolera"], 4, 8, 10, 7.0)
	return p


func mirador_sur() -> Node3D:
	var c := _flat("mirador_sur")
	var p := _poi("MiradorSur", c.x, c.y)
	clear(c.x, c.y, 11.0)
	kit.piece(p, ["torre_vigia"], c.x + 3.0, c.y + 5.0, RegionKit.face(3, 5, 0, 0), Callable(), 1.0)
	clear(c.x + 3.0, c.y + 5.0, 5.0)
	_scene(p, _mirador, c.x - 5.0, c.y + 4.0, 2.6, RegionKit.face(-5, 4, 0, -10))
	kit.quest(p, "vista_sur", "telescopio", c.x - 1.0, c.y - 1.0, 0.0, "", "vista_valle")
	_scene(p, _banderines, c.x - 4.0, c.y - 6.5, 3.0, 0.0)
	kit.chest(p, "mirador_sur_cofre", c.x + 6.4, c.y + 7.0, -2.2, "comun", 8)
	kit.trigger(p, "mirador_sur", c.x, c.y, Vector3(26, 14, 26), "Mirador del Sur")
	return p


## At the foot of the fall that comes off the crypt mountain.
func cascada_alta() -> Node3D:
	var c := _flat("cascada_alta")
	var p := _poi("CascadaAlta", c.x, c.y)
	clear(c.x + 7.0, c.y + 3.0, 5.0)
	_scene(p, _mirador, c.x + 8.0, c.y + 5.0, 2.6, RegionKit.face(c.x + 8.0, c.y + 5.0, 66, -206))
	kit.scatter("sauce", c.x - 8.0, c.y + 5.0, 1.3)
	kit.scatter("sauce", c.x + 12.0, c.y - 3.0, 1.1)
	kit.piece(p, ["estatua_llorona"], c.x + 9.0, c.y - 5.0, RegionKit.face(9, -5, -8, -18))
	kit.chest(p, "cascada_alta_cofre", c.x + 7.0, c.y - 13.0, 0.6, "oculto", 9)
	kit.resource(p, "hierba", c.x + 12.0, c.y + 2.0)
	kit.resource(p, "mineral", c.x + 11.0, c.y - 9.0)
	kit.trigger(p, "cascada_alta", c.x, c.y - 4.0, Vector3(34, 20, 34), "Cascada de la Cripta")
	return p


## An old grove where people hung what they could not carry.
func arboleda() -> Node3D:
	var c := _flat("arboleda")
	var p := _poi("ArboledaOfrendas", c.x, c.y)
	clear(c.x, c.y, 11.0)
	kit.scatter("arbol_dorado", c.x, c.y - 2.0, 2.1)
	kit.add(p, kit.solid(Vector3(1.3, 5.0, 1.3)), c.x, c.y - 2.0, 0.0, 0.0, "Tronco")
	for i in 9:
		var a := TAU * i / 9.0
		_at = c + Vector2(cos(a), sin(a)) * 6.6
		_yaw = RegionKit.face(_at.x, _at.y, c.x, c.y)
		_p(p, ["velas", "tumba_b", "velas"][i % 3], 0, 0, 0.0, 0.8)
		_s("lavanda", 0.9, 0.4)
	kit.light(p, Color(1.0, 0.75, 0.4), 2.2, 14.0, c.x, c.y + 1.0, 2.6)
	kit.chest(p, "arboleda_cofre", c.x + 1.0, c.y - 5.0, 0.2, "raro", 9)
	kit.resource(p, "esencia", c.x - 8.0, c.y + 5.0)
	kit.note(p, "nota_v7", c.x + 2.6, c.y + 1.4)
	kit.trigger(p, "arboleda", c.x, c.y, Vector3(26, 12, 26), "Arboleda de las Ofrendas")
	return p


## Six arches of an aqueduct that still thinks there is a city to water.
func acueducto() -> Node3D:
	var c := _flat("acueducto")
	var p := _poi("Acueducto", c.x, c.y)
	clear(c.x, c.y, 8.0)
	var dir := Vector2(0.96, 0.28)
	for i in 6:
		var q := c + dir * (i * 8.4 - 26.0)
		if i == 3: # over the stream only the stumps are left
			continue
		clear(q.x, q.y, 3.2)
		_arch(p, q, atan2(-dir.y, dir.x), 7.6 - (2.4 if i == 5 else 0.0), i in [2, 5])
	kit.piece(p, ["escombros"], c.x + 9.0, c.y - 2.0, 0.6)
	kit.piece(p, ["escombros"], c.x - 11.0, c.y + 4.0, 1.6)
	kit.chest(p, "acueducto_cofre", c.x - 18.0, c.y - 7.4, 0.4, "comun", 6)
	kit.resource(p, "mineral", c.x + 13.0, c.y + 8.0)
	kit.trigger(p, "acueducto", c.x, c.y, Vector3(48, 14, 30), "El Acueducto")
	kit.spawner(p, "acueducto", c.x - 4.0, c.y + 7.0, ["bandolero", "bandolera"], 3, 5, 7, 6.0)
	return p


## One bay: two piers, a round arch between them and the channel on top.
func _arch(p: Node3D, at: Vector2, yaw: float, h: float, broken: bool) -> void:
	var n := Node3D.new()
	for s: float in [-1.0, 1.0]:
		n.add_child(kit.box(Vector3(1.5, h + 1.4, 1.7), "piedra_sillar", Vector3(s * 3.45, -1.4, 0)), true)
		n.add_child(kit.solid(Vector3(1.5, h + 1.4, 1.7), Vector3(s * 3.45, -1.4, 0)), true)
	if not broken:
		for i in 7:
			var a := PI * (i + 0.5) / 7.0
			var stone_piece := kit.box(Vector3(1.35, 0.8, 1.6), "piedra_sillar", Vector3.ZERO)
			stone_piece.position = Vector3(cos(a) * 3.0, h - 2.7 + sin(a) * 2.7, 0)
			stone_piece.rotation.z = a - PI * 0.5
			n.add_child(stone_piece, true)
		n.add_child(kit.box(Vector3(8.6, 0.7, 1.9), "piedra_rustica", Vector3(0, h, 0)), true)
		for s: float in [-0.75, 0.75]:
			n.add_child(kit.box(Vector3(8.6, 0.7, 0.4), "piedra_rustica", Vector3(0, h + 0.7, s)), true)
		n.add_child(kit.solid(Vector3(8.6, 1.4, 1.9), Vector3(0, h, 0)), true)
	kit.add(p, n, at.x, at.y, yaw, 0.0, "Arcada")


## Blossom, a bench and hives: the one place in the valley where nothing is wrong. Almost.
func claro_reinas() -> Node3D:
	var c := _flat("claro_reinas")
	var p := _poi("ClaroReinas", c.x, c.y)
	clear(c.x, c.y, 6.0)
	_scene(p, _colmenas, c.x - 4.0, c.y - 3.0, 3.4, RegionKit.face(-4, -3, 3, 4))
	_scene(p, _colmenas, c.x + 5.0, c.y + 4.0, 3.4, RegionKit.face(5, 4, -3, -3))
	_scene(p, _mirador, c.x + 5.0, c.y - 6.0, 2.6, RegionKit.face(5, -6, 0, 0))
	for i in 7:
		var a := TAU * i / 7.0 + 0.3
		kit.scatter("cerezo", c.x + cos(a) * 12.5, c.y + sin(a) * 12.5, 1.0 + (i % 3) * 0.18)
	kit.chest(p, "reinas_cofre", c.x - 7.0, c.y + 6.0, 2.2, "oculto", 5)
	for q: Array in [[0, 0], [-8, 1], [2, 8]]:
		kit.resource(p, "hierba", c.x + q[0], c.y + q[1])
	kit.note(p, "nota_v8", c.x + 2.0, c.y - 3.4)
	kit.trigger(p, "claro_reinas", c.x, c.y, Vector3(28, 10, 28), "Claro de las Reinas")
	return p


## Travellers' fire near the crossroads.
func hoguera() -> Node3D:
	var c := _flat("hoguera")
	var p := _poi("HogueraCaminantes", c.x, c.y)
	clear(c.x, c.y, 8.0)
	campfire(p, c.x, c.y)
	for i in 4:
		var a := TAU * i / 4.0 + 0.5
		kit.scatter("tronco_caido", c.x + cos(a) * 3.4, c.y + sin(a) * 3.4, 0.5, a)
	kit.piece(p, ["carro"], c.x + 6.0, c.y - 3.0, 0.8)
	kit.piece(p, ["tienda"], c.x - 5.5, c.y - 4.0, 0.7)
	for q: Array in [["olla", 1.6, 1.0], ["costal", 4.6, -1.2], ["barril", 7.0, 0.4], ["caja", 5.4, 1.2]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	lantern(p, c.x + 3.6, c.y - 4.6)
	spot("hoguera_mapas", c.x + 2.0, c.y + 1.8, c.x, c.y)
	npc(p, "evaristo", c.x + 2.0, c.y + 1.8)
	kit.trigger(p, "hoguera_caminantes", c.x, c.y, Vector3(20, 8, 20), "Hoguera de los Caminantes")
	return p


## Groups for the new half: [x, z, enemies, count, lowest, highest level].
const GROUPS := [
	[-200, -290, ["fiera_monte"], 2, 9, 11], [-140, -270, ["guardian_musgo", "acechador"], 3, 9, 11], [30, -330, ["toro_ceniza"], 2, 10, 12],
	[130, -330, ["fiera_monte", "fiera_monte", "acechador"], 3, 10, 12], [210, -200, ["bandolero", "bandolera", "bruto_camino"], 4, 10, 12], [320, -190, ["toro_ceniza"], 2, 11, 13],
	[300, -240, ["espectro", "hechicero"], 3, 11, 13], [330, -20, ["fiera_monte"], 2, 8, 10], [320, 80, ["bandolero", "bandolero", "bandolera"], 4, 9, 11],
	[210, 190, ["guardian_musgo", "esbirro_oseo", "esbirro_oseo"], 4, 9, 11], [310, 230, ["fiera_monte", "fiera_monte"], 3, 10, 12], [130, 330, ["esbirro_oseo", "hechicero"], 4, 7, 9],
	[60, 240, ["acechador"], 4, 4, 6], [-60, 250, ["esbirro_oseo", "acechador"], 4, 4, 6], [-180, 330, ["bandolero", "bruto_camino"], 3, 8, 10],
	[-290, 310, ["toro_ceniza"], 2, 10, 12], [-320, 190, ["guardian_musgo", "espectro"], 3, 10, 12], [-320, 30, ["fiera_monte", "fiera_monte"], 3, 9, 11],
	[-250, 20, ["bandolera", "bandolero"], 3, 8, 10], [-210, -210, ["acechador", "hechicero"], 4, 8, 10], [-300, -70, ["espectro", "acechador"], 4, 9, 11],
	[300, 330, ["fiera_monte"], 2, 11, 13], [-60, 340, ["esbirro_oseo", "esbirro_oseo", "hechicero"], 4, 6, 8], [170, -210, ["toro_ceniza"], 1, 9, 11],
	[-20, -270, ["bandolero", "bandolera", "bandolero"], 4, 9, 11], [240, 230, ["bandolero", "bandolera"], 3, 9, 11],
]


## Patrols of the far country; each one looks for the nearest clear ground.
func patrullas(groups: Array, tag: String) -> Node3D:
	var p := Node3D.new()
	p.name = "Patrullas" + kit.region.capitalize()
	for i in groups.size():
		var g: Array = groups[i]
		var at := Vector2(g[0], g[1])
		for k in 60:
			var q := at + Vector2.from_angle(k * 2.4) * k * 0.6
			if room(q.x, q.y, 2.5, 0.3):
				at = q
				break
		kit.spawner(p, "%s_%d" % [tag, i], at.x, at.y, g[2], g[3], g[4], g[5], 7.0)
	return p


## Herds, flocks, butterflies and fireflies for the region (src/world/terrain/fauna.gd).
func fauna(herds: Array[Dictionary]) -> Fauna:
	var f := Fauna.new()
	f.name = "Fauna"
	f.herds = herds
	for m: Array in info["meadows"]:
		f.meadows.append(Vector3(m[0], m[1], m[2]))
		for k in 2:
			var q := Vector2(m[0], m[1]) + Vector2.from_angle(kit.rng.randf() * TAU) * float(m[2]) * 0.6
			if room(q.x, q.y, 4.0, 0.25):
				f.flocks.append(q)
	for i in range(0, _water.size(), 9):
		f.damp.append(Vector2(_water[i].x, _water[i].y))
	for m: Array in info["meadows"]:
		f.damp.append(Vector2(m[0], m[1]))
	return f
