extends "res://tests/manos_pasos.gd"
## La cripta con una semilla dada, sala por sala: tools/gd manos -- cripta <semilla…>

func _run() -> void:
	GameSession.new_game(SLOT, "Cripta", &"normal")
	GameSession.character.level = 8
	await SceneRouter.start_game(SLOT)
	await loaded()
	GameSession.character.attr[&"destreza"] = 1500
	GameSession.rebuild_stats()
	for a in OS.get_cmdline_user_args():
		if not a.is_valid_int():
			continue
		await SceneRouter.goto_dungeon({&"id": &"cripta_fractura", &"active": true, &"seed": a.to_int(), &"stratum": 0, &"depth": 1, &"modifiers": []})
		await loaded()
		buff()
		var ids: Dictionary = dungeon.layout.ids
		for n: int in [9, 12, 7]:
			await to_room(ids[n])
			check(dungeon.room_at(player.global_position) == ids[n], "semilla %s: a la sala %d" % [a, n], "quedó en la %d" % dungeon.room_at(player.global_position))
			if n == 12:
				await use(dungeon_node(func(k: Node) -> bool: return k is DungeonKey) as Interactable, "tomar la llave")
	print("CRIPTA: %d bien, %d fallas" % [passes, fails.size()])
	get_tree().quit(1 if fails else 0)
