class_name PoiRescoldo
extends PoiBase
## Rescoldo (irregular plaza around the well, everything facing it) and the player's house with its parcel.

const C := Vector2(-20, 150)
const YSRA := Vector2(-40, 167)
const YSRA_SCALE := 0.9
## Dónde te cuida Ysra (coordenadas de la casa): a 3 m de donde despertás y lejos de la puerta.
const BEDSIDE := Vector2(-1.6, 1.2)


## World (x, z) of a point given in Ysra's house local metres (door at -Z, like the art model).
static func ysra_point(lx: float, lz: float) -> Vector2:
	var v := Vector3(lx, 0, lz).rotated(Vector3.UP, RegionKit.face(YSRA.x, YSRA.y, C.x, C.y)) * YSRA_SCALE
	return YSRA + Vector2(v.x, v.z)


## Hollow stand-in for casa_ysra.glb: same footprint and door, so the game can start inside.
func _ysra_house() -> Node3D:
	var n := Node3D.new()
	var walls := [[Vector3(7.0, 3.05, 0.3), Vector3(0, 0, 3.0)], [Vector3(0.3, 3.05, 6.0), Vector3(-3.5, 0, 0)],
		[Vector3(0.3, 3.05, 6.0), Vector3(3.5, 0, 0)], [Vector3(3.8, 3.05, 0.3), Vector3(-1.6, 0, -3.0)],
		[Vector3(1.6, 3.05, 0.3), Vector3(2.7, 0, -3.0)]]
	for w: Array in walls:
		n.add_child(kit.box(w[0], "revoque", w[1]), true)
		n.add_child(kit.solid(w[0], w[1]), true)
	n.add_child(kit.box(Vector3(1.6, 0.55, 0.3), "madera_viga", Vector3(1.1, 2.5, -3.0)), true)
	n.add_child(kit.box(Vector3(6.7, 0.08, 5.7), "madera_tabla", Vector3(0, -0.02, 0)), true)
	n.add_child(kit.gable(8.0, 7.2, 2.5, "paja", Vector3(0, 3.1, 0)), true)
	n.add_child(kit.box(Vector3(1.1, 0.45, 2.1), "tela", Vector3(2.7, 0, 1.55)), true)
	n.add_child(kit.solid(Vector3(1.1, 0.45, 2.1), Vector3(2.7, 0, 1.55)), true)
	n.add_child(kit.box(Vector3(0.9, 0.8, 1.5), "madera_tabla", Vector3(-1.5, 0, -0.55)), true)
	n.add_child(kit.solid(Vector3(0.9, 0.8, 1.5), Vector3(-1.5, 0, -0.55)), true)
	n.add_child(kit.box(Vector3(1.8, 1.2, 0.5), "piedra_rustica", Vector3(-1.7, 0, 2.65)), true)
	return n


func rescoldo() -> Node3D:
	var p := Node3D.new()
	p.name = "Rescoldo"
	p.position = Vector3(C.x, kit.y(C.x, C.y), C.y)

	_well(p, -28, 147)
	kit.shrine(p, "rescoldo", "Santuario de Rescoldo", -11.5, 156.5)
	clear(-11.5, 156.5, 2.0)

	# Buildings: [models, x, z, size, scale]
	kit.piece(p, ["casa_ysra"], YSRA.x, YSRA.y, RegionKit.face(YSRA.x, YSRA.y, C.x, C.y), _ysra_house, YSRA_SCALE)
	clear(YSRA.x, YSRA.y, 5.5)
	var lamp := ysra_point(0.0, 0.0)
	kit.light(p, Color(1.0, 0.62, 0.3), 1.4, 7.0, lamp.x, lamp.y, 2.2)
	# The tipped-over chest of the "jump" step, across the way to the yard.
	kit.add(p, kit.block(Vector3(1.3, 0.55, 0.55), "madera_tabla"), -34.6, 164.2, 0.7, 0.0, "BaulVolcado")
	building(p, ["herreria", "casa_b"], 2.5, 137, -18, 141, Vector3(9, 3.0, 7), 0.95)
	building(p, ["taberna", "casa_b"], 4, 164, -15, 154, Vector3(11, 3.8, 8), 1.22)
	building(p, ["capilla", "casa_b"], -47, 151, C.x, C.y, Vector3(8, 4.5, 10), 1.12)
	building(p, ["establo", "casa_b"], -38, 188, -16, 172, Vector3(8, 2.8, 6), 0.85, false)
	for h: Array in [[-38, 113, -20, 120], [-33, 129, -20, 140], [8, 113, -18, 120], [19, 137, -10, 145],
			[20, 172, -8, 160], [8, 193, -8, 190], [-27, 193, -8, 188]]:
		building(p, ["casa_c" if h[1] == 129 else "casa_a", "casa_b"], h[0], h[1], h[2], h[3], Vector3(7, 3.0, 6), 0.82)
	for c: Array in [[2.5, 137], [4, 164], [-40, 167], [-38, 113]]:
		kit.smoke(p, c[0] + 1.6, c[1] + 0.6, 7.4)
	kit.smoke(p, -2, 134, 6.0, 60, 2.6) # forge column: the village landmark from the valley

	_tower(p, -4, 117)
	_north_gate(p)

	# Market, board, banks and stations
	prop(p, "puesto_mercado", -29, 160, RegionKit.face(-29, 160, C.x, C.y))
	prop(p, "puesto_mercado", -9, 140, RegionKit.face(-9, 140, C.x, C.y))
	prop(p, "puesto_mercado", -31, 139, RegionKit.face(-31, 139, C.x, C.y))
	var board := NoticeBoard.new()
	kit.interact(p, board, "tablon", -12.5, 133, RegionKit.face(-12.5, 133, C.x, C.y))
	_station(p, "forja", -5.5, 134)
	_station(p, "mesa_alquimia", -30, 137)
	_station(p, "mesa_encantamiento", -41, 156)
	_station(p, "banco_hechizos", -39, 146, "banco_rescoldo")
	kit.piece(p, ["yunque"], -5.5, 139, 0.4, func() -> Node3D: return kit.block(Vector3(0.7, 0.6, 0.35), "hierro"))

	# Ysra's yard: the tutorial happens here
	# El arma va apoyada sobre la mesa de la casa (tablero a 0,9 m locales, escala 0,9).
	var table := ysra_point(-1.07, -0.55)
	var weapon := kit.quest(p, "espada_mesa", "espada", table.x, table.y,
		kit.y(YSRA.x, YSRA.y) - kit.y(table.x, table.y) + 0.9 * YSRA_SCALE, "agarrar")
	weapon.rotation.y = RegionKit.face(YSRA.x, YSRA.y, C.x, C.y)

	# Claro de las pruebas de clase, libre de vecinos
	var trial := ClassTrial.new()
	trial.name = "PruebaDeClase"
	kit.add(p, trial, -60, 177, 0.0, 0.0, "PruebaDeClase")
	clear(-60, 177, 9.0)
	for d: Array in [["muneco_practica", -28.5, 165], ["bolsa_practica", -31, 170]]:
		var dummy := TrainingDummy.new()
		kit.interact(p, dummy, d[0], d[1], d[2])
	kit.interact(p, ElementTable.new(), "frascos_ysra", -26.4, 168.6, -PI / 2.0)
	for d: Array in [[-1.5, 122], [0.5, 125]]:
		var dummy := TrainingDummy.new()
		kit.interact(p, dummy, "muneco_torre_%d" % int(d[1]), d[0], d[1])
	building(p, ["galpon"], -48.5, 176, -34, 165, Vector3(4, 2.4, 3.5), 1.0, false)
	kit.chest(p, "cofre_ysra", -45.3, 173.6, RegionKit.face(-45, 173, -34, 165), "comun", 1)
	fence(p, [Vector2(-25, 162), Vector2(-25, 175), Vector2(-33, 180), Vector2(-44, 180)])

	# Vegetable gardens
	for g: Array in [[-52, 164], [-12, 186], [14, 124]]:
		fence(p, [Vector2(g[0] - 4, g[1] - 4), Vector2(g[0] + 4, g[1] - 4), Vector2(g[0] + 4, g[1] + 4), Vector2(g[0] - 4, g[1] + 4),
			Vector2(g[0] - 4, g[1] - 1)])
		clear(g[0], g[1], 4.5)
		for row in 4:
			for i in 6:
				kit.scatter("helecho", g[0] - 3.0 + i * 1.2, g[1] - 2.7 + row * 1.8, 0.35)
	kit.note(p, "nota_01", -51, 169)
	kit.note(p, "nota_02", -26, 149.5)

	for q: Array in [["barril", -3, 143], ["barril", -2.2, 144.3], ["caja", -1, 131], ["lena", -1, 171], ["carro", -12, 170],
			["costal", -28, 135], ["barril", -44, 160], ["lena", -46, 164], ["carro", 10, 148], ["caja", -35, 156.5],
			["lena", 16, 144], ["barril", -34, 122], ["caja", -33.2, 122.8], ["costal", -7, 138], ["lena", -40, 120],
			["carro", -43, 182], ["barril", -2, 158], ["lena", 14, 178], ["caja", 12, 186]]:
		prop(p, q[0], q[1], q[2])
	for q: Array in [[-23.5, 108], [-16.5, 126], [-24, 141], [-15.8, 160], [-31, 152], [-10, 147], [-19, 178], [-9, 196], [-34, 162], [-37, 134]]:
		lantern(p, q[0], q[1])
	kit.light(p, Color(1.0, 0.6, 0.28), 2.0, 16.0, -20, 150, 4.5)

	_dressing(p)

	sign_post(p, -23, 134, [["Cruce ↑", -20, 100], ["Cueva", -65, 125], ["Paso Sur", 0, 240]])
	kit.trigger(p, "rescoldo_plaza", C.x, C.y, Vector3(70, 10, 80), "Rescoldo")
	var zone: TriggerZone = p.get_node("Zona_rescoldo_plaza")
	zone.ambience = [&"aldea", &"bosque_dia"] as Array[StringName]

	var hearth := ysra_point(-1.6, 1.2)
	var bedside := ysra_point(BEDSIDE.x, BEDSIDE.y)
	spot("casa_ysra_cocina", hearth.x, hearth.y)
	spot("casa_ysra_cama", bedside.x, bedside.y)
	spot("casa_ysra_patio", -35.2, 160.0)
	spot("rescoldo_plaza", -24, 154)
	spot("rescoldo_pozo", -26, 146)
	spot("rescoldo_herreria", -5.5, 135.5, -5.5, 130)
	spot("rescoldo_herreria_catre", -3.5, 143)
	spot("rescoldo_puestos", -9, 142.5, -9, 138)
	spot("rescoldo_torre", -3, 122, 0, 123)
	spot("rescoldo_huerta", -47, 165, -52, 164)
	spot("casa_ramon", 15, 169)
	spot("capilla_banco", -40, 149)
	spot("taberna_barra", -5, 162)
	spot("taberna_mesa", -6, 167)
	spot("establo_jacinta", -30.5, 184.5)
	fence(p, [Vector2(-34.0, 182.0), Vector2(-32.0, 182.0)])
	npc(p, "jacinta", -30.5, 184.5)
	npc(p, "ysra", hearth.x, hearth.y)
	npc(p, "bram", -5.5, 135.5)
	npc(p, "lio", -5, 162)
	npc(p, "tobias", -9, 142.5)
	npc(p, "guardia", -22, 108)
	npc(p, "aldeano", -47, 165)
	npc(p, "aldeana", -26, 146)
	return p


## Lived-in clutter in clusters, so every view has something near, mid and far.
func _dressing(p: Node3D) -> void:
	# [model, x, z, yaw]
	for q: Array in [
			# arrival corner and west side
			["barril", -30.5, 153.5], ["barril", -29.6, 154.4], ["caja", -31.8, 153.2], ["costal", -30.4, 152.2],
			["heno", -27, 166], ["heno", -28.4, 167.3], ["herramientas", -26, 167.5], ["lena", -35, 146],
			["rueda", -37.5, 156], ["caja", -34, 141], ["barril", -33.2, 140],
			# cart and hay by the south path
			["carro", -16.5, 167, 0.7], ["heno", -14.5, 165.5], ["costal", -15.5, 169], ["barril", -13.6, 168.2],
			# tavern terrace
			["mesa", -8, 153.5], ["silla", -9.35, 153.3, -1.57], ["silla", -6.65, 153.9, 1.57], ["barril", -5.6, 156],
			["barril", -5, 155], ["olla", -8.2, 156], ["mesa", -4, 150], ["silla", -4, 148.65, PI],
			# market goods
			["caja", -27.5, 158.5], ["caja", -27.3, 159.8], ["costal", -30.8, 158.2], ["barril", -11, 138.4],
			["caja", -7.5, 141.5], ["costal", -33, 137.5],
			# forge and north street
			["herramientas", -7.5, 131.5], ["escalera_mano", -1.5, 134], ["rueda", -8.5, 134], ["lena", -8, 128],
			["carro", -26, 127, 2.4], ["heno", -27.5, 124.5], ["barril", -15.5, 133], ["caja", -15.2, 131.8],
			["barril", -24.5, 116], ["caja", -25, 117.2], ["lena", -14.5, 117], ["heno", -26, 112], ["costal", -15, 110],
			# refugee camp by the tower
			["carro", 2, 129, 1.2], ["barril", -9.5, 120.5], ["caja", -10.6, 121], ["olla", -12.2, 122.6]]:
		var x: float = q[1]
		var z: float = q[2]
		kit.piece(p, [q[0]], x, z, q[3] if q.size() > 3 else kit.rng.randf() * TAU)
		clear(x, z, 0.8)
	for t: Array in [[-12.5, 126.5], [-9, 114], [-31.5, 120]]:
		kit.piece(p, ["tienda"], t[0], t[1], RegionKit.face(t[0], t[1], C.x, t[1] + 3.0))
		clear(t[0], t[1], 2.0)
	campfire(p, -12, 121)
	prop(p, "puesto_mercado", -26.5, 135, RegionKit.face(-26.5, 135, -20, 137))
	_laundry(p, Vector2(-36, 141.5), Vector2(-32, 147))
	_laundry(p, Vector2(-30, 172), Vector2(-24, 171))
	fence(p, [Vector2(-24, 131), Vector2(-24.5, 124), Vector2(-24, 119)])
	fence(p, [Vector2(-16, 129), Vector2(-15.5, 122)])
	fence(p, [Vector2(-31, 165), Vector2(-27, 169), Vector2(-21, 171)])
	fence(p, [Vector2(-15, 172), Vector2(-9, 171), Vector2(-4, 168)])
	for q: Array in [[-23, 128], [-17, 116], [-24, 157], [-13, 150], [-28, 141]]:
		lantern(p, q[0], q[1])
	# Green borders against walls and fences.
	for q: Array in [[-24.6, 129], [-24.8, 122], [-15, 125], [-29, 167.5], [-23, 171.5], [-12, 172], [-36, 150],
			[-31, 141], [-6, 169], [-34, 168], [-44, 158], [-3, 134]]:
		for i in 7:
			kit.scatter(["arbusto_b", "helecho", "flor_a", "helecho", "flor_b"][i % 5], q[0] + kit.rng.randf_range(-1.3, 1.3),
				q[1] + kit.rng.randf_range(-1.3, 1.3), kit.rng.randf_range(0.45, 0.85))


## Washing line: two posts, a sagging rope and hung cloths.
func _laundry(p: Node3D, a: Vector2, b: Vector2) -> void:
	var n := Node3D.new()
	var length := a.distance_to(b)
	for sx: float in [-0.5, 0.5]:
		n.add_child(kit.box(Vector3(0.12, 2.1, 0.12), "madera_viga", Vector3(sx * length, -0.1, 0)), true)
	n.add_child(kit.box(Vector3(length, 0.025, 0.025), "cuero", Vector3(0, 1.85, 0)), true)
	var count := int(length / 0.85) - 1
	for i in count:
		var h := 0.55 + (i * 7 % 3) * 0.2
		var cloth := kit.box(Vector3(0.62, h, 0.02), ["revoque", "tela", "paja"][i % 3],
			Vector3((i - (count - 1) * 0.5) * 0.85, 1.86 - h, 0.0))
		cloth.rotation.x = 0.06 - (i % 3) * 0.06
		n.add_child(cloth, true)
	var mid := (a + b) * 0.5
	kit.add(p, n, mid.x, mid.y, atan2(-(b.y - a.y), b.x - a.x), 0.0, "Tendedero")


func _station(p: Node3D, kind: String, x: float, z: float, uid: String = "") -> void:
	var s := CraftStation.new()
	s.kind = kind
	kit.interact(p, s, uid if uid != "" else kind, x, z, RegionKit.face(x, z, C.x, C.y))
	clear(x, z, 1.5)


func _well(p: Node3D, x: float, z: float) -> void:
	var make := func() -> Node3D:
		var n := Node3D.new()
		n.add_child(kit.cylinder(1.2, 1.15, 0.85, "piedra_rustica", Vector3.ZERO, 14), true)
		n.add_child(kit.cylinder(0.9, 0.9, 0.86, "obsidiana", Vector3(0, 0.02, 0), 14), true)
		for sx: float in [-1.05, 1.05]:
			n.add_child(kit.box(Vector3(0.18, 2.3, 0.18), "madera_viga", Vector3(sx, 0.7, 0)), true)
		n.add_child(kit.gable(2.8, 1.6, 0.7, "teja", Vector3(0, 2.9, 0)), true)
		n.add_child(kit.solid(Vector3(2.2, 1.0, 2.2)), true)
		return n
	kit.piece(p, ["pozo"], x, z, 0.5, make)
	clear(x, z, 2.0)


func _tower(p: Node3D, x: float, z: float) -> void:
	var make := func() -> Node3D:
		var n := Node3D.new()
		n.add_child(kit.box(Vector3(3.6, 3.0, 3.6), "piedra_rustica"), true)
		for sx: float in [-1.5, 1.5]:
			for sz: float in [-1.5, 1.5]:
				n.add_child(kit.box(Vector3(0.3, 6.5, 0.3), "madera_viga", Vector3(sx, 3.0, sz)), true)
		n.add_child(kit.box(Vector3(4.2, 0.25, 4.2), "madera_tabla", Vector3(0, 8.0, 0)), true)
		for s: float in [-2.0, 2.0]:
			n.add_child(kit.box(Vector3(4.2, 0.1, 0.1), "madera_viga", Vector3(0, 9.1, s)), true)
			n.add_child(kit.box(Vector3(0.1, 0.1, 4.2), "madera_viga", Vector3(s, 9.1, 0)), true)
		n.add_child(kit.gable(4.8, 4.8, 2.2, "teja", Vector3(0, 10.4, 0)), true)
		for sx: float in [-1.9, 1.9]:
			for sz: float in [-1.9, 1.9]:
				n.add_child(kit.box(Vector3(0.15, 2.3, 0.15), "madera_viga", Vector3(sx, 8.1, sz)), true)
		n.add_child(kit.solid(Vector3(3.6, 8.0, 3.6)), true)
		return n
	kit.piece(p, ["torre_vigia"], x, z, 0.0, make)
	clear(x, z, 3.0)
	flame(p, x, z, 8.3, 1.4)
	kit.light(p, Color(1.0, 0.6, 0.25), 3.0, 18.0, x, z, 9.2)


func _north_gate(p: Node3D) -> void:
	for sx: float in [-24.2, -15.8]:
		kit.add(p, kit.block(Vector3(0.5, 4.2, 0.5), "madera_viga"), sx, 106, 0.0, -0.3, "Poste")
	kit.add(p, kit.box(Vector3(9.4, 0.4, 0.4), "madera_viga"), -20, 106, 0.0, 3.6, "Dintel")
	kit.add(p, kit.gable(9.8, 1.4, 0.7, "teja"), -20, 106, 0.0, 4.0, "Techito")
	fence(p, [Vector2(-25, 106), Vector2(-33, 104), Vector2(-48, 110), Vector2(-56, 112)])
	fence(p, [Vector2(-15, 106), Vector2(-6, 105), Vector2(12, 106), Vector2(24, 116), Vector2(28, 130)])
	for sx: float in [-25.2, -14.8]:
		brazier(p, sx, 108, 0.0, Color(1.0, 0.55, 0.2), 2.0)


func casa_jugador() -> Node3D:
	var p := Node3D.new()
	p.name = "CasaJugador"
	p.position = Vector3(-68, kit.y(-68, 130), 130)
	building(p, ["casa_jugador", "casa_b"], -77.5, 133, -62, 132, Vector3(10, 3.2, 8), 1.0)
	var parcel := (load("res://scenes/interact/player_house.tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D
	kit.add(p, parcel, -62, 132, 0.0, 0.02, "Parcela")
	clear(-62, 132, 9.0)
	fence(p, [Vector2(-70.5, 123.5), Vector2(-53.5, 123.5), Vector2(-53.5, 140.5), Vector2(-70.5, 140.5)])
	_station(p, "banco_carpintero", -72, 141)
	prop(p, "lena", -74, 126)
	prop(p, "barril", -72, 127)
	lantern(p, -71, 135)
	return p
