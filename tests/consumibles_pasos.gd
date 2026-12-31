extends "res://tests/manos_pasos.gd"
## Con teclado real: tomar una poción con la Z, borde rojo al recibir un golpe, hechizo que gasta y se apaga a 24 m.
func _run() -> void:
	GameSession.new_game(SLOT, "Manos", &"normal")
	InventoryService.add(LootService.make_item(&"pocion_vida", 1))
	GameSession.character.runes = [&"fuego", &"proyectil"]
	GameSession.character.loadout[&"q"] = &"fuego.proyectil.ninguno"
	await SceneRouter.start_game(SLOT)
	await loaded()
	cmd.yaw = player.look_yaw
	check(GameSession.character.consumables[0] == &"pocion_vida", "la poción queda en la Z")
	var air := World.current.level_root.find_children("*", "Atmosphere", true, false)[0] as Atmosphere
	player.combatant.receive(HitInfo.make(null, 40.0, &"fisico"))
	await frames(1)
	var seen: float = air.get("_hurt")
	check(seen > 0.4, "borde rojo al recibir daño", "%.2f" % seen)
	await frames(30)
	check(float(air.get("_hurt")) < 0.05, "el destello es corto", "%.2f" % air.get("_hurt"))
	var life := player.combatant.health
	cmd.buttons |= PlayerCommand.ITEM_1
	await frames(3)
	cmd.buttons &= ~PlayerCommand.ITEM_1
	await frames(60)
	check(player.combatant.health > life and InventoryService.count_of(&"pocion_vida") == 0, "Z toma la poción", "%.0f -> %.0f" % [life, player.combatant.health])
	await teleport(Vector3(0, World.current.level_root.call(&"height_at", 0.0, 60.0) + 25.0, 60))
	cmd.pitch = 0.3
	await frames(6)
	var mana := player.combatant.mana
	cmd.buttons |= PlayerCommand.SKILL_Q
	await frames(3)
	cmd.buttons &= ~PlayerCommand.SKILL_Q
	var shot: Node3D = null
	for i in 40:
		await frames(1)
		var live := get_tree().get_nodes_in_group(&"spell_projectiles")
		if not live.is_empty():
			shot = live[0]
			break
	check(shot != null and player.combatant.mana < mana, "la Q gasta maná", "%.0f -> %.0f" % [mana, player.combatant.mana])
	var from := shot.global_position if shot else Vector3.ZERO
	var far := 0.0
	while is_instance_valid(shot) and shot.is_inside_tree() and not shot.is_queued_for_deletion(): # se reutiliza: sale del árbol sin borrarse
		far = maxf(far, shot.global_position.distance_to(from))
		await frames(1)
	check(far > 18.0 and far < 26.0, "el fuego se apaga a unos 24 m", "%.1f m" % far)
	# La misma tecla mantenida: gasta más.
	await frames(240)
	player.combatant.mana = player.combatant.max_mana()
	mana = player.combatant.mana
	cmd.buttons |= PlayerCommand.SKILL_Q
	await frames(80)
	check(player.combat.charge_shown() > 0.99 and player.combatant.mana >= mana, "mantener la Q carga", "%.2f" % player.combat.charge_shown())
	cmd.buttons &= ~PlayerCommand.SKILL_Q
	await frames(4)
	check(mana - player.combatant.mana > 1.0 and player.combat.charge_shown() == 0.0, "al soltar sale", "%.1f de maná" % (mana - player.combatant.mana))
	var spec := SpellFactory.build(&"fuego", &"proyectil", &"ninguno", player.combatant)
	check(absf(mana - player.combatant.mana - spec.cost * Formulas.charge_cost(1.5)) < 0.6, "y gasta más que un toque (%.1f)" % spec.cost, "%.1f" % (mana - player.combatant.mana))
	print("MANOS %s: %d bien, %d fallas" % ["OK" if fails.is_empty() else "MAL", passes, fails.size()])
	get_tree().quit(1 if fails else 0)
