class_name CraftingService
extends RefCounted
## Recetas, mejora, reforja de afijos, reparación y oficios. Errores como StringName ("" = ok).

const PROFESSIONS: Array[StringName] = [&"herreria", &"encantamiento", &"alquimia", &"construccion"]
const SPECIAL_DISCOUNT := 0.75
## Herrero tras devolverle las herramientas (flag descuento_bram).
const BRAM_DISCOUNT := 0.85

static func profession_level(prof: StringName) -> int:
	return int(GameSession.character.professions.get(prof, {}).get(&"level", 1))

static func add_profession_xp(prof: StringName, xp: int) -> void:
	var p: Dictionary = GameSession.character.professions.get(prof, {})
	if p.is_empty():
		return
	p[&"xp"] += xp
	while p[&"level"] < Formulas.MAX_PROFESSION and p[&"xp"] >= Formulas.profession_xp_to_next(p[&"level"]):
		p[&"xp"] -= Formulas.profession_xp_to_next(p[&"level"])
		p[&"level"] += 1
		EventBus.toast.emit("%s nivel %d" % [String(prof).capitalize(), p[&"level"]], &"bien")

## Oro que cuesta pasar a otra especialización (la primera es gratis).
static func specialization_cost() -> int:
	if GameSession.character.specialization == &"":
		return 0
	return 500 * (int(GameSession.character.stats_log.get(&"cambios_especializacion", 0)) + 1)

## Solo en la aldea. false = no se pudo (lugar, oro u oficio inválido).
static func set_specialization(prof: StringName) -> bool:
	if not PROFESSIONS.has(prof):
		return false
	var c := GameSession.character
	if c.specialization == prof:
		return true
	if not TalentService.can_respec() or not GameSession.spend_resources({&"oro": specialization_cost()}):
		return false
	if c.specialization != &"":
		c.stats_log[&"cambios_especializacion"] = int(c.stats_log.get(&"cambios_especializacion", 0)) + 1
	c.specialization = prof
	return true

static func _smith_mult(prof: StringName) -> float:
	return BRAM_DISCOUNT if prof == &"herreria" and GameSession.flag(&"descuento_bram", false) else 1.0

## Costo real (especialización: −25 %).
static func effective_cost(cost: Dictionary, prof: StringName) -> Dictionary:
	var out := {}
	var special := GameSession.character.specialization == prof
	for id: StringName in cost:
		out[id] = ceili(cost[id] * (SPECIAL_DISCOUNT if special else 1.0) * _smith_mult(prof))
	return out

static func is_unlocked(r: RecipeDefinition) -> bool:
	return r.unlock_flag == &"" or bool(GameSession.flag(r.unlock_flag, false)) or GameSession.character.recipes.has(r.id)

## station "" = no se exige estación. uid = objeto base elegido a mano.
static func can_craft(recipe_id: StringName, station: StringName = &"", uid: String = "") -> StringName:
	var r := Database.get_def(&"recipe", recipe_id) as RecipeDefinition
	if r == null:
		return &"no_existe"
	if not is_unlocked(r):
		return &"bloqueada"
	if station != &"" and r.station != &"" and r.station != station:
		return &"estacion"
	if profession_level(r.profession) < r.level_req:
		return &"nivel_oficio"
	if r.output_rune != &"" and GameSession.character.runes.has(r.output_rune):
		return &"ya_conocida"
	if r.input_item != &"" and _input(r, uid) == null:
		return &"falta_objeto"
	if not GameSession.can_afford(effective_cost(r.cost, r.profession)):
		return &"recursos"
	if r.output_item != &"" and r.input_item == &"" and GameSession.character.inventory.size() >= CharacterState.INVENTORY_SIZE:
		return &"inventario_lleno"
	return &""

## Objeto base a consumir: nunca legendario, mítico ni favorito (los equipados no están en el inventario).
## Sin uid, el de menor rareza y mejora.
static func _input(r: RecipeDefinition, uid: String = "") -> ItemInstance:
	var best: ItemInstance = null
	for it: ItemInstance in GameSession.character.inventory:
		if it.base_id != r.input_item or it.favorite or it.legendary_id != &"" or it.rarity in [&"conjunto", &"legendario", &"mitico"]:
			continue
		if uid != "":
			if it.uid == uid:
				return it
		elif best == null or _worth(it) < _worth(best):
			best = it
	return best

static func _worth(it: ItemInstance) -> int:
	return Formulas.RARITIES.find(it.rarity) * 100 + it.upgrade

static func craft(recipe_id: StringName, station: StringName = &"", rng: RandomNumberGenerator = null, uid: String = "") -> StringName:
	var err := can_craft(recipe_id, station, uid)
	if err != &"":
		return err
	var r := Database.get_def(&"recipe", recipe_id) as RecipeDefinition
	var source: ItemInstance = _input(r, uid) if r.input_item != &"" else null
	GameSession.spend_resources(effective_cost(r.cost, r.profession))
	if source:
		InventoryService.remove(source.uid, 1)
	if r.output_rune != &"":
		GameSession.unlock_rune(r.output_rune)
	if r.output_item != &"":
		var level := source.level if source else GameSession.character.level
		var it := LootService.make_item(r.output_item, level, r.output_rarity, rng)
		it.count = r.output_count
		var d := it.definition()
		if d.slot != &"":
			if source:
				it.upgrade = source.upgrade
			if GameSession.character.specialization == r.profession:
				it.upgrade = mini(Formulas.MAX_UPGRADE, it.upgrade + 1)
		InventoryService.add(it)
	add_profession_xp(r.profession, r.xp)
	QuestService.notify(&"craft", r.output_item if r.output_item != &"" else r.id, 1, [r.id])
	return &""

static func runes(it: ItemInstance) -> Array:
	match it.definition().slot:
		&"arma_principal": return [&"dano_arma_pct", &"poder_magico"]
		&"arma_secundaria": return [&"dano_arma_pct", &"critico_dano"] if it.definition().category == &"daga" else [&"armadura", &"vida_max"]
		&"torso", &"botas", &"manos", &"piernas", &"cabeza", &"hombros", &"cintura": return [&"armadura", &"vida_max"]
	return []

static func enchant(uid: String, stat: StringName) -> StringName:
	var it := InventoryService.find(uid)
	if not it or stat not in runes(it) or stat == it.enchant:
		return &"no_existe"
	if not GameSession.spend_resources({&"oro": 50 + it.level * 5}):
		return &"recursos"
	it.enchant = stat
	add_profession_xp(&"encantamiento", 12)
	_notify_item(uid)
	return &""

static func upgrade(uid: String) -> StringName:
	var it := InventoryService.find(uid)
	if it == null or it.definition().slot == &"":
		return &"no_existe"
	if it.upgrade >= Formulas.MAX_UPGRADE:
		return &"maximo"
	if not GameSession.spend_resources(effective_cost(Formulas.upgrade_cost(it.upgrade, it.level), &"herreria")):
		return &"recursos"
	it.upgrade += 1
	add_profession_xp(&"herreria", 15 * it.upgrade)
	_notify_item(uid)
	return &""

## Cambia un afijo por otro al azar.
static func reroll(uid: String, index: int, rng: RandomNumberGenerator = null) -> StringName:
	var it := InventoryService.find(uid)
	if it == null or index < 0 or index >= it.affixes.size():
		return &"no_existe"
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var used: Array = []
	for i in it.affixes.size():
		used.append((Database.get_def(&"affix", it.affixes[i].id) as AffixDefinition).stat)
	var rolled := LootService.roll_affixes(it.definition(), it.level, 1, rng, used)
	if rolled.is_empty():
		return &"sin_opciones"
	if not GameSession.spend_resources(effective_cost(Formulas.reroll_cost(it.level, it.rerolls), &"encantamiento")):
		return &"recursos"
	it.affixes[index] = rolled[0]
	it.rerolls += 1
	add_profession_xp(&"encantamiento", 20)
	_notify_item(uid)
	return &""

static func repair_cost(it: ItemInstance) -> int:
	var d := it.definition()
	return ceili(Formulas.repair_cost(it.buy_price(), it.durability, d.max_durability) * _smith_mult(&"herreria"))

static func repair(uid: String) -> StringName:
	var it := InventoryService.find(uid)
	if it == null:
		return &"no_existe"
	var cost := repair_cost(it)
	if cost == 0:
		return &"sano"
	if not GameSession.spend_resources({&"oro": cost}):
		return &"recursos"
	it.durability = it.definition().max_durability
	_notify_item(uid)
	return &""

static func repair_all_cost() -> int:
	var total := 0
	for it: ItemInstance in GameSession.character.equipment.values() + GameSession.character.inventory:
		total += repair_cost(it)
	return total

static func repair_all() -> StringName:
	for it: ItemInstance in GameSession.character.equipment.values() + GameSession.character.inventory:
		if repair_cost(it) > 0:
			var err := repair(it.uid)
			if err != &"":
				return err
	return &""

static func _notify_item(uid: String) -> void:
	for slot: StringName in GameSession.character.equipment:
		if GameSession.character.equipment[slot].uid == uid:
			EventBus.equipment_changed.emit(slot)
	EventBus.inventory_changed.emit()
