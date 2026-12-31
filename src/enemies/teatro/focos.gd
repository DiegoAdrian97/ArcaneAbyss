extends RefCounted
## El escenario se orienta hacia donde estaba el blanco al levantar el telón.
## Cada compás enciende un grupo de focos. Los de luz dañan a quien se queda
## dentro. Los de sombra sólo atacan fuera del haz y dentro del círculo violeta.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, tiempo: float) -> Telegraph:
	return Telegraph.spawn(e, &"cone", e.global_position, to, a.range, 42, color, tiempo)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var frente := (locked - e.global_position).slide(Vector3.UP).normalized()
	if frente.is_zero_approx():
		frente = e.facing()
	var centro := e.global_position if a.kind == &"melee" else locked
	var ritmo := String(a.partitura).split("/")
	for i in ritmo.size():
		var t := e.create_tween()
		t.tween_interval(0.03 + i*0.48)
		t.tween_callback(_compas.bind(e, a, centro, frente, ritmo[i]))

static func _compas(e: Enemy, a: Dictionary, centro: Vector3, frente: Vector3, grupo: String) -> void:
	if e.is_dead():
		return
	var radio := 3.6 if a.kind == &"melee" else 4.2
	var sombra := grupo.begins_with("-")
	var abanico := 115.0 if sombra else 64.0
	var espera := 0.73 if sombra else 0.38
	var focos: Array[Vector3] = []
	if sombra:
		Telegraph.spawn(e, &"circle", centro, frente, radio, 0, Color("8d35db"), espera, true)
	for clave in grupo.trim_prefix("-"):
		var dir := frente.rotated(Vector3.UP, int(clave)*PI/4)
		focos.append(dir)
		Telegraph.spawn(e, &"cone", centro, dir, radio, abanico, Color("62fabb") if sombra else Color("ff5a32"), espera, true)
	var t := e.create_tween()
	t.tween_interval(espera)
	t.tween_callback(_impacto.bind(e, a, centro, radio, focos, deg_to_rad(abanico/2), sombra))

static func _impacto(e: Enemy, a: Dictionary, centro: Vector3, radio: float, focos: Array[Vector3], mitad: float, sombra: bool) -> void:
	if e.is_dead():
		return
	for dir in focos:
		EnemyAttacks.beam_visual(e, centro+Vector3.UP*3, centro+dir*radio*0.7, &"oscuridad" if sombra else &"fuego", 0.11)
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var delta := c.world_position() - centro
		var plano := delta.slide(Vector3.UP)
		if absf(delta.y) > 2.35 or plano.length() > radio:
			continue
		var en_luz := plano.length() < 0.22
		for haz in focos:
			if plano.angle_to(haz) <= mitad:
				en_luz = true
		if en_luz != sombra:
			EnemyAttacks.strike(e, a, c)
