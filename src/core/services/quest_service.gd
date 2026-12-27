extends Node
## Autoload QuestService. Estado en character.quests[id] = {state: activa|eleccion|completada, step, progress}.
##
## Objetivos (QuestStep.type): talk reach kill collect interact cast craft equip tutorial_action boss choice.
## reach/kill/collect/cast/equip/talk se detectan solos; interact y tutorial_action: llamar notify().
## Efectos (diálogos y pasos): [{type: quest_start|quest_skip|choice|flag|reputation|resource|item|item_remove|rune|xp|notify|open, id, value}] (flag sin value = true).
## Condiciones: [{type: quest_state|quest_step|flag|level_min|rune|reputation_min|decision|resource_min, id, value, not}].

var _c: CharacterState:
	get:
		return GameSession.character

func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.region_entered.connect(func(id: StringName) -> void: notify(&"reach", id))
	EventBus.poi_discovered.connect(func(id: StringName) -> void: notify(&"reach", id))
	EventBus.shrine_activated.connect(func(id: StringName) -> void: notify(&"reach", id))
	EventBus.dialogue_requested.connect(func(npc: StringName, _d: StringName) -> void: notify.call_deferred(&"talk", npc))
	EventBus.spell_cast.connect(_on_spell_cast)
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
	return q.steps[i] if i < q.steps.size() else null

func progress(id: StringName) -> int:
	return int(_c.quests.get(id, {}).get(&"progress", 0))

func can_start(id: StringName) -> bool:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	if q == null:
		return false
	var s := state(id)
	if s != &"" and not (q.repeatable and s == &"completada"):
		return false
	if _c.level < q.min_level:
		return false
	return q.prerequisites.all(func(p: StringName) -> bool: return state(p) == &"completada")

func start(id: StringName) -> bool:
	if not can_start(id):
		return false
	_c.quests[id] = {&"state": &"activa", &"step": 0, &"progress": 0}
	if (Database.get_def(&"quest", id) as QuestDefinition).main: # la historia va primera en el seguimiento
		var rest := _c.quests.duplicate()
		_c.quests.clear()
		_c.quests[id] = rest[id]
		_c.quests.merge(rest)
	EventBus.quest_started.emit(id)
	_enter_step(id)
	return true

func check_auto_start() -> void:
	for q: QuestDefinition in Database.all(&"quest"):
		if not q.auto_start:
			continue
		# La historia no manda a una región que esta versión no tiene; al llegar, la misión arranca sola.
		var ready := RegionDefinition.playable(q.region)
		if state(q.id) == &"" and ready:
			start(q.id)
		elif not ready and _c.quests.get(q.id) == {&"state": &"activa", &"step": 0, &"progress": 0}:
			_c.quests.erase(q.id)

## Omitir (tutorial): completa sin pasos, con recompensas.
func skip(id: StringName) -> bool:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	if q == null or not q.skippable:
		return false
	if state(id) == &"" and not start(id):
		return false
	if state(id) != &"activa":
		return false
	_finish(id)
	return true

const CONTRACT_XP := 0.2 ## Parte del nivel actual que paga un contrato, como mínimo.

## Hechos del tutorial que cuentan aunque el paso todavía no haya llegado: objetivo del paso -> aviso.
const EARLY := {&"hablar": &"hablar", &"golpear": &"golpear_muneco"}

func notify(type: StringName, target: StringName, count: int = 1, tags: Array = []) -> void:
	if type == &"tutorial_action" and target in EARLY.values() and state(&"m1_despertar") == &"activa":
		var key := StringName("tut_" + target)
		GameSession.world.flags[key] = int(GameSession.flag(key, 0)) + count
	for id: StringName in active_quests():
		var s := current_step(id)
		if s == null or s.type != type:
			continue
		if s.target != &"" and s.target != &"any" and s.target != target and not tags.has(s.target):
			continue
		_c.quests[id][&"progress"] += count
		if _c.quests[id][&"progress"] >= s.count:
			_advance(id)
		else:
			EventBus.quest_updated.emit(id)

## Resuelve un paso type=choice. Queda registrado en character.decisions[quest_id].
func choose(id: StringName, option_id: StringName) -> bool:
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
	var done_before: bool = (s.type in [&"interact", &"boss"] and GameSession.world.opened.has(s.target)) \
		or (s.id == &"abrir_cofre" and GameSession.world.opened.has(&"valle/cofre_ysra"))
	var early := int(GameSession.flag(StringName("tut_" + String(EARLY.get(s.target, &""))), 0)) if s.type == &"tutorial_action" else 0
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
	elif s.type == &"reach" and (GameSession.world.pois.has(s.target) or GameSession.world.region == s.target):
		_advance(id)
	elif s.type == &"equip":
		for it: ItemInstance in _c.equipment.values():
			if it.base_id == s.target:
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
	if id in [&"abismo", &"abismo_entero"]:
		var set_name := LootService.abyss_set().display_name
		for piece: ItemInstance in LootService.abyss_gift(maxi(_c.level, 4), id == &"abismo_entero", LootService.seeded(randi())):
			_hand_over(piece)
		if id == &"abismo_entero":
			EventBus.toast.emit("%s, entero y a tu nivel." % set_name, &"botin")
		GameSession.rebuild_stats()
		return
	var leg := Database.get_def(&"legendary", id) as LegendaryDefinition
	var it: ItemInstance
	if leg:
		it = LootService.make_item(leg.item_base, _c.level, &"mitico" if leg.mythic else &"legendario", null, id)
	elif id == &"conjunto":
		it = LootService.make_set_piece(maxi(_c.level, 4), LootService.seeded(randi()))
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
			"resource_min": ok = GameSession.resource(id) >= int(value)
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

func _on_equipment(slot: StringName) -> void:
	var it: ItemInstance = _c.equipment.get(slot)
	if it:
		notify(&"equip", it.base_id, 1, [slot, it.definition().category])
