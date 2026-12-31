extends "res://tests/agujas_pasos.gd"
## Las misiones de las zonas nuevas, valle y ciudad, con mouse y teclado: tools/gd manos -- confines [ciudad]

func _run() -> void:
	var town := OS.get_cmdline_user_args().has("ciudad")
	GameSession.new_game(SLOT, "Confines", &"normal")
	GameSession.world.region = &"ciudad" if town else &"valle"
	GameSession.character.quests.clear()
	for q in DONE + VALLEY + ([&"e4_heraldo", &"m6_agujas", &"m7_ecos"] as Array[StringName]) + (([&"a7_observatorio", &"a9_frascos", &"a11_caida", &"a12_ferro"] if town else []) as Array):
		GameSession.character.quests[q] = {&"state": &"completada", &"step": 9, &"progress": 0}
	for r: RuneDefinition in Database.all(&"rune"):
		GameSession.unlock_rune(r.id)
	GameSession.world.flags[&"paso_agujas"] = true
	GameSession.character.level = 30 if town else 10
	await SceneRouter.start_game(SLOT)
	await loaded()
	buff()
	GameSession.character.attr[&"destreza"] = 1500
	GameSession.rebuild_stats()
	player.combatant.refill()
	InventoryService.add(LootService.make_item(&"espada_acero", 20 if town else 10)) # con más nivel que el jugador no se puede empuñar
	for it: ItemInstance in GameSession.character.inventory:
		if it.base_id == &"espada_acero":
			InventoryService.equip(it.uid)
			break
	check(player.combat.weapon_kind() == &"espada", "con la espada en la mano") # si no, una recompensa al azar ocupa la mano
	if town:
		await _town()
	else:
		await _valley()
	print("confines %s: %d bien, %d fallas" % ["ciudad" if town else "valle", passes, fails.size()])
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)

func _valley() -> void:
	await _ask_node(&"delfina", &"v20_salto", ["¿Qué pasó con el agua?", "Voy a ver qué hay detrás."])
	await _hunt_at(&"v20_salto", &"espectro", zone("salto_pardo"), 60.0)
	await _touch(&"v20_salto", ["hueco_salto"])
	await _tell_node(&"delfina", &"v20_salto", ["Miré detrás.", "Jabones. Catorce.", "Se lo digo."])

	await _ask_node(&"hilario", &"v21_girasoles", ["¿Qué les pasa a los girasoles?", "Lo reviso."])
	await _touch(&"v21_girasoles", ["girasol_torcido_1", "girasol_torcido_2", "girasol_torcido_3"])
	await _touch(&"v21_girasoles", ["espantapajaros_trigal"])
	if step_id(&"v21_girasoles") == "huesos":
		await _hunt_at(&"v21_girasoles", &"esbirro_oseo", pos_of("espantapajaros_trigal"), 40.0)
	await clear_around(npc(&"hilario").global_position, 60.0) # los huesos que sobran lo tienen asustado
	await _tell_node(&"hilario", &"v21_girasoles", ["Sobre el espantapájaros.", "Dejale el sombrero. Cuidaba lo que había abajo."])

	await _ask_node(&"amparo", &"v22_costillar", ["¿Te falta algo?", "Te los consigo."])
	await _touch(&"v22_costillar", ["diente_coloso_1", "diente_coloso_2", "diente_coloso_3"])
	if step_id(&"v22_costillar") == "guardian":
		await _hunt_at(&"v22_costillar", &"guardian_musgo", zone("costillar"), 50.0)
	await _tell_node(&"amparo", &"v22_costillar", ["Tengo los dientes.", "Con él."])

	await _ask_node(&"sargento_montiel", &"v23_batalla", ["¿Puedo ayudar?", "Hecho."])
	await _touch(&"v23_batalla", ["bandera_batalla_1", "bandera_batalla_2"])
	await _siege(&"v23_batalla", "dos_banderas")
	await _tell_node(&"sargento_montiel", &"v23_batalla", ["Terminó, sargento.", "Nadie, sargento. Se hizo de noche.", "Descanse, sargento."])

	await _ask_node(&"evaristo", &"v25_miradores", ["¿Qué le falta al mapa?", "Me gusta caminar."])
	await _touch(&"v25_miradores", ["vista_altos", "vista_cuervos", "vista_templo", "vista_sur", "vista_delta"])
	await _tell_node(&"evaristo", &"v25_miradores", ["Miré desde los cinco.", "Se ve que el valle es más grande que tu mapa.", "Que quede bien escrito."])
	await _ask_node(&"evaristo", &"v24_musica", ["¿Qué dice acá: \"no acercarse, desafinan\"?", "Voy a callarlos."])
	await _to("hongal", &"v24_musica")
	await _touch(&"v24_musica", ["hongo_cantor_1", "hongo_cantor_2", "hongo_cantor_3"])
	await _touch(&"v24_musica", ["caja_musica"])
	if step_id(&"v24_musica") == "coro":
		await _hunt_at(&"v24_musica", &"espectro", zone("hongal"), 40.0)
	check(QuestService.state(&"v24_musica") == &"completada", "v24: completa")

func _town() -> void:
	await _ask_node(&"nelida", &"a20_catarata", ["¿Qué encontraste?", "Las busco."])
	await _touch(&"a20_catarata", ["botella_rio_1", "botella_rio_2", "botella_rio_3"])
	await _touch(&"a20_catarata", ["hueco_catarata"])
	if step_id(&"a20_catarata") == "ahogados":
		await _hunt_at(&"a20_catarata", &"espectro_laton", npc(&"nelida").global_position, 60.0)
	await _tell_node(&"nelida", &"a20_catarata", ["Leí lo de atrás.", "No tenía firma.", "Cuidate."])

	await _ask_node(&"remedios", &"a21_cosecha", ["¿Problemas con la cosecha?", "Los traigo."])
	await _to("guarida_canada", &"a21_cosecha")
	await _hunt_at(&"a21_cosecha", &"esbirro_oseo_laton", zone("guarida_canada"), 40.0)
	if step_id(&"a21_cosecha") == "jefe":
		await _hunt_at(&"a21_cosecha", &"guardian_laton", zone("guarida_canada"), 40.0)
	await _touch(&"a21_cosecha", ["barril_alba_1", "barril_alba_2", "barril_alba_3"])
	await _tell_node(&"remedios", &"a21_cosecha", ["Tus barriles están libres.", "No te voy a contar cómo.", "A tu salud."])

	await _ask_node(&"ulises", &"a26_catalejos", ["¿Tenés mapas de la región?", "Te falta ver esos lugares de arriba.", "Voy por la fe de erratas."])
	await _touch(&"a26_catalejos", ["vista_faro", "vista_lago", "vista_este"])
	await _tell_node(&"ulises", &"a26_catalejos", ["Miré desde los tres.", "El mar no está.", "Gracias, Ulises."])
	await _ask_node(&"eliseo", &"a22_faro", ["¿Le pasa algo al faro?", "Vamos."])
	await _hunt_at(&"a22_faro", &"saboteador_faro", pos_of("lampara_faro"), 35.0)
	await _siege(&"a22_faro", "lampara_faro")
	await _tell_node(&"eliseo", &"a22_faro", ["La lámpara está encendida.", "Dejala prendida."])

	await _ask_node(&"flora", &"a23_invernadero", ["¿Qué pasa adentro?", "Voy a podar."])
	await _touch(&"a23_invernadero", ["semilla_flora_1", "semilla_flora_2", "semilla_flora_3", "semilla_flora_4"])
	if step_id(&"a23_invernadero") == "musgo":
		await _hunt_at(&"a23_invernadero", &"guardian_laton", zone("invernadero"), 40.0)
	await _touch(&"a23_invernadero", ["bulbo_flora"])
	await _tell_node(&"flora", &"a23_invernadero", ["Traigo semillas y un bulbo.", "Listo.", "Que crezcan calladas."])

	await _ask_node(&"gualberto", &"a24_arena", ["¿Quién pelea?", "Preparate a gritar."])
	await _siege(&"a24_arena", "campana_arena")
	await _tell_node(&"gualberto", &"a24_arena", ["Vengo a cobrar.", "Un placer."])

	await _ask_node(&"nelida", &"a25_circo", ["¿Eso que se oye es música?", "Voy en tu lugar."])
	await _touch(&"a25_circo", ["cartel_circo_1", "cartel_circo_2", "cartel_circo_3"])
	await _siege(&"a25_circo", "funcion_circo")
	await _tell_node(&"nelida", &"a25_circo", ["El circo cerró.", "Tres números. Aplaudí al final.", "Gracias."])


	# Una noche en la posada
	GameSession.add_resource(&"oro", 50, true)
	var day := GameSession.world.day
	GameSession.world.hour = 15.0
	await _visit(&"consuelo")
	await talk(&"consuelo", ["Dormir un rato (20 de oro).", "Hasta mañana."], "posada")
	check(GameSession.world.day == day + 1 and absf(GameSession.world.hour - 7.0) < 0.2, "se duerme hasta la mañana", "%d %.1f" % [GameSession.world.day, GameSession.world.hour])
