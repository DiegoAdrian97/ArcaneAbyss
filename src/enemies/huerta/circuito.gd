extends RefCounted
## Una tormenta salta de borne en borne. 0 es el centro de la huerta y
## 1…8 recorren su borde desde el norte local. Mientras no toque tierra
## la chispa puede volver a un borne, pero una víctima sólo recibe dos golpes.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e, &"circle", e.global_position + to.limit_length(a.range), to, 0.8, 0, color, w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var huella := {}
	var centro := e.global_position + (locked - e.global_position).limit_length(float(a.range))
	var rumbo := (centro - e.global_position).slide(Vector3.UP).normalized()
	if rumbo.is_zero_approx():
		rumbo = e.facing()
	var radio := 2.1 if a.kind == &"melee" else 3.65
	var cable := String(a.circuito)
	var previo := e.cast_point()
	for i in cable.length():
		var borne := cable.substr(i, 1).to_int()
		var punto := centro if borne == 0 else centro + rumbo.rotated(Vector3.UP, (borne-1)*PI/4)*radio
		var alto := punto + Vector3.UP*0.85
		var aviso := 0.38 + 0.235*i
		EnemyAttacks.beam_visual(e, previo, alto, &"electricidad", 0.021)
		Telegraph.spawn(e, &"circle", punto, rumbo, 0.91, 0, EnemyFx.color(a.element), aviso, true)
		var t := e.create_tween()
		t.tween_interval(aviso)
		t.tween_callback(_saltar.bind(e, a, previo, alto, huella, i == cable.length()-1))
		previo = alto

static func _saltar(e: Enemy, a: Dictionary, inicio: Vector3, fin: Vector3, huella: Dictionary, ultimo: bool) -> void:
	if e.is_dead():
		return
	var codo := (inicio+fin)*0.5 + Vector3.UP*0.55
	EnemyAttacks.beam_visual(e, inicio, codo, a.element, 0.08)
	EnemyAttacks.beam_visual(e, codo, fin, a.element, 0.08)
	EnemyFx.burst(e,fin,EnemyFx.color(a.element),14,3.2)
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var distancia := c.aim_point().distance_to(fin)
		if not inicio.is_equal_approx(fin):
			var cercano := Geometry3D.get_closest_point_to_segment(c.aim_point(),inicio,fin)
			distancia = minf(distancia, c.aim_point().distance_to(cercano)+0.44)
		if distancia <= 1.05 and int(huella.get(c.uid, 0)) < 2:
			huella[c.uid] = int(huella.get(c.uid, 0)) + 1
			EnemyAttacks.strike(e, a, c, 1.15 if ultimo else 0.74)
