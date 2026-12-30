extends "res://tests/partida_bot_pasos.gd"
## Cruza el mundo abierto de punta a punta: el suelo tiene que estar siempre, sin caídas ni pantallas de carga.

const RUTA: Array = [[0, 340, &"valle"], [-900, -300, &"valle"], [-3050, 1330, &"pantano_almas"], [-2900, 3650, &"sumergido"], [-1900, 2300, &""],
	[1900, 2300, &""], [3050, 3700, &"dimension_vacio"], [3150, 1250, &"desierto_cristal"], [3050, -1550, &"calcinadas"], [-150, -2540, &"cumbres_eternas"], [0, 0, &"valle"]]

func _run() -> void:
	GameSession.new_game(SLOT, "Mundo", &"normal")
	GameSession.character.level = 60
	GameSession.world.flags[&"paso_agujas"] = true
	await SceneRouter.start_game(SLOT)
	await loaded()
	buff()
	var c := World.current.continent
	var speed := 14.0
	print("      al empezar: %.0f MB" % (OS.get_static_memory_usage() / 1048576.0))
	var zones := {}
	var missing := 0
	var gaps := 0
	var bad := 0
	var worst := 0.0
	var spikes := 0
	var frames_ := 0
	var loaded_max := 0
	for i in range(1, 3 if OS.get_cmdline_user_args().has("corto") else RUTA.size()):
		var a := Vector2(RUTA[i - 1][0], RUTA[i - 1][1])
		var b := Vector2(RUTA[i][0], RUTA[i][1])
		var length := a.distance_to(b)
		var d := 0.0
		while d < length:
			d += speed / 60.0
			var q := a.lerp(b, minf(d / length, 1.0))
			var h := World.ground_y(Vector3(q.x, 0, q.y))
			player.global_position = Vector3(q.x, h + 0.05, q.y)
			player.velocity = Vector3((b - a).normalized().x, 0, (b - a).normalized().y) * speed
			var t := Time.get_ticks_usec()
			await get_tree().physics_frame
			var ms := (Time.get_ticks_usec() - t) / 1000.0
			frames_ += 1
			worst = maxf(worst, ms)
			spikes += int(ms > 50.0)
			if ms > 50.0:
				print("      tirón de %.0f ms en %s, sectores %d, regiones %s" % [ms, q.round(), c.mundo.sectores.size(), c.regions.keys()])
			if frames_ % 20 == 0:
				loaded_max = maxi(loaded_max, c.mundo.sectores.size())
				zones[GameSession.world.region] = true
				var at := Vector3(q.x, h, q.y)
				if not is_instance_valid(c.under(at)):
					missing += 1
				else:
					var hit := player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 60, at + Vector3.DOWN * 8, 1))
					if hit.is_empty():
						gaps += 1
						if gaps < 6:
							print("      sin piso en %s (%s)" % [at.round(), c.under(at).name])
					elif not is_instance_valid(World.current.level_root):
						bad += 1
		if RUTA[i][2] != &"":
			await frames(60)
			check(GameSession.world.region == RUTA[i][2], "llega a %s" % RUTA[i][2], String(GameSession.world.region))
	check(missing == 0, "siempre hay suelo cargado", "%d de %d" % [missing, frames_ / 20])
	check(gaps == 0, "siempre hay piso", str(gaps))
	check(bad == 0, "siempre hay nivel")
	check(zones.size() >= 8, "zonas pisadas", str(zones.keys()))
	print("      %d cuadros, peor %.1f ms, %d de más de 50 ms, hasta %d sectores, %.0f MB" % [frames_, worst, spikes, loaded_max, OS.get_static_memory_usage() / 1048576.0])
	# El río del archipiélago: a pie te devuelve, volando se pasa.
	await SceneRouter.goto_region(&"archipielago", &"inicio")
	await loaded()
	check(GameSession.world.region == &"archipielago", "se aparece en el archipiélago", String(GameSession.world.region))
	# A pie, el río que la rodea te devuelve a la orilla; volando se pasa.
	var bank := Vector3.INF
	var x := 0.0
	var edge := 0.0
	while bank == Vector3.INF and edge < 1600.0: # del centro hacia el norte hasta el agua honda
		edge += 4.0
		if Mundo.datos().agua_en(x, 3560 - edge) - Mundo.datos().alto_en(x, 3560 - edge) > 2.5:
			bank = Vector3(x, 0, 3560 - edge)
	var dry := bank + Vector3(0, 0, 30)
	while Mundo.datos().agua_en(dry.x, dry.z) > -100.0 and Mundo.datos().agua_en(dry.x, dry.z) > Mundo.datos().alto_en(dry.x, dry.z):
		dry.z += 4.0
	await World.current.continent.mundo.alrededor(dry)
	dry.y = World.ground_y(dry)
	player.place(Transform3D(Basis.IDENTITY, dry + Vector3.UP * 0.1))
	await frames(90)
	bank.y = World.ground_y(bank)
	player.place(Transform3D(Basis.IDENTITY, bank + Vector3.UP * 0.1))
	await frames(150)
	check(player.global_position.distance_to(dry) < 12.0, "el río te devuelve a la orilla", "%s, orilla %s" % [player.global_position.round(), dry.round()])
	# Guardar en campo abierto y volver al mismo lugar; viajar a un santuario de otra zona; armar todo sin quedar colgado.
	await SceneRouter.goto_region(&"desierto_cristal", &"inicio")
	await loaded()
	var spot := player.global_position
	check(SaveService.save(SLOT) == OK, "guarda")
	await SceneRouter.start_game(SLOT)
	await loaded()
	check(GameSession.world.region == &"desierto_cristal" and player.global_position.distance_to(spot) < 3.0, "vuelve donde guardó", "%s %s / %s" % [GameSession.world.region, player.global_position.round(), spot.round()])
	var near: Array = get_tree().get_nodes_in_group(&"interactable").filter(func(n: Node) -> bool: return n is Shrine)
	check(not near.is_empty(), "hay santuario en la puerta")
	if not near.is_empty():
		(near[0] as Shrine).interact(player)
		var id := (near[0] as Shrine).uid
		await SceneRouter.goto_region(&"valle", &"inicio")
		await loaded()
		World.current.travel(id)
		await frames(20)
		await loaded()
		check(GameSession.world.region == &"desierto_cristal" and is_instance_valid(World.current.level_root), "viaja al santuario de otra zona", String(GameSession.world.region))
	await frames(400)
	UiManager.open(&"mapa")
	await frames(20)
	check(UiManager.is_open(), "abre el mapa")
	UiManager.close()
	SaveService.delete(SLOT)
	print("mundo: %d bien, %d fallas" % [passes, fails.size()])
	get_tree().quit(1 if fails else 0)
