extends "res://tests/manos_pasos.gd"
## Las doce misiones de Rescoldo del nivel 8 al 20, con mouse y teclado: tools/gd manos -- veinte
## El Acto I se da por hecho. Entre un lugar y otro se teletransporta: que se llega caminando lo prueba test_region_valle.

const DONE: Array[StringName] = [&"m1_despertar", &"m2_fractura", &"m3_runa", &"m4_cripta", &"m5_custodio", &"s1_nara", &"s2_herramientas", &"s3_santuario"]
var _levels: Array[int] = []

func _run() -> void:
	GameSession.new_game(SLOT, "Veinte", &"normal")
	await SceneRouter.start_game(SLOT)
	await loaded()
	GameSession.character.quests.clear()
	for q in DONE:
		GameSession.character.quests[q] = {&"state": &"completada", &"step": 9, &"progress": 0}
	for r: StringName in [&"fuego", &"proyectil", &"hielo", &"rayo", &"area", &"explosion", &"encadenamiento", &"persistencia", &"gravedad"]:
		GameSession.unlock_rune(r)
	GameSession.world.flags[&"fractura_cerrada"] = true
	GameSession.character.level = 8
	buff()
	GameSession.character.attr[&"destreza"] = 900
	GameSession.rebuild_stats()
	player.combatant.refill()
	InventoryService.add(LootService.make_item(&"espada_acero", 8))
	for it: ItemInstance in GameSession.character.inventory:
		if it.base_id == &"espada_acero":
			InventoryService.equip(it.uid)
			break
	EventBus.quest_updated.emit(&"")
	await _all()
	check(GameSession.character.level >= 19, "termina en nivel %d" % GameSession.character.level, str(_levels))
	print("niveles al cerrar cada misión: ", _levels)
	print("veinte: %d bien, %d fallas" % [passes, fails.size()])
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)

## Al lado del vecino y sin nadie persiguiéndonos.
func _visit(who: StringName) -> void:
	for i in 8:
		await teleport(npc(who).global_position + Vector3(1.6, 0, 1.0))
		await frames(60)
		if npc(who).mood() != &"miedo":
			return
		await clear_around(player.global_position, 40.0)

func _ask(who: StringName, q: StringName, ask: String, yes: String) -> void:
	await _visit(who)
	await talk(who, [ask, yes], "%s: la ofrece %s" % [q, who])
	check(QuestService.state(q) == &"activa", "%s: aceptada" % q)

func _tell(who: StringName, q: StringName, ask: String, yes: String) -> void:
	await _visit(who)
	await talk(who, [ask, yes], "%s: se entrega a %s" % [q, who])
	check(QuestService.state(q) == &"completada", "%s: completa" % q, step_id(q))
	_levels.append(GameSession.character.level)

func _to(id: String, q: StringName) -> void:
	var step := step_id(q)
	await teleport(zone(id) + Vector3(0, 0, 3))
	await passed(q, step)
	await frames(30)

## Usa los objetos de un paso, limpiando antes lo que haya alrededor.
func _touch(q: StringName, uids: Array) -> void:
	var step := step_id(q)
	for uid: String in uids:
		await teleport(pos_of(uid) + Vector3(1.7, 0.2, 0.6))
		await frames(40)
		await clear_around(pos_of(uid), 25.0)
		await use(interactable(uid), "%s: %s" % [q, uid])
	await passed(q, step)

func _siege(q: StringName, uid: String) -> void:
	var step := step_id(q)
	await teleport(pos_of(uid) + Vector3(1.7, 0.2, 0.6))
	await clear_around(pos_of(uid), 30.0)
	await use(interactable(uid), "%s: empieza" % uid)
	var director: EncounterDirector = interactable(uid).get("_director")
	check(director.running, "%s: vienen oleadas" % uid)
	for i in 80:
		if step_id(q) != step:
			break
		for e: Variant in director.alive.duplicate():
			if is_instance_valid(e) and not (e as Enemy).is_dead():
				check((e as Enemy).level >= GameSession.character.level - 1, "oleada a tu nivel", "%d" % (e as Enemy).level) if i == 0 else null
				await kill(e)
		await frames(30)
	await passed(q, step)

func _hunt_at(q: StringName, id: StringName, at: Vector3, radius := 45.0) -> void:
	await teleport(at + Vector3(4, 0.3, 4))
	await frames(120)
	var list := enemies(id, at, radius)
	check(not list.is_empty() and list.all(func(e: Enemy) -> bool: return e.level >= GameSession.character.level - 2), "%s: %s a tu nivel (%d)" % [q, id, GameSession.character.level],
		str(list.map(func(e: Enemy) -> int: return e.level)))
	await hunt(q, id, at, radius)

func _cast(q: StringName, key: String, times: int) -> void:
	var step := step_id(q)
	GameSession.character.loadout[&"q"] = StringName(key)
	EventBus.loadout_changed.emit()
	for i in times * 3:
		if step_id(q) != step:
			break
		player.caster.cooldowns.clear()
		player.combatant.refill()
		await press(PlayerCommand.SKILL_Q, 12)
		await frames(50)
	await passed(q, step, 1.0, key)

func _all() -> void:
	await _ask(&"ysra", &"v1_costuras", "¿Se terminó, entonces?", "Las coso.")
	await _touch(&"v1_costuras", ["fisura_valle_1", "fisura_valle_2", "fisura_valle_3"])
	check(GameSession.character.runes.has(&"escudo"), "runa de escudo")
	await _tell(&"ysra", &"v1_costuras", "Las tres están cerradas.", "La practico afuera.")

	GameSession.add_resource(&"mineral", 12, true)
	await _ask(&"bram", &"v2_acero", "¿Qué forjás ahora?", "Te las traigo.")
	for at: Vector3 in [Vector3(-87, 0, -75), Vector3(-141, 0, -87), Vector3(87, 0, -123), Vector3(135, 0, -117)]:
		if step_id(&"v2_acero") == "placas":
			at.y = World.ground_y(at)
			await teleport(at + Vector3(3, 0.3, 3))
			await frames(150)
			for e: Enemy in enemies(&"guardian", at, 30.0):
				await kill(e)
	await passed(&"v2_acero", "placas")
	await _tell(&"bram", &"v2_acero", "Mineral y placas, como pediste.", "Una espada.")

	await _ask(&"guardia", &"v3_colmillo", "¿Alguna queja de los pastores?", "Voy por él.")
	await _to("guarida_colmillo", &"v3_colmillo")
	await _hunt_at(&"v3_colmillo", &"acechador_colmillo", zone("guarida_colmillo"))
	await _touch(&"v3_colmillo", ["guarida_botin"])
	check(GameSession.character.runes.has(&"absorcion"), "runa de absorción")
	await _tell(&"guardia", &"v3_colmillo", "Colmillo no molesta más.", "Ovejas a salvo.")

	await _ask(&"nara", &"v4_tormenta", "¿Viste algo raro desde acá?", "Voy a ver para qué.")
	await _to("claro_rayo", &"v4_tormenta")
	await _touch(&"v4_tormenta", ["mastil_rayo_1", "mastil_rayo_2", "mastil_rayo_3"])
	await _siege(&"v4_tormenta", "tormenta_centro")
	check(GameSession.character.runes.has(&"electricidad"), "runa de electricidad")
	await _tell(&"nara", &"v4_tormenta", "Los rayos salían de una runa.", "Prometo no saludar.")

	await _ask(&"tobias", &"v5_caravana", "Se lo ve pálido, Tobías.", "Le traigo las palas.")
	await _to("caravana_tobias", &"v5_caravana")
	await _hunt_at(&"v5_caravana", &"hechicero", zone("caravana_tobias"))
	await _touch(&"v5_caravana", ["carga_caravana_1", "carga_caravana_2", "carga_caravana_3"])
	await _tell(&"tobias", &"v5_caravana", "Encontré sus «palas».", "Tome, las tres.")

	await _ask(&"aldeana", &"v6_camposanto", "¿Seguís contando campanas?", "Los mando a acostar.")
	await _to("camposanto", &"v6_camposanto")
	await _touch(&"v6_camposanto", ["tumba_abierta_0_1", "tumba_abierta_0_4", "tumba_abierta_2_0", "tumba_abierta_2_3"])
	if step_id(&"v6_camposanto") == "dormir":
		await _hunt_at(&"v6_camposanto", &"espectro", zone("camposanto"))
	await _touch(&"v6_camposanto", ["lapida_sin_nombre"])
	check(GameSession.character.runes.has(&"oscuridad"), "runa de oscuridad")
	await _tell(&"aldeana", &"v6_camposanto", "Ya no falta ninguno.", "Que descansen.")

	await _ask(&"guardia", &"v7_cabezas", "¿Qué es esa lista?", "Dame la lista.")
	for i in 3:
		var at: Vector3 = [Vector3(-95, 0, -118), Vector3(190, 0, 30), Vector3(-140, 0, 140)][i]
		at.y = World.ground_y(at)
		await teleport(at + Vector3(3, 0.3, 3))
		await frames(120)
		var named := enemies(&"", at, 30.0).filter(func(e: Enemy) -> bool: return e.elite)
		check(not named.is_empty(), "cabeza %d: hay uno de élite" % (i + 1))
		for e: Enemy in named:
			await kill(e)
	await passed(&"v7_cabezas", "elite")
	await _tell(&"guardia", &"v7_cabezas", "Tachá los tres.", "Avisame cuando se llene.")

	await _ask(&"ysra", &"v8_letra", "Dina dice que vos sabés de runas viejas.", "Voy a leerlas.")
	await _to("ermita_hundida", &"v8_letra")
	await _touch(&"v8_letra", ["inscripcion_ermita_1", "inscripcion_ermita_2", "inscripcion_ermita_3"])
	await _touch(&"v8_letra", ["altar_ermita"])
	check(GameSession.character.runes.has(&"arcano"), "runa arcana")
	await _tell(&"ysra", &"v8_letra", "Leí lo que tachó tu abuela.", "Decía tu nombre.")

	await _ask(&"ysra", &"v9_mano", "¿Te sirvo de algo con tantas runas?", "Mirá y aprendé.")
	await _cast(&"v9_mano", "electricidad.proyectil.ninguno", 3)
	await _cast(&"v9_mano", "oscuridad.proyectil.ninguno", 3)
	await _cast(&"v9_mano", "arcano.proyectil.ninguno", 3)
	await _cast(&"v9_mano", "fuego.escudo.ninguno", 2)
	await _cast(&"v9_mano", "hielo.proyectil.absorcion", 2)
	await _tell(&"ysra", &"v9_mano", "¿Aprobé?", "Gracias, maestra.")

	await _ask(&"aldeana", &"v10_campanero", "Estás blanca, Dina.", "Voy a callarla.")
	await _hunt_at(&"v10_campanero", &"espectro_campanero", zone("santuario_mudo"))
	await _touch(&"v10_campanero", ["badajo_mudo"])
	await _tell(&"aldeana", &"v10_campanero", "Le traje el badajo.", "Que no te suene más.")

	await _ask(&"guardia", &"v11_noche", "Se te llenó la hoja.", "Que vengan.")
	await _touch(&"v11_noche", ["faro_rescoldo_1", "faro_rescoldo_2", "faro_rescoldo_3"])
	await _siege(&"v11_noche", "asedio_rescoldo")
	await _tell(&"guardia", &"v11_noche", "No pasó ninguno.", "La puerta aguantó.")

	await _ask(&"ysra", &"v12_primero", "¿Por qué no se festeja?", "Voy a relevarlo.")
	await _hunt_at(&"v12_primero", &"guardian_primero", zone("primera_fractura"))
	await _touch(&"v12_primero", ["corazon_fractura"])
	await _tell(&"ysra", &"v12_primero", "Terminó la guardia.", "Lo quiero.")
