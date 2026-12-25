extends "res://tests/partida_bot_pasos.gd"

func _run() -> void:
	GameSession.new_game(0, "Cerrar", &"normal")
	await SceneRouter.start_game(0)
	await loaded()
	while World.current.continent._worker == null:
		await frames(1)
	print("cerrar: con la vecina en camino")
	get_tree().quit(0)
