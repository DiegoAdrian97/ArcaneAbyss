extends "res://tests/partida_bot_pasos.gd"
## La ciudad es refugio: la entrada está siempre abierta, el que te persigue te pierde al cruzarla y no entra.
## Y montado se habla con la gente, pero no se toca ningún objeto.
##   T=500 tools/gd run --fixed-fps 60 -s res://tests/refugio.gd

func _run() -> void:
	World.stream = false
	GameSession.new_game(0, "Refugio", &"normal")
	GameSession.character.level = 26
	GameSession.world.region = &"ciudad"
	await SceneRouter.start_game(0)
	await loaded()
	buff()
	await frames(20)
	var home := Continent.origin_of(&"ciudad")
	for gate: Array in [["norte", Vector3(0, 0, -1)], ["oeste", Vector3(-1, 0, 0)], ["este", Vector3(1, 0, 0)]]:
		var out: Vector3 = gate[1]
		var from := home + out * 126.0
		await teleport(Vector3(from.x, World.ground_y(from), from.z))
		var e := EnemyFactory.spawn(&"guardian", 20, _on_floor(home + out * 134.0))
		e.combatant.stats.set_base(&"vida_max", 100000.0)
		e.combatant.refill()
		await frames(30)
		face(home)
		cmd.move = Vector2(0, 1)
		cmd.buttons = PlayerCommand.SPRINT
		var deepest := -INF
		for i in 60 * 12:
			await frames(1)
			player.combatant.refill()
			deepest = maxf(deepest, Town.depth(e.global_position))
			if Town.depth(player.global_position) > 30.0:
				cmd.move = Vector2.ZERO
		cmd.buttons = 0
		check(Town.depth(player.global_position) > 10.0, "se entra por la puerta %s" % gate[0], str((player.global_position - home).round()))
		check(deepest < 1.0, "el enemigo no cruza la puerta %s" % gate[0], "%.1f m adentro" % deepest)
		check(e.state not in [&"persecucion", &"ataque"], "y te pierde", String(e.state))
		e.queue_free()
		GameSession.set_in_combat(false)
	await _mounted(home)
	print("refugio: %d bien, %d fallas" % [passes, fails.size()])
	get_tree().quit(1 if fails else 0)

func _on_floor(p: Vector3) -> Vector3:
	return Vector3(p.x, World.ground_y(p) + 0.2, p.z)

func _mounted(home: Vector3) -> void:
	GameSession.set_flag(Mounts.flag(&"caballo"), true)
	var who: Npc = null
	for n: Node in get_tree().get_nodes_in_group(&"npcs"):
		if (n as Npc).def.dialogue != &"" and (n as Npc).visible and Region.of(n) != null and who == null and not (n as Npc)._indoors(n.global_position) \
				and get_tree().root.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create((n as Node3D).global_position + Vector3.UP * 2.2, (n as Node3D).global_position + Vector3.UP * 14.0, 1)).is_empty():
			who = n as Npc
	var at := who.global_position + (home - who.global_position).normalized() * 3.0
	await teleport(_on_floor(at))
	for n: Node in get_tree().get_nodes_in_group(&"enemies"): # con pelea cerca no te habla («¡Ahora no!»): la cantera tiene
		n.queue_free()
	get_tree().node_added.connect(func(n: Node) -> void: # y al llegar pueden aparecer más
		if n is Enemy:
			n.queue_free.call_deferred())
	await frames(3)
	GameSession.set_in_combat(false)
	player.riding.mount(&"caballo")
	await frames(40)
	face(who.global_position + Vector3.UP * 1.3)
	await frames(6)
	await press(PlayerCommand.INTERACT)
	await frames(6)
	check(UiManager.current == &"dialogo" and player.riding.active(), "montado se habla con %s" % who.def.display_name, "%s, a %.1f m, mira %s, ánimo %s" % [UiManager.current, flat_dist(player.global_position, who.global_position), player.interactor.target, who.mood()])
	UiManager.close()
	await frames(5)
	var tried := 0
	var used := 0
	for n: Node in get_tree().get_nodes_in_group(&"interactable"):
		var it := n as Interactable
		if it == null or it is Npc.TalkArea or it.get_parent() is MountActor or not it.is_visible_in_tree() or flat_dist(it.global_position, home) > 100.0:
			continue
		tried += 1
		if Riding.from_saddle(it):
			used += 1
	check(tried > 5 and used == 0, "montado no se toca ningún objeto", "%d de %d" % [used, tried])
