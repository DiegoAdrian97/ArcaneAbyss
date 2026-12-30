extends SceneTree
## Dos juegos completos: ver partida.sh.

func _initialize() -> void:
	root.add_child.call_deferred((load("res://tests/coop/partida_pasos.gd") as GDScript).new() as Node)
