extends "res://tests/partida_bot_pasos.gd"
## Llamar, montar y andar en las cuatro; volar del valle a la ciudad, chocar con el borde del mapa, aterrizar, guardar en el aire.
##   T=500 tools/gd run --fixed-fps 60 -s res://tests/monturas.gd

func _run() -> void:
	GameSession.new_game(SLOT, "Monturas", &"normal")
	GameSession.character.level = 26
	GameSession.world.flags[&"paso_agujas"] = true
	await SceneRouter.start_game(SLOT)
	await loaded()
	for i in 3000:
		if World.current.continent.regions.size() == 2:
			break
		await get_tree().process_frame
	buff()
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 212)), 212))
	player.riding.tap()
	await frames(5)
	check(not player.riding.active() and not is_instance_valid(player.riding.actor), "sin montura no viene nadie")
	for id in Mounts.IDS:
		GameSession.set_flag(Mounts.flag(id), true)
	var speeds := {}
	for id: StringName in [&"caballo", &"buey", &"pantera"]:
		await _get_on(id)
		speeds[id] = await _gallop(id)
		await _get_off(id)
	check(speeds[&"caballo"] > speeds[&"pantera"] and speeds[&"pantera"] > speeds[&"buey"] and speeds[&"buey"] > Player.SPRINT, "cada una a su paso", str(speeds))
	await _ox_bags()
	await _pounce()
	await _thrown()
	await _fly()
	print("monturas: %d bien, %d fallas" % [passes, fails.size()])
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)

func _get_on(id: StringName) -> void:
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 226)), 226))
	GameSession.set_in_combat(false)
	player.riding.whistle(id)
	for i in 600:
		await frames(1)
		if is_instance_valid(player.riding.actor) and not player.riding.actor._coming:
			await frames(80)
			break
	var a := player.riding.actor
	check(is_instance_valid(a) and a.id == id and a.global_position.distance_to(player.global_position) < 5.0, "%s: viene al silbar" % id,
		"a %.1f m" % a.global_position.distance_to(player.global_position) if is_instance_valid(a) else "no hay")
	face(a.global_position + Vector3.UP * 1.0)
	await frames(4)
	var ready := player.interactor.target is Interactable and (player.interactor.target as Interactable).prompt.begins_with("Montar")
	check(ready, "%s: se puede montar con F" % id, "%s, animal en %s mira %.1f, jugador %s" % [player.interactor.target.get(&"prompt") if player.interactor.target else "nada", a.global_position, a.rotation.y, player.global_position])
	await press(PlayerCommand.INTERACT)
	await frames(40)
	check(player.riding.active() and player.riding.id == id, "%s: arriba" % id)
	check(absf(player.eye_position().y - player.global_position.y - Mounts.seat(id).y - Riding.EYE) < 0.1 or DisplayServer.get_name() == "headless" and player.riding.eye_height() > 1.7, "%s: se mira desde la silla" % id, str(player.riding.eye_height()))

func _get_off(id: StringName) -> void:
	await press(PlayerCommand.MOUNT)
	await frames(30)
	check(not player.riding.active() and player.is_on_floor(), "%s: abajo" % id)
	check(((player.get_node(^"Shape") as CollisionShape3D).shape as CapsuleShape3D).radius < 0.4, "%s: vuelve el cuerpo de a pie" % id)

func _gallop(id: StringName) -> float:
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 212)), 212))
	var top := 0.0
	cmd.yaw = PI # por el camino al sur
	cmd.move = Vector2(0, 1)
	cmd.buttons |= PlayerCommand.SPRINT
	var from := player.global_position
	for i in 240:
		await frames(1)
		top = maxf(top, Vector2(player.velocity.x, player.velocity.z).length())
		if i == 90:
			cmd.buttons |= PlayerCommand.JUMP
		elif i == 94:
			cmd.buttons &= ~PlayerCommand.JUMP
	cmd.buttons = 0
	cmd.move = Vector2.ZERO
	await frames(90)
	check(flat_dist(player.global_position, from) > 15.0, "%s: avanza" % id, "%.1f m" % flat_dist(player.global_position, from))
	check(absf(player.riding.pace) < 0.3, "%s: frena" % id, str(player.riding.pace))
	return top

func _ox_bags() -> void:
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 212)), 212))
	await _get_on(&"buey")
	await _get_off(&"buey")
	var bags := get_tree().get_nodes_in_group(&"interactable").filter(func(n: Node) -> bool: return n is Stash and (n as Stash).bags)
	check(bags.size() == 1, "el buey lleva las alforjas")
	if not bags.is_empty():
		(bags[0] as Interactable).interact(player)
		await frames(2)
		check(UiManager.current == &"baul", "y son el baúl")
		UiManager.close()

func _pounce() -> void:
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 212)), 212))
	await _get_on(&"pantera")
	var e := EnemyFactory.spawn(&"guardian", 20, player.global_position + Vector3(0, 0, 9))
	e.combatant.stats.set_base(&"vida_max", 100000.0)
	e.combatant.refill()
	await frames(10)
	face(e.global_position + Vector3.UP)
	await press(PlayerCommand.DODGE)
	await frames(50)
	check(e.combatant.health < e.combatant.max_health(), "el salto de caza pega", "quedó a %.1f m" % flat_dist(e.global_position, player.global_position))
	e.queue_free()
	GameSession.set_in_combat(false)
	await frames(5)

func _thrown() -> void:
	var h := HitInfo.make(null, player.combatant.max_health() * 0.3, &"arcano", [])
	h.dodgeable = false
	h.can_crit = false
	player.combatant.dodge_time = 0.0
	player.combatant.receive(h)
	await frames(40)
	check(not player.riding.active(), "un golpe fuerte te baja")
	player.combatant.refill()
	GameSession.set_in_combat(false)
	await frames(90)

func _fly() -> void:
	await teleport(Vector3(0, World.ground_y(Vector3(0, 0, 200)), 200))
	await _get_on(&"grifo")
	await press(PlayerCommand.JUMP, 60)
	check(player.riding.flying, "el grifo levanta vuelo")
	await press(PlayerCommand.MOUNT)
	check(player.riding.active(), "no te podés bajar en el aire")
	var magic := player.combatant.mana
	await press(PlayerCommand.ATTACK, 8)
	await press(PlayerCommand.SKILL_Q, 8)
	check(player.combat.action in [&"", &"idle"] and player.combatant.mana >= magic, "en el aire no se pelea", "%s" % player.combat.action)
	cmd.yaw = PI
	cmd.pitch = 0.25
	cmd.move = Vector2(0, 1)
	cmd.buttons |= PlayerCommand.SPRINT
	var t := 0
	while t < 60 * 30 and player.global_position.z < 512.0:
		await frames(1)
		if player.global_position.y > 100.0:
			cmd.pitch = 0.0
		t += 1
	check(GameSession.world.region == &"ciudad", "volando se llega a la ciudad", "en %.0f s, %s" % [t / 60.0, player.global_position.round()])
	print("      %.0f s de vuelo" % (t / 60.0))
	var snap := SaveService.snapshot()
	var y: float = GameSession.world.position.y
	check(y < 40.0 and player.global_position.y > 60.0, "guardar volando guarda el piso", "%.0f y %.0f" % [y, player.global_position.y])
	# Contra los cuatro bordes y el techo, a fondo y diez segundos.
	for side: Array in [[PI, "sur"], [PI / 2.0, "oeste"], [-PI / 2.0, "este"], [0.0, "norte"]]:
		await _to_air(Vector3(0, 90, 512 if side[1] != "norte" else 0))
		cmd.yaw = side[0]
		cmd.pitch = 0.0
		cmd.move = Vector2(0, 1)
		cmd.buttons = PlayerCommand.SPRINT
		await frames(60 * 16)
		var p := player.global_position
		check(absf(p.x) < 256.0 and p.z > -256.0 and p.z < 768.0, "no se sale por el %s" % side[1], str(p.round()))
	cmd.pitch = 1.2
	cmd.buttons = PlayerCommand.JUMP | PlayerCommand.SPRINT
	await frames(60 * 12)
	check(player.global_position.y < Mounts.CEILING + 8.0, "ni por arriba", "%.0f m" % player.global_position.y)
	# Aterriza en la plaza y se baja.
	await _to_air(Vector3(0, 60, 512 - 50))
	cmd.buttons = 0
	cmd.pitch = 0.0
	cmd.move = Vector2(0, -1)
	for i in 60 * 20:
		await frames(1)
		if not player.riding.flying:
			break
	cmd.move = Vector2.ZERO
	await frames(30)
	check(not player.riding.flying and player.is_on_floor() and not player.dead, "aterriza", str(player.global_position.round()))
	await _get_off(&"grifo")
	check(player.combatant.health > player.combatant.max_health() * 0.9, "sin un rasguño")
	# Ganarse un animal estando arriba de otro: queda uno solo.
	var gift := MountLook.make(&"caballo")
	World.current.actors.add_child(gift)
	World.current.actors.remove_child(gift)
	player.riding.adopt(&"caballo", gift, World.current.beside(player.global_position), 0.0)
	await frames(200)
	var loose := World.current.actors.get_children().filter(func(n: Node) -> bool: return n is MountActor and not n.is_queued_for_deletion())
	check(not player.riding.active() and loose.size() == 1 and (loose[0] as MountActor).id == &"caballo", "el que se gana es el que queda", str(loose.size()))

func _to_air(at: Vector3) -> void:
	player.global_position = at
	player.velocity = Vector3.ZERO
	player.riding.pace = 0.0
	player.riding.flying = true
	await frames(5)
