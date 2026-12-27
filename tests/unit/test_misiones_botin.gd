extends "res://tests/test_case.gd"
## Regresiones de botín y entrega de misiones (reporte de la v0.1.0).

func test_tutorial_out_of_order() -> void:
	QuestService.check_auto_start()
	# Antes de tiempo: charla, muñeco y cofre.
	QuestService.notify(&"tutorial_action", &"hablar")
	QuestService.notify(&"tutorial_action", &"golpear_muneco", 3)
	GameSession.world.opened[&"valle/cofre_ysra"] = true
	for a: StringName in [&"mirar", &"mover", &"saltar", &"agarrar", &"esquivar"]:
		QuestService.notify(&"tutorial_action", a)
	# hablar, golpear y el cofre ya contaban: queda equipar.
	eq(QuestService.current_step(&"m1_despertar").id, &"equipar", "paso")
	InventoryService.equip(GameSession.character.inventory.filter(
		func(i: ItemInstance) -> bool: return i.base_id == &"escudo_madera")[0].uid)
	QuestService.notify(&"tutorial_action", &"bloquear")
	QuestService.notify(&"interact", &"charla_ysra_m1")
	eq(QuestService.state(&"m1_despertar"), &"completada", "termina")

func test_practice_hits() -> void:
	QuestService.check_auto_start()
	QuestService.notify(&"tutorial_action", &"golpear_muneco")
	for action: StringName in [&"mirar", &"mover", &"saltar", &"hablar", &"agarrar"]:
		QuestService.notify(&"tutorial_action", action)
	QuestService.notify(&"tutorial_action", &"golpear", 3)
	eq(QuestService.progress(&"m1_despertar"), 1, "solo vale el golpe al muneco")
	QuestService.notify(&"tutorial_action", &"golpear_muneco", 2)
	eq(QuestService.current_step(&"m1_despertar").id, &"esquivar", "tres golpes en total")

func test_npc_marker_on_delivery() -> void:
	var bram := Npc.new()
	bram.npc_id = &"bram"
	GameSession.character.quests[&"s2_herramientas"] = {&"state": &"activa", &"step": 3, &"progress": 0}
	eq(bram.quest_marker(), "?", "entrega")
	bram.free()

func test_dialogue_marks_the_way() -> void:
	GameSession.character.quests[&"m1_despertar"] = {&"state": &"completada", &"step": 11, &"progress": 0}
	var screen: Control = (load("res://src/ui/dialogo.gd") as GDScript).new()
	screen.call(&"setup", {"npc": &"lio", "dialogue": &"dlg_lio"})
	var first: Dictionary = screen.call(&"options")[0]
	eq(first.text, "¿Algún problema cerca?", "la marcada va primera")
	eq(screen.call(&"mark_of", first), "!", "marca")
	screen.call(&"setup", {"npc": &"bram", "dialogue": &"dlg_bram", "node": &"herr"})
	GameSession.character.quests[&"s2_herramientas"] = {&"state": &"activa", &"step": 0, &"progress": 0}
	ok(screen.call(&"options").all(func(o: Dictionary) -> bool: return o.text != "Acá las tenés."), "sin herramientas no se ofrece entregar")
	GameSession.character.quests.clear()
	eq(screen.call(&"waiting_on_tutorial").size(), 1, "explica el tutorial")
	screen.free()

func test_valley_contracts() -> void:
	GameSession.character.quests[&"m2_fractura"] = {&"state": &"completada", &"step": 6, &"progress": 0}
	for id: StringName in [&"contrato_acechadores", &"contrato_mineral"]:
		ok(QuestService.can_start(id), "disponible " + id)

func test_resource_drops_have_no_prompt() -> void:
	var parent := Node3D.new()
	tree.root.add_child(parent)
	_nodes.append(parent)
	var d := LootDrop.spawn(parent, Vector3.ZERO, LootDrop.of_resource(&"oro", 1), false)
	ok(not d.is_in_group(&"interactable") and d.collision_layer == 0, "sin foco")

func test_crypt_loot_stays_in_crypt() -> void:
	var parent := Node3D.new()
	tree.root.add_child(parent)
	_nodes.append(parent)
	GameSession.world.expedition = {&"active": true, &"seed": 7}
	LootDrop.spawn(parent, Vector3(5, -20, 5), LootDrop.of_resource(&"oro", 3), false)
	var count := parent.get_child_count()
	LootDrop.restore(parent, LootDrop.place_of(Vector3.ZERO))
	eq(parent.get_child_count(), count + 1, "vuelve en la misma cripta")
	GameSession.world.expedition = {}
	LootDrop.restore(parent, LootDrop.place_of(Vector3.ZERO))
	eq(parent.get_child_count(), count + 1, "no aparece en el valle")
	ok((GameSession.world.flags.get(LootDrop.PENDING, {}) as Dictionary).is_empty(), "no queda en el guardado")
