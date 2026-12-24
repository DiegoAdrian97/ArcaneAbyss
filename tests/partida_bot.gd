extends SceneTree
## Partida completa sin ventana (Acto I + s1..s5):
##   T=1800 tools/gd run --fixed-fps 60 -s res://tests/partida_bot.gd
## Los pasos están en partida_bot_pasos.gd (se carga cuando los autoloads ya existen).

func _initialize() -> void:
	await process_frame
	var bot := (load("res://tests/partida_bot_pasos.gd") as GDScript).new() as Node
	root.add_child(bot)
