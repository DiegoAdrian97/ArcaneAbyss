extends RefCounted
## Cada maniobra tiene un plan de abordaje. Las letras indican el aparejo
## de salida y las filas, separadas por /, las órdenes sucesivas de disparo.
## R y L disparan desde la borda, A cae desde arriba, F sube del fondo,
## T recoge desde popa, P y E cruzan hacia el otro lado del blanco.
## C y D tensan cabos desde los costados. X e Y apuntan de nuevo al disparar.

static func telegraph(e: Enemy, a: Dictionary, hacia: Vector3, color: Color, espera: float) -> Telegraph:
	return Telegraph.spawn(e, &"line", e.global_position, hacia, float(a.range), 1.35, color, espera)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var proa := (locked - e.global_position).slide(Vector3.UP).normalized()
	if proa.is_zero_approx():
		proa = Vector3.FORWARD
	var estribor := proa.cross(Vector3.UP)
	var meta := locked + Vector3.UP
	var ordenes := String(a.plan).split("/")
	for i in ordenes.size():
		for letra in ordenes[i]:
			_orden(e, a, e.cast_point(), meta, estribor, proa, letra, i*0.32)

static func _orden(e: Enemy, a: Dictionary, boca: Vector3, meta: Vector3, lado: Vector3, proa: Vector3, clave: String, demora: float) -> void:
	var largo := 1.25 if a.kind == &"melee" else 3.1
	var desde := boca
	var hasta := meta
	match clave:
		"L", "C", "X": desde -= lado*largo
		"R", "D", "Y": desde += lado*largo
		"A": desde = meta + Vector3.UP*5.4
		"F": desde = meta - proa*3.8 - Vector3.UP*0.68
		"T": desde = meta + proa*3.5
		"P":
			desde -= lado*largo
			hasta += lado*0.85
		"E":
			desde += lado*largo
			hasta -= lado*0.85
		"B": desde = meta - lado*3.6 + Vector3.UP*1.2
		"S": desde = meta + lado*3.6 + Vector3.UP*1.2
		"O": desde += Vector3.UP*1.6
	# Las marcas salen de inmediato, incluso para la segunda andanada.
	EnemyAttacks.beam_visual(e, desde, hasta, a.element, 0.025)
	var t := e.create_tween()
	t.tween_interval(0.26 + demora)
	t.tween_callback(_soltar.bind(e, a, desde, hasta, clave))

static func _soltar(e: Enemy, a: Dictionary, desde: Vector3, hasta: Vector3, clave: String) -> void:
	if e.is_dead():
		return
	if clave in ["X", "Y"] and is_instance_valid(e.target):
		hasta = e.target.aim_point()
	if clave in ["C", "D"]:
		EnemyAttacks.beam(e, a, desde, hasta)
		return
	var rumbo := hasta - desde
	if rumbo.is_zero_approx():
		return
	EnemyProjectile.fire(e, e.combatant, desde, rumbo.normalized(), a.speed, e.attack_damage(a), a.element,
		{"radius": 0.27, "life": 2.2, "splash": 1.2 if clave in ["A", "T"] else 0.0, "statuses": e.attack_statuses(a)})
