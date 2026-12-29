extends "res://tests/test_case.gd"
## Inicio de un solo hilo: Despertar, prueba de clase y recién después lo demás.

const Trials := preload("res://src/world/tutorial/trials.gd")
const KIT := preload("res://src/magic/class_kit.gd")

func _new(role: String) -> void:
	UiManager.close_all()
	cleanup()
	GameSession.new_game(0, "Prueba", &"normal")
	GameSession.character.hero_class = role
	QuestService.check_auto_start()

func _trial() -> ClassTrial:
	var t := ClassTrial.new()
	tree.root.add_child(t)
	_nodes.append(t)
	return t

func _offered() -> Array:
	return Database.all(&"quest").filter(func(q: QuestDefinition) -> bool: return QuestService.can_start(q.id))

func test_order_for_every_class() -> void:
	for role: String in Trials.TRIALS:
		var ids: Array = Trials.TRIALS[role].steps.slice(0, 5).map(func(s: Dictionary) -> StringName: return s.id)
		eq(ids, [&"golpear", &"recurso", &"grimorio", &"equipar", &"usar"], role + " primeros pasos")
		_new(role)
		ok(not QuestService.tutorial_done(), role + " pendiente")
		eq(GameSession.character.loadout.size(), 0, role + " sin técnicas cargadas")
		for a: StringName in [&"mirar", &"mover", &"hablar", &"agarrar"]:
			QuestService.notify(&"tutorial_action", a)
		QuestService.notify(&"reach", &"casa_ysra_patio")
		eq(QuestService.state(&"m1_despertar"), &"completada", role + " m1")
		eq(QuestService.state(&"m2_fractura"), &"", role + " m2 espera")
		GameSession.character.level = 40
		eq(_offered().size(), 0, role + " nadie ofrece nada")
		ok(HudConsejos.waiting_text().contains("claro"), role + " manda al instructor")
		QuestService.finish_tutorial()
		eq(QuestService.state(&"m2_fractura"), &"activa", role + " arranca m2")
		ok(_offered().size() > 0, role + " ahora sí hay encargos")
		eq(HudConsejos.waiting_text(), "", role)

func test_finishing_or_skipping_the_trial_unlocks() -> void:
	for how: String in ["terminar", "omitir_antes", "omitir_durante"]:
		_new("Guerrero")
		var t := _trial()
		if how == "omitir_durante":
			t.command(&"empezar")
		if how == "terminar":
			t.command(&"empezar")
			eq(t.step_id(), &"golpear", "empieza pegando")
			t._enter(t.steps.size() - 1)
			t._next()
		else:
			t.command(&"omitir")
		ok(QuestService.tutorial_done(), how)
		eq(t.lesson, "", how)

func test_q_is_picked_in_the_trial_or_filled_on_skip() -> void:
	for role: String in Trials.TRIALS:
		_new(role)
		var t := _trial()
		t.command(&"empezar")
		t._enter(2)
		t._on_screen(&"grimorio")
		eq(t.step_id(), &"equipar", role + " abrir el Grimorio cumple")
		eq(GameSession.character.loadout.get(&"q", &""), &"", role + " la Q sigue vacía")
		GameSession.character.loadout[&"q"] = KIT.key(role, 0)
		EventBus.loadout_changed.emit()
		eq(t.step_id(), &"usar", role + " ponerla en Q cumple")
		eq(ClassTrial.Highlight.names(&"equipar", KIT.key(role, 0), false).slice(1), PackedStringArray(["barra_q", "slot_q"]), "resalta la Q")
		_new(role)
		QuestService.finish_tutorial()
		eq(GameSession.character.loadout.get(&"q", &""), KIT.key(role, 0), role + " omitir carga la Q")
		eq(GameSession.character.loadout.size(), 1, role + " solo la Q")

func _old(quests: Dictionary, level: int = 1) -> void:
	cleanup()
	GameSession.new_game(0, "Prueba", &"normal")
	GameSession.character.hero_class = "Guerrero"
	GameSession.character.level = level
	GameSession.character.quests = quests
	GameSession.character.loadout[&"q"] = KIT.key("Guerrero", 0)

func test_old_saves() -> void:
	var m1 := {&"state": &"completada", &"step": 5, &"progress": 0}
	for c: Array in [[3, 3], [4, 3], [5, 3], [6, 3], [1, 1]]:
		_old({&"m1_despertar": m1.duplicate(), &"m2_fractura": {&"state": &"activa", &"step": c[0], &"progress": 0}})
		QuestService.check_auto_start()
		ok(QuestService.tutorial_done(), "con m2 empezada ya está")
		eq(int(GameSession.character.quests[&"m2_fractura"][&"step"]), c[1], "m2 paso %d" % c[0])
		QuestService.check_auto_start()
		eq(int(GameSession.character.quests[&"m2_fractura"][&"step"]), c[1], "una sola vez")
		eq(GameSession.character.loadout.get(&"q"), KIT.key("Guerrero", 0), "la Q no se toca")
	_old({&"m1_despertar": m1.duplicate()}, 3)
	QuestService.check_auto_start()
	ok(QuestService.tutorial_done(), "nivel 3")
	_old({&"m1_despertar": m1.duplicate()})
	GameSession.set_flag(&"prueba_paso", 2)
	QuestService.check_auto_start()
	ok(not QuestService.tutorial_done(), "m1 recién hecho: falta la prueba")
	eq(GameSession.flag(&"prueba_paso"), 6, "la prueba a medias sigue en su paso")

## Las casillas y la técnica que se resaltan existen de verdad en el Grimorio.
func test_highlight_targets_exist_in_the_grimoire() -> void:
	for role: String in Trials.TRIALS:
		_new(role)
		UiManager.open(&"grimorio")
		var screen: Node = UiManager.get(&"_screen")
		for n: String in ClassTrial.Highlight.names(&"equipar", KIT.key(role, 0), false):
			ok(screen.find_child(n, true, false) != null, "%s: falta %s" % [role, n])
		UiManager.close_all()
