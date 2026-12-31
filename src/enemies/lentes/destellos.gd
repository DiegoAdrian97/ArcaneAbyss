extends RefCounted
## Los golpes de las copias del Mirador de las Lentes (Cordillera de Cristal). Todo es luz que pasa por un vidrio:
## rayos rectos, rayos que se doblan al pasar por el blanco, haces que se juntan en un foco, el halo de la aurora y
## la copia que pega desde el otro lado. En data: "shape": &"lente" y "trazo", la receta del golpe.
## El trazo son pulsos separados por "/" (uno cada "compas" segundos) y cada pulso, piezas separadas por espacios:
##   L<grados> rayo desde la criatura, girado respecto del blanco    Q<grados> rayo que pasa por el blanco y se dobla
##   F<n> n haces que bajan de un anillo y se juntan sobre el blanco  A<radio> anillo de aurora alrededor del blanco
##   C<radio> disco sobre el blanco    E<radio> disco alrededor de la criatura    M el pulso sale de la copia: del punto
##   espejo de la criatura del otro lado del blanco, mirando para atrás.

const ESPERA := 0.5 ## lo que dura la marca de cada pulso antes de quemar
const ALTO := 2.4 ## más arriba o más abajo de esto, la luz no te toca

static func telegraph(e: Enemy, a: Dictionary, to: Vector3, col: Color, w: float) -> Telegraph:
	var dir := Vector3(to.x, 0.0, to.z).normalized()
	if dir.is_zero_approx():
		dir = e.facing()
	if a.kind == &"melee":
		return Telegraph.spawn(e, &"cone", e.global_position, dir, float(a.range), float(a.get("arc", 90.0)), col, w)
	return Telegraph.spawn(e, &"line", e.global_position, dir, float(a.range), 0.6, col, w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var desde := e.global_position
	var frente := (locked - desde).slide(Vector3.UP).normalized()
	if frente.is_zero_approx():
		frente = e.facing()
	var pulsos := String(a.trazo).split("/")
	var compas := float(a.get("compas", 0.45))
	for i in pulsos.size():
		var t := e.create_tween()
		t.tween_interval(0.02 + i * compas)
		t.tween_callback(_pulso.bind(e, a, desde, locked, frente, pulsos[i]))

## Arma las figuras de un pulso, las marca en el suelo y quema cuando la marca se llena.
static func _pulso(e: Enemy, a: Dictionary, desde: Vector3, blanco: Vector3, frente: Vector3, pulso: String) -> void:
	if e.is_dead():
		return
	var piezas := pulso.split(" ", false)
	if "M" in piezas: # la copia: pega desde atrás del blanco, hacia donde estaba la criatura
		desde = blanco * 2.0 - desde
		frente = -frente
	var col := EnemyFx.color(StringName(a.get("element", "arcano")))
	var ancho := float(a.get("ancho", 1.4))
	var largo := float(a.get("range", 12.0))
	var figuras: Array = [] ## [tipo, a, b, medida]: "l" segmento a→b de ancho medida, "c" disco en a de radio medida, "o" anillo
	for p: String in piezas:
		var n := float(p.substr(1)) if p.length() > 1 else 0.0
		match p[0]:
			"L":
				var dir := frente.rotated(Vector3.UP, deg_to_rad(n))
				figuras.append(["l", desde, desde + dir * largo, ancho])
			"Q":
				var tramo := maxf(desde.distance_to(blanco), 2.0)
				var ida := desde + frente * tramo
				figuras.append(["l", desde, ida, ancho])
				figuras.append(["l", ida, ida + frente.rotated(Vector3.UP, deg_to_rad(n)) * largo * 0.6, ancho])
			"F":
				for k in int(n):
					var borde := blanco + frente.rotated(Vector3.UP, TAU * k / n) * 7.0
					figuras.append(["l", borde, blanco, ancho * 0.7])
				figuras.append(["c", blanco, blanco, 1.6])
			"A":
				figuras.append(["o", blanco, blanco, n])
			"C":
				figuras.append(["c", blanco, blanco, n])
			"E":
				figuras.append(["c", desde, desde, n])
	for f: Array in figuras:
		var de: Vector3 = f[1]
		var a2: Vector3 = f[2]
		match f[0]:
			"l":
				Telegraph.spawn(e, &"line", de, a2 - de, de.distance_to(a2), f[3], col, ESPERA, true)
			_:
				Telegraph.spawn(e, &"circle", de, frente, f[3], 0.0, col, ESPERA, true)
	var t := e.create_tween()
	t.tween_interval(ESPERA)
	t.tween_callback(_quema.bind(e, a, figuras))

static func _quema(e: Enemy, a: Dictionary, figuras: Array) -> void:
	if e.is_dead():
		return
	var elem := StringName(a.get("element", "arcano"))
	for f: Array in figuras:
		if f[0] == "l":
			EnemyAttacks.beam_visual(e, f[1] + Vector3.UP * 1.1, f[2] + Vector3.UP * 1.1, elem, 0.12)
	for c: Combatant in EnemyAttacks.hostiles(e.get_tree()):
		var pos := c.world_position()
		for f: Array in figuras:
			if _toca(f, pos):
				EnemyAttacks.strike(e, a, c)
				break

static func _toca(f: Array, pos: Vector3) -> bool:
	var de: Vector3 = f[1]
	if absf(pos.y - de.y) > ALTO:
		return false
	var plano := Vector2(pos.x, pos.z)
	var centro := Vector2(de.x, de.z)
	match f[0]:
		"l":
			var fin := Vector2(f[2].x, f[2].z)
			return Geometry2D.get_closest_point_to_segment(plano, centro, fin).distance_to(plano) <= float(f[3]) * 0.5 + 0.3
		"c":
			return plano.distance_to(centro) <= float(f[3]) + 0.3
		_:
			var d := plano.distance_to(centro)
			return d <= float(f[3]) + 0.3 and d >= float(f[3]) - 1.4
