class_name CharacterState
extends RefCounted
## Todo lo persistente del personaje. Claves de diccionarios: StringName.

const INVENTORY_SIZE := 40
const STASH_SIZE := 120
const EQUIP_SLOTS: Array[StringName] = [&"arma_principal", &"arma_secundaria", &"cabeza", &"torso", &"manos", &"piernas", &"botas", &"amuleto", &"anillo_1", &"anillo_2"]
const LOADOUT_KEYS: Array[StringName] = [&"q", &"e", &"rapido_1", &"rapido_2", &"rapido_3", &"rapido_4", &"definitiva"]
## Propiedades simples que se guardan tal cual.
const PLAIN: Array[StringName] = [&"name", &"hero_class", &"level", &"xp", &"attr", &"attr_points", &"talents", &"talent_points",
	&"combat_path", &"skill_bar",
	&"resources", &"unsecured", &"runes", &"grimoire", &"loadout", &"professions", &"specialization",
	&"reputation", &"quests", &"decisions", &"collections", &"recipes", &"pity", &"last_shrine", &"house", &"stats_log", &"consumables", &"mount", &"look",
	&"configs", &"config", &"damage_log"]

var name: String = "Sin nombre"
var hero_class := ""
var combat_path := ""
var level: int = 1
var xp: int = 0
var attr: Dictionary = {&"vitalidad": 0, &"intelecto": 0, &"destreza": 0, &"voluntad": 0, &"fortaleza": 0}
var attr_points: int = 0
var talents: Dictionary = {}
var talent_points: int = 0
## oro madera mineral esencia fragmento_runa fragmento_<elem> hierba … (total, incluye lo no asegurado).
var resources: Dictionary = {&"oro": 0, &"madera": 0, &"mineral": 0, &"esencia": 0, &"fragmento_runa": 0}
## Parte de resources en riesgo durante una expedición.
var unsecured: Dictionary = {}
var inventory: Array[ItemInstance] = []
var stash: Array[ItemInstance] = []
## ranura -> ItemInstance
var equipment: Dictionary = {}
var runes: Array = []
## spell_key -> {casts, kills, discovered_at}
var grimoire: Dictionary = {}
var loadout: Dictionary = {}
const BAR_COUNT := 5
const BAR_SIZE := 6
const FIRST_ACTIONS := [&"habilidad_q", &"habilidad_e", &"rapido_1", &"rapido_2", &"rapido_3", &"rapido_4"]

static func action_at(index: int) -> StringName:
	return FIRST_ACTIONS[index] if index < BAR_SIZE else StringName("tecnica_%d" % (index + 1))

static func slot_at(index: int) -> StringName:
	var base := LOADOUT_KEYS[index % BAR_SIZE]
	return base if index < BAR_SIZE else StringName("barra_%d_%s" % [1 + floori(index / 6.0), base])

## Botones de las barras 2 a 5, después de los de PlayerCommand.
const BAR_BITS := ((1 << (BAR_COUNT - 1) * BAR_SIZE) - 1) << 18

# La barra elegida solo selecciona el grupo que se edita en el grimorio.
var skill_bar: int = 0

func bar_slot(base: StringName) -> StringName:
	if skill_bar == 0 or base == &"definitiva":
		return base
	return StringName("barra_%d_%s" % [skill_bar + 1, base])

func can_use_bars() -> bool:
	return hero_class != "" and GameSession.stats.has_flag(&"ranuras_rapidas")

func select_bar(index: int) -> void:
	if index < 0 or index >= BAR_COUNT or index == skill_bar:
		return
	if index != 0 and not can_use_bars():
		return
	skill_bar = index
	EventBus.loadout_changed.emit()

var professions: Dictionary = {
	&"herreria": {&"level": 1, &"xp": 0}, &"encantamiento": {&"level": 1, &"xp": 0},
	&"alquimia": {&"level": 1, &"xp": 0}, &"construccion": {&"level": 1, &"xp": 0}}
var specialization: StringName
var reputation: Dictionary = {&"orden_sello": 0, &"circulo_vacio": 0, &"liga_artesanos": 0}
## id -> {state: activa|completada|eleccion, step, progress}
var quests: Dictionary = {}
var decisions: Dictionary = {}
var collections: Dictionary = {}
## Recetas aprendidas por recompensa (world flags aparte).
var recipes: Array = []
## Accesos rápidos de consumibles (teclas consumible_1..3): id de objeto o "".
var consumables: Array = [&"", &"", &""]
## Montura elegida (Mounts.IDS).
var mount: StringName
## Cara, pelo, barba y color (ver Rostro).
var look: Dictionary = {&"cara": &"teo", &"pelo": &"pelo_corto", &"barba": &"", &"color": &"castano_oscuro"}
## Configuraciones guardadas (ConfigService) y cuál está puesta (-1 = ninguna).
var configs: Array = []
var config: int = -1
## Daño total por técnica (DamageLog).
var damage_log: Dictionary = {}
var pity: int = 0
var last_shrine: StringName
## {pieces: [{id, pos:[x,y,z], rot}], storage: {}}
var house: Dictionary = {&"pieces": [], &"storage": {}}
var stats_log: Dictionary = {&"muertes": 0, &"tiempo": 0, &"enemigos": 0}

func to_dict() -> Dictionary:
	var d := {}
	for p in PLAIN:
		d[String(p)] = JsonUtil.to_json(get(p))
	d["inventory"] = JsonUtil.to_json(inventory)
	d["stash"] = JsonUtil.to_json(stash)
	d["equipment"] = JsonUtil.to_json(equipment)
	return d

static func from_dict(d: Dictionary) -> CharacterState:
	var c := CharacterState.new()
	for p in PLAIN:
		var key := String(p)
		if not d.has(key) or d[key] == null:
			continue
		var cur: Variant = c.get(p)
		var v: Variant = JsonUtil.from_json(d[key])
		match typeof(cur):
			TYPE_DICTIONARY:
				if v is Dictionary:
					(cur as Dictionary).merge(v, true)
			TYPE_ARRAY:
				if v is Array:
					(cur as Array).assign(v)
			TYPE_INT:
				c.set(p, int(v))
			TYPE_STRING:
				c.set(p, String(d[key]))
			TYPE_STRING_NAME:
				c.set(p, StringName(str(v)))
	if c.skill_bar < 0 or c.skill_bar >= BAR_COUNT:
		c.skill_bar = 0
	c.runes = c.runes.map(func(r: Variant) -> StringName: return StringName(r))
	c.recipes = c.recipes.map(func(r: Variant) -> StringName: return StringName(r))
	c.consumables = range(3).map(func(i: int) -> StringName: return StringName(c.consumables[i]) if i < c.consumables.size() else &"")
	for k: StringName in c.loadout:
		c.loadout[k] = StringName(c.loadout[k])
	for k: StringName in c.look:
		c.look[k] = StringName(str(c.look[k]))
	for k: StringName in c.decisions:
		if c.decisions[k] is String:
			c.decisions[k] = StringName(c.decisions[k])
	for q: StringName in c.quests:
		c.quests[q][&"state"] = StringName(c.quests[q].get(&"state", "activa"))
	for e: Variant in d.get("inventory", []):
		c.inventory.append(ItemInstance.from_dict(e))
	for e: Variant in d.get("stash", []):
		c.stash.append(ItemInstance.from_dict(e))
	var eq: Dictionary = d.get("equipment", {})
	for slot: String in eq:
		c.equipment[StringName(slot)] = ItemInstance.from_dict(eq[slot])
	return c
