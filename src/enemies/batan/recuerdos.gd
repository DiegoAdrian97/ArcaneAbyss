extends RefCounted
## El telar toma cuatro muestras del movimiento. No persigue al blanco una
## vez que se cierra el peine. Las mayúsculas son la huella y las minúsculas
## su reflejo respecto del origen. Los signos desvían un hilo a cada lado.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e, &"circle", e.global_position+to.limit_length(float(a.range)), to, 1.25, 0, color, w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var huellas: Array[Vector3] = [locked]
	var t := e.create_tween()
	for i in 3:
		t.tween_interval(0.13 if a.kind == &"melee" else 0.24)
		t.tween_callback(_recordar.bind(e, a, huellas))
	t.tween_callback(_tejer.bind(e, a, huellas))

static func _recordar(e: Enemy, a: Dictionary, huellas: Array[Vector3]) -> void:
	if e.is_dead():
		return
	var punto: Vector3 = huellas.back()
	if is_instance_valid(e.target):
		punto = huellas[0] + (e.target.world_position()-huellas[0]).limit_length(float(a.range)*0.52)
	huellas.append(punto)
	EnemyFx.burst(e, punto + Vector3.UP*0.19, Color("bcffef"), 7, 1.3)

static func _tejer(e: Enemy, a: Dictionary, huellas: Array[Vector3]) -> void:
	if e.is_dead() or huellas.size() != 4:
		return
	var frente := (huellas[0]-e.global_position).slide(Vector3.UP).normalized()
	if frente.is_zero_approx():
		frente = e.facing()
	var lado := frente.cross(Vector3.UP)
	var golpes := {}
	var indice := 0
	var previo := e.cast_point()
	for hebra in String(a.tejido).split(" "):
		var letra := hebra.right(1)
		var i := "ABCD".find(letra.to_upper())
		var pos := huellas[i]
		if letra != letra.to_upper():
			pos = huellas[0]*2.0-pos
		var n := hebra.length()-1
		if n > 0:
			pos += lado * n * (1.38 if hebra.begins_with("+") else -1.38)
		var tiempo := 0.34 + 0.24*indice
		EnemyAttacks.beam_visual(e, previo, pos + Vector3.UP*0.28, &"arcano", 0.022)
		Telegraph.spawn(e, &"circle", pos, frente, 1.28, 0, EnemyFx.color(a.element), tiempo, true)
		var t := e.create_tween()
		t.tween_interval(tiempo)
		t.tween_callback(_apretar.bind(e, a, pos, golpes))
		previo = pos + Vector3.UP*0.28
		indice += 1

static func _apretar(e: Enemy, a: Dictionary, pos: Vector3, golpes: Dictionary) -> void:
	if e.is_dead():
		return
	EnemyFx.burst(e, pos + Vector3.UP*0.31, EnemyFx.color(a.element), 23, 4.1)
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		if c.world_position().distance_to(pos) <= 1.34 and int(golpes.get(c.uid, 0)) < 2:
			golpes[c.uid] = int(golpes.get(c.uid, 0))+1
			EnemyAttacks.strike(e, a, c)
