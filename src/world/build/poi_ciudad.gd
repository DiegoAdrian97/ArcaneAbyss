class_name PoiCiudad
extends PoiBase
## Ciudad de las Agujas inside the wall. The plan (houses, halls, wall) comes from tools/mundo/ciudad.py.

const LAMP := Color(1.0, 0.7, 0.55)
const MARKET := Vector2(45, 43)
## [stall x, z, seller spot or ""]: all face the fountain of the market.
const STALLS := [[36.5, 49.5, "mercado_armas"], [42.0, 54.0, "mercado_botica"], [50.0, 53.5, "mercado_joyas"], [55.0, 46.5, "mercado_telas"],
	[54.5, 38.0, ""], [47.5, 33.0, ""]]
## Solid part of each building: width, height, depth of the box that hides what is behind.
const BODY := {"edificio_a": Vector3(7.6, 11.0, 7.6), "edificio_b": Vector3(8.4, 14.0, 7.6), "edificio_c": Vector3(9.4, 13.0, 8.6),
	"edificio_d": Vector3(6.1, 13.0, 7.6), "edificio_e": Vector3(8.0, 10.0, 7.6),
	"sede_orden": Vector3(12.4, 9.0, 17.0), "sede_circulo": Vector3(13.0, 8.0, 13.0), "sede_liga": Vector3(12.0, 6.6, 10.0),
	"aguja_a": Vector3(5.0, 30.0, 5.0), "aguja_b": Vector3(6.0, 46.0, 6.0), "aguja_c": Vector3(10.0, 60.0, 10.0)}

var info: Dictionary
var halls: Dictionary = {}


func _poi(name: String, x: float = 0.0, z: float = 0.0) -> Node3D:
	var p := Node3D.new()
	p.name = name
	p.position = Vector3(x, kit.y(x, z) if absf(x) + absf(z) > 20.0 else kit.y(40, 0), z)
	return p


func _lamp(p: Node3D, x: float, z: float, lit: bool = true) -> void:
	kit.piece(p, ["farol_arcano"], x, z)
	if lit:
		kit.light(p, LAMP, 3.2, 14.0, x, z, 4.2)
	clear(x, z, 0.6)


# ------------------------------------------------------------------ wall and gates

func murallas() -> Node3D:
	var p := _poi("MurallasAgujas")
	for w: Array in info["wall"]:
		var kind: String = w[0]
		var x: float = w[1]
		var z: float = w[2]
		var yaw: float = w[3]
		match kind:
			"machon": # pillar that closes the gap between gate wall and tower
				kit.add(p, kit.block(Vector3(3.4, 11.4, 3.6), "piedra_sillar"), x, z, yaw, -0.3, "Machon")
				kit.add(p, kit.box(Vector3(3.8, 0.5, 4.0), "marmol_aguja"), x, z, yaw, 11.0, "Cornisa")
			"puerta_ciudad":
				kit.piece(p, [kind], x, z, yaw)
				var out := Vector2(x, z).normalized()
				for side: float in [-1.0, 1.0]:
					var at := Vector2(x, z) - out * 6.0 + out.orthogonal() * side * 6.4
					_lamp(p, at.x, at.y)
				for side: float in [-1.0, 1.0]:
					var at := Vector2(x, z) + out * 7.0 + out.orthogonal() * side * 6.0
					brazier(p, at.x, at.y, 0.0, Color(1.0, 0.55, 0.25), 2.4)
			_:
				kit.piece(p, [kind], x, z, yaw)
		if kind == "muralla":
			kit.occluder(p, Vector3(11.6, 9.0, 2.0), x, z, yaw)
		elif kind == "muralla_torre":
			kit.occluder(p, Vector3(6.0, 17.0, 6.0), x, z, yaw)
	return p


# ------------------------------------------------------------------ houses, halls and spires

## Houses somebody else raises (PoiComercios).
func _taken(_i: int) -> bool:
	return false


func barrios() -> Node3D:
	var p := _poi("BarriosAgujas")
	for i in (info["buildings"] as Array).size():
		if _taken(i):
			continue
		var b: Array = info["buildings"][i]
		var kind: String = b[0]
		var rooms := {Vector2i(-12,-81):"Hospedaje",Vector2i(12,-44):"Alquimia",Vector2i(-20,36):"Archivo",Vector2i(21,48):"Taller"}
		var key := Vector2i(roundi(b[1]),roundi(b[2]))
		if kind == "edificio_b" and rooms.has(key):
			var interior := kit.piece(p,["tienda_b"],b[1],b[2],b[3])
			interior.name = "Interior"+String(rooms[key])
			interior.set_meta(&"techo",quarter(b[1],b[2]))
			continue
		var node := kit.piece(p, [kind], b[1], b[2], b[3])
		var size: Vector3 = BODY[kind]
		if kind.begins_with("edificio"):
			node.set_meta(&"techo", quarter(b[1], b[2]))
		if kind.begins_with("sede") or kind == "aguja_c": # you can go in: from inside, a whole box would hide the city past the door
			if size.y > 10.0:
				kit.occluder(p, Vector3(size.x, size.y - 7.0, size.z), b[1], b[2], b[3], 7.0)
		elif kind.begins_with("edificio"): # the ground floor stands back behind the arcade: whoever is under it must keep seeing the street
			var back := Basis(Vector3.UP, float(b[3])) * Vector3(0, 0, (size.z * 0.5 - 2.0) * 0.5)
			kit.occluder(p, Vector3(size.x, size.y, size.z * 0.5 + 2.0), float(b[1]) + back.x, float(b[2]) + back.z, b[3])
		else:
			kit.occluder(p, size, b[1], b[2], b[3])
		clear(b[1], b[2], maxf(size.x, size.z) * 0.72)
		if kind.begins_with("sede") or kind == "aguja_c":
			halls[kind] = p.position + node.position
			for child: Node in node.find_children("spot_*", "", true, false) + node.find_children("luz_*", "", true, false):
				halls[kind + "/" + child.name] = p.position + RegionKit.mark(node, child.name)
	_streets(p)
	return p


## Blue roofs by the Order, violet by the Circle, green by the League, red round the market.
static func quarter(x: float, z: float) -> StringName:
	return [[&"pizarra_azul", &"pizarra_violeta"], [&"pizarra_verde", &"pizarra_vino"]][int(z > 0.0)][int(x > 0.0)]


## Is there nothing built within `room` metres of that point?
func _open(x: float, z: float, room: float) -> bool:
	for b: Array in info["buildings"]:
		var size: Vector3 = BODY[b[0]] + Vector3(1.4, 0.0, 1.8) # BODY is what hides, a bit smaller than the walls
		var at := Vector2(x - float(b[1]), z - float(b[2])).rotated(float(b[3]))
		if Vector2(maxf(absf(at.x) - size.x * 0.5, 0.0), maxf(absf(at.y) - size.z * 0.5, 0.0)).length() < room:
			return false
	return true


## Lamps, planters and clutter along the avenues and the ring street.
func _streets(p: Node3D) -> void:
	for way: Vector2 in [Vector2(0, -1)]: # the east and west avenues belong to PoiComercios
		var side := way.orthogonal()
		for i in 5:
			var s := 1.0 if i % 2 == 0 else -1.0
			var at := way * (44.0 + i * 11.5) + side * s * 5.4
			_lamp(p, at.x, at.y)
	for b: int in [18, 45, 72, 108, 126, 148, 212, 234, 252, 288, 315, 342]:
		var a := deg_to_rad(b)
		if _open(sin(a) * 73.5, -cos(a) * 73.5, 0.8):
			_lamp(p, sin(a) * 73.5, -cos(a) * 73.5)
	# In the lanes: a lamp by one door in four, barrels and boxes by others, always against the wall.
	var lanes: Array = info["buildings"]
	var lit := 0
	for i in lanes.size():
		var b: Array = lanes[i]
		if not String(b[0]).begins_with("edificio") or absf(b[2]) < 18.0 and absf(b[1]) > 38.0:
			continue
		var turn := Basis(Vector3.UP, float(b[3]))
		var half: Vector3 = BODY[b[0]] * 0.5
		var by := turn * Vector3((half.x - 0.1) * (1.0 if i % 2 == 0 else -1.0), 0, -half.z - 1.7)
		var at := Vector2(float(b[1]) + by.x, float(b[2]) + by.z)
		if not _open(at.x, at.y, 0.7) or at.length() < 40.0:
			continue
		if i % 4 == 0:
			_lamp(p, at.x, at.y, lit % 3 != 2)
			lit += 1
		elif i % 4 == 2:
			for k in 2:
				var q := at + Vector2(turn.x.x, turn.x.z) * (k * 1.0 * (-1.0 if i % 2 == 0 else 1.0)) + Vector2(turn.z.x, turn.z.z) * 0.6
				if _open(q.x, q.y, 0.5):
					kit.piece(p, [["barril", "caja", "costal", "lena"][(i / 4 + k) % 4]], q.x, q.y, float(b[3]) + kit.rng.randf_range(-0.4, 0.4))
					clear(q.x, q.y, 0.8)
	# Clutter by the arcades: [model, x, z, yaw]
	for q: Array in [["barril", -5.8, -52], ["barril", -5.6, -53.1], ["caja", 5.9, -61], ["costal", 5.8, -62.2], ["carro", 4.6, -75, 0.1],
			["caja", -5.8, -83], ["barril", 5.8, -88], ["costal", -5.7, -70],
			 ["barril", -66, -34], ["caja", -64.8, -33], ["lena", 64, -33],
			["barril", 74, 30], ["barril", 73, 31.2], ["caja", 71, 33], ["carro", -74, 28, 0.6], ["heno", -76, 31], ["costal", -63, 43]]:
		if not _open(q[1], q[2], 0.6):
			continue
		kit.piece(p, [q[0]], q[1], q[2], q[3] if q.size() > 3 else kit.rng.randf() * TAU)
		clear(q[1], q[2], 0.8)
	for i in (info["patios"] as Array).size():
		var g: Array = info["patios"][i]
		_patio(p, i, Vector2(g[0], g[1]), g[2])
	_street_names(p)


## The small squares between the houses: a tree in its stone ring, a well, a fountain, a saint, somebody's washing.
func _patio(p: Node3D, i: int, at: Vector2, room: float) -> void:
	clear(at.x, at.y, room)
	match i % 5:
		0, 3:
			var ring := Node3D.new()
			ring.add_child(kit.cylinder(1.5, 1.35, 0.5, "piedra_tallada", Vector3.ZERO, 12), true)
			ring.add_child(kit.cylinder(1.18, 1.18, 0.1, "corteza", Vector3(0, 0.45, 0), 12), true)
			ring.add_child(kit.solid(Vector3(2.4, 0.55, 2.4)), true)
			kit.add(p, ring, at.x, at.y, 0.0, 0.0, "Cantero")
			kit.scatter(["arbol_bosque_b", "arbol_dorado", "cerezo", "arbol_bosque_c"][i % 4], at.x, at.y, 0.55 + (i % 3) * 0.06, i, 0.4)
			for k in 3:
				kit.scatter(["flor_a", "flor_b", "helecho"][k], at.x + cos(k * 2.1) * 0.8, at.y + sin(k * 2.1) * 0.8, 0.55, -1.0, 0.5)
		1:
			kit.piece(p, ["pozo"], at.x, at.y, i * 0.9, Callable(), 0.85)
		2:
			kit.piece(p, ["fuente" if room > 3.4 else "olla"], at.x, at.y, 0.0, Callable(), 0.62 if room > 3.4 else 1.0)
		4:
			kit.piece(p, ["estatua_llorona"], at.x, at.y, RegionKit.face(at.x, at.y, 0, 0))
			clear(at.x, at.y, 1.4)
	if room > 2.8:
		var away := Vector2.from_angle(i * 2.4) * (room - 0.7)
		if _open(at.x + away.x, at.y + away.y, 0.9):
			_bench(p, at.x + away.x, at.y + away.y)
		for k in 2:
			var q := at + Vector2.from_angle(i * 2.4 + 2.2 + k * 0.45) * (room - 0.6)
			if _open(q.x, q.y, 0.5):
				kit.piece(p, [["barril", "caja", "costal", "heno", "carro"][(i + k) % 5]], q.x, q.y, i + k)
				clear(q.x, q.y, 0.9)


const STREET_NAMES := {"cuesta_del_sello": "Cuesta del Sello", "calle_del_clavo": "Calle del Clavo", "pasaje_mudo": "Pasaje Mudo", "calle_de_la_cera": "Calle de la Cera",
	"cortada_del_vidriero": "Cortada del Vidriero", "pasaje_de_los_ciegos": "Pasaje de los Ciegos", "calle_violeta": "Calle Violeta", "calle_del_eclipse": "Calle del Eclipse",
	"pasaje_del_compas": "Pasaje del Compás", "calle_de_las_lentes": "Calle de las Lentes", "cortada_de_la_tinta": "Cortada de la Tinta", "pasaje_del_reflejo": "Pasaje del Reflejo",
	"calle_del_fuelle": "Calle del Fuelle", "pasaje_del_yunque": "Pasaje del Yunque", "calle_de_los_engranajes": "Calle de los Engranajes", "calle_larga": "Calle Larga",
	"cortada_del_carbon": "Cortada del Carbón", "pasaje_de_la_rueda": "Pasaje de la Rueda", "calle_del_pan": "Calle del Pan", "pasaje_de_la_escama": "Pasaje de la Escama",
	"calle_de_los_toneles": "Calle de los Toneles", "calle_ancha": "Calle Ancha", "cortada_del_molinillo": "Cortada del Molinillo", "pasaje_de_los_gatos": "Pasaje de los Gatos",
	"ronda_norte": "Ronda del Norte", "ronda_este": "Ronda del Este", "ronda_sur": "Ronda del Sur", "ronda_oeste": "Ronda del Oeste"}


## Every street says its name on the wall, at three houses along it.
func _street_names(p: Node3D) -> void:
	var used := {}
	for id: String in STREET_NAMES:
		var pts: Array = info["streets"][id]
		for k: int in [0, pts.size() / 2, pts.size() - 1]:
			var to := Vector2(pts[k][0], pts[k][1])
			var best := -1
			var least := 15.0
			for i in (info["buildings"] as Array).size():
				var b: Array = info["buildings"][i]
				if not String(b[0]).begins_with("edificio") or used.has(i):
					continue
				var out := Basis(Vector3.UP, float(b[3])) * Vector3(0, 0, -6.8) # what its door looks at
				var d := to.distance_to(Vector2(float(b[1]) + out.x, float(b[2]) + out.z))
				if d < least:
					best = i
					least = d
			if best < 0:
				continue
			used[best] = true
			var b: Array = info["buildings"][best]
			var plate := Node3D.new()
			plate.add_child(kit.box(Vector3(1.9, 0.42, 0.06), "bronce", Vector3(0, 0, 0)), true)
			plate.add_child(kit.box(Vector3(1.8, 0.33, 0.07), "madera_viga", Vector3(0, 0.045, 0)), true)
			var l := Label3D.new()
			l.text = STREET_NAMES[id]
			l.font_size = 60
			l.pixel_size = 0.0028
			l.modulate = Color(0.96, 0.86, 0.62)
			l.outline_size = 8
			l.position = Vector3(0, 0.21, -0.045)
			l.rotation.y = PI
			l.double_sided = false
			l.visibility_range_end = 30.0
			plate.add_child(l, true)
			kit.add(p, plate, float(b[1]), float(b[2]), float(b[3]), 0.0, "Chapa")
			plate.position += Basis(Vector3.UP, float(b[3])) * Vector3((BODY[b[0]] as Vector3).x * 0.5 - 1.0, 4.35, -4.68)


func _hall_spot(name: String, key: String, toward: String = "") -> Vector3:
	var at: Vector3 = halls[key]
	var to: Vector3 = halls[toward] if toward != "" else Vector3.ZERO
	var m := Marker3D.new()
	m.position = at + Vector3.UP * 0.05
	m.rotation.y = RegionKit.face(at.x, at.z, to.x, to.z)
	m.name = name
	spots.add_child(m, true)
	m.add_to_group(&"spots", true)
	return at


func gremios() -> Node3D:
	var p := _poi("Gremios")
	for l: Array in [["sede_orden/luz_altar", Color(1.0, 0.75, 0.45), 2.2, 9.0], ["sede_orden/luz_nave", Color(1.0, 0.8, 0.55), 2.0, 12.0],
			["sede_circulo/luz_orrery", Color(1.0, 0.45, 0.85), 2.4, 10.0], ["sede_circulo/luz_puerta", Color(1.0, 0.4, 0.8), 1.4, 7.0],
			["sede_liga/luz_fragua", Color(1.0, 0.5, 0.2), 2.6, 8.0], ["sede_liga/luz_taller", Color(1.0, 0.72, 0.45), 2.0, 11.0]]:
		var at: Vector3 = halls[l[0]]
		kit.light(p, l[1], l[2], l[3], at.x, at.z, at.y - kit.y(at.x, at.z))
	_hall_spot("sede_orden_altar", "sede_orden/spot_altar", "sede_orden/spot_puerta")
	_hall_spot("sede_orden_estudio", "sede_orden/spot_estudio", "sede_orden/spot_altar")
	var yard := _hall_spot("sede_orden_patio", "sede_orden/spot_patio")
	_hall_spot("sede_circulo_mesa", "sede_circulo/spot_mesa", "sede_circulo")
	_hall_spot("sede_liga_banco", "sede_liga/spot_banco", "sede_liga")
	_hall_spot("sede_liga_fragua", "sede_liga/spot_fragua", "sede_liga")
	# The Order fences its forecourt; two saints watch it.
	var front := Vector2(yard.x, yard.z)
	var dir := -front.normalized()
	for side: float in [-1.0, 1.0]:
		for k in 3:
			var at := front + dir * 3.0 + dir.orthogonal() * side * (3.6 + k * 3.0)
			kit.piece(p, ["reja_ornamental"], at.x, at.y, atan2(-dir.x, -dir.y))
		var saint := front + dir * 1.2 + dir.orthogonal() * side * 8.6
		kit.piece(p, ["estatua_guardian"], saint.x, saint.y, RegionKit.face(saint.x, saint.y, 0, 0), func() -> Node3D: return kit.block(Vector3(1.2, 3.0, 1.2), "piedra_tallada"))
		clear(saint.x, saint.y, 1.5)
	# Workshop stations at the League, spell bench at the Circle
	var forge: Vector3 = halls["sede_liga/spot_puerta"]
	_station(p, "mesa_encantamiento", halls["sede_circulo/spot_puerta"] + Vector3(4.6, 0, 3.4))
	_station(p, "banco_hechizos", halls["sede_circulo/spot_puerta"] + Vector3(-5.6, 0, -1.6), "banco_agujas")
	_station(p, "forja", forge + Vector3(-1.0, 0, 5.4))
	_station(p, "banco_carpintero", forge + Vector3(-5.8, 0, -2.2))
	kit.note(p, "nota_09", forge.x + 2.2, forge.z - 4.2)
	return p


func _station(p: Node3D, kind: String, at: Vector3, uid: String = "") -> void:
	var s := CraftStation.new()
	s.kind = kind
	kit.interact(p, s, uid if uid != "" else kind, at.x, at.z, RegionKit.face(at.x, at.z, 0, 0))
	clear(at.x, at.z, 1.5)


# ------------------------------------------------------------------ the well

func plaza() -> Node3D:
	var p := _poi("PlazaPozo")
	var well := kit.piece(p, ["pozo_abismo"], 0, 0)
	well.position = Vector3.ZERO
	var ground := p.position.y
	# Abyss light from below, and the catch at the bottom: whoever falls is brought back.
	var deep := kit.light(p, Color(0.45, 0.3, 1.0), 6.0, 24.0, 0, 0, 0.0)
	deep.position = Vector3(0, -12, 0)
	var glow := kit.light(p, Color(0.55, 0.4, 1.0), 2.4, 20.0, 0, 0, 0.0)
	glow.position = Vector3(0, 1.5, 0)
	var net := FallCatch.new()
	net.position = Vector3(0, -16, 0)
	net.back = Vector3(0, 0.2, 24.0)
	p.add_child(net, true)
	var lift := ExpeditionGate.new()
	lift.unlock_flag = &"ascensor_reparado"
	lift.locked_text = "El ascensor no se mueve. Le falta un engranaje del tamaño de un perro."
	lift.bare = true
	lift.uid = &"ciudad/ascensor_portal"
	lift.position = Vector3(0, 0.0, -10.0)
	lift.name = "ascensor_portal"
	p.add_child(lift, true)
	p.add_child(kit.solid(Vector3(3.0, 0.3, 2.2), Vector3(0, -0.3, -12.7)), true) # joins the walkway and the round platform
	kit.quest(p, "montar_engranaje", "torno", 3.4, -20.6)
	spot("ascensor_pozo", 5.4, -21.8, 0, -10)
	spot("plaza_pozo_borde", 23.5, 3.0, 0, 0)
	spot("plaza_pozo", 0, 27, 0, 0)
	kit.shrine(p, "agujas", "Santuario de las Agujas", 13.5, 27.5)
	clear(13.5, 27.5, 2.5)
	var board := NoticeBoard.new()
	kit.interact(p, board, "tablon", -13.5, 26.5, RegionKit.face(-13.5, 26.5, 0, 40))
	kit.piece(p, ["plaza_monumento"], -27.5, 0.0, RegionKit.face(-27.5, 0, 0, 0))
	for i in 8:
		var a := TAU * i / 8 + TAU / 16
		_lamp(p, cos(a) * 30.0, sin(a) * 30.0)
	for q: Array in [["banco", 27, -13], ["banco", 27, 13], ["banco", -24, 17], ["banco", -23, -18]]:
		_bench(p, q[1], q[2])
	_plaza_life(p)
	sign_post(p, 7.5, -31.5, [["Valle ↑", 0, -200], ["Marjal", -200, 0], ["Cordillera", 200, 0], ["Oficios →", 66, 0], ["Vidrieras", -66, 0], ["Orden", -43, -39], ["Círculo", 42, -41]])
	sign_post(p, -8.0, 33.0, [["Mercado", 45, 43], ["Liga", -43, 37], ["Biblioteca", 0, 56], ["Los Callados", 104, 158]])
	kit.trigger(p, "plaza_pozo", 0, 0, Vector3(78, 12, 78), "Plaza del Pozo")
	(p.get_node("Zona_plaza_pozo") as Node3D).position = Vector3(0, -2, 0)
	assert(absf(ground - kit.y(40, 0)) < 0.01)
	return p


## A square this wide needs things in it: trees in stone rings, saints, carts and stalls on the way to the market.
func _plaza_life(p: Node3D) -> void:
	for i in 12:
		var a := TAU * i / 12.0 + 0.13
		var at := Vector2(cos(a), sin(a)) * 32.6
		if absf(at.x) < 8.0 or absf(at.y) < 8.0 or at.distance_to(Vector2(22, 54)) < 9.0 or at.distance_to(Vector2(-22, 54)) < 9.0:
			continue
		var ring := Node3D.new()
		ring.add_child(kit.cylinder(1.7, 1.55, 0.55, "piedra_tallada", Vector3.ZERO, 12), true)
		ring.add_child(kit.cylinder(1.35, 1.35, 0.1, "corteza", Vector3(0, 0.5, 0), 12), true)
		ring.add_child(kit.solid(Vector3(2.8, 0.6, 2.8)), true)
		kit.add(p, ring, at.x, at.y, a, 0.0, "Cantero")
		kit.scatter(["arbol_bosque_b", "arbol_bosque_c"][i % 2], at.x, at.y, 0.62 + (i % 3) * 0.08, a, 0.45)
		for k in 3:
			kit.scatter(["flor_a", "flor_b", "helecho"][k], at.x + cos(k * 2.1) * 0.9, at.y + sin(k * 2.1) * 0.9, 0.6, -1.0, 0.55)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		brazier(p, cos(a) * 21.0, sin(a) * 21.0, 0.0, Color(1.0, 0.6, 0.3), 3.6)
	for q: Array in [[-23.0, -22.0], [23.5, -21.5]]:
		kit.piece(p, ["estatua_guardian"], q[0], q[1], RegionKit.face(q[0], q[1], 0, 0), func() -> Node3D: return kit.block(Vector3(1.2, 3, 1.2), "piedra_tallada"), 1.25)
		clear(q[0], q[1], 1.6)
	for q: Array in [[26.0, 21.0, 0.2], [29.5, 17.0, 0.5], [21.0, 27.5, -0.4], [-25.5, 25.0, 2.3], [-29.0, 20.5, 2.0], [-30.0, -14.5, 1.0], [30.5, -17.0, -1.0]]:
		var stall := kit.piece(p, ["toldo"], q[0], q[1], RegionKit.face(q[0], q[1], 0, 0))
		stall.name = "Puesto"
		clear(q[0], q[1], 2.0)
		var side := Vector2(q[0], q[1]).normalized().orthogonal() * 2.3
		kit.piece(p, [["barril", "caja", "costal"][int(absf(q[0])) % 3]], q[0] + side.x, q[1] + side.y, kit.rng.randf() * TAU)
	for q: Array in [["carro", 12.0, 31.5, 1.2], ["carro", -31.5, 9.0, 0.2], ["heno", -32.5, 11.4, 0.0], ["caja", 10.0, 32.6, 0.3], ["barril", -9.8, 28.2, 0.0],
			["costal", 19.6, -28.6, 0.0], ["carro", 17.0, -30.0, 2.0], ["caja", 30.0, 9.5, 0.6], ["barril", 31.0, 8.4, 0.0], ["lena", -15.5, -30.0, 0.4]]:
		kit.piece(p, [q[0]], q[1], q[2], q[3])
		clear(q[1], q[2], 1.0)


func _bench(p: Node3D, x: float, z: float) -> void:
	var n := Node3D.new()
	n.add_child(kit.block(Vector3(2.4, 0.12, 0.6), "madera_tabla", Vector3(0, 0.42, 0)), true)
	for sx: float in [-0.9, 0.9]:
		n.add_child(kit.box(Vector3(0.22, 0.42, 0.5), "piedra_tallada", Vector3(sx, 0, 0)), true)
	kit.add(p, n, x, z, RegionKit.face(x, z, 0, 0), 0.0, "Banco")
	clear(x, z, 1.4)


# ------------------------------------------------------------------ market, tavern and library

func mercado() -> Node3D:
	var p := _poi("MercadoAgujas", MARKET.x, MARKET.y)
	kit.piece(p, ["fuente"], MARKET.x, MARKET.y)
	kit.light(p, Color(0.8, 0.75, 1.0), 1.6, 11.0, MARKET.x, MARKET.y, 4.6)
	for s: Array in STALLS:
		var x: float = s[0]
		var z: float = s[1]
		var yaw := RegionKit.face(x, z, MARKET.x, MARKET.y)
		kit.piece(p, ["toldo"], x, z, yaw)
		clear(x, z, 2.2)
		var front := (MARKET - Vector2(x, z)).normalized()
		var side := front.orthogonal()
		if s[2] != "":
			var at := Vector2(x, z) + side * 2.5 + front * 0.6
			spot(s[2], at.x, at.y, at.x + front.x * 5.0, at.y + front.y * 5.0)
		var pile := Vector2(x, z) - side * 2.3 + front * 0.2
		kit.piece(p, [["barril", "caja", "costal"][int(absf(x)) % 3]], pile.x, pile.y, kit.rng.randf() * TAU)
	spot("mercado_botica_fondo", 44.5, 58.0, 45, 50)
	for l: Array in [[38.0, 41.0], [49.0, 47.5]]:
		_lamp(p, l[0], l[1])
	kit.note(p, "nota_10", 57.0, 41.6)
	# The tavern: terrace in front of the ring house at bearing 122
	var door := Vector2(66.0, 42.0)
	for t: Array in [[62.0, 47.5], [63.5, 52.5]]:
		kit.piece(p, ["mesa"], t[0], t[1], 0.4)
		clear(t[0], t[1], 2.0)
		for k: float in [0.0, PI]:
			var c := Vector2(t[0], t[1]) + Vector2(cos(k + 0.4), -sin(k + 0.4)) * 1.4
			kit.piece(p, ["silla"], c.x, c.y, RegionKit.face(c.x, c.y, t[0], t[1]))
	kit.piece(p, ["barril"], door.x - 1.2, door.y + 1.4)
	kit.piece(p, ["barril"], door.x - 0.4, door.y + 2.2)
	kit.piece(p, ["olla"], door.x - 2.4, door.y + 3.4)
	var board := kit.block(Vector3(0.12, 0.9, 1.5), "madera_viga", Vector3(0, 2.3, 0))
	var name := Label3D.new()
	name.text = "La Rueda Quieta"
	name.font_size = 44
	name.pixel_size = 0.0036
	name.modulate = Color(0.95, 0.82, 0.55)
	name.position = Vector3(-0.08, 0.45, 0)
	name.rotation.y = -PI * 0.5
	name.visibility_range_end = 30.0
	board.add_child(name, true)
	board.add_child(kit.box(Vector3(0.14, 3.3, 0.14), "madera_viga", Vector3(0, -2.3, 0.9)), true)
	kit.add(p, board, door.x - 0.6, door.y - 1.6, 0.5, 0.0, "Cartel")
	spot("taberna_ciudad", 60.2, 49.6, 62, 47.5)
	spot("taberna_agujas_barra", door.x - 1.6, door.y - 0.2, MARKET.x, MARKET.y)
	_lamp(p, 59.0, 45.0)
	kit.trigger(p, "mercado_agujas", MARKET.x + 4.0, MARKET.y + 1.0, Vector3(36, 10, 32), "Mercado de las Agujas")
	var zone: TriggerZone = p.get_node("Zona_mercado_agujas")
	zone.ambience = [&"ciudad", &"taberna"] as Array[StringName]
	return p


## Lázaro moved the library outdoors when the spire began to hum.
func explanada() -> Node3D:
	var p := _poi("Explanada", 0, 58)
	for q: Array in [["estanteria", -8.5, 52.0, 1.2], ["estanteria", -10.0, 55.4, 1.35], ["estanteria", 8.5, 52.0, -1.2], ["estanteria", 10.0, 55.4, -1.35],
			["mesa", -4.6, 50.5, 0.1], ["silla", -4.6, 51.9, 0.0], ["mesa", 4.8, 50.5, -0.1], ["silla", 4.8, 51.9, 0.0], ["mesa", -4.0, 56.2, 1.5],
			["caja", 7.0, 57.5, 0.4], ["baul", -7.4, 58.0, 0.7]]:
		kit.piece(p, [q[0]], q[1], q[2], q[3])
		clear(q[1], q[2], 1.2)
	for sx: float in [-1.0, 1.0]:
		kit.piece(p, ["reja_ornamental"], sx * 12.6, 57.4, 1.57)
		kit.piece(p, ["reja_ornamental"], sx * 12.6, 60.4, 1.57)
		_lamp(p, sx * 6.6, 47.0)
	kit.note(p, "nota_08", -4.6, 49.9, 0.9)
	kit.light(p, Color(0.9, 0.6, 1.0), 2.2, 16.0, 0, 58, 7.0)
	spot("biblioteca_mesa", -2.2, 52.6, -4.6, 50.5)
	spot("biblioteca_estante", 7.0, 53.2, 9.0, 53.6)
	spot("biblioteca_banco", 2.6, 53.0, 4.8, 50.5)
	kit.trigger(p, "biblioteca_agujas", 0, 54, Vector3(26, 10, 14), "Biblioteca al aire")
	return p


# ------------------------------------------------------------------ people

func gente() -> Node3D:
	var p := _poi("GenteAgujas")
	for q: Array in [["puerta_norte_guardia", 3.6, -112.5, 0, -140], ["puerta_oeste_guardia", -112.5, 3.8, -140, 6], ["puerta_este_guardia", 112.5, -3.8, 140, -4],
			["avenida_norte", 2.5, -66, 0, -40], ["avenida_oeste", -66, -2.5, -40, 0], ["avenida_este", 66, 2.5, 40, 0], ["ronda_no", -52, -57, 0, 0],
			["ronda_ne", 58, -52, 0, 0], ["explanada_sur", 4, 92, 0, 72], ["puesto_pan", 24.5, 18.0, 0, 0], ["puesto_libros", -24.0, 23.0, 0, 0], ["fuente_mercado", 47.5, 39.0, 45, 43], ["calle_orden", -28, -58, 0, 0],
			["calle_liga", -62, 30, 0, 0], ["ronda_este", 68, 27, 0, 0], ["plaza_sur", 6, 36, 0, 0], ["avenida_norte_b", -3, -48, 0, -90], ["plaza_norte", -7, -28, 0, 0], ["plaza_este", 29, -8, 0, 0], ["mercado_fuente", 40.5, 46.5, 45, 43]]:
		spot(q[0], q[1], q[2], q[3], q[4])
	for q: Array in [["aurelio", "sede_orden_altar"], ["voss", "sede_orden_patio"], ["selene", "sede_circulo_mesa"], ["vera", "sede_liga_banco"],
			["olmo", "mercado_armas"], ["perpetua", "mercado_botica"], ["sabas", "mercado_joyas"], ["modesta", "mercado_telas"], ["dorotea", "taberna_agujas_barra"],
			["erudito", "biblioteca_mesa"], ["ines", "puerta_norte_guardia"], ["guardia_puerta_oeste", "puerta_oeste_guardia"], ["guardia_puerta_este", "puerta_este_guardia"],
			["novicio", "plaza_norte"], ["aprendiza", "ronda_ne"], ["operaria", "ascensor_pozo"], ["pregonero", "plaza_pozo"], ["vecina_agujas", "avenida_oeste"],
			["vecino_agujas", "avenida_este"], ["panadera", "puesto_pan"], ["librero", "puesto_libros"], ["aguatera", "fuente_mercado"], ["peregrino", "calle_orden"],
			["herrero_agujas", "calle_liga"], ["cartera", "ronda_este"], ["estudiante", "plaza_sur"], ["carretero", "avenida_norte_b"]]:
		var at := spots.get_node(NodePath(q[1])) as Node3D
		npc(p, q[0], at.position.x, at.position.z)
	return p
