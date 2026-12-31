class_name PantanoAttacks
extends RefCounted
## Los cinco golpes propios de las criaturas del Pantano de las Almas. En data: "shape": &"pantano", "fx": cuál.

const COLOR := Color(0.45, 1.0, 0.6)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	match StringName(a.fx):
		&"tiron": _tiron(e, a, locked)
		&"sorbo": _sorbo(e, a)
		&"picotazos": _picotazos(e, a, locked)
		&"anillos": _anillos(e, a)
		&"espiral": _espiral(e, a)

## Aviso en el suelo mientras prepara.
static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var reach := float(a.get("range", 8.0))
	match StringName(a.fx):
		&"tiron", &"picotazos":
			return Telegraph.spawn(e, &"line", e.global_position, to, reach, float(a.get("radius", 1.0)) * 2.0, col, w)
		&"sorbo":
			return Telegraph.spawn(e, &"cone", e.global_position, to, reach, float(a.get("arc", 60.0)), col, w)
	return Telegraph.spawn(e, &"circle", e.global_position, to, reach if a.fx == &"espiral" else float(a.get("radius", 3.0)), 0.0, col, w)

static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)

## Después de `t` segundos, si la criatura sigue viva (el tween muere con ella).
static func _later(e: Enemy, t: float, f: Callable) -> void:
	var tween := e.create_tween()
	tween.tween_interval(t)
	tween.tween_callback(func() -> void:
		if not e.is_dead():
			f.call())

## Cadena con garfio: el que está en la línea es arrastrado hasta los pies del jaulero.
static func _tiron(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var from := e.cast_point()
	var end := from + _flat(locked - e.global_position).normalized() * float(a.get("range", 12.0))
	EnemyAttacks.beam_visual(e, from, end, StringName(a.get("element", "oscuridad")), 0.07)
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var p := c.aim_point()
		if Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(from.x, from.z), Vector2(end.x, end.z)).distance_to(Vector2(p.x, p.z)) > float(a.get("radius", 1.0)):
			continue
		if absf(c.world_position().y - e.global_position.y) > 2.5 or SpellArea.between(e.global_position, c.world_position()):
			continue
		var h := EnemyAttacks.make_hit(e, a, c)
		# v² = 2·roce·camino (roce 30): llega a unos 2 m del jaulero.
		h.knockback = -sqrt(60.0 * maxf(e.global_position.distance_to(c.world_position()) - 2.0, 0.1))
		e.on_dealt(c.receive(h), c, a)

## Chupa en cono y se cura con lo que saca.
static func _sorbo(e: Enemy, a: Dictionary) -> void:
	var reach := float(a.get("range", 7.0))
	var half := deg_to_rad(float(a.get("arc", 60.0))) * 0.5
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var d := _flat(c.world_position() - e.global_position)
		if d.length() > reach or absf(c.world_position().y - e.global_position.y) > 2.5 or (d.length() > 0.5 and e.facing().angle_to(d.normalized()) > half):
			continue
		var r := EnemyAttacks.strike(e, a, c)
		# A un invitado el anfitrión no le conoce el daño final: se estima.
		var got: float = r.final if c.peer_id == 0 else e.attack_damage(a) * 0.5
		if got > 0.0:
			e.combatant.heal(got * 1.5)
			for i in 3:
				EnemyAttacks.beam_visual(e, c.aim_point() + Vector3(0, i * 0.25 - 0.25, 0), e.cast_point(), &"veneno", 0.04)

## Picotazos que avanzan en fila, uno detrás del otro.
static func _picotazos(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var dir := _flat(locked - e.global_position).normalized()
	var origin := e.global_position
	var step := float(a.get("range", 12.0)) / 5.0
	for i in 5:
		Hazard.spawn(e, e.combatant, origin + dir * step * (i + 1), {"radius": float(a.get("radius", 1.4)),
			"damage": e.attack_damage(a), "element": StringName(a.get("element", "fisico")),
			"delay": 0.25 + 0.18 * i, "knockback": 2.0})

## Tres campanadas: cada una pega en una corona más lejana. Para esquivar hay que meterse por donde ya sonó.
static func _anillos(e: Enemy, a: Dictionary) -> void:
	var wide := float(a.get("radius", 9.0)) / 3.0
	var at := e.global_position
	var alive: WeakRef = weakref(e)
	for i in 3:
		var show := e.create_tween()
		show.tween_interval(0.55 * i + 0.01)
		show.tween_callback(func() -> void:
			if not (alive.get_ref() as Enemy).is_dead():
				ring(e, at, wide * i, wide * (i + 1)))
		_later(e, 0.55 * i + 0.4, func() -> void:
			EnemyFx.sound(e, "aviso_area", at)
			for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
				var d := c.world_position() - at
				var far := Vector2(d.x, d.z).length()
				if far >= wide * i and far < wide * (i + 1) and absf(d.y) < 2.0:
					EnemyAttacks.strike(e, a, c))

## La corona que se ve (también la del invitado).
static func ring(ctx: Node, at: Vector3, inner: float, outer: float) -> void:
	Coop.show("anillo", [at, inner, outer])
	var mesh := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = inner + 0.05
	torus.outer_radius = outer
	torus.material = EnemyFx.glow_material(COLOR, 1.5, 0.25)
	mesh.mesh = torus
	mesh.scale.y = 0.04
	mesh.position = at + Vector3.UP * 0.1
	EnemyFx.root_of(ctx).add_child(mesh)
	mesh.create_tween().tween_callback(mesh.queue_free).set_delay(0.5)

## Polvo de polilla: semillas lentas que salen girando.
static func _espiral(e: Enemy, a: Dictionary) -> void:
	var n := int(a.get("count", 14))
	for i in n:
		_later(e, 0.09 * i, func() -> void:
			var dir := Vector3.FORWARD.rotated(Vector3.UP, TAU * 2.0 * i / n)
			var from := Vector3(e.global_position.x, e.global_position.y + 1.1, e.global_position.z)
			EnemyProjectile.fire(e, e.combatant, from, dir, float(a.get("speed", 6.0)), e.attack_damage(a),
				StringName(a.get("element", "arcano")), {"statuses": e.attack_statuses(a)}))
