extends RefCounted
## Casas en las que se entra: puertas que andan, muebles de oficio y luz propia. Se arma al cargar la región sobre las
## escenas ya horneadas (no hace falta rehornear). Las macizas elegidas pasan a ser la casa hueca de Ysra.

const DIR := "res://assets/models/"
const SEEN := 45.0 ## los muebles no se dibujan más lejos
const WARM := Color(1.0, 0.72, 0.42)

## POI -> {casa maciza: oficio}. El resto de los oficios salen del modelo (ya son huecos).
const SWAP := {
	"Rescoldo": {"casa_a": "carpintero", "casa_a2": "tejedora", "casa_a3": "escriba", "casa_a4": "panadera", "casa_a5": "cazador", "casa_a6": "minero"},
	"Trigal": {"casa_a": "carpintero", "casa_b": "panadera"},
	"SaltoDelPardo": {"casa_b": "cazador"},
	"Vadofrio": {"casa_a": "panadera", "casa_a2": "herborista"},
	"VillaAlba": {"casa_a": "sabio"},
}
const HOLLOW := ["taberna", "capilla", "casa_jugador"]
const HOUSE_SCALE := 0.86

# [modelo, x, y, z, giro, escala] en coordenadas de la casa (la puerta mira a -Z).
## Encima de la casa de Ysra, que ya trae cama, mesa, silla, estante, hogar y barriles.
const TRADES := {
	"carpintero": [["env/aldea/lena", 0.6, 0.08, 2.3], ["env/aldea/herramientas", -2.85, 0.08, 1.3, -1.571], ["env/botin/tablas", -1.45, 0.92, -0.9, 0.3],
		["env/botin/troncos", -1.45, 0.92, -0.2, 1.7], ["env/botin/caja_herramientas", 2.6, 0.08, -2.1, 1.571]],
	"tejedora": [["env/aldea/rueda", 0.7, 0.08, 2.45], ["env/aldea/costal", 2.6, 0.08, -2.05, 1.2], ["env/botin/rollo", -1.45, 0.92, -0.9, 1.4],
		["env/botin/bolsa", -1.45, 0.92, -0.2], ["env/cripta/estandarte", 0.7, 2.9, 2.65], ["env/botin/rollo", -1.3, 0.92, -0.55, 0.2]],
	"escriba": [["env/cripta/estante", 0.7, 0.08, 2.4, 0.0, 0.85], ["env/botin/libro", -1.45, 0.92, -0.9, 0.5], ["env/botin/libro", -1.5, 1.0, -0.88, -0.2],
		["env/botin/rollo", -1.35, 0.92, -0.3, 2.0], ["env/cripta/velas", -1.55, 0.92, 0.05, 0.0, 0.45], ["env/cripta/libros", 2.6, 0.08, -2.0]],
	"cazador": [["armas/arco_caza", 0.3, 1.7, 2.62], ["armas/arco_tejo", 1.2, 1.7, 2.62], ["env/aldea/lena", 0.6, 0.08, 2.25], ["env/botin/colmillo", -1.45, 0.92, -0.9, 0.7],
		["env/botin/colmillo", -1.4, 0.92, -0.65, 2.2], ["env/aldea/costal", 2.6, 0.08, -2.05, 0.4]],
	"panadera": [["env/aldea/olla", 0.4, 0.08, 2.2], ["env/aldea/costal", 1.3, 0.08, 2.2, 0.3], ["env/aldea/costal", -2.7, 0.08, 1.4, 1.8],
		["env/aldea/caja", 2.6, 0.08, -2.05], ["env/botin/bolsa", -1.45, 0.92, -0.9], ["env/botin/monedas", -1.45, 0.92, -0.2]],
	"herborista": [["env/aldea/mesa_alquimia", 0.6, 0.08, 2.3], ["env/botin/frasco", -1.55, 0.92, -0.95], ["env/botin/frasco", -1.35, 0.92, -0.7],
		["env/botin/frasco", -1.5, 0.92, -0.4], ["env/cripta/urna", -2.7, 0.08, 1.4]],
	"sabio": [["env/aldea/banco_hechizos", 0.7, 0.08, 2.35], ["env/botin/libro", -1.45, 0.92, -0.8, 0.9], ["env/cripta/velas", -1.45, 0.92, -0.3, 0.0, 0.5],
		["env/cripta/candelabro", -2.7, 0.08, 1.4, -1.571], ["env/cripta/libros", 2.6, 0.08, -2.0, 1.0]],
	"minero": [["env/aldea/yunque", 0.6, 0.08, 2.2, 0.4], ["env/aldea/caja", 1.45, 0.08, 2.25], ["env/botin/mineral", 1.45, 0.86, 2.25], ["env/botin/mineral", -1.45, 0.92, -0.9, 1.0],
		["env/botin/engranaje", -1.45, 0.92, -0.3], ["env/aldea/herramientas", -2.85, 0.08, 1.3, -1.571]],
}
const ROOMS := {
	"taberna": [["env/aldea/mesa", -3.6, 0.14, -1.8], ["env/aldea/silla", -4.85, 0.14, -1.8, -1.571], ["env/aldea/silla", -2.35, 0.14, -1.8, 1.571],
		["env/aldea/mesa", 0.5, 0.14, -0.2], ["env/aldea/silla", 0.5, 0.14, 0.75], ["env/aldea/silla", 1.75, 0.14, -0.2, 1.571],
		["env/aldea/mesa", 4.2, 0.14, -1.8], ["env/aldea/silla", 2.95, 0.14, -1.8, -1.571], ["env/aldea/silla", 5.45, 0.14, -1.8, 1.571],
		["env/aldea/mesa", -3.6, 0.14, 2.7], ["env/aldea/silla", -3.6, 0.14, 1.75, 3.142],
		["env/cripta/velas", -3.6, 1.05, -1.8, 0.0, 0.45], ["env/cripta/velas", 4.2, 1.05, -1.8, 0.0, 0.45], ["env/botin/frasco", -3.2, 1.05, -1.6], ["env/botin/frasco", -4.0, 1.05, -2.0],
		["env/botin/frasco", 0.2, 1.05, -0.3], ["env/botin/monedas", 0.9, 1.05, -0.1], ["env/botin/frasco", 4.6, 1.05, -1.7],
		["env/botin/frasco", 2.4, 1.33, 2.5], ["env/botin/frasco", 3.3, 1.33, 2.45], ["env/botin/frasco", 4.5, 1.33, 2.55], ["env/botin/bolsa", 5.2, 1.33, 2.5],
		["env/aldea/barril", 5.9, 0.14, 3.5], ["env/aldea/barril", 5.9, 0.14, 2.6], ["env/aldea/barril", 0.9, 0.14, 3.8], ["env/aldea/olla", -5.4, 0.14, 2.2],
		["env/aldea/lena", -5.5, 0.14, -1.0, 1.571], ["env/cripta/estandarte", -1.2, 3.2, 4.1]],
	"capilla": [["env/cripta/altar", 0.0, 0.49, 4.4, 0.0, 0.6], ["env/cripta/candelabro", -2.2, 0.13, 4.6], ["env/cripta/candelabro", 2.2, 0.13, 4.6],
		["env/cripta/velas", -0.6, 1.45, 4.4, 0.0, 0.5], ["env/cripta/velas", 0.6, 1.45, 4.4, 1.5, 0.5], ["env/botin/libro", 0.0, 1.45, 4.3],
		["env/aldea/mesa", -1.9, 0.13, 1.2, 0.0, 0.55], ["env/aldea/mesa", 1.9, 0.13, 1.2, 0.0, 0.55], ["env/aldea/mesa", -1.9, 0.13, -0.9, 0.0, 0.55],
		["env/aldea/mesa", 1.9, 0.13, -0.9, 0.0, 0.55], ["env/aldea/mesa", -1.9, 0.13, -3.0, 0.0, 0.55], ["env/aldea/mesa", 1.9, 0.13, -3.0, 0.0, 0.55],
		["env/cripta/estandarte", -2.3, 3.6, 5.15], ["env/cripta/estandarte", 2.3, 3.6, 5.15], ["env/cripta/urna", -2.9, 0.13, -4.6], ["env/cripta/urna", 2.9, 0.13, -4.6]],
	"casa_jugador": [["env/aldea/cama", 3.6, 0.12, 2.3], ["env/aldea/baul", 3.95, 0.12, 0.6, 1.571], ["env/aldea/mesa", -1.2, 0.12, -0.3],
		["env/aldea/silla", -1.2, 0.12, -1.25], ["env/aldea/estanteria", -4.05, 0.12, 0.6, -1.571], ["env/aldea/mesa_alquimia", -3.95, 0.12, -1.9, -1.571],
		["env/aldea/mesa_encantamiento", 3.6, 0.12, -1.9], ["env/aldea/banco_hechizos", 0.0, 0.12, 3.0], ["env/cripta/velas", -0.8, 1.0, -0.3, 0.0, 0.45],
		["env/botin/libro", -1.5, 1.0, -0.2, 0.6], ["env/botin/frasco", -1.75, 1.0, -0.45], ["env/aldea/barril", 1.2, 0.12, 3.0]],
}


## Todas las casas en las que se entra en esta región: abre las huecas y cambia las macizas elegidas. Devuelve cuántas.
static func furnish(region: Node) -> int:
	var made := 0
	for poi in region.get_children():
		var trades: Dictionary = SWAP.get(String(poi.name), {})
		for house: Node in poi.get_children():
			var n := house as Node3D
			if n == null or n.has_meta(&"interior"):
				continue
			var model := n.scene_file_path.get_file().get_basename()
			if trades.has(String(n.name)) and model.begins_with("casa_") and not HOLLOW.has(model):
				n = _swap(n)
				_fill(n, trades[String(n.name)], TRADES[trades[String(n.name)]], 1.1)
			elif HOLLOW.has(model):
				_fill(n, model, ROOMS[model], 1.4 if model != "casa_jugador" else 1.1)
			else:
				continue
			_door(n, StringName("%s/puerta_%s_%s" % [region.get(&"region_id"), String(poi.name), n.name]))
			made += 1
	return made


static func _swap(old: Node3D) -> Node3D:
	var house := (load(DIR + "env/aldea/casa_ysra.glb") as PackedScene).instantiate() as Node3D
	var parent := old.get_parent()
	var title := old.name
	house.transform = Transform3D(Basis(Vector3.UP, old.rotation.y).scaled(Vector3.ONE * HOUSE_SCALE), old.position)
	var at := old.get_index()
	parent.remove_child(old)
	old.free()
	house.name = title
	parent.add_child(house)
	parent.move_child(house, at)
	MaterialLibrary.apply(house)
	return house


static func _fill(house: Node3D, trade: String, list: Array, energy: float) -> void:
	house.set_meta(&"interior", trade)
	Sondas.mark(house, _inside(house))
	var root := Node3D.new()
	root.name = "Interior"
	house.add_child(root)
	for e: Array in list:
		var item := (load(DIR + String(e[0]) + ".glb") as PackedScene).instantiate() as Node3D
		var size: float = e[5] if e.size() > 5 else 1.0
		item.transform = Transform3D(Basis(Vector3.UP, e[4] if e.size() > 4 else 0.0).scaled(Vector3.ONE * size), Vector3(e[1], e[2], e[3]))
		root.add_child(item, true)
		for g: Node in item.find_children("*", "GeometryInstance3D", true, false) + ([item] if item is GeometryInstance3D else []):
			(g as GeometryInstance3D).visibility_range_end = SEEN
		MaterialLibrary.apply(item)
	var lamps: Array = [Vector3(-3.0, 2.7, 0), Vector3(3.0, 2.7, 0)] if trade == "taberna" else [Vector3(0, 2.4, 0.3)]
	for at: Vector3 in lamps:
		var lamp := OmniLight3D.new()
		lamp.light_color = WARM
		lamp.light_energy = energy
		lamp.omni_range = 7.0 if trade == "taberna" or trade == "capilla" else 5.0
		lamp.position = at
		lamp.distance_fade_enabled = true
		lamp.distance_fade_begin = 25.0
		lamp.distance_fade_length = 10.0
		root.add_child(lamp, true)


## Caja de la casa en sus metros locales, un poco metida para que la sonda no vea el exterior.
static func _inside(house: Node3D) -> AABB:
	var out := AABB()
	for n: Node in house.find_children("*", "MeshInstance3D", true, false):
		var at := Transform3D.IDENTITY
		var up := n as Node3D
		while up != house:
			at = up.transform * at
			up = up.get_parent() as Node3D
		var box := at * (n as MeshInstance3D).get_aabb()
		out = box if out.size == Vector3.ZERO else out.merge(box)
	return out.grow(-0.25)


static func _door(house: Node3D, uid: StringName) -> void:
	var leaf := house.find_child("puerta", true, false) as MeshInstance3D
	if leaf == null:
		return
	var at := Transform3D.IDENTITY
	var n: Node3D = leaf
	while n != house:
		at = n.transform * at
		n = n.get_parent() as Node3D
	var box := leaf.mesh.get_aabb()
	var door := HouseDoor.new()
	door.leaf = leaf
	door.uid = uid
	door.use_size = Vector3(box.size.x, box.size.y, 0.5)
	door.name = "Puerta"
	door.position = at * Vector3(box.get_center().x, box.position.y, 0.0)
	house.add_child(door)


## Hoja suelta del modelo: gira sobre su bisagra (con su colisión) y queda como la dejaste.
class HouseDoor:
	extends Interactable

	const SWING := 1.9
	var leaf: Node3D
	var closed := 0.0

	func _setup() -> void:
		closed = leaf.rotation.y
		use_sound = &"puerta_piedra"
		_set_open(bool(GameSession.world.opened.get(uid, false)), false)

	func is_open() -> bool:
		return bool(GameSession.world.opened.get(uid, false))

	func _use(_player: Node) -> bool:
		var open := not is_open()
		mark_done(open)
		_set_open(open, true)
		return true

	func _set_open(open: bool, animate: bool) -> void:
		prompt = "Cerrar puerta" if open else "Abrir puerta"
		var yaw := closed - (SWING if open else 0.0)
		if animate and is_inside_tree():
			create_tween().tween_property(leaf, "rotation:y", yaw, 0.35)
		else:
			leaf.rotation.y = yaw
