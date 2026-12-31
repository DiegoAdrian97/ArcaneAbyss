extends Node3D
## La calesita da vueltas mientras haya música. Sorteada la rifa, se queda quieta.

var vel := 0.0

func _process(delta: float) -> void:
	if not GameSession.flag(&"kermes_rifa_sorteada", false):
		rotate_y(vel * delta)
