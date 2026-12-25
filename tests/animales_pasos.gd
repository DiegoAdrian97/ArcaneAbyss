extends "res://tests/agujas_pasos.gd"
## Las cuatro misiones de monturas, de punta a punta: tools/gd manos -- animales

func _run() -> void:
	GameSession.new_game(SLOT, "Animales", &"normal")
	GameSession.character.quests.clear()
	for q in DONE + ([&"v1_costuras", &"v3_colmillo", &"m6_agujas", &"a7_observatorio"] as Array[StringName]):
		GameSession.character.quests[q] = {&"state": &"completada", &"step": 9, &"progress": 0}
	GameSession.world.flags[&"paso_agujas"] = true
	GameSession.character.level = 14
	await SceneRouter.start_game(SLOT)
	await loaded()
	for i in 6000:
		if World.current.continent.regions.size() == 2:
			break
		await get_tree().process_frame
	buff()
	GameSession.character.attr[&"destreza"] = 1500
	GameSession.rebuild_stats()
	player.combatant.refill()
	InventoryService.add(LootService.make_item(&"espada_acero", 14))
	for it: ItemInstance in GameSession.character.inventory:
		if it.base_id == &"espada_acero":
			InventoryService.equip(it.uid)
			break

	await _ask(&"jacinta", &"e1_zaino", "¿Falta un caballo?", "Lo busco.")
	await _touch(&"e1_zaino", ["huella_zaino_1", "huella_zaino_2", "huella_zaino_3"])
	await _hunt_at(&"e1_zaino", &"acechador", zone("claro_zaino"))
	await _animal(&"e1_zaino", "zaino_suelto", &"caballo")
	await _tell(&"jacinta", &"e1_zaino", "El Zaino está bien.", "Lo voy a cuidar.")

	await _ask(&"jacinta", &"e2_aniceto", "¿Ese buey está bien?", "Lo arreglo.")
	GameSession.add_resource(&"madera", 25, true)
	await passed(&"e2_aniceto", "madera")
	var wood := GameSession.resource(&"madera")
	await _touch(&"e2_aniceto", ["corral_jacinta"])
	check(GameSession.resource(&"madera") == wood - 20, "el corral se lleva la madera", str(GameSession.resource(&"madera")))
	await _tell(&"jacinta", &"e2_aniceto", "El corral ya se para solo.", "Vamos, Aniceto.")
	check(Mounts.owned(&"buey"), "Aniceto es tuyo")

	await _ask(&"nara", &"e3_noche", "¿De qué son esas huellas?", "La voy a buscar.")
	await _touch(&"e3_noche", ["huella_noche_1", "huella_noche_2", "huella_noche_3"])
	await _hunt_at(&"e3_noche", &"hechicero", zone("claro_jaula"))
	await clear_around(zone("claro_jaula"), 40.0)
	await _animal(&"e3_noche", "jaula_noche", &"pantera")
	await _tell(&"nara", &"e3_noche", "La solté. Me siguió.", "Se llama Noche.")

	await _ask(&"erudito", &"e4_heraldo", "¿Qué dibujás?", "Llego antes.")
	await _touch(&"e4_heraldo", ["pluma_grifo_1", "pluma_grifo_2", "pluma_grifo_3"])
	await _siege(&"e4_heraldo", "nido_grifo")
	await clear_around(pos_of("nido_grifo"), 40.0)
	await _animal(&"e4_heraldo", "heraldo_nido", &"grifo")
	await _tell(&"erudito", &"e4_heraldo", "Las patas de adelante son de águila.", "Te mando saludos desde arriba.")
	print("niveles al cerrar cada misión: ", _levels)
	print("animales: %d bien, %d fallas" % [passes, fails.size()])
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)

## Usa al animal, queda suelto y se lo puede montar ahí mismo.
func _animal(q: StringName, uid: String, id: StringName) -> void:
	await _touch(q, [uid])
	check(Mounts.owned(id) and is_instance_valid(player.riding.actor) and player.riding.actor.id == id, "%s: ya es tuyo" % id)
	if is_instance_valid(player.riding.actor):
		await teleport(player.riding.actor.global_position + Vector3(1.8, 0.3, 0))
		await press(PlayerCommand.MOUNT)
		await frames(30)
		check(player.riding.active() and player.riding.id == id, "%s: se monta" % id)
		await press(PlayerCommand.MOUNT)
		await frames(20)
