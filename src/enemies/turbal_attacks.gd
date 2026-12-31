extends RefCounted
## Los seis golpes propios de las criaturas del Turbal Hondo. En data: "shape": &"turbal", "fx": cuál.
## Todo se arma con áreas, proyectiles y rayos que ya se ven en coop: no hacen falta mensajes nuevos.

const TURBA := Color(0.62, 0.42, 0.2)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	match StringName(a.fx):
		&"lodazal": _lodazal(e, a, locked)
		&"bola": _bola(e, a, locked)
		&"cera": _cera(e, a, locked)
		&"vejigas": _vejigas(e, a, locked)
		&"emerge": _emerge(e, a, locked)
		&"red": _red(e, a, locked)

## Aviso en el suelo mientras prepara.
## `to` es hacia dónde mira el golpe, relativo a la criatura (como en los demás avisos).
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 8.0))
	var dir := _flat(to)
	match StringName(a.fx):
		&"bola", &"red":
			return Telegraph.spawn(e, &"line", e.global_position, dir, reach, float(a.get("radius", 1.2)) * 2.0, col, w)
		&"vejigas":
			return Telegraph.spawn(e, &"cone", e.global_position, dir, reach, float(a.get("arc", 70.0)), col, w)
	# Lodazal, cera y emerge caen sobre el blanco: el aviso va donde está.
	return Telegraph.spawn(e, &"circle", _clamped(e, a, e.global_position + dir), dir, float(a.get("radius", 3.0)), 0.0, col, w)

static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)

## Lo más lejos que llega, sin pasarse del alcance.
static func _clamped(e: Enemy, a: Dictionary, at: Vector3) -> Vector3:
	var d := _flat(at - e.global_position)
	var reach := float(a.get("range", 8.0))
	return e.global_position + (d.normalized() * reach if d.length() > reach else d)

## Después de `t` segundos, si la criatura sigue viva (el tween muere con ella).
static func _later(e: Enemy, t: float, f: Callable) -> void:
	var tween := e.create_tween()
	tween.tween_interval(t)
	tween.tween_callback(func() -> void:
		if not e.is_dead():
			f.call())

static func _props(e: Enemy, a: Dictionary, extra: Dictionary) -> Dictionary:
	var p := {"radius": float(a.get("radius", 2.0)), "damage": e.attack_damage(a), "element": StringName(a.get("element", "fisico")),
		"statuses": e.attack_statuses(a)}
	p.merge(extra, true)
	return p

## Momio: escupe un charco de turba que se queda y chupa hacia el medio. Salir cuesta.
static func _lodazal(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := _clamped(e, a, locked)
	EnemyAttacks.beam_visual(e, e.cast_point(), at + Vector3.UP * 0.2, &"veneno", 0.05)
	Hazard.spawn(e, e.combatant, at, _props(e, a, {"delay": 0.35, "linger": float(a.get("linger", 4.0)), "tick": 0.7,
		"pull": float(a.get("pull", 1.6)), "damage": e.attack_damage(a) * 0.45}))

## Escarabajo: bola de turba que rueda hasta el fondo y vuelve por el mismo camino, más rápida.
static func _bola(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := _flat(locked - e.global_position).normalized()
	if dir == Vector3.ZERO:
		dir = e.facing()
	var origin := e.global_position
	var reach := float(a.get("range", 12.0))
	var steps := 6
	var step := reach / steps
	var r := float(a.get("radius", 1.2))
	for i in steps:
		Hazard.spawn(e, e.combatant, origin + dir * step * (i + 1), _props(e, a, {"radius": r, "delay": 0.2 + 0.14 * i, "knockback": 3.0}))
	var back := 0.2 + 0.14 * steps + 0.25
	for i in steps - 1:
		Hazard.spawn(e, e.combatant, origin + dir * step * (steps - 1 - i), _props(e, a, {"radius": r * 0.8, "delay": back + 0.09 * i,
			"knockback": 2.0, "damage": e.attack_damage(a) * 0.7}))
	_ball(e, origin, origin + dir * reach, back - 0.2, back + 0.09 * steps - back)

## La bola que se ve rodar (en el anfitrión; el invitado ve los golpes en el suelo).
static func _ball(e: Enemy, from: Vector3, to: Vector3, go: float, ret: float) -> void:
	var ball := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.55
	s.height = 1.1
	var m := StandardMaterial3D.new()
	m.albedo_color = TURBA.darkened(0.35)
	m.roughness = 0.95
	MaterialLibrary.relieve(m, "piedra_partida", true)
	if ResourceLoader.exists("res://assets/textures/pbr/barro_albedo.png"):
		m.albedo_texture = load("res://assets/textures/pbr/barro_albedo.png")
	s.material = m
	ball.mesh = s
	EnemyFx.root_of(e).add_child(ball)
	ball.global_position = from + Vector3.UP * 0.55
	var spin := (to - from).cross(Vector3.UP).normalized()
	var tw := ball.create_tween()
	tw.tween_property(ball, "global_position", to + Vector3.UP * 0.55, maxf(go, 0.1))
	tw.parallel().tween_method(func(t: float) -> void: ball.basis = Basis(spin, -t * 14.0), 0.0, 1.0, maxf(go, 0.1))
	tw.tween_property(ball, "global_position", from + Vector3.UP * 0.55, maxf(ret, 0.1))
	tw.parallel().tween_method(func(t: float) -> void: ball.basis = Basis(spin, t * 10.0), 0.0, 1.0, maxf(ret, 0.1))
	tw.tween_callback(ball.queue_free)

## Libélula: sacude la cola y llueve cera encendida en una corona alrededor del blanco; el medio cae último.
static func _cera(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := _clamped(e, a, locked)
	var n := int(a.get("count", 6))
	var wide := float(a.get("radius", 4.0))
	var small := wide * 0.36
	var turn := randf() * TAU
	for i in n:
		var p := at + Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * i / n) * wide * 0.7
		Hazard.spawn(e, e.combatant, p, _props(e, a, {"radius": small, "delay": 0.45 + 0.06 * i, "element": &"fuego", "linger": 1.2, "tick": 0.5,
			"damage": e.attack_damage(a) * 0.6}))
	Hazard.spawn(e, e.combatant, at, _props(e, a, {"radius": small * 1.3, "delay": 0.45 + 0.06 * n + 0.3, "element": &"fuego"}))
	for i in 3:
		EnemyAttacks.beam_visual(e, e.cast_point(), at + Vector3(randf_range(-1, 1), 0.1, randf_range(-1, 1)) * wide * 0.5, &"fuego", 0.03)

## Sapo: suelta burbujas de gas que flotan lentas, siguen un poco al blanco y revientan en una nube.
static func _vejigas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := _flat(locked - e.global_position).normalized()
	if dir == Vector3.ZERO:
		dir = e.facing()
	var n := int(a.get("count", 5))
	var spread := deg_to_rad(float(a.get("arc", 70.0)))
	for i in n:
		var d := dir.rotated(Vector3.UP, spread * (float(i) / maxf(n - 1, 1) - 0.5))
		_later(e, 0.12 * i, func() -> void:
			EnemyProjectile.fire(e, e.combatant, e.cast_point(), d, float(a.get("speed", 2.6)), e.attack_damage(a),
				StringName(a.get("element", "veneno")), {"statuses": e.attack_statuses(a), "homing": float(a.get("homing", 1.2)),
				"splash": float(a.get("splash", 2.2)), "radius": 0.45, "life": float(a.get("life", 6.0))}))

## Anguila: se hunde y sale de abajo del blanco. Primero burbujea el barro; después revienta.
static func _emerge(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := _clamped(e, a, locked)
	var r := float(a.get("radius", 2.2))
	Hazard.spawn(e, e.combatant, at, _props(e, a, {"radius": r, "delay": 0.9, "knockback": 7.0}))
	Hazard.spawn(e, e.combatant, at, _props(e, a, {"radius": r * 1.8, "delay": 1.3, "linger": 2.0, "tick": 0.8, "element": &"veneno",
		"damage": e.attack_damage(a) * 0.25, "statuses": [{"id": &"envenenado", "seconds": 3.0, "potency": 0.0, "dps": 0.08}]}))
	_later(e, 0.9, func() -> void:
		EnemyAttacks.beam_visual(e, at, at + Vector3.UP * 3.2, &"veneno", 0.25))

## Tejedor: tira una red de juncos en abanico cerrado. El que queda enredado no se mueve un momento.
static func _red(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := _flat(locked - e.global_position).normalized()
	if dir == Vector3.ZERO:
		dir = e.facing()
	var stuck: Array[Dictionary] = [{"id": &"aturdido", "seconds": float(a.get("stun", 1.1)), "potency": 1.0, "dps": 0.0},
		{"id": &"marcado", "seconds": 4.0, "potency": 0.0, "dps": 0.0}]
	for i in 3:
		var d := dir.rotated(Vector3.UP, deg_to_rad(9.0) * (i - 1))
		EnemyProjectile.fire(e, e.combatant, e.cast_point(), d, float(a.get("speed", 16.0)), e.attack_damage(a) * (1.0 if i == 1 else 0.6),
			&"fisico", {"statuses": stuck if i == 1 else e.attack_statuses(a), "radius": 0.5, "life": float(a.get("range", 12.0)) / float(a.get("speed", 16.0))})
		EnemyAttacks.beam_visual(e, e.cast_point(), e.cast_point() + d * float(a.get("range", 12.0)), &"veneno", 0.02)
