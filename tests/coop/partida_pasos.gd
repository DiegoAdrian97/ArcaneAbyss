extends "res://tests/partida_bot_pasos.gd"
## Uno crea la sala y se para al lado de un enemigo; el otro entra con el código, lo ve, le pega y lo mata; después se corta y vuelve.

func _run() -> void:
	var who := OS.get_cmdline_user_args()[0]
	var code := OS.get_cmdline_user_args()[1]
	GameSession.new_game(SLOT, who.capitalize(), &"normal")
	GameSession.set_flag(&"tutorial_pendiente", false)
	GameSession.character.level = 12
	await SceneRouter.start_game(SLOT)
	while SceneRouter.busy or World.current == null or player == null:
		await frames(1)
	await frames(30)
	player.combatant.benchmark_protected = true
	if who == "anfitrion":
		await _host(code)
	else:
		await _guest(code)
	SaveService.delete(SLOT)
	print("%s: %d bien, %d fallas" % [who, passes, fails.size()])
	get_tree().quit(1 if fails else 0)

func _prey() -> Enemy:
	for n in get_tree().get_nodes_in_group(&"enemies"):
		var e := n as Enemy
		if e and not e.def.boss and not e.combatant.dead and e.is_visible_in_tree():
			return e
	return null

func _host(code: String) -> void:
	Coop.slot = GameSession.slot
	await Coop.link.host(Coop._profile(), "", 4, code)
	check(Coop.net.local_id == 1, "abre la sala", Coop.net.status)
	UiManager.open(&"cooperativo")
	await frames(5)
	UiManager.close_all()
	var e: Enemy = null
	for spot: Vector3 in [Vector3(-97, 0, -40), Vector3(20, 0, 20), Vector3(174, 0, -160)]:
		await teleport(Vector3(spot.x, World.ground_y(spot), spot.z))
		for i in 240:
			e = _prey()
			if e:
				break
			await frames(1)
		if e:
			break
	if not check(e != null, "hay un enemigo"):
		return
	await teleport(e.global_position + Vector3(4, 0.3, 0))
	var full := e.combatant.health
	print("      enemigo ", e.def.id, " vida ", full)
	var t := Time.get_ticks_msec()
	var least := full
	var hurt := false
	while Time.get_ticks_msec() - t < 90000 and not (hurt and Coop.net.members.size() == 1):
		await frames(2)
		if is_instance_valid(e) and not e.combatant.dead:
			e.global_position = player.global_position + Vector3(-4, 0, 0) # quieto, para apuntarle
			least = minf(least, e.combatant.health)
		else:
			least = 0.0
		hurt = hurt or least < full
	check(hurt, "el invitado lastima al enemigo de verdad", "%.0f de %.0f" % [least, full])
	Coop.link.leave()
	await frames(80)

func _guest(code: String) -> void:
	UiManager.open(&"cooperativo")
	await frames(5)
	Coop.enter(code, "")
	for i in 60 * 40:
		await frames(1)
		if Coop.net.local_id > 1 and Coop.net.poses.has(1):
			break
	if not check(Coop.net.local_id > 1, "entra con el código", Coop.net.status):
		return
	check(UiManager.is_open(), "la pantalla sigue abierta con la sala adentro")
	UiManager.close_all()
	await frames(200)
	var at: Vector3 = Coop.net.poses[1][2]
	await teleport(at + Vector3(0, 0.2, 2))
	await frames(60)
	check(Coop.actors.has(1), "ve al anfitrión")
	Coop.net.watch(true)
	for i in 60 * 40:
		await frames(1)
		var there: Vector3 = Coop.net.poses[1][2] if Coop.net.poses.has(1) else player.global_position
		if there.distance_to(player.global_position) > 8.0:
			await teleport(there + Vector3(0, 0.2, 2))
		if not Coop.shared.replicas.is_empty():
			break
	if not check(not Coop.shared.replicas.is_empty(), "ve a los enemigos del anfitrión", "%s %s" % [Coop.shared.region, Coop.zone]):
		return
	print("      réplicas ", Coop.shared.replicas.size())
	var hit := [0]
	Coop.net.combat_fx.connect(func(_w: int, _z: String, kind: String, _a: Vector3, _b: Vector3, _c: Color, _s: float, amount: float) -> void:
		if kind == "impact" and amount > 0:
			hit[0] += 1)
	for i in 12:
		var near := Vector3.INF
		for r: Node3D in Coop.shared.replicas.values():
			if r.global_position.distance_to(player.global_position) < near.distance_to(player.global_position):
				near = r.global_position
		if not near.is_finite():
			print("      sin réplicas, vence en ", Coop.shared.expires - Time.get_ticks_msec(), " a ", player.global_position.distance_to(Coop.net.poses[1][2]))
			await frames(60)
			continue
		await teleport(near + Vector3(1.4, 0.1, 0))
		face(near + Vector3.UP)
		await press(PlayerCommand.ATTACK, 4)
		await frames(30)
	check(hit[0] > 0, "sus golpes pegan", str(hit[0]))
	Coop.net.peer.host.destroy()
	Coop.net._lost()
	for i in 60 * 40:
		await frames(1)
		if Coop.net.local_id > 1:
			break
	await frames(60)
	check(Coop.net.local_id > 1 and Coop.net.viewing, "vuelve solo y sigue combatiendo", Coop.net.status)
	Coop.link.leave()
	await frames(80)
	check(get_tree().get_nodes_in_group(&"enemies").all(func(n: Node) -> bool: return not n is Enemy or not (n as Enemy).combatant.has_meta("coop_suspended")), "sus enemigos vuelven a ser suyos")
