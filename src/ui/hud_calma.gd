class_name HudCalma
extends RefCounted
## Cuánto se ve el HUD fuera de combate: vuelve de golpe cuando pasa algo y se va de a poco.

const WAIT := {"explorar": 6.0, "minimo": 3.0}
const FLOOR := {"explorar": 0.12, "minimo": 0.0}

var alpha := 1.0
var _idle := 0.0

func poke() -> void:
	_idle = 0.0

func tick(delta: float, busy: bool, mode: String) -> float:
	_idle = 0.0 if busy else _idle + delta
	var target := 1.0
	if mode != "siempre" and _idle >= float(WAIT.get(mode, WAIT.explorar)):
		target = float(FLOOR.get(mode, FLOOR.explorar))
	alpha = target if target > alpha else move_toward(alpha, target, delta * 1.2)
	return alpha
