extends Node
## Mide el costo en CPU de la primera y segunda vez de cada cosa que aparece en combate. gd run -s res://tests/tirones.gd
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameSession.new_game(0, "Prueba", &"normal")
	await SceneRouter.start_game(0)
	await get_tree().physics_frame
	var p := World.current.player
	p.caster.free_mode = true
	var guardados: Array = []
	if OS.get_cmdline_user_args().has("cache"):
		for d: EnemyDefinition in Database.all(&"enemy"):
			for q: String in [d.scene_path, "res://assets/models/chars/%s.tscn" % d.id]:
				if q != "" and ResourceLoader.exists(q):
					guardados.append(load(q))
	for id: StringName in [&"acechador", &"esbirro_oseo", &"hechicero", &"guardian", &"espectro", &"invocador"]:
		for i in 2:
			var t := Time.get_ticks_usec()
			var e := EnemyFactory.spawn(id, 1, p.global_position + Vector3(6, 1, 0), {})
			print("spawn %s #%d %.1f ms" % [id, i, (Time.get_ticks_usec() - t) / 1000.0])
			await get_tree().physics_frame
			e.queue_free()
	for el: StringName in [&"fuego", &"hielo", &"electricidad", &"gravedad", &"arcano", &"luz"]:
		for f: StringName in [&"proyectil", &"rayo", &"area", &"escudo", &"invocacion"]:
			for i in 2:
				var t := Time.get_ticks_usec()
				var s: SpellSpec = SpellFactory.build(el, f, &"explosion", p.combatant)
				if s == null:
					break
				p.caster.cast(s, p.global_position + Vector3.UP * 1.5, Vector3.FORWARD)
				var ms := (Time.get_ticks_usec() - t) / 1000.0
				if ms > 4.0:
					print("hechizo %s/%s #%d %.1f ms" % [el, f, i, ms])
				await get_tree().physics_frame
	for i in 3:
		var t := Time.get_ticks_usec()
		var e := EnemyFactory.spawn(&"acechador", 1, p.global_position + Vector3(6, 1, 0), {})
		await get_tree().physics_frame
		t = Time.get_ticks_usec()
		var h := HitInfo.new()
		e.combatant.health = 0.1
		e.combatant.die(null) if e.combatant.has_method(&"die") else e.combatant.set(&"health", 0.0)
		print("muerte #%d %.1f ms" % [i, (Time.get_ticks_usec() - t) / 1000.0])
	get_tree().quit()
