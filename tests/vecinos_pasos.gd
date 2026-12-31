extends "res://tests/partida_bot_pasos.gd"
## Un día entero de rutinas: ningún vecino camina en el lugar. Y el rayo mantenido deja la mano arriba con los seis elementos.
##   T=560 tools/gd run --fixed-fps 60 -s res://tests/vecinos.gd

const HOURS: Array[float] = [6, 7, 8, 9, 10, 13, 15, 17, 18, 19, 20, 21, 22, 23]

func _run() -> void:
	GameSession.new_game(0, "Vecinos", &"normal")
	await SceneRouter.start_game(0)
	await loaded()
	GameSession.character.quests.clear()
	buff()
	if not "--rapido" in OS.get_cmdline_user_args():
		await _held_rays()
	await _day()
	print("vecinos: %d fallas" % fails.size())
	get_tree().quit(1 if fails else 0)

func _held_rays() -> void:
	for rune: RuneDefinition in Database.all(&"rune"):
		GameSession.unlock_rune(rune.id)
	var hand: Object = player.viewmodel.arms[1]
	var rest: float = hand.pos.y
	for element: StringName in SpellFactory.ELEMENTS:
		GameSession.character.loadout[&"q"] = StringName("%s.rayo.persistencia" % element)
		EventBus.loadout_changed.emit()
		player.combatant.refill()
		player.caster.cooldowns.clear()
		cmd.pitch = 0.0
		cmd.buttons |= PlayerCommand.SKILL_Q
		await frames(30)
		var low := INF
		for i in 90:
			low = minf(low, hand.pos.y)
			await frames(1)
		check(is_instance_valid(player.caster.channel) and low > rest + 0.05, "%s: la mano sigue arriba" % element, "mano %.2f, reposo %.2f, rayo %s" % [low, rest, is_instance_valid(player.caster.channel)])
		cmd.buttons &= ~PlayerCommand.SKILL_Q
		await frames(60)
		# Recién lanzado sigue alerta: baja a la guardia de ese momento, no a la de calma de antes de lanzar.
		var guard: Vector3 = (player.viewmodel.call(&"_base", hand) as Array)[0]
		check(not is_instance_valid(player.caster.channel) and absf(hand.pos.y - guard.y) < 0.04, "%s: al soltar, baja y se corta" % element, "mano %.2f, guardia %.2f" % [hand.pos.y, guard.y])
		# Toque corto: suelta antes de que salga.
		player.combatant.refill()
		player.caster.cooldowns.clear()
		await press(PlayerCommand.SKILL_Q, 2)
		await frames(60)
		check(not is_instance_valid(player.caster.channel), "%s: un toque no lo deja prendido" % element)

func _day() -> void:
	var people: Array[Npc] = []
	for n: Node in get_tree().get_nodes_in_group(&"npcs"):
		people.append(n as Npc)
	player.global_position = people[0].global_position + Vector3(6, 0.5, 6) # a la vista: nada de aparecer de golpe
	var stuck := {}
	var walked := {}
	var sat := {}
	var talked := {}
	var last := {}
	var still := {}
	var steps := {}
	var since := {}
	for h in HOURS:
		GameSession.world.hour = h
		for n in people:
			n.apply_routine(h)
		for t in 45 * 60:
			for n in people:
				last[n] = n.global_position
			await frames(1)
			for n in people:
				var treading := n.anim and n.anim.current_animation == &"walk" and flat_dist(n.global_position, last[n]) * 60.0 < 0.4
				still[n] = int(still.get(n, 0)) + 1 if treading else 0
				if n.anim and n.anim.current_animation == &"walk":
					walked[n.npc_id] = true
				var k := "%s a las %d" % [n.npc_id, h]
				if still[n] > 40:
					stuck[k] = maxi(int(stuck.get(k, 0)), still[n])
				# Temblar en el lugar cuenta igual: un segundo y medio entero caminando y no llegó a ningún lado.
				steps[n] = int(steps.get(n, 0)) + 1 if n.anim and n.anim.current_animation == &"walk" else 0
				if steps[n] == 1 or steps[n] % 90 == 0:
					if steps[n] >= 90 and flat_dist(n.global_position, since[n]) < 0.35:
						stuck[k] = maxi(int(stuck.get(k, 0)), 90)
					since[n] = n.global_position
		for n in people:
			if n.anim and n.anim.current_animation == &"sit":
				var seat := n._seat
				sat[n.npc_id] = true
				check(is_instance_valid(seat) and n.global_position.distance_to(seat.stand()) < 0.1 and absf(seat.global_position.y - World.ground_y(seat.global_position)) < 0.12 \
						and _chair_near(seat.global_position), "a las %d %s se sienta en una silla" % [h, n.npc_id], str(n.global_position))
				if not talked.has(n.npc_id):
					talked[n.npc_id] = true
					await _can_talk(n)
			elif n._seat:
				print("  a las %d %s no llegó a su silla: le faltan %.1f m" % [h, n.npc_id, flat_dist(n.global_position, n._seat.stand())])
			if n.walking:
				print("  a las %d %s sigue en camino, a %.1f m" % [h, n.npc_id, flat_dist(n.global_position, n.goal)])
		for i in people.size():
			for j in i:
				if flat_dist(people[i].global_position, people[j].global_position) < 0.65 and not people[i].walking and not people[j].walking:
					check(false, "%s y %s parados uno dentro del otro a las %d" % [people[i].npc_id, people[j].npc_id, h])
	check(sat.size() >= 5, "se sientan: %s" % ", ".join(sat.keys()))
	check(walked.size() > 0, "los vecinos caminan: %s" % ", ".join(walked.keys()))
	for k: String in stuck:
		check(false, k + " caminando en el lugar", "%.1f s" % (stuck[k] / 60.0))

func _chair_near(at: Vector3) -> bool:
	return World.current.level_root.find_children("silla*", "Node3D", true, false).any(func(n: Node3D) -> bool: return n.global_position.distance_to(at) < 0.25)

## Sentado también se le puede hablar: mirándolo a la cara desde donde se pueda parar uno.
func _can_talk(n: Npc) -> void:
	var back := player.global_position
	var body := n._seat.global_position + Vector3.UP * 0.9
	var good := 0
	var tried := 0
	for i in 8:
		var at := body + Vector3(1.9, 0, 0).rotated(Vector3.UP, TAU * i / 8.0)
		at.y = World.ground_y(at) + 0.1
		if not n._free(at, at + Vector3(0.01, 0, 0)):
			continue
		tried += 1
		await teleport(at)
		face(body)
		await frames(4)
		good += int(player.interactor.target == n.talk_area)
	check(tried > 0 and good >= tried - 2, "%s sentado: se le puede hablar" % n.npc_id, "%d de %d lados" % [good, tried])
	await teleport(back)
