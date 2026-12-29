class_name LootLook
extends RefCounted
## Con qué forma se ve cada cosa tirada en el suelo: el arma misma, el frasco de su color, monedas, leña…

const DIR := "res://assets/models/env/botin/%s.glb"
const WEAPON := "res://assets/models/armas/%s.glb"
const RESOURCES := {&"madera": "troncos", &"mineral": "mineral", &"esencia": "esencia", &"fragmento_runa": "fragmento_runa"}
const CLOTH := {"cuero": "cuero", "placas": "hierro", "tunica": "tela"}
const ITEMS := {&"colmillo_curvo": "colmillo", &"cristal_eco": "esencia", &"piel_acechador": "rollo", &"velo_espectral": "rollo",
	&"pieza_alambique": "engranaje", &"pieza_ascensor": "engranaje", &"placa_guardian": "torso", &"sello_quebrado": "sello",
	&"fragmento_sello_1": "sello", &"fragmento_sello_2": "sello", &"tablas": "tablas", &"sillar": "sillar", &"vidriera": "fragmento_runa",
	&"diario_expedicion": "libro", &"grimorio": "libro", &"herramientas_bram": "caja_herramientas"}
const POTIONS := {"vida": "d3202a", "mana": "2f6df0", "resistencia": "4fbf3a", "fuego": "ff6a1a", "hielo": "7fe0ff", "electricidad": "a58bff",
	"oscuridad": "7a2fb8", "furia": "ff3a12", "regeneracion": "ff7fa0", "titan": "d9a441", "antidoto": "9fd84a", "voz": "6ff0e0", "abismo": "8a2fd0"}

static var _made: Dictionary = {}

## Corona de astillas que flota alrededor de un ancestral.
static func halo(color: Color) -> Node3D:
	var n := Node3D.new()
	n.position.y = 0.45
	var ring := BossKit.ring(0.48, BossKit.glow(color))
	n.add_child(ring)
	for i in 3:
		var shard := BossKit.gem(0.05, 0.24, BossKit.glow(color))
		shard.position = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 3.0) * 0.48 + Vector3.UP * (0.1 + 0.08 * i)
		n.add_child(shard)
	return n

static func of_resource(id: StringName, amount: int) -> Node3D:
	if id == &"oro":
		return kit("bolsa_oro" if amount >= 25 else "monedas")
	if id == &"hierba":
		var n := Props.model("hierba_medicinal", Vector3.ONE * 0.3, Color(0.4, 0.6, 0.3))
		n.scale = Vector3.ONE * 0.55
		MaterialLibrary.apply(n)
		return _far(n)
	return kit(RESOURCES.get(id, "bolsa"))

static func of_item(it: ItemInstance) -> Node3D:
	var id := String(it.base_id)
	var d := it.definition()
	for path: String in [WEAPON % id, d.model_path if d else ""]: # una pieza de conjunto usa el modelo de otra arma
		if path != "" and ResourceLoader.exists(path):
			return _far(_lying(path, d != null and d.category == &"escudo"))
	if ITEMS.has(it.base_id):
		return kit(ITEMS[it.base_id], "tela" if id.begins_with("velo") else ("hierro" if id.begins_with("placa") else "cuero"))
	for key: String in POTIONS:
		if id.contains(key) and (id.begins_with("pocion") or id.begins_with("elixir") or id in ["antidoto", "voz_embotellada", "muestra_abismo"]):
			return _flask(Color(POTIONS[key]), 1.25 if id.ends_with("grande") or id.ends_with("suprema") else 1.0)
	var slot := String(d.slot) if d else ""
	if slot.begins_with("arma"): # sin modelo propio: el más parecido
		for near: String in ["espada_hierro", "arco_caza", "baston_aprendiz", "varita_cristal", "escudo_hierro"]:
			if id.begins_with(near.get_slice("_", 0)):
				return _far(_lying(WEAPON % near, near.begins_with("escudo")))
	if slot != "" and ResourceLoader.exists(DIR % slot):
		return kit(slot, _cloth(id, d))
	return kit("bolsa")

## Guardada: si no, cada bolsa de oro volvía a leer su modelo del disco.
static func _scene(path: String) -> PackedScene:
	if not _made.has(path):
		_made[path] = load(path)
	return _made[path]

static func _cloth(id: String, d: ItemDefinition) -> String:
	for family: String in CLOTH:
		if id.begins_with(family) or d.tags.has(StringName(family)):
			return CLOTH[family]
	return "tela"

static func kit(name: String, cloth := "cuero") -> Node3D:
	var n := _scene(DIR % name).instantiate() as Node3D
	MaterialLibrary.apply(n)
	_paint(n, func(part: String) -> Material:
		return MaterialLibrary.get_material(StringName(cloth)) if part == "ropa" else null)
	return _far(n)

static func _flask(color: Color, size: float) -> Node3D:
	var n := _scene(DIR % "frasco").instantiate() as Node3D
	MaterialLibrary.apply(n)
	n.scale = Vector3.ONE * size
	_paint(n, func(part: String) -> Material:
		var key := part + (color.to_html() if part == "liquido" else "")
		if not part in ["liquido", "vidrio"]:
			return null
		if not _made.has(key):
			var m := StandardMaterial3D.new()
			m.roughness = 0.08
			if part == "liquido":
				m.albedo_color = color
				m.emission_enabled = true
				m.emission = color.darkened(0.25)
				m.emission_energy_multiplier = 0.22
			else:
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				m.albedo_color = Color(0.8, 0.95, 1.0, 0.22)
			MaterialLibrary.relieve(m, "cristal", true)
			_made[key] = m
		return _made[key])
	return _far(n)

static func _paint(root: Node, pick: Callable) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false) + ([root] if root is MeshInstance3D else []):
		for i in mi.mesh.get_surface_count():
			var own := mi.mesh.surface_get_material(i)
			var m: Material = pick.call(own.resource_name if own else "")
			if m:
				mi.set_surface_override_material(i, m)

## Un arma acostada: lo largo sobre el piso y lo finito para arriba, sea cual sea su eje.
static func _lying(path: String, face_up := false) -> Node3D:
	var n := _scene(path).instantiate() as Node3D
	var box := AABB()
	var first := true
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		var at := Transform3D.IDENTITY
		var up: Node = mi
		while up != n and up is Node3D:
			at = (up as Node3D).transform * at
			up = up.get_parent()
		box = at * mi.get_aabb() if first else box.merge(at * mi.get_aabb())
		first = false
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i) as BaseMaterial3D
			if m:
				if not _made.has(m): # un metal puro queda negro bajo techo
					var soft := m.duplicate() as BaseMaterial3D
					soft.metallic *= ViewmodelMeshes.hand_metal()
					_made[m] = soft
				mi.set_surface_override_material(i, _made[m])
	var order := [0, 1, 2]
	order.sort_custom(func(a: int, b: int) -> bool: return box.size[a] > box.size[b])
	var turn := Basis()
	turn[order[0]] = Vector3.RIGHT
	turn[order[2]] = Vector3.UP
	turn[order[1]] = Vector3.BACK
	if turn.determinant() < 0.0:
		turn[order[1]] = Vector3.FORWARD
	if face_up: # el escudo muestra el frente, no la manija
		turn = Basis(Vector3.RIGHT, PI) * turn
	var holder := Node3D.new()
	n.transform = Transform3D(turn, -(turn * box.get_center()) + Vector3(0, box.size[order[2]] * 0.5 + 0.01, 0))
	holder.add_child(n)
	return holder

static func _far(n: Node3D) -> Node3D:
	for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false) + ([n] if n is GeometryInstance3D else []):
		g.visibility_range_end = 40.0
	return n
