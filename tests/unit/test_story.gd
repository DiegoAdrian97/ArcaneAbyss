extends "res://tests/test_case.gd"
## Historia: datos de misiones, diálogos, notas, epílogo e IDs del mundo.

const COND := ["quest_state", "quest_step", "flag", "level_min", "rune", "reputation_min", "decision", "resource_min", "can_start"]
const EFF := ["quest_start", "quest_skip", "choice", "flag", "reputation", "resource", "item", "rune", "xp", "notify", "open", "rest", "trial"]
const SCREENS := ["comercio", "banco_hechizos", "epilogo", "monturas", "artesania"]
const TALK := ["charla_", "presentacion_orden", "entrega_mineral"]

func reset() -> void:
	RegionDefinition.story_test = true
	super()

func cleanup() -> void:
	RegionDefinition.story_test = false
	super()

func test_story_waits_for_missing_regions() -> void:
	RegionDefinition.story_test = false
	var c := GameSession.character
	for q: StringName in [&"m1_despertar", &"m2_fractura", &"m3_runa", &"m4_cripta", &"m5_custodio", &"v12_primero"]:
		c.quests[q] = {&"state": &"completada", &"step": 99, &"progress": 0}
	QuestService.check_auto_start()
	eq(QuestService.state(&"m6_agujas"), &"", "nadie manda a las Agujas antes del grifo")
	eq(QuestService.state(&"e4_heraldo"), &"activa", "el grifo cierra El Abismo")
	eq(QuestService.active_quests()[0], &"e4_heraldo", "la historia va primera en el seguimiento")
	c.quests[&"e4_heraldo"] = {&"state": &"completada", &"step": 99, &"progress": 0}
	QuestService.check_auto_start()
	eq(QuestService.state(&"m6_agujas"), &"activa", "y con el grifo, la ciudad")
	c.quests[&"m6_agujas"] = {&"state": &"completada", &"step": 99, &"progress": 0}
	c.quests[&"m7_ecos"] = {&"state": &"activa", &"step": 0, &"progress": 0}
	QuestService.check_auto_start()
	eq(QuestService.state(&"m7_ecos"), &"activa" if RegionDefinition.playable(&"marjal") else &"", "la historia manda al Marjal sólo si existe")
	RegionDefinition.story_test = true
	QuestService.check_auto_start()
	eq(QuestService.state(&"m7_ecos"), &"activa", "cuando la región existe, arranca sola")

func _quests() -> Array:
	return Database.all(&"quest").filter(func(q: QuestDefinition) -> bool: return not String(q.id).begins_with("t_"))

func _dialogues() -> Array:
	return Database.all(&"dialogue")

func _npcs() -> Array:
	return Database.all(&"npc")

func _json(path: String) -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}

func _step_of(quest: String, step: String) -> bool:
	var q := Database.get_def(&"quest", StringName(quest)) as QuestDefinition
	return q != null and q.steps.any(func(s: QuestStep) -> bool: return s.id == StringName(step))

func _check_conditions(where: String, conds: Array) -> void:
	for c: Dictionary in conds:
		var t := String(c.type)
		var id := String(c.id)
		ok(t in COND, "%s: condición %s" % [where, t])
		match t:
			"quest_state", "quest_step", "decision", "can_start":
				ok(Database.get_def(&"quest", StringName(id)) != null, "%s: misión %s" % [where, id])
				if t == "quest_step":
					ok(_step_of(id, String(c.value)), "%s: paso %s/%s" % [where, id, c.value])
			"rune": ok(Database.get_def(&"rune", StringName(id)) != null, "%s: runa %s" % [where, id])

func _check_effects(where: String, effects: Array) -> void:
	for e: Dictionary in effects:
		var t := String(e.type)
		var id := StringName(e.id)
		ok(t in EFF, "%s: efecto %s" % [where, t])
		match t:
			"quest_start", "quest_skip": ok(Database.get_def(&"quest", id) != null, "%s: misión %s" % [where, id])
			"choice":
				var q := Database.get_def(&"quest", id) as QuestDefinition
				ok(q != null and q.steps.any(func(s: QuestStep) -> bool: return s.options.any(
					func(o: Dictionary) -> bool: return String(o.id) == String(e.value))), "%s: opción %s/%s" % [where, id, e.value])
			"item": ok(Database.get_def(&"item", id) != null, "%s: objeto %s" % [where, id])
			"rune": ok(Database.get_def(&"rune", id) != null, "%s: runa %s" % [where, id])
			"open": ok(String(id) in SCREENS, "%s: pantalla %s" % [where, id])

func test_counts_and_references() -> void:
	var errors := Database.validate()
	ok(errors.is_empty(), "validate: " + ", ".join(errors))
	var mains := _quests().filter(func(q: QuestDefinition) -> bool: return q.main)
	var contracts := _quests().filter(func(q: QuestDefinition) -> bool: return q.repeatable)
	eq(mains.size(), 14, "principales")
	eq(contracts.size(), 20, "contratos")
	eq(_quests().size() - mains.size() - contracts.size(), 155 + 91, "secundarias y de rama")
	for q: QuestDefinition in _quests():
		var ids := {}
		for s: QuestStep in q.steps:
			ok(not ids.has(s.id), "%s: paso duplicado %s" % [q.id, s.id])
			ids[s.id] = true
			_check_effects("%s/%s" % [q.id, s.id], s.effects)
			for o: Dictionary in s.options:
				_check_effects(String(q.id), o.effects)
				_check_rewards(String(q.id), o.rewards)
			if s.type in [&"kill", &"boss"] and not s.target in [&"jefe", &"humano", &"elite"]:
				ok(Database.get_def(&"enemy", s.target) != null, "%s: enemigo %s" % [q.id, s.target])
		_check_rewards(String(q.id), q.rewards)

func _check_rewards(where: String, r: Dictionary) -> void:
	for i: String in r.get("items", []):
		ok(StringName(i) in LootService.GIFTS or Database.get_def(&"item", StringName(i)) != null or Database.get_def(&"legendary", StringName(i)) != null, "%s: premio %s" % [where, i])
	for i: String in r.get("runes", []):
		ok(Database.get_def(&"rune", StringName(i)) != null, "%s: runa %s" % [where, i])

func test_dialogues_have_no_dead_ends() -> void:
	for d: DialogueDefinition in _dialogues():
		ok(not d.node(&"inicio").is_empty(), "%s: sin inicio" % d.id)
		# Nodos que llegan al final usando solo opciones sin condiciones.
		var exits := {"": true}
		var grew := true
		while grew:
			grew = false
			for n: Dictionary in d.nodes:
				if not exits.has(n.id) and n.options.any(func(o: Dictionary) -> bool: return o.conditions.is_empty() and exits.has(o.next)):
					exits[n.id] = true
					grew = true
		var seen := {"inicio": true}
		var queue := ["inicio"]
		while not queue.is_empty():
			for o: Dictionary in d.node(StringName(queue.pop_back())).get("options", []):
				if o.next != "" and not seen.has(o.next):
					seen[o.next] = true
					queue.append(o.next)
		var note := String(d.id).begins_with("nota_") or String(d.id).begins_with("pista_")
		for n: Dictionary in d.nodes:
			ok(exits.has(n.id), "%s/%s: callejón sin salida" % [d.id, n.id])
			ok(seen.has(n.id), "%s/%s: inalcanzable" % [d.id, n.id])
			ok(note or n.options.size() >= 2, "%s/%s: menos de 2 opciones" % [d.id, n.id])
			for o: Dictionary in n.options:
				_check_conditions("%s/%s" % [d.id, n.id], o.conditions)
				_check_effects("%s/%s" % [d.id, n.id], o.effects)

func test_npcs() -> void:
	for n: NpcDefinition in _npcs():
		ok(n.greetings.has(1), "%s: sin saludo base" % n.id)
		for e: Dictionary in n.greetings.get("extra", []):
			_check_conditions(String(n.id), e.conditions)
			ok(not e.lines.is_empty(), "%s: extra vacío" % n.id)

## Aplica el primer camino visible que produce el efecto pedido, en cualquier diálogo.
func _say(type: String, id: String, value: String = "") -> bool:
	for d: DialogueDefinition in _dialogues():
		var queue: Array = [["inicio", []]]
		var seen := {"inicio": true}
		while not queue.is_empty():
			var cur: Array = queue.pop_front()
			for o: Dictionary in d.node(StringName(cur[0])).get("options", []):
				if not QuestService.check_conditions(o.conditions):
					continue
				var path: Array = cur[1] + [o]
				if o.effects.any(func(e: Dictionary) -> bool: return e.type == type and String(e.id) == id and (value == "" or String(e.value) == value)):
					for step: Dictionary in path:
						QuestService.apply_effects(step.effects.filter(func(e: Dictionary) -> bool: return e.type != "open"))
					return true
				if o.next != "" and not seen.has(o.next):
					seen[o.next] = true
					queue.append([o.next, path])
	return false

## Juega una misión hasta el final como lo haría el mundo; las charlas y decisiones pasan por los diálogos.
func _play(id: StringName, choices: Dictionary = {}) -> void:
	var guard := 0
	while QuestService.state(id) == &"activa" and guard < 60:
		guard += 1
		var s := QuestService.current_step(id)
		var t := String(s.target)
		match s.type:
			&"choice":
				var pick := String(choices.get(id, s.options[0].id))
				if not _say("choice", String(id), pick):
					ok(false, "%s: ningún diálogo ofrece %s" % [id, pick])
					return
			&"interact":
				if TALK.any(func(p: String) -> bool: return t.begins_with(p)):
					if not _say("notify", t):
						ok(false, "%s/%s: ningún diálogo notifica %s" % [id, s.id, t])
						return
				else:
					QuestService.notify(&"interact", s.target)
			&"collect": GameSession.add_resource(s.target, s.count, true)
			&"cast": QuestService.notify(&"cast", s.target if s.target != &"" else &"fuego.proyectil.ninguno")
			&"kill", &"boss": QuestService.notify(s.type, s.target, s.count)
			_: QuestService.notify(s.type, s.target, s.count) # "hablar" lo avisa QuestService al abrir el diálogo
	eq(QuestService.state(id), &"completada", "completa %s (paso %s)" % [id, QuestService.current_step(id).id if QuestService.current_step(id) else &"-"])

func _main_ids() -> Array:
	var out := _quests().filter(func(q: QuestDefinition) -> bool: return q.main)
	var at := func(q: QuestDefinition) -> float: return 5.5 if q.id == &"e4_heraldo" else float(String(q.id).get_slice("_", 0).substr(1).to_int())
	out.sort_custom(func(a: QuestDefinition, b: QuestDefinition) -> bool: return at.call(a) < at.call(b))
	return out.map(func(q: QuestDefinition) -> StringName: return q.id)

func test_campaign_every_branch_and_ending() -> void:
	for m9: String in ["sello", "circulo"]:
		for final: String in ["sellar", "dominar", "limitar"]:
			reset()
			QuestService.check_auto_start()
			for id: StringName in _main_ids():
				_before(Database.get_def(&"quest", id))
				_play(id, {&"m9_ruptura": m9, &"m13_decision": final})
			eq(String(GameSession.flag(&"final", "")), final, "final")
			eq(String(GameSession.flag(&"m9_rival", "")), "selene" if m9 == "sello" else "voss", "rival")
			for r: String in ["fuego", "proyectil", "hielo", "encadenamiento", "area", "explosion", "oscuridad"]:
				ok(GameSession.character.runes.has(StringName(r)), "runa " + r)
			var shown: Array = _json("res://data/epilogo.json").entradas.filter(
				func(e: Dictionary) -> bool: return QuestService.check_conditions(e.conditions))
			eq(shown.filter(func(e: Dictionary) -> bool: return e.seccion == "final").size(), 1, "texto de final")
			ok(shown.any(func(e: Dictionary) -> bool: return e.seccion == "facciones"), "facciones")

## Las secundarias que tienen que estar hechas para que ofrezcan esta.
func _before(q: QuestDefinition) -> void:
	for p: StringName in q.prerequisites:
		if QuestService.state(p) == &"completada":
			continue
		_before(Database.get_def(&"quest", p))
		_offered(p)
		_play(p)

func _offered(id: StringName) -> void:
	GameSession.character.level = maxi(GameSession.character.level, (Database.get_def(&"quest", id) as QuestDefinition).min_level)
	if QuestService.state(id) == &"":
		ok(_say("quest_start", String(id)), "%s: nadie la ofrece" % id)

## Rescoldo alcanza hasta el nivel 20 y reparte todas las runas: elementos, formas y modificadores.
func test_first_town_reaches_level_twenty() -> void:
	RegionDefinition.story_test = false
	QuestService.check_auto_start()
	for id: StringName in _main_ids().slice(0, 5):
		_play(id)
	var town := _quests().filter(func(q: QuestDefinition) -> bool: # La Posta del Eco también es del valle, pero es de nivel 21
		return q.region == &"valle" and q.path == "" and q.level <= 20) # las de rama: test_ramas
	for q: QuestDefinition in town:
		if not q.repeatable and QuestService.state(q.id) == &"":
			_before(q)
			if QuestService.state(q.id) == &"":
				_offered(q.id)
			if QuestService.state(q.id) == &"activa":
				_play(q.id)
	for q: QuestDefinition in town:
		ok(q.repeatable or QuestService.state(q.id) == &"completada", "%s queda sin hacer" % q.id)
	ok(GameSession.character.level >= 17 and GameSession.character.level <= 22, "solo con premios llega a %d" % GameSession.character.level)
	for r: RuneDefinition in Database.all(&"rune"):
		ok(GameSession.character.runes.has(r.id), "runa %s en el valle" % r.id)

func test_enemies_grow_with_the_player() -> void:
	var c := GameSession.character
	c.level = 1
	eq(EnemyFactory.level_for(7), 7, "lejos sigue siendo difícil al principio")
	c.level = 15
	eq(EnemyFactory.level_for(2), 15, "cerca de la aldea crecen con vos")
	eq(EnemyFactory.level_for(2, -1), 14, "con uno de diferencia")
	ok(Formulas.enemy_xp(20, 15) > Formulas.enemy_xp(20, 2) * 4, "y pagan más experiencia")

func test_side_quests_and_contracts() -> void:
	for q: QuestDefinition in _quests():
		if q.main or q.path != "":
			continue
		var options: Array = [""]
		for s: QuestStep in q.steps:
			if s.type == &"choice":
				options = s.options.map(func(o: Dictionary) -> String: return o.id)
		for pick: String in options:
			reset()
			QuestService.check_auto_start()
			for id: StringName in _main_ids().slice(0, 9):
				_before(Database.get_def(&"quest", id))
				_play(id)
			_before(q)
			_offered(q.id)
			_play(q.id, {q.id: pick} if pick != "" else {})
			if q.repeatable:
				ok(_say("quest_start", String(q.id)), "%s: no se repite" % q.id)

func test_skip_tutorial() -> void:
	QuestService.check_auto_start()
	ok(_say("quest_skip", "m1_despertar"), "se puede omitir")
	eq(QuestService.state(&"m2_fractura"), &"activa", "sigue m2")
	ok((GameSession.character.equipment.get(&"arma_principal") as ItemInstance).base_id == &"espada_oxidada", "la espada va a la mano")
	ok(InventoryService.count_of(&"escudo_madera") == 1, "entrega el escudo")

func test_decisions_survive_save() -> void:
	QuestService.check_auto_start()
	for id: StringName in _main_ids().slice(0, 10):
		_before(Database.get_def(&"quest", id))
		_play(id, {&"m9_ruptura": "circulo"})
	eq(SaveService.save(1), OK, "guarda")
	GameSession.new_game(1, "Otra", &"normal")
	eq(SaveService.load(1), OK, "carga")
	eq(GameSession.character.decisions.get(&"m9_ruptura"), &"circulo", "decisión")
	eq(String(GameSession.flag(&"m9_rival", "")), "voss", "flag")
	eq(QuestService.state(&"m10_descenso"), &"activa", "misión en curso")
	ok(QuestService.check_conditions([{"type": "decision", "id": "m9_ruptura", "value": "circulo"}]), "condición")
	SaveService.delete(1)

func test_notes_help_and_world_ids() -> void:
	var doc := FileAccess.get_file_as_string("res://docs/arq/07_ids_mundo.md")
	var notes := 0
	var clues := 0
	for d: DialogueDefinition in _dialogues():
		var id := String(d.id)
		if not (id.begins_with("nota_") or id.begins_with("pista_")):
			continue
		notes += int(id.begins_with("nota_"))
		clues += int(id.begins_with("pista_"))
		var words := String(d.nodes[0].text).split(" ", false).size()
		ok(words >= 40 and words <= 70, "%s: %d palabras" % [id, words])
		ok(doc.contains("`%s`" % id) or id.begins_with("nota_"), id + " fuera del doc")
	eq(notes, 36, "notas")
	eq(clues, 8, "pistas")
	var needed := {}
	for q: QuestDefinition in _quests():
		for s: QuestStep in q.steps:
			if s.marker != &"":
				needed[s.marker] = true
			if s.type in [&"reach", &"tutorial_action"] or (s.type == &"interact" and not String(s.target).begins_with("charla_")):
				needed[s.target] = true
	for n: NpcDefinition in _npcs():
		needed[n.id] = true
		for r: Dictionary in n.routine:
			needed[StringName(r.point)] = true
	for id: StringName in needed:
		ok(doc.contains("`%s`" % id), "falta en 07_ids_mundo: " + id)
	ok(_json("res://data/ayuda.json").get("tabs", []).size() >= 9, "ayuda")
