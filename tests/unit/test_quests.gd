extends "res://tests/test_case.gd"

func _step(id: String, type: StringName, target: StringName, count: int = 1) -> QuestStep:
	var s := QuestStep.new()
	s.id = StringName(id)
	s.type = type
	s.target = target
	s.count = count
	return s

func _register() -> void:
	var q := QuestDefinition.new()
	q.id = &"t_q"
	var choice := _step("d", &"choice", &"")
	choice.options = [{"id": "sellar", "rewards": {"reputation": {"orden_sello": 10}}}]
	q.steps = [_step("a", &"talk", &"ysra"), _step("b", &"kill", &"bestia", 3), _step("c", &"collect", &"madera", 5), choice]
	q.rewards = {"xp": 100, "resources": {"oro": 30}, "runes": ["fuego"], "items": ["espada_hierro"]}
	q.reward_choices = [{"id": "anillo", "rewards": {"items": ["anillo_cobre"]}}, {"id": "runa", "rewards": {"runes": ["rayo"]}}]
	Database.register(q)
	var next := QuestDefinition.new()
	next.id = &"t_q2"
	next.prerequisites = [&"t_q"]
	next.auto_start = true
	next.steps = [_step("a", &"reach", &"cripta"), _step("b", &"cast", &"fuego")]
	Database.register(next)

func test_flow() -> void:
	_register()
	ok(not QuestService.start(&"t_q2"), "prerrequisito")
	GameSession.add_resource(&"madera", 2)
	ok(QuestService.start(&"t_q"), "empieza")
	QuestService.notify(&"talk", &"otro")
	eq(QuestService.current_step(&"t_q").id, &"a", "otro npc no cuenta")
	EventBus.dialogue_requested.emit(&"ysra", &"d")
	QuestService.notify(&"talk", &"ysra")
	for i in 3:
		EventBus.enemy_killed.emit({"id": "acechador", "level": 1, "archetype": "bestia"})
	eq(QuestService.current_step(&"t_q").id, &"c", "3 bestias")
	eq(QuestService.progress(&"t_q"), 2, "cuenta lo que ya tenía")
	GameSession.add_resource(&"madera", 3)
	eq(QuestService.current_step(&"t_q").id, &"d", "recolectado")
	ok(not QuestService.choose(&"t_q", &"nada"), "opción inválida")
	ok(QuestService.choose(&"t_q", &"sellar"), "elige")
	eq(GameSession.character.decisions[&"t_q"], &"sellar", "decisión persistente")
	eq(GameSession.character.reputation[&"orden_sello"], 10, "reputación")
	eq(QuestService.state(&"t_q"), &"eleccion", "espera recompensa")
	ok(QuestService.claim_reward(&"t_q", &"anillo"), "reclama")
	eq(QuestService.state(&"t_q"), &"completada", "completa")
	eq(GameSession.resource(&"oro"), 30, "oro")
	ok(GameSession.character.runes.has(&"fuego"), "runa")
	eq(InventoryService.count_of(&"anillo_cobre"), 1, "elegida")
	eq(QuestService.state(&"t_q2"), &"activa", "autoinicio")
	EventBus.region_entered.emit(&"cripta")
	EventBus.spell_cast.emit(SpellFactory.build(&"fuego", &"proyectil"), actor(Combatant.Faction.PLAYER))
	eq(QuestService.state(&"t_q2"), &"completada", "reach y cast")
	ok(QuestService.check_conditions([{"type": "quest_state", "id": "t_q", "value": "completada"}, {"type": "rune", "id": "hielo", "not": true}]), "condiciones")

func test_talents_and_crafting() -> void:
	for data: Array in [["t_a", 0, ""], ["t_b", 0, "g"], ["t_c", 0, "g"], ["t_d", 1, ""]]:
		var t := TalentDefinition.new()
		t.id = StringName(data[0])
		t.school = &"piromancia"
		t.tier = data[1]
		t.exclusive_group = StringName(data[2])
		t.max_rank = 3
		t.stats_per_rank = {&"poder_magico": 5.0}
		Database.register(t)
	GameSession.character.talent_points = 6
	eq(TalentService.learn(&"t_d"), &"escalon", "escalón")
	eq(TalentService.learn(&"t_b"), &"", "aprende")
	eq(TalentService.learn(&"t_c"), &"exclusivo", "exclusivo")
	TalentService.learn(&"t_a")
	TalentService.learn(&"t_a")
	TalentService.learn(&"t_a")
	TalentService.learn(&"t_b")
	eq(TalentService.learn(&"t_d"), &"", "escalón 1 con 5 puntos")
	eq(GameSession.stats.get_stat(&"poder_magico"), 30.0, "stats")
	ok(TalentService.respec(), "reasigna")
	eq(GameSession.character.talent_points, 6, "puntos devueltos")
	var r := RecipeDefinition.new()
	r.id = &"t_baston"
	r.profession = &"herreria"
	r.cost = {&"madera": 5, &"mineral": 3, &"esencia": 2}
	r.output_item = &"baston_aprendiz"
	r.xp = 60
	Database.register(r)
	eq(CraftingService.craft(&"t_baston"), &"recursos", "sin materiales")
	for id: StringName in r.cost:
		GameSession.add_resource(id, r.cost[id])
	eq(CraftingService.craft(&"t_baston"), &"", "fabrica")
	eq(InventoryService.count_of(&"baston_aprendiz"), 1, "producto")
	eq(GameSession.resource(&"madera"), 0, "consume")
	eq(CraftingService.profession_level(&"herreria"), 2, "xp de oficio")
	CraftingService.set_specialization(&"herreria")
	eq(CraftingService.effective_cost({&"madera": 4}, &"herreria"), {&"madera": 3}, "−25 %")

func test_settings() -> void:
	eq(SettingsService.get_value(&"video", &"calidad"), "auto", "por defecto")
	eq(SettingsService.get_value(&"calidad"), "auto", "búsqueda por clave")
	ok(InputMap.has_action(&"definitiva"), "acciones")
	var k := InputEventKey.new()
	k.physical_keycode = KEY_E
	eq(SettingsService.remap(&"habilidad_q", k), &"habilidad_e", "conflicto")
	eq(SettingsService.binding(&"habilidad_q"), "k:Q", "sin cambios")
	eq(SettingsService.remap(&"habilidad_q", k, true), &"", "intercambio")
	eq(SettingsService.binding(&"habilidad_e"), "k:Q", "intercambiada")
	SettingsService.set_value(&"controls", &"shift_mode", "correr")
	eq(SettingsService.binding(&"correr"), "k:Shift", "shift corre")
	SettingsService.load_settings()
	eq(SettingsService.binding(&"habilidad_q"), "k:E", "persiste")
	SettingsService.reset_section(&"controls")
	eq(SettingsService.binding(&"habilidad_q"), "k:Q", "restaurado")
