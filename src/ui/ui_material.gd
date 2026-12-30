class_name UiMaterial
extends Button
## Casillero de material (madera, hierba, fragmentos…): silueta, cantidad y nombre.

const COLORS := {&"oro": Color("f2d04e"), &"madera": Color("c08a55"), &"mineral": Color("a7adbd"), &"esencia": Color("b48cff"),
	&"hierba": Color("93c46c"), &"fragmento_runa": Color("e8e0cc")}
const FROM := {&"oro": "Lo sueltan los enemigos y se gana vendiendo.", &"madera": "Sale de cualquier árbol: {interactuar} de cerca o a golpes.",
	&"mineral": "Sale de las vetas de la roca.", &"esencia": "Sale de los cristales junto a las fracturas.",
	&"hierba": "Matas verde claro, en los claros y alrededor del pueblo.", &"fragmento_runa": "Lo sueltan enemigos fuertes y cofres."}

const Trials := preload("res://src/world/tutorial/trials.gd")
const PEOPLE := {"arq_bestia": "bestias", "arq_esbirro": "esqueletos", "arq_espectro": "espectros", "arq_guardian": "guardianes",
	"arq_hechicero": "hechiceros", "arq_humano": "humanos", "arq_invocador": "invocadores"}

## Índice de procedencias, armado una sola vez: id de objeto o de legendario -> {cae, tienda, receta, mision}.
static var _index: Dictionary = {}
static var _lines: Dictionary = {}

var id: StringName
var count := 0

func _init(resource: StringName, n: int) -> void:
	id = resource
	count = n
	name = "mat_" + resource
	custom_minimum_size = Vector2(118, 78 + UiKit.fs(19) + 6)
	theme_type_variation = &"Flat"

static func color_of(resource: StringName) -> Color:
	return COLORS.get(resource, (UiKit.ELEMENT.get(StringName(String(resource).trim_prefix("fragmento_")), UiKit.BONE) as Color).lightened(0.2))

## De dónde sale y qué lo usa, sacado de las recetas y piezas reales.
static func about(resource: StringName) -> PackedStringArray:
	var uses := PackedStringArray()
	for r: RecipeDefinition in Database.all(&"recipe"):
		var job := String(r.profession).replace("herreria", "herrería").replace("construccion", "construcción")
		if r.cost.has(resource) or r.cost.has(String(resource)):
			if job != "" and not uses.has(job):
				uses.append(job)
	for p: Def in Database.all(&"piece"):
		var cost: Dictionary = p.get(&"cost")
		if (cost.has(resource) or cost.has(String(resource))) and not uses.has("construcción"):
			uses.append("construcción")
	var from: String = FROM.get(resource, "Lo sueltan los enemigos de ese elemento.")
	return PackedStringArray([from.replace("{interactuar}", UiKit.key_label(&"interactuar")),
		"Sirve para %s." % ", ".join(uses) if not uses.is_empty() else ("Para comprar, reparar y mejorar." if resource == &"oro" else "")])

## Dónde se consigue un objeto (o su legendario), en una o dos líneas. Vacío = no sale de ningún lado.
static func origin_of(base_id: StringName, legendary_id: StringName = &"") -> PackedStringArray:
	var key := legendary_id if legendary_id != &"" else base_id
	if not _lines.has(key):
		if _index.is_empty():
			_build_index()
		var leg := Database.get_def(&"legendary", legendary_id) as LegendaryDefinition if legendary_id != &"" else null
		var d := Database.get_def(&"item", base_id) as ItemDefinition
		if leg:
			_lines[key] = _legendary_lines(leg)
		elif d and LootService.set_of(d):
			_lines[key] = _set_lines(d, LootService.set_of(d))
		else:
			var e: Dictionary = _index.get(base_id, {})
			var out := PackedStringArray()
			if e.has("cae"):
				out.append("Cae: " + _short(e.cae, 4))
			var other := PackedStringArray()
			if e.has("tienda"):
				other.append("Lo vende " + _short(e.tienda, 2))
			for k: String in ["receta", "mision"]:
				if e.has(k):
					other.append(_short(e[k], 1))
			if not other.is_empty():
				out.append(" · ".join(other))
			_lines[key] = out
	return _lines[key]

static func all_sources(d: Def) -> String:
	var lines := origin_of(d.item_base,d.id) if d is LegendaryDefinition else origin_of(d.id)
	var full := PackedStringArray()
	if d is ItemDefinition:
		var e: Dictionary = _index.get(d.id,{})
		if LootService.set_of(d):
			full.append_array(lines)
		for category: String in ["cae","tienda","receta","mision"]:
			if e.has(category):
				var prefix: String = {"cae":"Botín de ","tienda":"En venta en "}.get(category,"")
				full.append(prefix + ", ".join(PackedStringArray(e[category])))
	return "\n".join(lines if full.is_empty() else full)

static func _short(names: Array, most: int) -> String:
	var head := ", ".join(PackedStringArray(names.slice(0, most)))
	return head if names.size() <= most else "%s y %d más" % [head, names.size() - most]

static func _note(item: StringName, kind: String, text: String) -> void:
	if not _index.has(item):
		_index[item] = {}
	if not _index[item].has(kind):
		_index[item][kind] = []
	if not _index[item][kind].has(text):
		_index[item][kind].append(text)

## Lo que de verdad puede salir cuando una tabla o una tienda nombra `base` (las versiones por nivel de LootService.tier_of).
static func _versions(base: StringName, shop: bool) -> Array:
	var d := Database.get_def(&"item", base) as ItemDefinition
	if d == null or d.slot == &"" or not d.droppable:
		return [base]
	var family: Array = Database.all(&"item").filter(func(o: ItemDefinition) -> bool:
		return o.slot != &"" and o.droppable and LootService._family(o) == LootService._family(d))
	var out := {}
	for step: ItemDefinition in family:
		var level := step.level_req
		var top := 0
		for o: ItemDefinition in family:
			if o.level_req <= level:
				top = maxi(top, o.level_req)
		var best: Array = family.filter(func(o: ItemDefinition) -> bool: return o.level_req == top).map(func(o: ItemDefinition) -> StringName: return o.id)
		if best.has(base):
			out[base] = true
		elif shop:
			out[best[0]] = true
		else:
			for v: StringName in best:
				out[v] = true
	return out.keys()

static func _zone_name(table_id: StringName) -> String:
	var where: Def = Database.get_def(&"stratum", table_id)
	if where == null and RegionDefinition.playable(table_id):
		where = Database.get_def(&"region", table_id)
	return where.display_name if where else ""

## Quién usa cada tabla de botín, dicho corto. Vacío = nadie la usa.
static func _table_name(t: LootTable) -> String:
	if String(t.id).begins_with("cofre_"):
		return "cofres"
	var users: Array = Database.all(&"enemy").filter(func(e: EnemyDefinition) -> bool: return e.loot_table == t.id)
	if users.is_empty():
		return _zone_name(t.id)
	if users.size() <= 2:
		return ", ".join(PackedStringArray(users.map(func(e: EnemyDefinition) -> String: return e.display_name)))
	if t.id == &"jefe_coloso":
		return ", ".join(PackedStringArray(users.map(func(e: EnemyDefinition) -> String: return e.display_name)))
	return PEOPLE.get(String(t.id), "enemigos")

static func _build_index() -> void:
	for q: QuestDefinition in Database.all(&"quest"):
		var given: Array = (q.rewards.get("items", []) as Array).duplicate()
		for step: QuestStep in q.steps:
			for e: Dictionary in step.effects:
				if e.get("type", "") == "item":
					given.append(e.id)
		for i: Variant in given:
			_note(StringName(i), "mision", "Misión: " + q.display_name)
	for talk: DialogueDefinition in Database.all(&"dialogue"):
		for node: Dictionary in talk.nodes:
			var effects: Array = (node.get("effects", []) as Array).duplicate()
			for o: Dictionary in node.get("options", []):
				effects.append_array(o.get("effects", []))
			for e: Dictionary in effects:
				if e.get("type", "") == "item":
					for npc: NpcDefinition in Database.all(&"npc"):
						if npc.dialogue == talk.id:
							_note(StringName(e.id), "mision", "Charla con " + npc.display_name.get_slice(",", 0))
	for role: String in Trials.TRIALS:
		_note(Trials.TRIALS[role].prize, "mision", "Premio de la prueba de " + role)
	for role: String in LootService.PREFERRED:
		_note(LootService.PREFERRED[role], "mision", "Arma inicial de " + role)
	# Premios que da el código y no los datos (LootService.drop y Expedition).
	_note(&"sello_cenit", "mision", "Desafío semanal de expedición")
	_note(&"mandoble", "cae", "armas, si sos Guerrero")
	_note(&"katana", "cae", "armas, si sos Ninja")
	for e: EnemyDefinition in Database.all(&"enemy"):
		if e.boss and Database.get_def(&"item", StringName("sello_" + e.id)):
			_note(StringName("sello_" + e.id), "cae", e.display_name + " (a veces)")
	for r: RecipeDefinition in Database.all(&"recipe"):
		if r.output_item != &"":
			var job := String(r.profession).replace("herreria", "herrería").replace("construccion", "construcción")
			_note(r.output_item, "receta", "Receta de " + job if job != "" else "Se fabrica")
	for npc: NpcDefinition in Database.all(&"npc"):
		for listed: StringName in npc.stock:
			if listed != LootService.SETS_OF_DAY:
				for v: StringName in _versions(listed, true):
					_note(v, "tienda", npc.display_name.get_slice(",", 0))
	# Primero quién (enemigos), después dónde (zonas).
	var zones: Array = []
	for t: LootTable in Database.all(&"loot"):
		var who := _table_name(t)
		if who == "":
			continue
		if who == _zone_name(t.id):
			zones.append(t)
		else:
			for e: Dictionary in t.entries:
				for v: StringName in _versions(StringName(e.item), false):
					_note(v, "cae", who)
	for t: LootTable in zones:
		for e: Dictionary in t.entries:
			for v: StringName in _versions(StringName(e.item), false):
				_note(v, "cae", _zone_name(t.id))

static func _set_lines(d: ItemDefinition, col: CollectionDefinition) -> PackedStringArray:
	var key := String(col.id).trim_prefix("orden_")
	if String(col.id).begins_with("orden_"):
		if LootService.PREFERRED.has(key.capitalize()):
			return PackedStringArray(["Cae jugando como %s, desde nivel %d." % [key.capitalize(), col.min_level]])
		var zone := _zone_name(StringName(key))
		if zone == "": # región sin escena todavía: cae en su estrato de la expedición
			zone = _zone_name(LootService.stratum_of(StringName(key)))
		return PackedStringArray(["Cae en %s y en sus cofres ocultos, desde nivel %d." % [zone, col.min_level]]) if zone != "" else PackedStringArray()
	var places := LootService.places_of(col.id)
	var out := PackedStringArray(["Cae de enemigos y cofres desde nivel %d%s" % [col.min_level,
		"." if places.is_empty() else ", más en " + _short(Array(places), 3) + "."]])
	var hunters := LootService.hunters_of(col.id)
	var extra := PackedStringArray()
	if not hunters.is_empty():
		extra.append("Lo sueltan más: " + _short(Array(hunters), 2))
	if d.slot != &"arma_principal":
		for npc: NpcDefinition in Database.all(&"npc"):
			if npc.stock.has(LootService.SETS_OF_DAY):
				extra.append("A veces lo vende " + npc.display_name.get_slice(",", 0))
				break
	if not extra.is_empty():
		out.append(" · ".join(extra))
	return out

static func _legendary_lines(leg: LegendaryDefinition) -> PackedStringArray:
	var out := PackedStringArray()
	var who: Array = []
	for source: StringName in leg.sources:
		var e := Database.get_def(&"enemy", source) as EnemyDefinition
		if e:
			who.append(e.display_name)
		elif source == &"cofre":
			who.append("cofres")
	var only: StringName = LootService.ORIGINS.get(leg.id, &"")
	var zone := _zone_name(only)
	# Exclusivo de una región que todavía no está en el juego: al azar no cae.
	if (only == &"" or zone != "") and (not who.is_empty() or leg.sources.is_empty()):
		var line := "Lo suelta " + _short(who, 3) if not who.is_empty() else "Cae de enemigos y cofres"
		if zone != "":
			line += ", solo en " + zone
		out.append("%s, desde nivel %d%s." % [line, leg.min_level, " (muy raro)" if leg.mythic else ""])
	var quests: Array = _index.get(leg.id, {}).get("mision", [])
	if not quests.is_empty():
		out.append(_short(quests, 1))
	return out

func _draw() -> void:
	var px := 74.0
	var box := Rect2(Vector2((size.x - px) / 2.0, 4), Vector2(px, px))
	var on := count > 0
	var color := color_of(id)
	draw_rect(box, Color(UiKit.OBSIDIAN, 0.9))
	var a := box.position
	var b := box.end
	draw_polyline([Vector2(b.x - 12, a.y + 1), a + Vector2.ONE, Vector2(a.x + 1, b.y - 1), b - Vector2.ONE, Vector2(b.x - 1, a.y + 9)], Color(UiKit.BRASS_DIM, 1.0 if on else 0.55), 1.0)
	if on:
		draw_rect(box.grow(-4), Color(color, 0.1))
	if not UiGlyphs.painted(self, UiGlyphs.icon(id), box.get_center() + Vector2(0, -5), px * 0.86, not on):
		var key := id if UiGlyphs.MATERIALS.has(id) else &"fragmento"
		UiGlyphs.stroke(self, UiGlyphs.MATERIALS[key], box.get_center() + Vector2(0, -5), px * 0.27, color if on else Color(UiKit.BRASS_DIM, 0.6), 2.0)
	draw_string(UiKit.bold(), Vector2(a.x, b.y - 7), str(count), HORIZONTAL_ALIGNMENT_RIGHT, px - 8, UiKit.fs(20), UiKit.BONE if on else UiKit.ASH)
	draw_string(UiKit.font(), Vector2(0, px + 4 + UiKit.fs(19)), String(UiKit.RESOURCE_NAMES.get(id, String(id).capitalize())).replace("Fragmento de ", "Frag. de ").replace("Fragmento ", "Frag. "),
		HORIZONTAL_ALIGNMENT_CENTER, size.x, UiKit.fs(18), UiKit.BONE if on else UiKit.ASH)
	if has_focus():
		draw_rect(box.grow(3), UiKit.BONE, false, 2.0)
