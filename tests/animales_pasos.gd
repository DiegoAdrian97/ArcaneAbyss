extends "res://tests/agujas_pasos.gd"
## Las dos misiones de monturas, de punta a punta: tools/gd manos -- animales

func _run() -> void:
	GameSession.new_game(SLOT, "Animales", &"normal")
	GameSession.character.quests.clear()
	for q in DONE:
		GameSession.character.quests[q] = {&"state": &"completada", &"step": 9, &"progress": 0}
	GameSession.character.level = 20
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
	InventoryService.add(LootService.make_item(&"espada_acero", 20))
	for it: ItemInstance in GameSession.character.inventory:
		if it.base_id == &"espada_acero":
			InventoryService.equip(it.uid)
			break

	await _ask(&"jacinta", &"e1_zaino", "¿Falta un caballo?", "Lo busco.")
	await _touch(&"e1_zaino", ["huella_zaino_1", "huella_zaino_2", "huella_zaino_3"])
	await _hunt_at(&"e1_zaino", &"acechador", zone("claro_zaino"))
	await _animal(&"e1_zaino", "zaino_suelto", &"caballo")
	await _tell(&"jacinta", &"e1_zaino", "El Zaino está bien.", "Lo voy a cuidar.")

	check(QuestService.state(&"m6_agujas") == &"", "sin el grifo nadie manda a las Agujas")
	GameSession.character.quests[&"v12_primero"] = {&"state": &"completada", &"step": 3, &"progress": 0}
	QuestService.check_auto_start()
	check(QuestService.state(&"e4_heraldo") == &"activa", "la última de El Abismo arranca sola")
	await _visit(&"evaristo")
	await talk(&"evaristo", ["¿Qué volvió a los Altos?", "Llego antes que ellos."], "e4 hablar con Evaristo")
	await passed(&"e4_heraldo", "hablar")
	await _touch(&"e4_heraldo", ["pluma_grifo_1", "pluma_grifo_2", "pluma_grifo_3"])
	await _siege(&"e4_heraldo", "nido_grifo")
	await clear_around(pos_of("nido_grifo"), 40.0)
	await _animal(&"e4_heraldo", "heraldo_nido", &"grifo")
	await _tell(&"evaristo", &"e4_heraldo", "Me dejó subir.", "Nos vemos desde arriba.")
	check(QuestService.state(&"m6_agujas") == &"activa", "con el grifo, la invitación a las Agujas")
	check(bool(GameSession.flag(&"paso_agujas", false)), "y el paso abierto")
	print("niveles al cerrar cada misión: ", _levels)
	print("animales: %d bien, %d fallas" % [passes, fails.size()])
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)

## Usa al animal, queda suelto y se lo puede montar ahí mismo.
func _animal(q: StringName, uid: String, id: StringName) -> void:
	for i in 60 * 15: # el grifo primero tiene que llegar volando
		if interactable(uid) and interactable(uid).enabled:
			break
		await frames(1)
	await clear_around(pos_of(uid), 60.0) # con pelea cerca el animal suelto se guarda solo
	GameSession.set_in_combat(false)
	await _touch(q, [uid])
	check(Mounts.owned(id) and is_instance_valid(player.riding.actor) and player.riding.actor.id == id, "%s: ya es tuyo" % id,
		"suyo %s, suelto %s, pelea %s" % [Mounts.owned(id), is_instance_valid(player.riding.actor), GameSession.in_combat])
	if is_instance_valid(player.riding.actor):
		await teleport(player.riding.actor.global_position + Vector3(1.8, 0.3, 0))
		for i in 60 * 20: # recién terminó la pelea: hasta que no pasa, no se monta
			if not GameSession.in_combat:
				break
			await frames(1)
		await press(PlayerCommand.MOUNT)
		await frames(30)
		check(player.riding.active() and player.riding.id == id, "%s: se monta" % id)
		await press(PlayerCommand.MOUNT)
		await frames(20)
