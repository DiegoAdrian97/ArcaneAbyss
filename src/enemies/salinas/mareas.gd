extends RefCounted
## Un frente cristaliza entre dos extremos y golpea sólo sobre el segmento
## anunciado. El agua puede replegarse, bifurcarse o cambiar de orientación.
## Cada fila contiene lateral, avance, ángulo en grados, semilargo y orden (en compases de 0,12 s).
static func telegraph(e: Enemy, a: Dictionary, hacia: Vector3, col: Color, tiempo: float) -> Telegraph:
	return Telegraph.spawn(e, &"circle", e.global_position + hacia.limit_length(float(a.range)), hacia, 1.35, 0, col, tiempo)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var centro := e.global_position + (locked - e.global_position).limit_length(float(a.range))
	var avance := (centro - e.global_position).slide(Vector3.UP).normalized()
	if avance.is_zero_approx():
		avance = Vector3.FORWARD
	var lado := avance.cross(Vector3.UP)
	for linea: Array in a.frentes:
		var punto := centro + lado * float(linea[0]) + avance * float(linea[1])
		var radio := lado.rotated(Vector3.UP, deg_to_rad(float(linea[2]))) * float(linea[3])
		var tiempo := float(linea[4]) * 0.12 + (0.31 if a.kind == &"melee" else 0.58)
		var inicio := punto - radio
		var fin := punto + radio
		Telegraph.spawn(e, &"line", inicio, fin - inicio, 2.0 * radio.length(), 1.24, EnemyFx.color(a.element), tiempo, true)
		var t := e.create_tween()
		t.tween_interval(tiempo)
		t.tween_callback(_romper.bind(e, a, inicio, fin))

static func _romper(e: Enemy, a: Dictionary, inicio: Vector3, fin: Vector3) -> void:
	if e.is_dead():
		return
	var color := EnemyFx.color(a.element)
	EnemyAttacks.beam_visual(e, inicio + Vector3.UP*0.34, fin + Vector3.UP*0.34, a.element, 0.13)
	for i in 5:
		EnemyFx.burst(e, inicio.lerp(fin, i*0.25), color, 6, 2.2)
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var at := c.world_position()
		var punto := Geometry3D.get_closest_point_to_segment(at, inicio, fin)
		if absf(at.y - punto.y) < 1.7 and (at - punto).slide(Vector3.UP).length() <= 0.62:
			EnemyAttacks.strike(e, a, c)
