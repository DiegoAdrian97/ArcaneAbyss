extends RefCounted
## Los ocho golpes propios de las criaturas de la Vidriera del Espejismo (Desierto de Cristal).
## En data: "shape": &"vidriera", "fx": cuál. Todo sale de áreas, proyectiles y rayos que ya se ven en coop.

const VIDRIO := Color(0.55, 0.85, 0.95)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	match StringName(a.fx):
		&"prisma": _prisma(e, a, locked)
		&"cruz": _cruz(e, a, locked)
		&"remolino": _remolino(e, a, locked)
		&"pinza": _pinza(e, a, locked)
		&"burbuja": _burbuja(e, a, locked)
		&"anforas": _anforas(e, a, locked)
		&"notas": _notas(e, a, locked)
		&"barrido": _barrido(e, a, locked)

## Aviso en el suelo mientras prepara. `to` es hacia dónde mira el golpe, relativo a la criatura.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 10.0))
	var dir := _flat(to)
	match StringName(a.fx):
		&"prisma":
			return Telegraph.spawn(e, &"line", e.global_position, dir, reach, 1.0, col, w)
		&"barrido":
			return Telegraph.spawn(e, &"cone", e.global_position, dir, reach, float(a.get("arc", 70.0)), col, w)
	var size := float(a.get("radius", 2.0))
	match StringName(a.fx):
		&"cruz": size = float(a.get("arm", 5.0))
		&"remolino": size = float(a.get("radius", 6.0))
		&"anforas": size = 4.0
	return Telegraph.spawn(e, &"circle", _clamped(e, a, e.global_position + dir), dir, size, 0.0, col, w)

static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)

static func _dir(e: Enemy, locked: Vector3) -> Vector3:
	var d := _flat(locked - e.global_position).normalized()
	return e.facing() if d == Vector3.ZERO else d

static func _clamped(e: Enemy, a: Dictionary, at: Vector3) -> Vector3:
	var d := _flat(at - e.global_position)
	var reach := float(a.get("range", 10.0))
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

## Vitralero: tira un vidrio que a mitad de camino se parte en tres y sigue en abanico.
static func _prisma(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := _dir(e, locked)
	var speed := float(a.get("speed", 14.0))
	var split := clampf(_flat(locked - e.global_position).length() * 0.6, 3.0, float(a.get("range", 14.0)) * 0.6)
	var t := split / speed
	var origin := e.cast_point()
	var elem := StringName(a.get("element", "arcano"))
	EnemyProjectile.fire(e, e.combatant, origin, dir, speed, e.attack_damage(a), elem, {"statuses": e.attack_statuses(a), "radius": 0.35, "life": t})
	var at := origin + dir * split
	_later(e, t, func() -> void:
		for i in 3:
			var d := dir.rotated(Vector3.UP, deg_to_rad(float(a.get("fan", 28.0))) * (i - 1))
			EnemyProjectile.fire(e, e.combatant, at, d, speed * 1.2, e.attack_damage(a) * 0.7, elem, {"statuses": e.attack_statuses(a), "radius": 0.3,
				"life": float(a.get("range", 14.0)) * 0.6 / (speed * 1.2)})
		EnemyAttacks.beam_visual(e, at, at + Vector3.UP * 1.4, elem, 0.12))

## Alacrán: clava la cola y la sal revienta en cruz alrededor del blanco: primero el medio, después los brazos hacia afuera.
static func _cruz(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := _clamped(e, a, locked)
	var arm := float(a.get("arm", 5.0))
	var steps := 3
	var r := float(a.get("radius", 1.1))
	var turn := _dir(e, locked)
	Hazard.spawn(e, e.combatant, at, _props(e, a, {"radius": r * 1.3, "delay": 0.45}))
	for k in 4:
		var d := turn.rotated(Vector3.UP, PI * 0.5 * k + PI * 0.25)
		for i in steps:
			Hazard.spawn(e, e.combatant, at + d * arm * (i + 1) / steps, _props(e, a, {"radius": r, "delay": 0.6 + 0.16 * i, "damage": e.attack_damage(a) * 0.75}))

## Culebra: abre un remolino de arena: dos anillos que se cierran hacia el medio y una boca que sale al final.
static func _remolino(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := _clamped(e, a, locked)
	var big := float(a.get("radius", 6.0))
	for ring in 2:
		var radio := big * (1.0 - ring * 0.4)
		var n := 9 - ring * 3
		var turn := randf() * TAU
		for i in n:
			var p := at + Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * i / n) * radio
			Hazard.spawn(e, e.combatant, p, _props(e, a, {"radius": 1.2, "delay": 0.5 + ring * 0.45, "pull": 2.4, "damage": e.attack_damage(a) * 0.5}))
	Hazard.spawn(e, e.combatant, at, _props(e, a, {"radius": 1.8, "delay": 1.45, "knockback": 8.0}))
	_later(e, 1.45, func() -> void:
		EnemyAttacks.beam_visual(e, at, at + Vector3.UP * 2.6, &"fisico", 0.35))

## Cernícalo: tres destellos nacen alrededor del blanco y vuelan hacia el medio a la vez. Hay que salir por un costado.
static func _pinza(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := _clamped(e, a, locked) + Vector3.UP * 1.0
	var r := float(a.get("ring", 8.0))
	var speed := float(a.get("speed", 6.0))
	var turn := randf() * TAU
	for i in 3:
		var from := at + Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * i / 3.0) * r
		EnemyAttacks.beam_visual(e, e.cast_point(), from, &"electricidad", 0.03)
		_later(e, 0.25, func() -> void:
			EnemyProjectile.fire(e, e.combatant, from, at - from, speed, e.attack_damage(a), StringName(a.get("element", "electricidad")),
				{"statuses": e.attack_statuses(a), "radius": 0.4, "splash": 1.4, "life": (r + 1.5) / speed}))

## Soplador: sopla una burbuja de vidrio fundido que se queda quemando y al rato revienta en esquirlas para todos lados.
static func _burbuja(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := _clamped(e, a, locked)
	var hold := float(a.get("linger", 2.2))
	EnemyAttacks.beam_visual(e, e.cast_point(), at + Vector3.UP * 0.6, &"fuego", 0.08)
	Hazard.spawn(e, e.combatant, at, _props(e, a, {"radius": float(a.get("radius", 1.5)), "delay": 0.3, "linger": hold, "tick": 0.6,
		"element": &"fuego", "damage": e.attack_damage(a) * 0.4}))
	_later(e, 0.3 + hold, func() -> void:
		var n := int(a.get("count", 8))
		for i in n:
			var d := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / n)
			EnemyProjectile.fire(e, e.combatant, at + Vector3.UP * 0.7, d, float(a.get("speed", 11.0)), e.attack_damage(a) * 0.8, &"fuego",
				{"statuses": e.attack_statuses(a), "radius": 0.28, "life": 0.9}))

## Cangrejo: revolea tres ánforas que caen desparramadas; cada una deja el suelo sembrado de tiestos que cortan.
static func _anforas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var at := _clamped(e, a, locked)
	var cut: Array[Dictionary] = [{"id": &"sangrado", "seconds": 3.0, "potency": e.attack_damage(a) * 0.12, "dps": 0.0}]
	for i in 3:
		var p := at + Vector3(randf_range(-3.5, 3.5), 0.0, randf_range(-3.5, 3.5))
		var fall := 0.55 + 0.22 * i
		Hazard.spawn(e, e.combatant, p, _props(e, a, {"radius": 1.7, "delay": fall, "knockback": 2.5}))
		Hazard.spawn(e, e.combatant, p, _props(e, a, {"radius": 1.4, "delay": fall + 0.15, "linger": 3.5, "tick": 0.7,
			"damage": e.attack_damage(a) * 0.2, "statuses": cut}))
		_jarra(e, e.cast_point(), p, fall)

## El ánfora que se ve volar (en el anfitrión; el invitado ve los golpes en el suelo).
static func _jarra(e: Enemy, from: Vector3, to: Vector3, t: float) -> void:
	var jar := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.12
	c.bottom_radius = 0.2
	c.height = 0.55
	c.radial_segments = 10
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("a0603a")
	m.roughness = 0.8
	MaterialLibrary.relieve(m, "revoque", true)
	c.material = m
	jar.mesh = c
	EnemyFx.root_of(e).add_child(jar)
	jar.global_position = from
	var vuelo := func(k: float) -> void:
		jar.global_position = from.lerp(to, k) + Vector3.UP * (4.0 * k * (1.0 - k) * 3.0)
		jar.rotation = Vector3(k * 9.0, k * 3.0, 0.0)
	var tw := jar.create_tween()
	tw.tween_method(vuelo, 0.0, 1.0, maxf(t, 0.1))
	tw.tween_callback(jar.queue_free)

## Diapasón: da tres notas. Cada una revienta donde está el blanco en ese momento, no donde estaba al empezar.
static func _notas(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var r := float(a.get("radius", 1.8))
	for i in 3:
		_later(e, 0.15 + 0.6 * i, func() -> void:
			var at := locked
			if e.target != null:
				at = e.target.world_position()
			at = _clamped(e, a, at)
			EnemyAttacks.beam_visual(e, e.cast_point(), at + Vector3.UP * 0.3, &"arcano", 0.04)
			Hazard.spawn(e, e.combatant, at, _props(e, a, {"radius": r * (1.0 + 0.15 * i), "delay": 0.5, "element": &"arcano",
				"damage": e.attack_damage(a) * (0.7 + 0.15 * i)})))

## Basilisco: barre con la mirada de un costado al otro; lo que toca se le endurece como cuarzo.
static func _barrido(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := _dir(e, locked)
	var arc := deg_to_rad(float(a.get("arc", 70.0)))
	var reach := float(a.get("range", 10.0))
	var lines := 6
	var side := 1.0 if randf() < 0.5 else -1.0
	for k in lines:
		var d := dir.rotated(Vector3.UP, side * arc * (float(k) / (lines - 1) - 0.5))
		for i in 4:
			Hazard.spawn(e, e.combatant, e.global_position + d * reach * (i + 1) / 4.0, _props(e, a, {"radius": 1.0, "delay": 0.3 + 0.12 * k,
				"element": &"hielo", "damage": e.attack_damage(a) * 0.6}))
		_later(e, 0.3 + 0.12 * k, func() -> void:
			EnemyAttacks.beam_visual(e, e.cast_point(), e.global_position + d * reach + Vector3.UP * 0.4, &"hielo", 0.05))
