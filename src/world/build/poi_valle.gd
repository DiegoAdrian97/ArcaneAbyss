class_name PoiValle
extends PoiBase
## Every Valle de Ceniza POI outside the village. One memorable image each.

var info: Dictionary
var roads: Dictionary


func _poi(name: String, x: float, z: float) -> Node3D:
	var p := Node3D.new()
	p.name = name
	p.position = Vector3(x, kit.y(x, z), z)
	return p


## Group hidden or shown by a world flag.
func _flag(p: Node3D, group: Node3D, flag: String) -> void:
	var switch := FlagSwitch.new()
	switch.name = "Switch_" + flag
	switch.flag = StringName(flag)
	p.add_child(switch)
	switch.hidden_when_true = [NodePath("../" + group.name)] as Array[NodePath]


func _rock(p: Node3D, size: Vector3, x: float, z: float, dy: float, solid: bool = true, mat: String = "roca") -> void:
	var n := Node3D.new()
	n.add_child(kit.boulder(size, mat, kit.rng.randi()), true)
	if solid:
		n.add_child(kit.solid(size * 0.8, Vector3(0, -size.y * 0.4, 0)), true)
	kit.add(p, n, x, z, kit.rng.randf() * TAU, dy, "Roca")


func _menhir(p: Node3D, x: float, z: float, h: float) -> void:
	var make := func() -> Node3D:
		var n := Node3D.new()
		n.add_child(kit.cylinder(0.55, 0.3, h, "piedra_rustica", Vector3(0, -0.2, 0), 6), true)
		n.add_child(kit.solid(Vector3(0.9, h, 0.9)), true)
		return n
	kit.piece(p, ["menhir"], x, z, kit.rng.randf() * TAU, make)


func _wall(p: Node3D, names: Array, x: float, z: float, yaw: float, height: float = 3.0, scale: float = 1.0) -> void:
	kit.piece(p, names, x, z, yaw, func() -> Node3D: return kit.block(Vector3(4, height, 0.6), "piedra_sillar"), scale, -0.2)


# ------------------------------------------------------------------ river and crossroads

func puente() -> Node3D:
	var b: Array = info["bridge"]
	var x: float = b[0]
	var length: float = b[3]
	var width: float = b[4]
	var z0: float = b[1] - length * 0.5
	var p := _poi("Puente", x, b[1])
	var y0 := kit.y(x, z0)
	var y1 := kit.y(x, z0 + length)
	var steps := 8
	var at := func(t: float) -> float: return lerpf(y0, y1, t) + sin(t * PI) * 0.7 + 0.05
	for i in steps:
		var a: float = at.call(float(i) / steps)
		var c: float = at.call(float(i + 1) / steps)
		var seg := length / steps
		var deck := Node3D.new()
		deck.position = Vector3(x, (a + c) * 0.5, z0 + seg * (i + 0.5)) - p.position
		deck.rotation.x = -atan2(c - a, seg)
		deck.name = "Tablon"
		var span := Vector2(seg, c - a).length() + 0.05
		deck.add_child(kit.box(Vector3(width, 0.22, span), "madera_tabla", Vector3(0, -0.22, 0)), true)
		deck.add_child(kit.solid(Vector3(width, 0.22, span), Vector3(0, -0.22, 0)), true)
		for sx: float in [-1.0, 1.0]:
			deck.add_child(kit.box(Vector3(0.14, 1.05, 0.14), "madera_viga", Vector3(sx * width * 0.5, 0, -seg * 0.45)), true)
			deck.add_child(kit.box(Vector3(0.1, 0.1, span), "madera_viga", Vector3(sx * width * 0.5, 0.95, 0)), true)
			deck.add_child(kit.solid(Vector3(0.14, 1.0, span), Vector3(sx * width * 0.5, 0, 0)), true)
		p.add_child(deck, true)
	for t: float in [0.3, 0.7]:
		for sx: float in [-1.0, 1.0]:
			var post := kit.cylinder(0.3, 0.25, 4.0, "madera_viga")
			post.position = Vector3(x + sx * width * 0.45, float(at.call(t)) - 4.1, z0 + length * t) - p.position
			p.add_child(post, true)
	for z: float in [z0 - 0.5, z0 + length + 0.5]:
		lantern(p, x - width * 0.5 - 0.3, z)
	clear(x, b[1], 5.0)
	kit.chest(p, "secreto_puente", x - 3.0, b[1] + 2.0, 1.2, "oculto", 3)
	return p


func cruce() -> Node3D:
	var p := _poi("Cruce", 20, 20)
	kit.shrine(p, "cruce", "Santuario del Cruce", 29.4, 22.65) # a un costado: su base no pisa el camino a la mina
	clear(29.4, 22.65, 2.5)
	sign_post(p, 24.5, 15.5, [["Cripta ↑", 10, -200], ["Atalaya", 135, -25], ["Fractura", -95, -35], ["Rescoldo", -20, 150], ["Mina", 95, 85]])
	lantern(p, 16, 26)
	lantern(p, 24, 10)
	prop(p, "carro", 31, 14)
	prop(p, "barril", 30, 17)
	for i in 3:
		_menhir(p, 12.0 - i * 1.4, 14.0 + i * 2.0, 1.6 + i * 0.4)
	kit.trigger(p, "cruce", 20, 20, Vector3(22, 8, 22), "El Cruce")
	return p


# ------------------------------------------------------------------ quest places

func fractura() -> Node3D:
	var p := _poi("PrimeraFractura", -95, -35)
	kit.quest(p, "fractura_primera_toque", "fractura", -95, -35)
	var yaw := RegionKit.face(-95, -35, 20, 20)
	var back := Vector2(sin(yaw), cos(yaw)) * 2.5
	kit.piece(p, ["fractura_marco"], -95 + back.x, -35 + back.y, yaw)
	var floating := kit.group(p, "RocasFlotantes")
	for i in 16:
		var a := i * 2.4
		var r := 3.0 + (i % 5) * 2.1
		var s := 0.5 + (i * 7 % 5) * 0.45
		var rock := kit.boulder(Vector3(s, s * 1.4, s), "roca", i * 13)
		rock.name = "Flotante"
		kit.add(floating, rock, -95 + cos(a) * r, -35 + sin(a) * r, a, 1.8 + (i * 5 % 9) * 0.7)
		if i % 4 == 0:
			kit.add(floating, kit.boulder(Vector3(0.18, 0.5, 0.18), "runa", i), -95 + cos(a) * r * 0.6, -35 + sin(a) * r * 0.6, a, 1.0 + i * 0.25, "Esquirla")
	kit.beam(floating, Color(0.9, 0.18, 0.75), -95, -35, 3.0, 42.0, 2.0)
	kit.light(floating, Color(0.9, 0.2, 0.75), 3.0, 22.0, -95, -35, 5.0)
	_flag(p, floating, "fractura_cerrada")
	for i in 7:
		var a := TAU * i / 7 + 0.35
		_menhir(p, -95 + cos(a) * 15.0, -35 + sin(a) * 15.0, 2.0 + (i % 3))
	kit.note(p, "nota_04", -84, -30)
	kit.note(p, "pista_cuervos", -81, -24)
	kit.trigger(p, "primera_fractura", -95, -35, Vector3(34, 10, 34), "Primera Fractura")
	kit.spawner(p, "fractura", -97, -40, ["acechador"], 3, 1, 2, 9.0)
	kit.resource(p, "esencia", -103, -24)
	kit.resource(p, "esencia", -84, -47)
	return p


func atalaya() -> Node3D:
	var cx := 135.0
	var cz := -25.0
	var p := _poi("AtalayaRota", cx, cz)
	var base := kit.y(cx, cz)
	var origin := Vector3(cx, base, cz) - p.position
	var model := kit.piece(p, ["torre"], cx, cz, PI * 0.5)
	if model == null:
		_tower_standin(p, origin)
	# El mirador: punto `spot_mirador` del modelo, o el techo del reemplazo.
	var top := Vector3(cx, base + 12.0, cz)
	if model != null:
		top = model.position + p.position + (model.find_child("spot_mirador", true, false) as Node3D).position.rotated(Vector3.UP, model.rotation.y)
	var up := top.y - kit.y(cx, cz)
	kit.quest(p, "runa_hielo_atalaya", "runa", top.x, top.z, up)
	var vane := RuneVane.new()
	kit.interact(p, vane, "runa_electricidad_torre", top.x - 1.4, top.z, 0.0, up)
	brazier(p, top.x + 1.2, top.z - 1.4, up, Color(1.0, 0.6, 0.25), 4.0)
	kit.beam(p, Color(1.0, 0.55, 0.2), top.x + 1.2, top.z - 1.4, up + 2.3, 9.0, 1.2)

	# Broken courtyard wall, open to the road.
	for i in 16:
		var a := TAU * i / 16.0
		var x := cx + cos(a) * 12.5
		var z := cz + sin(a) * 12.5
		if i in [0, 5, 6, 7]:
			continue
		_wall(p, ["muro_danado", "muro_a"] if i % 3 else ["muro_arco_ciego", "muro_b"], x, z, atan2(-cos(a), -sin(a)), 1.5 + (i * 3 % 4) * 0.7, 0.9)
	_wall(p, ["muro_a"], cx + 12.5, cz, -PI * 0.5, 3.0, 0.95) # the ring closes on the east side
	for k in 14:
		var a := k * 2.1
		_rock(p, Vector3(1.4, 0.9, 1.2) * (0.5 + (k % 3) * 0.4), cx + cos(a) * (9.0 + k % 4), cz + sin(a) * (9.0 + k % 4), 0.2, false, "piedra_rustica")
	kit.note(p, "nota_06", cx - 7, cz + 5)
	kit.note(p, "pista_torre", cx - 8, cz - 4)
	kit.note(p, "pista_reja", cx + 10.5, cz + 3)
	kit.chest(p, "secreto_atalaya", cx + 4, cz - 9.5, 0.8, "oculto", 4)
	kit.chest(p, "atalaya_cofre", cx - 2, cz + 8.5, 3.1, "comun", 3)
	clear(cx, cz, 13.0)
	kit.trigger(p, "atalaya_rota", cx, cz, Vector3(30, 20, 30), "Atalaya Rota")
	kit.spawner(p, "atalaya", cx - 8, cz + 6, ["guardian"], 1, 3, 4, 2.0)
	return p


func _tower_standin(p: Node3D, origin: Vector3) -> void:
	var body := kit.block(Vector3(6, 12.0, 6), "piedra_sillar", origin - Vector3(0, 0.3, 0))
	body.name = "Torre"
	p.add_child(body, true)
	var corners: Array[Vector2] = [Vector2(-3.9, -3.9), Vector2(3.9, -3.9), Vector2(3.9, 3.9), Vector2(-3.9, 3.9)]
	for i in 4:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i + 1) % 4]
		var dir := (b - a).normalized()
		var from := a + dir * 0.9
		var to := b - dir * 0.9
		var run := from.distance_to(to)
		var ramp := Node3D.new()
		var mid := (from + to) * 0.5
		ramp.position = origin + Vector3(mid.x, i * 3.0 + 1.5, mid.y)
		ramp.rotation = Vector3(0, atan2(-dir.y, dir.x), atan2(3.0, run))
		var span := Vector2(run, 3.0).length() + 0.1
		ramp.add_child(kit.box(Vector3(span, 0.3, 1.8), "losa", Vector3(0, -0.3, 0)), true)
		ramp.add_child(kit.solid(Vector3(span, 0.3, 1.8), Vector3(0, -0.3, 0)), true)
		p.add_child(ramp, true)
		ramp.name = "Rampa%d" % i
		var landing := kit.block(Vector3(1.8, 0.3, 1.8), "losa", origin + Vector3(b.x, (i + 1) * 3.0 - 0.3, b.y))
		p.add_child(landing, true)
		var corbel := kit.box(Vector3(0.5, 0.9, 0.5), "piedra_rustica", origin + Vector3(b.x * 0.85, (i + 1) * 3.0 - 1.2, b.y * 0.85))
		p.add_child(corbel, true)
	var bridge := kit.block(Vector3(2.4, 0.3, 2.4), "losa", origin + Vector3(-3.2, 11.7, -3.2))
	p.add_child(bridge, true)
	for i in 4:
		for k in 4:
			if not (i == 3 and k < 2) and not (i == 0 and k < 1):
				var t := -2.4 + k * 1.6
				var pos: Vector3 = [Vector3(t, 12, -2.8), Vector3(2.8, 12, t), Vector3(t, 12, 2.8), Vector3(-2.8, 12, t)][i]
				p.add_child(kit.block(Vector3(0.8, 0.7 + (k % 2) * 0.5, 0.4) if i % 2 == 0 else Vector3(0.4, 0.7 + (k % 2) * 0.5, 0.8),
					"piedra_rustica", origin + pos - Vector3(0, 0.3, 0)), true)


func cripta() -> Node3D:
	var x := 10.0
	var p := _poi("CriptaFractura", x, -192)
	# Monumental front against the cliff: everything frames the magenta mouth.
	_wall(p, ["puerta_cripta", "muro_puerta"], x, -202.6, PI, 10.0, 2.0)
	# puerta_cripta trae contrafuertes y arco propios: el relleno solo acompaña al reemplazo provisorio.
	var model := not kit.missing.has("puerta_cripta")
	for side: float in [-1.0, 1.0]:
		if not model:
			for at: Array in [[5.4, -201.6, 2.4], [9.5, -200.5, 1.7]]:
				kit.piece(p, ["pilar", "columna_a"], x + side * float(at[0]), at[1], 0.0,
					func() -> Node3D: return kit.block(Vector3(1.4, 5.0, 1.4), "piedra_tallada"), at[2], -0.3)
			_wall(p, ["muro_arco_ciego", "muro_a"], x + side * 7.5, -202.8, PI, 7.0, 1.5)
		var statue := func() -> Node3D:
			var n := Node3D.new()
			n.add_child(kit.block(Vector3(1.8, 1.4, 1.8), "piedra_sillar"), true)
			n.add_child(kit.cylinder(0.75, 0.35, 3.0, "piedra_tallada", Vector3(0, 1.4, 0), 8), true)
			n.add_child(kit.boulder(Vector3(0.8, 0.95, 0.8), "piedra_tallada", 3, Vector3(0, 4.8, 0)), true)
			n.add_child(kit.box(Vector3(0.16, 3.6, 0.16), "hierro", Vector3(0.75, 1.4, -0.35)), true)
			return n
		kit.piece(p, ["estatua_guardian"], x + side * 7.0, -195.5, PI, statue)
		if model: # los dos braseros altos de la fachada
			var up := p.position.y + 6.85 - kit.y(x + side * 8.4, -197.9)
			flame(p, x + side * 8.4, -197.9, up, 1.2)
			kit.fire_light(p, Color(1.0, 0.45, 0.35), 2.6, 12.0, x + side * 8.4, -197.9, up + 0.8)
		brazier(p, x + side * 3.8, -198.5, 0.0, Color(1.0, 0.3, 0.55), 3.0)
		brazier(p, x + side * 4.6, -188, 0.0)
		brazier(p, x + side * 5.0, -177, 0.0, Color(1.0, 0.55, 0.2), 2.0)
		for k in 3:
			kit.scatter("acantilado", x + side * (15.0 + k * 6.0), -204.0 + k * 1.5, 1.6 - k * 0.2, -1.0, -0.5)
	if not model:
		kit.add(p, kit.box(Vector3(12.5, 1.4, 2.0), "piedra_sillar"), x, -202.0, 0.0, 10.2, "Dintel")
	kit.add(p, Portal.veil(Vector2(5.6, 7.4), Color(0.85, 0.12, 0.62), Vector3.ZERO), x, -203.3, 0.0, 3.4, "Resplandor_puerta")
	kit.light(p, Color(1.0, 0.18, 0.7), 3.5, 20.0, x, -200.5, 4.0, true)
	kit.light(p, Color(0.85, 0.2, 0.9), 2.5, 26.0, x, -197, 13.0)
	kit.beam(p, Color(1.0, 0.15, 0.68), x, -203, 9.0, 90.0, 4.5)
	var portal := Portal.new()
	portal.kind = "cripta"
	portal.velo = false
	portal.unlock_flag = &"atalaya_libre"
	portal.locked_text = "Un sello de runas cierra la cripta."
	kit.interact(p, portal, "cripta_portal", x, -201.0, PI)
	for k in 6:
		kit.piece(p, ["velas"], x - 3.0 + k * 1.2, -200.4 + absf(k - 2.5) * 0.2, 0.0,
			func() -> Node3D: return kit.box(Vector3(0.12, 0.3, 0.12), "llama"))
	clear(x, -194, 11.0)
	kit.shrine(p, "cripta", "Santuario del Umbral", -15, -165)
	clear(-15, -165, 3.0)
	for i in 4:
		var a := TAU * i / 4 + 0.7
		_menhir(p, -15 + cos(a) * 4.5, -165 + sin(a) * 4.5, 2.4)
	kit.trigger(p, "cripta_fractura", x, -192, Vector3(28, 10, 22), "Cripta de la Fractura")
	return p


func campamento() -> Node3D:
	var p := _poi("CampamentoNara", -150, -130)
	campfire(p, -150, -130)
	var tent := func() -> Node3D:
		var n := Node3D.new()
		n.add_child(kit.gable(3.2, 3.0, 1.9, "tela"), true)
		n.add_child(kit.box(Vector3(3.5, 0.1, 0.1), "madera_viga", Vector3(0, 1.9, 0)), true)
		n.add_child(kit.solid(Vector3(3.2, 1.2, 2.0)), true)
		return n
	kit.piece(p, ["tienda"], -155, -133, RegionKit.face(-155, -133, -150, -130) + PI * 0.5, tent)
	prop(p, "costal", -153, -126.5)
	prop(p, "lena", -146, -134)
	prop(p, "caja", -157, -129)
	kit.chest(p, "campamento_cofre", -156.5, -135.8, 0.9, "comun", 3)
	kit.note(p, "nota_05", -147, -132)
	spot("campamento_nara", -147.5, -128, -150, -130)
	spot("campamento_nara_fuego", -151.5, -128.3, -150, -130)
	npc(p, "nara", -147.5, -128)
	kit.shrine(p, "nara", "Santuario del Campamento", -141, -138)
	kit.trigger(p, "campamento_nara", -150, -130, Vector3(26, 8, 26), "Campamento de Nara")
	kit.spawner(p, "nara", -131, -110, ["acechador"], 2, 2, 3, 4.0)
	return p


func mina() -> Node3D:
	var p := _poi("MinaVieja", 100, 85)
	var floor_y := kit.y(108, 85)
	# A timbered gallery inside the trench terreno.py cuts (CUTS): sets every 1.8 m, planks between them, rock above.
	for i in 6:
		var frame := Node3D.new()
		frame.position = Vector3(103.6 + i * 1.8, floor_y, 85) - p.position
		for side: float in [-1.0, 1.0]:
			var post := kit.block(Vector3(0.34, 3.0, 0.34), "madera_viga", Vector3(0, -0.2, side * 1.75))
			post.rotation.x = -side * 0.05
			frame.add_child(post, true)
			if i < 5:
				for k in 5:
					frame.add_child(kit.box(Vector3(1.86, 0.44, 0.09), "madera_tabla", Vector3(0.9, -0.05 + k * 0.56, side * (1.98 + 0.03 * (k % 2)))), true)
				frame.add_child(kit.solid(Vector3(1.85, 3.2, 0.4), Vector3(0.9, -0.3, side * 2.15)), true)
		frame.add_child(kit.box(Vector3(0.42, 0.38, 4.3), "madera_viga", Vector3(0, 2.72, 0)), true)
		for k in 6 if i < 5 else 0:
			frame.add_child(kit.box(Vector3(1.86, 0.07, 0.6), "madera_tabla", Vector3(0.9, 3.08 + 0.02 * (k % 2), -1.75 + k * 0.7)), true)
		frame.name = "Marco"
		p.add_child(frame, true)
	# The working face: a round chamber with posts, ore and what the miners left.
	for i in 9:
		var a := -2.35 + i * 0.5875
		var at := Vector2(116.0 + cos(a) * 3.9, 85.0 + sin(a) * 3.9)
		_rock(p, Vector3(2.5, 4.4, 2.3), at.x, at.y, floor_y + 1.2 - kit.y(at.x, at.y), false)
		p.add_child(kit.solid(Vector3(1.9, 4.5, 1.9), Vector3(at.x, floor_y - 0.4, at.y) - p.position), true)
	for side: float in [-1.0, 1.0]:
		p.add_child(kit.block(Vector3(0.34, 3.2, 0.34), "madera_viga", Vector3(115.6, floor_y - 0.1, 85 + side * 2.3) - p.position), true)
	p.add_child(kit.box(Vector3(0.4, 0.38, 5.2), "madera_viga", Vector3(115.6, floor_y + 3.0, 85) - p.position), true)
	# The hill closes over the gallery.
	p.add_child(kit.block(Vector3(18.0, 0.9, 9.0), "roca", Vector3(112.6, floor_y + 3.2, 85) - p.position), true)
	for i in 12:
		var at := Vector2(104.4 + (i / 2) * 2.9, 85.0 + (1.7 if i % 2 else -1.7))
		var edge := maxf(kit.y(at.x, 85.0 - 5.2), kit.y(at.x, 85.0 + 5.2))
		var top := maxf(edge + 0.5, floor_y + 4.9)
		var tall := top - floor_y - 3.4
		_rock(p, Vector3(4.6, maxf(tall * 1.25, 2.2), 5.4), at.x, at.y, top - maxf(tall, 1.8) * 0.62 - kit.y(at.x, at.y), false)
	# The mouth: boulders holding the portal on both sides.
	for q: Array in [[103.4, 81.2, 3.6, 5.2], [103.2, 88.8, 3.6, 5.0], [105.0, 79.6, 4.4, 6.4], [105.0, 90.4, 4.4, 6.2]]:
		_rock(p, Vector3(q[2], q[3], q[2]), q[0], q[1], floor_y + q[3] * 0.28 - kit.y(q[0], q[1]))
	for side: float in [-0.42, 0.42]:
		p.add_child(kit.box(Vector3(26.0, 0.09, 0.08), "hierro", Vector3(101.5, floor_y + 0.06, 85 + side) - p.position), true)
	for k in 26:
		p.add_child(kit.box(Vector3(0.2, 0.08, 1.35), "madera_viga", Vector3(89.0 + k, floor_y - 0.02, 85) - p.position), true)
	kit.piece(p, ["mesa"], 116.6, 86.6, 0.2)
	kit.quest(p, "herramientas_mina", "herramientas", 115.4, 85.4)
	for q: Array in [["barril", 117.6, 83.4], ["caja", 114.6, 83.2]]:
		kit.piece(p, [q[0]], q[1], q[2], 0.4)
	kit.light(p, Color(1.0, 0.65, 0.3), 1.8, 8.0, 109, 85, floor_y + 2.4 - kit.y(109, 85))
	kit.light(p, Color(1.0, 0.6, 0.28), 2.0, 8.0, 115.4, 85, floor_y + 2.5 - kit.y(115.4, 85))
	prop(p, "carro", 95, 90.5, PI * 0.5)
	prop(p, "barril", 99.5, 80.6)
	prop(p, "caja", 98.4, 89.6)
	lantern(p, 100.6, 81.6)
	lantern(p, 100.6, 88.4)
	kit.note(p, "nota_03", 98.5, 94.0)
	for v: Array in [[93, 76], [92, 98], [103, 95]]:
		kit.resource(p, "mineral", v[0], v[1])
	kit.resource(p, "mineral", 117.4, 85.0)
	_elevator(p, 97.0, 70.0)
	# Lejos de los bichos: se llega viajando y tiene que ser un lugar tranquilo.
	kit.shrine(p, "mina", "Santuario de la Mina", 76, 98)
	clear(76, 98, 3.5)
	clear(108, 85, 9.0)
	clear(116, 85, 6.0)
	kit.trigger(p, "mina_vieja", 103, 85, Vector3(34, 10, 28), "Mina Vieja")
	kit.spawner(p, "mina", 94, 83, ["esbirro_oseo"], 3, 3, 4, 6.0)
	return p


## Mine hoist: a braced headframe with its wheel, the platform and a lookout deck with a chest on top.
func _elevator(p: Node3D, x: float, z: float) -> void:
	shortcut(p, "elevador", "mina_elevador", x, z, 0.0, {"travel": 7.0})
	var ground := kit.y(x, z)
	var top := ground + 7.0
	clear(x + 1.6, z, 5.0)
	var tower := Node3D.new()
	tower.name = "Castillete"
	tower.position = Vector3(x, ground, z) - p.position
	p.add_child(tower, true)
	for sx: float in [-1.45, 1.45]:
		for sz: float in [-1.45, 1.45]:
			tower.add_child(kit.block(Vector3(0.26, 10.6, 0.26), "madera_viga", Vector3(sx, -0.6, sz)), true)
	for y: float in [2.6, 5.4, 9.7]:
		for s: float in [-1.45, 1.45]:
			tower.add_child(kit.box(Vector3(3.1, 0.2, 0.18), "madera_viga", Vector3(0, y, s)), true)
			if s < 0.0 or y > 9.0: # the deck side stays open
				tower.add_child(kit.box(Vector3(0.18, 0.2, 3.1), "madera_viga", Vector3(s, y, 0)), true)
	for k in 2: # braces on the closed side
		var brace := kit.box(Vector3(0.14, 0.14, 4.0), "madera_viga")
		brace.position = Vector3(-1.45, 4.0, 0)
		brace.rotation.x = 0.78 * (1.0 if k == 0 else -1.0)
		tower.add_child(brace, true)
	for s: float in [-0.14, 0.14]: # the wheel, on its beam
		var wheel := kit.cylinder(0.62, 0.62, 0.08, "hierro")
		wheel.rotation.x = PI * 0.5
		wheel.position = Vector3(0, 9.9, s)
		tower.add_child(wheel, true)
	tower.add_child(kit.box(Vector3(0.2, 0.24, 3.1), "madera_viga", Vector3(0, 9.75, 0)), true)
	var deck := Node3D.new()
	deck.position = Vector3(x + 3.5, top, z) - p.position
	deck.name = "Mirador"
	p.add_child(deck, true)
	for k in 8:
		deck.add_child(kit.box(Vector3(0.48, 0.1, 3.1), "madera_tabla", Vector3(-1.72 + k * 0.5, -0.1 + 0.012 * (k % 2), 0)), true)
	deck.add_child(kit.solid(Vector3(4.1, 0.25, 3.1), Vector3(0, -0.25, 0)), true)
	for sz: float in [-1.4, 1.4]:
		deck.add_child(kit.box(Vector3(4.1, 0.2, 0.2), "madera_viga", Vector3(0, -0.3, sz)), true)
		deck.add_child(kit.box(Vector3(4.0, 0.1, 0.1), "madera_viga", Vector3(0, 0.9, sz)), true)
		deck.add_child(kit.solid(Vector3(4.0, 1.0, 0.1), Vector3(0, 0, sz)), true)
		for sx: float in [-1.8, 0.0, 1.9]:
			deck.add_child(kit.box(Vector3(0.1, 1.0, 0.1), "madera_viga", Vector3(sx, 0, sz)), true)
		for sx: float in [0.0, 1.9]:
			var foot := kit.y(x + 3.5 + sx, z + sz)
			deck.add_child(kit.block(Vector3(0.24, top - foot + 0.3, 0.24), "madera_viga", Vector3(sx, foot - top - 0.5, sz)), true)
	deck.add_child(kit.box(Vector3(0.1, 0.1, 2.8), "madera_viga", Vector3(1.95, 0.9, 0)), true)
	deck.add_child(kit.solid(Vector3(0.1, 1.0, 2.8), Vector3(1.95, 0, 0)), true)
	kit.chest(p, "secreto_elevador", x + 4.6, z, -PI * 0.5, "raro", 4, top - kit.y(x + 4.6, z))


func santuario_mudo() -> Node3D:
	var p := _poi("SantuarioMudo", 170, -150)
	for i in 9:
		var a := TAU * i / 9 + 0.2
		_menhir(p, 170 + cos(a) * 10.0, -150 + sin(a) * 10.0, 3.0 + (i * 2 % 3))
	kit.add(p, kit.block(Vector3(2.2, 0.9, 1.4), "piedra_tallada"), 172, -151, -0.6, -0.05, "Altar")
	kit.quest(p, "santuario_mudo_runa", "altar", 172, -151, 0.6)
	# The silent bell
	for side: float in [-1.8, 1.8]:
		kit.add(p, kit.block(Vector3(0.6, 5.5, 0.6), "piedra_sillar"), 175 + side, -155, 0.0, -0.3, "Campanario")
	kit.add(p, kit.box(Vector3(4.6, 0.5, 0.6), "madera_viga"), 175, -155, 0.0, 5.1, "Viga")
	kit.add(p, kit.cylinder(0.85, 0.35, 1.3, "bronce"), 175, -155, 0.0, 3.6, "Campana")
	kit.note(p, "pista_santuario", 164, -146)
	kit.light(p, Color(0.45, 0.6, 1.0), 1.8, 16.0, 170, -150, 3.5)
	clear(170, -150, 11.0)
	kit.trigger(p, "santuario_mudo", 170, -150, Vector3(26, 10, 26), "Santuario Mudo")
	kit.spawner(p, "mudo", 160, -142, ["hechicero", "esbirro_oseo"], 3, 6, 8, 6.0)
	var wall := SecretWall.new()
	kit.interact(p, wall, "secreto_mudo_pared", 186, -160, RegionKit.face(186, -160, 170, -150))
	var chest := kit.chest(p, "secreto_mudo", 188, -161.5, RegionKit.face(188, -161, 170, -150), "oculto", 7, 0.0, true)
	wall.reveals = [NodePath("../" + chest.name)] as Array[NodePath]
	for side: float in [-1.0, 1.0]:
		_rock(p, Vector3(3.5, 4.0, 3.5), 187.0 - side * 2.2, -161.0 - side * 2.4, 1.2)
	return p


func cueva() -> Node3D:
	var c := Vector2(-187, 59)
	var p := _poi("CuevaLuces", c.x, c.y)
	var base := kit.y(c.x, c.y)
	var n := 16
	for i in n:
		var a := TAU * i / n
		if absf(angle_difference(a, 0.15)) < 0.45: # mouth, towards the path (+x)
			continue
		var at := c + Vector2(cos(a), sin(a)) * 7.2
		_rock(p, Vector3(3.6, 6.0, 3.6), at.x, at.y, base + 1.8 - kit.y(at.x, at.y))
		_rock(p, Vector3(5.0, 3.5, 5.0), c.x + cos(a) * 5.4, c.y + sin(a) * 5.4, 5.6, false)
	for i in 5:
		var a := TAU * i / 5
		_rock(p, Vector3(8.0, 2.6, 8.0), c.x + cos(a) * 2.8, c.y + sin(a) * 2.8, 6.4, false)
	_rock(p, Vector3(9.0, 2.5, 9.0), c.x, c.y, 6.9, false)
	for i in 22:
		var a := i * 1.9
		var r := 4.0 + (i % 4) * 0.6
		var shard := kit.cylinder(0.14 + (i % 3) * 0.05, 0.0, 0.4 + (i % 5) * 0.22, "hongo", Vector3.ZERO, 6)
		shard.name = "Cristal"
		kit.add(p, shard, c.x + cos(a) * r, c.y + sin(a) * r, a, -0.05)
	kit.light(p, Color(0.3, 1.0, 0.85), 2.0, 11.0, c.x, c.y, 3.5, true)
	var i := 1
	for at: Array in [[-3.5, -3.2], [-4.2, 1.5], [0.5, 4.0]]:
		kit.quest(p, "luz_cueva_%d" % i, "luz", c.x + at[0], c.y + at[1], 0.0, "", "luz_cueva")
		i += 1
	kit.quest(p, "runa_gravedad_cueva", "runa", c.x - 2.0, c.y - 0.5)
	kit.chest(p, "secreto_cueva", c.x - 4.5, c.y - 1.8, -PI * 0.5, "oculto", 5)
	clear(c.x, c.y, 9.0)
	kit.trigger(p, "cueva_luces", c.x, c.y, Vector3(20, 8, 20), "Cueva de las Luces")
	var zone: TriggerZone = p.get_node("Zona_cueva_luces")
	zone.reverb = &"cueva"
	kit.shrine(p, "cueva", "Santuario de las Luces", -168, 70)
	clear(-168, 70, 3.5)
	kit.spawner(p, "cueva", -178, 46, ["acechador", "esbirro_oseo"], 2, 4, 5, 5.0)
	return p


func ermita() -> Node3D:
	var p := _poi("ErmitaHundida", 185, 110)
	for w: Array in [[181, 103.5, 0.0], [185, 103.5, 0.0], [189, 103.5, 0.0], [181, 116.5, PI], [189, 116.5, PI],
			[192, 107, -PI * 0.5], [192, 113, -PI * 0.5]]:
		_wall(p, ["muro_arco_ciego", "muro_danado", "muro_a"] if int(w[0]) % 2 else ["muro_danado", "muro_b"], w[0], w[1], w[2], 3.2)
	for at: Array in [[178, 106], [178, 114], [188, 107], [188, 113]]:
		kit.piece(p, ["pilar_roto", "columna_b"], at[0], at[1], 0.0,
			func() -> Node3D: return kit.block(Vector3(0.9, 2.6, 0.9), "piedra_tallada"), 1.0, -0.3)
	var glyphs := PuzzleGlyphs.new()
	glyphs.uid = &"valle/ermita_glifos"
	glyphs.symbols = ["≈", "Ψ", "◉"] as Array[String] # agua, cuervo, ojo
	glyphs.order = [1, 2, 0] as Array[int] # cuervo, ojo, agua
	kit.add(p, glyphs, 189.5, 110, -PI * 0.5, 0.0, "GlifosErmita")
	var chest := kit.chest(p, "secreto_ermita", 190.5, 105.2, -PI * 0.5, "raro", 7, 0.3, true)
	glyphs.reveals = [NodePath("../" + chest.name)] as Array[NodePath]
	kit.note(p, "pista_ermita", 172, 108, 0.0)
	kit.light(p, Color(0.45, 0.8, 1.0), 2.0, 14.0, 188, 110, 3.0)
	clear(185, 110, 9.0)
	kit.spawner(p, "ermita", 170, 100, ["esbirro_oseo", "hechicero"], 3, 6, 7, 6.0)
	return p


## Colmillo's den: a horseshoe of boulders full of bones.
func guarida() -> Node3D:
	var c := Vector2(-171, -88)
	var p := _poi("GuaridaColmillo", c.x, c.y)
	clear(c.x, c.y, 11.0)
	var mouth := RegionKit.face(c.x, c.y, -141, -87)
	for i in 13:
		var a := TAU * i / 13
		if absf(angle_difference(a, atan2(-cos(mouth), -sin(mouth)))) < 0.75:
			continue
		_rock(p, Vector3(3.4, 3.0 + (i % 3) * 1.3, 3.4), c.x + cos(a) * 9.0, c.y + sin(a) * 9.0, 0.9)
	for i in 6:
		kit.piece(p, ["huesos", "calaveras"].slice(i % 2), c.x + cos(i * 2.1) * (2.5 + i % 3), c.y + sin(i * 2.1) * (2.5 + i % 3), i * 1.7)
	kit.scatter("arbol_muerto_a", c.x + 7.0, c.y - 8.5, 1.3, 0.4, -0.2)
	kit.scatter("arbol_muerto_b", c.x - 9.0, c.y + 8.0, 1.2, 2.0, -0.2)
	kit.quest(p, "guarida_botin", "guarida", c.x - 4.0, c.y + 0.5)
	kit.trigger(p, "guarida_colmillo", c.x, c.y, Vector3(26, 10, 26), "Guarida de Colmillo")
	kit.quest_spawner(p, "v3_colmillo", "colmillo", c.x + 1.0, c.y, ["acechador_colmillo"], 1, 10, 2.0)
	kit.quest_spawner(p, "v3_colmillo", "colmillo_cria", c.x + 3.0, c.y + 2.0, ["acechador"], 3, 9, 5.0)
	return p


## Three iron masts among split trees: lightning keeps coming back here.
func claro_rayo() -> Node3D:
	var c := Vector2(151, -93)
	var p := _poi("ClaroRayo", c.x, c.y)
	clear(c.x, c.y, 11.0)
	kit.piece(p, ["piso_circular"], c.x, c.y, 0.3, func() -> Node3D: return kit.cylinder(3.5, 3.5, 0.15, "piedra_tallada"), 0.8, -0.05)
	for i in 3:
		var a := TAU * i / 3 + 0.5
		kit.quest(p, "mastil_rayo_%d" % (i + 1), "mastil", c.x + cos(a) * 7.5, c.y + sin(a) * 7.5, 0.0, "", "mastil_rayo")
	for i in 6:
		var a := TAU * i / 6 + 0.1
		kit.scatter(["arbol_muerto_a", "arbol_muerto_b"][i % 2], c.x + cos(a) * 12.5, c.y + sin(a) * 12.5, 1.0 + (i % 3) * 0.25, i * 1.1, -0.2)
	kit.siege(p, "tormenta_centro", "runa", c.x, c.y, [["hechicero", "acechador", "acechador"], ["espectro", "hechicero", "hechicero"]], 11, Vector3.ZERO, 11.0)
	kit.light(p, Color(0.6, 0.55, 1.0), 1.4, 14.0, c.x, c.y, 4.0)
	kit.trigger(p, "claro_rayo", c.x, c.y, Vector3(26, 10, 26), "Claro del Rayo")
	return p


## Burial ground of the refugees who never made it past the river.
func camposanto() -> Node3D:
	var c := Vector2(63, 170)
	var p := _poi("Camposanto", c.x, c.y)
	clear(c.x, c.y, 12.0)
	for row in 3:
		for i in 5:
			var x := c.x - 7.0 + i * 3.5
			var z := c.y - 5.0 + row * 4.6
			if row == 1 and i == 2:
				continue
			if [row, i] in [[0, 1], [0, 4], [2, 0], [2, 3]]:
				kit.quest(p, "tumba_abierta_%d_%d" % [row, i], "tumba", x, z, 0.0, "", "tumba_abierta")
			else:
				kit.piece(p, [["tumba_a", "tumba_b"][(row + i) % 2]], x, z, PI + kit.rng.randf_range(-0.15, 0.15),
					func() -> Node3D: return kit.block(Vector3(0.9, 1.0, 0.25), "piedra_rustica"))
	kit.quest(p, "lapida_sin_nombre", "lapida", c.x, c.y - 0.4)
	kit.piece(p, ["estatua_llorona"], c.x, c.y - 9.0, PI, func() -> Node3D: return kit.block(Vector3(1.0, 2.4, 1.0), "piedra_tallada"))
	fence(p, [Vector2(c.x - 3, c.y + 9), Vector2(c.x - 11, c.y + 9), Vector2(c.x - 11, c.y - 11), Vector2(c.x + 11, c.y - 11), Vector2(c.x + 11, c.y + 9), Vector2(c.x + 3, c.y + 9)])
	lantern(p, c.x - 3, c.y + 10.5)
	kit.scatter("arbol_muerto_a", c.x + 8.5, c.y - 8.5, 1.3, 1.0, -0.2)
	kit.light(p, Color(0.5, 0.4, 0.9), 1.2, 13.0, c.x, c.y, 3.0)
	kit.trigger(p, "camposanto", c.x, c.y, Vector3(26, 10, 26), "Camposanto")
	kit.quest_spawner(p, "v6_camposanto", "camposanto", c.x, c.y + 3.5, ["espectro"], 4, 12, 8.0)
	return p


## What is left of Tobías's three carts.
func caravana() -> Node3D:
	var c := Vector2(72, 11)
	var p := _poi("CaravanaTobias", c.x, c.y)
	clear(c.x, c.y, 9.0)
	for q: Array in [["carro", -4, -2, 0.4], ["carro", 1.5, 3, 2.1], ["carro", 5.5, -3.5, 3.9], ["barril", -1, -4, 0.0], ["barril", 4, 1, 0.0],
			["costal", -5.5, 2, 0.0], ["caja", 7, 2, 0.6], ["caja", -2, 5, 0.2]]:
		prop(p, q[0], c.x + q[1], c.y + q[2], q[3])
	var i := 1
	for at: Array in [[-6.5, -4.5], [2.0, 6.0], [7.5, -1.0]]:
		kit.quest(p, "carga_caravana_%d" % i, "carga", c.x + at[0], c.y + at[1], 0.0, "", "carga_caravana")
		i += 1
	kit.trigger(p, "caravana_tobias", c.x, c.y, Vector3(24, 10, 24), "Caravana de Tobías")
	kit.quest_spawner(p, "v5_caravana", "caravana", c.x, c.y - 1.0, ["hechicero", "hechicero", "hechicero", "esbirro_oseo", "esbirro_oseo"], 5, 11, 7.0)
	return p


## Small things the level 8 to 20 quests need in places that already exist.
func rastros() -> Node3D:
	var p := Node3D.new()
	p.name = "Rastros"
	var i := 1
	for at: Array in [[-77, 10], [52, -118], [150, 38]]:
		clear(at[0], at[1], 6.0)
		kit.quest(p, "fisura_valle_%d" % i, "fisura", at[0], at[1], 0.0, "", "fisura_valle")
		kit.quest_spawner(p, "v1_costuras", "fisura_%d" % i, at[0] + 1.0, at[1] + 5.0, ["espectro", "esbirro_oseo"], 3, 8, 5.0)
		i += 1
	i = 1
	for at: Array in [[-95, -118], [190, 30], [-140, 140]]:
		kit.quest_spawner(p, "v7_cabezas", "cabeza_%d" % i, at[0], at[1], [["guardian"], ["invocador"], ["acechador"]][i - 1], 1, 14, 2.0, 1.0)
		kit.quest_spawner(p, "v7_cabezas", "cabeza_%d_banda" % i, at[0], at[1], ["esbirro_oseo", "hechicero"], 3, 13, 6.0)
		i += 1
	# The hermitage: three inscriptions and the altar that answers them
	i = 1
	for at: Array in [[180.5, 107.5], [184.5, 114.5], [186.5, 105.8]]:
		kit.quest(p, "inscripcion_ermita_%d" % i, "inscripcion", at[0], at[1], 0.0, "", "inscripcion_ermita")
		i += 1
	kit.quest(p, "altar_ermita", "altar", 186.0, 110.0, 0.0)
	kit.trigger(p, "ermita_hundida", 185, 110, Vector3(24, 10, 20), "Ermita Hundida")
	# The bell ringer
	kit.quest(p, "badajo_mudo", "badajo", 165.0, -155.0)
	kit.quest_spawner(p, "v10_campanero", "campanero", 170, -143, ["espectro_campanero"], 1, 17, 2.0)
	# The long night: three beacons and the alarm at the north gate
	i = 1
	for at: Array in [[-72, 147], [50, 140], [-8, 206]]:
		clear(at[0], at[1], 2.5)
		kit.quest(p, "faro_rescoldo_%d" % i, "faro", at[0], at[1], 0.0, "", "faro_rescoldo")
		i += 1
	kit.siege(p, "asedio_rescoldo", "alarma", -13, 112.5, [["esbirro_oseo", "esbirro_oseo", "esbirro_oseo", "acechador"], ["acechador", "acechador", "hechicero", "hechicero"],
		["guardian", "esbirro_oseo", "esbirro_oseo", "invocador"], ["guardian", "espectro", "espectro", "hechicero"]], 18, Vector3(-7, 0, -22), 8.0)
	# Where it all began
	kit.quest_spawner(p, "v12_primero", "primero", -95, -29, ["guardian_primero"], 1, 19, 2.0)
	kit.quest_spawner(p, "v12_primero", "primero_corte", -95, -29, ["hechicero", "invocador"], 3, 18, 9.0)
	kit.quest(p, "corazon_fractura", "corazon", -93.0, -39.0)
	return p


func salida_sur() -> Node3D:
	var p := _poi("SalidaSur", 0, 360)
	var rubble := kit.group(p, "Derrumbe")
	for i in 34:
		var x := -9.0 + (i % 9) * 2.25 + kit.rng.randf_range(-1.2, 1.2)
		var z := 365.0 + (i / 9) * 2.0 + kit.rng.randf_range(-1.0, 1.0)
		var s := kit.rng.randf_range(2.0, 4.8)
		_rock(rubble, Vector3(s, s * 0.8, s), x, z, s * 0.2 + (i / 18) * 1.6)
	kit.add(rubble, kit.solid(Vector3(22.0, 5.0, 4.0)), 0, 368, 0.0, -1.0, "Tapon") # entre piedra y piedra tampoco se pasa
	for k in 3:
		var beam := kit.box(Vector3(0.3, 6.0, 0.3), "madera_viga")
		beam.rotation.z = 0.5 - k * 0.45
		beam.name = "Puntal"
		kit.add(rubble, beam, -6.0 + k * 6.0, 362.5)
	# Al despejarlo se sigue a pie por el desfiladero hasta la ciudad.
	_flag(p, rubble, "paso_agujas")
	# Engineers' camp
	for side: float in [-9.0, 9.0]:
		for h: float in [0.0, 2.2]:
			kit.add(p, kit.box(Vector3(4.0, 0.15, 1.4), "madera_tabla"), side, 359, 0.0, 1.9 + h, "Andamio")
		for dx: float in [-1.9, 1.9]:
			kit.add(p, kit.block(Vector3(0.18, 4.4, 0.18), "madera_viga"), side + dx, 359, 0.0, -0.1, "Pata")
	for q: Array in [["caja", -6, 355], ["caja", -5, 355.6], ["barril", 7, 356], ["costal", -10, 353], ["carro", 10, 350], ["lena", -8, 348]]:
		prop(p, q[0], q[1], q[2])
	campfire(p, 8, 346)
	lantern(p, -4, 356)
	lantern(p, 4, 356)
	spot("salida_sur", 3, 356, 0, 368)
	kit.trigger(p, "salida_sur", 0, 356, Vector3(24, 8, 14), "Paso del Sur")
	kit.shrine(p, "paso_sur", "Santuario del Paso Sur", 5, 330)
	return p


# ------------------------------------------------------------------ roads, secrets, encounters

func _road_points(name: String) -> Array:
	var out: Array = []
	for q: Array in roads[name]["points"]:
		out.append(Vector2(q[0], q[2])) # [x, altura, z]
	return out


func caminos() -> Node3D:
	var p := Node3D.new()
	p.name = "Caminos"
	# Lanterns thin out away from the village; fences mark the first stretch of each road.
	for r: Array in [["norte_aldea", 9, 0, 999], ["cripta", 16, 6, 999], ["mina", 18, 8, 999], ["sur", 14, 12, 40], ["fractura", 22, 8, 40]]:
		var pts := _road_points(r[0])
		var half: float = roads[r[0]]["half"]
		var side := 1.0
		for i in range(int(r[2]), mini(pts.size() - 1, int(r[3])), int(r[1])):
			var at: Vector2 = pts[i]
			var normal: Vector2 = ((pts[i + 1] as Vector2) - at).normalized().orthogonal()
			var q := at + normal * side * (half + 1.0)
			side = -side
			if q.distance_to(Vector2(-17.5, 70)) > 13.0 and q.distance_to(Vector2(-20, 150)) > 42.0:
				lantern(p, q.x, q.y)
	spot("rescoldo_tranquera", -7.0, 194.0, 0, 240)
	sign_post(p, -4.0, 292, [["Rescoldo", -20, 150], ["Embarcadero", 232, 296], ["Costillar", -262, 246], ["Las Agujas", 0, 400]])
	sign_post(p, 131, -36, [["Trigal", 276, -62], ["Cruce", 20, 20]])
	sign_post(p, -112, -72, [["Salto del Pardo", -252, -150], ["Primera Fractura", -95, -35]])
	sign_post(p, 174, -160, [["Templo", 262, -306], ["Santuario Mudo", 170, -150]])
	for r: Array in [["cripta", 3, 14, 1.0], ["atalaya", 4, 13, -1.0], ["fractura", 4, 12, 1.0], ["cueva", 14, 24, -1.0], ["mina", 4, 16, -1.0]]:
		var pts := _road_points(r[0])
		var half: float = roads[r[0]]["half"]
		var line: Array = []
		for i in range(int(r[1]), mini(pts.size() - 1, int(r[2])), 2):
			var at: Vector2 = pts[i]
			line.append(at + ((pts[i + 1] as Vector2) - at).normalized().orthogonal() * float(r[3]) * (half + 1.3))
		fence(p, line)
	sign_post(p, 9.5, -84, [["Cripta", 10, -200], ["Santuario", 170, -150], ["Cruce", 20, 20]])
	sign_post(p, -90, -22, [["Campamento", -150, -130], ["Cruce", 20, 20]])
	shortcut(p, "arbol", "atajo_tronco", -108, 45.5, PI)
	kit.note(p, "pista_tronco", -110.5, 43)
	return p


func secretos() -> Node3D:
	var p := Node3D.new()
	p.name = "Secretos"
	# Three crows on a dead tree mark a buried chest.
	kit.scatter("arbol_muerto_a", -118, -8, 1.4, 0.6, -0.2)
	for i in 3:
		var crow := Node3D.new()
		crow.add_child(kit.boulder(Vector3(0.22, 0.22, 0.42), "obsidiana", i), true)
		crow.add_child(kit.boulder(Vector3(0.16, 0.16, 0.16), "obsidiana", i + 7, Vector3(0, 0.14, -0.2)), true)
		kit.add(p, crow, -116.8 + i * 0.7, -6.6 + i * 0.25, -0.8 + i, 0.9 + i * 0.15, "Cuervo")
		_rock(p, Vector3(0.9, 1.1, 0.8), -116.8 + i * 0.7, -6.6 + i * 0.25, 0.2)
	kit.chest(p, "secreto_cuervos", -120.5, -10.5, 2.2, "oculto", 3)
	var wall := SecretWall.new()
	kit.interact(p, wall, "secreto_risco_pared", 30, -198, 0.6)
	var chest := kit.chest(p, "secreto_risco", 31.5, -200.5, 0.6, "oculto", 6, 0.0, true)
	wall.reveals = [NodePath("../" + chest.name)] as Array[NodePath]
	for side: float in [-1.0, 1.0]:
		_rock(p, Vector3(3.4, 4.2, 3.4), 30.5 + side * 2.6, -199.5 - side * 1.6, 1.2)
	kit.chest(p, "secreto_laguna", 141, 206, 2.0, "oculto", 6)
	return p


## Grupos del bosque: [x, z, enemigos, cuántos, nivel mínimo, máximo]. Más lejos de Rescoldo, más difíciles.
## Lugares con árboles alrededor, caminables y a más de 27 m de los santuarios y 62 m de la aldea.
const FOREST := [
	[-27, 87, ["acechador"], 2, 1, 2], [27, 99, ["esbirro_oseo"], 3, 1, 2], [27, 207, ["acechador"], 2, 1, 2], [-33, 225, ["esbirro_oseo"], 3, 1, 2],
	[-75, 93, ["acechador"], 2, 1, 2], [69, 135, ["esbirro_oseo"], 3, 1, 2], [-111, 165, ["acechador"], 2, 1, 2], [-93, 225, ["esbirro_oseo"], 3, 1, 2],
	[-129, 117, ["esbirro_oseo"], 5, 2, 3], [-81, 45, ["acechador"], 4, 2, 3], [-39, 9, ["esbirro_oseo", "acechador"], 4, 2, 4],
	[69, 39, ["esbirro_oseo"], 5, 2, 3], [-141, 69, ["acechador"], 4, 2, 3], [-165, 171, ["esbirro_oseo", "acechador"], 4, 2, 4],
	[129, 123, ["esbirro_oseo"], 5, 2, 3], [117, 219, ["acechador"], 4, 2, 3], [141, 171, ["esbirro_oseo", "acechador"], 4, 2, 4],
	[9, -15, ["esbirro_oseo"], 5, 2, 3], [-105, 3, ["acechador"], 4, 2, 3], [117, 39, ["acechador"], 5, 3, 5],
	[-201, 105, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 4, 5], [153, 75, ["esbirro_oseo", "hechicero"], 4, 3, 5],
	[-213, 153, ["acechador"], 5, 3, 5], [-153, -9, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 4, 5],
	[-33, -57, ["esbirro_oseo", "hechicero"], 4, 3, 5], [-207, 57, ["acechador"], 5, 3, 5],
	[189, 177, ["guardian", "esbirro_oseo", "esbirro_oseo"], 4, 4, 5], [33, -75, ["esbirro_oseo", "hechicero"], 4, 3, 5],
	[-87, -75, ["guardian", "hechicero"], 3, 5, 7], [201, 63, ["invocador", "esbirro_oseo", "esbirro_oseo"], 4, 5, 7],
	[81, -75, ["acechador", "acechador", "hechicero"], 5, 5, 7], [225, 105, ["espectro", "hechicero"], 3, 5, 7],
	[-177, -51, ["guardian", "hechicero"], 3, 5, 7], [-15, -105, ["invocador", "esbirro_oseo", "esbirro_oseo"], 4, 5, 7],
	[201, 15, ["acechador", "acechador", "hechicero"], 5, 5, 7], [-219, -27, ["espectro", "hechicero"], 3, 5, 7],
	[-141, -87, ["guardian", "hechicero"], 3, 5, 7], [135, -69, ["invocador", "esbirro_oseo", "esbirro_oseo"], 4, 5, 7],
	[177, -39, ["acechador", "acechador", "hechicero"], 5, 5, 7], [39, -135, ["espectro", "hechicero"], 3, 5, 7],
	[87, -123, ["guardian", "hechicero"], 3, 5, 7], [-99, -135, ["invocador", "esbirro_oseo", "esbirro_oseo"], 4, 5, 7],
	[-51, -147, ["acechador", "acechador", "hechicero"], 5, 5, 7], [225, -27, ["espectro", "hechicero"], 3, 5, 7],
	[135, -117, ["guardian", "hechicero"], 3, 5, 7], [177, -93, ["invocador", "guardian", "esbirro_oseo"], 4, 7, 9],
	[-219, -117, ["guardian", "hechicero", "hechicero"], 4, 7, 9], [75, -171, ["espectro", "acechador"], 5, 7, 9],
	[225, -87, ["invocador", "guardian", "esbirro_oseo"], 4, 7, 9], [-51, -195, ["guardian", "hechicero", "hechicero"], 4, 7, 9],
	[-123, -189, ["espectro", "acechador"], 5, 7, 9], [117, -195, ["invocador", "guardian", "esbirro_oseo"], 4, 7, 9],
	[-219, -165, ["guardian", "hechicero", "hechicero"], 4, 7, 9], [-177, -189, ["espectro", "acechador"], 5, 7, 9],
	[183, -171, ["invocador", "guardian", "esbirro_oseo"], 4, 7, 9],
]


## Where the horse waits for its quest, and a hunters' camp.
func animales() -> Node3D:
	var p := Node3D.new()
	p.name = "Animales"
	for i in 3:
		var a: Array = [[-24, 88], [-21, 54], [-34, 47]][i]
		kit.quest(p, "huella_zaino_%d" % (i + 1), "huella", a[0], a[1], 0.0, "", "huella_zaino")
		clear(a[0], a[1], 2.0)
	clear(-45, 45, 8.0)
	kit.trigger(p, "claro_zaino", -45, 45, Vector3(26, 10, 26), "Claro del Zaino")
	kit.quest_spawner(p, "e1_zaino", "zaino_acechadores", -45, 41, ["acechador"], 3, 6, 7.0)
	kit.quest(p, "zaino_suelto", "caballo", -45, 46)
	clear(77, -42, 9.0)
	kit.piece(p, ["tienda"], 84, -47, 2.2)
	campfire(p, 81, -39)
	for q: Array in [["caja", 83, -41, 0.4], ["barril", 84, -42.5, 0.0], ["carro", 71, -48, 0.9]]:
		prop(p, q[0], q[1], q[2], q[3])
	kit.spawner(p, "cazadores", 79, -40, ["hechicero", "hechicero", "invocador"], 3, 12, 14, 7.0)
	kit.chest(p, "cazadores_cofre", 86, -44, 2.2, "raro", 13)
	return p


func encuentros() -> Node3D:
	var p := Node3D.new()
	p.name = "Encuentros"
	# Levels grow with distance from Rescoldo.
	kit.spawner(p, "bosque_cruce", 40, -20, ["acechador"], 2, 2, 3, 6.0)
	kit.spawner(p, "camino_norte", -2, -70, ["esbirro_oseo"], 3, 3, 4, 6.0)
	kit.spawner(p, "claro_este", 45, -45, ["acechador", "esbirro_oseo"], 3, 3, 4, 6.0)
	kit.spawner(p, "claro_ceniza", -60, -90, ["esbirro_oseo", "hechicero"], 3, 4, 5, 7.0)
	kit.spawner(p, "alto_norte", 8, -135, ["guardian", "hechicero"], 2, 6, 8, 6.0)
	kit.spawner(p, "claro_noreste", 110, -90, ["acechador", "hechicero"], 3, 5, 7, 7.0)
	kit.spawner(p, "orilla_oeste", -105, 80, ["acechador"], 2, 3, 4, 6.0)
	for i in FOREST.size():
		var g: Array = FOREST[i]
		kit.spawner(p, "bosque_%d" % i, g[0], g[1], g[2], g[3], g[4], g[5], 7.0)
	for n: Array in [["noche_cruce", 30, 40, 3], ["noche_fractura", -55, -30, 4], ["noche_norte", 20, -110, 7],
			["noche_este", 100, -40, 6], ["noche_oeste", -110, 100, 4]]:
		kit.spawner(p, n[0], n[1], n[2], ["espectro"], 2, n[3], n[3] + 2, 8.0, true)
	# La madera sale de cualquier árbol (Vegetation).
	for at: Array in [[-62, 178], [18, 186], [-70, 118], [44, 114], [-4, 100], [-48, 78], [78, 20], [-20, -30],
			[-55, 165], [30, 150], [44, 176], [-30, 40], [36, 36], [-84, -12], [125, 65], [-160, 90], [2, -55], [155, -130]]:
		clear(at[0], at[1], 3.0) # que ningún árbol la tape
		kit.resource(p, "hierba", at[0], at[1])
	for at: Array in [[-79, 85], [79, 183], [-150, 160]]:
		clear(at[0], at[1], 3.0)
		kit.resource(p, "mineral", at[0], at[1])
	return p
