extends "res://tests/partida_bot_pasos.gd"
## Viajar a cada santuario (por mapa, tras morir y al cargar) deja al jugador parado, entero y al lado del santuario.
##   T=500 tools/gd run --fixed-fps 60 -s res://tests/viajes.gd

func _run() -> void:
	GameSession.new_game(0, "Viajes", &"normal")
	await SceneRouter.start_game(0)
	await loaded()
	var shrines: Array[Shrine] = []
	for n: Node in get_tree().get_nodes_in_group(&"interactable"):
		if n is Shrine:
			shrines.append(n)
			GameSession.world.shrines[n.uid] = 1
			GameSession.set_flag(StringName(Shrine.KEY + n.uid), {"nombre": n.shrine_name, "region": "valle",
				"pos": [n.global_position.x, n.global_position.y, n.global_position.z]})
	print("santuarios: ", shrines.size())
	for s in shrines:
		for from in shrines:
			if from == s:
				continue
			GameSession.set_in_combat(false)
			player.combatant.refill()
			World.current.travel(s.uid)
			await _stays(s, "desde " + from.uid)
			break
	var ids := shrines.map(func(s: Shrine) -> StringName: return s.uid)
	for id: StringName in ids:
		await SceneRouter.goto_region(&"valle", StringName(Shrine.KEY + id))
		await loaded()
		var live: Shrine
		for n: Node in get_tree().get_nodes_in_group(&"interactable"):
			if n is Shrine and n.uid == id:
				live = n
		await _stays(live, "cargando la región")
	# Caer al vacío (o cargar una partida guardada ahí) devuelve al suelo sin matar.
	var at := player.global_position
	player.global_position = at + Vector3.DOWN * 15.0
	await frames(120)
	check(player.is_on_floor() and not player.dead and player.global_position.distance_to(at) < 13.0, "bajo tierra: vuelve al suelo", str(player.global_position))
	# Viajar cayendo a toda velocidad no mata al llegar.
	player.global_position = at + Vector3.UP * 60.0
	await frames(100)
	World.current.travel(ids[0])
	await frames(90)
	check(not player.dead and player.combatant.health >= player.combatant.max_health() * 0.99, "viajar cayendo no mata", "vida %.0f" % player.combatant.health)
	# En cada grupo del valle: están todos, sobre el suelo, y al irse se guardan.
	buff()
	var sunk: PackedStringArray = []
	var short: PackedStringArray = []
	var total := 0
	var most := 0
	for n: Node in get_tree().get_nodes_in_group(&"spawners"):
		var sp := n as EnemySpawner
		if not sp.wanted():
			continue
		await teleport(World.current.beside(sp.global_position + Vector3(20, 0, 0)))
		player.combatant.refill()
		await frames(50)
		var here := sp.alive.filter(func(e: Variant) -> bool: return is_instance_valid(e))
		total += here.size()
		most = maxi(most, get_tree().get_nodes_in_group(&"enemies").size())
		if here.size() < sp.count:
			short.append("%s %d/%d" % [sp.spawner_id, here.size(), sp.count])
		for e: Enemy in here:
			if absf(e.global_position.y - World.ground_y(e.global_position)) > 1.0:
				sunk.append("%s %s suelo %.1f" % [e.name, e.global_position.round(), World.ground_y(e.global_position)])
	check(total > 200 and sunk.is_empty(), "los %d enemigos del valle están sobre el suelo" % total, ", ".join(sunk))
	check(short.size() <= 2, "los grupos salen completos", ", ".join(short))
	check(most < 60, "nunca hay demasiados cargados a la vez (máximo %d)" % most)
	# El borde del mapa no se puede cruzar.
	for side: Vector3 in [Vector3(172, 0, 380), Vector3(-380, 0, -160), Vector3(380, 0, 350), Vector3(-200, 0, 1468)]:
		var mid := Continent.origin_of(&"ciudad" if side.z > 384.0 else &"valle")
		var inside := side.move_toward(mid, 40.0)
		inside.y = World.ground_y(inside)
		await teleport(inside)
		cmd.yaw = atan2(-(side - inside).x, -(side - inside).z)
		cmd.move = Vector2(0, 1)
		for i in 700:
			if i % 25 == 0:
				cmd.buttons |= PlayerCommand.JUMP
			else:
				cmd.buttons &= ~PlayerCommand.JUMP
			await frames(1)
		cmd.move = Vector2.ZERO
		cmd.buttons = 0
		var p := player.global_position
		check(maxf(absf(p.x - mid.x), absf(p.z - mid.z)) < (542.0 if side.z > 384.0 else 382.0) and p.y > World.ground_y(p) - 1.0, "borde cerrado en %s" % side.round(), str(p.round()))
	print("VIAJES %s: %d bien, %d fallas" % ["OK" if fails.is_empty() else "MAL", passes, fails.size()])
	get_tree().quit(1 if fails else 0)

func _stays(s: Shrine, how: String) -> void:
	var life := player.combatant.max_health()
	var start := player.global_position
	await frames(150)
	var d := player.global_position - s.global_position
	check(player.is_on_floor() and not player.dead and player.combatant.health > life * 0.99 and absf(d.y) < 1.5 and Vector2(d.x, d.z).length() < 4.0,
		"%s %s" % [s.uid, how], "llega a %s, santuario %s, termina %s, vida %.0f, suelo %s" % [start.snappedf(0.1), s.global_position.snappedf(0.1), player.global_position.snappedf(0.1), player.combatant.health, player.is_on_floor()])
