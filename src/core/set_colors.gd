class_name SetColors
extends RefCounted
## Única paleta de armaduras: el juego y tools/arte/iconos*.py leen estos mismos hex (no cambiar el formato).

## clase de conjunto -> [tela, ribete y gemas, brillo]
const KIND := {
	"veneno": ["4c8a1c", "a6e838", "8cff30"],
	"sangrado": ["7c0c1c", "c4203a", "ff1830"],
	"fuego": ["b04a0c", "ff8c1e", "ff7008"],
	"hielo": ["7fb4d0", "d2f4ff", "8ce4ff"],
	"rayo": ["5a1ea6", "c070ff", "c478ff"],
	"espinas": ["6c6420", "a8803a", "c8a040"],
	"animas": ["1c102c", "3a2858", "48ffa8"],
	"mezcla": ["131118", "b4acc4", "c8c0ff"],
}
## familia -> [tela nivel bajo, tela nivel alto, ribete bajo, ribete alto]
const COMUN := {
	"tunica": ["5c5348", "3c4660", "7c6c50", "9c7c3a"],
	"cuero": ["4c4434", "2f443a", "6c5434", "8e6a36"],
	"placas": ["504a44", "602c28", "78705c", "987638"],
}

## Familia de la malla: la etiqueta manda; las dos piezas iniciales sin etiqueta son sueltas.
static func family(d: ItemDefinition) -> String:
	for f: String in COMUN:
		if d.tags.has(StringName(f)):
			return f
	return "tunica" if String(d.id).begins_with("tunica") else "cuero"

## 0 = sencilla, 1 = adornada (conjuntos y niveles altos de botín).
static func variant(d: ItemDefinition) -> int:
	if d.collection != &"":
		return 1
	var n := String(d.id).get_slice("_", String(d.id).get_slice_count("_") - 1)
	return 1 if n.is_valid_int() and n.to_int() >= 3 else 0

## Elemento del conjunto; "" si no es de un conjunto con elemento.
static func kind_of(d: ItemDefinition) -> String:
	if d == null or d.collection == &"":
		return ""
	var col := Database.get_def(&"collection", d.collection) as CollectionDefinition
	return String(col.kind) if col and KIND.has(String(col.kind)) else ""

## Parámetros del material para una pieza puesta.
static func of(d: ItemDefinition, rarity: StringName) -> Dictionary:
	var kind := kind_of(d)
	if kind != "":
		var c: Array = KIND[kind]
		var virado := Color(c[1]) if kind != "animas" else Color("5a5468")
		virado.a = 0.45
		var glow := Color(c[2])
		glow.a = 0.55
		return {&"tela": Color(c[0]), &"ribete": Color(c[1]), &"brillo": glow, &"virado": virado, &"irisado": 1.0 if kind == "mezcla" else 0.0}
	var fam := family(d)
	var v := variant(d)
	var trim := Color(COMUN[fam][2 + v])
	if Formulas.RARITIES.find(rarity) > 0:
		trim = trim.lerp(UiKit.RARITY.get(rarity, trim), 0.4)
	return {&"tela": Color(COMUN[fam][v]), &"ribete": trim, &"brillo": Color(0, 0, 0, 0), &"virado": Color(1, 1, 1, 0), &"irisado": 0.0}

static var _tinted: Dictionary = {}

## Arma o escudo de conjunto: el mismo modelo, velado con el color de su elemento. Materiales reusados.
static func tint_weapon(node: Node, d: ItemDefinition) -> void:
	var kind := kind_of(d)
	if kind == "":
		return
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
		for i in mi.mesh.get_surface_count():
			var base := mi.get_active_material(i) as BaseMaterial3D
			if base == null:
				continue
			var key := [base, kind]
			if not _tinted.has(key):
				var m := base.duplicate() as BaseMaterial3D
				m.albedo_color *= Color.WHITE.lerp(Color(KIND[kind][1]), 0.45)
				m.rim_enabled = true
				m.rim = 0.6
				m.rim_tint = 1.0
				m.emission_enabled = true
				if base.emission_enabled:
					m.emission = Color(KIND[kind][2])
					m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
				else:
					m.emission = Color(KIND[kind][2]) * 0.06
				_tinted[key] = m
			mi.set_surface_override_material(i, _tinted[key])
