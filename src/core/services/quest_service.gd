extends Node
## Autoload QuestService. Estado en character.quests[id] = {state: activa|eleccion|completada, step, progress}.
##
## Objetivos (QuestStep.type): talk reach kill collect interact cast craft equip tutorial_action boss choice skill.
## skill: técnica de clase, "[baja:]<técnica|rama>[@herido|@sigilo|@<estado del blanco>]"; cuenta impactos, o bajas con "baja:".
## reach/kill/collect/cast/equip/talk/skill se detectan solos; interact y tutorial_action: llamar notify().
## Efectos (diálogos y pasos): [{type: quest_start|quest_skip|choice|flag|reputation|resource|item|item_remove|rune|xp|notify|open, id, value}] (flag sin value = true).
## Condiciones: [{type: quest_state|quest_step|flag|level_min|rune|reputation_min|decision|resource_min|can_start, id, value, not}].

const Trials := preload("res://src/world/tutorial/trials.gd")
## Pasos de m2 antes de sacar la forja, el primer lanzamiento y los frascos (para partidas viejas).
const M2_OLD: Array[StringName] = [&"llegar", &"cazar", &"tocar", &"crear_hechizo", &"lanzar", &"elementos", &"informar"]

## Orden de un diálogo para la prueba de clase: empezar, rama u omitir.
signal trial_requested(what: StringName)

## Indicación fija de la prueba de clase ("" = nada). La pinta HudConsejos, una sola y grande.
var guide := ""

var _c: CharacterState:
	get:
		return Coop.story.sheet if Coop.story.following() else GameSession.character

func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.level_up.connect(func(level: int) -> void:
		if level >= SpellFactory.Kit.PATH_LEVEL and state(&"elegir_rama") == &"":
			start(&"elegir_rama"))
	EventBus.region_entered.connect(func(id: StringName) -> void: notify(&"reach", id))
	EventBus.poi_discovered.connect(func(id: StringName) -> void: notify(&"reach", id))
	EventBus.shrine_activated.connect(func(id: StringName) -> void: notify(&"reach", id))
	EventBus.dialogue_requested.connect(func(npc: StringName, _d: StringName) -> void:
		notify.call_deferred(&"talk", npc)
		if npc == &"ysra": # hablarle cuenta, elijas lo que elijas
			notify.call_deferred(&"tutorial_action", &"hablar"))
	EventBus.spell_cast.connect(_on_spell_cast)
	EventBus.actor_damaged.connect(_on_damaged)
	EventBus.resource_changed.connect(func(id: StringName, _t: int, delta: int) -> void:
		if delta > 0:
			notify(&"collect", id, delta))
	EventBus.item_looted.connect(func(it: ItemInstance) -> void: notify(&"collect", it.base_id, it.count))
	EventBus.equipment_changed.connect(_on_equipment)

func state(id: StringName) -> StringName:
	return _c.quests.get(id, {}).get(&"state", &"")

func active_quests() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in _c.quests:
		if state(id) != &"completada":
			out.append(id)
	return out

func current_step(id: StringName) -> QuestStep:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	if q == null or state(id) != &"activa":
		return null
	var i: int = _c.quests[id][&"step"]
	if i >= q.steps.size():
		return null
	var step: QuestStep = q.steps[i]
	if id == &"m1_despertar" and step.id == &"agarrar" and LootService.PREFERRED.has(_c.hero_class):
		var intro := step.duplicate() as QuestStep
		var weapon := Database.get_def(&"item", LootService.PREFERRED[_c.hero_class]) as ItemDefinition
		intro.text = "Agarrá las dos dagas de la mesa" if _c.hero_class == "Asesino" else "Agarrá de la mesa: " + weapon.display_name
		return intro
	if step.type == &"skill" and _off_path(q):
		var off := step.duplicate() as QuestStep
		off.text = "[Sin la rama %s no cuenta] %s" % [q.path, step.text]
		off.hint = "Activá %s en el Grimorio, pestaña Especialización, para que este paso avance." % q.path
		return off
	return step

func _off_path(q: QuestDefinition) -> bool:
	return q.path != "" and SpellFactory.Kit.path_for(_c) != q.path

func progress(id: StringName) -> int:
	return int(_c.quests.get(id, {}).get(&"progress", 0))

## Falso hasta terminar u omitir la prueba de clase: mientras tanto nadie ofrece otra cosa.
func tutorial_done() -> bool:
	return not GameSession.flag(&"tutorial_pendiente", false)

func finish_tutorial() -> void:
	if Coop.story.following():
		return
	if tutorial_done():
		return
	# Quien omite no queda desarmado: la primera técnica va sola a la Q.
	if Trials.TRIALS.has(_c.hero_class) and StringName(_c.loadout.get(&"q", &"")) == &"":
		_c.loadout[&"q"] = SpellFactory.Kit.key(_c.hero_class, 0)
		EventBus.loadout_changed.emit()
	GameSession.set_flag(&"tutorial_pendiente", false)
	check_auto_start()

func can_start(id: StringName) -> bool:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	if q == null or (id != &"m1_despertar" and not tutorial_done()):
		return false
	if id == &"elegir_rama" and (not SpellFactory.Kit.PATHS.has(_c.hero_class) or SpellFactory.Kit.path_for(_c) != ""):
		return false
	var s := state(id)
	if s != &"" and not (q.repeatable and s == &"completada"):
		return false
	if _c.level < q.min_level or _off_path(q):
		return false
	return q.prerequisites.all(func(p: StringName) -> bool: return state(p) == &"completada")

func start(id: StringName) -> bool:
	if Coop.story.following():
		return Coop.story.command("start",{"id":String(id)})
	if not can_start(id):
		return false
	_c.quests[id] = {&"state": &"activa", &"step": 0, &"progress": 0}
	if id == &"m1_despertar":
		GameSession.set_flag(&"m1_v2", true)
	elif id == &"m2_fractura":
		GameSession.set_flag(&"m2_v2", true)
	if (Database.get_def(&"quest", id) as QuestDefinition).main: # la historia va primera en el seguimiento
		var rest := _c.quests.duplicate()
		_c.quests.clear()
		_c.quests[id] = rest[id]
		_c.quests.merge(rest)
	EventBus.quest_started.emit(id)
	_enter_step(id)
	return true

func check_auto_start() -> void:
	if Coop.story.following():
		return
	ClassTrial.restore_loan()
	_migrate_inicio() # antes que el Despertar: terminarlo ya no puede arrancar m2 solo
	_migrate_m2()
	_migrate_despertar()
	for q: QuestDefinition in Database.all(&"quest"):
		if not q.auto_start:
			continue
		# La historia no manda a una región que esta versión no tiene; al llegar, la misión arranca sola.
		var ready := RegionDefinition.playable(q.region)
		if state(q.id) == &"" and ready:
			start(q.id)
		elif not ready and _c.quests.get(q.id) == {&"state": &"activa", &"step": 0, &"progress": 0}:
			_c.quests.erase(q.id)

## Una vez por partida: ¿le falta el tutorial? Quien ya andaba por m2 o por el nivel 3, no.
func _migrate_inicio() -> void:
	if GameSession.flag(&"inicio_v2", false) or not Trials.TRIALS.has(_c.hero_class):
		return
	GameSession.set_flag(&"inicio_v2", true)
	# Los primeros pasos corren el índice guardado de una prueba a medias.
	var at := int(GameSession.flag(&"prueba_paso", 0))
	if at > 0:
		GameSession.set_flag(&"prueba_paso", at + (5 if _c.hero_class == "Ninja" else 4))
	if not (GameSession.flag(&"prueba_hecha", false) or GameSession.flag(&"prueba_omitida", false) \
			or state(&"m2_fractura") != &"" or _c.level >= 3):
		GameSession.set_flag(&"tutorial_pendiente", true)

## Quien estaba en un paso borrado de m2 pasa al siguiente que existe.
func _migrate_m2() -> void:
	if state(&"m2_fractura") != &"activa" or GameSession.flag(&"m2_v2", false):
		return
	GameSession.set_flag(&"m2_v2", true)
	var old: int = _c.quests[&"m2_fractura"][&"step"]
	var steps := (Database.get_def(&"quest", &"m2_fractura") as QuestDefinition).steps
	for i in range(old, M2_OLD.size()):
		for n in steps.size():
			if (steps[n] as QuestStep).id == M2_OLD[i]:
				if n != old:
					_c.quests[&"m2_fractura"][&"step"] = n
					_c.quests[&"m2_fractura"][&"progress"] = 0
					_enter_step(&"m2_fractura")
				return

## Partidas a medias del Despertar largo (11 pasos): los primeros se corresponden y, con el arma en la mano, ya terminó.
func _migrate_despertar() -> void:
	if state(&"m1_despertar") != &"activa" or GameSession.flag(&"m1_v2", false):
		return
	GameSession.set_flag(&"m1_v2", true)
	var old: int = _c.quests[&"m1_despertar"][&"step"]
	if old >= 5:
		_finish(&"m1_despertar")
		return
	_c.quests[&"m1_despertar"][&"step"] = [0, 1, 2, 2, 3][old]
	_c.quests[&"m1_despertar"][&"progress"] = 0
	_enter_step(&"m1_despertar")

## Arma de la clase (y escudo o armadura), una sola vez. Sin clase, lo que dice el paso.
func _give_weapon() -> void:
	if GameSession.flag(&"m1_espada", false):
		return
	GameSession.set_flag(&"m1_espada", true)
	if not LootService.PREFERRED.has(_c.hero_class):
		for s: QuestStep in (Database.get_def(&"quest", &"m1_despertar") as QuestDefinition).steps:
			if s.id == &"agarrar":
				apply_effects(s.effects)
		return
	_give_item(LootService.PREFERRED[_c.hero_class])
	if _c.hero_class == "Asesino":
		var second := LootService.make_item(&"daga_hierro")
		_hand_over(second)
		InventoryService.equip(second.uid)
	_give_item(&"escudo_madera") # a quien no lleva escudo se le da una pechera
	GameSession.set_flag(&"m1_escudo", true)

## Omitir (tutorial): completa sin pasos, con recompensas.
func skip(id: StringName) -> bool:
	if Coop.story.following():
		return false
	var q := Database.get_def(&"quest", id) as QuestDefinition
	if q == null or not q.skippable:
		return false
	if state(id) == &"" and not start(id):
		return false
	if state(id) != &"activa":
		return false
	if id == &"m1_despertar":
		_give_weapon()
	_finish(id)
	return true

const CONTRACT_XP := 0.2 ## Parte del nivel actual que paga un contrato, como mínimo.

func notify(type: StringName, target: StringName, count: int = 1, tags: Array = []) -> void:
	if Coop.story.following():
		Coop.story.forward_action(type,target)
		return
	if count <= 0:
		return
	# Durante el Despertar todo lo que hagas antes de tiempo queda anotado.
	if type == &"tutorial_action" and state(&"m1_despertar") == &"activa":
		var key := StringName("tut_" + target)
		GameSession.world.flags[key] = int(GameSession.flag(key, 0)) + count
		if target == &"agarrar":
			_give_weapon()
	for id: StringName in active_quests():
		var s := current_step(id)
		if s == null or s.type != type:
			continue
		if s.target != &"" and s.target != &"any" and s.target != target and not tags.has(s.target):
			continue
		if type == &"skill" and _off_path(Database.get_def(&"quest", id)):
			continue
		_c.quests[id][&"progress"] += count
		if _c.quests[id][&"progress"] >= s.count:
			_advance(id)
		else:
			EventBus.quest_updated.emit(id)

## Resuelve un paso type=choice. Queda registrado en character.decisions[quest_id].
func choose(id: StringName, option_id: StringName) -> bool:
	if Coop.story.following():
		return Coop.story.command("choose",{"id":String(id),"option":String(option_id)})
	var s := current_step(id)
	if s == null or s.type != &"choice":
		return false
	for o: Dictionary in s.options:
		if StringName(o.get("id", "")) == option_id:
			_c.decisions[id] = option_id
			_give(o.get("rewards", {}))
			apply_effects(o.get("effects", []))
			_advance(id)
			return true
	return false

## Recompensa a elegir (estado "eleccion").
func claim_reward(id: StringName, choice_id: StringName) -> bool:
	if Coop.story.following():
		return Coop.story.command("claim",{"id":String(id),"option":String(choice_id)})
	if state(id) != &"eleccion":
		return false
	var q := Database.get_def(&"quest", id) as QuestDefinition
	for o: Dictionary in q.reward_choices:
		if StringName(o.get("id", "")) == choice_id:
			_c.decisions[StringName(id + ":recompensa")] = choice_id
			_give(o.get("rewards", {}))
			_complete(id)
			return true
	return false

func _advance(id: StringName) -> void:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	var done: QuestStep = q.steps[_c.quests[id][&"step"]]
	_c.quests[id][&"step"] += 1
	_c.quests[id][&"progress"] = 0
	if id == &"m1_despertar" and done.id == &"agarrar":
		_give_weapon()
	else:
		apply_effects(done.effects)
	if state(id) != &"activa":
		return
	if _c.quests[id][&"step"] >= q.steps.size():
		_finish(id)
	else:
		EventBus.quest_updated.emit(id)
		_enter_step(id)

## Objetivos de estado que ya pueden estar cumplidos al llegar al paso.
func _enter_step(id: StringName) -> void:
	var s := current_step(id)
	if s == null:
		return
	if s.hint != "":
		EventBus.tutorial_hint.emit.call_deferred(s.id)
	# Lo que se hizo antes de que el paso lo pidiera (cofre, sala, jefe) cuenta igual.
	var done_before: bool = s.type in [&"interact", &"boss"] and GameSession.world.opened.has(s.target)
	var early := 0
	if id == &"m1_despertar" and s.type == &"tutorial_action":
		early = int(GameSession.flag(StringName("tut_" + s.target), 0))
	if done_before or early >= s.count:
		_advance(id)
	elif early > 0:
		_c.quests[id][&"progress"] = early
	elif s.type == &"collect":
		var have := maxi(GameSession.resource(s.target), InventoryService.count_of(s.target))
		if have > 0:
			_c.quests[id][&"progress"] = mini(have, s.count)
			if have >= s.count:
				_advance(id)
	elif s.type == &"reach" and (Database.get_def(&"quest", id) as QuestDefinition).path == "" and (GameSession.world.pois.has(s.target) or GameSession.world.shrines.has(s.target) or GameSession.world.region == s.target):
		_advance(id)
	elif s.type == &"equip":
		for slot: StringName in _c.equipment:
			var it: ItemInstance = _c.equipment[slot]
			if it and (s.target in [&"", &"any", slot, it.base_id] or (it.definition() and it.definition().category == s.target)):
				_advance(id)
				return

func _finish(id: StringName) -> void:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	if q.reward_choices.is_empty():
		_complete(id)
	else:
		_c.quests[id][&"state"] = &"eleccion"
		EventBus.quest_updated.emit(id)

func _complete(id: StringName) -> void:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	_c.quests[id][&"state"] = &"completada"
	_give(pay(q))
	EventBus.quest_completed.emit(id)
	check_auto_start()

## Lo que paga hoy. Un contrato repetido no deja de servir porque hayas crecido.
func pay(q: QuestDefinition) -> Dictionary:
	if not q.repeatable:
		return q.rewards
	var out := q.rewards.duplicate()
	out["xp"] = maxi(int(out.get("xp", 0)), roundi(Formulas.xp_to_next(_c.level) * CONTRACT_XP))
	return out

## {xp, resources:{}, items:[], runes:[], reputation:{}, flags:{}, recipes:[]}
func _give(rewards: Dictionary) -> void:
	if rewards.has("xp"):
		GameSession.grant_xp(int(rewards.xp))
	var res: Dictionary = rewards.get("resources", {})
	for r: Variant in res:
		GameSession.add_resource(StringName(r), int(res[r]), true)
	for i: Variant in rewards.get("items", []):
		_give_item(StringName(i))
	for r: Variant in rewards.get("runes", []):
		GameSession.unlock_rune(StringName(r))
	var rep: Dictionary = rewards.get("reputation", {})
	for f: Variant in rep:
		add_reputation(StringName(f), int(rep[f]))
	var flags: Dictionary = rewards.get("flags", {})
	for k: Variant in flags:
		GameSession.set_flag(StringName(k), flags[k])
	for r: Variant in rewards.get("recipes", []):
		if not _c.recipes.has(StringName(r)):
			_c.recipes.append(StringName(r))

## id de objeto o de legendario. Si no entra en el inventario, va al baúl.
## "conjunto", "abismo" y "abismo_entero": ver LootService.GIFTS.
func _give_item(id: StringName) -> void:
	if id == &"escudo_madera" and state(&"m1_despertar") == &"activa" and not SpellFactory.Kit.accepts(_c.hero_class, &"escudo"):
		id = &"cuero_torso_0"
	if id in LootService.GIFTS:
		var reward := LootService.quest_roll(id, _c.level, LootService.seeded(randi()))
		if reward:
			_hand_over(reward)
		return
	var leg := Database.get_def(&"legendary", id) as LegendaryDefinition
	var it: ItemInstance
	if leg:
		it = LootService.make_item(leg.item_base, _c.level, &"mitico" if leg.mythic else &"legendario", null, id)
	else:
		it = LootService.make_item(id, _c.level)
	if it:
		_hand_over(it)

func _hand_over(it: ItemInstance) -> void:
	var uid := it.uid
	if not InventoryService.loot(it):
		_c.stash.append(it)
	elif not _c.equipment.has(&"arma_principal") and InventoryService.target_slot(it) == &"arma_principal":
		InventoryService.equip(uid) # la primera arma va directo a la mano

func add_reputation(faction: StringName, delta: int) -> void:
	_c.reputation[faction] = int(_c.reputation.get(faction, 0)) + delta
	EventBus.reputation_changed.emit(faction, _c.reputation[faction])

func apply_effects(effects: Array) -> void:
	if Coop.story.following():
		return
	for e: Dictionary in effects:
		var id := StringName(e.get("id", ""))
		var value: Variant = e.get("value", 1)
		match String(e.get("type", "")):
			"quest_start": start(id)
			"quest_skip": skip(id)
			"choice": choose(id, StringName(value))
			"flag": GameSession.set_flag(id, e.get("value", true))
			"reputation": add_reputation(id, int(value))
			"resource": GameSession.add_resource(id, int(value), true)
			"item": _give_item(id)
			"item_remove": _take_item(id, int(value))
			"rune": GameSession.unlock_rune(id)
			"xp": GameSession.grant_xp(int(value))
			"notify": notify(StringName(value), id)
			"rest": _sleep()
			"open": UiManager.open(id, e)
			"trial": trial_requested.emit.call_deferred(id)

## Una noche en la posada: entero, repuesto y a la mañana siguiente.
func _sleep() -> void:
	var c := GameSession.player_combatant()
	if c:
		c.refill()
	var w := GameSession.world
	if w.hour >= 6.0:
		w.day += 1
	w.hour = 7.0
	EventBus.hour_changed.emit(w.hour)
	EventBus.toast.emit("Dormiste hasta la mañana.", &"bien")
	SaveService.autosave()

## Quita count unidades de un objeto del inventario.
func _take_item(base_id: StringName, count: int) -> void:
	for it: ItemInstance in _c.inventory.duplicate():
		if it.base_id == base_id and count > 0:
			var n := mini(count, it.count)
			InventoryService.remove(it.uid, n)
			count -= n

## Igualdad tolerante: true, 1 y 1.0 valen lo mismo; el resto se compara como texto.
static func _same(a: Variant, b: Variant) -> bool:
	const NUMERIC := [TYPE_BOOL, TYPE_INT, TYPE_FLOAT]
	if NUMERIC.has(typeof(a)) and NUMERIC.has(typeof(b)):
		return float(a) == float(b)
	return str(a) == str(b)

func check_conditions(conditions: Array) -> bool:
	for c: Dictionary in conditions:
		var id := StringName(c.get("id", ""))
		var value: Variant = c.get("value", true)
		var ok := false
		match String(c.get("type", "")):
			"quest_state": ok = state(id) == StringName(value)
			"quest_step": ok = current_step(id) != null and current_step(id).id == StringName(value)
			"flag": ok = _same(GameSession.flag(id, false), value)
			"level_min": ok = _c.level >= int(value)
			"rune": ok = _c.runes.has(id)
			"reputation_min": ok = int(_c.reputation.get(id, 0)) >= int(value)
			"decision": ok = StringName(_c.decisions.get(id, &"")) == StringName(value)
			"resource_min": ok = int(_c.resources.get(id,0)) >= int(value)
			"can_start": ok = can_start(id)
		if ok == bool(c.get("not", false)):
			return false
	return true

func _on_enemy_killed(info: Dictionary) -> void:
	var tags: Array = (info.get("tags", []) as Array).map(func(t: Variant) -> StringName: return StringName(t))
	tags.append(StringName(info.get("archetype", "")))
	if info.get("elite", false):
		tags.append(&"elite")
	var id := StringName(info.get("id", ""))
	notify(&"kill", id, 1, tags)
	if info.get("boss", false):
		notify(&"boss", id, 1, tags)

func _on_spell_cast(spec: SpellSpec, caster: Combatant) -> void:
	if caster and caster.faction == Combatant.Faction.PLAYER:
		notify(&"cast", spec.key, 1, [spec.element, spec.form, spec.modifier])

func _on_damaged(target: Combatant, hit: HitInfo, result: HitResult) -> void:
	var src := hit.source
	if src == null or src.faction != Combatant.Faction.PLAYER or target.faction != Combatant.Faction.ENEMY \
			or result.dodged or result.parried or (hit.tags.has(&"dot") and not result.killed) or target.get_parent() is TrainingDummy:
		return
	if not active_quests().any(func(id: StringName) -> bool: return current_step(id) != null and current_step(id).type == &"skill"):
		return
	var tech := ""
	if hit.spell:
		tech = "" if hit.spell.basic else hit.spell.technique
	else: # daño en el tiempo: solo queda la clave del hechizo
		var i := SpellFactory.Kit.index(_c.hero_class, hit.origin_spell)
		if i >= 0:
			tech = SpellFactory.Kit.row(_c.hero_class, i)[6]
	if tech == "":
		return
	var conds: Array[String] = [""]
	if src.health < src.max_health() * 0.5:
		conds.append("@herido")
	if hit.spell and hit.spell.has_meta(&"sigilo"):
		conds.append("@sigilo")
	for st: StringName in target.statuses:
		conds.append("@" + st)
	var tags: Array = []
	for base: String in [tech, "rama"]:
		for cond in conds:
			tags.append(StringName(base + cond))
			if result.killed:
				tags.append(StringName("baja:" + base + cond))
	notify(&"skill", StringName(tech), 1, tags)

func _on_equipment(slot: StringName) -> void:
	var it: ItemInstance = _c.equipment.get(slot)
	if it:
		notify(&"equip", it.base_id, 1, [slot, it.definition().category])
