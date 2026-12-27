extends "res://tests/partida_bot_pasos.gd"
## Con enemigos de verdad: las paredes de hechizo frenan, lo que inmoviliza inmoviliza, y el mundo no se detiene con una pantalla abierta.
##   T=500 tools/gd run --fixed-fps 60 -s res://tests/paredes.gd

const SPOT := Vector3(-20, 0, 146)

func _run() -> void:
	GameSession.new_game(0, "Paredes", &"normal")
	await SceneRouter.start_game(0)
	await loaded()
	GameSession.character.quests.clear()
	buff()
	teleport(Vector3(SPOT.x, World.ground_y(SPOT) + 0.1, SPOT.z))
	await frames(30)
	await _walls()
	await _shots()
	await _holds()
	await _running_world()
	print("paredes: %d fallas" % fails.size())
	get_tree().quit(1 if fails else 0)

func _foe(id: StringName, far: float) -> Enemy:
	var at := player.global_position + Vector3(0, 0, -far)
	at.y = World.ground_y(at) + 0.1
	var e := EnemyFactory.spawn(id, 5, at, {"parent": World.current.level_root})
	e.raider = true # la prueba es en la plaza, adonde los demás no entran
	e.combatant.stats.set_base(&"vida_max", 100000.0)
	e.combatant.refill()
	e.engage(player.combatant)
	return e

func _drop(e: Enemy) -> void:
	e.queue_free()
	for a: Node in get_tree().get_nodes_in_group(&"spell_areas"):
		(a as SpellArea).finish()
	player.combatant.refill()
	await frames(10)

func _walls() -> void:
	var free := _foe(&"esbirro_oseo", 9.0)
	var t0 := 0
	while free.global_position.distance_to(player.global_position) > 2.6 and t0 < 600:
		t0 += 1
		await frames(1)
	await _drop(free)
	check(t0 < 400, "sin pared llega", "%.1f s" % (t0 / 60.0))
	player.combatant.stats.add_flag(&"prueba", &"muro")
	for element: StringName in SpellFactory.ELEMENTS:
		for id: StringName in [&"esbirro_oseo", &"acechador", &"espectro"]:
			var e := _foe(id, 8.0)
			await frames(5)
			var s := SpellFactory.build(element, &"area", &"persistencia", player.combatant)
			var a := SpellArea.cast(player.combatant, s, Vector3(player.global_position.x, World.ground_y(player.global_position + Vector3(0, 0, -4)), player.global_position.z - 4.0), Vector3(0, 0, -1))
			if a.mode != &"wall":
				if id == &"esbirro_oseo":
					print("  %s: esa zona no es pared" % element)
				await _drop(e)
				continue
			a.left = 12.0
			var through := false
			var hurt := 0
			var life := player.combatant.health
			var last := e.global_position
			var closest := INF
			for i in 600:
				await frames(1)
				if not is_instance_valid(a):
					break
				var local := a.to_local(e.global_position)
				if signf(local.z) != signf(a.to_local(last).z) and absf(local.x) < a.wall_length * 0.5:
					through = through or e.global_position.distance_to(last) < 2.0 # un teletransporte sí pasa
				if player.combatant.health < life - 0.01 and SpellArea.between(e.global_position, player.global_position) and not id == &"espectro":
					hurt += 1
				life = player.combatant.health
				last = e.global_position
				closest = minf(closest, absf(local.z))
			check(not through, "%s: %s no la cruza" % [element, id])
			check(hurt == 0, "%s: %s no pega a través" % [element, id], str(hurt))
			print("    ancho %.1f, se arrimó a %.2f, terminó a %.1f m del jugador" % [a.wall_length if is_instance_valid(a) else 0.0, closest, e.global_position.distance_to(player.global_position)])
			await _drop(e)

## Hielo, gravedad y arcano también paran lo que tiran los enemigos; el fuego no.
func _shots() -> void:
	for element: StringName in [&"hielo", &"gravedad", &"fuego"]:
		var e := _foe(&"hechicero", 9.0)
		e.set_physics_process(false)
		var a := SpellArea.cast(player.combatant, SpellFactory.build(element, &"area", &"persistencia", player.combatant), player.global_position + Vector3(0, 0, -4), Vector3(0, 0, -1))
		a.left = 5.0
		var life := player.combatant.health
		var from := e.global_position + Vector3.UP * 1.3
		EnemyProjectile.fire(e, e.combatant, from, player.combatant.aim_point() - from, 14.0, 20.0, &"arcano", {})
		await frames(70)
		check((player.combatant.health < life - 1.0) == (element == &"fuego"), "%s: el tiro %s" % [element, "pasa" if element == &"fuego" else "se frena"])
		await _drop(e)

func _moved(e: Enemy, n: int) -> float:
	var from := e.global_position
	var far := 0.0
	for i in n:
		await frames(1)
		far = maxf(far, flat_dist(from, e.global_position))
	return far

func _holds() -> void:
	for id: StringName in [&"congelado", &"aturdido"]:
		for foe: StringName in [&"esbirro_oseo", &"acechador", &"espectro"]:
			var e := _foe(foe, 9.0)
			await frames(40)
			e.combatant.apply_status(id, 1.5, 0.0, player.combatant)
			await frames(6)
			var d := await _moved(e, 70)
			check(d < 0.35, "%s deja quieto a %s" % [id, foe], "%.2f m" % d)
			await _drop(e)
	var e := _foe(&"esbirro_oseo", 9.0)
	await frames(30)
	var ice := SpellFactory.build(&"hielo", &"proyectil", &"ninguno", player.combatant)
	for i in 3:
		SpellEffects.hit(player.combatant, ice, e.combatant)
		await frames(4)
	check(e.combatant.has_status(&"congelado"), "tres golpes de hielo congelan")
	await _drop(e)
	e = _foe(&"esbirro_oseo", 9.0)
	await frames(30)
	var grip := SpellFactory.build(&"gravedad", &"rayo", &"persistencia", player.combatant)
	SpellEffects.hit(player.combatant, grip, e.combatant, 0.2, {"pull_to": e.global_position, "knockback": 0.0})
	var held := await _moved(e, 50)
	check(held < 0.9, "la gravedad sujeta", "%.2f m" % held)
	await _drop(e)
	e = _foe(&"esbirro_oseo", 9.0)
	await frames(20)
	var zone_ := SpellArea.cast(player.combatant, SpellFactory.build(&"gravedad", &"area", &"ninguno", player.combatant), e.global_position, Vector3.FORWARD)
	zone_.left = 5.0
	await frames(180)
	check(flat_dist(e.global_position, zone_.global_position if is_instance_valid(zone_) else Vector3.INF) < 2.0, "la zona de gravedad no lo deja salir")
	await _drop(e)

func _running_world() -> void:
	for screen: StringName in [&"pausa", &"mapa", &"inventario", &"misiones", &"opciones", &"dialogo"]:
		var e := _foe(&"esbirro_oseo", 9.0)
		await frames(10)
		var hour := GameSession.world.hour
		UiManager.open(screen, {"npc": &"lio", "dialogue": (Database.get_def(&"npc", &"lio") as NpcDefinition).dialogue})
		var from := player.global_position
		var look := player.look_yaw
		player.get_node(^"PlayerInput").set_physics_process(true)
		Input.action_press(&"mover_adelante")
		Input.action_press(&"atacar")
		var d := await _moved(e, 60)
		Input.action_release(&"mover_adelante")
		Input.action_release(&"atacar")
		check(not get_tree().paused and d > 1.0 and GameSession.world.hour != hour, "%s: el mundo sigue" % screen, "enemigo %.1f m" % d)
		check(flat_dist(from, player.global_position) < 0.4 and is_equal_approx(look, player.look_yaw) and player.combat.action == &"", "%s: el jugador no se mueve ni pega" % screen, "%.2f m, %s" % [flat_dist(from, player.global_position), player.combat.action])
		UiManager.close()
		await _drop(e)
	var lio := npc(&"lio")
	teleport(lio.global_position + Vector3(1.2, 0.2, 0))
	await frames(20)
	lio.talk(player)
	var at := lio.global_position
	lio.goal = at + Vector3(12, 0, 0) # la rutina lo manda a otro lado en medio de la charla
	lio.walking = true
	await frames(420)
	check(UiManager.current != &"" and flat_dist(at, lio.global_position) < 0.3, "el vecino se queda mientras charlan", "%.1f m" % flat_dist(at, lio.global_position))
	UiManager.close()
	await frames(5)
	UiManager.open(&"mapa")
	player.combatant.apply_status(&"quemado", 1.0, 5.0)
	UiManager.open(&"muerte", {"lost": {}})
	check(get_tree().paused, "la pantalla de muerte sí detiene")
	UiManager.close()
