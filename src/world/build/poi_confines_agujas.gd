class_name PoiConfinesAgujas
extends PoiConfines
## The far country around the Ciudad de las Agujas (350-500 m from the well), and a few corners nearer home:
## the cataracts, a vineyard, a lighthouse without a sea, Flora's glasshouse, a graveyard of ships, an arena,
## a circus that never left, a forest of crystal, the sunken spires and the road of the kings.


func lugares() -> Array[Node3D]:
	return [catarata(), villa(), faro(), canada(), termas(), invernadero(), cristal(), barcos(), arena(), circo(),
		agujas_hundidas(), reyes(), posta(), ribera(), arcadas(), mirador_este(), ofrendas(), banos(), picota()]


## Twenty-three metres of river falling at once, and a hanging walkway in the spray.
func catarata() -> Node3D:
	var c := _flat("catarata")
	var p := _poi("Cataratas", c.x, c.y)
	clear(c.x, c.y, 13.0)
	kit.piece(p, ["tienda"], c.x + 6.0, c.y - 4.0, -0.9)
	campfire(p, c.x + 1.0, c.y + 1.0)
	_boat(p, c.x - 9.0, c.y + 7.0, -1.0, 1.1)
	for q: Array in [["caja", 4, 3], ["barril", 8, 1], ["mesa", -2, -4], ["silla", -3.2, -3.2], ["costal", 6, 3.6], ["lena", 3, -8]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	_scene(p, _mirador, c.x - 10.0, c.y - 2.0, 2.6, RegionKit.face(c.x - 10.0, c.y - 2.0, -178, -464))
	spot("catarata_muelle", c.x - 3.0, c.y + 2.0, -178, -464)
	npc(p, "nelida", c.x - 3.0, c.y + 2.0)
	kit.shrine(p, "cataratas", "Santuario de las Cataratas", -116, -426)
	kit.trigger(p, "cataratas", c.x - 14.0, c.y - 2.0, Vector3(70, 46, 60), "Cataratas de las Agujas")
	var f: Array = []
	for q: Array in info["falls"]:
		if Vector2(q[0], q[1]).distance_to(Vector2(-178, -464)) < 6.0:
			f = q
	var foot := Vector2(f[0], f[1])
	var ahead := Vector2(f[4], f[5])
	var side := ahead.orthogonal()
	if side.x < 0.0:
		side = -side
	var base := float(f[3])
	for i in 8:
		var q := foot + ahead * (1.0 + i * 0.16) + side * (i * 1.8 - 0.6)
		var slab := Node3D.new()
		slab.add_child(kit.boulder(Vector3(2.7, 0.9, 2.5), "roca", 60 + i), true)
		slab.add_child(kit.solid(Vector3(2.3, 0.7, 2.1), Vector3(0, -0.36, 0)), true)
		kit.add(p, slab, q.x, q.y, i * 0.7, base + 0.35 + i * 0.12 - kit.y(q.x, q.y), "Laja")
	var hole := foot + ahead * 1.0 - side * 0.4
	kit.quest(p, "hueco_catarata", "inscripcion", hole.x, hole.y, base + 0.66 - kit.y(hole.x, hole.y))
	var hide := foot + ahead * 1.3 + side * 3.6
	kit.chest(p, "secreto_catarata", hide.x, hide.y, atan2(-ahead.x, -ahead.y), "raro", 32, base + 1.02 - kit.y(hide.x, hide.y))
	kit.light(p, Color(0.45, 0.85, 1.0), 2.0, 10.0, hole.x, hole.y, base + 2.4 - kit.y(hole.x, hole.y))
	# The three bottles the river took: they lie on the banks downstream.
	var i := 1
	for want: float in [44.0, 100.0, 170.0]:
		var walked := 0.0
		var river: Array = info["river"]
		for k in range(1, river.size() - 1):
			var a := Vector2(river[k][0], river[k][1])
			var b := Vector2(river[k + 1][0], river[k + 1][1])
			if a.y < -462.0:
				continue
			walked += a.distance_to(b)
			if walked >= want:
				var bank := a + (b - a).normalized().orthogonal() * (float(info["river_half"]) + 1.8) * (1.0 if i % 2 else -1.0)
				clear(bank.x, bank.y, 1.6)
				kit.quest(p, "botella_rio_%d" % i, "frascos", bank.x, bank.y, 0.0, "", "botella_rio")
				break
		i += 1
	kit.quest_spawner(p, "a20_catarata", "catarata_ahogados", c.x - 12.0, c.y + 8.0, ["espectro", "espectro", "invocador"], 4, 30, 7.0, 0.3)
	return p


## Rows of vines up the slope, a press, and barrels somebody has been counting for them.
func villa() -> Node3D:
	var c := _flat("villa")
	var p := _poi("VillaAlba", c.x, c.y)
	clear(c.x, c.y, 21.0)
	building(p, ["casa_c", "casa_b"], c.x - 4.0, c.y - 13.0, c.x, c.y, Vector3(10, 3.4, 7), 1.1)
	clear(c.x - 4.0, c.y - 13.0, 9.0)
	building(p, ["casa_a", "casa_b"], c.x - 15.0, c.y + 4.0, c.x, c.y, Vector3(7, 3.0, 6), 0.85)
	kit.piece(p, ["establo"], c.x + 14.0, c.y - 7.0, RegionKit.face(14, -7, 0, 0), Callable(), 0.95)
	clear(c.x + 14.0, c.y - 7.0, 8.0)
	kit.piece(p, ["galpon"], c.x + 13.0, c.y + 9.0, RegionKit.face(13, 9, 0, 0))
	kit.piece(p, ["fuente"], c.x + 1.0, c.y, 0.0, Callable(), 0.7)
	for i in 9: # the vintage
		var b := kit.piece(p, ["barril"], c.x + 7.5 + (i % 3) * 1.0, c.y - 14.0 + (i / 3) * 0.02, 0.0, Callable(), 1.0, (i / 3) * 0.92)
		b.rotation.x = 0.0
	for q: Array in [["carro", 5, 7], ["barril", 7, 6], ["barril", 7.8, 7], ["mesa", -6, 6], ["silla", -4.8, 6.8], ["silla", -7.4, 6.6], ["costal", 9, 13], ["herramientas", 17, 4], ["caja", -11, -8]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	for l: Array in [[-5, -5], [6, -4], [-6, 10], [8, 12]]:
		lantern(p, c.x + l[0], c.y + l[1])
	fence(p, [c + Vector2(22, -14), c + Vector2(22, 2)])
	fence(p, [c + Vector2(-22, -10), c + Vector2(-22, 10), c + Vector2(-12, 18)])
	spot("villa_prensa", c.x + 3.6, c.y - 3.4, c.x + 13, c.y)
	spot("villa_mesa", c.x - 4.2, c.y + 5.2, c.x - 6, c.y + 6)
	npc(p, "remedios", c.x + 3.6, c.y - 3.4)
	kit.shrine(p, "villa", "Santuario de Villa Alba", -404, -206)
	kit.chest(p, "villa_cofre", c.x + 17.0, c.y + 11.0, -2.2, "comun", 27)
	kit.note(p, "nota_a1", c.x - 9.0, c.y - 6.4)
	kit.trigger(p, "villa_alba", c.x, c.y, Vector3(64, 14, 60), "Villa Alba")
	return p


## They built it before anyone checked for a coast.
func faro() -> Node3D:
	var c := _flat("faro")
	var p := _poi("FaroSinMar", c.x, c.y)
	clear(c.x, c.y, 13.0)
	var n := Node3D.new()
	n.add_child(kit.cylinder(3.6, 2.4, 15.0, "revoque", Vector3(0, -0.6, 0), 18), true)
	for i in 3: # red bands
		n.add_child(kit.cylinder(3.42 - i * 0.36, 3.24 - i * 0.36, 1.6, "teja", Vector3(0, 2.2 + i * 4.4, 0), 18), true)
	n.add_child(kit.cylinder(3.3, 3.3, 0.35, "piedra_sillar", Vector3(0, 14.4, 0), 18), true)
	for i in 12:
		var a := TAU * i / 12.0
		n.add_child(kit.box(Vector3(0.09, 1.0, 0.09), "hierro", Vector3(cos(a) * 3.1, 14.75, sin(a) * 3.1)), true)
	n.add_child(kit.cylinder(1.5, 1.5, 2.4, "vidrio_luz", Vector3(0, 14.75, 0), 12), true)
	n.add_child(kit.cylinder(1.9, 0.1, 1.7, "teja", Vector3(0, 17.1, 0), 14), true)
	n.add_child(kit.box(Vector3(1.3, 2.3, 0.3), "madera_tabla", Vector3(0, 0, -3.35)), true)
	n.add_child(kit.solid(Vector3(5.4, 17.0, 5.4)), true)
	kit.add(p, n, c.x, c.y - 3.0, 0.2, 0.0, "Faro")
	kit.beam(p, Color(1.0, 0.85, 0.5), c.x, c.y - 3.0, 14.0, 46.0, 1.6)
	kit.light(p, Color(1.0, 0.8, 0.45), 4.0, 34.0, c.x, c.y - 3.0, 16.0)
	building(p, ["casa_a"], c.x - 9.0, c.y + 3.0, c.x, c.y + 5.0, Vector3(6, 3, 5), 0.7)
	_boat(p, c.x + 7.0, c.y + 4.0, -1.0, 0.5)
	for q: Array in [["barril", 4.6, 2], ["caja", 5, 6], ["lena", -5, 8], ["mesa", -4.6, 1.8], ["silla", -3.6, 2.6]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	for i in 3:
		var a := TAU * i / 3.0 + 1.2
		kit.quest(p, "espejo_faro_%d" % (i + 1), "lente", c.x + cos(a) * 8.6, c.y - 1.0 + sin(a) * 8.6, 0.0, "", "espejo_faro")
	kit.siege(p, "lampara_faro", "faro", c.x + 1.0, c.y + 2.6, [["espectro", "espectro", "espectro"], ["espectro_vacio", "espectro_vacio", "hechicero_vacio"], ["guardian_vacio", "espectro_vacio", "espectro_vacio"]], 32, Vector3.ZERO, 9.0)
	spot("faro_puerta", c.x - 1.6, c.y + 2.0, c.x, c.y + 12.0)
	npc(p, "eliseo", c.x - 1.6, c.y + 2.0)
	kit.quest(p, "vista_faro", "telescopio", c.x + 4.6, c.y + 8.0, 0.0, "", "vista_agujas")
	kit.shrine(p, "faro", "Santuario del Faro", 428, -396)
	kit.chest(p, "faro_cofre", c.x - 11.5, c.y - 1.0, 1.0, "raro", 32)
	kit.trigger(p, "faro_sin_mar", c.x, c.y, Vector3(34, 26, 34), "El Faro sin Mar")
	return p


## A palisade across a dry gully. Everything stolen on the four roads sleeps here first.
func canada() -> Node3D:
	var c := _flat("canada")
	var p := _poi("GuaridaCanada", c.x, c.y)
	clear(c.x, c.y, 18.0)
	for i in 30: # the palisade: a ring of stakes open to the road
		var a := TAU * i / 30.0
		if absf(angle_difference(a, 0.35)) < 0.42 or absf(angle_difference(a, 0.35 + PI)) < 0.42:
			continue
		var at := c + Vector2(cos(a), sin(a)) * 18.5
		if not room(at.x, at.y, 0.4, 1.0) and Vector2(at).distance_to(c) > 40.0:
			continue
		var stake := Node3D.new()
		for k in 5:
			var h := 3.2 + ((i * 3 + k * 2) % 4) * 0.22
			stake.add_child(kit.cylinder(0.24, 0.2, h, "corteza", Vector3((k - 2) * 0.62, -0.4, 0), 7), true)
			stake.add_child(kit.cylinder(0.2, 0.02, 0.5, "corteza", Vector3((k - 2) * 0.62, h - 0.4, 0), 7), true)
		stake.add_child(kit.solid(Vector3(3.4, 3.4, 0.5)), true)
		kit.add(p, stake, at.x, at.y, -a + PI * 0.5, 0.0, "Empalizada")
	kit.piece(p, ["torre_vigia"], c.x + 9.0, c.y - 11.0, 0.7)
	clear(c.x + 9.0, c.y - 11.0, 4.0)
	for t: Array in [[-10, -7, 0.5], [-11, 5, 1.7], [4, -12, -0.2], [8, 11, 2.6]]:
		kit.piece(p, ["tienda"], c.x + t[0], c.y + t[1], t[2])
	campfire(p, c.x - 1.0, c.y - 4.0)
	brazier(p, c.x + 14.0, c.y + 2.0)
	brazier(p, c.x - 14.0, c.y - 2.0)
	for q: Array in [["jaula", 2.6, 9.6], ["carro", -4, 11], ["caja", -6, 12], ["caja", -7.2, 11.4], ["barril", -1, 12.4], ["baul", 9.6, 7.6], ["mesa", 3, -6.4], ["costal", 12, 6], ["lena", -5, -8]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	for i in 3:
		var q: Array = [[-9.0, -11.5], [12.0, -5.0], [5.0, 13.0]][i]
		kit.quest(p, "barril_alba_%d" % (i + 1), "barril", c.x + q[0], c.y + q[1], 0.0, "", "barril_alba")
	kit.chest(p, "canada_cofre", c.x + 11.0, c.y - 8.0, 2.6, "raro", 31)
	kit.trigger(p, "guarida_canada", c.x, c.y, Vector3(44, 14, 44), "Guarida de la Cañada")
	kit.spawner(p, "canada_a", c.x - 6.0, c.y + 4.0, ["bandolero", "bandolera", "bandolero"], 4, 28, 30, 6.0)
	kit.spawner(p, "canada_b", c.x + 7.0, c.y - 4.0, ["bruto_camino", "bandolera", "bandolero"], 4, 29, 31, 6.0)
	kit.quest_spawner(p, "a21_cosecha", "canada_jefe", c.x + 2.0, c.y + 2.0, ["bruto_camino"], 1, 31, 3.0, 1.0)
	return p


## Hot water, old steps and steam: the only place in the region where the guards take their boots off.
func termas() -> Node3D:
	var c := _flat("termas")
	var p := _poi("TermasDelEste", c.x, c.y)
	clear(c.x, c.y, 10.0)
	var pool: Array = info["pools"][2]
	var at := Vector2(pool[0], pool[1])
	for i in 11:
		var a := TAU * i / 11.0
		var q := at + Vector2(cos(a), sin(a)) * (float(pool[2]) + 3.4)
		if i % 3 == 0:
			kit.piece(p, [["columna_a", "columna_b"][i % 2]], q.x, q.y, a, Callable(), 0.9)
		else:
			_rock(p, Vector3(2.2, 1.1 + (i % 2) * 0.6, 1.9), q.x, q.y, 0.2)
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		kit.smoke(p, at.x + cos(a) * 4.0, at.y + sin(a) * 4.0, 0.2, 10, 2.0)
	kit.piece(p, ["escalinata"], at.x, at.y + 11.6, 0.0, Callable(), 0.5, -0.3)
	kit.piece(p, ["tienda"], c.x - 9.0, c.y + 6.0, 0.8)
	_scene(p, _mirador, c.x + 7.0, c.y + 5.0, 2.6, RegionKit.face(7, 5, 0, -18))
	for q: Array in [["mesa", -4, 7], ["silla", -3, 7.8], ["olla", -5, 8], ["velas", 2, 4.6], ["barril", -11, 3]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	kit.light(p, Color(0.5, 0.85, 1.0), 1.8, 16.0, at.x, at.y, 2.0)
	kit.shrine(p, "termas", "Santuario de las Termas", 456, 26)
	kit.chest(p, "termas_cofre", at.x - 13.0, at.y - 5.0, 1.2, "oculto", 28)
	kit.resource(p, "hierba", c.x + 12.0, c.y - 2.0)
	kit.note(p, "nota_a2", c.x - 6.0, c.y + 3.4)
	kit.trigger(p, "termas_este", at.x, at.y + 6.0, Vector3(40, 12, 44), "Termas del Este")
	return p


## Iron ribs and broken glass. Inside, the plants have reached an agreement.
func invernadero() -> Node3D:
	var c := _flat("invernadero")
	var p := _poi("InvernaderoFlora", c.x, c.y)
	clear(c.x, c.y, 15.0)
	var long := 22.0
	for i in 8:
		var z := c.y - long * 0.5 + i * long / 7.0
		var bay := Node3D.new()
		for s: float in [-1.0, 1.0]:
			bay.add_child(kit.box(Vector3(0.18, 3.0, 0.18), "hierro", Vector3(s * 6.0, 0, 0)), true)
			bay.add_child(kit.solid(Vector3(0.3, 3.0, 0.3), Vector3(s * 6.0, 0, 0)), true)
		for k in 9: # the round roof
			var a := PI * (k + 0.5) / 9.0
			var strut := kit.box(Vector3(2.2, 0.12, 0.14), "hierro")
			strut.position = Vector3(cos(a) * 6.0, 3.0 + sin(a) * 3.4, 0)
			strut.rotation.z = atan2(cos(a) * 3.4, -sin(a) * 6.0)
			bay.add_child(strut, true)
		kit.add(p, bay, c.x, z, 0.0, 0.0, "Costilla")
	for i in 7: # what is left of the glass, and a low wall
		var z := c.y - long * 0.5 + (i + 0.5) * long / 7.0
		for s: float in [-1.0, 1.0]:
			if (i == 3 and s > 0.0):
				continue
			var low := kit.block(Vector3(0.5, 0.9, long / 7.0), "piedra_sillar")
			kit.add(p, low, c.x + s * 6.0, z, 0.0, 0.0, "Zocalo")
			if (i * 3 + int(s)) % 4 != 0:
				var pane := kit.box(Vector3(0.04, 2.0, long / 7.0 - 0.3), "hielo", Vector3(0, 0.9, 0))
				kit.add(p, pane, c.x + s * 6.0, z, 0.0, 0.0, "Vidrio")
	for i in 5:
		for s: float in [-1.0, 1.0]:
			var q := Vector2(c.x + s * 3.4, c.y - 9.0 + i * 4.4)
			kit.add(p, kit.box(Vector3(2.4, 0.5, 3.0), "madera_viga"), q.x, q.y, 0.0, -0.05, "Cantero")
			for k in 4:
				kit.scatter(["girasol", "lavanda", "hierba_medicinal", "helecho", "flor_b"][(i + k + int(s > 0)) % 5], q.x - 0.7 + (k % 2) * 1.4, q.y - 0.8 + (k / 2) * 1.6, 1.0, -1.0, 0.42)
	kit.scatter("hongo_gigante", c.x - 0.4, c.y - 13.5, 1.0)
	kit.scatter("hongo_gigante", c.x + 9.0, c.y - 8.0, 1.5)
	building(p, ["casa_b"], c.x - 15.0, c.y + 9.0, c.x, c.y + 14.0, Vector3(7, 3, 6), 0.8)
	for i in 4:
		var q: Array = [[0.0, -9.0], [0.0, 6.5], [10.5, 2.0], [-10.5, -6.0]][i]
		kit.quest(p, "semilla_flora_%d" % (i + 1), "muestra", c.x + q[0], c.y + q[1], 0.0, "", "semilla_flora")
	kit.quest(p, "bulbo_flora", "corazon", c.x, c.y - 4.0)
	spot("invernadero_puerta", c.x + 1.0, c.y + 14.5, c.x, c.y)
	npc(p, "flora", c.x + 1.0, c.y + 14.5)
	kit.light(p, Color(0.55, 1.0, 0.6), 2.0, 14.0, c.x, c.y - 3.0, 3.6)
	kit.light(p, Color(0.95, 0.6, 0.85), 1.6, 12.0, c.x, c.y + 6.0, 3.2)
	kit.chest(p, "invernadero_cofre", c.x + 1.6, c.y - 11.6, PI, "raro", 29)
	kit.resource(p, "hierba", c.x + 10.0, c.y + 9.0)
	kit.resource(p, "hierba", c.x - 10.0, c.y + 1.0)
	kit.trigger(p, "invernadero", c.x, c.y, Vector3(46, 14, 48), "Invernadero de Flora")
	kit.quest_spawner(p, "a23_invernadero", "invernadero_musgo", c.x + 3.0, c.y + 2.0, ["guardian_musgo", "guardian_musgo", "acechador"], 3, 29, 5.0, 0.4)
	return p


func cristal() -> Node3D:
	var c := _flat("cristal")
	var p := _poi("BosqueCristal", c.x, c.y)
	clear(c.x, c.y, 6.0)
	for q: Array in [[0, 0, 3.0, 20.0], [-18, 12, 2.2, 14.0], [16, -16, 2.2, 14.0], [-14, -18, 2.0, 14.0], [20, 14, 2.0, 14.0]]:
		kit.light(p, Color(0.7, 0.4, 1.0) if int(q[0]) % 4 == 0 else Color(0.4, 0.7, 1.0), q[2], q[3], c.x + q[0], c.y + q[1], 3.0)
	kit.scatter("cristal_gigante", c.x, c.y - 7.0, 1.3)
	for q: Array in [[-10, 4], [9, 8], [12, -9], [-16, -8], [-2, 18], [20, 2]]:
		clear(c.x + q[0], c.y + q[1], 1.6)
		kit.resource(p, "esencia", c.x + q[0], c.y + q[1])
	kit.piece(p, ["fractura_marco"], c.x + 2.0, c.y - 3.0, 0.4)
	kit.shrine(p, "cristal", "Santuario del Bosque de Cristal", 446, 252)
	kit.chest(p, "cristal_cofre", c.x - 6.0, c.y - 10.0, 0.6, "raro", 33)
	kit.note(p, "nota_a3", c.x + 5.0, c.y + 3.0)
	kit.trigger(p, "bosque_cristal", c.x, c.y, Vector3(64, 16, 64), "Bosque de Cristal")
	kit.spawner(p, "cristal_a", c.x + 8.0, c.y + 10.0, ["acechador_vacio", "acechador_vacio", "espectro_vacio"], 4, 31, 33, 8.0)
	kit.spawner(p, "cristal_b", c.x - 12.0, c.y - 6.0, ["guardian_vacio", "hechicero_vacio"], 3, 31, 33, 7.0)
	return p


## Hull ribs, a stern standing up, masts like dead trees. There is no water for sixty leagues.
func barcos() -> Node3D:
	var c := _flat("barcos")
	var p := _poi("CementerioBarcos", c.x, c.y)
	clear(c.x, c.y, 12.0)
	_wreck(p, c + Vector2(-13.0, -11.0), 0.6, 15.0, true)
	_wreck(p, c + Vector2(15.0, 9.0), -1.1, 12.0, false)
	_wreck(p, c + Vector2(-8.0, 20.0), 2.4, 10.0, false)
	for i in 5:
		_boat(p, c.x + [18, -22, 4, 24, -3][i], c.y + [-14, 8, -20, -4, 6][i], -1.0, i * 1.3)
	for q: Array in [["barril", 2, -5], ["barril", 3, -4.2], ["caja", -4, 3], ["baul", 9, 3], ["cadena", -2, -8], ["huesos", 6, 12], ["calaveras", -14, 2], ["costal", 11, -2]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	kit.piece(p, ["campana", "farol"], c.x + 1.0, c.y + 1.0, 0.4)
	kit.chest(p, "barcos_cofre", c.x - 13.0, c.y - 9.6, 0.6, "raro", 33)
	kit.chest(p, "barcos_oculto", c.x + 19.0, c.y + 14.0, 2.0, "oculto", 32)
	kit.note(p, "nota_a4", c.x + 0.6, c.y - 2.4)
	kit.trigger(p, "cementerio_barcos", c.x, c.y, Vector3(66, 16, 66), "Cementerio de Barcos")
	kit.spawner(p, "barcos_a", c.x + 4.0, c.y + 4.0, ["esbirro_oseo", "esbirro_oseo", "espectro", "hechicero"], 6, 30, 33, 9.0)
	kit.spawner(p, "barcos_b", c.x - 12.0, c.y - 4.0, ["invocador", "esbirro_oseo"], 4, 31, 33, 7.0)
	return p


func _wreck(p: Node3D, at: Vector2, yaw: float, long: float, mast: bool) -> void:
	_at = at
	_yaw = yaw
	clear(at.x, at.y, long * 0.55)
	var n := int(long / 1.5)
	for i in n:
		var t := (i + 0.5) / n * 2.0 - 1.0
		var wide := long * 0.2 * (1.0 - pow(absf(t), 2.4) * 0.8)
		for s: float in [-1.0, 1.0]:
			if (i * 5 + int(s)) % 7 == 0:
				continue
			var frame := rib(long * 0.26, -long * 0.06, 0.16, "madera_viga")
			if i % 2 == 0:
				frame.add_child(kit.solid(Vector3(0.4, long * 0.22, 0.4)), true)
			_b(p, frame, s * wide, t * long * 0.5, 0.0 if s > 0.0 else PI, -0.3, "Cuaderna")
			if (i * 3 + int(s)) % 4 != 0:
				var plank := kit.box(Vector3(0.1, long * 0.1, long / n), "madera_tabla", Vector3(0, 0.0, 0))
				plank.rotation.z = -s * 0.25
				_b(p, plank, s * (wide + 0.35), t * long * 0.5, 0.0, 0.2, "Tablazon")
	var keel := kit.box(Vector3(0.4, 0.5, long * 1.02), "madera_viga")
	_b(p, keel, 0, 0, 0.0, -0.1, "Quilla")
	if mast:
		var pole := Node3D.new()
		pole.add_child(kit.cylinder(0.26, 0.16, 9.0, "madera_viga", Vector3.ZERO, 9), true)
		pole.add_child(kit.box(Vector3(4.6, 0.16, 0.16), "madera_viga", Vector3(0, 6.6, 0)), true)
		pole.add_child(kit.box(Vector3(2.4, 2.8, 0.04), "tela", Vector3(-0.9, 3.8, 0.1)), true)
		pole.add_child(kit.solid(Vector3(0.5, 6.0, 0.5)), true)
		pole.rotation.z = 0.24
		_b(p, pole, 0.0, 1.5, 0.3, -0.2, "Palo")


## Sand, tiers and a gate for each side. Gualberto still sells tickets.
func arena() -> Node3D:
	var c := _flat("arena")
	var p := _poi("ArenaCampeones", c.x, c.y)
	clear(c.x, c.y, 33.0)
	var sand := kit.cylinder(17.0, 17.0, 0.1, "revoque", Vector3(0, 0.02, 0), 40)
	kit.add(p, sand, c.x, c.y, 0.0, 0.0, "Arena")
	for i in 24:
		var a := TAU * i / 24.0
		if i in [0, 12, 6]: # gates east, west and south
			continue
		var d := Vector2(cos(a), sin(a))
		for k in 3: # three tiers
			var r := 19.0 + k * 2.2
			var h := 1.5 + k * 1.2
			if k == 2 and i % 5 == 1: # a gap in the top tier
				continue
			var step := kit.block(Vector3(r * TAU / 24.0 + 0.25, h, 2.3), "piedra_sillar" if k % 2 == 0 else "piedra_rustica")
			kit.add(p, step, c.x + d.x * r, c.y + d.y * r, -a + PI * 0.5, -0.4, "Grada")
		if i % 4 == 2:
			kit.piece(p, ["columna_a"], c.x + d.x * 26.4, c.y + d.y * 26.4, a, Callable(), 1.3)
	for q: Array in [[21.5, 0.0], [-21.5, 0.0], [0.0, 21.5]]:
		kit.piece(p, ["arco"], c.x + q[0], c.y + q[1], RegionKit.face(q[0], q[1], 0, 0), Callable(), 1.3, -0.2)
		for s: float in [-1.0, 1.0]:
			var side := Vector2(q[0], q[1]).normalized().orthogonal() * s * 4.6
			brazier(p, c.x + q[0] * 0.8 + side.x, c.y + q[1] * 0.8 + side.y, 0.0, Color(1.0, 0.55, 0.22), 2.6)
	for q: Array in [["huesos", 8, 6], ["huesos", -9, -5], ["escombros", 12, -9], ["cadena", -6, 10]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	kit.siege(p, "campana_arena", "alarma", c.x, c.y, [["fiera_monte", "fiera_monte", "fiera_monte"], ["bandolero", "bandolero", "bandolera", "bruto_camino"], ["toro_ceniza", "toro_ceniza"],
		["guardian_vacio", "guardia_orden", "adepto_circulo", "hechicero"]], 33, Vector3.ZERO, 13.0)
	spot("arena_taquilla", c.x + 29.0, c.y - 5.0, c.x + 40, c.y)
	npc(p, "gualberto", c.x + 29.0, c.y - 5.0)
	kit.piece(p, ["puesto_mercado"], c.x + 30.0, c.y - 8.0, RegionKit.face(30, -8, 30, 10))
	sign_post(p, c.x + 33.0, c.y + 5.0, [["Arena", c.x, c.y], ["Las Agujas", 0, 0], ["Barcos", 404, 412], ["Circo", -334, 404]])
	kit.shrine(p, "arena", "Santuario de la Arena", 8, 404)
	kit.chest(p, "arena_cofre", c.x - 27.0, c.y + 7.0, 1.2, "raro", 33)
	kit.trigger(p, "arena_campeones", c.x, c.y, Vector3(64, 16, 64), "Arena de los Campeones")
	return p


## Striped tents gone grey. The music is on time every night.
func circo() -> Node3D:
	var c := _flat("circo")
	var p := _poi("CircoAbandonado", c.x, c.y)
	clear(c.x, c.y, 26.0)
	_tent(p, c + Vector2(-6.0, -8.0), 9.0, 7.5, ["8a2f35", "c8b48a"])
	_tent(p, c + Vector2(14.0, 6.0), 4.6, 4.8, ["3a4f7a", "c8b48a"])
	_tent(p, c + Vector2(-16.0, 13.0), 4.2, 4.6, ["4a6a3a", "c8b48a"])
	# The carousel: eight horses that no longer go round.
	var ride := Node3D.new()
	ride.add_child(kit.cylinder(4.2, 4.2, 0.35, "madera_tabla", Vector3(0, -0.05, 0), 20), true)
	ride.add_child(kit.cylinder(0.35, 0.3, 4.0, "madera_viga", Vector3.ZERO, 10), true)
	ride.add_child(kit.cylinder(4.4, 0.2, 1.5, "tela", Vector3(0, 3.7, 0), 16), true)
	for i in 6:
		var a := TAU * i / 6.0
		var at := Vector3(cos(a) * 3.1, 0.3 + (i % 3) * 0.3, sin(a) * 3.1)
		ride.add_child(kit.cylinder(0.04, 0.04, 3.6, "bronce", Vector3(at.x, 0.2, at.z), 6), true)
		var horse := Node3D.new()
		horse.add_child(kit.boulder(Vector3(0.42, 0.55, 1.2), ["revoque", "cuero", "obsidiana"][i % 3], i, Vector3(0, 0.95, 0)), true)
		horse.add_child(kit.boulder(Vector3(0.24, 0.75, 0.34), ["revoque", "cuero", "obsidiana"][i % 3], i + 5, Vector3(0, 1.4, -0.55)), true)
		horse.add_child(kit.boulder(Vector3(0.22, 0.26, 0.55), ["revoque", "cuero", "obsidiana"][i % 3], i + 9, Vector3(0, 1.72, -0.75)), true)
		for sx: float in [-0.14, 0.14]:
			for sz: float in [-0.4, 0.4]:
				horse.add_child(kit.box(Vector3(0.08, 0.75, 0.08), "madera_viga", Vector3(sx, 0.1, sz)), true)
		horse.position = at
		horse.rotation.y = -a
		ride.add_child(horse, true)
	ride.add_child(kit.solid(Vector3(6.0, 3.0, 6.0)), true)
	kit.add(p, ride, c.x + 6.0, c.y - 17.0, 0.0, 0.0, "Calesita")
	clear(c.x + 6.0, c.y - 17.0, 6.0)
	for q: Array in [["carro", 8, 14], ["carro", 12, 16], ["jaula", 3, 12], ["jaula", 6, 11.4], ["caja", -2, 8], ["barril", -10, 6], ["baul", 10, 1.6], ["costal", -9, 7], ["puesto_mercado", -20, -3]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	_scene(p, _banderines, c.x - 1.0, c.y + 18.0, 4.0, 0.4)
	for l: Array in [[2, 3], [-13, 2], [10, -4], [-6, 14]]:
		lantern(p, c.x + l[0], c.y + l[1])
	for i in 3:
		var q: Array = [[-20.0, 9.0], [18.0, 11.0], [11.0, -13.0]][i]
		kit.quest(p, "cartel_circo_%d" % (i + 1), "papeles", c.x + q[0], c.y + q[1], 0.0, "", "cartel_circo")
	kit.siege(p, "funcion_circo", "alarma", c.x - 6.0, c.y + 4.0, [["esbirro_oseo", "esbirro_oseo", "esbirro_oseo", "esbirro_oseo"], ["fiera_monte", "fiera_monte", "espectro"], ["invocador", "hechicero", "espectro", "espectro"]], 31, Vector3.ZERO, 11.0)
	kit.note(p, "nota_a5", c.x - 0.6, c.y - 0.4)
	kit.shrine(p, "circo", "Santuario del Circo", -300, 382)
	kit.chest(p, "circo_cofre", c.x - 6.0, c.y - 12.6, 0.1, "raro", 32)
	kit.trigger(p, "circo", c.x, c.y, Vector3(60, 16, 60), "El Circo de los Hermanos Pena")
	return p


## Round tent: wall and roof in wedges of two cloths, with a door towards the plaza of the circus.
func _tent(p: Node3D, at: Vector2, r: float, h: float, colors: Array) -> void:
	clear(at.x, at.y, r + 1.0)
	var n := Node3D.new()
	var parts := 16
	for i in parts:
		var a0 := TAU * i / parts
		var a1 := TAU * (i + 1) / parts
		var p0 := Vector3(cos(a0) * r, 0, sin(a0) * r)
		var p1 := Vector3(cos(a1) * r, 0, sin(a1) * r)
		var wall := h * 0.42
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var up := Vector3(0, wall, 0)
		var top := Vector3(0, h, 0)
		var eave := 1.08
		var tris: Array = [[p0 * eave + up * 0.96, p1 * eave + up * 0.96, (p0 + p1) * 0.22 + Vector3(0, lerpf(wall, h, 0.42), 0)],
			[p0 * eave + up * 0.96, (p0 + p1) * 0.22 + Vector3(0, lerpf(wall, h, 0.42), 0), p0 * 0.44 + Vector3(0, lerpf(wall, h, 0.42), 0)],
			[p1 * eave + up * 0.96, p1 * 0.44 + Vector3(0, lerpf(wall, h, 0.42), 0), (p0 + p1) * 0.22 + Vector3(0, lerpf(wall, h, 0.42), 0)],
			[p0 * 0.44 + Vector3(0, lerpf(wall, h, 0.42), 0), p1 * 0.44 + Vector3(0, lerpf(wall, h, 0.42), 0), top]]
		var door := i in [int(parts * 0.25) - 1, int(parts * 0.25)]
		if not door:
			tris.append_array([[p0 - Vector3(0, 0.4, 0), p1 - Vector3(0, 0.4, 0), p1 + up], [p0 - Vector3(0, 0.4, 0), p1 + up, p0 + up]])
			var box := kit.solid(Vector3(p0.distance_to(p1), wall, 0.25))
			box.position = (p0 + p1) * 0.5
			box.rotation.y = -(a0 + a1) * 0.5 + PI * 0.5
			n.add_child(box, true)
		for t: Array in tris:
			for v: Vector3 in t:
				st.add_vertex(v)
		st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		var m := kit.material("tela").duplicate() as StandardMaterial3D
		m.albedo_color = Color(colors[i % 2]).darkened(0.18)
		m.roughness = 0.95
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.resource_name = "lona_" + String(colors[i % 2])
		mi.material_override = m
		mi.name = "Lona"
		n.add_child(mi, true)
	n.add_child(kit.cylinder(0.14, 0.12, h + 1.2, "madera_viga"), true)
	n.add_child(kit.box(Vector3(1.2, 0.5, 0.03), "tela", Vector3(0.65, h + 0.6, 0)), true)
	n.add_child(kit.solid(Vector3(0.4, h, 0.4)), true)
	kit.add(p, n, at.x, at.y, 0.0, 0.0, "Carpa")
	kit.light(p, Color(1.0, 0.6, 0.35), 1.6, r * 1.4, at.x, at.y, h * 0.45)


## Three spires that went in head first when the well was dug.
func agujas_hundidas() -> Node3D:
	var c := _flat("agujas_hundidas")
	var p := _poi("AgujasHundidas", c.x, c.y)
	clear(c.x, c.y, 15.0)
	for q: Array in [["aguja_a", -10.0, -5.0, 0.42, -7.0], ["aguja_b", 9.0, 6.0, -0.5, -16.0], ["aguja_a", 2.0, 14.0, 0.7, -12.0]]:
		var s := kit.piece(p, [q[0]], c.x + q[1], c.y + q[2], q[1] * 0.3, Callable(), 1.0, q[4])
		s.rotation.x = q[3]
		clear(c.x + q[1], c.y + q[2], 6.0)
	for i in 10:
		var a := TAU * i / 10.0
		_rock(p, Vector3(2.0 + i % 3, 1.6 + i % 2, 2.2), c.x + cos(a) * 14.0, c.y + sin(a) * 14.0, 0.3)
	kit.light(p, Color(0.65, 0.4, 1.0), 2.4, 20.0, c.x, c.y, 3.0)
	kit.piece(p, ["altar"], c.x - 1.0, c.y + 1.0, 0.3)
	for q: Array in [[-5, 6], [6, -4]]:
		kit.resource(p, "esencia", c.x + q[0], c.y + q[1])
	kit.chest(p, "hundidas_cofre", c.x + 1.0, c.y - 8.0, 0.2, "raro", 33)
	kit.note(p, "nota_a6", c.x + 3.0, c.y + 2.6)
	kit.trigger(p, "agujas_hundidas", c.x, c.y, Vector3(46, 18, 46), "Las Agujas Hundidas")
	kit.spawner(p, "hundidas", c.x, c.y - 2.0, ["guardian_vacio", "espectro_vacio", "hechicero_vacio", "acechador_vacio"], 5, 31, 34, 8.0)
	return p


## The road of the kings: eight stone guards on the west road, each with its own way of not looking at you.
func reyes() -> Node3D:
	var p := _poi("PaseoReyes", -452, 16)
	for i in 4:
		for s: float in [-1.0, 1.0]:
			var x := -486.0 + i * 17.0
			var best := 16.0
			for q in _road_points("oeste"):
				if absf((q as Vector2).x - x) < 3.0:
					best = (q as Vector2).y
			var z := best + s * 9.0
			if not room(x, z, 1.4, 0.5):
				continue
			clear(x, z, 3.0)
			kit.add(p, kit.block(Vector3(3.4, 1.3, 3.4), "piedra_sillar"), x, z, 0.0, -0.3, "Pedestal")
			kit.piece(p, ["estatua_guardian"], x, z, RegionKit.face(x, z, x, best), Callable(), 2.3, 0.95)
			kit.add(p, kit.solid(Vector3(2.0, 5.0, 2.0)), x, z, 0.0, 1.0, "Solido")
	kit.trigger(p, "paseo_reyes", -460, 16, Vector3(76, 14, 34), "Paseo de los Reyes")
	return p


## The last inn before the west gate: hay, a trough and gossip.
func posta() -> Node3D:
	var c := _flat("posta")
	var p := _poi("PostaOeste", c.x, c.y)
	clear(c.x, c.y, 12.0)
	building(p, ["taberna", "casa_b"], c.x - 2.0, c.y - 7.0, c.x, c.y + 6.0, Vector3(9, 3.2, 7), 0.9)
	clear(c.x - 2.0, c.y - 7.0, 7.0)
	for q: Array in [["heno", 8, -4], ["heno", 9, -3], ["carro", 9, 2], ["barril", -8, 1], ["barril", -9, 1.8], ["mesa", -4, 3], ["silla", -3, 3.8], ["silla", -5.2, 3.6], ["costal", 6, -7], ["rueda", 10.6, -1]]:
		_put(p, q[0], c.x + q[1], c.y + q[2])
	lantern(p, c.x + 3.6, c.y + 4.0)
	lantern(p, c.x - 7.0, c.y + 4.6)
	kit.chest(p, "posta_cofre", c.x + 5.0, c.y - 9.6, 2.6, "comun", 26)
	sign_post(p, c.x + 8.0, c.y + 7.0, [["Las Agujas", 0, 0], ["Villa Alba", -430, -230], ["Lago Espejo", -404, 206], ["Marjal", -600, 14]])
	kit.trigger(p, "posta_oeste", c.x, c.y, Vector3(30, 10, 30), "Posta del Oeste")
	return p


func ribera() -> Node3D:
	var c := _flat("ribera")
	var p := _poi("LagoEspejo", c.x, c.y)
	clear(c.x + 2.0, c.y, 8.0)
	var from := Vector2(-450, 210)
	for k in 7:
		var q := from + Vector2(2.3 * k, 0)
		var plank := kit.block(Vector3(2.4, 0.16, 2.1), "madera_tabla")
		kit.add(p, plank, q.x, q.y, 0.0, 0.0, "Tabla")
		plank.position.y = maxf(13.4, kit.y(from.x, from.y) - k * 0.2) - p.position.y
		for s: float in [-1.0, 1.0]:
			if k % 2 == 0:
				var post := kit.block(Vector3(0.18, 3.4, 0.18), "madera_viga")
				kit.add(p, post, q.x, q.y + s * 1.0, 0.0, 0.0, "Pilote")
				post.position.y = 11.2 - p.position.y
	_boat(p, -434, 214, 13.0, 1.4)
	_boat(p, -420, 190, 13.0, 0.3)
	_scene(p, _mirador, c.x - 1.0, c.y + 7.0, 2.6, RegionKit.face(-1, 7, 46, 0))
	kit.piece(p, ["tienda"], c.x - 1.0, c.y - 6.0, 0.6)
	campfire(p, c.x + 3.0, c.y - 4.0)
	kit.quest(p, "vista_lago", "telescopio", c.x + 1.0, c.y + 3.0, 0.0, "", "vista_agujas")
	# The island with one tree
	kit.add(p, kit.boulder(Vector3(13.0, 5.4, 12.0), "pasto_tierra", 12), -402, 208, 0.0, 0.0, "Isla")
	var isle := p.get_node("Isla") as Node3D
	isle.position.y = 11.6 - p.position.y
	kit.add(p, kit.solid(Vector3(8.6, 4.6, 8.0)), -402, 208, 0.0, 0.0, "IslaSolida")
	(p.get_node("IslaSolida") as Node3D).position.y = 9.6 - p.position.y
	for i in 14: # stepping stones from the landing
		kit.add(p, kit.block(Vector3(2.2, 1.0, 2.2), "roca"), -407.0 - i * 2.1, 208.0 + sin(i) * 0.5, sin(i * 1.7) * 0.3, 0.0, "Paso")
		(p.get_child(p.get_child_count() - 1) as Node3D).position.y = (12.84 if i == 0 else 12.5) - p.position.y
	kit.scatter("cerezo", -402, 207, 1.15, 0.4, 14.0 - kit.y(-402, 207))
	kit.chest(p, "secreto_isla_espejo", -399.6, 209.6, -1.0, "raro", 29, 14.15 - kit.y(-399.6, 209.6))
	kit.shrine(p, "lago", "Santuario del Lago Espejo", -432, 252)
	kit.trigger(p, "lago_espejo", -420, 206, Vector3(90, 16, 100), "Lago Espejo")
	return p


func arcadas() -> Node3D:
	var c := _flat("arcadas")
	var p := _poi("ArcadasViejas", c.x, c.y)
	var dir := Vector2(0.9, -0.43)
	for i in 8:
		var q := c + dir * (i * 8.4 - 30.0) + Vector2(4, 14)
		if i in [3, 6] or not room(q.x, q.y, 1.5, 0.6):
			continue
		clear(q.x, q.y, 3.4)
		_arch(p, q, atan2(-dir.y, dir.x), 10.0 - (3.0 if i in [2, 7] else 0.0), i in [2, 7])
	kit.piece(p, ["escombros"], c.x + 2.0, c.y + 18.0, 0.8)
	kit.chest(p, "arcadas_cofre", c.x - 8.0, c.y + 24.0, 0.6, "comun", 28)
	kit.trigger(p, "arcadas_viejas", c.x, c.y + 14.0, Vector3(66, 18, 44), "Las Arcadas")
	kit.spawner(p, "arcadas", c.x + 4.0, c.y + 20.0, ["bandolero", "bandolera", "bandolera"], 4, 27, 30, 7.0)
	return p


func mirador_este() -> Node3D:
	var c := _flat("mirador_este")
	var p := _poi("MiradorEste", c.x, c.y)
	clear(c.x, c.y, 9.0)
	kit.piece(p, ["piso_circular"], c.x, c.y, 0.0, Callable(), 0.8, -0.05)
	for i in 5:
		var a := TAU * i / 5.0 + 0.6
		kit.piece(p, [["columna_a", "columna_b"][i % 2]], c.x + cos(a) * 6.0, c.y + sin(a) * 6.0, a)
	kit.quest(p, "vista_este", "telescopio", c.x, c.y + 1.0, 0.0, "", "vista_agujas")
	_scene(p, _banderines, c.x - 7.0, c.y + 6.0, 3.0, 0.9)
	kit.chest(p, "mirador_este_cofre", c.x + 6.0, c.y - 7.0, 0.8, "raro", 30)
	kit.trigger(p, "mirador_este", c.x, c.y, Vector3(26, 14, 26), "Mirador del Este")
	return p


func ofrendas() -> Node3D:
	var c := _flat("ofrendas")
	var p := _poi("ArbolLamparas", c.x, c.y)
	clear(c.x, c.y, 8.0)
	kit.scatter("arbol_dorado", c.x, c.y, 2.3)
	kit.add(p, kit.solid(Vector3(1.4, 5.0, 1.4)), c.x, c.y, 0.0, 0.0, "Tronco")
	for i in 10: # lamps hung from the branches
		var a := TAU * i / 10.0
		var r := 3.2 + (i % 3) * 1.3
		var lamp := Node3D.new()
		lamp.add_child(kit.box(Vector3(0.02, 1.6, 0.02), "cuero", Vector3(0, 0.3, 0)), true)
		lamp.add_child(kit.cylinder(0.16, 0.12, 0.32, "vidrio_luz", Vector3.ZERO, 8), true)
		kit.add(p, lamp, c.x + cos(a) * r, c.y + sin(a) * r, 0.0, 2.9 + (i * 3 % 4) * 0.45, "Lampara")
	kit.light(p, Color(1.0, 0.72, 0.4), 3.0, 17.0, c.x + 2.0, c.y + 2.0, 3.6)
	for i in 6:
		_at = c + Vector2.from_angle(TAU * i / 6.0 + 0.2) * 6.4
		_yaw = RegionKit.face(_at.x, _at.y, c.x, c.y)
		_p(p, "velas", 0, 0, 0.0, 0.9)
		_s("flor_a", 0.8, 0.3)
	kit.chest(p, "lamparas_cofre", c.x - 4.0, c.y - 5.0, 0.6, "oculto", 25)
	kit.note(p, "nota_a7", c.x + 4.0, c.y + 3.0)
	kit.trigger(p, "arbol_lamparas", c.x, c.y, Vector3(24, 12, 24), "Árbol de las Lámparas")
	return p


## A roofless bath-house between the crypts of nobody: columns, a dry basin and one good secret.
func banos() -> Node3D:
	var c := _flat("banos")
	var p := _poi("BanosViejos", c.x, c.y)
	clear(c.x, c.y, 10.0)
	kit.piece(p, ["piso_circular"], c.x, c.y, 0.0, Callable(), 1.1, -0.05)
	kit.piece(p, ["fuente"], c.x, c.y, 0.3, Callable(), 0.9)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		kit.piece(p, [["columna_a", "columna_b", "pilar_roto"][i % 3]], c.x + cos(a) * 7.6, c.y + sin(a) * 7.6, a)
	for s: float in [-1.0, 1.0]:
		kit.piece(p, ["muro_a" if s > 0.0 else "muro_b"], c.x + s * 9.6, c.y - 2.0, PI * 0.5, Callable(), 1.0, -0.2)
	kit.chest(p, "banos_cofre", c.x + 2.0, c.y - 9.0, 0.2, "raro", 25)
	kit.resource(p, "hierba", c.x - 6.0, c.y + 4.0)
	kit.trigger(p, "banos_viejos", c.x, c.y, Vector3(26, 10, 26), "Baños Viejos")
	kit.spawner(p, "banos", c.x, c.y + 5.0, ["fiera_monte", "fiera_monte"], 2, 23, 25, 5.0)
	return p


func picota() -> Node3D:
	var c := _flat("picota")
	var p := _poi("Picota", c.x, c.y)
	clear(c.x, c.y, 6.0)
	kit.add(p, kit.block(Vector3(5.0, 0.9, 4.0), "madera_tabla"), c.x, c.y, 0.3, -0.1, "Tarima")
	kit.piece(p, ["jaula"], c.x + 1.0, c.y - 0.4, 0.5, Callable(), 0.8, 0.8)
	kit.piece(p, ["cadena"], c.x - 1.4, c.y, 0.0, Callable(), 1.0, 0.8)
	kit.piece(p, ["huesos"], c.x + 3.6, c.y + 2.4, 0.4)
	kit.scatter("arbol_muerto_a", c.x - 5.0, c.y - 3.0, 1.2)
	kit.note(p, "nota_a8", c.x + 1.0, c.y + 3.6)
	kit.chest(p, "picota_cofre", c.x - 3.6, c.y + 3.0, 2.4, "comun", 23)
	kit.trigger(p, "picota", c.x, c.y, Vector3(18, 8, 18), "La Picota")
	return p


const FAR_GROUPS := [
	[-60, -480, ["fiera_monte", "fiera_monte"], 3, 27, 29], [60, -480, ["bandolero", "bandolera", "bruto_camino"], 4, 27, 29], [-250, -450, ["guardian_musgo", "acechador"], 4, 28, 30],
	[-360, -420, ["toro_ceniza", "toro_ceniza"], 2, 28, 30], [-470, -360, ["espectro", "hechicero"], 4, 28, 30], [-490, -160, ["fiera_monte"], 3, 27, 29],
	[-370, -120, ["bandolero", "bandolera", "bandolero"], 4, 26, 28], [-490, 100, ["guardia_orden", "adepto_circulo"], 4, 27, 29], [-340, 130, ["guardian_musgo", "acechador"], 3, 26, 28],
	[-480, 300, ["toro_ceniza", "fiera_monte"], 3, 28, 30], [-420, 420, ["invocador", "esbirro_oseo", "esbirro_oseo"], 5, 29, 31], [-240, 380, ["espectro", "acechador"], 4, 28, 30],
	[-260, 480, ["bandolero", "bruto_camino", "bandolera"], 4, 29, 31], [-90, 390, ["fiera_monte", "fiera_monte"], 3, 28, 30], [90, 480, ["toro_ceniza"], 2, 30, 32],
	[120, 380, ["guardia_orden", "guardia_orden", "adepto_circulo"], 4, 29, 31], [200, 470, ["guardian_musgo", "guardian_musgo"], 2, 30, 32], [320, 340, ["bandolera", "bandolero", "bruto_camino"], 4, 30, 32],
	[480, 360, ["acechador_vacio", "espectro_vacio"], 4, 31, 33], [370, 270, ["fiera_monte"], 3, 30, 32], [490, 180, ["espectro_vacio", "hechicero_vacio"], 3, 31, 33],
	[350, 90, ["toro_ceniza"], 2, 29, 31], [490, -80, ["guardia_orden", "adepto_circulo"], 4, 29, 31], [380, -90, ["fiera_monte", "fiera_monte"], 3, 28, 30],
	[380, -280, ["bandolero", "bandolera"], 4, 29, 31], [490, -340, ["espectro", "espectro", "hechicero"], 4, 30, 32], [360, -460, ["guardian_musgo", "acechador"], 4, 29, 31],
	[280, -390, ["bruto_camino", "bandolera", "bandolera"], 4, 29, 31], [120, -340, ["toro_ceniza"], 1, 26, 28], [-190, -350, ["acechador", "acechador"], 4, 26, 28],
	[-380, 60, ["guardia_orden", "guardia_orden"], 3, 26, 28], [260, 340, ["acechador", "hechicero"], 4, 29, 31],
]
