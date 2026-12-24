extends "res://tests/partida_bot_pasos.gd"
## Limpia todas las salas con enemigos de varias criptas al azar: ninguna puede quedar con enemigos intocables.

func _run() -> void:
	GameSession.new_game(0, "Semillas", &"normal")
	await SceneRouter.start_game(0)
	await loaded()
	var desde := int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args() else 1
	for s in range(desde, desde + 6):
		await SceneRouter.goto_dungeon({&"id": &"cripta_fractura", &"active": true, &"seed": s * 101, &"stratum": 0, &"depth": 1, &"modifiers": []})
		await frames(30)
		buff()
		for id: int in dungeon.encounters:
			if (dungeon.encounters[id] as DungeonEncounter).boss:
				continue
			await teleport(room_center(id))
			await fight_room(id)
		print("semilla %d lista" % (s * 101))
	print("semillas: %d fallas" % fails.size())
	get_tree().quit(1 if fails else 0)
