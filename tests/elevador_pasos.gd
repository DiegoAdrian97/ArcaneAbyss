extends "res://tests/partida_bot_pasos.gd"
## El elevador de la mina lleva al que lo usa, de ida y de vuelta: tools/gd manos -- elevador

func _run() -> void:
	GameSession.new_game(SLOT, "Elevador", &"normal")
	await SceneRouter.start_game(SLOT)
	await loaded()
	GameSession.character.quests.clear()
	buff()
	var at := pos_of("mina_elevador")
	await teleport(at + Vector3(0, 0.4, 2.6))
	await frames(40)
	var low := player.global_position.y
	await use(interactable("mina_elevador"), "usar el elevador")
	await frames(60 * 7)
	check(player.global_position.y > low + 6.0 and player.is_on_floor(), "arriba", "subió %.1f m" % (player.global_position.y - low))
	cmd.pitch = -0.6
	await frames(5)
	await press(PlayerCommand.INTERACT)
	await frames(60 * 7)
	check(absf(player.global_position.y - low) < 1.0, "y de vuelta abajo", "a %.1f m" % (player.global_position.y - low))
	print("ELEVADOR: %d bien, %d fallas" % [passes, fails.size()])
	SaveService.delete(SLOT)
	get_tree().quit(1 if fails else 0)
