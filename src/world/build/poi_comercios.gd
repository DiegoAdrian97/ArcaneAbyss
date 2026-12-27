class_name PoiComercios
extends PoiCiudad
## Calle de los Oficios and Calle de las Vidrieras: the houses of the east and west avenues have their ground floor open. Each is a shop you walk into, with its
## counter, shelves, goods and somebody behind (models tienda_a/b/c, tools/arte/ciudad.py).

## Shop -> [side of the avenue (-1 north, 1 south; the west one, -2 and 2), house from the plaza, who, name, cloth, trade].
const SHOPS := {
	"despensa": [-1, 0, "casilda", "La Despensa", "7a3b2e", "potions"],
	"armas": [-1, 1, "baltasar", "Filo y Contrafilo", "3b4a63", "blades"],
	"corazas": [-1, 2, "medina", "Corazas Medina", "4a4f57", "plate"],
	"mejoras": [-1, 3, "anselmo", "El Yunque Paciente", "6b3a1e", "forge"],
	"cueros": [0, [70, -36], "leandro", "Piel y Cuerda", "5b4a2b", "leather"],
	"banco": [1, 0, "prudencio", "Caja de la Liga", "7a5c34", "bank"],
	"tunicas": [1, 1, "eulalia", "La Aguja Fina", "5a2f6b", "robes"],
	"encantos": [1, 2, "isaura", "Runa Doble", "3a2f7a", "runes"],
	"barberia": [1, 3, "narciso", "Lo de Narciso, barbero", "8a2f35", "barber"],
	"establo": [0, [84, 24], "herminia", "Las Riendas", "4c5a2c", "stable"],
	"joyeria": [-2, 0, "ramona", "La Lágrima", "5a7a8a", "jewels"],
	"arqueria": [-2, 1, "aldo", "Tejo y Tendón", "4a5a2a", "bows"],
	"varitas": [-2, 2, "celeste", "Rama y Chispa", "6a3f8a", "wands"],
	"antiguedades": [-2, 3, "gregorio", "Polvo de Ayer", "6a5228", "relics"],
	"panaderia": [2, 0, "benita", "La Miga", "b07a3a", "bakery"],
	"libreria": [2, 1, "ulises", "El Meridiano", "33415f", "books"],
	"herboristeria": [2, 2, "malva", "Raíz y Flor", "3f6a3a", "herbs"],
	"posada": [2, 3, "consuelo", "El Último Escalón", "7a2f2a", "inn"],
	# In the lanes: 0 and the point they are nearest to.
	"veleria": [0, [26, -66], "clemencia", "Cera y Mecha", "a8842f", "candles"],
	"juguetes": [0, [66, -28], "timoteo", "El Trompo", "3a6f8a", "toys"],
	"flores": [0, [-30, -52], "azucena", "Flor de un Día", "8a4a6b", "flowers"],
	"alfareria": [0, [-62, -28], "zulma", "Barro Cocido", "7a4a2f", "pottery"],
	"bodega": [0, [-62, 26], "rogelia", "La Cuerda Larga", "5a1f2a", "inn"],
	"pescaderia": [0, [58, 24], "nemesio", "La Escama", "2f5f6f", "fish"],
	"carniceria": [0, [36, 70], "ambrosio", "El Gancho", "7a2424", "meat"],
}
## House model -> [width, where its door is]. Inside: floor from z = -2.2 (street) to 4.15 (back wall), 4 m high.
const HOUSES := {"a": [8.0, 2.0], "b": [9.0, 0.0], "c": [10.0, -3.33]}
const FRONT := 7.0 ## metres from the axis of the avenue to the house fronts
const TOP := 1.03 ## counter top
const COUNTER := 1.95 ## z of the counter
const BACK := 3.93 ## z of the shelves on the back wall

var _life: Array[Array] = [] ## points for the townsfolk: [name, x, z, yaw]
var _shop_of: Dictionary = {} ## index in info.buildings -> shop


## The houses of both avenues, by side and distance to the plaza.
func _rows() -> Dictionary:
	var rows := {-1: [], 1: [], -2: [], 2: []}
	for i in (info["buildings"] as Array).size():
		var b: Array = info["buildings"][i]
		if String(b[0]).begins_with("edificio") and absf(b[1]) > 38.0 and absf(b[1]) < 96.0 and absf(absf(b[2]) - 12.0) < 1.6:
			(rows[int(signf(b[2])) * (1 if float(b[1]) > 0.0 else 2)] as Array).append(i)
	for side: int in rows:
		(rows[side] as Array).sort_custom(func(x: int, y: int) -> bool: return absf(info["buildings"][x][1]) < absf(info["buildings"][y][1]))
	return rows


## Houses with a shop are raised by `comercios`, not with the rest.
func _taken(i: int) -> bool:
	if _shop_of.is_empty():
		var rows := _rows()
		for id: String in SHOPS:
			if int(SHOPS[id][0]) != 0:
				_shop_of[rows[SHOPS[id][0]][SHOPS[id][1]]] = id
		for id: String in SHOPS:
			if int(SHOPS[id][0]) == 0:
				_shop_of[_nearest_house(Vector2(SHOPS[id][1][0], SHOPS[id][1][1]))] = id
	return _shop_of.has(i)


## The nearest house whose ground floor can be a shop (models a, b and c), off the avenues.
func _nearest_house(to: Vector2) -> int:
	var best := -1
	var least := INF
	for i in (info["buildings"] as Array).size():
		var b: Array = info["buildings"][i]
		var d := to.distance_to(Vector2(b[1], b[2]))
		if String(b[0]) in ["edificio_a", "edificio_b", "edificio_c"] and d < least and not _shop_of.has(i) and absf(absf(b[2]) - 12.0) > 1.6 and absf(absf(b[1]) - 12.0) > 1.6:
			best = i
			least = d
	return best


func comercios() -> Node3D:
	var p := _poi("ComerciosAgujas", 66.0, 0.0)
	_taken(0)
	for i: int in _shop_of:
		_shop(p, _shop_of[i], info["buildings"][i])
	# Lamps between house and house, never in front of a door.
	var rows := _rows()
	for side: int in rows:
		for i in (rows[side] as Array).size() - 1:
			var x: float = (float(info["buildings"][rows[side][i]][1]) + float(info["buildings"][rows[side][i + 1]][1])) * 0.5
			_lamp(p, x, signf(side) * 5.9, (i + (1 if side > 0 else 0)) % 2 == 0)
	kit.trigger(p, "calle_oficios", 67.0, 0.0, Vector3(58, 10, 13), "Calle de los Oficios")
	kit.trigger(p, "calle_vidrieras", -67.0, 0.0, Vector3(58, 10, 13), "Calle de las Vidrieras")
	for zone: String in ["Zona_calle_oficios", "Zona_calle_vidrieras"]:
		(p.get_node(zone) as TriggerZone).ambience = [&"ciudad", &"taberna"] as Array[StringName]
	return p


## The people of the city: where they stroll, stop to talk and shop (CityLife brings them in at run time). After `comercios`.
func vida() -> Node3D:
	const STROLLS := [[27, 0], [19, 19], [0, 27], [-19, 19], [-31, 0], [-19, -19], [0, -27], [19, -19],
		[44, 2.5], [70, -2.5], [84, 2.5], [-44, -2.5], [-70, 2.5], [-84, -2.5], [2.5, -44], [-2.5, -66], [2.5, -84], [2.5, 44], [40, 46], [46, 53], [52, 44]]
	const LANES := 22 ## strolls out in the quarters, at the doorsteps of houses far from each other
	const TALKS := [[22, 13], [-23, 11], [-9, -25], [42, 50], [63, 3.6], [-52, -3.2], [3.5, 60]]
	var p := _poi("VidaAgujas", 0.0, 0.0)
	p.set_script(load("res://src/world/npc/city_life.gd"))
	for i in STROLLS.size():
		kit.add(p, Marker3D.new(), STROLLS[i][0], STROLLS[i][1], 0.0, 0.05, "paseo_%d" % i)
	var used: Array[Vector2] = []
	var houses: Array = info["buildings"]
	for i in houses.size():
		var b: Array = houses[(i * 37) % houses.size()]
		if used.size() >= LANES or not String(b[0]).begins_with("edificio") or absf(b[2]) < 18.0:
			continue
		var out := Basis(Vector3.UP, float(b[3])) * Vector3(0, 0, -6.6)
		var at := Vector2(float(b[1]) + out.x, float(b[2]) + out.z)
		if _open(at.x, at.y, 1.0) and used.all(func(q: Vector2) -> bool: return q.distance_to(at) > 17.0):
			kit.add(p, Marker3D.new(), at.x, at.y, 0.0, 0.05, "paseo_%d" % (STROLLS.size() + used.size()))
			used.append(at)
	for i in TALKS.size():
		kit.add(p, Marker3D.new(), TALKS[i][0], TALKS[i][1], 0.0, 0.05, "corrillo_%d" % i)
	for l in _life:
		kit.add(p, Marker3D.new(), l[1], l[2], l[3], 0.08, l[0])
	return p


func _shop(p: Node3D, id: String, b: Array) -> void:
	var s: Array = SHOPS[id]
	var kind := String(b[0]).right(1)
	var w: float = HOUSES[kind][0]
	var door: float = HOUSES[kind][1]
	var x: float = b[1]
	var z: float = b[2]
	var house := kit.piece(p, ["tienda_" + kind], x, z, b[3])
	house.name = "Local_" + id
	house.set_meta(&"techo", quarter(x, z))
	var size: Vector3 = BODY["edificio_" + kind]
	kit.occluder(p, Vector3(size.x, size.y - 4.4, size.z), x, z, b[3], 4.2) # only the upper floors hide what is behind
	clear(x, z, maxf(size.x, size.z) * 0.72)
	var root := Node3D.new()
	kit.add(p, root, x, z, b[3], 0.06, "Tienda_" + id)
	root.position.y = house.position.y + 0.06
	_fit_out(root, w, door, s[4])
	_sign(root, s[3], w, door)
	_trade(root, s[5], w)
	var turn := Basis(Vector3.UP, float(b[3]))
	for l: Array in [[Vector3(0, 0, 0.4), 2.7, 3.6, 9.0], [Vector3(0, 0, 3.0), 2.9, 1.8, 5.5]]:
		var at: Vector3 = turn * (l[0] as Vector3)
		kit.light(p, Color(1.0, 0.76, 0.48), l[2], l[3], x + at.x, z + at.z, l[1])
	var stand := turn * Vector3(0, 0, 2.85)
	var ahead := turn * Vector3(0, 0, -6.0)
	spot("tienda_" + id, x + stand.x, z + stand.z, x + ahead.x, z + ahead.z)
	npc(p, s[2], x + stand.x, z + stand.z)
	var buyer := turn * Vector3(1.1 if door == 0.0 else clampf(door * 0.6, -1.3, 1.3), 0, 1.0)
	var step := turn * Vector3(door, 0, -6.2)
	_life.append(["cliente_" + id, x + buyer.x, z + buyer.z, float(b[3]) + PI])
	_life.append(["puerta_" + id, x + step.x, z + step.z, 0.0])
	kit.trigger(p, "tienda_" + id, x, z, Vector3(w - 1.0, 5, 6.0), s[3])


## What every shop has: counter, shelves on the back wall, rug and hanging lamps.
func _fit_out(root: Node3D, w: float, door: float, hex: String) -> void:
	var long := w - 3.0
	root.add_child(kit.block(Vector3(long - 0.3, 0.94, 0.62), "madera_viga", Vector3(0, 0, COUNTER)), true)
	root.add_child(kit.box(Vector3(long, 0.09, 0.84), "madera_tabla", Vector3(0, 0.94, COUNTER)), true)
	for i in int(long / 0.9): # panelled front
		root.add_child(kit.box(Vector3(0.7, 0.66, 0.05), "madera_tabla", Vector3(-long * 0.5 + 0.55 + i * 0.9, 0.14, COUNTER - 0.33)), true)
	for y: float in [0.62, 1.2, 1.78, 2.36]:
		root.add_child(kit.box(Vector3(w - 1.4, 0.05, 0.4), "madera_tabla", Vector3(0, y, BACK)), true)
	for i in 4:
		root.add_child(kit.box(Vector3(0.07, 2.5, 0.42), "madera_viga", Vector3(lerpf(-(w - 1.4) * 0.5, (w - 1.4) * 0.5, i / 3.0), 0, BACK)), true)
	root.add_child(kit.solid(Vector3(w - 1.4, 2.4, 0.42), Vector3(0, 0, BACK)), true)
	var rug := kit.box(Vector3(2.6, 0.02, 1.9), "tela", Vector3(door * 0.6, 0.0, -0.5))
	rug.material_override = _cloth(Color(hex).darkened(0.45).to_html(false))
	root.add_child(rug, true)
	for k in 2: # a border and a lozenge field, so it reads as a woven rug
		var inner := kit.box(Vector3(2.36 - k * 0.24, 0.022 + k * 0.002, 1.66 - k * 0.24), "tela", Vector3(door * 0.6, 0.0, -0.5))
		inner.material_override = _cloth("c8a464" if k == 0 else hex)
		root.add_child(inner, true)
	for sx: float in [-w * 0.25, w * 0.25]:
		root.add_child(kit.box(Vector3(0.03, 0.75, 0.03), "hierro", Vector3(sx, 3.05, 0.4)), true)
		root.add_child(kit.cylinder(0.16, 0.12, 0.3, "vidrio_luz", Vector3(sx, 2.75, 0.4), 8), true)
		root.add_child(kit.cylinder(0.2, 0.2, 0.05, "bronce", Vector3(sx, 3.05, 0.4), 8), true)


func _cloth(hex: String) -> StandardMaterial3D:
	var m := kit.material("tela").duplicate() as StandardMaterial3D
	m.albedo_color = Color(hex).lightened(0.25)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.resource_name = "toldo_" + hex
	return m


## The name on the front, over the arcade, and a hanging board by the door that reads from both ends of the avenue.
func _sign(root: Node3D, title: String, w: float, door: float) -> void:
	root.add_child(kit.box(Vector3(minf(w - 1.6, 5.2), 0.58, 0.1), "madera_viga", Vector3(0, 3.7, -4.88)), true)
	root.add_child(_letters(title, Vector3(0, 3.99, -4.95), PI, 0.0046, 34.0))
	var side := door + (1.75 if door <= 0.0 else -1.75)
	root.add_child(kit.box(Vector3(0.07, 0.07, 1.45), "hierro", Vector3(side, 3.42, -5.2)), true)
	root.add_child(kit.box(Vector3(0.08, 0.72, 1.05), "madera_tabla", Vector3(side, 2.62, -5.4)), true)
	for k: float in [-1.0, 1.0]:
		root.add_child(_letters(title.replace(" y ", "\ny ").replace(" de ", "\nde ").replace(", ", ",\n").replace("Yunque ", "Yunque\n"), Vector3(side + k * 0.05, 2.98, -5.4), k * PI * 0.5, 0.0023, 34.0))


func _letters(text: String, at: Vector3, yaw: float, pixel: float, seen: float) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = 72
	l.pixel_size = pixel
	l.modulate = Color(0.96, 0.84, 0.58)
	l.outline_size = 10
	l.position = at
	l.rotation.y = yaw
	l.double_sided = false
	l.visibility_range_end = seen
	return l


## `look`: cloth of a piece of clothing (material) or colour of a flask.
func _ware(root: Node3D, path: String, at: Vector3, turn := Vector3.ZERO, scale := 1.0, look := "") -> void:
	if ResourceLoader.exists("res://assets/models/env/botin/%s.glb" % path):
		var w := Ware.new()
		w.item = path
		if path == "frasco":
			w.color = Color(look if look != "" else "c23a2a")
		elif look != "":
			w.cloth = look
		w.transform = Transform3D(Basis.from_euler(turn).scaled(Vector3.ONE * scale), at)
		w.name = path
		root.add_child(w, true)
		return
	for dir: String in ["", "res://assets/models/armas/", "res://assets/models/env/aldea/", "res://assets/models/env/cripta/"]:
		var file := dir + path + ".glb"
		if ResourceLoader.exists(file):
			var n := (load(file) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D
			n.position = at
			n.rotation = turn
			n.scale = Vector3.ONE * scale
			n.name = path.get_file()
			root.add_child(n, true)
			return
	kit.missing[path] = true


## The goods of each trade: counter, shelves behind it and what stands along the side walls.
func _trade(root: Node3D, kind: String, w: float) -> void:
	var wall := w * 0.5 - 0.62 ## x of what leans on the side walls
	match kind:
		"potions":
			_row(root, ["frasco"], 7, TOP, COUNTER, w - 4.4, 1.3, ["c23a2a", "2f5fd0", "3f9a4a", "b88a2a", "7a3ab0"])
			for y: float in [1.25, 1.83, 2.41]:
				_row(root, ["frasco"], 12, y, BACK, w - 2.0, 1.15, ["c23a2a", "2f5fd0", "c23a2a", "3f9a4a", "2f5fd0", "7a3ab0", "b88a2a"])
			_row(root, ["caja", "bolsa", "olla"], 5, 0.67, BACK, w - 2.4, 0.4)
			for i in 2:
				_bookcase(root, Vector3(-wall - 0.12, 0, -1.35 + i * 1.3), -1.0, i + 3, true)
			_still(root, Vector3(wall - 0.05, 0, -0.95))
			_ware(root, "barril", Vector3(wall, 0, 0.35), Vector3(0, 0.4, 0), 0.8)
			_ware(root, "costal", Vector3(wall, 0, 1.05), Vector3(0, 1.0, 0), 0.7)
			_herbs(root, w)
		"blades":
			_row(root, ["espada_hierro", "espada_runica", "varita_cristal", "espada_oxidada"], 4, TOP + 0.05, COUNTER, w - 4.6, 0.8, [], Vector3(PI * 0.5, 0, -PI * 0.5 + 0.3))
			_rack(root, ["espada_hierro", "espada_runica", "espada_oxidada", "espada_ceniza", "espada_hierro", "espada_runica"], w)
			_row(root, ["escudo_madera", "escudo_hierro", "escudo_runico"], 4, 1.55, BACK - 0.24, w - 2.8, 0.9, [], Vector3(0, 0, 0))
			_lean(root, ["baston_aprendiz", "baston_glacial", "baston_aprendiz"], -wall - 0.2, 1.0)
			_lean(root, ["arco_caza", "arco_tejo", "arco_caza"], wall + 0.2, 1.3)
			for sx: float in [-1.0, 1.0]:
				_trophy(root, sx, w, -1.3, "escudo_hierro" if sx < 0.0 else "escudo_madera", ["espada_hierro", "espada_runica"])
				_trophy(root, sx, w, 0.4, "escudo_runico" if sx < 0.0 else "escudo_hierro", ["espada_ceniza", "espada_hierro"])
			_dummy(root, Vector3(-wall + 0.75, 0, -1.75), 2.4, Mannequin.common("cuero", 4))
		"plate":
			_row(root, ["cabeza", "torso", "manos", "botas"], 4, TOP, COUNTER, w - 4.4, 1.6, ["hierro"], Vector3(0, 0.0, 0))
			_row(root, ["cabeza", "manos", "cabeza", "botas"], 6, 1.25, BACK, w - 2.2, 1.35, ["hierro"])
			_row(root, ["torso", "piernas", "botas"], 5, 1.83, BACK, w - 2.2, 1.3, ["hierro"])
			_row(root, ["escudo_hierro", "escudo_runico"], 3, 2.75, BACK, w - 3.0, 0.9)
			for i in 4: # full suits, plain to rich
				var sx := -1.0 if i < 2 else 1.0
				_dummy(root, Vector3(sx * wall, 0, -1.25 + (i % 2) * 1.55), sx,
					[Mannequin.common("placas", 0), Mannequin.common("placas", 4), Mannequin.collection("rey_quieto"), Mannequin.collection("carnicero")][i])
				_trophy(root, sx, w, -0.48 if i % 2 == 0 else 1.1, "escudo_hierro" if i % 2 == 0 else "escudo_runico", [])
		"forge":
			_ware(root, "yunque", Vector3(-wall + 0.5, 0, 0.1), Vector3(0, 0.5, 0))
			root.add_child(kit.solid(Vector3(0.8, 0.9, 1.0), Vector3(-wall + 0.5, 0, 0.1)), true)
			_ware(root, "forja", Vector3(wall - 0.35, 0, -0.4), Vector3(0, -PI * 0.5, 0), 0.62)
			root.add_child(kit.solid(Vector3(1.5, 1.6, 1.7), Vector3(wall - 0.35, 0, -0.4)), true)
			_ware(root, "herramientas", Vector3(-wall, 0, -1.6), Vector3(0, PI * 0.5, 0), 0.85)
			_dummy(root, Vector3(-wall + 0.1, 0, 1.15), -1.0, Mannequin.collection("yunque_martillo"))
			_trophy(root, -1.0, w, -0.4, "escudo_hierro", ["espada_hierro", "espada_oxidada"])
			_trophy(root, 1.0, w, 0.9, "escudo_runico", ["espada_hierro", "espada_runica"])
			_row(root, ["caja_herramientas", "torso", "cabeza"], 3, TOP, COUNTER, w - 4.8, 1.4, ["hierro"])
			_row(root, ["mineral", "caja_herramientas", "mineral", "engranaje"], 6, 1.25, BACK, w - 2.2, 1.2)
			_row(root, ["cabeza", "manos", "botas"], 6, 1.83, BACK, w - 2.2, 1.3, ["hierro"])
			_row(root, ["barril", "caja"], 4, 0.0, BACK - 0.02, w - 2.6, 0.55)
		"leather":
			_row(root, ["botas", "manos", "bolsa", "cabeza"], 4, TOP, COUNTER, w - 4.4, 1.5, ["cuero"])
			_row(root, ["botas", "manos", "cabeza"], 7, 1.25, BACK, w - 2.2, 1.35, ["cuero"])
			_row(root, ["torso", "bolsa", "piernas"], 6, 1.83, BACK, w - 2.2, 1.3, ["cuero"])
			_lean(root, ["arco_caza", "arco_tejo", "arco_espectral", "arco_caza"], wall + 0.2, 1.3)
			for i in 2:
				_dummy(root, Vector3(-wall, 0, -1.2 + i * 1.5), -1.0, Mannequin.common("cuero", [0, 4][i]))
			_hides(root, w)
		"robes":
			_row(root, ["libro", "cabeza", "orbe", "libro"], 4, TOP, COUNTER, w - 4.4, 1.3, ["tela"])
			for y: float in [0.67, 1.25, 1.83, 2.41]:
				_bolts(root, y, w)
			_lean(root, ["baston_glacial", "baston_aprendiz", "baston_ceniza", "baston_vacio"], wall + 0.2, 1.05)
			for i in 2:
				_dummy(root, Vector3(-wall, 0, -1.2 + i * 1.5), -1.0, [Mannequin.common("tunica", 4), Mannequin.collection("ceniza_viva")][i])
			_dummy(root, Vector3(wall - 0.7, 0, -1.8), 2.0, Mannequin.collection("lago_quieto"))
		"runes":
			_row(root, ["fragmento_runa", "anillo", "orbe", "amuleto", "esencia"], 5, TOP + 0.05, COUNTER, w - 4.4, 1.5)
			_row(root, ["esencia", "fragmento_runa"], 7, 1.27, BACK, w - 2.2, 1.4)
			_row(root, ["libro", "rollo", "sello"], 8, 1.83, BACK, w - 2.2, 1.3)
			_row(root, ["velas"], 4, 2.41, BACK, w - 2.6, 0.6)
			_ware(root, "mesa_encantamiento", Vector3(wall - 0.3, 0, -0.6), Vector3(0, -PI * 0.5, 0), 0.8)
			root.add_child(kit.solid(Vector3(1.2, 1.0, 1.9), Vector3(wall - 0.3, 0, -0.6)), true)
			for i in 2:
				_bookcase(root, Vector3(-wall - 0.12, 0, -1.35 + i * 1.3), -1.0, i + 11, true)
			_ware(root, "candelabro", Vector3(-wall, 0, 1.05), Vector3.ZERO, 0.9)
			_ware(root, "circulo_piedra", Vector3(0, -0.02, -0.5), Vector3.ZERO, 0.35)
		"bank":
			_row(root, ["monedas", "libro", "bolsa_oro", "sello"], 4, TOP, COUNTER, w - 4.4, 1.35)
			for i in 9: # the bars between you and the money
				root.add_child(kit.box(Vector3(0.05, 1.5, 0.05), "bronce", Vector3(-(w - 3.4) * 0.5 + i * (w - 3.4) / 8.0, TOP, COUNTER + 0.3)), true)
			root.add_child(kit.box(Vector3(w - 3.2, 0.09, 0.12), "bronce", Vector3(0, TOP + 1.5, COUNTER + 0.3)), true)
			_row(root, ["baul"], 3, 0.0, BACK - 0.05, w - 2.8, 0.62, [], Vector3(0, 0, 0))
			_row(root, ["bolsa_oro", "caja", "bolsa_oro"], 6, 1.25, BACK, w - 2.2, 0.9)
			_row(root, ["libro", "rollo"], 9, 1.83, BACK, w - 2.2, 1.3)
			for i in 2:
				_ware(root, "baul", Vector3(-wall, 0, -1.3 + i * 1.4), Vector3(0, -PI * 0.5, 0), 0.95)
				_ware(root, "silla", Vector3(wall, 0, -1.55 + i * 0.95), Vector3(0, PI * 0.5, 0))
			_bookcase(root, Vector3(wall + 0.12, 0, 0.45), 1.0, 21, false)
		"barber":
			_row(root, ["frasco", "frasco", "caja_herramientas", "frasco"], 5, TOP, COUNTER, w - 4.8, 1.1, ["d8c8a0", "6a4a2a", "4a7a9a"])
			for y: float in [1.25, 1.83]:
				_row(root, ["frasco"], 10, y, BACK, w - 2.2, 1.1, ["d8c8a0", "6a4a2a", "3a2a1a", "4a7a9a", "a8502a"])
			for i in 2: # chair and mirror
				var z := -1.3 + i * 1.7
				_ware(root, "silla", Vector3(-wall + 0.55, 0, z), Vector3(0, PI * 0.5, 0), 1.05)
				root.add_child(kit.box(Vector3(0.05, 1.25, 0.85), "madera_viga", Vector3(-wall - 0.24, 1.0, z)), true)
				root.add_child(kit.box(Vector3(0.05, 1.1, 0.7), "hierro", Vector3(-wall - 0.21, 1.07, z)), true)
			_ware(root, "olla", Vector3(wall, 0, -0.8), Vector3.ZERO, 0.8)
			_ware(root, "barril", Vector3(wall, 0, 0.3), Vector3.ZERO, 0.8)
			for k in 7: # the striped pole by the door
				var ring := kit.cylinder(0.09, 0.09, 0.2, "tela", Vector3(1.75, 1.0 + k * 0.2, -4.75), 10)
				ring.material_override = _cloth("b8323a" if k % 2 == 0 else "d8d4c8")
				root.add_child(ring, true)
		"jewels":
			_row(root, ["anillo", "amuleto", "anillo", "orbe", "amuleto", "anillo"], 6, TOP + 0.05, COUNTER, w - 4.4, 1.5)
			for i in 2: # glass cases down the middle of the side walls
				for side: float in [-1.0, 1.0]:
					var z := -1.2 + i * 1.5
					root.add_child(kit.block(Vector3(0.62, 0.86, 1.1), "madera_viga", Vector3(side * wall, 0, z)), true)
					root.add_child(kit.box(Vector3(0.6, 0.04, 1.06), "tela", Vector3(side * wall, 0.86, z)), true)
					for q: Vector2 in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]: # the frame; the glass is that clean
						root.add_child(kit.box(Vector3(0.03, 0.36, 0.03), "bronce", Vector3(side * wall + q.x * 0.29, 0.9, z + q.y * 0.53)), true)
						root.add_child(kit.box(Vector3(0.03, 0.03, 1.09) if q.y > 0.0 else Vector3(0.61, 0.03, 0.03), "bronce", Vector3(side * wall + (q.x * 0.29 if q.y > 0.0 else 0.0), 1.24, z + (0.0 if q.y > 0.0 else q.x * 0.53))), true)
					for k in 4:
						_ware(root, ["anillo", "amuleto"][(k + i) % 2], Vector3(side * wall, 0.92, z - 0.38 + k * 0.25), Vector3(0, side * 1.2, 0), 1.2)
			_row(root, ["amuleto", "esencia", "anillo", "mineral"], 9, 1.27, BACK, w - 2.2, 1.3)
			_row(root, ["esencia", "amuleto"], 7, 1.83, BACK, w - 2.2, 1.35)
			_row(root, ["caja", "baul", "caja"], 5, 0.67, BACK, w - 2.4, 0.4)
			_ware(root, "candelabro", Vector3(-wall, 0, 1.35), Vector3.ZERO, 0.9)
		"bows":
			_row(root, ["arco_caza", "arco_tejo", "arco_espectral"], 3, TOP + 0.04, COUNTER, w - 5.0, 0.8, [], Vector3(PI * 0.5, 0, -PI * 0.5 + 0.2))
			_lean(root, ["arco_caza", "arco_tejo", "arco_espectral", "arco_tejo"], wall + 0.2, 1.3)
			_lean(root, ["arco_tejo", "arco_caza", "arco_caza", "arco_espectral"], -wall - 0.2, 1.3)
			for y: float in [0.67, 1.25, 1.83]:
				_row(root, ["flecha", "flecha", "bolsa", "flecha", "flecha", "manos"], 11, y, BACK, w - 2.2, 1.0, ["cuero"], Vector3(PI * 0.5, 0, PI * 0.5))
			_target(root, Vector3(wall - 0.2, 0, -1.75), -2.2)
			_target(root, Vector3(-wall + 0.2, 0, -1.75), 2.2)
			_dummy(root, Vector3(-wall, 0, 1.2), -1.0, Mannequin.common("cuero", 4))
			for i in 2: # quivers on the floor, full of arrows
				var tub := kit.cylinder(0.2, 0.24, 0.62, "cuero", Vector3(wall - 0.1, 0, 0.65 + i * 0.6), 10)
				root.add_child(tub, true)
				for k in 7:
					var shaft := kit.box(Vector3(0.012, 0.75, 0.012), "madera_tabla", Vector3(wall - 0.1 + sin(k * 2.0) * 0.11, 0.25, 0.65 + i * 0.6 + cos(k * 2.0) * 0.11))
					shaft.rotation = Vector3(cos(k * 2.0) * 0.12, 0, -sin(k * 2.0) * 0.12)
					root.add_child(shaft, true)
		"wands":
			_row(root, ["varita_roble", "varita_cristal", "varita_tormenta", "varita_roble", "varita_cristal"], 5, TOP + 0.04, COUNTER, w - 4.4, 1.0, [], Vector3(PI * 0.5, 0, -PI * 0.5 + 0.3))
			for y: float in [1.25, 1.83, 2.41]: # hundreds of narrow boxes, each with its wand
				for i in 26:
					var tall := 0.09 + 0.05 * float((i * 7 + int(y * 10.0)) % 3)
					var slim := kit.box(Vector3(0.17, tall, 0.34), "tela", Vector3(lerpf(-(w - 2.2) * 0.5, (w - 2.2) * 0.5, i / 25.0), y, BACK))
					slim.material_override = _cloth(["4a2f6b", "6b2f3a", "2f4a6b", "3a4a2f", "7a6a3a"][(i * 3 + int(y * 7.0)) % 5])
					root.add_child(slim, true)
			_lean(root, ["baston_aprendiz", "baston_glacial", "baston_ceniza", "baston_vacio"], wall + 0.2, 1.05)
			_ware(root, "circulo_piedra", Vector3(0, -0.02, -0.5), Vector3.ZERO, 0.35)
			_bookcase(root, Vector3(-wall - 0.12, 0, -1.3), -1.0, 31, true)
			_ware(root, "mesa_encantamiento", Vector3(-wall + 0.3, 0, 0.3), Vector3(0, PI * 0.5, 0), 0.7)
			root.add_child(kit.solid(Vector3(1.0, 0.9, 1.5), Vector3(-wall + 0.3, 0, 0.3)), true)
			for i in 5: # sparks that never quite went out
				_ware(root, "esencia", Vector3(-1.6 + i * 0.8, 2.95 + (i % 2) * 0.2, 0.6), Vector3(0.3, i, 0.2), 0.9)
		"relics":
			_row(root, ["orbe", "engranaje", "libro", "amuleto"], 4, TOP, COUNTER, w - 4.6, 1.5)
			_row(root, ["calaveras", "olla", "frasco", "caja", "orbe"], 6, 1.25, BACK, w - 2.2, 0.55, ["b88a2a", "7a3ab0"])
			_row(root, ["cabeza", "libro", "rollo", "sello", "colmillo"], 8, 1.83, BACK, w - 2.2, 1.3, ["bronce"])
			_row(root, ["urna", "baul"], 5, 0.0, BACK - 0.02, w - 2.6, 0.55)
			_dummy(root, Vector3(-wall, 0, -1.4), -1.0, Mannequin.collection("rey_quieto"))
			_ware(root, "estatua_llorona", Vector3(wall - 0.1, 0, -1.4), Vector3(0, PI * 0.5 + PI, 0), 0.62)
			root.add_child(kit.solid(Vector3(0.7, 1.6, 0.7), Vector3(wall - 0.1, 0, -1.4)), true)
			_ware(root, "baul", Vector3(wall, 0, 0.3), Vector3(0, -PI * 0.5, 0), 0.95)
			_ware(root, "rueda", Vector3(-wall - 0.1, 0, 0.5), Vector3(0, 0.2, 0), 0.8)
			_trophy(root, -1.0, w, 0.3, "escudo_custodio", ["espada_abismo", "espada_ceniza"])
			_trophy(root, 1.0, w, 0.6, "escudo_runico", ["espada_runica", "espada_oxidada"])
			_ware(root, "candelabro", Vector3(-wall, 0, 1.25), Vector3.ZERO, 0.9)
		"bakery":
			_loaves(root, TOP, COUNTER, w - 4.4, 7)
			for y: float in [1.25, 1.83, 2.41]:
				_loaves(root, y, BACK, w - 2.0, 11)
			_row(root, ["costal"], 4, 0.0, BACK - 0.05, w - 3.0, 0.6)
			# The oven: a brick dome with its mouth lit.
			var oven := Node3D.new()
			oven.position = Vector3(-wall + 0.35, 0, -0.5)
			oven.add_child(kit.block(Vector3(1.5, 0.85, 1.9), "ladrillo_oscuro"), true)
			oven.add_child(kit.boulder(Vector3(1.5, 1.9, 1.9), "ladrillo_oscuro", 5, Vector3(0, 1.0, 0)), true)
			oven.add_child(kit.box(Vector3(0.1, 0.5, 0.75), "obsidiana", Vector3(0.7, 0.92, 0)), true)
			oven.add_child(kit.box(Vector3(0.1, 0.16, 0.55), "vidrio_luz", Vector3(0.72, 0.94, 0)), true)
			oven.add_child(kit.cylinder(0.24, 0.2, 1.7, "ladrillo_oscuro", Vector3(-0.2, 1.8, 0), 8), true)
			oven.name = "Horno"
			root.add_child(oven, true)
			_ware(root, "lena", Vector3(-wall + 0.1, 0, 1.1), Vector3(0, PI * 0.5, 0), 0.6)
			_ware(root, "mesa", Vector3(wall - 0.35, 0, -0.9), Vector3(0, PI * 0.5, 0), 0.85)
			root.add_child(kit.solid(Vector3(0.9, 0.8, 1.6), Vector3(wall - 0.35, 0, -0.9)), true)
			for i in 5:
				root.add_child(_loaf(i, Vector3(wall - 0.35, 0.78, -1.45 + i * 0.27)), true)
			_ware(root, "costal", Vector3(wall, 0, 0.55), Vector3(0, 0.6, 0), 0.75)
			_ware(root, "barril", Vector3(wall, 0, 1.2), Vector3.ZERO, 0.75)
		"books":
			for i in 3:
				_bookcase(root, Vector3(-wall - 0.12, 0, -1.55 + i * 1.3), -1.0, i + 41, false)
				if i < 2:
					_bookcase(root, Vector3(wall + 0.12, 0, -1.55 + i * 1.3), 1.0, i + 51, false)
			_row(root, ["libro", "rollo", "libro", "sello", "libro"], 5, TOP, COUNTER, w - 4.4, 1.35)
			for y: float in [0.67, 1.25, 1.83, 2.41]:
				_row(root, ["libro", "rollo", "libro", "libro"], 14, y, BACK, w - 2.0, 1.35)
			_globe(root, Vector3(wall - 0.2, 0, 1.15))
			# The big map of the land over the shelves.
			root.add_child(kit.box(Vector3(2.5, 1.0, 0.04), "madera_viga", Vector3(0, 2.86, BACK - 0.2)), true)
			var chart := MeshInstance3D.new()
			var sheet := QuadMesh.new()
			sheet.size = Vector2(2.3, 0.86)
			var ink := StandardMaterial3D.new()
			ink.resource_name = "mapa_mural"
			ink.albedo_texture = load("res://assets/regions/ciudad/mapa.png")
			ink.uv1_scale = Vector3(0.9, 0.336, 1.0)
			ink.uv1_offset = Vector3(0.05, 0.33, 0.0)
			ink.roughness = 0.95
			sheet.material = ink
			chart.mesh = sheet
			chart.position = Vector3(0, 3.36, BACK - 0.23)
			chart.rotation.y = PI
			chart.name = "MapaMural"
			root.add_child(chart, true)
			_ware(root, "silla", Vector3(0.9, 0, -1.4), Vector3(0, 0.8, 0))
			_ware(root, "velas", Vector3(1.2, TOP, COUNTER + 0.1), Vector3.ZERO, 0.6)
		"herbs":
			_herbs(root, w)
			for y: float in [1.25, 1.83]:
				_row(root, ["frasco"], 12, y, BACK, w - 2.0, 1.1, ["3f9a4a", "9ab04a", "b88a2a", "4a7a5a", "d8c8a0"])
			_row(root, ["bolsa", "olla", "costal"], 7, 0.67, BACK, w - 2.4, 0.45)
			_row(root, ["frasco", "bolsa", "libro", "frasco"], 5, TOP, COUNTER, w - 4.6, 1.2, ["3f9a4a", "9ab04a"])
			for i in 3: # planters with live plants
				_plant_box(root, Vector3(-wall - 0.02, 0, -1.4 + i * 1.05), i)
			_still(root, Vector3(wall - 0.05, 0, -0.95))
			_ware(root, "mesa_alquimia", Vector3(wall - 0.3, 0, 0.75), Vector3(0, -PI * 0.5, 0), 0.7)
			root.add_child(kit.solid(Vector3(0.9, 0.9, 1.2), Vector3(wall - 0.3, 0, 0.75)), true)
		"inn":
			_row(root, ["frasco", "frasco", "libro", "frasco", "bolsa"], 5, TOP, COUNTER, w - 4.4, 1.1, ["7a1c28", "b88a2a"])
			_row(root, ["frasco"], 12, 1.25, BACK, w - 2.0, 1.2, ["7a1c28", "5a2a1a", "b88a2a", "2f5a3a"])
			_row(root, ["frasco", "caja", "frasco"], 9, 1.83, BACK, w - 2.0, 0.9, ["7a1c28", "b88a2a"])
			_row(root, ["barril"], 4, 0.0, BACK - 0.05, w - 2.8, 0.62)
			for i in 2: # two tables laid for supper, away from the door
				var side := 1.0 if w == HOUSES["c"][0] else -1.0
				var x := side * (wall - 0.35)
				var z := -1.35 + i * 1.75
				_ware(root, "mesa", Vector3(x, 0, z), Vector3(0, PI * 0.5, 0), 0.72)
				root.add_child(kit.solid(Vector3(0.8, 0.7, 1.15), Vector3(x, 0, z)), true)
				_ware(root, "velas", Vector3(x, 0.66, z), Vector3.ZERO, 0.5)
				root.add_child(_loaf(i + 1, Vector3(x + side * 0.1, 0.66, z - 0.33)), true)
				_ware(root, "silla", Vector3(x - side * 0.72, 0, z), Vector3(0, side * PI * 0.5, 0), 0.92)
			for i in 6: # the keys of the rooms, on their hooks
				root.add_child(kit.box(Vector3(0.05, 0.16, 0.02), "bronce", Vector3(-1.0 + i * 0.4, 2.55, BACK - 0.24)), true)
				root.add_child(kit.cylinder(0.045, 0.045, 0.02, "bronce", Vector3(-1.0 + i * 0.4, 2.72, BACK - 0.24), 10), true)
			root.add_child(kit.box(Vector3(2.7, 0.08, 0.06), "madera_viga", Vector3(0, 2.78, BACK - 0.22)), true)
		"candles":
			for y: float in [0.67, 1.25, 1.83, 2.41]:
				_row(root, ["velas"], 8, y, BACK, w - 2.2, 0.55)
			_row(root, ["velas", "candelabro", "velas"], 3, TOP, COUNTER, w - 4.8, 0.55)
			for i in 3: # bundles hanging to dry
				for k in 6:
					root.add_child(kit.cylinder(0.022, 0.03, 0.34, "cera", Vector3(-wall + 0.1 + k * 0.09, 2.3, -1.5 + i * 0.9), 6), true)
				root.add_child(kit.box(Vector3(0.62, 0.04, 0.04), "madera_viga", Vector3(-wall + 0.32, 2.64, -1.5 + i * 0.9)), true)
			for i in 2:
				_ware(root, "candelabro", Vector3(wall, 0, -1.3 + i * 1.5), Vector3.ZERO, 1.0)
			_ware(root, "olla", Vector3(-wall, 0, 1.1), Vector3.ZERO, 0.9)
		"toys":
			_row(root, ["rueda", "caja_herramientas", "orbe"], 4, TOP, COUNTER, w - 4.8, 0.35)
			for y: float in [0.67, 1.25, 1.83, 2.41]:
				for i in 9: # tops, balls and little houses
					var x := lerpf(-(w - 2.4) * 0.5, (w - 2.4) * 0.5, i / 8.0)
					var hue: String = ["b8323a", "2f5fa0", "c8a03a", "3f8a4a", "7a4aa0"][(i * 2 + int(y * 5.0)) % 5]
					var toy: MeshInstance3D
					match (i + int(y * 3.0)) % 3:
						0: toy = kit.cylinder(0.02, 0.13, 0.2, "tela", Vector3(x, y, BACK), 10)
						1: toy = kit.box(Vector3(0.2, 0.2, 0.2), "tela", Vector3(x, y, BACK))
						_: toy = kit.cylinder(0.1, 0.02, 0.16, "tela", Vector3(x, y, BACK), 10)
					toy.material_override = _cloth(hue)
					root.add_child(toy, true)
			for i in 2: # two rocking horses that mean well
				var horse := Node3D.new()
				horse.position = Vector3(-wall + 0.2, 0, -1.2 + i * 1.5)
				horse.add_child(kit.box(Vector3(0.24, 0.28, 0.7), "madera_tabla", Vector3(0, 0.42, 0)), true)
				horse.add_child(kit.box(Vector3(0.18, 0.42, 0.2), "madera_tabla", Vector3(0, 0.62, -0.36)), true)
				horse.add_child(kit.box(Vector3(0.16, 0.18, 0.34), "madera_tabla", Vector3(0, 0.94, -0.46)), true)
				for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
					horse.add_child(kit.box(Vector3(0.07, 0.4, 0.07), "madera_viga", Vector3(q.x * 0.09, 0.05, q.y * 0.25)), true)
				for side: float in [-1.0, 1.0]:
					horse.add_child(kit.box(Vector3(0.06, 0.07, 1.0), "madera_viga", Vector3(side * 0.12, 0.0, 0)), true)
				horse.rotation.y = PI * 0.5
				horse.name = "Caballito"
				root.add_child(horse, true)
			_ware(root, "carro", Vector3(wall - 0.2, 0, -0.9), Vector3(0, 0.5, 0), 0.4)
			_globe(root, Vector3(wall - 0.2, 0, 0.9))
		"flowers":
			_herbs(root, w)
			for i in 3:
				for side: float in [-1.0, 1.0]:
					_plant_box(root, Vector3(side * (wall + 0.02), 0, -1.4 + i * 1.05), i + int(side))
			for i in 5:
				_ware(root, "olla", Vector3(-1.6 + i * 0.8, TOP, COUNTER), Vector3(0, i, 0), 0.32)
			for y: float in [0.67, 1.25, 1.83]:
				_row(root, ["olla", "frasco", "bolsa"], 9, y, BACK, w - 2.2, 0.42, ["3f9a4a", "b06a9a"])
		"pottery":
			for y: float in [0.67, 1.25, 1.83, 2.41]:
				_row(root, ["urna", "olla", "olla", "urna", "olla"], 9, y, BACK, w - 2.2, 0.4)
			_row(root, ["urna", "olla", "urna"], 4, TOP, COUNTER, w - 4.8, 0.5)
			for i in 3:
				_ware(root, "urna", Vector3(-wall, 0, -1.5 + i * 0.95), Vector3(0, i, 0), [1.1, 0.85, 1.0][i])
			_ware(root, "mesa", Vector3(wall - 0.3, 0, -0.8), Vector3(0, PI * 0.5, 0), 0.7) # the wheel
			root.add_child(kit.solid(Vector3(0.8, 0.7, 1.1), Vector3(wall - 0.3, 0, -0.8)), true)
			root.add_child(kit.cylinder(0.3, 0.3, 0.06, "piedra_tallada", Vector3(wall - 0.3, 0.66, -0.8), 16), true)
			_ware(root, "olla", Vector3(wall - 0.3, 0.72, -0.8), Vector3.ZERO, 0.45)
			_ware(root, "barril", Vector3(wall, 0, 0.7), Vector3.ZERO, 0.8)
		"fish", "meat":
			for y: float in [0.67, 1.25]:
				_row(root, ["caja", "barril", "costal"], 6, y, BACK, w - 2.4, 0.4)
			_row(root, ["bolsa", "olla", "frasco"], 7, 1.83, BACK, w - 2.2, 0.8, ["d8c8a0"])
			for side: float in [-1.0, 1.0]: # a sloping slab on each side with the day's catch, or the joints on their hooks
				root.add_child(kit.block(Vector3(0.95, 0.8, 2.3), "piedra_tallada", Vector3(side * (wall - 0.1), 0, -0.6)), true)
				for i in 8:
					var at := Vector3(side * (wall - 0.1) + (0.2 if i % 2 == 0 else -0.2), 0.86, -1.55 + i * 0.27)
					var cut := kit.boulder(Vector3(0.46, 0.09, 0.16) if kind == "fish" else Vector3(0.34, 0.16, 0.24), "tela", 60 + i, at)
					cut.material_override = _cloth((["8fa6b0", "a8b4b4", "b0785a"] if kind == "fish" else ["8a2f2a", "a04a3a", "6b241f"])[i % 3])
					cut.rotation.y = i * 0.35
					root.add_child(cut, true)
			for i in 5:
				var x := lerpf(-w * 0.3, w * 0.3, i / 4.0)
				root.add_child(kit.box(Vector3(0.02, 0.5, 0.02), "hierro", Vector3(x, 3.1, 1.2)), true)
				var hung := kit.boulder(Vector3(0.14, 0.62, 0.26) if kind == "fish" else Vector3(0.3, 0.75, 0.34), "tela", 80 + i, Vector3(x, 2.55, 1.2))
				hung.material_override = _cloth((["8fa6b0", "a8b4b4"] if kind == "fish" else ["8a2f2a", "a85a4a"])[i % 2])
				root.add_child(hung, true)
			_row(root, ["bolsa", "olla", "bolsa"], 3, TOP, COUNTER, w - 5.0, 0.8)
		"stable":
			_row(root, ["bolsa", "olla", "costal"], 3, TOP, COUNTER, w - 5.0, 0.6)
			_row(root, ["bolsa", "caja", "costal"], 6, 1.25, BACK, w - 2.2, 0.5)
			_row(root, ["troncos", "bolsa"], 5, 1.83, BACK, w - 2.4, 0.9)
			for i in 3:
				_ware(root, "heno", Vector3(-wall + 0.1, 0, -1.3 + i * 1.0), Vector3(0, i * 0.7, 0), 0.75)
				_ware(root, ["rueda", "costal", "barril"][i], Vector3(wall + 0.1, 0, -0.6 + i * 0.8), Vector3(0, PI * 0.5, 0), 0.85)


## A loaf: round, long or a ring, scored on top.
func _loaf(i: int, at: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = "Pan"
	n.position = at
	n.rotation.y = i * 0.9
	var size: Vector3 = [Vector3(0.3, 0.16, 0.24), Vector3(0.15, 0.12, 0.42), Vector3(0.22, 0.14, 0.22)][i % 3]
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 14
	ball.rings = 7
	var crust := MeshInstance3D.new()
	crust.mesh = ball
	crust.scale = size
	crust.position.y = size.y * 0.42
	crust.material_override = _cloth(["5e3208", "6e3c0c", "4c2806"][i % 3])
	n.add_child(crust, true)
	for k in 3:
		var cut := kit.box(Vector3(size.x * 0.5, 0.012, 0.018), "tela", Vector3(0, size.y * 0.84, (k - 1) * size.z * 0.22))
		cut.material_override = _cloth("9a7440")
		cut.rotation.y = 0.5
		n.add_child(cut, true)
	return n


func _loaves(root: Node3D, y: float, z: float, span: float, count: int) -> void:
	for i in count:
		root.add_child(_loaf(i * 5 + int(y * 10.0), Vector3(lerpf(-span * 0.5, span * 0.5, i / float(count - 1)), y, z)), true)


## Straw target on a stand, with an arrow where it counts and two where it does not.
func _target(root: Node3D, at: Vector3, yaw: float) -> void:
	var t := Node3D.new()
	t.position = at
	t.rotation.y = yaw
	t.name = "Diana"
	for s: float in [-0.35, 0.35]:
		var leg := kit.box(Vector3(0.07, 1.7, 0.07), "madera_viga", Vector3(s, 0, 0.12))
		leg.rotation.x = 0.12
		t.add_child(leg, true)
	for k in 4:
		var ring := kit.cylinder(0.52 - k * 0.13, 0.52 - k * 0.13, 0.12 + k * 0.012, "paja", Vector3(0, 0, 0), 22)
		ring.material_override = _cloth(["b89a5a", "a03028", "d8ccb0", "a03028"][k])
		var hold := Node3D.new()
		hold.position = Vector3(0, 1.15, 0.05)
		hold.rotation.x = -PI * 0.5
		hold.add_child(ring, true)
		t.add_child(hold, true)
	for q: Array in [[0.03, 1.17], [0.24, 1.3], [-0.3, 0.95]]:
		t.add_child(kit.box(Vector3(0.014, 0.014, 0.6), "madera_tabla", Vector3(q[0], q[1], -0.35)), true)
	t.add_child(kit.solid(Vector3(0.9, 1.6, 0.4)), true)
	root.add_child(t, true)


func _globe(root: Node3D, at: Vector3) -> void:
	root.add_child(kit.cylinder(0.26, 0.06, 0.55, "madera_viga", at, 10), true)
	var ball := kit.boulder(Vector3.ONE * 0.62, "tela", 2, at + Vector3(0, 0.95, 0))
	ball.material_override = _cloth("3a5a6a")
	root.add_child(ball, true)
	for i in 5:
		var a := i * 1.3
		var land := kit.boulder(Vector3(0.24, 0.2, 0.12), "tela", i, at + Vector3(cos(a) * 0.27, 0.95 + sin(i * 2.0) * 0.14, sin(a) * 0.27))
		land.material_override = _cloth("7a6a3a")
		root.add_child(land, true)
	root.add_child(kit.solid(Vector3(0.55, 1.2, 0.55), at), true)


## Trough with something growing in it.
func _plant_box(root: Node3D, at: Vector3, i: int) -> void:
	root.add_child(kit.block(Vector3(0.5, 0.55, 0.9), "madera_viga", at), true)
	root.add_child(kit.box(Vector3(0.44, 0.03, 0.84), "obsidiana", at + Vector3(0, 0.54, 0)), true)
	for k in 3:
		var file: String = "res://assets/models/nat/%s.glb" % [["hierba_medicinal", "lavanda", "helecho"], ["flor_a", "hierba_medicinal", "flor_b"], ["lavanda", "helecho", "flor_a"]][i % 3][k]
		var plant := (load(file) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D
		plant.position = at + Vector3(0, 0.55, -0.28 + k * 0.28)
		plant.rotation.y = k * 1.7 + i
		plant.scale = Vector3.ONE * 0.55
		plant.name = "Planta"
		root.add_child(plant, true)


## `count` things from `names`, evenly spread over `span` metres.
func _row(root: Node3D, names: Array, count: int, y: float, z: float, span: float, scale: float, looks: Array = [], turn := Vector3(0, 0.25, 0)) -> void:
	for i in count:
		var x := 0.0 if count == 1 else lerpf(-span * 0.5, span * 0.5, i / float(count - 1))
		_ware(root, names[i % names.size()], Vector3(x, y, z), turn + Vector3(0, 0 if turn.x != 0.0 else ((i * 7) % 5 - 2) * 0.12, 0), scale, looks[i % looks.size()] if not looks.is_empty() else "")


## Swords hanging point down along the front wall beam.
func _rack(root: Node3D, names: Array, w: float) -> void:
	root.add_child(kit.box(Vector3(w - 1.8, 0.09, 0.09), "madera_viga", Vector3(0, 2.62, BACK - 0.26)), true)
	for i in names.size():
		_ware(root, names[i], Vector3(lerpf(-(w - 2.4) * 0.5, (w - 2.4) * 0.5, i / float(names.size() - 1)), 2.7, BACK - 0.32), Vector3(0, PI * 0.5, PI), 0.85)


## Staves and bows against a side wall.
func _lean(root: Node3D, names: Array, x: float, y: float) -> void:
	root.add_child(kit.box(Vector3(0.09, 0.09, names.size() * 0.6), "madera_viga", Vector3(x, y + 0.35, -0.5)), true)
	for i in names.size():
		_ware(root, names[i], Vector3(x - signf(x) * 0.12, y, -0.5 + (i - (names.size() - 1) * 0.5) * 0.55), Vector3(0, 0, signf(x) * -0.08))


## A mannequin in full armour, its back to the wall of that `side` (or any turn, in quarter turns).
func _dummy(root: Node3D, at: Vector3, side: float, suit: Array[StringName]) -> void:
	var m := Mannequin.new()
	m.suit = suit
	m.position = at
	m.rotation.y = side * PI * 0.5
	m.name = "Maniqui"
	root.add_child(m, true)
	root.add_child(kit.solid(Vector3(0.55, 1.8, 0.55), at), true)


## Two crossed swords behind a shield, up on a side wall.
func _trophy(root: Node3D, side: float, w: float, z: float, shield: String, swords: Array) -> void:
	var x := side * (w * 0.5 - 0.42)
	root.add_child(kit.box(Vector3(0.05, 0.12, 1.2 if not swords.is_empty() else 0.5), "madera_viga", Vector3(x, 2.35, z)), true)
	for i in swords.size():
		var tilt := 0.8 if i == 0 else -0.8
		_ware(root, swords[i], Vector3(x - side * (0.07 + i * 0.03), 2.02, z - sin(tilt) * 0.42), Vector3(tilt, 0, 0), 0.9)
	_ware(root, shield, Vector3(x - side * 0.14, 2.32, z), Vector3(0, side * PI * 0.5, 0), 0.8)


## A tall bookcase against a side wall. `flasks`: a couple of shelves mix in jars, as in a workshop that brews.
func _bookcase(root: Node3D, at: Vector3, side: float, seed_: int, flasks: bool) -> void:
	const SHELVES := [0.12, 0.6, 1.08, 1.56, 2.04]
	const HUES := ["6b2a24", "2f4a3a", "33415f", "6a5228", "4a2f4f", "3a2a20", "7a6a4a", "26303a"]
	var case := Node3D.new()
	case.name = "Biblioteca"
	case.position = at
	case.rotation.y = side * PI * 0.5 # its front looks to -z
	root.add_child(case, true)
	for sx: float in [-0.6, 0.6]:
		case.add_child(kit.box(Vector3(0.05, 2.45, 0.34), "madera_viga", Vector3(sx, 0, 0)), true)
	case.add_child(kit.box(Vector3(1.25, 2.4, 0.03), "madera_viga", Vector3(0, 0, 0.16)), true)
	case.add_child(kit.box(Vector3(1.34, 0.08, 0.4), "madera_viga", Vector3(0, 2.42, 0)), true)
	case.add_child(kit.solid(Vector3(1.25, 2.45, 0.36)), true)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_ * 977
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in SHELVES.size():
		var y: float = SHELVES[k]
		case.add_child(kit.box(Vector3(1.16, 0.035, 0.31), "madera_tabla", Vector3(0, y - 0.035, 0)), true)
		var jars := flasks and k in [1, 3]
		var x := -0.55
		var stop := 0.05 if jars else 0.5
		while x < stop:
			var thick := rng.randf_range(0.024, 0.058)
			var tall := rng.randf_range(0.24, 0.37)
			var deep := rng.randf_range(0.17, 0.23)
			if rng.randf() < 0.08: # a gap, or a few lying down
				x += rng.randf_range(0.03, 0.09)
				continue
			var lean := rng.randf_range(0.1, 0.22) if rng.randf() < 0.12 else 0.0
			var hue := Color(HUES[rng.randi() % HUES.size()])
			hue = hue.lightened(rng.randf() * 0.12)
			var place := Transform3D(Basis(Vector3.BACK, -lean), Vector3(x + thick * 0.5 + lean * tall * 0.5, y + tall * 0.5, -0.03))
			_book(st, Vector3(thick, tall, deep), place, hue)
			x += thick + 0.003 + lean * tall
		if jars:
			for i in 4:
				_ware(case, "frasco", Vector3(0.16 + i * 0.115, y, -0.02), Vector3.ZERO, 1.05, HUES_JARS[rng.randi() % HUES_JARS.size()])
	var books := MeshInstance3D.new()
	books.mesh = st.commit()
	books.material_override = _paper()
	books.visibility_range_end = 40.0
	books.name = "Libros"
	case.add_child(books, true)


const HUES_JARS := ["c23a2a", "2f5fd0", "3f9a4a", "b88a2a", "7a3ab0", "d8c8a0"]

var _book_material: StandardMaterial3D


func _paper() -> StandardMaterial3D:
	if _book_material == null:
		_book_material = StandardMaterial3D.new()
		_book_material.vertex_color_use_as_albedo = true
		_book_material.vertex_color_is_srgb = true
		_book_material.roughness = 0.82
		_book_material.resource_name = "libros"
	return _book_material


## Cover, two gilt bands on the spine and the pages showing on top.
func _book(st: SurfaceTool, size: Vector3, place: Transform3D, hue: Color) -> void:
	_brick(st, size, place, hue)
	var gilt := Color("a98a4a")
	for k: float in [0.32, -0.32]:
		_brick(st, Vector3(size.x * 1.01, 0.008, 0.004), place * Transform3D(Basis(), Vector3(0, size.y * k, -size.z * 0.5)), gilt)
	_brick(st, Vector3(size.x * 0.7, 0.003, size.z * 0.92), place * Transform3D(Basis(), Vector3(0, size.y * 0.5, 0.004)), Color("d8cca8"))


func _brick(st: SurfaceTool, size: Vector3, place: Transform3D, hue: Color) -> void:
	st.set_color(hue)
	for axis in 3:
		for way: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = way
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = 1.0
			var v := n.cross(u)
			var c: Array[Vector3] = []
			for q: Vector2 in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1)]:
				c.append(place * ((n + u * q.x + v * q.y) * size * 0.5))
			st.set_normal((place.basis * n).normalized())
			for i: int in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(c[i])


## The brewing table: burner, boiling flask with its copper neck, receiver, mortar and an open book.
func _still(root: Node3D, at: Vector3) -> void:
	var t := Node3D.new()
	t.name = "Alambique"
	t.position = at
	root.add_child(t, true)
	t.add_child(kit.box(Vector3(0.75, 0.07, 1.7), "madera_tabla", Vector3(0, 0.82, 0)), true)
	for sx: float in [-0.3, 0.3]:
		for sz: float in [-0.75, 0.75]:
			t.add_child(kit.box(Vector3(0.08, 0.82, 0.08), "madera_viga", Vector3(sx, 0, sz)), true)
	t.add_child(kit.solid(Vector3(0.8, 0.95, 1.75)), true)
	t.add_child(kit.cylinder(0.09, 0.11, 0.1, "hierro", Vector3(0.05, 0.89, -0.45), 10), true)
	var glass := kit.cylinder(0.05, 0.15, 0.16, "bronce", Vector3(0.05, 0.99, -0.45), 14)
	t.add_child(glass, true)
	t.add_child(kit.cylinder(0.035, 0.05, 0.22, "bronce", Vector3(0.05, 1.15, -0.45), 10), true)
	t.add_child(kit.cylinder(0.09, 0.05, 0.08, "bronce", Vector3(0.05, 1.35, -0.45), 12), true)
	var neck := kit.cylinder(0.012, 0.022, 0.62, "bronce", Vector3(0.05, 1.4, -0.42), 8)
	neck.rotation.x = 2.05
	t.add_child(neck, true)
	_ware(t, "frasco", Vector3(0.05, 0.89, 0.14), Vector3.ZERO, 1.7, "3f9a4a")
	t.add_child(kit.cylinder(0.075, 0.05, 0.08, "piedra_tallada", Vector3(-0.18, 0.89, 0.42), 10), true)
	var pestle := kit.cylinder(0.012, 0.018, 0.15, "madera_viga", Vector3(-0.18, 0.92, 0.42), 6)
	pestle.rotation.z = 0.5
	t.add_child(pestle, true)
	_ware(t, "libro", Vector3(0.0, 0.9, 0.62), Vector3(0, 0.6, 0), 1.2)


## Bunches of herbs drying over the counter.
func _herbs(root: Node3D, w: float) -> void:
	root.add_child(kit.box(Vector3(w - 1.6, 0.05, 0.05), "madera_viga", Vector3(0, 3.0, 1.35)), true)
	for i in 9:
		var x := lerpf(-(w - 2.2) * 0.5, (w - 2.2) * 0.5, i / 8.0)
		var tall := 0.34 + 0.1 * float((i * 5) % 3)
		var bunch := kit.cylinder(0.1, 0.025, tall, "tela", Vector3(x, 3.0 - tall, 1.35), 7)
		bunch.material_override = _cloth(["1c2a0c", "2a2a0c", "16240f", "33260f", "2b1a28"][i % 5])
		bunch.rotation = Vector3(0.06 * sin(i * 2.0), i, 0.07 * cos(i * 3.0))
		root.add_child(bunch, true)


## Hides stretched on frames on the free wall.
func _hides(root: Node3D, w: float) -> void:
	for i in 2:
		var x := -(w * 0.5 - 0.44)
		var z := -0.45 + i * 1.5
		for k: float in [-0.42, 0.42]:
			root.add_child(kit.box(Vector3(0.05, 1.5, 0.05), "madera_viga", Vector3(x, 1.75, z + k)), true)
		for y: float in [1.8, 3.1]:
			root.add_child(kit.box(Vector3(0.05, 0.05, 0.9), "madera_viga", Vector3(x, y, z)), true)
		var hide := kit.box(Vector3(0.02, 1.1, 0.66), "tela", Vector3(x, 1.92, z))
		hide.material_override = _cloth(["6a4a2c", "7a6248"][i])
		root.add_child(hide, true)


## Rolls of cloth on a shelf.
func _bolts(root: Node3D, y: float, w: float) -> void:
	const HUES := ["6b2f3a", "2f4a6b", "4a2f6b", "7a6a3a", "2f5a4a", "8a7a6a"]
	for i in 9:
		var roll := kit.cylinder(0.11, 0.11, 0.36, "tela", Vector3(lerpf(-(w - 2.2) * 0.5, (w - 2.2) * 0.5, i / 8.0), y + 0.12, BACK + 0.18), 9)
		roll.rotation.x = -PI * 0.5
		roll.material_override = _cloth(HUES[(i * 5 + int(y * 3.0)) % 6])
		root.add_child(roll, true)
