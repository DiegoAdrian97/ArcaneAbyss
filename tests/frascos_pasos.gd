extends "res://tests/manos_pasos.gd"
## La prueba de los elementos en el patio de Ysra: tools/gd manos -- frascos

func _run() -> void:
	GameSession.new_game(SLOT, "Frascos", &"normal")
	var c := GameSession.character
	c.quests.clear()
	c.quests[&"m1_despertar"] = {&"state": &"completada", &"step": 11, &"progress": 0}
	c.quests[&"m2_fractura"] = {&"state": &"activa", &"step": 4, &"progress": 0}
	c.runes.append_array([&"fuego", &"proyectil"] as Array[StringName])
	c.loadout[&"q"] = &"fuego.proyectil.ninguno"
	InventoryService.add(LootService.make_item(&"espada_oxidada", 2))
	await SceneRouter.start_game(SLOT)
	await loaded()
	check(not (interactable("frascos_ysra") as ElementTable).enabled, "antes del primer hechizo son frascos y nada más")
	await cast_q()
	await passed(&"m2_fractura", "lanzar")
	await flasks()
	await passed(&"m2_fractura", "elementos")
	print("frascos: %d bien, %d fallas" % [passes, fails.size()])
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)
