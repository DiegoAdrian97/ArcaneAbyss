extends "res://tests/veinte_pasos.gd"
## Las misiones de la Ciudad de las Agujas, del nivel 20 en adelante, con mouse y teclado: tools/gd manos -- agujas

const VALLEY: Array[StringName] = [&"v1_costuras", &"v2_acero", &"v3_colmillo", &"v4_tormenta", &"v5_caravana", &"v6_camposanto", &"v7_cabezas",
	&"v8_letra", &"v10_campanero", &"v11_noche", &"v12_primero", &"e4_heraldo"]

func _run() -> void:
	GameSession.new_game(SLOT, "Agujas", &"normal")
	GameSession.world.region = &"ciudad"
	GameSession.character.quests.clear()
	for q in DONE + VALLEY:
		GameSession.character.quests[q] = {&"state": &"completada", &"step": 9, &"progress": 0}
	for r: RuneDefinition in Database.all(&"rune"):
		GameSession.unlock_rune(r.id)
	GameSession.world.flags[&"paso_agujas"] = true
	GameSession.character.level = 20
	await SceneRouter.start_game(SLOT)
	await loaded()
	buff()
	GameSession.character.attr[&"destreza"] = 1500
	GameSession.rebuild_stats()
	player.combatant.refill()
	InventoryService.add(LootService.make_item(&"espada_acero", 20))
	for it: ItemInstance in GameSession.character.inventory:
		if it.base_id == &"espada_acero":
			InventoryService.equip(it.uid)
			break
	check(QuestService.state(&"m6_agujas") == &"activa", "la historia sigue acá")
	await _all()
	check(GameSession.character.level >= 30, "termina en nivel %d" % GameSession.character.level, str(_levels))
	print("niveles al cerrar cada misión: ", _levels)
	print("agujas: %d bien, %d fallas" % [passes, fails.size()])
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)

func _meet(who: StringName, lines: Array) -> void:
	var mark := QuestPlaces.objective(&"m6_agujas")
	check(mark.get("id", &"") in [&"aurelio", &"selene", &"vera"], "m6: la marca va a una persona", str(mark.get("id", "")))
	await _visit(who)
	await talk(who, lines, "m6: charla con %s" % who)

func _all() -> void:
	check(step_id(&"m6_agujas") == "ordenes", "m6: llegar cuenta solo", step_id(&"m6_agujas"))
	await _meet(&"aurelio", ["¿Qué es la Orden?", "Encantado.", "Hasta luego."])
	await _meet(&"selene", ["¿Qué es el Círculo?", "Interesante.", "Puede ser."])
	await _meet(&"vera", ["¿Qué hace la Liga?", "Me sirve.", "Vuelvo."])
	check(QuestService.state(&"m6_agujas") == &"completada", "m6: completa")

	await _ask(&"ines", &"a1_papeles", "No tengo papeles.", "Los traigo.")
	await _hunt_at(&"a1_papeles", &"guardia_orden", zone("control_norte"))
	await _touch(&"a1_papeles", ["salvoconductos"])
	await _tell(&"ines", &"a1_papeles", "Acá están los papeles.", "Me gustan las cebollas.")

	await _ask(&"dorotea", &"a2_barriles", "Se te ve contar mesas.", "Te los traigo.")
	await _touch(&"a2_barriles", ["barril_dorotea_1", "barril_dorotea_2", "barril_dorotea_3"])
	await _tell(&"dorotea", &"a2_barriles", "Tres barriles, algo golpeados.", "Salud.")

	await _ask(&"modesta", &"a3_medida", "¿Qué te falta para coser?", "Voy por el hilo.")
	for s: EnemySpawner in get_tree().get_nodes_in_group(&"spawners").filter(func(n: Node) -> bool: return &"espectro_laton" in (n as EnemySpawner).enemy_ids and (n as EnemySpawner).wanted()):
		if step_id(&"a3_medida") != "hilo":
			break
		await teleport(s.global_position + Vector3(3, 0.3, 3))
		await frames(120)
		for e: Enemy in enemies(&"espectro_laton", s.global_position, 30.0):
			await kill(e)
	await passed(&"a3_medida", "hilo")
	await _tell(&"modesta", &"a3_medida", "Cinco madejas. Una me habló.", "Voy a volver.")
	check(InventoryService.merchant_stock(&"modesta").size() == 6 and InventoryService.merchant_stock(&"modesta").all(func(i: ItemInstance) -> bool: return i.rarity == &"conjunto"),
		"modesta vende dos conjuntos enteros")

	await _ask_node(&"aurelio", &"s10_orden_grietas", ["Sobre las grietas.", "Las sello."])
	await _touch(&"s10_orden_grietas", ["grieta_ciudad_1", "grieta_ciudad_2", "grieta_ciudad_3"])
	await _tell_node(&"aurelio", &"s10_orden_grietas", ["Sobre las grietas.", "Están selladas.", "Qué alivio."])
	await _ask_node(&"selene", &"s11_circulo_muestras", ["Sobre las muestras.", "Los junto."])
	await _touch(&"s11_circulo_muestras", ["muestra_grieta_1", "muestra_grieta_2", "muestra_grieta_3"])
	await _tell_node(&"selene", &"s11_circulo_muestras", ["Sobre las muestras.", "Acá están.", "Prefiero no saber."])

	await _ask(&"fermin", &"a5_callados", "Estás pálido, Fermín.", "La voy a buscar.")
	await _touch(&"a5_callados", ["vela_callados_0_1", "vela_callados_1_5", "vela_callados_3_0", "vela_callados_4_6"])
	if step_id(&"a5_callados") == "viuda":
		await _hunt_at(&"a5_callados", &"invocador_viuda", zone("los_callados"))
	await _tell(&"fermin", &"a5_callados", "La Viuda no vuelve.", "Que descansen.")

	await _ask(&"brigida", &"a6_cantera", "¿Mucho trabajo?", "En ese orden.")
	await _hunt_at(&"a6_cantera", &"guardian_laton", zone("cantera_agujas"))
	await _touch(&"a6_cantera", ["polvora_cantera_1", "polvora_cantera_2", "polvora_cantera_3"])
	await _touch(&"a6_cantera", ["detonar_cantera"])
	check(GameSession.flag(&"cantera_abierta", false), "cantera: el derrumbe voló")
	await _tell(&"brigida", &"a6_cantera", "Volé el derrumbe.", "¡De nada!")

	await _ask(&"erudito", &"a7_observatorio", "¿Algún libro que le falte?", "Voy a mirar.")
	await _to("observatorio", &"a7_observatorio")
	await teleport(pos_of("telescopio_mayor") + Vector3(4, 0.25, 0))
	await _cast(&"a7_observatorio", SpellFactory.make_key(&"fuego", &"proyectil", &"ninguno"), 3)
	await _siege(&"a7_observatorio", "telescopio_mayor")
	await _tell(&"erudito", &"a7_observatorio", "Miré. Me miraron.", "Miraba el pozo.")

	await _ask_node(&"vera", &"s12_liga_ascensor", ["Taller y ascensor.", "Te busco el engranaje.", "No pregunto."])
	await _touch(&"s12_liga_ascensor", ["engranaje_almacen"])
	if step_id(&"s12_liga_ascensor") == "guardianes":
		await _hunt_at(&"s12_liga_ascensor", &"guardian_laton", zone("almacen_quemado"))
	await _touch(&"s12_liga_ascensor", ["montar_engranaje"])
	check(GameSession.flag(&"ascensor_reparado", false), "ascensor reparado")

	await _ask(&"voss", &"a8_lista", "¿Qué necesita de mí?", "Traigo la lista.")
	await _touch(&"a8_lista", ["lista_desertores"])
	await _tell(&"voss", &"a8_lista", "Tengo la lista.", "Se me cayó en un brasero.")

	await _ask(&"perpetua", &"a9_frascos", "La noto molesta.", "Los decomiso.")
	await _hunt_at(&"a9_frascos", &"adepto_circulo", zone("parador_este"))
	await _touch(&"a9_frascos", ["frascos_parador", "frascos_callejon_1", "frascos_callejon_2"])
	await _tell(&"perpetua", &"a9_frascos", "Tres cajones, sin probar.", "Gracias, Perpetua.")

	await _ask(&"sabas", &"a10_dedos", "Le faltan piezas en la vitrina.", "Los traigo con lo que venga.")
	for i in 3:
		var at: Vector3 = [Vector3(-64, 0, 200), Vector3(206, 0, 66), Vector3(-214, 0, -58)][i]
		at += (Database.get_def(&"region", &"ciudad") as RegionDefinition).origin
		at.y = World.ground_y(at)
		await teleport(at + Vector3(3, 0.3, 3))
		await frames(120)
		var named := enemies(&"", at, 30.0).filter(func(e: Enemy) -> bool: return e.elite)
		check(not named.is_empty(), "ladrón %d: hay uno de élite" % (i + 1))
		for e: Enemy in named:
			await kill(e)
	await passed(&"a10_dedos", "elite")
	await _tell(&"sabas", &"a10_dedos", "Tres anillos. Y lo otro.", "Buen negocio.")

	await _ask(&"erudito", &"a11_caida", "¿Qué es ese zumbido?", "La apago.")
	await _to("aguja_caida", &"a11_caida")
	await _siege(&"a11_caida", "corazon_aguja")
	await _tell(&"erudito", &"a11_caida", "Dejó de zumbar.", "Que descanse.")

	await _ask(&"ines", &"a12_ferro", "¿Quién manda en el fortín?", "Yo me ocupo.")
	await teleport(zone("fortin_desertores") + Vector3(-6, 0.4, 0))
	var boss: Array = []
	var waited := 0
	while boss.is_empty() and waited < 600: # su modelo se carga recién al llegar
		await frames(30)
		waited += 30
		boss = enemies(&"capitan_ferro", zone("fortin_desertores"), 40.0)
	print("      Ferro tardó %d cuadros" % waited)
	check(not boss.is_empty(), "Ferro está en el fortín", "%s, enemigos %d, cerca %s" % [step_id(&"a12_ferro"),
		get_tree().get_node_count_in_group(&"enemies"), foes_at(zone("fortin_desertores"), 60.0)])
	if not boss.is_empty():
		var ferro := boss[0] as Boss
		ferro.start_fight(player.combatant)
		await teleport(ferro.home + Vector3(-70, 0.4, 0))
		await frames(30)
		check(not ferro.fighting and ferro.combatant.health == ferro.combatant.max_health(), "si te vas, Ferro vuelve a empezar")
		await teleport(zone("fortin_desertores") + Vector3(-6, 0.4, 0))
		var anima := SummonAlly.summon(player.combatant, ferro.home + Vector3(2, 0, 0))
		ferro.start_fight(anima.combatant)
		await frames(5)
		anima.expire()
		await frames(10)
		check(ferro.fighting and ferro.target == player.combatant, "si peleaba con un ánima y se va, sigue con vos")
	await clear_around(zone("fortin_desertores"), 40.0)
	for i in 30:
		if step_id(&"a12_ferro") != "ferro":
			break
		for e: Enemy in enemies(&"capitan_ferro", zone("fortin_desertores"), 60.0):
			await kill(e)
	await passed(&"a12_ferro", "ferro")
	EventBus.shrine_activated.emit(&"prueba")
	await frames(120)
	check(enemies(&"capitan_ferro", zone("fortin_desertores"), 60.0).is_empty(), "descansar no revive a Ferro")
	await _touch(&"a12_ferro", ["estandarte_ferro"])
	await _tell(&"ines", &"a12_ferro", "Ferro cayó.", "La puerta me sirve.")

	await _ask(&"vera", &"a13_bajada", "¿El ascensor aguanta?", "Bajo yo.")
	await _lift()
	check(UiManager.current == &"expedicion", "pantalla de expedición", str(UiManager.current))

func _ask_node(who: StringName, q: StringName, lines: Array) -> void:
	await _visit(who)
	await talk(who, lines, "%s: la ofrece %s" % [q, who])
	check(QuestService.state(q) == &"activa", "%s: aceptada" % q)

func _tell_node(who: StringName, q: StringName, lines: Array) -> void:
	await _visit(who)
	await talk(who, lines, "%s: se entrega a %s" % [q, who])
	check(QuestService.state(q) == &"completada", "%s: completa" % q, step_id(q))
	_levels.append(GameSession.character.level)

## El ascensor del pozo lleva al Umbral del Abismo; el estrato se elige en el umbral de allá.
func _lift() -> void:
	if GameSession.world.region == &"ciudad":
		await teleport(pos_of("ascensor_portal") + Vector3(0, 0.3, 1.0))
		await use(interactable("ascensor_portal"), "el ascensor")
		await frames(10)
		await loaded()
		check(GameSession.world.region == &"abismo", "el ascensor baja al Abismo", String(GameSession.world.region))
	await teleport(pos_of("ascensor_portal") + Vector3(0, 0.3, 1.0))
	await use(interactable("ascensor_portal"), "el umbral abre la expedición")
