class_name PoiAnillo
extends PoiAfueras
## The outer ring of the Ciudad de las Agujas (250-350 m from the well): a hamlet, a mill, a lumber camp, a ruined bastion,
## a watchtower, barrows, a smugglers' camp, a pond with its landing and a hermit's hut.


func lugares() -> Array[Node3D]:
	return [vado(), molino(), aserradero(), bastion(), atalaya(), tumulos(), contrabando(), laguna(), ermitano()]


## Vadofrío: a dozen people, one street and the first bed after the ford.
func vado() -> Node3D:
	var c := Vector2(-292, 52)
	var p := _poi("Vadofrio", c.x, c.y)
	clear(c.x, c.y, 26.0)
	for h: Array in [["casa_a", -15, -13, 3, -6], ["casa_b", 13, -14, 3, -6], ["casa_a", -18, 8, -2, 4], ["casa_c", 16, 9, 2, 4], ["taberna", 9, 23, 2, 6]]:
		building(p, [h[0], "casa_b"], c.x + h[1], c.y + h[2], c.x + h[3], c.y + h[4], Vector3(7, 3.0, 6), 0.85)
		clear(c.x + h[1], c.y + h[2], 7.0)
	kit.piece(p, ["pozo"], c.x + 1.0, c.y - 1.0)
	kit.piece(p, ["galpon"], c.x + 22.0, c.y - 3.0, RegionKit.face(22, -3, 0, 0))
	campfire(p, c.x - 5.0, c.y + 3.5)
	for q: Array in [["carro", 8, 2.5], ["heno", 19, -8], ["heno", 21, -9], ["barril", -8, 13], ["barril", -9, 12.4], ["caja", 7, -8], ["costal", 6, -8.5], ["lena", -12, -6.5], ["mesa", 5.5, 11.5], ["silla", 6.8, 12.4]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	fence(p, [c + Vector2(26, 2), c + Vector2(26, 16), c + Vector2(20, 20)])
	fence(p, [c + Vector2(-25, -4), c + Vector2(-25, -18), c + Vector2(-14, -21)])
	for l: Array in [[-7, -5], [8, -4], [-8, 8], [9, 7]]:
		lantern(p, c.x + l[0], c.y + l[1])
	sign_post(p, c.x + 1.5, c.y - 22.0, [["Las Agujas", 0, 0], ["Vadofrío", c.x, c.y], ["Los Túmulos", -280, 268]])
	kit.shrine(p, "vado", "Santuario de Vadofrío", -292, 78)
	kit.chest(p, "vado_cofre", c.x + 24.5, c.y - 5.5, -1.2, "comun", 23)
	kit.trigger(p, "vadofrio", c.x, c.y, Vector3(56, 12, 54), "Vadofrío")
	return p


## The mill that feeds the city: barns, stacks and fields fenced against the beasts.
func molino() -> Node3D:
	var c := Vector2(292, 44)
	var p := _poi("MolinoDelEste", c.x, c.y)
	clear(c.x, c.y, 22.0)
	building(p, ["casa_b"], c.x - 9.0, c.y - 8.0, c.x, c.y, Vector3(9, 3.0, 7), 0.9)
	kit.piece(p, ["establo"], c.x + 12.0, c.y - 9.0, RegionKit.face(12, -9, 0, 0), Callable(), 0.95)
	kit.piece(p, ["galpon"], c.x + 14.0, c.y + 6.0, RegionKit.face(14, 6, 0, 0))
	# The mill itself: a round tower with its four sails.
	var tower := Node3D.new()
	tower.add_child(kit.cylinder(3.4, 2.5, 9.0, "piedra_rustica", Vector3.ZERO, 14), true)
	tower.add_child(kit.cylinder(3.0, 0.2, 3.2, "teja", Vector3(0, 9.0, 0), 14), true)
	tower.add_child(kit.solid(Vector3(5.6, 11.0, 5.6)), true)
	var hub := Node3D.new()
	hub.name = "Aspas"
	hub.position = Vector3(0, 8.6, -3.1)
	for k in 4:
		var arm := Node3D.new()
		arm.rotation.z = k * PI * 0.5 + 0.35
		arm.add_child(kit.box(Vector3(0.18, 6.2, 0.14), "madera_viga"), true)
		arm.add_child(kit.box(Vector3(1.3, 4.6, 0.05), "tela", Vector3(0.72, 1.4, 0.0)), true)
		hub.add_child(arm, true)
	tower.add_child(hub, true)
	kit.add(p, tower, c.x - 8.0, c.y + 11.0, RegionKit.face(-8, 11, 0, 0), -0.2, "Molino")
	clear(c.x - 8.0, c.y + 11.0, 5.0)
	for i in 9:
		_put(p, "heno", c.x + 2.0 + (i % 3) * 3.4, c.y + 13.0 + (i / 3) * 2.8)
	for q: Array in [["carro", 3, -4], ["costal", -3, 7], ["costal", -4, 7.6], ["costal", -3.4, 8.3], ["rueda", 7, 2], ["barril", -4, -5], ["herramientas", 9, -4]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	fence(p, [c + Vector2(0, 11), c + Vector2(13, 11), c + Vector2(13, 21), c + Vector2(0, 21), c + Vector2(0, 14)])
	lantern(p, c.x - 2.0, c.y - 3.0)
	lantern(p, c.x + 6.0, c.y + 8.0)
	kit.shrine(p, "molino", "Santuario del Molino", 292, 18)
	kit.chest(p, "molino_cofre", c.x + 16.0, c.y + 7.5, -1.6, "comun", 25)
	kit.trigger(p, "molino_este", c.x, c.y, Vector3(48, 14, 50), "Molino del Este")
	return p


func aserradero() -> Node3D:
	var c := Vector2(74, -300)
	var p := _poi("Aserradero", c.x, c.y)
	clear(c.x, c.y, 17.0)
	kit.piece(p, ["galpon"], c.x - 8.0, c.y - 6.0, RegionKit.face(-8, -6, 0, 0), Callable(), 1.1)
	kit.piece(p, ["tienda"], c.x + 9.0, c.y - 8.0, 0.9)
	kit.piece(p, ["tienda"], c.x + 12.0, c.y - 2.0, 1.6)
	campfire(p, c.x + 5.0, c.y - 2.0)
	for i in 14:
		var log := kit.cylinder(0.32, 0.3, 5.0, "corteza", Vector3.ZERO, 8)
		log.rotation.z = PI * 0.5
		var row := i / 5 if i < 5 else (1 if i < 9 else 2)
		var holder := Node3D.new()
		holder.add_child(log, true)
		kit.add(p, holder, c.x + 1.0, c.y + 8.0 + (i % 5) * 0.62 + row * 0.3, 0.1, 0.3 + row * 0.55, "Tronco")
	var pile := kit.solid(Vector3(5.2, 1.8, 3.4))
	kit.add(p, pile, c.x - 1.5, c.y + 9.3, 0.1, 0.0, "Pila")
	for q: Array in [["lena", -4, 3], ["lena", -5.5, 4], ["carro", 8, 6], ["herramientas", -6, -1], ["caja", -11, -2]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	for s: Array in [[-14, 8], [14, 10], [-15, -12], [3, 15]]:
		kit.scatter("tocon", c.x + s[0], c.y + s[1], 1.1)
		kit.resource(p, "esencia", c.x + s[0] * 1.15, c.y + s[1] * 1.15)
	kit.shrine(p, "gran_ronda", "Santuario de la Gran Ronda", 12, -300)
	kit.chest(p, "aserradero_cofre", c.x - 10.5, c.y - 8.0, 2.4, "comun", 25)
	kit.trigger(p, "aserradero", c.x, c.y, Vector3(38, 10, 38), "Aserradero Viejo")
	kit.spawner(p, "aserradero", c.x, c.y + 2.0, ["acechador", "acechador", "esbirro_oseo"], 4, 24, 26, 8.0)
	return p


## The first wall of the city, from when the well was only a rumour. Something big moved in.
func bastion() -> Node3D:
	var c := Vector2(268, -262)
	var p := _poi("BastionPerdido", c.x, c.y)
	clear(c.x, c.y, 21.0)
	kit.piece(p, ["torre"], c.x + 11.0, c.y - 9.0, 0.5)
	clear(c.x + 11.0, c.y - 9.0, 6.0)
	for i in 14:
		var a := TAU * i / 14.0
		if absf(angle_difference(a, 2.2)) < 0.5 or i in [4, 9]:
			continue
		var at := c + Vector2(cos(a), sin(a)) * 18.0
		if at.distance_to(c + Vector2(11, -9)) < 6.5:
			continue
		kit.piece(p, [["muro_a", "muro_b"][i % 2]], at.x, at.y, -a + PI * 0.5, func() -> Node3D: return kit.block(Vector3(5, 3.2, 1.0), "piedra_sillar"), 1.15, -0.2)
	for q: Array in [["columna_caida", -5, 6, 0.7], ["columna_a", -9, -4, 0.0], ["columna_b", 4, 9, 0.0], ["altar_antiguo", 0, -2, 0.0], ["estatua_guardian", -4, -10, 0.4], ["escombros", 8, 4, 1.0]]:
		kit.piece(p, [q[0]], c.x + q[1], c.y + q[2], q[3])
	for s: float in [-1.0, 1.0]:
		brazier(p, c.x + s * 4.0, c.y - 4.0, 0.0, Color(0.6, 0.35, 1.0), 2.6)
	kit.chest(p, "bastion_cofre", c.x + 7.0, c.y - 12.5, 0.5, "raro", 31)
	kit.resource(p, "mineral", c.x - 12.0, c.y + 4.0)
	kit.resource(p, "mineral", c.x - 13.0, c.y - 1.0)
	kit.trigger(p, "bastion_perdido", c.x, c.y, Vector3(46, 14, 46), "Bastión Perdido")
	kit.spawner(p, "bastion", c.x, c.y + 3.0, ["guardian_vacio", "espectro_vacio", "hechicero_vacio", "espectro_vacio"], 5, 30, 32, 8.0)
	return p


func atalaya() -> Node3D:
	var c := Vector2(-276, -268)
	var p := _poi("AtalayaDelRio", c.x, c.y)
	clear(c.x, c.y, 13.0)
	kit.piece(p, ["torre_vigia"], c.x + 2.0, c.y - 4.0, RegionKit.face(2, -4, 6, 8), Callable(), 1.15)
	clear(c.x + 2.0, c.y - 4.0, 5.0)
	kit.piece(p, ["tienda"], c.x - 7.0, c.y + 1.0, -0.9)
	campfire(p, c.x - 2.0, c.y + 5.0)
	for q: Array in [["caja", 6, 2], ["barril", 7, 1], ["lena", -5, 6.5], ["costal", 6.6, 3]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	fence(p, [c + Vector2(-11, 5), c + Vector2(-12, -4), c + Vector2(-5, -11)])
	kit.chest(p, "atalaya_rio_cofre", c.x + 6.5, c.y - 6.0, 0.8, "raro", 28)
	kit.trigger(p, "atalaya_rio", c.x, c.y, Vector3(30, 14, 30), "Atalaya del Río")
	kit.spawner(p, "atalaya_rio", c.x, c.y + 4.0, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 27, 29, 6.0)
	return p


## Older than the city and than the well. The dead inside do not know either word.
func tumulos() -> Node3D:
	var c := Vector2(-280, 268)
	var p := _poi("Tumulos", c.x, c.y)
	clear(c.x, c.y, 21.0)
	for q: Array in [[-10, -6, 5.6], [9, -9, 4.8], [11, 8, 6.0], [-8, 10, 5.2]]:
		var mound := kit.boulder(Vector3(q[2] * 2.0, q[2] * 0.8, q[2] * 2.0), "pasto_tierra", int(q[2] * 10))
		kit.add(p, mound, c.x + q[0], c.y + q[1], q[2], 0.2, "Tumulo")
		var toward := -Vector2(q[0], q[1]).normalized()
		var door := c + Vector2(q[0], q[1]) + toward * float(q[2]) * 0.92
		kit.piece(p, ["arco"], door.x, door.y, atan2(-toward.x, -toward.y), Callable(), 0.62, -0.2)
		kit.add(p, kit.solid(Vector3(q[2] * 1.5, q[2] * 0.7, q[2] * 1.5)), c.x + q[0], c.y + q[1], 0.0, 0.0, "Solido")
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		_menhir(p, c.x + cos(a) * 5.0, c.y + sin(a) * 5.0, 1.7 + (i % 3) * 0.6)
	kit.light(p, Color(0.45, 0.75, 1.0), 1.8, 18.0, c.x, c.y, 2.6)
	kit.chest(p, "tumulos_cofre", c.x, c.y, 0.3, "raro", 30)
	kit.trigger(p, "tumulos", c.x, c.y, Vector3(46, 12, 46), "Los Túmulos")
	kit.spawner(p, "tumulos", c.x + 1.0, c.y + 4.0, ["invocador", "espectro", "esbirro_oseo", "esbirro_oseo"], 5, 28, 30, 8.0)
	return p


func contrabando() -> Node3D:
	var c := Vector2(262, 272)
	var p := _poi("Contrabandistas", c.x, c.y)
	clear(c.x, c.y, 17.0)
	for t: Array in [[-8, -5, 0.6], [7, -8, -0.4], [10, 3, -1.4], [-10, 5, 1.7]]:
		kit.piece(p, ["tienda"], c.x + t[0], c.y + t[1], t[2])
	campfire(p, c.x, c.y)
	for q: Array in [["carro", -3, 9], ["carro", 4, 10], ["caja", 3, 7.6], ["caja", 4.2, 7.2], ["caja", 3.6, 6.4], ["barril", -5, 6.4], ["barril", -6, 7], ["mesa", 3, -3], ["costal", 6, -3], ["lena", -3.4, -2.4]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	fence(p, [c + Vector2(-14, 10), c + Vector2(-8, 15), c + Vector2(4, 16)])
	fence(p, [c + Vector2(15, -6), c + Vector2(15, 8)])
	kit.chest(p, "contrabando_cofre", c.x + 10.5, c.y + 6.4, -2.0, "raro", 31)
	kit.trigger(p, "contrabandistas", c.x, c.y, Vector3(38, 10, 38), "Campamento de Contrabandistas")
	kit.spawner(p, "contrabando", c.x, c.y + 2.0, ["guardia_orden", "adepto_circulo", "guardia_orden", "hechicero"], 5, 29, 31, 8.0)
	return p


func laguna() -> Node3D:
	var c := Vector2(36, 268)
	var p := _poi("Embarcadero", c.x, c.y)
	clear(c.x, c.y, 9.0)
	for k in 5: # the landing, plank by plank
		var plank := kit.block(Vector3(2.2, 0.16, 1.7), "madera_tabla")
		kit.add(p, plank, c.x, c.y + 6.0 + k * 1.75, 0.0, 0.0, "Tabla")
		plank.position.y = 10.35 - p.position.y
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var post := kit.block(Vector3(0.2, 1.9, 0.2), "madera_viga")
			kit.add(p, post, c.x + s * 1.1, c.y + 6.0 + k * 3.4, 0.0, 0.0, "Pilote")
			post.position.y = 9.4 - p.position.y
	kit.piece(p, ["galpon"], c.x - 8.0, c.y - 2.0, RegionKit.face(-8, -2, 0, 0), Callable(), 0.9)
	for q: Array in [["barril", 4, 1], ["barril", 5, 1.6], ["caja", 4.6, -0.6], ["costal", -4, 2]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	for i in 26:
		var a := TAU * i / 26.0
		kit.scatter("juncos" if i % 3 else "helecho", 36 + cos(a) * 21.5, 296 + sin(a) * 21.5, 0.9 + (i % 4) * 0.12)
	lantern(p, c.x + 2.4, c.y + 3.0)
	kit.shrine(p, "laguna", "Santuario de la Laguna", 22, 240)
	kit.chest(p, "laguna_cofre", c.x - 9.0, c.y - 4.4, 0.4, "oculto", 27)
	kit.trigger(p, "laguna", 36, 288, Vector3(52, 12, 52), "La Laguna Quieta")
	return p


func ermitano() -> Node3D:
	var c := Vector2(-90, 318)
	var p := _poi("ChozaErmitano", c.x, c.y)
	clear(c.x, c.y, 11.0)
	building(p, ["casa_a", "casa_b"], c.x - 2.0, c.y + 4.0, c.x, c.y - 8.0, Vector3(7, 3.0, 6), 0.75)
	campfire(p, c.x + 4.0, c.y - 3.0)
	for q: Array in [["lena", 5.5, 2], ["olla", 4.6, -1.8], ["banco_hechizos", -6.5, -2.0], ["estanteria", -6.8, 1.0], ["costal", 3, 1.4]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	for i in 5:
		kit.resource(p, "hierba" if i % 2 == 0 else "esencia", c.x + cos(i * 1.3) * 9.0, c.y + sin(i * 1.3) * 9.0)
	kit.chest(p, "ermitano_cofre", c.x + 1.8, c.y + 7.6, PI, "oculto", 28)
	kit.trigger(p, "choza_ermitano", c.x, c.y, Vector3(26, 10, 26), "Choza del Ermitaño")
	return p
