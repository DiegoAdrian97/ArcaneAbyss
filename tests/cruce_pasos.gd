extends "res://tests/partida_bot_pasos.gd"
## El continente: la ciudad se arma detrás mientras se juega en el valle, y se va y se vuelve caminando por el desfiladero.

func _run() -> void:
	GameSession.new_game(SLOT, "Cruce", &"normal")
	GameSession.character.level = 25
	GameSession.world.flags[&"paso_agujas"] = true
	await SceneRouter.start_game(SLOT)
	await loaded()
	buff()
	var c := World.current.continent
	check(c != null and c.regions.has(&"valle"), "el valle está en el continente")
	var worst := 0.0
	var spikes: Array[float] = []
	var t0 := Time.get_ticks_msec()
	while not c.regions.has(&"ciudad") and Time.get_ticks_msec() - t0 < 120000:
		var f := Time.get_ticks_usec()
		await get_tree().process_frame
		var ms := (Time.get_ticks_usec() - f) / 1000.0
		if ms > 25.0:
			spikes.append(snappedf(ms, 0.1))
		worst = maxf(worst, ms)
	check(c.regions.has(&"ciudad"), "la ciudad llega sola", "%d ms" % (Time.get_ticks_msec() - t0))
	print("      en %.1f s · peor cuadro %.1f ms · tirones de más de 25 ms: %s" % [(Time.get_ticks_msec() - t0) / 1000.0, worst, spikes])
	check(get_tree().get_nodes_in_group(&"atmosfera").size() == 1, "un solo cielo")
	await _walk_to(Vector3(0, 0, 356), Vector3(0, 0, 419), &"ciudad")
	check((get_tree().get_first_node_in_group(&"atmosfera") as Atmosphere).region_id == &"ciudad", "el cielo es el de la ciudad")
	check(QuestPlaces.find(&"ines").size() > 0 and QuestPlaces.find(&"ysra").size() > 0, "se encuentra gente de las dos regiones")
	await _walk_to(Vector3(0, 0, 419), Vector3(0, 0, 354), &"valle")
	check(c.regions.size() == 2, "las dos siguen cargadas")
	# El santuario de la otra región, sin pantalla de carga.
	var back := player.global_position
	await clear_around(player.global_position, 60.0) # en plena pelea el santuario no atiende, y cruzando puede haberse sumado alguien
	await calm(60.0)
	await teleport(back) # peleando pudo cruzarse
	await calm(60.0)
	GameSession.world.shrines[&"ciudad/plaza"] = 1
	for n: Node in get_tree().get_nodes_in_group(&"interactable"):
		if n is Shrine and Region.id_of(n) == &"ciudad":
			(n as Shrine).interact(player)
			break
	var there: Array = Shrine.travel_list().filter(func(s: Dictionary) -> bool: return s.region == &"ciudad")
	var before := player
	if check(there.size() == 1, "el santuario queda anotado en la ciudad", "%s, en combate %s, cerca %s" % [there, GameSession.in_combat, foes_at(player.global_position, 60.0)]):
		World.current.travel(there[0].id)
	await frames(30)
	check(player == before and GameSession.world.region == &"ciudad", "viajar es al instante", String(GameSession.world.region))
	var e := c.edge(Vector3(0, 60, 1000))
	check(absf(e.left - (MundoData.Z0 + MundoData.LADO - Mundo.BORDE - Continent.EDGE - 1000)) < 0.1 and e.back == Vector3(0, 0, -1), "borde sur", str(e))
	check(c.edge(Vector3(0, 60, 384)).left > 200.0, "entre las dos no hay borde", str(c.edge(Vector3(0, 60, 384))))
	# Entrar a una mazmorra con la vecina a medio armar no deja nada colgado.
	for wait: int in [1, 40, 160]:
		await SceneRouter.goto_region(&"valle", &"inicio")
		await frames(wait)
		await SceneRouter.goto_dungeon({&"id": &"cripta_fractura", &"active": true, &"seed": 7, &"stratum": 0, &"depth": 1, &"modifiers": []})
		await frames(30)
		check(World.current.continent == null and World.current.get_children().filter(func(n: Node) -> bool: return n is Region or n is Continent).is_empty(), "a la mazmorra a los %d cuadros" % wait)
	print("cruce: %d bien, %d fallas" % [passes, fails.size()])
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)

func _walk_to(from: Vector3, to: Vector3, region: StringName) -> void:
	from.y = World.ground_y(from) + 0.3
	to.y = World.ground_y(to)
	await teleport(from)
	await frames(30)
	await walk_line(to, 2.0, 30.0)
	check(flat_dist(player.global_position, to) < 3.0, "se cruza a pie hasta %s" % region, "quedó en %s, piso %.1f" % [player.global_position.round(), World.ground_y(player.global_position)])
	await frames(30)
	check(GameSession.world.region == region and World.current.level_root == World.current.continent.regions[region], "ya es %s" % region, String(GameSession.world.region))
