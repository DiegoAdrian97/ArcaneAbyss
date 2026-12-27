class_name PoiAfueras
extends PoiValle
## Around the Ciudad de las Agujas: roads, rifts, quarry, fort, graveyard, burnt farm, observatory and the fallen spire.

const VOID := ["espectro_vacio", "hechicero_vacio", "guardian_vacio"]


func _pass(name: String, title: String, x: float, z: float, tx: float, tz: float, target: String, entry: String, flag: String, locked: String) -> Node3D:
	var p := _poi(name, x, z)
	var yaw := RegionKit.face(x, z, tx, tz)
	var out := (Vector2(x, z) - Vector2(tx, tz)).normalized()
	var side := out.orthogonal()
	var door := Vector2(x, z) + out * 5.0
	var arch := kit.piece(p, ["arco"], door.x, door.y, yaw, func() -> Node3D: return kit.block(Vector3(5, 4, 0.8), "piedra_sillar"), 1.5, -0.2)
	if arch == null:
		kit.missing["arco"] = true
	for s: float in [-1.0, 1.0]:
		var at := door + side * s * 7.0
		_rock(p, Vector3(5.0, 6.0, 5.0), at.x, at.y, 1.4)
		brazier(p, x + side.x * s * 4.4 - out.x, z + side.y * s * 4.4 - out.y, 0.0, Color(1.0, 0.55, 0.22), 2.4)
	kit.trigger(p, name.to_snake_case(), x, z, Vector3(24, 8, 24), title)
	if target == "": # de ese lado el mundo sigue
		return p
	var gate := Portal.new()
	gate.target = StringName(target)
	gate.target_entry = StringName(entry)
	gate.unlock_flag = StringName(flag)
	gate.locked_text = locked
	kit.interact(p, gate, "paso_" + target, door.x, door.y, yaw)
	return p


## Any model of the kits, turned at random.
func _put(p: Node3D, name: String, x: float, z: float) -> void:
	kit.piece(p, [name], x, z, kit.rng.randf() * TAU)
	clear(x, z, 1.0)


func pasos() -> Array[Node3D]:
	var north := _pass("PasoNorte", "Paso del Valle", 0, -516, 0, -480, "", "", "", "")
	sign_post(north, 5.5, -504, [["Las Agujas ↑", 0, 0], ["Valle de Ceniza", 0, -550]])
	prop(north, "carro", -8, -507)
	prop(north, "caja", -6, -505)
	var west := _pass("PuertaOeste", "Camino del Marjal", -512, 14, -480, 16, "marjal", "ciudad", "puerta_oeste", "La Orden cerró el camino del Marjal. Sin permiso no pasa nadie.")
	var east := _pass("PuertaEste", "Camino de la Cordillera", 512, -14, 480, -8, "cordillera", "ciudad", "puerta_este", "La nieve cerró el paso de la Cordillera.")
	return [north, west, east]


## The stone bridge of the west road, with earth ramps up to its deck.
func puente_oeste() -> Node3D:
	var b: Array = info["bridge"]
	var p := _poi("PuenteOeste", b[0], b[1])
	var ends := [Vector2(b[0] - 12.6, b[1]), Vector2(b[0] + 12.6, b[1])]
	var deck := maxf(kit.y(ends[0].x, ends[0].y), kit.y(ends[1].x, ends[1].y)) + 0.1
	var node := kit.piece(p, ["puente_piedra"], b[0], b[1], PI * 0.5)
	node.position.y = deck - p.position.y
	for i in 2:
		var out := -1.0 if i == 0 else 1.0
		var foot: Vector2 = ends[i] + Vector2(out * 6.0, 0)
		var drop := deck - kit.y(foot.x, foot.y) + 0.1
		var ramp := Node3D.new()
		var span := Vector2(6.4, drop).length()
		ramp.add_child(kit.box(Vector3(span, 1.2, 5.6), "adoquin", Vector3(0, -1.2, 0)), true)
		ramp.add_child(kit.solid(Vector3(span, 1.2, 5.6), Vector3(0, -1.2, 0)), true)
		ramp.position = Vector3(ends[i].x + out * 3.0, deck - drop * 0.5 + 0.02, b[1]) - p.position
		ramp.rotation.z = -out * atan2(drop, 6.4)
		ramp.name = "Rampa"
		p.add_child(ramp, true)
	for q: Array in [[-13.5, -4.2], [13.5, 4.2]]:
		lantern(p, b[0] + q[0], b[1] + q[1])
	clear(b[0], b[1], 14.0)
	return p


# ------------------------------------------------------------------ rifts

func grietas() -> Node3D:
	var p := Node3D.new()
	p.name = "GrietasAgujas"
	var i := 1
	for g: Array in [["Grieta del Norte", -92, -186, 22], ["Grieta del Este", 196, -166, 25], ["Grieta del Sur", 190, 112, 24]]:
		var x: float = g[1]
		var z: float = g[2]
		clear(x, z, 10.0)
		kit.quest(p, "grieta_ciudad_%d" % i, "fisura", x, z, 0.0, "", "grieta_ciudad")
		for k in 1:
			kit.quest(p, "muestra_grieta_%d" % i, "muestra", x + 2.6, z + 1.8, 0.0, "", "muestra_grieta")
		var yaw := RegionKit.face(x, z, 0, 0)
		var back := Vector2(sin(yaw), cos(yaw)) * 2.4
		kit.piece(p, ["fractura_marco"], x + back.x, z + back.y, yaw)
		var floating := kit.group(p, "Flotantes%d" % i, x, z)
		for k in 12:
			var a := k * 2.4
			var r := 2.6 + (k % 5) * 1.6
			var s := 0.5 + (k * 7 % 5) * 0.35
			kit.add(floating, kit.boulder(Vector3(s, s * 1.4, s), "roca", k * 17 + i), x + cos(a) * r, z + sin(a) * r, a, 1.8 + (k * 5 % 9) * 0.6, "Flotante")
		kit.beam(floating, Color(0.7, 0.2, 0.95), x, z, 3.0, 40.0, 2.0)
		kit.light(floating, Color(0.7, 0.25, 0.95), 2.6, 18.0, x, z, 4.0)
		_flag(p, floating, "grietas_selladas")
		p.get_node("Switch_grietas_selladas").name = "Switch%d" % i
		kit.resource(p, "esencia", x + 7.0, z + 5.0)
		kit.resource(p, "esencia", x + 6.5, z - 6.0)
		kit.trigger(p, "grieta_%d" % i, x, z, Vector3(28, 10, 28), g[0])
		kit.spawner(p, "grieta_%d" % i, x + 3.0, z + 4.0, VOID, 4, g[3], g[3] + 2, 9.0)
		i += 1
	return p


# ------------------------------------------------------------------ north and east

## Deserters stop travellers on the north road and keep their papers.
func control_norte() -> Node3D:
	var c := Vector2(-16, -184)
	var p := _poi("ControlNorte", c.x, c.y)
	clear(c.x, c.y, 8.0)
	kit.piece(p, ["tienda"], c.x - 3.5, c.y - 2.5, 0.6)
	campfire(p, c.x, c.y)
	for q: Array in [["caja", 3, -3], ["barril", 4, -2], ["costal", -4, 2.5], ["lena", 2.5, 3.5]]:
		prop(p, q[0], c.x + q[1], c.y + q[2])
	kit.quest(p, "salvoconductos", "papeles", c.x + 2.2, c.y - 1.2)
	fence(p, [c + Vector2(-7, 5), c + Vector2(-7, -5), c + Vector2(2, -7)])
	kit.trigger(p, "control_norte", c.x, c.y, Vector3(24, 8, 24), "Control de los desertores")
	kit.spawner(p, "control_norte", c.x + 1.0, c.y + 1.0, ["guardia_orden", "guardia_orden", "guardia_orden", "adepto_circulo"], 5, 20, 21, 6.0)
	kit.shrine(p, "camino_norte", "Santuario del Camino", 11, -166)
	clear(11, -166, 3.0)
	return p


func cantera() -> Node3D:
	var c := Vector2(112, -172)
	var p := _poi("Cantera", c.x, c.y)
	clear(c.x, c.y, 14.0)
	for i in 15:
		var a := TAU * i / 15.0
		if absf(angle_difference(a, PI * 0.5)) < 0.75 or absf(angle_difference(a, 0.2)) < 0.3:
			continue
		_rock(p, Vector3(5.2, 5.0 + (i % 4) * 1.6, 5.2), c.x + cos(a) * 15.0, c.y + sin(a) * 15.0, 1.6)
	for v: Array in [[-9, -7], [-4, -10.5], [6, -10], [10, -5], [-10.5, 1]]:
		kit.resource(p, "mineral", c.x + v[0], c.y + v[1])
	for q: Array in [["carro", -5, 5, 0.8], ["herramientas", -3, 7, 0.0], ["caja", 4, 7, 0.3], ["caja", 5, 7.6, 1.0], ["barril", -7, 6, 0.0], ["rueda", 7, 4, 0.0]]:
		kit.piece(p, [q[0]], c.x + q[1], c.y + q[2], q[3])
	for q: Array in [["columna_caida", 2, -3, 1.0], ["columna_a", -5, -4, 0.0]]: # half-cut shafts for the spires
		kit.piece(p, [q[0]], c.x + q[1], c.y + q[2], q[3])
	var i := 1
	for at: Array in [[12.0, 0.5], [13.0, 3.5], [12.5, -2.5]]:
		kit.quest(p, "polvora_cantera_%d" % i, "polvora", c.x + at[0], c.y + at[1], 0.0, "", "polvora_cantera")
		i += 1
	kit.quest(p, "detonar_cantera", "detonador", c.x + 1.0, c.y + 6.0)
	var rubble := kit.group(p, "DerrumbeCantera", c.x + 17, c.y + 1)
	for k in 9:
		_rock(rubble, Vector3(3.2, 3.0, 3.2), c.x + 16.5 + (k % 3) * 1.6, c.y - 3.0 + (k / 3) * 3.2, 0.7 + (k % 2) * 0.8)
	_flag(p, rubble, "cantera_abierta")
	kit.chest(p, "cantera_cofre", c.x + 20.5, c.y + 0.5, -PI * 0.5, "raro", 25)
	kit.resource(p, "mineral", c.x + 20.0, c.y - 3.5)
	kit.resource(p, "mineral", c.x + 20.0, c.y + 4.5)
	spot("cantera_capataz", c.x - 3.0, c.y + 11.0, c.x, c.y)
	npc(p, "brigida", c.x - 3.0, c.y + 11.0)
	lantern(p, c.x - 5.5, c.y + 12.0)
	kit.trigger(p, "cantera_agujas", c.x, c.y, Vector3(34, 12, 34), "Cantera de la Liga")
	kit.quest_spawner(p, "a6_cantera", "cantera", c.x + 2.0, c.y - 4.0, ["guardian", "guardian", "guardian"], 3, 24, 7.0)
	return p


## The deserters' fort: four broken walls, towers and the yard where Ferro waits.
func fortin() -> Node3D:
	var c := Vector2(184, -76)
	var p := _poi("Fortin", c.x, c.y)
	clear(c.x, c.y, 24.0)
	for side in 4:
		var turn := side * PI * 0.5
		var out := Vector2(-cos(turn), sin(turn)) # side 0 looks west, to the road
		var along := out.orthogonal()
		for k in 4:
			if side == 0 and k in [1, 2]:
				continue
			if [side, k] in [[2, 1], [3, 3]]: # breaches
				for r in 4:
					var hole := c + out * (18.5 + r % 2) + along * ((k - 1.5) * 9.0 + (r - 1.5) * 2.0)
					_rock(p, Vector3(2.4, 1.8, 2.2), hole.x, hole.y, 0.3, true, "piedra_rustica")
				continue
			var at := c + out * 18.5 + along * (k - 1.5) * 9.0
			kit.piece(p, ["muralla"], at.x, at.y, atan2(-out.x, -out.y), func() -> Node3D: return kit.block(Vector3(12, 8, 2), "piedra_sillar"), 0.75, -0.3)
		var corner := c + (out + along) * 18.5
		kit.piece(p, ["muralla_torre"], corner.x, corner.y, atan2(-out.x, -out.y), Callable(), 0.55, -0.3)
	for s: float in [-1.0, 1.0]:
		brazier(p, c.x - 21.0, c.y + s * 8.0, 0.0, Color(1.0, 0.35, 0.2), 3.0)
		brazier(p, c.x + 12.0, c.y + s * 11.0, 0.0, Color(1.0, 0.35, 0.2), 3.0)
		kit.piece(p, ["tienda"], c.x + 11.0, c.y + s * 6.0, -s * 0.5)
	var colors := kit.group(p, "Banderas")
	for at: Array in [[-17.0, -7.5], [-17.0, 7.5], [15.0, 0.0]]:
		kit.piece(colors, ["estandarte"], c.x + at[0], c.y + at[1], PI * 0.5)
	_flag(p, colors, "fortin_libre")
	for q: Array in [["caja", 13, 2], ["caja", 13.4, 3.2], ["barril", 12.6, -2.6], ["lena", -8, 14.5], ["carro", 5, 14.5], ["mesa", 9.5, 0.8], ["costal", -12, -14]]:
		kit.piece(p, [q[0]], c.x + q[1], c.y + q[2], kit.rng.randf() * TAU)
	kit.quest(p, "lista_desertores", "lista", c.x + 13.0, c.y - 5.0)
	kit.quest(p, "estandarte_ferro", "estandarte", c.x + 15.5, c.y + 1.0)
	kit.chest(p, "fortin_cofre", c.x + 14.5, c.y + 9.5, PI * 0.75, "raro", 28)
	kit.shrine(p, "fortin", "Santuario de la Muralla Rota", 166, -52)
	clear(166, -52, 3.0)
	kit.trigger(p, "fortin_desertores", c.x, c.y, Vector3(46, 14, 42), "Fortín de los Desertores")
	for g: Array in [["fortin_puerta", -24.0, 0.0, 4], ["fortin_patio", 0.0, -8.0, 4], ["fortin_tiendas", 6.0, 8.0, 4]]:
		var s := kit.spawner(p, g[0], c.x + g[1], c.y + g[2], ["guardia_orden", "guardia_orden", "adepto_circulo", "guardia_orden"], g[3], 26, 28, 6.0)
		s.until_flag = &"fortin_libre"
	kit.quest_spawner(p, "a12_ferro", "ferro", c.x + 4.0, c.y, ["capitan_ferro"], 1, 29, 1.0)
	return p


func parador() -> Node3D:
	var c := Vector2(150, 30)
	var p := _poi("ParadorEste", c.x, c.y)
	clear(c.x, c.y, 9.0)
	campfire(p, c.x + 3.0, c.y + 3.0)
	kit.piece(p, ["galpon"], c.x + 9.0, c.y - 1.0, RegionKit.face(c.x + 9, c.y - 1, c.x, c.y))
	for q: Array in [["carro", 5, -5, 0.4], ["carro", 8, 6, 2.0], ["caja", 6, 0.5, 0.0], ["barril", 7, -3, 0.0], ["mesa", 1.5, 6.0, 0.3], ["costal", 4, 7, 0.0]]:
		kit.piece(p, [q[0]], c.x + q[1], c.y + q[2], q[3])
	kit.shrine(p, "parador", "Santuario del Parador", 150, 41)
	clear(150, 41, 3.0)
	kit.quest(p, "frascos_parador", "frascos", c.x + 7.2, c.y + 2.0, 0.0, "", "frasco_contrabando")
	kit.trigger(p, "parador_este", c.x, c.y, Vector3(26, 8, 26), "Parador del Este")
	kit.quest_spawner(p, "a9_frascos", "parador", c.x + 6.0, c.y - 8.0, ["adepto_circulo"], 4, 26, 5.0)
	return p


# ------------------------------------------------------------------ south

## Where the city buries whom it would rather not name.
func callados() -> Node3D:
	var c := Vector2(104, 158)
	var p := _poi("LosCallados", c.x, c.y)
	clear(c.x, c.y, 20.0)
	for row in 5:
		for i in 7:
			var x := c.x - 13.5 + i * 4.5
			var z := c.y - 12.0 + row * 6.0
			if absf(x - c.x) < 3.0 or (row == 2 and absf(x - c.x) < 8.0):
				continue
			if [row, i] in [[0, 1], [1, 5], [3, 0], [4, 6]]:
				kit.quest(p, "vela_callados_%d_%d" % [row, i], "vela", x, z, 0.0, "", "vela_callados")
			else:
				kit.piece(p, [["tumba_a", "tumba_b", "losa_tumba"][(row * 2 + i) % 3]], x, z, PI + kit.rng.randf_range(-0.12, 0.12),
					func() -> Node3D: return kit.block(Vector3(0.9, 1.0, 0.25), "piedra_rustica"))
	for q: Array in [["estatua_llorona", -8.0, 0.0, -PI * 0.5], ["estatua_llorona", 8.0, 0.0, PI * 0.5], ["sarcofago", 0.0, -8.0, 0.0], ["candelabro", -2.4, -7.0, 0.0],
			["candelabro", 2.4, -7.0, 0.0], ["muro_arco_ciego", 0.0, -13.5, PI], ["muro_arco_ciego", 4.0, -13.5, PI], ["muro_arco_ciego", -4.0, -13.5, PI]]:
		kit.piece(p, [q[0]], c.x + q[1], c.y + q[2], q[3])
	for side: float in [-1.0, 1.0]:
		for k in 6:
			kit.piece(p, ["reja_ornamental"], c.x + side * 18.0, c.y - 13.0 + k * 5.0, PI * 0.5)
	for k in 9:
		if k != 4:
			kit.piece(p, ["reja_ornamental"], c.x - 16.0 + k * 4.0, c.y + 17.0, 0.0)
	for t: Array in [[-15, -14, 1.2], [15, 14, 1.1], [-14, 13, 1.0], [14.5, -13, 1.3]]:
		kit.scatter("arbol_muerto_a", c.x + t[0], c.y + t[1], t[2], -1.0, -0.2)
	kit.light(p, Color(0.45, 0.45, 1.0), 1.6, 18.0, c.x, c.y, 4.0)
	lantern(p, c.x - 3.0, c.y + 18.5)
	lantern(p, c.x + 3.0, c.y + 18.5)
	spot("callados_casilla", c.x - 6.0, c.y + 21.0, c.x, c.y + 30.0)
	npc(p, "fermin", c.x - 6.0, c.y + 21.0)
	kit.shrine(p, "callados", "Santuario de los Callados", 76, 140)
	clear(76, 140, 3.0)
	kit.trigger(p, "los_callados", c.x, c.y, Vector3(40, 10, 40), "Los Callados")
	kit.quest_spawner(p, "a5_callados", "viuda", c.x, c.y - 4.0, ["invocador_viuda"], 1, 24, 1.0)
	kit.quest_spawner(p, "a5_callados", "viuda_corte", c.x, c.y + 4.0, ["espectro", "espectro", "esbirro_oseo", "esbirro_oseo"], 4, 23, 8.0)
	return p


## A spire that came down whole, still humming.
func aguja_caida() -> Node3D:
	var c := Vector2(-6, 172)
	var p := _poi("AgujaCaida", c.x, c.y)
	clear(c.x, c.y, 24.0)
	var foot := Vector2(c.x + 27.0, c.y + 5.0)
	var spire := kit.piece(p, ["aguja_b"], foot.x, foot.y, 0.0, Callable(), 0.9)
	spire.position.y = kit.y(foot.x, foot.y) + 3.2 - p.position.y
	spire.basis = (Basis(Vector3.UP, 0.12) * Basis(Vector3.BACK, PI * 0.5 + 0.02)).scaled(Vector3.ONE * 0.9) # tip to the west
	for i in 22:
		var t := i / 21.0
		var s := kit.rng.randf_range(0.8, 2.6)
		_rock(p, Vector3(s * 1.4, s, s), lerpf(foot.x + 6.0, foot.x - 56.0, t) + kit.rng.randf_range(-2.0, 2.0), foot.y - 7.0 * t + (10.0 if i % 2 else -9.5) + kit.rng.randf_range(-2.5, 2.5),
			s * 0.2, s > 1.4, "marmol_aguja")
	var heart := Vector2(c.x - 4.0, c.y - 8.0)
	kit.siege(p, "corazon_aguja", "corazon", heart.x, heart.y, [["espectro_vacio", "espectro_vacio", "adepto_circulo"], ["guardian_vacio", "hechicero_vacio", "hechicero_vacio"],
		["guardian_vacio", "espectro_vacio", "espectro_vacio", "hechicero_vacio"]], 27, Vector3(0, 0, -10.0), 9.0)
	kit.light(p, Color(0.8, 0.35, 1.0), 2.4, 16.0, c.x + 8.0, c.y - 6.0, 3.0)
	kit.chest(p, "secreto_aguja", c.x + 12.0, c.y + 13.5, 0.2, "raro", 28)
	kit.trigger(p, "aguja_caida", c.x, c.y, Vector3(64, 14, 40), "La Aguja Caída")
	return p


# ------------------------------------------------------------------ west

func granja() -> Node3D:
	var c := Vector2(-198, 76)
	var p := _poi("GranjaQuemada", c.x, c.y)
	clear(c.x, c.y, 15.0)
	# Charred frame of the store: posts, half a roof and what fell in
	for i in 10:
		var a: Vector2 = [Vector2(-5, -4), Vector2(-2.5, -4), Vector2(0, -4), Vector2(2.5, -4), Vector2(5, -4), Vector2(5, 0), Vector2(5, 4), Vector2(1, 4), Vector2(-5, 4), Vector2(-5, 0)][i]
		var post := kit.block(Vector3(0.35, 1.6 + (i * 7 % 5) * 0.55, 0.35), "corteza_muerta")
		post.rotation.z = 0.06 * ((i % 3) - 1)
		kit.add(p, post, c.x + a.x, c.y + a.y, 0.0, -0.1, "Poste")
	for i in 5:
		var beam := kit.box(Vector3(5.0, 0.25, 0.25), "corteza_muerta")
		beam.rotation = Vector3(0, i * 0.8, 0.25 - i * 0.12)
		kit.add(p, beam, c.x - 1.0 + i * 0.6, c.y - 1.0 + i * 0.5, i * 0.8, 0.5 + (i % 2) * 0.5, "Viga")
	kit.piece(p, ["establo"], c.x + 1.0, c.y - 13.0, PI, Callable(), 0.9)
	kit.smoke(p, c.x, c.y, 1.0, 26, 1.6)
	kit.smoke(p, c.x + 4.0, c.y + 3.0, 0.6, 14, 1.0)
	for q: Array in [["carro", -9, 5, 0.5], ["heno", 8, -9, 0.0], ["heno", 9.5, -8, 1.0], ["rueda", -7, -6, 0.2], ["barril", 7, 3, 0.0], ["costal", -8, 1, 0.0]]:
		kit.piece(p, [q[0]], c.x + q[1], c.y + q[2], q[3])
	fence(p, [c + Vector2(-14, 12), c + Vector2(-14, -10), c + Vector2(-6, -16)])
	fence(p, [c + Vector2(12, 14), c + Vector2(2, 15)])
	kit.quest(p, "engranaje_almacen", "engranaje", c.x + 2.6, c.y + 1.2)
	kit.quest(p, "barril_dorotea_1", "barril", c.x - 3.2, c.y + 2.4, 0.0, "", "barril_dorotea")
	kit.shrine(p, "granja", "Santuario de la Granja", -184, 60)
	clear(-184, 60, 3.0)
	kit.trigger(p, "almacen_quemado", c.x, c.y, Vector3(32, 10, 32), "Granja Quemada")
	kit.spawner(p, "granja", c.x - 2.0, c.y - 1.0, ["guardian", "esbirro_oseo", "esbirro_oseo", "hechicero"], 4, 23, 25, 7.0)
	return p


## The griffin's nest, on the southeastern heights.
## An old nest nobody came back to. What it kept is still under it.
func nido() -> Node3D:
	var c := Vector2(208, 150)
	var p := _poi("NidoViejo", c.x, c.y)
	clear(c.x, c.y, 13.0)
	for q: Array in [[9, 4, 5.0], [10.5, -3, 4.0], [4, 10.5, 4.4], [-3, 11, 3.0]]: # a crescent of rock behind it
		_rock(p, Vector3(q[2], q[2] * 1.3, q[2]), c.x + q[0], c.y + q[1], q[2] * 0.25)
	kit.add(p, Props.model("nido", Vector3(2.6, 0.6, 2.6), Color(0.4, 0.3, 0.2)), c.x, c.y, 0.0, 0.0, "Nido")
	kit.chest(p, "nido_viejo_cofre", c.x + 2.6, c.y + 2.0, -2.4, "raro", 26)
	kit.spawner(p, "nido_viejo", c.x - 3.0, c.y - 3.0, ["adepto_circulo", "adepto_circulo", "hechicero"], 3, 24, 27, 8.0)
	kit.light(p, Color(1.0, 0.82, 0.5), 1.6, 14.0, c.x, c.y, 4.0)
	kit.trigger(p, "nido_viejo", c.x, c.y, Vector3(30, 14, 30), "Nido Viejo")
	return p


func observatorio() -> Node3D:
	var c := Vector2(-196, -122)
	var p := _poi("Observatorio", c.x, c.y)
	clear(c.x, c.y, 20.0)
	kit.piece(p, ["piso_circular"], c.x, c.y, 0.0, func() -> Node3D: return kit.cylinder(5, 5, 0.2, "losa"), 1.3, -0.05)
	kit.piece(p, ["aguja_a"], c.x - 13.0, c.y - 12.0, 0.4)
	clear(c.x - 13.0, c.y - 12.0, 6.0)
	for i in 12:
		var a := TAU * i / 12.0
		if i in [2, 3, 4]:
			continue
		var at := c + Vector2(cos(a), sin(a)) * 15.0
		if at.distance_to(c + Vector2(-13, -12)) > 7.0:
			kit.piece(p, [["columna_a", "columna_b", "pilar_roto"][i % 3]], at.x, at.y, a, func() -> Node3D: return kit.block(Vector3(0.9, 3.0, 0.9), "piedra_tallada"))
	for i in 3:
		var a := TAU * i / 3.0 + 0.6
		kit.quest(p, "lente_observatorio_%d" % (i + 1), "lente", c.x + cos(a) * 10.5, c.y + sin(a) * 10.5, 0.0, "", "lente_observatorio")
	kit.siege(p, "telescopio_mayor", "telescopio", c.x, c.y, [["adepto_circulo", "adepto_circulo", "espectro_vacio"], ["hechicero_vacio", "hechicero_vacio", "adepto_circulo", "espectro_vacio"],
		["guardian_vacio", "adepto_circulo", "adepto_circulo", "espectro_vacio"]], 25, Vector3.ZERO, 11.0)
	kit.note(p, "nota_07", c.x + 6.0, c.y + 7.0)
	kit.light(p, Color(0.65, 0.45, 1.0), 2.0, 18.0, c.x, c.y, 5.0)
	kit.chest(p, "secreto_observatorio", c.x - 8.5, c.y - 14.0, 0.6, "oculto", 26)
	kit.trigger(p, "observatorio", c.x, c.y, Vector3(38, 12, 38), "Observatorio Torcido")
	kit.shrine(p, "puente_oeste", "Santuario del Puente", -176, 0)
	clear(-176, 0, 3.0)
	return p


# ------------------------------------------------------------------ roads, secrets and encounters

func caminos_agujas() -> Node3D:
	var p := Node3D.new()
	p.name = "CaminosAgujas"
	for r: Array in [["norte", 9], ["oeste", 10], ["este", 10], ["sur", 9], ["ronda_ne", 24], ["ronda_se", 24], ["ronda_no", 26], ["ronda_so", 26],
			["gran_ronda_ne", 30], ["gran_ronda_se", 30], ["gran_ronda_so", 30], ["gran_ronda_no", 30], ["sur_lejos", 14],
			["mayor_no", 44], ["mayor_so", 44], ["mayor_se", 44], ["mayor_ne", 44]]:
		var pts := _road_points(r[0])
		var half: float = roads[r[0]]["half"]
		var side := 1.0
		for i in range(3, pts.size() - 1, int(r[1])):
			var at: Vector2 = pts[i]
			var q := at + ((pts[i + 1] as Vector2) - at).normalized().orthogonal() * side * (half + 1.0)
			side = -side
			if q.length() > 122.0 and q.distance_to(Vector2(-146, 8)) > 17.0 and maxf(absf(q.x), absf(q.y)) < 512.0:
				lantern(p, q.x, q.y)
	sign_post(p, 3.5, -158, [["Cantera", 112, -172], ["Grieta del Norte", -92, -186], ["Las Agujas ↑", 0, 0]])
	sign_post(p, 168, -16, [["Fortín", 184, -76], ["Parador", 150, 30], ["Las Agujas", 0, 0]])
	sign_post(p, -178, 10, [["Granja", -198, 76], ["Observatorio", -196, -122], ["Las Agujas", 0, 0]])
	sign_post(p, 5, 143, [["La Aguja Caída", -6, 172], ["Los Callados", 104, 158], ["Las Agujas ↑", 0, 0]])
	sign_post(p, 6, -294, [["Aserradero", 74, -300], ["Atalaya del Río", -276, -268], ["Las Agujas", 0, 0], ["Valle", 0, -550]])
	sign_post(p, 304, 14, [["Molino", 292, 44], ["Bastión Perdido", 268, -262], ["Las Agujas", 0, 0]])
	sign_post(p, -300, 32, [["Vadofrío", -292, 52], ["Los Túmulos", -280, 268], ["Las Agujas", 0, 0]])
	sign_post(p, 26, 252, [["La Laguna", 36, 296], ["Choza del Ermitaño", -90, 318], ["Las Agujas ↑", 0, 0]])
	sign_post(p, 6, -430, [["Cataratas", -136, -446], ["Cañada", 206, -446], ["Las Agujas ↑", 0, 0], ["Valle", 0, -550]])
	sign_post(p, -300, -184, [["Villa Alba", -430, -230], ["Vadofrío", -292, 52]])
	sign_post(p, 436, -350, [["Faro", 446, -424], ["Bastión Perdido", 268, -262], ["Termas", 424, 52]])
	sign_post(p, 310, 136, [["Invernadero", 420, 152], ["Molino", 292, 44]])
	sign_post(p, 268, 262, [["Barcos", 404, 412], ["Las Agujas", 0, 0]])
	sign_post(p, -274, 274, [["El Circo", -334, 404], ["Vadofrío", -292, 52]])
	sign_post(p, -84, 324, [["La Arena", -20, 436], ["La Laguna", 36, 296]])
	# Dorotea's other two barrels rolled off the east and south roads
	for q: Array in [[2, 134.0, 8.5], [3, 40.0, 158.0]]:
		clear(q[1], q[2], 2.0)
		kit.quest(p, "barril_dorotea_%d" % q[0], "barril", q[1], q[2], 0.0, "", "barril_dorotea")
	# Perpetua's stolen vials, hidden in the alleys
	for q: Array in [[1, -24.5, -71.0], [2, 25.0, -66.0]]:
		kit.quest(p, "frascos_callejon_%d" % q[0], "frascos", q[1], q[2], 0.0, "", "frasco_contrabando")
	for q: Array in [["secreto_lavadero", -128, 100, "oculto", 23], ["secreto_bosque_ne", 70, -205, "oculto", 22], ["secreto_risco_este", 214, 40, "raro", 26],
			["secreto_ribera", 88, 214, "oculto", 25], ["secreto_monte", -60, -212, "oculto", 22], ["secreto_isla", -206, 150, "raro", 27]]:
		clear(q[1], q[2], 2.0)
		kit.chest(p, q[0], q[1], q[2], kit.rng.randf() * TAU, q[3], q[4])
	return p


## Groups of the outskirts: [x, z, enemies, how many, level min, max].
var groups: Array = []


func encuentros_agujas() -> Node3D:
	var p := Node3D.new()
	p.name = "EncuentrosAgujas"
	var i := 0
	for g: Array in groups:
		kit.spawner(p, "afueras_%02d" % i, g[0], g[1], g[2], g[3], g[4], g[5], 7.0)
		i += 1
	# Three gangs with a price on their head (a10_dedos)
	i = 1
	for q: Array in [[-64, 200, ["acechador"], "acechador"], [206, 66, ["guardian"], "hechicero"], [-214, -58, ["invocador"], "esbirro_oseo"]]:
		kit.quest_spawner(p, "a10_dedos", "ladron_%d" % i, q[0], q[1], q[2], 1, 27, 2.0, 1.0)
		kit.quest_spawner(p, "a10_dedos", "ladron_%d_banda" % i, q[0], q[1], [q[3]], 3, 26, 6.0)
		i += 1
	return p
