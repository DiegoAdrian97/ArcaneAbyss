extends Node
## Autoload Database: carga data/ y responde por kind + id.

const DATA_DIR := "res://data"
const KINDS: Array[StringName] = [&"spell", &"rune", &"item", &"affix", &"enemy", &"loot", &"talent", &"recipe", &"quest",
	&"dialogue", &"npc", &"region", &"stratum", &"status", &"legendary", &"milestone", &"modifier", &"piece", &"collection"]

var _defs: Dictionary[StringName, Dictionary] = {}
var _load_errors: PackedStringArray = []

func _init() -> void:
	reload()

func reload() -> void:
	_defs.clear()
	_load_errors.clear()
	for k in KINDS:
		_defs[k] = {}
	_load_dir(DATA_DIR)

func _load_dir(dir: String) -> void:
	for f: String in ResourceLoader.list_directory(dir):
		var path := dir.path_join(f)
		if f.ends_with("/"):
			_load_dir(path.trim_suffix("/"))
		elif f.get_extension() in ["tres", "res"]:
			var r := load(path)
			if r is Def:
				register(r)
			elif r == null:
				_load_errors.append("no carga: " + path)

func register(def: Def) -> void:
	var kind := def.def_kind()
	if not _defs.has(kind):
		_load_errors.append("kind desconocido: " + def.resource_path)
		return
	if def.id == &"":
		_load_errors.append("sin id: " + def.resource_path)
	elif _defs[kind].has(def.id):
		_load_errors.append("id duplicado %s/%s" % [kind, def.id])
	_defs[kind][def.id] = def

func get_def(kind: StringName, id: StringName) -> Resource:
	return _defs.get(kind, {}).get(id)

## En orden de id (determinista).
func all(kind: StringName) -> Array:
	var table: Dictionary = _defs.get(kind, {})
	var ids: Array = table.keys()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return ids.map(func(i: StringName) -> Resource: return table[i])

## Errores de carga y referencias rotas.
func validate() -> PackedStringArray:
	var out := _load_errors.duplicate()
	for d: ItemDefinition in all(&"item"):
		if d.collection != &"":
			_ref(out, d, &"collection", d.collection)
	for d: LegendaryDefinition in all(&"legendary"):
		_ref(out, d, &"item", d.item_base)
	for d: CollectionDefinition in all(&"collection"):
		for p in d.pieces:
			if get_def(&"item", p) == null and get_def(&"legendary", p) == null:
				out.append("%s: pieza rota %s" % [d.id, p])
	for d: EnemyDefinition in all(&"enemy"):
		if d.loot_table != &"":
			_ref(out, d, &"loot", d.loot_table)
		for s in d.summons:
			_ref(out, d, &"enemy", s)
	for d: LootTable in all(&"loot"):
		for e: Dictionary in d.entries:
			_ref(out, d, &"item", StringName(e.get("item", "")))
	for d: TalentDefinition in all(&"talent"):
		for r in d.requires:
			_ref(out, d, &"talent", r)
	for d: RecipeDefinition in all(&"recipe"):
		if d.input_item != &"":
			_ref(out, d, &"item", d.input_item)
		if d.output_item != &"":
			_ref(out, d, &"item", d.output_item)
		if d.output_rune != &"":
			_ref(out, d, &"rune", d.output_rune)
	for d: QuestDefinition in all(&"quest"):
		for p in d.prerequisites:
			_ref(out, d, &"quest", p)
		if d.giver != &"":
			_ref(out, d, &"npc", d.giver)
		for i: String in d.rewards.get("items", []):
			if StringName(i) not in LootService.GIFTS and get_def(&"legendary", StringName(i)) == null: # un premio puede ser un legendario con nombre
				_ref(out, d, &"item", StringName(i))
	for d: NpcDefinition in all(&"npc"):
		if d.dialogue != &"":
			_ref(out, d, &"dialogue", d.dialogue)
		for i in d.stock:
			if i == LootService.SETS_OF_DAY:
				continue
			_ref(out, d, &"item", i)
	for d: DialogueDefinition in all(&"dialogue"):
		var ids := {}
		for n: Dictionary in d.nodes:
			ids[String(n.get("id", ""))] = true
		for n: Dictionary in d.nodes:
			for o: Dictionary in n.get("options", []):
				var next := String(o.get("next", ""))
				if next != "" and not ids.has(next):
					out.append("%s: nodo roto %s" % [d.id, next])
	for d: StratumDefinition in all(&"stratum"):
		if d.boss != &"":
			_ref(out, d, &"enemy", d.boss)
		if d.loot_table != &"":
			_ref(out, d, &"loot", d.loot_table)
	return out

func _ref(out: PackedStringArray, from: Def, kind: StringName, id: StringName) -> void:
	if get_def(kind, id) == null:
		out.append("%s/%s: referencia rota %s/%s" % [from.def_kind(), from.id, kind, id])
