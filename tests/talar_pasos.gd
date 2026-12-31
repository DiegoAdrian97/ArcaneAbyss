extends "res://tests/manos_pasos.gd"
## Con mouse y teclado reales: cualquier árbol da madera con F o a golpes, cae, se guarda, y vuelve al otro día.
func _run() -> void:
	GameSession.new_game(SLOT, "Manos", &"normal")
	await SceneRouter.start_game(SLOT)
	await loaded()
	cmd.yaw = player.look_yaw
	QuestService.skip(&"m1_despertar")
	QuestService.start(&"s4_materiales")
	InventoryService.add(LootService.make_item(&"espada_hierro", 1))
	for it: ItemInstance in GameSession.character.inventory.duplicate():
		if it.base_id == &"espada_hierro":
			InventoryService.equip(it.uid)
	buff()
	var woods := World.current.level_root.find_children("*", "Vegetation", true, false)[0] as Vegetation
	var done := 0
	var trunk := Vector3.ZERO
	var first := {}
	# Árboles comunes del decorado, repartidos por todo el valle.
	for cell: Vector2i in woods.get("_trees"):
		if done >= 14 or QuestService.progress(&"s4_materiales") >= 20 and step_id(&"s4_materiales") != "madera":
			break
		var t: Dictionary = woods.get("_trees")[cell][0]
		trunk = (t["xf"] as Transform3D).origin
		if absf(trunk.x) > 210 or absf(trunk.z) > 210:
			continue
		var stand := trunk + Vector3(1.6, 0, 0.4) # con margen: en la ladera se desliza un poco
		stand.y = World.current.level_root.call(&"height_at", stand.x, stand.z)
		if absf(stand.y - trunk.y) > 0.8 or not enemies(&"", stand, 30.0).is_empty():
			continue
		# Un nido al lado todavía dormido despierta al llegar y su grupo pega y empuja entre golpe y golpe.
		if get_tree().get_nodes_in_group(&"spawners").any(func(s: Node) -> bool: return flat_dist((s as Node3D).global_position, trunk) < 10.0):
			continue
		await teleport(stand)
		await frames(40)
		if flat_dist(player.global_position, trunk) > 2.2:
			continue # barranca: resbaló
		var wood := GameSession.resource(&"madera")
		var swings := [] # a qué distancia salió cada golpe y cuántos llevaba el árbol
		for i in 3:
			if flat_dist(player.global_position, trunk) > 1.8: # la espada llega a 1,9 m
				await teleport(stand) # en la ladera se va deslizando entre golpe y golpe
				await frames(10)
			face(trunk + Vector3.UP * 1.3)
			await frames(4)
			swings.append("%.2f m/%d/%s" % [flat_dist(player.global_position, trunk), t["hits"], player.combat.action])
			if i == 0 and done == 0:
				check(player.interactor.target != null and String(player.interactor.target.get("prompt")).begins_with("Talar"), "el árbol muestra «Talar»")
			await press(PlayerCommand.INTERACT if done % 2 == 0 else PlayerCommand.ATTACK)
			await frames(45)
		check(woods.is_felled(t), "árbol %d (%s, %s) cae %s" % [done, roundi(trunk.x), roundi(trunk.z), "con F" if done % 2 == 0 else "a espadazos"],
			"golpes %d %s, a %.2f m, desnivel %.2f, escala %.2f, acción %s, cerca %s" % [t["hits"], swings, flat_dist(player.global_position, trunk), player.global_position.y - trunk.y, (t["xf"] as Transform3D).basis.get_scale().x, player.combat.action, foes_at(trunk, 12.0)])
		cmd.yaw += PI
		for k in 120:
			if GameSession.resource(&"madera") > wood:
				break
			var drop := World.current.drops.get_children().filter(func(n: Node) -> bool: return n is LootDrop)
			if not drop.is_empty():
				await walk_line((drop[0] as Node3D).global_position, 0.8, 0.5)
			await frames(1)
		check(GameSession.resource(&"madera") > wood, "junta la madera", "%d" % GameSession.resource(&"madera"))
		if first.is_empty():
			first = t
		done += 1
	check(step_id(&"s4_materiales") == "hierba", "20 de madera completan el paso", "%s, %d" % [step_id(&"s4_materiales"), GameSession.resource(&"madera")])
	var goal := QuestPlaces.objective(&"s4_materiales")
	check(not goal.is_empty() and goal.node is ResourceNode, "la brújula lleva a la hierba más cercana", str(goal.get("name")))
	check(int(JSON.parse_string(JSON.stringify(GameSession.world.to_dict())).opened.get(String(first.uid), 0)) == GameSession.world.day, "el árbol caído se guarda")
	GameSession.world.day += 1
	EventBus.hour_changed.emit(7.0)
	check(not woods.is_felled(first), "al otro día volvió a crecer")
	print("MANOS %s: %d bien, %d fallas" % ["OK" if fails.is_empty() else "MAL", passes, fails.size()])
	get_tree().quit(1 if fails else 0)
