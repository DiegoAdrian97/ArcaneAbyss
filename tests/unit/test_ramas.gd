extends "res://tests/test_case.gd"
## Cadenas de misiones por especialización.

const Kit := preload("res://src/magic/class_kit.gd")

func _ids(path: String) -> Array:
	return [1, 2, 3].map(func(i: int) -> StringName: return StringName("r_%s_%d" % [Kit.slug(path), i]))

func _quest(id: StringName) -> QuestDefinition:
	return Database.get_def(&"quest", id) as QuestDefinition

func _as(role: String, path: String, level: int = 40) -> void:
	var c := GameSession.character
	c.hero_class = role
	c.combat_path = path
	c.level = level

## Las opciones visibles del instructor que hacen `type` sobre `id`, como las elegiría el jugador.
func _say(giver: StringName, type: String, id: String) -> bool:
	var d := Database.get_def(&"dialogue", StringName("dlg_" + giver)) as DialogueDefinition
	for o: Dictionary in d.node(&"inicio").options:
		if not QuestService.check_conditions(o.conditions) or o.next == "":
			continue
		for reply: Dictionary in d.node(StringName(o.next)).options:
			if reply.effects.any(func(e: Dictionary) -> bool: return e.type == type and String(e.id) == id):
				QuestService.apply_effects(reply.effects)
				return true
	return false

## Un impacto que cumple (o no) el objetivo "[baja:]<técnica|rama>[@condición]".
func _hit(role: String, goal: String) -> void:
	var me := actor(Combatant.Faction.PLAYER)
	var foe := actor(Combatant.Faction.ENEMY)
	var spec := SpellSpec.new()
	spec.technique = goal.trim_prefix("baja:").get_slice("@", 0)
	if spec.technique == "rama":
		spec.technique = Kit.row(role, 0)[6]
	match goal.get_slice("@", 1) if goal.contains("@") else "":
		"": pass
		"herido": me.health = me.max_health() * 0.2
		"sigilo": spec.set_meta(&"sigilo", true)
		var status: foe.statuses[StringName(status)] = {}
	var hit := HitInfo.make(me, 5.0)
	hit.target = foe
	hit.spell = spec
	var result := HitResult.new()
	result.killed = goal.begins_with("baja:")
	EventBus.actor_damaged.emit(foe, hit, result)

func test_every_path_has_three_offered_only_to_it() -> void:
	for role: String in Kit.PATHS:
		for path: String in Kit.PATHS[role]:
			var other: String = Kit.PATHS[role][1 - Kit.PATHS[role].find(path)]
			for i in 3:
				var q := _quest(_ids(path)[i])
				ok(q != null, "%s: falta la %d" % [path, i + 1])
				eq(q.path, path, "rama")
				eq(String(q.giver), "instructor_" + role.to_lower(), "la da su instructor")
				eq(q.min_level, [20, 26, 32][i], "nivel")
				for p in q.prerequisites:
					GameSession.character.quests[p] = {&"state": &"completada"}
				_as(role, path, q.min_level)
				ok(QuestService.can_start(q.id), "%s: se ofrece" % q.id)
				_as(role, other, q.min_level)
				ok(not QuestService.can_start(q.id), "%s: no a la otra rama" % q.id)
				_as(role, path, q.min_level - 1)
				ok(not QuestService.can_start(q.id), "%s: no antes del nivel" % q.id)
				for s: QuestStep in q.steps:
					match s.type:
						&"kill": ok(s.target in [&"humano", &"elite"] or Database.get_def(&"enemy", s.target) != null, "%s: enemigo %s" % [q.id, s.target])
						&"talk": ok(Database.get_def(&"npc", s.target) != null, "%s: vecino %s" % [q.id, s.target])
						&"skill":
							var tech := String(s.target).trim_prefix("baja:").get_slice("@", 0)
							ok(tech == "rama" or Kit.ROWS[role].any(func(r: Array) -> bool: return r[6] == tech), "%s: técnica %s" % [q.id, tech])
							if String(s.target).contains("@"):
								var cond := String(s.target).get_slice("@", 1)
								ok(cond in ["herido", "sigilo"] or Database.get_def(&"status", StringName(cond)) != null, "%s: condición %s" % [q.id, cond])

func test_every_chain_can_be_completed() -> void:
	for role: String in Kit.PATHS:
		for path: String in Kit.PATHS[role]:
			reset()
			_as(role, path)
			eq(Kit.flow_value(path), float(Kit.FLOW[path][1]), "sin maestría")
			for id: StringName in _ids(path):
				var q := _quest(id)
				ok(_say(q.giver, "quest_start", String(id)), "%s: el instructor no la ofrece" % id)
				var guard := 0
				while QuestService.state(id) == &"activa" and guard < 100:
					guard += 1
					var s := QuestService.current_step(id)
					match s.type:
						&"skill": _hit(role, String(s.target))
						&"interact": ok(_say(q.giver, "notify", String(s.target)), "%s: no la cierra" % id)
						_: QuestService.notify(s.type, s.target, s.count)
				eq(QuestService.state(id), &"completada", "completa " + String(id))
			ok(is_equal_approx(Kit.flow_value(path), Kit.FLOW[path][1] * 1.5), path + ": la maestría sube el premio")

func test_skill_steps_need_the_right_technique_and_path() -> void:
	_as("Asesino", "Destripador")
	var id: StringName = &"r_destripador_1"
	ok(QuestService.start(id), "empieza")
	QuestService.notify(&"reach", &"torre_cuervos")
	_hit("Asesino", "cut") # sin sangrado en el blanco
	eq(QuestService.progress(id), 0, "sin la condición no cuenta")
	_hit("Asesino", "cut@sangrado")
	eq(QuestService.progress(id), 1, "con la condición cuenta")
	GameSession.character.combat_path = "Alquimista oscuro"
	_hit("Asesino", "cut@sangrado")
	eq(QuestService.progress(id), 1, "con otra rama no")
	eq(QuestService.state(id), &"activa", "la misión no se pierde")
	ok(QuestService.current_step(id).hint.contains("Destripador"), "la pista lo avisa")

	GameSession.character.quests[&"r_destripador_1"] = {&"state": &"completada"}
	GameSession.character.combat_path = "Destripador"
	ok(QuestService.start(&"r_destripador_2"), "la segunda")
	_hit("Asesino", "cut")
	_hit("Asesino", "execute") # impacto sin baja
	eq(QuestService.progress(&"r_destripador_2"), 0, "ni otra técnica ni un impacto sin baja")
	_hit("Asesino", "baja:execute")
	eq(QuestService.progress(&"r_destripador_2"), 1, "la baja correcta")

func test_known_zone_still_has_to_be_visited() -> void:
	_as("Asesino", "Destripador")
	GameSession.world.pois[&"torre_cuervos"] = true
	QuestService.start(&"r_destripador_1")
	eq(QuestService.current_step(&"r_destripador_1").id, &"llegar", "hay que volver a entrar")
