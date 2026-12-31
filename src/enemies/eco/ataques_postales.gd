extends RefCounted
## Cada enemigo imprime dos signos en el piso. El centro es la posición fijada
## al preparar el ataque. Las cifras indican en qué pasada golpea cada tipo.
## Así se puede cruzar por los blancos o salir antes de la última impresión.

static func _centro(e: Enemy, a: Dictionary, delta: Vector3) -> Vector3:
	return e.global_position + Vector3(delta.x, 0, delta.z).limit_length(float(a.range))

static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e, &"circle", _centro(e, a, to), to, 1.0, 0.0, col, w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var cerca: bool = a.kind == &"melee"
	var paso := 0.94 if cerca else 1.52
	var centro := _centro(e, a, locked - e.global_position)
	var frente := (centro - e.global_position).normalized()
	if frente.is_zero_approx():
		frente = Vector3.FORWARD
	var lado := frente.cross(Vector3.UP)
	var filas := String(a.trazo).split("/")
	for z in filas.size():
		for x in filas[z].length():
			var orden := filas[z].substr(x, 1).to_int()
			if orden == 0:
				continue
			var offset := (lado * (x - 2) + frente * (2 - z)) * paso
			var espera := (orden - 1) * (0.12 if cerca else 0.23)
			if a.get("cazar", false) and orden > 1:
				# El repique sigue al blanco entre pasadas, pero el aviso ya dibujado queda fijo.
				_reorientar(e, a, centro, offset, espera, paso)
			else:
				_imprimir(e, a, centro + offset, espera, paso)

static func _reorientar(e: Enemy, a: Dictionary, centro: Vector3, offset: Vector3, espera: float, paso: float) -> void:
	var t := e.create_tween()
	t.tween_interval(espera)
	t.tween_callback(func() -> void:
		if e.is_dead():
			return
		var punto := centro
		if is_instance_valid(e.target):
			punto = _centro(e, a, e.target.world_position() - e.global_position)
		_imprimir(e, a, punto + offset, 0.0, paso))

static func _imprimir(e: Enemy, a: Dictionary, punto: Vector3, espera: float, paso: float) -> void:
	Hazard.spawn(e, e.combatant, punto, {
		"delay": espera + (0.22 if a.kind == &"melee" else 0.46),
		"radius": paso * 0.75, "damage": e.attack_damage(a),
		"element": a.element, "statuses": e.attack_statuses(a),
		"pull": a.get("succion", 0.0), "knockback": a.get("expulsion", 0.0),
		"linger": a.get("residuo", 0.0), "tick": 0.6,
	})
