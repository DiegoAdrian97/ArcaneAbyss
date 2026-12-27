extends "res://tests/test_case.gd"
## Los frascos de Ysra: prestan un elemento, no lo regalan, y el cartel dice la verdad.

const Pantalla := preload("res://src/ui/elementos.gd")

func test_cards_match_the_data() -> void:
	for e in SpellFactory.ELEMENTS:
		var rune := Database.get_def(&"rune", e) as RuneDefinition
		var status: Dictionary = rune.statuses[0]
		var def := Database.get_def(&"status", StringName(status.id)) as StatusDefinition
		var text: String = Pantalla.INFO[e].estado
		ok(text.begins_with(def.display_name), "%s: nombra %s" % [e, def.display_name])
		ok(text.contains(" %d segundo" % int(status.seconds)), "%s: dura %s" % [e, status.seconds])
	ok(String(Pantalla.INFO[&"hielo"].hace).contains("35 %"), "lo que enfría cada golpe")
	eq(ceili(100.0 / float((Database.get_def(&"rune", &"hielo") as RuneDefinition).statuses[0].potency)), ElementTable.hits(&"hielo"), "golpes para congelar")
	eq(roundi(((Database.get_def(&"status", &"electrizado") as StatusDefinition).damage_taken_mult - 1.0) * 100.0), 15, "15 %")
	eq(roundi((1.0 - (Database.get_def(&"status", &"maldito") as StatusDefinition).damage_dealt_mult) * 100.0), 15, "15 %")
	eq(roundi(((Database.get_def(&"status", &"marcado") as StatusDefinition).damage_taken_mult - 1.0) * 100.0), 10, "10 %")
	eq(SpellEffects.SHATTER_BONUS, 1.5, "la mitad más a un congelado")

func test_step_counts_each_element_once() -> void:
	var c := GameSession.character
	c.quests[&"m2_fractura"] = {&"state": &"activa", &"step": 5, &"progress": 0}
	eq(QuestService.current_step(&"m2_fractura").id, &"elementos", "el paso")
	eq(QuestService.current_step(&"m2_fractura").count, SpellFactory.ELEMENTS.size(), "uno por elemento")
	eq(ElementTable.next(), SpellFactory.ELEMENTS[0], "empieza por el primero")
	for e in SpellFactory.ELEMENTS:
		GameSession.set_flag(ElementTable.flag(e), true)
		QuestService.notify(&"tutorial_action", &"elemento")
	eq(ElementTable.next(), &"", "todos")
	eq(QuestService.current_step(&"m2_fractura").id, &"informar", "sigue la historia")

func test_old_saves_keep_their_place() -> void:
	var before := {"schema": 4, "character": {"mount": "pantera", "quests": {"v12_primero": {"state": "completada", "step": 3}, "v9_mano": {"state": "activa", "step": 1},
		"e3_noche": {"state": "completada", "step": 4}, "m6_agujas": {"state": "activa", "step": 0, "progress": 0}}}, "world": {"region": "valle", "flags": {"paso_agujas": true}}}
	var d := SaveService.migrate(before.duplicate(true))
	var q: Dictionary = d.character.quests
	ok(not q.has("m6_agujas") and not q.has("v9_mano") and not q.has("e3_noche"), "en el valle, la invitación espera al grifo")
	ok(not d.world.flags.has("paso_agujas") and d.character.mount == "", "ni paso abierto ni pantera")
	before.world.region = "ciudad"
	d = SaveService.migrate(before.duplicate(true))
	eq(d.character.quests.e4_heraldo.state, "completada", "al que ya está en la ciudad no se lo hace volver")
	ok(d.character.quests.has("m6_agujas") and d.world.flags.montura_grifo, "sigue donde estaba, con el grifo")
